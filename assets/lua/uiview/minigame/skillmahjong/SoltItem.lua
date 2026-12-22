local M = class()

function M:ctor(localpos,worldpos,idx,parent)
    self.parent   = parent
    self.idx      = idx
    self.localpos = localpos
    self.worldpos = worldpos
end

function M:GetIdx()
    return self.idx
end

function M:GetLocalPos()
    return self.localpos
end

function M:GetWorldPos()
    return self.worldpos
end

return M
