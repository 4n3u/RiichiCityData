-- 返回失败
local CReturnFailureDecorator = treeclass("CReturnFailureDecorator", CTreeDecorator)

CReturnFailureDecorator.base = CTreeDecorator

function CReturnFailureDecorator.OnStart(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
end

function CReturnFailureDecorator.OnChildExcuted(self, eStatus)
	self.eStatus = TreeConst.TaskStatus.Failure
	return self.eStatus
end

return CReturnFailureDecorator