# Art asset naming

Every art file follows one pattern so code, Drive and Studio agree:

```
<asset_key>_<kind>_v###.<ext>
<asset_key>_metadata.json
```

Example for Snowpuff Owl:

```
snowpuff_owl_concept_v001.png
snowpuff_owl_turnaround_v001.png
snowpuff_owl_icon_v001.png
snowpuff_owl_model_v001.blend
snowpuff_owl_model_v001.fbx
snowpuff_owl_texture_v001.png
snowpuff_owl_idle_v001.fbx
snowpuff_owl_walk_v001.fbx
snowpuff_owl_metadata.json
```

- Source files live in the team art folder on Google Drive.
- **asset_key** is the species id in snake_case. Code converts it with
  `src/shared/Util/AssetNames.luau` (`"Snowpuff Owl"` becomes `snowpuff_owl`).
- **kind** is one of: concept, turnaround, icon, model, texture, idle, walk.
- **v###** starts at v001 and goes up by one for each new version. Never
  overwrite an old version.
- Models are built with the scripts in `tools/blender/` (run with Blender or the `bpy` Python package) and exported as FBX with their palette texture.
- In Studio, a finished critter Model goes in **ServerStorage > CritterModels**,
  named with just the asset key (for example `snowpuff_owl`).

## Asset keys for every critter

| Critter | Asset key | Rarity | Season |
| --- | --- | --- | --- |
| Puffbun | `puffbun` | Common | Year-round |
| Mossnib | `mossnib` | Common | Year-round |
| Pebblepaw | `pebblepaw` | Uncommon | Year-round |
| Dewdrop Newt | `dewdrop_newt` | Rare | Year-round |
| Clovercalf | `clovercalf` | Common | Year-round |
| Hopsprout | `hopsprout` | Uncommon | Year-round |
| Buzzlet | `buzzlet` | Rare | Year-round |
| Sunmane Pony | `sunmane_pony` | Epic | Year-round |
| Barkbadger | `barkbadger` | Uncommon | Year-round |
| Glimmermoth | `glimmermoth` | Rare | Year-round |
| Thornback Tortle | `thornback_tortle` | Epic | Year-round |
| Elder Stag | `elder_stag` | Legendary | Year-round |
| Lovebug | `lovebug` | Rare | Sweetheart |
| Cuddle Koala | `cuddle_koala` | Epic | Sweetheart |
| Rosewing | `rosewing` | Legendary | Sweetheart |
| Cupid Lynx | `cupid_lynx` | Mythic | Sweetheart |
| Snowpuff Owl | `snowpuff_owl` | Rare | Winter |
| Cocoa Cub | `cocoa_cub` | Epic | Winter |
| Frostfox | `frostfox` | Legendary | Winter |
| Jinglehorn | `jinglehorn` | Legendary | Winter |
| Aurora Seal | `aurora_seal` | Mythic | Winter |
