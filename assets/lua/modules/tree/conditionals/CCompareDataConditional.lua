local CCompareDataConditional = treeclass("CCompareDataConditional", CTreeConditional)

CCompareDataConditional.base = CTreeConditional

function CCompareDataConditional.ctor(self, sName, sVariableName, bVariable, eCompareType)
	CTreeConditional.ctor(self, sName)
	
	self.sVariableName = sVariableName
	self.bVariable = bVariable
	self.eCompareType = eCompareType or TreeConst.CompareType.EQU
end

function CCompareDataConditional.OnUpdate(self, dt)
	local value = self:GetDataVariable(self.sVariableName)

	local result
	if type(value) == "number" then
		if self.eCompareType == TreeConst.CompareType.EQU then
			result = value == self.bVariable
		elseif self.eCompareType == TreeConst.CompareType.NEQ then
			result = value ~= self.bVariable
		elseif self.eCompareType == TreeConst.CompareType.LSS then
			result = value < self.bVariable
		elseif self.eCompareType == TreeConst.CompareType.LEQ then
			result = value <= self.bVariable
		elseif self.eCompareType == TreeConst.CompareType.GTR then
			result = value > self.bVariable
		elseif self.eCompareType == TreeConst.CompareType.GEQ then
			result = value >= self.bVariable
		else
			result = false
		end
	else
		if self.eCompareType == TreeConst.CompareType.EQU then
			result = value == self.bVariable
		elseif self.eCompareType == TreeConst.CompareType.NEQ then
			result = value ~= self.bVariable
		else
			result = false
		end
	end

	return result and TreeConst.TaskStatus.Success or TreeConst.TaskStatus.Failure
end

return CCompareDataConditional