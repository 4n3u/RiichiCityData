--KJ 麻雀破戒录-规则
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow()

end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask, self.OnClickClose)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.text_word_1.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kj_event_rule_text_1)
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.content)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(0.3)
end

return M