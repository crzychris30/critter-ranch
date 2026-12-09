--!strict
-- Critter Ranch client entry point: init() all controllers, then start() them.
local ClientState = require(script.ClientState)
local Controllers = script.Controllers

local ORDER =
	{ "SoundController", "SeasonVisualsController", "HudController", "TutorialController" }

local loaded = { ClientState = ClientState }
for _, name in ORDER do
	loaded[name] = (require :: any)(Controllers:WaitForChild(name))
end

ClientState.init()
for _, name in ORDER do
	if typeof(loaded[name].init) == "function" then
		loaded[name].init()
	end
end

for _, name in ORDER do
	if typeof(loaded[name].start) == "function" then
		task.spawn(loaded[name].start)
	end
end
task.spawn(ClientState.start)

print("[CritterRanch] client started")
