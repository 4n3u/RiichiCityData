local CLogAction = treeclass("CLogAction", CTreeAction)

CLogAction.base = CTreeAction

function CLogAction.ctor(self, sName, strLog, bIsError)
	CTreeAction.ctor(self, sName)

	self.strLog = strLog
	self.bIsError = bIsError
end

function CLogAction.OnUpdate(self, dt)
	if self.bIsError then
		logError(self.strLog)
	else
		log(self.strLog)
	end
	return TreeConst.TaskStatus.Success
end

return CLogAction