--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:29:12
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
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

function M:DealEmptyStr(content)

    if LocalizationUtil.GetLanguage() == LanguageType.English then
        return content
    end
    content = string.gsub(content, " ", " ")
    
    return content
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text =   self:DealEmptyStr(i18NStr.activity_Marionette_rule_001)

    uiElemsBinder.tagTxt1.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_002))
    uiElemsBinder.content2.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_003))
    uiElemsBinder.content3.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_004))
    uiElemsBinder.content4.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_005))
    uiElemsBinder.tagTxt2.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_006))
    uiElemsBinder.content5.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_007))
    uiElemsBinder.content6.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_008))
    uiElemsBinder.content7.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr.activity_Marionette_rule_009))

end

return M
