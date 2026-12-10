--!strict
-- Image ids for icons, keyed by asset key (see docs/ASSETS.md).
-- Upload <asset_key>_icon_v###.png in Studio (View > Asset Manager > Import),
-- right-click it > Copy Asset ID, and paste it here. Missing icons simply
-- fall back to text, so the game works with any subset filled in.
--
-- Critters use their species key (e.g. snowpuff_owl); eggs use their egg
-- name key (e.g. frost_egg); UI icons use ui_<name> (e.g. ui_coin).

local Icons: { [string]: string } = {
	-- Snowpuff Owl: upload snowpuff_owl_icon_v002.png (Drive > Transparent Icons),
	-- then replace this line with its id, e.g.
	-- snowpuff_owl = "rbxassetid://1234567890",
	-- frost_egg = "rbxassetid://0000000000",
	-- ui_coin = "rbxassetid://0000000000",
}

return table.freeze(Icons)
