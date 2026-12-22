--ins Coord 
local M          = class()

function M:ctor(id,r,q,wpos)

    self.id = id
    self.r = r
    self.q = q
    self.wpos = wpos
end

function M:DistanceTo(other)
    local apos = other.wpos
    local bpos = self.wpos
    local dis = Vector3.Distance(apos,bpos)
    return  dis
end


return M
