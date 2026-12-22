-- 返回成功
local CReturnSuccessDecorator = treeclass("CReturnSuccessDecorator", CTreeDecorator)

CReturnSuccessDecorator.base = CTreeDecorator

function CReturnSuccessDecorator.OnStart(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
end

function CReturnSuccessDecorator.OnChildExcuted(self, eStatus)
	self.eStatus = TreeConst.TaskStatus.Success
	return self.eStatus
end

return CReturnSuccessDecorator