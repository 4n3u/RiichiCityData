local PacManObjectBase = require "UIView/PacMan/PacManObjectBase"

---@class PacManFlyText
local M = treeclass("PacManFlyText", PacManObjectBase)

---@class FlyTextBinder
---@field flyText UnityEngine.TextMesh
---@field animator UnityEngine.Animator
---@field eventTrigger AnimEventTrigger

function M:ctor(gameObject, fnOnCache)
    PacManObjectBase.ctor(self, gameObject, fnOnCache)

    ---@type FlyTextBinder
    self.elemsBinder = self.elemsBinder

    self.elemsBinder.eventTrigger.luaFunc = function(index)
        self:OnPlayEnd()
    end
end

function M:SetData(id, parent, x, y, text)
    PacManObjectBase.SetData(self, id, parent, x, y)
    self.elemsBinder.flyText.text = text

    local animator = self.elemsBinder.animator
    animator:Update(0)
    animator:Play("FlyText", 0, 0)
end

function M:OnPlayEnd()
    self:Cache()
end

return M