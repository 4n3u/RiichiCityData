--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/3 16:00:46
    Comment: 二周年-音律华章活动入口
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)



local award_ids ={
    10007, 14126, 10904
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    for i, icon in ipairs(uiElemsBinder.awards) do
        UITools.AddSelfClickHandle(self, icon.gameObject, self.OnClickIcon, i)
    end
end

function M:OnShow(activity_data)
    self.activityData = activity_data
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.activityEndTimeTxt.text = string.format("%s: %s",i18NStr.ACTIVITY_END_TIME,DateUtil.FormatServerTime(activity_data.endTime))
    uiElemsBinder.exchangeEndTimeTxt.text = string.format("%s: %s",i18NStr.ACTIVITY_EX_TIME,DateUtil.FormatServerTime(activity_data.receiveEndTime))
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.joinBtnObj, self.OnClickGo)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.bgObj, self.OnClickGo)    
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickIcon(go, idx)
    local id = award_ids[idx]
    if id then
        if idx == 3 then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
        end        
    end
end

function M:OnClickGo()
    if CommonHelper.GetCurrSrvTime() >= self.activityData.receiveEndTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        UIHelper.HideView(UIViewDef.Activity)
        return
    end
    GameHelper.OpenMelodyMainView(self.activityData)
    CommonHelper.GameFlowLog("activity_2anniv_activity_click")
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
