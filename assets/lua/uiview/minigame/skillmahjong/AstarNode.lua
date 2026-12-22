--ins AstarNode
local M          = class()

function M:ctor(coord)
    self.coord = coord
    self.parent = nil
    self.gCost = 0
    self.hCost = 0
    self.fCost = 0
end

function M:UpdateFCost()
    self.fCost = self.gCost + self.hCost
end
return M
