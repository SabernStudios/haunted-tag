-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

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

-- Constants
local TASK_UPDATE_TIME = 2.2
local TASK_UPDATE_TWEEN = TweenInfo.new(TASK_UPDATE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local TASK_COMPLETE_TIME = 1.5
local TASK_COMPLETE_TWEEN = TweenInfo.new(TASK_COMPLETE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local TASK_COMPLETED_TEXT = "Ready to Claim"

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
	
	taskPresetClone.Name = layoutOrder
	taskPresetClone.TaskText.Text = taskName
	taskPresetClone.LayoutOrder = layoutOrder or 0

	taskPresetClone.UnfinishedFinished.Interactable = finished or false

	for typ, amount in rewards do
		local rewardPresetClone = rewardPreset:Clone()

		rewardPresetClone.Name = typ
		rewardPresetClone.RewardIcon.ImageContent = iconDict[typ]
		rewardPresetClone.RewardAmount.Text = tostring(amount)

		rewardPresetClone.Parent = taskPresetClone.RewardsFrame
	end
	
	taskPresetClone.Parent = taskFrame
	
	return taskPresetClone
end

function TaskGuiModule.UpdateTask(index: number, taskProgress: number, totalProgressNeeded: number)
	local taskSlot = taskFrame:WaitForChild(index)

	local progressFrame = taskSlot:WaitForChild("ProgressionFrame")
	local progressFill = progressFrame:WaitForChild("ProgressionFill")

	local progressTween = TweenService:Create(progressFill, TASK_UPDATE_TWEEN, {Size = UDim2.fromScale(taskProgress/totalProgressNeeded, 1)})

	progressTween:Play()

	progressTween.Completed:Wait()
end

function TaskGuiModule.CompleteTask(index: number)
	local taskSlot = taskFrame:WaitForChild(index)

	local progressFrame = taskSlot:WaitForChild("ProgressionFrame")
	local progressFill = progressFrame:WaitForChild("ProgressionFill")

	local progressTween = TweenService:Create(progressFill, TASK_COMPLETE_TWEEN, {Size = UDim2.fromScale(1, 1)})

	progressTween:Play()

	progressTween.Completed:Wait()

	local taskCompletedButton = taskSlot:FindFirstChild("UnfinishedFinished")

	if not taskCompletedButton then
		return
	end

	taskCompletedButton.Interactable = true

	local completionText = taskCompletedButton:FindFirstChild("CompletionText")

	completionText.Text = TASK_COMPLETED_TEXT
	taskCompletedButton.BackgroundColor3 = Color3.fromRGB(0, 230, 0)

	return taskCompletedButton
end

return TaskGuiModule