-- Services
local Players = game:GetService("Players")
local SSS = game:GetService("ServerScriptService")

-- Constants
local TICK_TIME = 1/20

local SECONDS_TO_TICK_CONVERSION = 1/TICK_TIME

local MINUTES_TO_SECONDS_CONVERSION = 60

-- Variables
local processRegistrar = {}

-- Custom Services
local Services = SSS.Services

local TaskService = require(Services.TaskService)

local TimeService = {}

function TimeService.Init(self: TimeService)
    
end

function TimeService.AddProcess(self: TimeService, tag: string, interval: number, func: any, intervalType: TimeIntervalType?)
    if processRegistrar[tag] then
        return
    end

    local intervalTypeUsed = "TICKS"

    if intervalType then
        intervalTypeUsed = intervalType
    end

    local intervalTimeUsed = interval

    if intervalTypeUsed == "TICKS" then -- The case for seconds not shown as it is the default setting
        intervalTimeUsed = interval * TICK_TIME
    elseif intervalTypeUsed == "MINUTES" then
        intervalTimeUsed = interval * MINUTES_TO_SECONDS_CONVERSION
    end

    processRegistrar[tag] = task.spawn(function()
        while true do
            func()

            task.wait(intervalTimeUsed)
        end
    end)
end

function TimeService.CancelTask(self: TimeService, tag: string)
    local thread = processRegistrar[tag]

    if not thread then
        return
    end

    task.cancel(processRegistrar[tag])
    processRegistrar[tag] = nil
end

type TimeIntervalType = "TICKS" | "SECONDS" | "MINUTES"

type TimeService = typeof(TimeService) & {

}

return TimeService