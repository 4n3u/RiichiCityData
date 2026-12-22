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
    uiElemsBinder.title.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_TITLE)
    uiElemsBinder.tagTxt1.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_01)
    uiElemsBinder.content2.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_02)
    uiElemsBinder.tagTxt2.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_03)
    uiElemsBinder.content3.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_04)
    uiElemsBinder.tagTxt3.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_05)
    uiElemsBinder.content4.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_06)
    uiElemsBinder.tagTxt4.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_07)
    uiElemsBinder.content5.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_08)
    uiElemsBinder.tagTxt5.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_09)
    uiElemsBinder.content6.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_10)
    uiElemsBinder.tagTxt6.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_11)
    uiElemsBinder.content7.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_12)
    uiElemsBinder.tagTxt7.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_13)
    uiElemsBinder.content8.text = self:DealEmptyStr(i18NStr.ACT_SAKURA_RULE_14)
end

return M
