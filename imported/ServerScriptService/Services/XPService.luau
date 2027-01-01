-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

-- Remotes
local Remotes = ReplicatedStorage.Shared.Remotes

local XPRemote = Remotes.XP

-- Modules
local Modules = ReplicatedStorage.Shared.Modules

local XPModule = require(Modules.XPModule)

-- Custom Services
local Services = SSS.Services

local CharacterService = require(Services.CharacterService)

local XPService = {}

function XPService.AddXP(self: XPService, player: Player, xpAmount: number, dataReloading: booelan?)
    if not table.find(Players:GetPlayers(), player) then return end
    if xpAmount < 0 then return end

    local characterObject = CharacterService:GetCharacterFromPlayer(player)
    print(characterObject.Character)

    local xpController = characterObject.XP

    local currentLevel = xpController.CurrentLevel
    local currentXP = xpController.CurrentXP

    local remainingXPPool = xpAmount
    local flatLevel = XPModule.CalculateToLevel(currentLevel, currentXP, remainingXPPool)
    local xpConsumed = XPModule.XPFromLevelToLevel(currentLevel, flatLevel) - currentXP

    remainingXPPool -= xpConsumed

    if xpController.CurrentLevel ~= flatLevel then
        xpController.CurrentXP = 0
    end
    
    xpController.CurrentLevel = flatLevel

    if remainingXPPool > 0 then
        xpController.CurrentXP = remainingXPPool
    end

    if dataReloading then
        
    else
        XPRemote:FireClient(player, xpAmount)
    end
end

type XPService = typeof(XPService) & {

}

return XPService