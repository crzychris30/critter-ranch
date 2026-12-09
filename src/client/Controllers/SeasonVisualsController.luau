--!strict
-- Applies the active season's look on this client: lighting, sky, music and
-- weather particles. Reads everything from the season pack; names no season.
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)

local SeasonVisualsController = {}

local music: Sound? = nil
local weatherPart: Part? = nil

local WEATHER = {
	Snow = {
		color = Color3.fromRGB(255, 255, 255),
		rate = 120,
		speed = NumberRange.new(4, 7),
		size = 0.35,
	},
	Petals = {
		color = Color3.fromRGB(255, 150, 190),
		rate = 40,
		speed = NumberRange.new(3, 5),
		size = 0.45,
	},
	Rain = {
		color = Color3.fromRGB(170, 200, 255),
		rate = 300,
		speed = NumberRange.new(40, 50),
		size = 0.15,
	},
}

local function applyLighting(pack: Types.SeasonPack)
	local l = pack.lighting
	Lighting.Ambient = l.ambient
	Lighting.OutdoorAmbient = l.outdoorAmbient
	Lighting.ClockTime = l.clockTime
	Lighting.FogColor = l.fogColor
	Lighting.FogEnd = l.fogEnd
	Lighting.Brightness = l.brightness

	local sky = Lighting:FindFirstChild("SeasonSky")
	if sky then
		sky:Destroy()
	end
	if pack.skyboxId then
		local s = Instance.new("Sky")
		s.Name = "SeasonSky"
		local id = pack.skyboxId
		s.SkyboxBk, s.SkyboxDn, s.SkyboxFt = id, id, id
		s.SkyboxLf, s.SkyboxRt, s.SkyboxUp = id, id, id
		s.Parent = Lighting
	end
end

local function applyMusic(pack: Types.SeasonPack)
	if music then
		music:Destroy()
		music = nil
	end
	if pack.musicId then
		local s = Instance.new("Sound")
		s.Name = "SeasonMusic"
		s.SoundId = pack.musicId
		s.Looped = true
		s.Volume = 0.35
		s.Parent = SoundService
		s:Play()
		music = s
	end
end

local function applyWeather(pack: Types.SeasonPack)
	if weatherPart then
		weatherPart:Destroy()
		weatherPart = nil
	end
	local w = WEATHER[pack.weather]
	if not w then
		return
	end
	-- An invisible emitter that follows the camera so weather is always local.
	local p = Instance.new("Part")
	p.Name = "SeasonWeather"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.new(120, 1, 120)
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(w.color)
	e.Rate = w.rate
	e.Speed = w.speed
	e.Lifetime = NumberRange.new(6, 9)
	e.Size = NumberSequence.new(w.size)
	e.EmissionDirection = Enum.NormalId.Bottom
	e.SpreadAngle = Vector2.new(15, 15)
	e.Parent = p
	p.Parent = Workspace
	weatherPart = p
end

local function apply(pack: Types.SeasonPack)
	applyLighting(pack)
	applyMusic(pack)
	applyWeather(pack)
end

function SeasonVisualsController.init()
	ClientState.SeasonChanged:Connect(apply)
end

function SeasonVisualsController.start()
	apply(ClientState.season)
	-- Keep the weather emitter above the player.
	local player = Players.LocalPlayer
	while true do
		task.wait(0.5)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if weatherPart and root then
			weatherPart.Position = root.Position + Vector3.new(0, 40, 0)
		end
	end
end

return SeasonVisualsController
