-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Player
local player = Players.LocalPlayer

-- PlayerGui
local playerGui = player:WaitForChild("PlayerGui")

local currencyGui = playerGui:WaitForChild("CurrencyGui")

-- Modules
local Modules = ReplicatedStorage.Shared.Modules

local TaskGuiModule = require(Modules.TaskGuiModule)
local CurrencyGuiModule = require(Modules.CurrencyGuiModule)

-- Remotes (Functions)
local taskClaim = ReplicatedStorage.Shared.Remotes.TaskClaim

-- Constants
local REWARD_TRANSFER_TIME = 1.5

-- Custom Services
local Services = ReplicatedStorage.Shared.Services

local GuiButtonService = require(Services.GuiButtonService)

local ClientTaskService = {}

function ClientTaskService.Init(self: ClientTaskService)
	
end

function ClientTaskService.OnEvent(self: ClientTaskService, tag: string, payload: {})
	if tag == "DisplayTasks" then
		self:DisplayTasks(payload.TASKS)
	elseif tag == "TaskUpdated" then
		self:UpdateTask(payload.INDEX, payload.TASK_PROGRESS, payload.TOTAL_PROGRESS_NEEDED)
	elseif tag == "TaskCompleted" then
		self:CompleteTask(payload.INDEX)
	end
end

function ClientTaskService.DisplayTasks(self: ClientTaskService, taskList: {})
	if not taskList then
		return
	end

	TaskGuiModule.ClearTasks()
	
	for i = 1, 3 do
		task.wait()
		local taskItem = taskList[i]
		
		local taskName = taskItem["Name"]
		local taskData = taskItem["Payload"]
		
		TaskGuiModule.DisplayTask(taskName, taskData.Rewards, i)
	end
end

function ClientTaskService.UpdateTask(self: ClientTaskService, taskIndex: number, taskProgress: number, totalProgressNeeded: number)
	TaskGuiModule.UpdateTask(taskIndex, taskProgress, totalProgressNeeded)
end

function ClientTaskService.CompleteTask(self: ClientTaskService, taskIndex: number)
	if not taskIndex then
		return
	end

	if taskIndex > 3 or taskIndex < 1 then
		return
	end

	local taskCompletedButton: GuiButton = TaskGuiModule.CompleteTask(taskIndex)

	GuiButtonService:RegisterButton(taskCompletedButton)

	taskCompletedButton.MouseButton1Click:Connect(function()
		local success = taskClaim:InvokeServer(taskIndex)

		if success then
			taskCompletedButton.Interactable = false
			taskCompletedButton.BackgroundColor3 = Color3.fromRGB(27, 59, 17)

			local completedText = taskCompletedButton:FindFirstChild("CompletionText")

			if not completedText then
				return
			end

			completedText.Text = "Claimed"

			local taskFrame = taskCompletedButton.Parent

			if not taskFrame then
				return
			end

			local rewardsFrame = taskFrame:FindFirstChild("RewardsFrame")

			if not rewardsFrame then 
				return
			end

			for _, reward in rewardsFrame:GetChildren() do
				if reward:IsA("Frame") then
					if reward.Name == "Coins" then
						local rewardAmountText = reward:FindFirstChild("RewardAmount")
						local rewardIcon = reward:FindFirstChild("RewardIcon")

						if not rewardAmountText or not rewardAmountText:IsA("TextLabel") then
							continue
						end

						if not rewardIcon or not rewardIcon:IsA("ImageLabel") then
							continue
						end

						local rewardAmount = tonumber(rewardAmountText.Text)

						if rewardAmount < 0 then
							continue
						end

						-- Call to transfer coins automatically
						local relativePosition = rewardIcon.AbsolutePosition - currencyGui.AbsolutePosition

						local guiSize = currencyGui.AbsoluteSize

						local scaledPosition = UDim2.fromScale(relativePosition.X / guiSize.X, relativePosition.Y / guiSize.Y)

						task.spawn(function()
							CurrencyGuiModule.TransferCoins(rewardAmountText, rewardAmount, REWARD_TRANSFER_TIME, scaledPosition, 0.3)
						end)
					elseif reward.Name == "XP" then
						local rewardAmountText = reward:FindFirstChild("RewardAmount")
						local rewardIcon = reward:FindFirstChild("RewardIcon")

						if not rewardAmountText or not rewardAmountText:IsA("TextLabel") then
							continue
						end

						if not rewardIcon or not rewardIcon:IsA("ImageLabel") then
							continue
						end

						local rewardAmount = tonumber(rewardAmountText.Text)

						if rewardAmount < 0 then
							continue
						end

						-- Call to transfer coins automatically
						local relativePosition = rewardIcon.AbsolutePosition - currencyGui.AbsolutePosition

						local guiSize = currencyGui.AbsoluteSize

						local scaledPosition = UDim2.fromScale(relativePosition.X / guiSize.X, relativePosition.Y / guiSize.Y)

						task.spawn(function()
							local iconsNotVisible = true
							
							CurrencyGuiModule.TransferXP(rewardAmountText, rewardAmount, REWARD_TRANSFER_TIME, scaledPosition, 0.3, iconsNotVisible)
						end)
					end
				end
			end

			GuiButtonService:UnregisterButton(taskCompletedButton)
		end
	end)
end

type ClientTaskService = typeof(ClientTaskService) & {
	
}

return ClientTaskService
