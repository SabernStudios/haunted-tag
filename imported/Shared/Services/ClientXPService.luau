-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- Player
local player = Players.LocalPlayer

-- PlayerGui
local playerGui = player:WaitForChild("PlayerGui")

local progressionGui = playerGui:WaitForChild("ProgressionGui")

local LevelFrame = progressionGui:WaitForChild("LevelFrame")
local LevelText = LevelFrame:WaitForChild("LevelText")

local XPBar = progressionGui:WaitForChild("XPBar")
local XPProgressionBar = XPBar:WaitForChild("ProgressionBar")

local XPText = progressionGui:WaitForChild("XPText")

-- Constants
local NO_LEVEL_XP_FILL_TIME = 3
local LEVEL_XP_FILL_TIME = 2

-- Variables
local xpAddQueue = {}
local isProcessingQueue = false

local currentLevel = 1
local currentXP = 0

-- Modules
local Modules = ReplicatedStorage.Shared.Modules

local XPModule = require(Modules.XPModule)

local ClientXPService = {}

function ClientXPService.AnimateNoLevelXP(self: ClientXPService, currentXP: number, remainingAddedXP: number, xpNextLevel: number)
    local percentFill = (currentXP + remainingAddedXP)/xpNextLevel

    -- Animate Bar Prep
    local fillTweenInfo = TweenInfo.new(NO_LEVEL_XP_FILL_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local fillTween = TweenService:Create(XPProgressionBar, fillTweenInfo, {Size = UDim2.fromScale(percentFill, 1)})

    -- Animate Text Prep
    local textIntAnimator = Instance.new("IntValue")
    textIntAnimator.Value = currentXP

    textIntAnimator.Changed:Connect(function(a0: number)
        XPText.Text = tostring(a0) .. "/" .. tostring(xpNextLevel)
    end)

    local textTweenInfo = TweenInfo.new(NO_LEVEL_XP_FILL_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local textTween = TweenService:Create(textIntAnimator, textTweenInfo, {Value = currentXP + remainingAddedXP})

    fillTween:Play()
    textTween:Play()

    textTween.Completed:Wait()
    textIntAnimator:Destroy()
end

function ClientXPService.AnimateLevel(self: ClientXPService, currentLevel: number, xpNextLevel: number, xpFollowingLevel: number)
    -- Animate Bar Prep
    local fillTweenInfo = TweenInfo.new(LEVEL_XP_FILL_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local fillTween = TweenService:Create(XPProgressionBar, fillTweenInfo, {Size = UDim2.fromScale(1, 1)})

    -- Animate Text Prep
    local textIntAnimator = Instance.new("IntValue")

    textIntAnimator.Changed:Connect(function(a0: number)
        XPText.Text = tostring(a0) .. "/" .. tostring(xpNextLevel)
    end)

    local textTweenInfo = TweenInfo.new(LEVEL_XP_FILL_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local textTween = TweenService:Create(textIntAnimator, textTweenInfo, {Value = xpNextLevel})

    fillTween:Play()
    textTween:Play()

    textTween.Completed:Wait()
    textIntAnimator:Destroy()

    XPProgressionBar.Size = UDim2.fromScale(0, 1)
    XPText.Text = tostring(0) .. "/" .. tostring(xpFollowingLevel)
    LevelText.Text = tostring(currentLevel + 1)
end

function ClientXPService.AnimateToLevel(self: ClientXPService, level: number): number
    if currentLevel >= level then
        return 0
    end

    local xpConsumed = XPModule.XPFromLevelToLevel(currentLevel, level) - currentXP

    while currentLevel < level do
        local xpToNextLevel = XPModule.GetXPForLevel(currentLevel+1)
        local xpToNextNextLevel = XPModule.GetXPForLevel(currentLevel+2)

        self:AnimateLevel(currentLevel, xpToNextLevel, xpToNextNextLevel)

        currentLevel += 1
        currentXP = 0
    end

    return xpConsumed
end

function ClientXPService.AddXP(self: ClientXPService, xp: number)
    local remainingXPPool = xp
    local flatLevel = XPModule.CalculateToLevel(currentLevel, currentXP, remainingXPPool)
    
    local xpConsumed = self:AnimateToLevel(flatLevel)

    remainingXPPool -= xpConsumed

    if remainingXPPool > 0 then
        self:AnimateNoLevelXP(currentXP, remainingXPPool, XPModule.GetXPForLevel(currentLevel+1))

        currentXP += remainingXPPool
    end
end

function ClientXPService.AddXPToQueue(self: ClientXPService, xp: number)
    if #xpAddQueue == 0 and isProcessingQueue == false then
        isProcessingQueue = true
        table.insert(xpAddQueue, xp)

        while #xpAddQueue > 0 do
            local xpCount = xpAddQueue[1]
            self:AddXP(xpCount)
            table.remove(xpAddQueue, 1)
        end

        isProcessingQueue = false
    else
        table.insert(xpAddQueue, xp)
    end
end

type ClientXPService = typeof(ClientXPService) & {

}

return ClientXPService