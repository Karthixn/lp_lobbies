Utils = {}

-- Generate random invite code
function Utils.CreateCode(len)
    local chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    local out = {}
    for i = 1, (len or 6) do
        local rand = math.random(#chars)
        out[i] = chars:sub(rand, rand)
    end
    return table.concat(out)
end

-- Simple counter for buckets (2001, 2002, ...)
Utils.NextBucket = (function()
    local n = 2000
    return function()
        n = n + 1
        return n
    end
end)()
