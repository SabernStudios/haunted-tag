-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Modules
local TaskGuiModule = require(ReplicatedStorage.Shared.Modules.TaskGuiModule)

-- Remotes (Functions)
local taskClaim = ReplicatedStorage.Shared.Remotes.TaskClaim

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

			GuiButtonService:UnregisterButton(taskCompletedButton)
		end
	end)
end

type ClientTaskService = typeof(ClientTaskService) & {
	
}

return ClientTaskService
