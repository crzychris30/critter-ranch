--!strict
-- Every remote in the game, defined once. The server creates them; clients
-- wait for them. Never create remotes anywhere else.
local RunService = game:GetService("RunService")

local FUNCTIONS = {
	"HatchEgg", -- (eggId: string) -> HatchResult
	"PlaceCritter", -- (critterId: string, pen: number, slot: number)
	"RemoveCritter", -- (pen: number, slot: number)
	"SellCritter", -- (critterId: string)
	"BuyPen", -- ()
	"FeedCritters", -- ()
	"Collect", -- ()
	"StartBreeding", -- (critterA: string, critterB: string)
	"ClaimBreeding", -- (slotIndex: number)
	"ClaimDaily", -- ()
	"GetState", -- () -> ProfileSnapshot, seasonId
	"ClaimQuest", -- (questId: string)
	"SetTutorialStep", -- (step: number)
	"VisitRanch", -- (userId: number) teleports you to that ranch; 0 = home
	"LikeRanch", -- (userId: number) once per ranch per day
	"BuyShopItem", -- (itemId: string) season token shop
	"GetLeaderboards", -- () -> { coins: {Entry}, likes: {Entry} }
	"DevCommand", -- (command: string) Studio only; refused on live servers
}

local EVENTS = {
	"ProfileUpdated", -- server -> client: ProfileSnapshot
	"SeasonChanged", -- server -> client: seasonId
	"Notify", -- server -> client: message string
}

local FOLDER_NAME = "Remotes"

local Remotes = {}

local folder: Folder
if RunService:IsServer() then
	local existing = script.Parent:FindFirstChild(FOLDER_NAME)
	folder = if existing and existing:IsA("Folder") then existing else Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in FUNCTIONS do
		if not folder:FindFirstChild(name) then
			local rf = Instance.new("RemoteFunction")
			rf.Name = name
			rf.Parent = folder
		end
	end
	for _, name in EVENTS do
		if not folder:FindFirstChild(name) then
			local re = Instance.new("RemoteEvent")
			re.Name = name
			re.Parent = folder
		end
	end
	folder.Parent = script.Parent
else
	folder = script.Parent:WaitForChild(FOLDER_NAME) :: Folder
end

function Remotes.fn(name: string): RemoteFunction
	assert(table.find(FUNCTIONS, name), "Unknown remote function " .. name)
	return folder:WaitForChild(name) :: RemoteFunction
end

function Remotes.event(name: string): RemoteEvent
	assert(table.find(EVENTS, name), "Unknown remote event " .. name)
	return folder:WaitForChild(name) :: RemoteEvent
end

return Remotes
