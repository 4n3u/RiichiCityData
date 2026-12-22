--[[
    Auto generated activity rule view template.
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LoveCareRuleViewBinder
---@field closeBtn UnityEngine.GameObject

function M:OnBindVariable()
    ---@type LoveCareRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
end

function M:OnShow()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_nurse_rule_003)
    uiElemsBinder.timeDesc2.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_nurse_rule_007)
    uiElemsBinder.timeDesc3.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_nurse_rule_011)
end

return M
