-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- Constants
local BASE_COLLECTION_TIME = 1

-- Player
local player = Players.LocalPlayer

-- PlayerGui
local playerGui = player:WaitForChild("PlayerGui")

local currencyGui = playerGui:WaitForChild("CurrencyGui")
local coinFrame = currencyGui:WaitForChild("CoinFrame")
local coinDisplayIcon = coinFrame:WaitForChild("Icon")
local coinText = coinFrame:WaitForChild("Display")

-- Modules
local Modules = ReplicatedStorage.Shared.Modules
local GuiModule = require(Modules.GuiModule)

-- UI Presets
local uiPresets = ReplicatedStorage.Assets.UIPresets

-- Icons
local coinIcon = uiPresets.Icons.CoinIcon
local xpIcon = uiPresets.Icons.XPIcon

-- Variables
addToDict = {
    ["Coins"] = coinText,
}

iconDict = {
	["Coins"] = coinIcon,
}

endUDim2Dict = {
    ["Coins"] = coinDisplayIcon,
}

local CurrencyGuiModule = {}

function CurrencyGuiModule.TransferCoins(removeFromText: TextLabel, currencyMoved: number, collectionTime: number?, startUDim2: UDim2?, scale: number?)
    local rCollectionTime = collectionTime or BASE_COLLECTION_TIME

    local addTo = coinText

    local newIntValue = Instance.new("IntValue")
	newIntValue.Value = tonumber(addTo.Text)
	
	local newIntValue2 = Instance.new("IntValue")
	newIntValue2.Value = (tonumber(removeFromText.Text) or currencyMoved)
	
	local moneyTween1 = TweenService:Create(newIntValue, TweenInfo.new(rCollectionTime+1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Value = newIntValue.Value + currencyMoved})
	local moneyTween2 = TweenService:Create(newIntValue2, TweenInfo.new(rCollectionTime+1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Value = newIntValue2.Value - currencyMoved})
	
	newIntValue.Changed:Connect(function()
		addTo.Text = newIntValue.Value
	end)
	
	newIntValue2.Changed:Connect(function()
		removeFromText.Text = newIntValue2.Value
	end)
	
	for i = 1, 50 do
        local template = coinIcon

		task.spawn(function()
			local templateClone = template:Clone()
			templateClone.Parent = currencyGui

			if scale then
				templateClone.Size = GuiModule.ConvertMultipliedUDim2(templateClone.Size, scale)
			end
				
			GuiModule.BezierObject(templateClone, startUDim2 or UDim2.new(0.563, 0, 0.842, 0), UDim2.new(0.911, 0, 0.022, 0), (collectionTime or BASE_COLLECTION_TIME))
				
			templateClone:Destroy()
		end)
		
		task.wait(0.01)
		
		if i == 1 then
			moneyTween1:Play()
			moneyTween2:Play()
		end
	end
	
	moneyTween2.Completed:Wait()
	
	newIntValue:Destroy()
	newIntValue2:Destroy()
end

function CurrencyGuiModule.TransferXP(removeFromText: TextLabel, currencyMoved: number, collectionTime: number?, startUDim2: UDim2?, scale: number?, iconsNotVisible: boolean?)
	local rCollectionTime = collectionTime or BASE_COLLECTION_TIME
	
	local newIntValue = Instance.new("IntValue")
	newIntValue.Value = (tonumber(removeFromText.Text) or currencyMoved)
	
	local xpTween = TweenService:Create(newIntValue, TweenInfo.new(rCollectionTime+1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Value = newIntValue.Value - currencyMoved})
	
	newIntValue.Changed:Connect(function()
		removeFromText.Text = newIntValue.Value
	end)

	if iconsNotVisible then
		xpTween:Play()
	else
		for i = 1, 50 do
			local template = xpIcon

			task.spawn(function()
				local templateClone = template:Clone()
				templateClone.Parent = currencyGui

				if scale then
					templateClone.Size = GuiModule.ConvertMultipliedUDim2(templateClone.Size, scale)
				end
					
				GuiModule.BezierObject(templateClone, startUDim2 or UDim2.new(0.563, 0, 0.842, 0), UDim2.new(0.291, 0, 0.943, 0), (collectionTime or BASE_COLLECTION_TIME))
					
				templateClone:Destroy()
			end)
			
			task.wait(0.01)
			
			if i == 1 then
				xpTween:Play()
			end
		end
	end

	xpTween.Completed:Wait()
	
	newIntValue:Destroy()
end

return CurrencyGuiModule