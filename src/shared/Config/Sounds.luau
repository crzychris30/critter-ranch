--!strict
-- Sound ids for game events. Leave an entry nil until you have a sound you
-- own or that is free to use (Creator Store audio marked as such). A nil
-- entry just plays nothing.

local Sounds: { [string]: string? } = {
	Click = nil, -- any UI button
	Collect = nil, -- banking coins
	Hatch = nil, -- egg cracks open
	HatchRare = nil, -- Rare or better hatched
	HatchMythic = nil, -- Legendary or Mythic hatched
	BreedDone = nil, -- baby born
	QuestDone = nil, -- quest reward claimed
	Purchase = nil, -- pen bought, feed bought
	Error = nil, -- something was refused
}

return Sounds
