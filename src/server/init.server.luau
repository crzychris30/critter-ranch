--!strict
-- Critter Ranch server entry point. Two-phase bootstrap: init() every
-- service (set up remotes and state, no yielding), then start() them
-- (connect events, start loops). The order matters: dependencies first.
local Services = script.Services

local ORDER = {
	"DataService",
	"PassService",
	"SeasonService",
	"StateService",
	"MonetizationService",
	"QuestService",
	"EconomyService",
	"RanchService",
	"EggService",
	"BreedingService",
	"ShopService",
	"WorldService",
	"SocialService",
	"TutorialService",
	"DevService",
}

local loaded = {}
for _, name in ORDER do
	local module = Services:FindFirstChild(name)
	assert(module and module:IsA("ModuleScript"), "Missing service " .. name)
	loaded[name] = (require :: any)(module)
end

for _, name in ORDER do
	local service = loaded[name]
	if typeof(service.init) == "function" then
		service.init()
	end
end

-- DataService starts last so every service is listening before the first
-- profile loads (in Studio without API access, profiles load instantly).
for _, name in ORDER do
	local service = loaded[name]
	if name ~= "DataService" and typeof(service.start) == "function" then
		task.spawn(service.start)
	end
end
task.spawn(loaded.DataService.start)

print("[CritterRanch] server started")
