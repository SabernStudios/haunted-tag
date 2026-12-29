local ParameterUtils = {}

function ParameterUtils.insertParamIntoTable(tbl: {}, extraParameter): {}
	local newTable = {}
	
	for i, v in pairs(tbl) do
		newTable[i] = v
	end
	
	newTable[#tbl + 1] = extraParameter
	
	return newTable
end

return ParameterUtils
