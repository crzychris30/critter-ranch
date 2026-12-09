--!strict
-- Per-player token bucket. Call allow(player, key) before handling a remote.

local RateLimiter = {}
RateLimiter.__index = RateLimiter

export type RateLimiter = typeof(setmetatable(
	{} :: { rate: number, burst: number, buckets: { [Player]: { tokens: number, last: number } } },
	RateLimiter
))

function RateLimiter.new(perSecond: number, burst: number): RateLimiter
	local self = setmetatable({ rate = perSecond, burst = burst, buckets = {} }, RateLimiter)
	game:GetService("Players").PlayerRemoving:Connect(function(p)
		self.buckets[p] = nil
	end)
	return self
end

function RateLimiter.allow(self: RateLimiter, player: Player): boolean
	local now = os.clock()
	local b = self.buckets[player]
	if not b then
		b = { tokens = self.burst, last = now }
		self.buckets[player] = b
	end
	b.tokens = math.min(self.burst, b.tokens + (now - b.last) * self.rate)
	b.last = now
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

return RateLimiter
