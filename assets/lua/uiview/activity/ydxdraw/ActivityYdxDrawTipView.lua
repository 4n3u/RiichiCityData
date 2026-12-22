--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/4/28 14:47:37
    Comment     : 独珍服饰店
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow()


end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.activity_urstyling2_rule_003
    uiElemsBinder.subTltle1.text = i18NStr.activity_urstyling2_rule_004
    uiElemsBinder.subTltle2.text = i18NStr.activity_urstyling2_rule_006
    uiElemsBinder.contentTemp1.text = i18NStr.activity_urstyling2_rule_005
    uiElemsBinder.contentTemp2.text = i18NStr.activity_urstyling2_rule_007
end

return M
