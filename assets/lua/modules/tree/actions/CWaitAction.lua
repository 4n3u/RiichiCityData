local CWaitAction = treeclass("CWaitAction", CTreeAction)

CWaitAction.base = CTreeAction

function CWaitAction.ctor(self, sName, fTime)
	CTreeAction.ctor(self, sName)
	
	self.fTime = fTime
	self.fCurTime = 0
end

function CWaitAction.OnStart(self)
	self.fCurTime = 0
end

function CWaitAction.OnUpdate(self, dt)
	self.fCurTime = self.fCurTime + dt

	if self.fCurTime >= self.fTime then
		return TreeConst.TaskStatus.Success
	else
		return TreeConst.TaskStatus.Running
	end
end

return CWaitAction