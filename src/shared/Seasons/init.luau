--!strict
-- Season registry. To add a season: create a pack module in this folder,
-- add it to ALL below, and (optionally) set FORCE_SEASON to test it early.
-- Nothing else in the game names a season directly.
local Types = require(script.Parent.Types)

local Classic = require(script.Classic)
local Winter = require(script.Winter)
local Sweetheart = require(script.Sweetheart)

-- Set to a season id (e.g. "Winter2026") to force it regardless of the date.
-- Leave nil in production so seasons switch on their own.
local FORCE_SEASON: string? = nil

-- The season shown when you press Play in Studio, so you can test the next
-- season before its start date. Live servers ignore this and use the dates.
local STUDIO_PREVIEW_SEASON: string? = "Winter2026"

local ALL: { Types.SeasonPack } = { Winter, Sweetheart }

local Seasons = {}

Seasons.Classic = Classic
Seasons.All = ALL
Seasons.STUDIO_PREVIEW = STUDIO_PREVIEW_SEASON

local function toUnix(d: { year: number, month: number, day: number }): number
	return DateTime.fromUniversalTime(d.year, d.month, d.day).UnixTimestamp
end

-- Pure: which pack is active at the given unix time (UTC).
function Seasons.activeAt(now: number, force: string?): Types.SeasonPack
	local wanted = force or FORCE_SEASON
	if wanted then
		for _, pack in ALL do
			if pack.id == wanted then
				return pack
			end
		end
		if wanted == Classic.id then
			return Classic
		end
	end
	for _, pack in ALL do
		local s, e = pack.startsAt, pack.endsAt
		if s and e and now >= toUnix(s) and now < toUnix(e) then
			return pack
		end
	end
	return Classic
end

function Seasons.byId(id: string): Types.SeasonPack?
	if id == Classic.id then
		return Classic
	end
	for _, pack in ALL do
		if pack.id == id then
			return pack
		end
	end
	return nil
end

return Seasons
