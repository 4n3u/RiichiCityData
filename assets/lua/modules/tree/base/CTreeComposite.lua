local CTreeComposite = treeclass("CTreeComposite", CTreeParentTask)

CTreeComposite.base = CTreeParentTask

function CTreeComposite.ctor(self, sName, eAbortType)
	CTreeParentTask.ctor(self, sName)
	
	self.eAbortType = eAbortType or TreeConst.AbortType.None
end

function CTreeComposite.SetAbortType(eAbortType)
	self.eAbortType = eAbortType
end

return CTreeComposite