--!strict
-- Small helpers for checking values that arrive from clients.

local Validate = {}

function Validate.int(v: unknown, min: number, max: number): number?
	if typeof(v) ~= "number" or v ~= v or v % 1 ~= 0 or v < min or v > max then
		return nil
	end
	return v :: number
end

function Validate.str(v: unknown, maxLen: number): string?
	if typeof(v) ~= "string" or #v == 0 or #v > maxLen then
		return nil
	end
	return v :: string
end

return Validate
