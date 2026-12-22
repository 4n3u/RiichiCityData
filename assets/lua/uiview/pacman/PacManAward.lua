local PacManObjectBase = require "UIView/PacMan/PacManObjectBase"

---@class PacManAward
local M = treeclass("PacManCell", PacManObjectBase)

function M:ctor(gameObject, uiResLoaderCmptCache, fnOnCache)
    PacManObjectBase.ctor(self, gameObject, fnOnCache)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
end

function M:SetData(id, parent, x, y, level)
    PacManObjectBase.SetData(self, id, parent, x, y)
    self.level = level

    self.levelConfig = self.pacManModel:GetLevelConfigByLevel(level)
    self.elemsBinder.spriteRender.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PacManGame", self.levelConfig.award_name)
end

return M