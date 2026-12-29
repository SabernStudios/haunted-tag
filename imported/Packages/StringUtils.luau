local StringUtils = {}

function StringUtils.FormatTime(totalSeconds)
	totalSeconds = math.max(0, math.floor(totalSeconds))

	local minutes = math.floor(totalSeconds / 60)
	local seconds = totalSeconds % 60

	if minutes < 1 then
		return seconds .. "s"
	end

	return minutes .. "m " .. seconds .. "s"
end

-- Function found at https://www.tutorialspoint.com/lua/lua_split_string.htm
function StringUtils.Split(inputStr: string, delimeter: string?)
	local sep = delimeter

	-- if sep is null, set it as space
	if sep == nil then
    	sep = '%s'
	end
	-- define an array
	local t={}
	-- split string based on sep   
	for str in string.gmatch(inputStr, '([^'..sep..']+)') 
	do
    	-- insert the substring in table
		table.insert(t, str)
	end
	-- return the array
	return t
end

return StringUtils