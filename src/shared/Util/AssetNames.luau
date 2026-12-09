--!strict
-- Art asset naming convention (matches the files in the team's art folder):
--   <asset_key>_<kind>_v###.<ext>   e.g. snowpuff_owl_concept_v001.png
--   <asset_key>_metadata.json
-- kinds: concept, turnaround, icon, model, texture, idle, walk
-- The asset key is the species id in snake_case: "Snowpuff Owl" -> "snowpuff_owl".

local AssetNames = {}

function AssetNames.key(species: string): string
	local s = string.lower(species)
	s = string.gsub(s, "[^%w]+", "_")
	s = string.gsub(s, "^_+", "")
	s = string.gsub(s, "_+$", "")
	return s
end

-- e.g. AssetNames.file("Snowpuff Owl", "icon", 1, "png") -> "snowpuff_owl_icon_v001.png"
function AssetNames.file(species: string, kind: string, version: number, ext: string): string
	return string.format("%s_%s_v%03d.%s", AssetNames.key(species), kind, version, ext)
end

return AssetNames
