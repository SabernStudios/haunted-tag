-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Remotes (Functions)
local taskClaim = ReplicatedStorage.Shared.Remotes.TaskClaim

-- Custom Services
local TaskService = require(script.Parent)

taskClaim.OnServerInvoke = function(player: Player, taskIndex: number)
    return TaskService:TryClaimTask(player, taskIndex)
end
