local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(data)
    CommonHelper.GameFlowLog("activity_ov_cpm_rule_display")
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
end

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("activity_ov_cpm_rule_close")
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_ov_rule_content_02)
end

return M