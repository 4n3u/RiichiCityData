local PacManObjectBase = require "UIView/PacMan/PacManObjectBase"

---@class PacManCell
local M = treeclass("PacManCell", PacManObjectBase)

function M:ctor(gameObject, cellType, fnOnCache)
    PacManObjectBase.ctor(self, gameObject, fnOnCache)
    self.cellType = cellType
end

return M