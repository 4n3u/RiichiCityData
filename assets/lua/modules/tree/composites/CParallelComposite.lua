-- 并行
local CParallelComposite = treeclass("CParallelComposite", CTreeComposite)

CParallelComposite.base = CTreeComposite

function CParallelComposite.ctor(self, sName)
	CTreeComposite.ctor(self, sName)
	self.dChildStatus = {}
end

function CParallelComposite.CanExcuteParallel(self)
	return true
end

function CParallelComposite.OnChildStart(self, iRelativeChildIndex)
	self.iCurChildIndex = self.iCurChildIndex + 1
	if self.eStatus == TreeConst.TaskStatus.Inactive then
		self.eStatus = TreeConst.TaskStatus.Running
	end
end

function CParallelComposite.OnChildExcuted(self, eStatus, iRelativeChildIndex)
	if eStatus == TreeConst.TaskStatus.Failure then
		self.eStatus = TreeConst.TaskStatus.Failure
	end
	if self.eStatus == TreeConst.TaskStatus.Failure then
		return self.eStatus
	end
	self.dChildStatus[iRelativeChildIndex] = eStatus

	local bIsAllSuccess = true
	for i,v in ipairs(self.lChildTaskList) do
		if self.dChildStatus[i] ~= TreeConst.TaskStatus.Success then
			bIsAllSuccess = false
			break
		end
	end
	self.eStatus = bIsAllSuccess and TreeConst.TaskStatus.Success or TreeConst.TaskStatus.Running
	return self.eStatus
end

function CParallelComposite.OnConditionalAbort(self)
	self:OnEnd()
end

function CParallelComposite.OnEnd(self)
	self.eStatus = TreeConst.TaskStatus.Inactive
	self.dChildStatus = {}
	self.iCurChildIndex = 1
end

return CParallelComposite