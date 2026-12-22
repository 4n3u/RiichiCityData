--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/31 12:03:39
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local IdxToViolationAction = {
    [1] = EnumDefine.ViolationAction.OnHookOrQuit,
    [2] = EnumDefine.ViolationAction.OffendName,
    [3] = EnumDefine.ViolationAction.PartnerCheat,
    [4] = EnumDefine.ViolationAction.Cheat,
    [5] = EnumDefine.ViolationAction.ViolationInfo,
    [6] = EnumDefine.ViolationAction.TableInfo,
    [7] = EnumDefine.ViolationAction.Other,
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type CreditSystemModel
    self.creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    self.selectdIndex = 0
    self.selectFlagObjList = {}
    for i, toggleObj in ipairs(self.uiElemsBinder.toggleList) do
        UITools.AddSelfClickHandle(self, toggleObj, self.OnSelToggle, i)
        local elemBinder = CommonHelper.GetUIElemBinder(toggleObj)
        self.selectFlagObjList[i] = elemBinder.selectObj
    end
end

function M:OnShow(data)
    self.data = data
    local uiElemsBinder = self.uiElemsBinder
    local cur_language =  LocalizationUtil.GetLanguage()
    if cur_language == LanguageType.English then
        uiElemsBinder.inputField.characterLimit = 200
    end
    uiElemsBinder.reportUserTxt.text = string.format('<color=#34739F>%s</color> <color=#DE6D40>%s</color>', i18NStr.reputation_report_object, self.data.name)
    uiElemsBinder.specialGo:SetActive(false)
    CommonHelper.GameFlowLog("reputation_report")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtnObj, self.OnClickOK)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtnObj, self.OnClickClose)
    UIEventListener.AddInputEventEnd(uiElemsBinder.inputField, self.OnInput, self)
    Event.AddSelfListener(self, InternalEvt.reportUser, self.reportUser)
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
    for _, layout in ipairs(self.uiElemsBinder.layoutList) do
        layout:SetLayoutHorizontal()
    end
end

function M:OnSelToggle(go, idx)
    if idx == self.selectdIndex then
        return
    end
    if self.selectdIndex ~= 0 then
        self.selectFlagObjList[self.selectdIndex]:SetActive(false)
    end
    self.selectdIndex = idx
    self.selectFlagObjList[self.selectdIndex]:SetActive(true)
    self.uiElemsBinder.specialGo:SetActive(idx == 3 or idx == 4)
    CommonHelper.GameFlowLog("reputation_report_reason", self.selectdIndex)
end


function M:IsNull(text)
    local input = text
    if string.match(input, "^%s*$") then
        return true
    else
        return false
    end
end

function M:OnClickOK(go)
    if self.selectdIndex == 0 then        
        CommonHelper.ShowTips(i18NStr.reputation_tips_010)
        return
    elseif self.selectdIndex > 2 and self.selectdIndex ~= 5 and self.selectdIndex ~= 6 and (self:IsNull(self.uiElemsBinder.inputField.text) or self:IsNull(self.uiElemsBinder.juNumInput.text) or self:IsNull(self.uiElemsBinder.xunNumInput.text)) then
        CommonHelper.ShowTips(i18NStr.reputation_tips_011)
        return
    elseif (self.selectdIndex == 5 or self.selectdIndex == 6) and self:IsNull(self.uiElemsBinder.inputField.text) then
        CommonHelper.ShowTips(i18NStr.reputation_tips_011)
        return
    end
    self.data.actions = IdxToViolationAction[self.selectdIndex]
    self.data.desc = self.uiElemsBinder.inputField.text
    self.data.desc2 = self.uiElemsBinder.juNumInput.text
    self.data.desc3 = self.uiElemsBinder.xunNumInput.text
    self.creditSystemModel:reportUser(self.data)
end

function M:OnInput(go)
    CommonHelper.GameFlowLog("reputation_report_reason_text")
end

function M:reportUser(data)
    CommonHelper.GameFlowLog("reputation_report_reason_yes")
    CommonHelper.ShowTips(i18NStr.reputation_tips_012)
    self:Close()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

return M
