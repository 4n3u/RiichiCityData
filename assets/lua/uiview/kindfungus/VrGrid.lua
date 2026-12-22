local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

--instane:演员

function M:ctor(id,parent)
    self.x = 0
    self.y = 0
    self.id = id
    self.world_pos = nil
    self.parent = parent
    self.localpos = Vector3.New(0,0,0)
end

function M:SetXY(x,y)
    self.x = x
    self.y = y
end

function M:SetAnPos(pos)
    self.localpos = pos
end

function M:GetWorldPos()
    if self.world_pos then
        return self.world_pos
    end
    local pos = self.parent:ToWorldPos(self.localpos)
    self.world_pos = pos
    return pos
end

return M