-- 直到成功返回成功
local CUntilSuccessDecorator = treeclass("CUntilSuccessDecorator", CTreeDecorator)

CUntilSuccessDecorator.base = CTreeDecorator

function CUntilSuccessDecorator.OnStart(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
end

function CUntilSuccessDecorator.OnChildExcuted(self, eStatus)
	if eStatus == TreeConst.TaskStatus.Success then
		self.eStatus = eStatus
	else
		self.eStatus = TreeConst.TaskStatus.Running
	end
	return self.eStatus
end

return CUntilSuccessDecorator