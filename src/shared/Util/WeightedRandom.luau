--!strict
-- Pure weighted pick. Pass a Random so tests can seed it.

local WeightedRandom = {}

export type Entry<T> = { value: T, weight: number }

function WeightedRandom.pick<T>(entries: { Entry<T> }, rng: Random): T?
	local total = 0
	for _, e in entries do
		if e.weight > 0 then
			total += e.weight
		end
	end
	if total <= 0 then
		return nil
	end
	local roll = rng:NextNumber() * total
	for _, e in entries do
		if e.weight > 0 then
			roll -= e.weight
			if roll <= 0 then
				return e.value
			end
		end
	end
	return entries[#entries].value
end

return WeightedRandom
