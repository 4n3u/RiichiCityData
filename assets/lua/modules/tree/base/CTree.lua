local dlist = require "Common/dlist"

local CTree = treeclass("CTree")

function CTree.ctor(self, sName, data)
	self:UpdateData(data)
	self.sName = sName or TreeConst.Empty

	self.dVariables = {}

	--树的状态
	self.eStatus = TreeConst.TreeStatus.None

	self.bIsRestartWhenComplete = false

	--行为树结构
	self.root = nil
	self.lTaskList = {} --val is Task
	self.lParentIndex = {} --val is int
	self.lChildrenIndex = {} --val is {int}
	self.lRelativeChildIndex = {1} --val is int
	self.lParentCompositeIndex = {} --val is int
	self.lChildConditionalIndex = {} --val is {int}

	--运行栈及评估条件
	self.lRunStack = {} --val is Stack<int> 这里用dlist代替 主需要遵循先进后出规则即可
	self.lConditionalReevaluate = {} --val is Reevaluate
	self.lConditionalReevaluateDic = {} --val is dictionary<index, Reevaluate>

	self:CreateTree()
end

function CTree.UpdateData(self, data)
	self.data = data
end

function CTree.CreateTree(self)

end

function CTree.IsDebug(self)
	return false
end

function CTree.GetDataVariable(self, key)
	return self.data[key]
end

function CTree.RunDataFunction(self, key, ...)
	if not self.data[key] then
		return nil
	end
	return self.data[key](self.data, ...)
end

function CTree.SetDataVariable(self, key, value)
	self.data[key] = value
end

function CTree.GetVariable(self, key)
	return self.dVariables[key]
end

function CTree.SetVariable(self, key, value)
	self.dVariables[key] = value
end

function CTree.GetReevaluate(self, index, eStatus, iStackIndex, iCompositeIndex, eAbortType)
	return {
		index = index or 0,
		eStatus = eStatus or TreeConst.TaskStatus.Inactive,
		iStackIndex = iStackIndex or 0,
		iCompositeIndex = iCompositeIndex or 0,
		eAbortType = eAbortType or TreeConst.AbortType.Both,
	}
end

function CTree.Init(self, task, iParentIndex, iCompositeIndex)
	task:Init(self)
	task:OnAwake()
	local iCurIndex = #self.lTaskList + 1

	table.insert(self.lTaskList, task) --赋值task的index
	table.insert(self.lParentIndex, iParentIndex) --可以找到其父亲的index
	table.insert(self.lParentCompositeIndex, iCompositeIndex) --可以找到是Composite类型且离自己最近的祖先的index，用于中断评估

	if task:CheckType(CTreeParentTask) then
		if not task:CheckChildCount() then
			logError(string.format("子节点数量过少 index:", iCurIndex))
			return
		end

		self.lChildrenIndex[iCurIndex] = {}
		self.lChildConditionalIndex[iCurIndex] = {}
		for i = 1, #task.lChildTaskList do
			table.insert(self.lRelativeChildIndex, i) --该task在其父亲中处于第几个
			table.insert(self.lChildrenIndex[iCurIndex], #self.lTaskList + 1) --可以找到其所有儿子的index
			if task:CheckType(CTreeComposite) then
				self:Init(task.lChildTaskList[i], iCurIndex, iCurIndex)
			else
				self:Init(task.lChildTaskList[i], iCurIndex, iCompositeIndex)
			end
		end
	elseif task:CheckType(CTreeConditional) then
		--可以找到是Conditional类型且离自己最近的子孙的index，用于中断评估
		table.insert(self.lChildConditionalIndex[self.lParentCompositeIndex[iCurIndex]], iCurIndex)
	end
end

function CTree.Enabled(self)
	if self.root == nil then
		logError("root is nil")
		return
	end
	if self.eStatus == TreeConst.TreeStatus.None then
		GameModules.TreeCtrl:AddTree(self)
		self:Init(self.root, 0, 0)
	elseif self.eStatus ~= TreeConst.TreeStatus.Disabled then
		return
	end
	self.eStatus = TreeConst.TreeStatus.Active
	table.insert(self.lRunStack, dlist.new())
	self:PushTask(1, 1)
end

function CTree.Disabled(self)
	if self.eStatus == TreeConst.TreeStatus.Disabled then
		return
	end
	self.eStatus = TreeConst.TreeStatus.Disabled
	--清空运行栈
	for iStackIndex = #self.lRunStack, 1, -1 do
		repeat
			if self.lRunStack[iStackIndex] == TreeConst.Empty then
				break
			end
			while self.lRunStack[iStackIndex] ~= TreeConst.Empty do
				self:PopTask(iStackIndex, TreeConst.TaskStatus.Inactive)
			end
		until(true)
	end
	self.lRunStack = {}

	--删除reevalute
    self.lConditionalReevaluate = {}
    self.lConditionalReevaluateDic = {}
end

function CTree.Pause(self)
	if self.eStatus ~= TreeConst.TreeStatus.Active then
		return
	end

	self.eStatus = TreeConst.TreeStatus.Pause
	for i,v in ipairs(self.lTaskList) do
		v:OnPause()
	end
end

function CTree.Restore(self)
	if self.eStatus ~= TreeConst.TreeStatus.Pause then
		return
	end

	self.eStatus = TreeConst.TreeStatus.Active
	for i,v in ipairs(self.lTaskList) do
		v:OnRestore()
	end
end

function CTree.Restart(self)
	self:Disabled()
	self:Enabled()
end

function CTree.AddRoot(self, task)
	self.root = task
end

------------ Runtime ------------

function CTree.Update(self, dt)
	--进入评估阶段，中断修改运行栈
	self:ConditionalReevaluate(dt)

	local eStatus
	if #self.lRunStack == 0 then
		return TreeConst.TaskStatus.Inactive
	end
	--遍历执行所有栈
	for i=#self.lRunStack, 1, -1 do
		repeat
			if self.lRunStack[i] == TreeConst.Empty then
				table.remove(self.lRunStack, i)
				break
			end
			eStatus = TreeConst.TaskStatus.Inactive
			while eStatus ~= TreeConst.TaskStatus.Running do
				if self.lRunStack[i] ~= TreeConst.Empty then
					eStatus = self:RunTask(self.lRunStack[i].peekBack(), i, dt)
				else
					break
				end
			end
		until(true)
	end
	return TreeConst.TaskStatus.Running
end

function CTree.ConditionalReevaluate(self, dt)
	for i=1, #self.lConditionalReevaluate do
		repeat
			local reevalute = self.lConditionalReevaluate[i]
			if reevalute == nil or reevalute.iCompositeIndex == 0 then
				break
			end
			local eStatus = self.lTaskList[reevalute.index]:OnUpdate(dt)
			if eStatus == reevalute.eStatus then
				break
			end
			--打断
			local bIsBreak = false
			for iStackIndex=1, #self.lRunStack do
				repeat
					if self.lRunStack[iStackIndex] == TreeConst.Empty then
						break
					end
					local iRunIndex = self.lRunStack[iStackIndex].peekBack()
					local iLcaIndex = self:LCA(reevalute.iCompositeIndex, iRunIndex)
					--只有在reevaluate打断链上的运行节点才能被打断
					if not self:IsParent(reevalute.iCompositeIndex, iLcaIndex) then
						break
					end
					--如果运行节点和reevaluate的conditional处于同一个并行节点的不同分支上，不能被打断
					if iStackIndex ~= reevalute.iStackIndex and self.lTaskList[self:LCA(reevalute.index, iRunIndex)]:CanExcuteParallel() then
						break
					end

					if reevalute.eAbortType == TreeConst.AbortType.LowerPriority and self.lParentCompositeIndex[reevalute.index] == self.lParentCompositeIndex[iRunIndex] then
						break
					end

					--更改运行栈
					while true do
						if self.lRunStack[iStackIndex] == TreeConst.Empty or self.lRunStack[iStackIndex].isEmpty() then
							break
						end
						iRunIndex = self.lRunStack[iStackIndex].peekBack()
						if iRunIndex == iLcaIndex then
							self.lTaskList[iLcaIndex]:OnConditionalAbort()
							break
						end
						self:PopTask(iStackIndex, TreeConst.TaskStatus.Inactive)
					end
					bIsBreak = true
				until(true)
			end

			if not bIsBreak then
				break
			end

			--删除同一个中断链且优先级较低的reevalute
			for j=#self.lConditionalReevaluate, i, -1 do
				local nextReevalute = self.lConditionalReevaluate[j]
				if self:IsParent(reevalute.iCompositeIndex, nextReevalute.index) then
					self.lConditionalReevaluateDic[nextReevalute.index] = nil
					table.remove(self.lConditionalReevaluate, j)
				end
			end

		until(true)
	end
end

function CTree.PushTask(self, iTaskIndex, iStackIndex)
	local task = self.lTaskList[iTaskIndex]
	local stack = self.lRunStack[iStackIndex]
	if stack == nil then
		return
	end

	if not stack.isEmpty() and stack.peekBack() == iTaskIndex then
		return
	end
	stack.pushBack(iTaskIndex)
	task:OnStart()
end

function CTree.PopTask(self, iStackIndex, eStatus)
	local stack = self.lRunStack[iStackIndex]
	if stack == nil then
		return
	end
	local iTaskIndex = stack.popBack()
	local task = self.lTaskList[iTaskIndex]

	if self.lParentIndex[iTaskIndex] ~= 0 then
		local parentTask = self.lTaskList[self.lParentIndex[iTaskIndex]]
		if parentTask:CanExcuteParallel() then
			parentTask:OnChildExcuted(eStatus, self.lRelativeChildIndex[iTaskIndex])
		else
			parentTask:OnChildExcuted(eStatus)
		end
	end

	--pop children stack
	for i = 1, #self.lRunStack do
		if i ~= iStackIndex and self.lRunStack[i] ~= TreeConst.Empty then
			while self.lRunStack[i] ~= TreeConst.Empty and self:IsParent(iTaskIndex, self.lRunStack[i].peekBack()) do
				self:PopTask(i, TreeConst.TaskStatus.Inactive)
			end
		end
	end

	--reevaluate
	local iParentCompositeIndex = self.lParentCompositeIndex[iTaskIndex]
	local parentComposite = self.lTaskList[iParentCompositeIndex]

	if task:CheckType(CTreeConditional) then
		if parentComposite ~= nil and parentComposite.eAbortType ~= TreeConst.AbortType.None and self.lConditionalReevaluateDic[iTaskIndex] == nil then
			local reevaluate = self:GetReevaluate(
				iTaskIndex,
				eStatus,
				iStackIndex,
				parentComposite.eAbortType == TreeConst.AbortType.LowerPriority and 0 or iParentCompositeIndex,
				parentComposite.eAbortType
			)
			table.insert(self.lConditionalReevaluate, reevaluate)
			self.lConditionalReevaluateDic[iTaskIndex] = reevaluate
		end
	elseif task:CheckType(CTreeComposite) then
		repeat
			if parentComposite == nil then
				break
			end

			--LowerPriority延迟指向
			if task.eAbortType == TreeConst.AbortType.LowerPriority then
				for i=1, #self.lChildConditionalIndex[iTaskIndex] do
					local reevalute = self.lConditionalReevaluateDic[self.lChildConditionalIndex[iTaskIndex][i]]
					if reevalute ~= nil then
						reevalute.iCompositeIndex = iTaskIndex
					end
				end
			end

			--指向自己的reevalute重新指向自己的父亲
			local lam_BothOrOther = function(tab, eAbortType)
				return tab.eAbortType == eAbortType or tab.eAbortType == TreeConst.AbortType.Both
			end

			for i=1, #self.lConditionalReevaluate do
				local reevalute = self.lConditionalReevaluate[i]
				if reevalute.iCompositeIndex == iTaskIndex then
					if lam_BothOrOther(task, TreeConst.AbortType.Self)
						and lam_BothOrOther(parentComposite, TreeConst.AbortType.Self)
						and lam_BothOrOther(reevalute, TreeConst.AbortType.Self)
						or lam_BothOrOther(task, TreeConst.AbortType.LowerPriority)
						and lam_BothOrOther(reevalute, TreeConst.AbortType.LowerPriority)
					then
						reevalute.iCompositeIndex = iParentCompositeIndex
						if reevalute.eAbortType == TreeConst.AbortType.Both then
							if task.eAbortType == TreeConst.AbortType.Self or parentComposite.eAbortType == TreeConst.AbortType.Self then
								reevalute.eAbortType = TreeConst.AbortType.Self
							elseif task.eAbortType == TreeConst.AbortType.LowerPriority or parentComposite.eAbortType == TreeConst.AbortType.LowerPriority then
								reevalute.eAbortType = TreeConst.AbortType.LowerPriority
							end
						end
					end
				end
			end

			--删除目前还指向自己的节点
			for i = #self.lConditionalReevaluate, 1, -1 do
				local reevalute = self.lConditionalReevaluate[i]
				if reevalute.iCompositeIndex == iTaskIndex then
					self.lConditionalReevaluateDic[reevalute.index] = nil
					table.remove(self.lConditionalReevaluate, i)
				end
			end
		until(true)
	end

	if stack.isEmpty() then
		self.lRunStack[iStackIndex] = TreeConst.Empty
	end
	task:OnEnd()
end

function CTree.RunTask(self, iTaskIndex, iStackIndex, dt)
	local task = self.lTaskList[iTaskIndex]
	if self.lRunStack[iStackIndex] == nil then
		return TreeConst.TaskStatus.Inactive
	end
	
	if self:IsDebug() then
		log(string.format("RunTask:%s", task.sName))
	end

	self:PushTask(iTaskIndex, iStackIndex)

	local eStatus = TreeConst.TaskStatus.Inactive

	if task:CheckType(CTreeParentTask) then
		eStatus = self:RunParentTask(iTaskIndex, iStackIndex, dt)
	else
		eStatus = task:OnUpdate(dt)
	end

	if eStatus ~= TreeConst.TaskStatus.Running then
		self:PopTask(iStackIndex, eStatus)
	end

	return eStatus
end

function CTree.RunParentTask(self, iTaskIndex, iStackIndex, dt)
	local task = self.lTaskList[iTaskIndex]
	local iCurRelChildIndex = -1
	local iPreRelChildIndex = -1
	while task:CanExcute() do
		iCurRelChildIndex = task:GetCurChildIndex()
		if iCurRelChildIndex == iPreRelChildIndex then
			return TreeConst.TaskStatus.Running
		end
		local iChildIndex = self.lChildrenIndex[iTaskIndex][iCurRelChildIndex]
		if iChildIndex == nil then
			break
		end
		--这个主要是为并行节点服务的
		--其他类型的节点都是儿子执行完毕主动通知父亲然后curChildIndex指向下个儿子
		--但是并行节点是所有儿子一开始都同时执行
		task:OnChildStart(iCurRelChildIndex)
		if task:CanExcuteParallel() then
			--并行节点创建新的分支
			local newStack = dlist.new()
			table.insert(self.lRunStack, newStack)
			-- 并行时因为提前pushBack进去会导致PushTask提前跳出，调用不到并行节点下的子节点的Onstart方法
			-- newStack.pushBack(iChildIndex)
			self:RunTask(iChildIndex, #self.lRunStack, dt)
		else
			self:RunTask(iChildIndex, iStackIndex, dt)
		end
		iPreRelChildIndex = iCurRelChildIndex
	end
	return task:GetStatus()
end

---------- Runtime End ----------

function CTree.IsParent(self, iParentTaskIndex, iChildTaskIndex)
	while iChildTaskIndex ~= 0 do
		if iChildTaskIndex == iParentTaskIndex then
			return true
		end
		iChildTaskIndex = self.lParentIndex[iChildTaskIndex]
	end
end

function CTree.LCA(self, iTaskIndex1, iTaskIndex2)
	if iTaskIndex1 == nil or iTaskIndex2 == nil then
		return nil
	end
	local flag = {}
	while iTaskIndex1 ~= 0 do
		flag[iTaskIndex1] = true
		iTaskIndex1 = self.lParentIndex[iTaskIndex1]
	end
	while iTaskIndex2 ~= 0 do
		if flag[iTaskIndex2] then
			return iTaskIndex2
		end
		iTaskIndex2 = self.lParentIndex[iTaskIndex2]
	end
	return nil
end

return CTree