-- Constants
local BASE_XP = 100
local GROWTH = 70
local EXPONENT = 0.65
local MAX_XP = 6000

local XPModule = {}

function XPModule.GetXPForLevel(level: number): number
    return math.min(
        MAX_XP,
        math.floor(BASE_XP + GROWTH * (level-2)^(EXPONENT + 0.5))
    )
end

function XPModule.XPFromLevelToLevel(level1: number, level2: number): number
    local totalXP = 0

    for i = level1+1, level2 do
        totalXP += XPModule.GetXPForLevel(i)
    end
    
    return totalXP
end

function XPModule.CalculateToLevel(currentLevel: number, currentXP: number, xpAmount: number)
    local remainingXPPool = xpAmount
    local levelAttained = currentLevel
    remainingXPPool -= (XPModule.GetXPForLevel(currentLevel+1) - currentXP)

    if remainingXPPool <= 0 then
        return levelAttained
    end

    levelAttained += 1

    while remainingXPPool > 0 do
        remainingXPPool -= XPModule.GetXPForLevel(levelAttained+1)
        
        if remainingXPPool < 0 then
            break
        end

        levelAttained += 1
    end

    return levelAttained
end

return XPModule