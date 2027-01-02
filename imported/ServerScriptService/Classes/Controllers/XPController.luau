local XPController = {}
XPController.__index = XPController

function XPController.new(baseCharacter, data: XPData): XPController
	local self = setmetatable({}, XPController)

	self.CurrentXP = data.CurrentXP
	self.CurrentLevel = data.CurrentLevel
	
	return self
end

type XPData = {
	CurrentXP: number,
	CurrentLevel: number
}

type XPController = typeof(XPController) & {
	
}

return XPController
