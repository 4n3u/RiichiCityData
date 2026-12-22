local CTreeTask = treeclass("CTreeTask")

CTreeTask.base = nil

function CTreeTask.ctor(self, sName)
	self.sName = sName or TreeConst.Empty
end

function CTreeTask.Init(self, tree)
	self.tree = tree
end

function CTreeTask.CheckType(self, cls)
	local o = self
	while o ~= nil do
		if o.className == cls.className then
			return true
		end
		o = o.base
	end
	return false
end

function CTreeTask.GetDataVariable(self, key)
	return self.tree:GetDataVariable(key)
end

function CTreeTask.SetDataVariable(self, key, value)
	self.tree:SetDataVariable(key, value)
end

function CTreeTask.GetVariable(self, key)
	return self.tree:GetVariable(key)
end

function CTreeTask.SetVariable(self, key, value)
	self.tree:SetVariable(key, value)
end

function CTreeTask.RunDataFunction(self, key, ...)
	return self.tree:RunDataFunction(key, ...)
end

function CTreeTask.IsDebug(self)
	return self.tree:IsDebug()
end

function CTreeTask.CanExcuteParallel(self)
	return false
end

function CTreeTask.OnAwake(self)

end

function CTreeTask.OnStart(self)

end

function CTreeTask.OnUpdate(self, dt)

end

function CTreeTask.OnPause(self)

end

function CTreeTask.OnRestore(self)

end

function CTreeTask.OnEnd(self)

end

function CTreeTask.OnConditionalAbort(self)

end

return CTreeTask