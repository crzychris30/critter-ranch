--!strict
-- First-time tutorial: one hint banner at a time, driven by what the player
-- has actually done. The step is saved on the server so it survives rejoins.
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Remotes = require(Shared.Remotes)
local ClientState = require(script.Parent.Parent.ClientState)

local TutorialController = {}

local DONE = 5
local HINTS = {
	[0] = "Welcome to your ranch! Tap Eggs, then Hatch a Starter Egg.",
	[1] = "Your critter is making coins. Tap Collect to bank them!",
	[2] = "Great! Hatch 2 more critters to fill your pen.",
	[3] = "Open Critters, tap Breed on two of them, then breed them for a rare baby!",
	[4] = "Check Quests every day for free rewards. Have fun!",
}

local banner: TextLabel
local step = -1 -- unknown until the first snapshot
local lastUnbanked = 0
local sending = false

local function count(t: { [string]: any }): number
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

local function show()
	local text = HINTS[step]
	banner.Visible = text ~= nil
	banner.Text = text or ""
end

local function advance(to: number)
	if to <= step or sending then
		return
	end
	step = to
	show()
	sending = true
	task.spawn(function()
		Remotes.fn("SetTutorialStep"):InvokeServer(to)
		sending = false
	end)
	if to == 4 then
		task.delay(10, function()
			advance(DONE)
		end)
	end
end

local function onSnapshot(snap: Types.ProfileSnapshot)
	if snap.tutorialStep == 0 and step == DONE then
		step = 0 -- reset with the Studio "tutorial" dev button
		show()
	end
	if step < snap.tutorialStep then
		step = snap.tutorialStep
		show()
	end
	local critters = count(snap.critters)
	if step == 0 and critters >= 1 then
		advance(1)
	elseif step == 1 and (snap.autoCollect or snap.unbanked < lastUnbanked - 0.5) then
		advance(2)
	elseif step == 2 and critters >= 3 then
		advance(3)
	elseif step == 3 and #snap.breeding > 0 then
		advance(4)
	end
	lastUnbanked = snap.unbanked
end

function TutorialController.init()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Tutorial"
	gui.ResetOnSpawn = false
	banner = Instance.new("TextLabel")
	banner.Size = UDim2.fromScale(0.5, 0.06)
	banner.Position = UDim2.fromScale(0.25, 0.09)
	banner.BackgroundColor3 = Color3.fromRGB(255, 235, 120)
	banner.TextColor3 = Color3.fromRGB(60, 40, 10)
	banner.Font = Enum.Font.FredokaOne
	banner.TextScaled = true
	banner.Visible = false
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = banner
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.02, 0)
	pad.PaddingRight = UDim.new(0.02, 0)
	pad.Parent = banner
	banner.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	ClientState.Changed:Connect(onSnapshot)
end

return TutorialController
