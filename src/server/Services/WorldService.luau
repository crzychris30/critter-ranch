--!strict
-- Builds each player's ranch plot in the world with placeholder parts:
-- a grass base, fenced pens, and a colored blob per critter. Replace the
-- placeholders with real models later (ServerStorage/CritterModels/<asset_key>,
-- e.g. snowpuff_owl; see docs/ASSETS.md).
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Catalog = require(Shared.Catalog)
local AssetNames = require(Shared.Util.AssetNames)
local DataService = require(script.Parent.DataService)
local RanchService = require(script.Parent.RanchService)

local WorldService = {}

local PLOT_COUNT = 8
local PLOT_SIZE = 90
local PLOT_GAP = 20
local PEN_SIZE = 24
local MODEL_HEIGHT = 3.5 -- studs, for imported critter models

local plotsFolder: Folder
local plotOwner: { [number]: Player } = {}
local plotOf: { [Player]: number } = {}

local function plotOrigin(index: number): Vector3
	local row = (index - 1) // 4
	local col = (index - 1) % 4
	return Vector3.new(
		(col - 1.5) * (PLOT_SIZE + PLOT_GAP),
		0,
		(row - 0.5) * (PLOT_SIZE + PLOT_GAP) * 1.2
	)
end

local function part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	return p
end

local function penCenter(origin: Vector3, penIndex: number): Vector3
	local row = (penIndex - 1) // 4
	local col = (penIndex - 1) % 4
	return origin
		+ Vector3.new((col - 1.5) * (PEN_SIZE - 2) * 0.95, 0, (row - 0.5) * (PEN_SIZE + 6))
end

local function critterModel(c: Types.CritterInstance): Instance
	local def = Catalog.critter(c.species)
	local custom = ServerStorage:FindFirstChild("CritterModels")
	-- Models are named by asset key (snowpuff_owl); the display name also works.
	local template = custom
		and (custom:FindFirstChild(AssetNames.key(c.species)) or custom:FindFirstChild(c.species))
	if template and template:IsA("Model") then
		local model = template:Clone()
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		-- Imported models come in at different sizes; scale each to a set height.
		local _, extents = model:GetBoundingBox()
		if extents.Y > 0 then
			model:ScaleTo(model:GetScale() * MODEL_HEIGHT / extents.Y)
		end
		return model
	end
	if template and template:IsA("MeshPart") then
		local meshPart = template:Clone()
		meshPart.Anchored = true
		meshPart.CanCollide = false
		meshPart.Size *= MODEL_HEIGHT / math.max(meshPart.Size.Y, 0.01)
		return meshPart
	end
	local size = if c.genes.size == "Large" then 3.2 elseif c.genes.size == "Small" then 2 else 2.6
	local body = part({
		Name = c.species,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(size, size, size),
		Color = def and def.color or Color3.new(1, 1, 1),
		Material = if table.find(c.mutations, "Shiny")
			then Enum.Material.Neon
			else Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
	body:SetAttribute("CritterId", c.id)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(140, 28)
	gui.StudsOffset = Vector3.new(0, size, 0)
	gui.MaxDistance = 60
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.4
	local suffix = if #c.mutations > 0 then " ✦" else ""
	label.Text = (c.nickname or c.species) .. suffix
	label.Parent = gui
	gui.Parent = body
	return body
end

local function rebuild(player: Player)
	local index = plotOf[player]
	local profile = DataService.get(player)
	if not index or not profile then
		return
	end
	local plot = plotsFolder:FindFirstChild("Plot" .. index) :: Model
	local pens = plot:FindFirstChild("Pens")
	if pens then
		pens:Destroy()
	end
	local pensFolder = Instance.new("Folder")
	pensFolder.Name = "Pens"
	local origin = plotOrigin(index)
	for penIndex = 1, profile.penCount do
		local center = penCenter(origin, penIndex)
		local penModel = Instance.new("Model")
		penModel.Name = "Pen" .. penIndex
		part({
			Name = "Floor",
			Size = Vector3.new(PEN_SIZE - 4, 0.4, PEN_SIZE - 4),
			Position = center + Vector3.new(0, 0.7, 0),
			Color = Color3.fromRGB(150, 110, 70),
			Material = Enum.Material.WoodPlanks,
			Parent = penModel,
		})
		for slot = 1, profile.slotsPerPen do
			local id = profile.pens[penIndex][slot]
			local c = id and profile.critters[id]
			if c then
				local model = critterModel(c)
				local offset =
					Vector3.new(((slot - 1) % 2 - 0.5) * 8, 2.5, ((slot - 1) // 2 - 0.5) * 8)
				if model:IsA("BasePart") then
					model.Position = center + offset
				elseif model:IsA("Model") then
					model:PivotTo(CFrame.new(center + offset))
				end
				model.Parent = penModel
			end
		end
		penModel.Parent = pensFolder
	end
	pensFolder.Parent = plot
end

local function claimPlot(player: Player)
	for i = 1, PLOT_COUNT do
		if not plotOwner[i] then
			plotOwner[i] = player
			plotOf[player] = i
			local plot = plotsFolder:FindFirstChild("Plot" .. i) :: Model
			plot:SetAttribute("OwnerUserId", player.UserId)
			local sign = plot:FindFirstChild("Sign") :: Part
			local label = sign and sign:FindFirstChildWhichIsA("SurfaceGui")
			local text = label and label:FindFirstChildWhichIsA("TextLabel")
			if text then
				text.Text = player.DisplayName .. "'s Ranch"
			end
			player:SetAttribute("PlotIndex", i)
			return
		end
	end
end

local function releasePlot(player: Player)
	local i = plotOf[player]
	if not i then
		return
	end
	plotOf[player] = nil
	plotOwner[i] = nil
	local plot = plotsFolder:FindFirstChild("Plot" .. i) :: Model
	plot:SetAttribute("OwnerUserId", nil)
	local pens = plot:FindFirstChild("Pens")
	if pens then
		pens:Destroy()
	end
	local sign = plot:FindFirstChild("Sign")
	local gui = sign and sign:FindFirstChildWhichIsA("SurfaceGui")
	local text = gui and gui:FindFirstChildWhichIsA("TextLabel")
	if text then
		text.Text = "Empty Ranch"
	end
end

local function spawnAtPlot(player: Player, character: Model)
	local i = plotOf[player]
	if i then
		task.defer(function()
			character:PivotTo(CFrame.new(plotOrigin(i) + Vector3.new(0, 5, PLOT_SIZE / 2 - 8)))
		end)
	end
end

-- CFrame in front of a player's ranch sign, or nil if they have no plot.
function WorldService.plotSpawn(player: Player): CFrame?
	local i = plotOf[player]
	if not i then
		return nil
	end
	return CFrame.new(plotOrigin(i) + Vector3.new(0, 5, PLOT_SIZE / 2 - 8))
end

function WorldService.init()
	plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "Plots"
	for i = 1, PLOT_COUNT do
		local origin = plotOrigin(i)
		local plot = Instance.new("Model")
		plot.Name = "Plot" .. i
		part({
			Name = "Base",
			Size = Vector3.new(PLOT_SIZE, 1, PLOT_SIZE),
			Position = origin,
			Color = Color3.fromRGB(110, 170, 80),
			Material = Enum.Material.Grass,
			Parent = plot,
		})
		local sign = part({
			Name = "Sign",
			Size = Vector3.new(16, 5, 1),
			Position = origin + Vector3.new(0, 4, PLOT_SIZE / 2 - 2),
			Color = Color3.fromRGB(160, 120, 80),
			Material = Enum.Material.Wood,
			Parent = plot,
		})
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Back
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.TextScaled = true
		text.Font = Enum.Font.FredokaOne
		text.TextColor3 = Color3.new(1, 1, 1)
		text.Text = "Empty Ranch"
		text.Parent = gui
		gui.Parent = sign
		plot.Parent = plotsFolder
	end
	plotsFolder.Parent = Workspace
end

function WorldService.start()
	DataService.ProfileLoaded:Connect(function(player)
		claimPlot(player)
		rebuild(player)
		if player.Character then
			spawnAtPlot(player, player.Character)
		end
	end)
	local function hookCharacter(player: Player)
		player.CharacterAdded:Connect(function(character)
			spawnAtPlot(player, character)
		end)
	end
	Players.PlayerAdded:Connect(hookCharacter)
	for _, p in Players:GetPlayers() do
		hookCharacter(p)
	end
	Players.PlayerRemoving:Connect(releasePlot)
	RanchService.Changed:Connect(rebuild)
end

return WorldService
