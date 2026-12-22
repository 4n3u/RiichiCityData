-- 选择
local CSelectorComposite = treeclass("CSelectorComposite", CTreeComposite)

CSelectorComposite.base = CTreeComposite

-- 多状态切换时不能仅限两个数量
-- function CSelectorComposite.MaxChildCount(self)
-- 	return 2
-- end

-- function CSelectorComposite.CheckChildCount(self)
-- 	if not self.base.CheckChildCount(self) or #self.lChildTaskList ~= self:MaxChildCount() then
-- 		return false
-- 	end
-- 	return true
-- end

-- function CSelectorComposite.OnChildExcuted(self, eStatus)
-- 	self.eStatus = eStatus
-- 	if eStatus == TreeConst.TaskStatus.Success then
-- 		self.eStatus = TreeConst.TaskStatus.Success
-- 	else
-- 		self.eStatus = TreeConst.TaskStatus.Running
-- 		self.iCurChildIndex = self.iCurChildIndex + 1
-- 	end
-- 	return self.eStatus
-- end

function CSelectorComposite.OnChildExcuted(self, eStatus)
    self.eStatus = eStatus
    if eStatus == TreeConst.TaskStatus.Failure then
        if self.iCurChildIndex ~= #self.lChildTaskList then
            self.iCurChildIndex = self.iCurChildIndex + 1
            self.eStatus = TreeConst.TaskStatus.Running
        end
    end
    return self.eStatus
end

function CSelectorComposite.OnConditionalAbort(self)
	self:OnEnd()
end

function CSelectorComposite.OnEnd(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
	self.iCurChildIndex = 1
end

return CSelectorComposite