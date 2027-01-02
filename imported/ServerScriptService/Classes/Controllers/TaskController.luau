local TaskController = {}
TaskController.__index = TaskController

function TaskController.new(baseCharacter, data: TaskData?): TaskController
	local self = setmetatable({}, {__index = TaskController})
	
	self.DailyTasks = {
		
	}
	
	self.LastReset = 0 -- Based on unix time. If more than 24 hours, or 86400 seconds have 
	
	if data then
		self.DailyTasks = data.DAILY_TASKS
	else
		-- After having all data loaded, fire the client to update the owned character UI
		
	end
	
	return self
end

type TaskController = typeof(TaskController) & {
	
}

type TaskData = {
	DAILY_TASKS: any
}

return TaskController
