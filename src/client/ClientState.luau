--!strict
-- The client's copy of its own profile snapshot and the active season.
-- Display only: the server is the source of truth.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)
local Seasons = require(Shared.Seasons)
local Remotes = require(Shared.Remotes)

local ClientState = {}

ClientState.snapshot = nil :: Types.ProfileSnapshot?
ClientState.season = Seasons.Classic :: Types.SeasonPack

local changed = Instance.new("BindableEvent")
local seasonChanged = Instance.new("BindableEvent")
ClientState.Changed = changed.Event
ClientState.SeasonChanged = seasonChanged.Event

local function setSeason(id: string)
	ClientState.season = Seasons.byId(id) or Seasons.Classic
	seasonChanged:Fire(ClientState.season)
end

function ClientState.init()
	Remotes.event("ProfileUpdated").OnClientEvent:Connect(function(snap: Types.ProfileSnapshot)
		ClientState.snapshot = snap
		changed:Fire(snap)
	end)
	Remotes.event("SeasonChanged").OnClientEvent:Connect(setSeason)
end

function ClientState.start()
	local snap, seasonId = Remotes.fn("GetState"):InvokeServer()
	if seasonId then
		setSeason(seasonId)
	end
	if snap and not ClientState.snapshot then
		ClientState.snapshot = snap
		changed:Fire(snap)
	end
end

return ClientState
