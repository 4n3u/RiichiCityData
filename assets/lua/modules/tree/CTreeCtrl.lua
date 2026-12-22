local CTreeCtrl = treeclass("CTreeCtrl", CCtrlBase)

function CTreeCtrl.Init(self)
	self.dTree = {}
	self.dAddTree = {}
	self.dDelTree = {}
end

function CTreeCtrl.AddTree(self, tree)
	self.dAddTree[tree] = true
end

function CTreeCtrl.DelTree(self, tree)
	self.dDelTree[tree] = true
end

function CTreeCtrl.Update(self)
	local dt = Time.deltaTime
	for tree,_ in pairs(self.dAddTree) do
		self.dTree[tree] = true
	end
	self.dAddTree = {}

	for tree,_ in pairs(self.dTree) do
		if not self.dDelTree[tree] and tree.eStatus == TreeConst.TreeStatus.Active then
			local eStatus = tree:Update(dt)
			if eStatus == TreeConst.TaskStatus.Inactive and tree.bIsRestartWhenComplete then
				tree:Restart()
			elseif eStatus ~= TreeConst.TaskStatus.Running then
				tree:Disabled()
			end
		end
	end

	for tree,_ in pairs(self.dDelTree) do
		self.dTree[tree] = nil
	end
	self.dDelTree = {}
end

return CTreeCtrl