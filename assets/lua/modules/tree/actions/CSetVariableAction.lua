local CSetVariableAction = treeclass("CSetVariableAction", CTreeAction)

CSetVariableAction.base = CTreeAction

function CSetVariableAction.ctor(self, sName, strVariableName, bVariable)
	CTreeAction.ctor(self, sName)
	
	self.strVariableName = strVariableName
	self.bVariable = bVariable
end

function CSetVariableAction.OnUpdate(self, dt)
	self.tree:SetVariable(self.strVariableName, self.bVariable)
	return TreeConst.TaskStatus.Success
end

return CSetVariableAction