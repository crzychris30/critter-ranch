--!strict
-- Visible gene values. Bred babies inherit one value per slot from a parent.

return table.freeze({
	color = table.freeze({ "Cream", "Cocoa", "Sky", "Mint", "Peach", "Lilac", "Midnight" }),
	pattern = table.freeze({ "Plain", "Spots", "Stripes", "Patches", "Stars" }),
	size = table.freeze({ "Small", "Medium", "Large" }),
	accessory = table.freeze({ "None", "Bow", "Scarf", "Leaf", "Bell" }),
})
