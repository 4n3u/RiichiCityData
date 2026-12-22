-- 循环
local CRepeaterDecorator = treeclass("CRepeaterDecorator", CTreeDecorator)

CRepeaterDecorator.base = CTreeDecorator

function CRepeaterDecorator.ctor(self, sName, iExecutionCount, bIsRepeatForever, bIsEndOnFailure)
	CTreeDecorator.ctor(self, sName)
	self.iCount = 0
	self.iExecutionCount = iExecutionCount or 1
	self.bIsRepeatForever = bIsRepeatForever
	self.bIsEndOnFailure = bIsEndOnFailure
end

function CRepeaterDecorator.SetExecutionCount(self, iExecutionCount)
	self.iExecutionCount = iExecutionCount
end

function CRepeaterDecorator.SetRepeatForever(self, bIsRepeatForever)
	self.bIsRepeatForever = bIsRepeatForever
end

function CRepeaterDecorator.SetEndOnFailure(self, bIsEndOnFailure)
	self.bIsEndOnFailure = bIsEndOnFailure
end

function CRepeaterDecorator.OnStart(self)
	self.iCount = 0
	self.eStatus = TreeConst.TaskStatus.Inactive
end

function CRepeaterDecorator.OnChildExcuted(self, eStatus)
	if eStatus == TreeConst.TaskStatus.Failure then
		if self.bIsEndOnFailure then
			self.eStatus = TreeConst.TaskStatus.Failure
			return self.eStatus
		end
		self.iCount = self.iCount + 1
	elseif eStatus == TreeConst.TaskStatus.Success then
		self.iCount = self.iCount + 1
	end

	if self.bIsRepeatForever or self.iCount < self.iExecutionCount then
		self.eStatus = TreeConst.TaskStatus.Running
	else
		self.eStatus = eStatus
	end
	
	return self.eStatus
end

return CRepeaterDecorator