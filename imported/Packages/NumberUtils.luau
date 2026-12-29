NumberUtils = {}

function NumberUtils.RoundTo(x: number, decimals: number): number
    local factor = 10 ^ decimals
    return math.round(x * factor) / factor
end

return NumberUtils