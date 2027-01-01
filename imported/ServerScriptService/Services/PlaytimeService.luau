-- Services
local Players = game:GetService("Players")
local SSS = game:GetService("ServerScriptService")

-- Constants
local PLAYTIME_TRACK_INCREMENT = 15 -- Measured in seconds

-- Custom Services
local Services = SSS.Services

local TaskService = require(Services.TaskService)
local TimeService = require(Services.TimeService)

local PlaytimeService = {}

function PlaytimeTrackFunction()
    local playersInGame = Players:GetPlayers()

    for _, player in playersInGame do
        TaskService:AddProgress(player, "Playtime", PLAYTIME_TRACK_INCREMENT)
    end
end

function PlaytimeService.Init(self: PlaytimeService)
    TimeService:AddProcess("PlaytimeProcess", PLAYTIME_TRACK_INCREMENT, PlaytimeTrackFunction, "SECONDS")
end

type PlaytimeService = typeof(PlaytimeService) & {

}

return PlaytimeService