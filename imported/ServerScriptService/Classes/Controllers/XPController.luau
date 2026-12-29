-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local XPController = {}
XPController.__index = XPController

function XPController.new(): XPController
	local self = setmetatable({}, XPController)

	self.CurrentXP = 0
	self.CurrentLevel = 1
	
	return self
end

type XPController = typeof(XPController) & {
	
}

return XPController
