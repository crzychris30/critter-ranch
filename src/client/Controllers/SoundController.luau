--!strict
-- Plays named UI and game sounds from Config/Sounds. Unset sounds are silent.
local SoundService = game:GetService("SoundService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Sounds = require(Shared.Config.Sounds)

local SoundController = {}

local cache: { [string]: Sound } = {}

function SoundController.play(name: string)
	local id = Sounds[name]
	if not id then
		return
	end
	local sound = cache[name]
	if not sound then
		local s = Instance.new("Sound")
		s.Name = "Sfx_" .. name
		s.SoundId = id
		s.Volume = 0.6
		s.Parent = SoundService
		cache[name] = s
		sound = s
	end
	SoundService:PlayLocalSound(sound)
end

return SoundController
