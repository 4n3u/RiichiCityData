-- 直到失败返回失败
local CUntilFailureDecorator = treeclass("CUntilFailureDecorator", CTreeDecorator)

CUntilFailureDecorator.base = CTreeDecorator

function CUntilFailureDecorator.OnStart(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
end

function CUntilFailureDecorator.OnChildExcuted(self, eStatus)
	if eStatus == TreeConst.TaskStatus.Failure then
		self.eStatus = eStatus
	else
		self.eStatus = TreeConst.TaskStatus.Running
	end
	return self.eStatus
end

return CUntilFailureDecorator