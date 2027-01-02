-- Services
local Players = game:GetService("Players")
local SSS = game:GetService("ServerScriptService")

-- Packages
local Packages = SSS.Packages

local ProfileStore = require(Packages.ProfileStore)

-- Definitions
local Definitions = SSS.Definitions

local PlayerDataTemplate = require(Definitions.PlayerDataTemplate)

-- Constants
local PLAYER_DATA_KEY = "PlayerData"
local PLAYER_DATA_TEMPLATE = PlayerDataTemplate

-- Variables
local instancedPlayerDataStore = nil

local activePlayerProfiles = {}

local PlayerDataService = {}

function PlayerDataService.Init(self: PlayerDataService)
    instancedPlayerDataStore = ProfileStore.New(PLAYER_DATA_KEY, PLAYER_DATA_TEMPLATE)
end

function PlayerDataService.OnPlayerJoin(self: PlayerDataService, player: Player)
    if not player or not player:IsA("Player") then
        return
    end

    local userId = player.UserId

    if not userId or not (type(userId) == "number") then
        return
    end

    local profile = instancedPlayerDataStore:StartSessionAsync(tostring(userId))

    if not profile then
        return
    end

    profile:Reconcile()

    activePlayerProfiles[tostring(userId)] = profile
end

function PlayerDataService.OnPlayerLeave(self: PlayerDataService, player: Player)
    if not player or not player:IsA("Player") then
        return
    end

    local userId = player.UserId

    if not userId or not (type(userId) == "number") then
        return
    end
    
    local profile = activePlayerProfiles[tostring(userId)]

    if profile then
        profile:EndSession()
        activePlayerProfiles[player] = nil
    end
end

function PlayerDataService.GetData(self: PlayerDataService, player: Player)
    if not player or not player:IsA("Player") then
        return
    end

    local userId = player.UserId

    if not userId or not (type(userId) == "number") then
        return
    end

    local profile = activePlayerProfiles[tostring(userId)]

    if not profile or not profile:IsActive() then
        return nil
    end

    print(profile.Data)

    return profile.Data
end

function PlayerDataService.GetPlayerProfileFromCharacter(self: PlayerDataService, character: Model)
    if not character or not character:IsA("Model") then
        return
    end

    local player = Players:GetPlayerFromCharacter(character)

    if not player or not player:IsA("Player") then
        return
    end

    local userId = player.UserId

    if not userId or not (type(userId) == "number") then
        return
    end

    local profile = activePlayerProfiles[tostring(userId)]

    if not profile then
        return
    end

    return profile
end

function PlayerDataService.GetPlayerProfileFromPlayer(self: PlayerDataService, player: Player)
    if not player or not player:IsA("Player") then
        return
    end

    local userId = player.UserId

    if not userId or not (type(userId) == "number") then
        return
    end

    local profile = activePlayerProfiles[tostring(userId)]

    if not profile then
        return
    end

    return profile
end

function PlayerDataService.GetPlayerProfileFromUserId(self: PlayerDataService, userId: number)
    if not userId or not (type(userId) == "number") then
        return
    end

    local profile = activePlayerProfiles[tostring(userId)]

    if not profile then
        return
    end

    return profile
end

type PlayerDataService = typeof(PlayerDataService) & {

}

return PlayerDataService