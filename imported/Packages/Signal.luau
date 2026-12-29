local Signal = {}
Signal.__index = Signal

function Signal.new()
	local self = setmetatable({}, Signal)
	
	self._signal = Instance.new("BindableEvent")
	
	return self
end

function Signal:Connect(fn)
	return self._signal.Event:Connect(fn)
end

function Signal:Fire(...)
	self._signal:Fire(...)
end

function Signal:FireClient(player: Player, ...)
	if player then
		self._signal:FireClient(player, ...)
	else
		self._signal:Fire(...)
	end
end

function Signal:Destroy()
	self._signal:Destroy()
	self = nil
	
	return nil
end

return Signal
