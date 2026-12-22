local HelpViewBase = require "Modules/UIView/HelpViewBase"

local M = class(HelpViewBase)

function M:ctor()
    self.titleLanKey = "act_ov_guide_title"
end

function M:OnShow(index)
    self.super.OnShow(self, index)

    CommonHelper.GameFlowLog("activity_ov_cpm_game_info_display")
end

function M:OnClose()
    self.super.OnClose(self)

    CommonHelper.GameFlowLog("activity_ov_cpm_game_info_close")
end

return M