-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

-- Constants
local validCategories = {
	"Playtime",
	"Powerup",
	"NoTags",
	"Currency",
	"Tags",
}

local difficultyOrder = {
	"Easy",
	"Medium",
	"Hard",
}

-- Variables

-- Definitions
local TaskDefinitions = require(ReplicatedStorage.Shared.Definitions.Tasks.TaskDefinitions)

-- Remotes
local taskEvent: RemoteEvent = ReplicatedStorage.Shared.Remotes.TaskEvent

-- Custom Services
local CharacterService = require(SSS.Services.CharacterService)
local CurrencyService = require(script.Parent.CurrencyService)
local XPService = require(script.Parent.XPService)

local TaskService = {}

function TaskService.Init(self: TaskService)

end

function TaskService.CreatePlayerTasks(self: TaskService, player: Player)
	local tasks = self:GenerateTasks()

	local character = CharacterService:GetCharacterFromPlayer(player)

	character.Task.DailyTasks = tasks
	
	taskEvent:FireClient(player, "DisplayTasks", {TASKS = tasks})
end

function TaskService.AddProgress(self: TaskService, player: Player, category: TaskCategory, amount: number)
	local characterObject = CharacterService:GetCharacterFromPlayer(player)

	if not table.find(validCategories, category) then return end

	for i, task: TaskObject in characterObject.Task.DailyTasks do
		if task.Payload.Category == category and not task.Payload.Completed then
			
			if task.Payload.CurrentProgress + amount < task.Payload.ProgressNeeded then -- Update Task Routing
				characterObject.Task.DailyTasks[i].Payload.CurrentProgress += amount

				taskEvent:FireClient(player, "TaskUpdated", {INDEX = i, TASK_PROGRESS = task.Payload.CurrentProgress, TOTAL_PROGRESS_NEEDED = task.Payload.ProgressNeeded})
			else -- Complete Task Routing
				characterObject.Task.DailyTasks[i].Payload.CurrentProgress = characterObject.Task.DailyTasks[i].Payload.ProgressNeeded
				characterObject.Task.DailyTasks[i].Payload.Completed = true

				taskEvent:FireClient(player, "TaskCompleted", {INDEX = i})
			end
		end
	end
end

function TaskService.GenerateTasks(self: TaskService, oldTasks: {}?)
	local relativeCategoryWeights = {}
	
	if oldTasks then
		local oldTaskCategories = self:GetCategoriesInTaskList(oldTasks)

		for _, category in validCategories do
			local weight = 1

			if table.find(oldTaskCategories, category) then
				weight = 0.4
			end

			relativeCategoryWeights[category] = weight
		end
	else
		for _, category in validCategories do
			local weight = 1
			
			relativeCategoryWeights[category] = weight
		end
	end
	
	local taskList = {}
	
	-- First task is easy, second medium, third difficult
	
	for i = 1, 3 do
		local randomCategory = self:GetRandomCategory(relativeCategoryWeights)
		
		local task = self:GetRandomTask(randomCategory, difficultyOrder[i])
		
		table.insert(taskList, task)
	end
	
	return taskList
end

function TaskService.GetRandomCategory(self: TaskService, taskWeights)
	local totalWeight = 0
	for _, weight in taskWeights do
		totalWeight += weight
	end
	
	local randomWeight = math.random() * totalWeight
	local currentWeight = 0
	
	for category, weight in taskWeights do
		currentWeight += weight
		if randomWeight <= currentWeight then
			return category
		end
	end
	
	return "Playtime"
end

function TaskService.GetRandomTask(self: TaskService, category: TaskCategory, difficulty: TaskDifficulty)
	local tasks = self:GetTasksOfCategory(category)
	
	local validTasks = {}
	
	for _, task in tasks do
		local taskName = task[1]
		local taskData = task[2]
		taskData["CurrentProgress"] = 0
		taskData["Completed"] = false
		taskData["Claimed"] = false
		if taskData.Difficulty == difficulty then
			table.insert(validTasks, {Name = taskName, Payload = taskData})
		end
	end
	
	if #validTasks == 0 then
		for _, entry in tasks do
			table.insert(validTasks, {Name = entry[1], Payload = entry[2]})
    	end
	end
	
	local task = validTasks[math.random(1, #validTasks)]
	
	return task
end

function TaskService.GetCategoriesInTaskList(self: TaskService, oldTasks)
	local categories = {}
	
	for _, task in oldTasks do
		table.insert(categories, task.Category)
	end
	
	return categories
end

function TaskService.GetTasksOfCategory(self: TaskService, category: TaskCategory)
	local tasks = {}
	
	for taskName, task in pairs(TaskDefinitions) do
		if task.Category == category then
			table.insert(tasks, {taskName, task})
		end
	end
	
	return tasks
end

function TaskService.GetTasksOfDifficulty(self: TaskService, difficulty: TaskDifficulty)
	local tasks = {}
	
	for _, task in TaskDefinitions do
		if task.Difficulty == difficulty then
			table.insert(tasks, task)
		end
	end
	
	return tasks
end

function TaskService.TryClaimTask(self: TaskService, player: Player, taskIndex: number)
	if not player or not player:IsA("Player") then
		return
	end

	if not table.find(Players:GetPlayers(), player) then
		return
	end

	if not taskIndex or not (type(taskIndex) == "number") then
		return
	end

	if taskIndex < 1 or taskIndex > 3 then
		return
	end

	local characterObject = CharacterService:GetCharacterFromPlayer(player)

	local dailies = characterObject.Task.DailyTasks

	local dailyTask: TaskObject = dailies[taskIndex]

	if dailyTask.Payload.Completed == false then
		warn("[TASK_SERVICE]: Error, task not completed yet.")
		return
	end

	if dailyTask.Payload.Claimed == true then
		warn("[TASK_SERVICE]: Error, task already claimed.")
		return
	end

	-- Collecting rewards server-side
	local rewards = dailyTask.Payload.Rewards

	for key, reward in rewards do
		if key == "Coins" then
			CurrencyService:TryAddCoins(player, reward)
		elseif key == "XP" then
			XPService:AddXP(player, reward)
		end
	end

	characterObject.Task.DailyTasks[taskIndex].Claimed = true

	return true
end

export type TaskService = typeof(TaskService) & {
	
}

type TaskCategory = "Playtime" | "Powerup" | "NoTags" | "Currency" | "Tags"
type TaskDifficulty = "Easy" | "Medium" | "Hard"

type TaskPayload = {
	Category: TaskCategory, 
	Claimed: boolean,
	Completed: boolean,
	CurrentProgress: number,
	Difficulty: TaskDifficulty,
	ProgressNeeded: number,
	Rewards: any
}

type TaskObject = {Name: string, Payload: TaskPayload}

return TaskService
