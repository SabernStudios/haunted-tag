local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

-- Controller Data
local controllerDataTable = {}

-- Classes
local BaseCharacterClass = require(SSS.Classes.Character.BaseCharacterClass)

-- Packages
local Packages = ReplicatedStorage.Packages
local StringUtils = require(Packages.StringUtils)

-- Custom Services
local CharacterService = require(SSS.Services.CharacterService)
local PlaytimeService = require(SSS.Services.PlaytimeService)
local RoundService = require(SSS.Services.RoundService)
local TaskService = require(SSS.Services.TaskService)
local TagService = require(SSS.Services.TagService)
local XPService = require(SSS.Services.XPService)

local function onPlayerAdded(player: Player)
	local character = player.Character or player.CharacterAdded:Wait()
	
	BaseCharacterClass.new({
		name = player.Name,
		character = character,
	})

	TaskService:CreatePlayerTasks(player)
	
	--RoundService:SpawnPlayerInLobby(player)
end

Players.PlayerAdded:Connect(function(player: Player)
	onPlayerAdded(player)
	
	player.CharacterAdded:Connect(function(character: Model)
		local newControllerData
		if controllerDataTable[player] then
			newControllerData = controllerDataTable[player]
			newControllerData[player] = nil
		else
			newControllerData = {}
			controllerDataTable[player] = newControllerData
		end
		BaseCharacterClass.new({
			name = player.Name,
			character = character,
			controllerData = newControllerData
		})
	end)
	
	player.CharacterRemoving:Connect(function(character: Model)
		local controllerData = CharacterService:GetCharacterFromCharacter(character):GetControllerData()
		controllerDataTable[player] = controllerData
		CharacterService:UnregisterCharacter(character)
		
		if TagService:GetIsTagger(player) then
			TagService:RemoveTagger(player)
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player: Player)
	table.remove(CharacterService.Characters, table.find(CharacterService.Characters, player))
	
	if TagService:GetIsTagger(player) then
		TagService:RemoveTagger(player)
	end
	-- TODO: Save data
end)

-- Added wait time in order to debug menus

task.wait(5)

PlaytimeService:Init()

-- XPService:AddXP(Players.ninjishua, 500)

-- Blanket approach to test how client completion looks
TaskService:AddProgress(Players.ninjishua, "Playtime", 250)
TaskService:AddProgress(Players.ninjishua, "Currency", 500)
TaskService:AddProgress(Players.ninjishua, "Powerup", 20)
TaskService:AddProgress(Players.ninjishua, "Tags", 10)
TaskService:AddProgress(Players.ninjishua, "NoTags", 5)

-- RoundService:StartRound()
