--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/9 18:54:40
    Comment: 音律华章规则说明界面
]]
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"


local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.melodyModel = GameModules.ModelMgr:GetModel(EModelType.MelodyModel)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(tabIdx)
    --self.timerTable = TimerTable.new()
    local activity_data = self.melodyModel:GetActivityData()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.activityEndTimeTxt.text = string.format(i18NStr.act_2anniv_rule_time_01, DateUtil.FormatServerTime(activity_data.endTime))
    uiElemsBinder.exchangeEndTimeTxt.text = string.format(i18NStr.act_2anniv_rule_time_11, DateUtil.FormatServerTime(activity_data.receiveEndTime))
    self:SetSelTab(tabIdx  or 1)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtnObj, self.OnClickClose)
    for i, tab in ipairs(self.uiElemsBinder.tabs) do
        UITools.AddSelfClickHandle(self, tab, self.OnClickTab, i)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self.selTabIdx = nil
    self.uiElemsBinder.anim:Play("close_common")    
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickTab(go, i)
    self:SetSelTab(i)
end

function M:SetSelTab(idx)
    if idx == self.selTabIdx then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if self.selTabIdx then
        uiElemsBinder.selectFlags[self.selTabIdx]:SetActive(false)
        uiElemsBinder.pages[self.selTabIdx]:SetActive(false)
    end
    self.selTabIdx = idx
    uiElemsBinder.selectFlags[self.selTabIdx]:SetActive(true)
    uiElemsBinder.pages[self.selTabIdx]:SetActive(true)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
