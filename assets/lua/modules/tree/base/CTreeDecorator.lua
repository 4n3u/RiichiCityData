local CTreeDecorator = treeclass("CTreeDecorator", CTreeParentTask)

CTreeDecorator.base = CTreeParentTask

function CTreeDecorator.MaxChildCount(self)
	return 1
end

return CTreeDecorator