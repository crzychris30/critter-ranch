--!strict
-- Stores how far a player got in the first-time tutorial. The client decides
-- what to show; the server only keeps the step so it survives rejoining.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local Validate = require(script.Parent.Parent.Util.Validate)

local TutorialService = {}

local MAX_STEP = 20
local limiter = RateLimiter.new(2, 4)

function TutorialService.init()
	Remotes.fn("SetTutorialStep").OnServerInvoke = function(player: Player, stepArg: unknown)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		local step = Validate.int(stepArg, 0, MAX_STEP)
		-- Steps only move forward (cosmetic, but keeps the data tidy).
		if not profile or not step or step <= profile.tutorialStep then
			return false
		end
		profile.tutorialStep = step
		StateService.markDirty(player)
		return true
	end
end

function TutorialService.start() end

return TutorialService
