-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Player
local player = Players.LocalPlayer

-- PlayerGui
local playerGui = player:WaitForChild("PlayerGui")

local taskGui = playerGui:WaitForChild("TaskGui")
local taskFrame = taskGui:WaitForChild("TaskFrame")

-- UI Presets
local uiPresets = ReplicatedStorage.Assets.UIPresets

local taskPreset = uiPresets.Task.Task
local rewardPreset = uiPresets.Task.Reward

-- Icons
local coinIcon = uiPresets.Icons.CoinIcon
local xpIcon = uiPresets.Icons.XPIcon

iconDict = {
	["Coins"] = coinIcon.ImageContent,
	["XP"] = xpIcon.ImageContent,
}

local TaskGuiModule = {}

function TaskGuiModule.ClearTasks()
	for _, child in taskFrame:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

function TaskGuiModule.DisplayTask(taskName: string, rewards: {}, layoutOrder: number?, finished: boolean?)
	local taskPresetClone = taskPreset:Clone()
	
	taskPresetClone.Name = taskName
	taskPresetClone.TaskText.Text = taskName
	taskPresetClone.LayoutOrder = layoutOrder or 0

	taskPresetClone.UnfinishedFinished.Interactable = finished or false

	for typ, amount in rewards do
		local rewardPresetClone = rewardPreset:Clone()

		rewardPresetClone.RewardIcon.ImageContent = iconDict[typ]
		rewardPresetClone.RewardAmount.Text = tostring(amount)

		rewardPresetClone.Parent = taskPresetClone.RewardsFrame
	end
	
	taskPresetClone.Parent = taskFrame
	
	return taskPresetClone
end

function TaskGuiModule.UpdateTask()
end

return TaskGuiModule