-- 顺序
local CSequenceComposite = treeclass("CSequenceComposite", CTreeComposite)

CSequenceComposite.base = CTreeComposite

function CSequenceComposite.OnChildExcuted(self, eStatus)
	self.eStatus = eStatus
	if eStatus == TreeConst.TaskStatus.Success and self.iCurChildIndex ~= #self.lChildTaskList then
		self.eStatus = TreeConst.TaskStatus.Running
		self.iCurChildIndex = self.iCurChildIndex + 1
	end
	return self.eStatus
end

function CSequenceComposite.OnConditionalAbort(self)
	self:OnEnd()
end

function CSequenceComposite.OnEnd(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
	self.iCurChildIndex = 1
end

return CSequenceComposite