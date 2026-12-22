local HelpViewBase = require "Modules/UIView/HelpViewBase"

---@class KJGameGuideView:HelpViewBase
local M = class(HelpViewBase)

-- 沿用项目通用引导页的页码标题格式。
function M:ctor()
    self.titleLanKey = "Kj_Game_Guide"
end

return M
