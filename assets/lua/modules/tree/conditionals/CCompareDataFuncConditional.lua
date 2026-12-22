local CCompareDataFuncConditional = treeclass("CCompareDataFuncConditional", CTreeConditional)

CCompareDataFuncConditional.base = CTreeConditional

function CCompareDataFuncConditional.ctor(self, sName, sFuncName, bVariable, eCompareType)
	CTreeConditional.ctor(self, sName)
	
	self.sFuncName = sFuncName
	self.bVariable = bVariable
	self.eCompareType = eCompareType or TreeConst.CompareType.EQU
end

function CCompareDataFuncConditional.OnUpdate(self, dt)
	local func = self:GetDataVariable(self.sFuncName)
	local value = func(self.tree.data)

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

return CCompareDataFuncConditional