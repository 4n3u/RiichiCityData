-- 取反
local CInverterDecorator = treeclass("CInverterDecorator", CTreeDecorator)

CInverterDecorator.base = CTreeDecorator

function CInverterDecorator.OnStart(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
end

function CInverterDecorator.OnChildExcuted(self, eStatus)
	if eStatus == TreeConst.TaskStatus.Success then
		self.eStatus = TreeConst.TaskStatus.Failure
	elseif eStatus == TreeConst.TaskStatus.Failure then
		self.eStatus = TreeConst.TaskStatus.Success
	else
		self.eStatus = eStatus
	end
	return self.eStatus
end

return CInverterDecorator