-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

-- Modules
local Modules = ReplicatedStorage.Shared.Modules

local XPModule = require(Modules.XPModule)

-- Custom Services
local Services = SSS.Services

local XPService = require(Services.XPService)

local XPController = {}
XPController.__index = XPController

function XPController.new(baseCharacter, data: {}?): XPController
	local self = setmetatable({}, XPController)

	self.CurrentXP = 0
	self.CurrentLevel = 1

	if data then
		self.CurrentXP = data.CURRENT_XP
		self.CurrentLevel = data.CURRENT_LEVEL

		local totalXP = 0
		totalXP += self.CurrentXP
		totalXP += XPModule.XPFromLevelToLevel(1, self.CurrentLevel)

		print(Players:GetPlayerFromCharacter(baseCharacter.Character))

		XPService:AddXP(Players:GetPlayerFromCharacter(baseCharacter.Character), totalXP, true)
	end
	
	return self
end

type XPController = typeof(XPController) & {
	
}

return XPController
