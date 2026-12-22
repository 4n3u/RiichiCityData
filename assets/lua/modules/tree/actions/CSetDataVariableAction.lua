local CSetDataVariableAction = treeclass("CSetDataVariableAction", CTreeAction)

CSetDataVariableAction.base = CTreeAction

function CSetDataVariableAction.ctor(self, sName, strVariableName, variable, bIsFunc)
	CTreeAction.ctor(self, sName)
	
	self.strVariableName = strVariableName
	self.variable = variable
	self.bIsFunc = bIsFunc
end

function CSetDataVariableAction.OnUpdate(self, dt)
	if self.bIsFunc then
		self.tree:SetDataVariable(self.strVariableName, self.variable())
	else
		self.tree:SetDataVariable(self.strVariableName, self.variable)
	end
	return TreeConst.TaskStatus.Success
end

return CSetDataVariableAction