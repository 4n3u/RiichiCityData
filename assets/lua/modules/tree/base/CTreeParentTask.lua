local CTreeParentTask = treeclass("CTreeParentTask", CTreeTask)

CTreeParentTask.base = CTreeTask

function CTreeParentTask.ctor(self, sName)
	CTreeTask.ctor(self, sName)

	self.lChildTaskList = {}
	self.iCurChildIndex = 1
	self.eStatus = TreeConst.TaskStatus.Inactive
end

function CTreeParentTask.GetStatus(self)
	return self.eStatus
end

function CTreeParentTask.MaxChildCount(self)
	return 100
end

function CTreeParentTask.CheckChildCount(self)
	return #self.lChildTaskList > 0
end

function CTreeParentTask.AddChild(self, task)
	if #self.lChildTaskList >= self:MaxChildCount() then
		logError("子节点数量过多")
	else
		table.insert(self.lChildTaskList, task)
	end
end

function CTreeParentTask.AddChildList(self, lTaskList)
	if #self.lChildTaskList + #lTaskList > self:MaxChildCount() then
		logError("子节点数量过多")
		return
	end
	
	for i,v in ipairs(lTaskList) do
		self:AddChild(v)
	end
end

------------ Runtime ------------
function CTreeParentTask.GetCurChildIndex(self)
	return self.iCurChildIndex
end

function CTreeParentTask.CanExcute(self)
	if self.eStatus == TreeConst.TaskStatus.Success or self.eStatus == TreeConst.TaskStatus.Failure then
		return false
	else
		return true
	end
end

function CTreeParentTask.OnChildStart(self, iRelativeChildIndex)

end

function CTreeParentTask.OnChildExcuted(self, eStatus)
	return eStatus
end
---------- Runtime End ----------

return CTreeParentTask