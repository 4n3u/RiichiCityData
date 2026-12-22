--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/7 11:41:18
    Comment:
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

local itemsMap = {15063,13034,14098,30407,13009,10007}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow(activityData)
    self.activityData = activityData
    local time_desc = string.format(i18NStr.ACTIVITY_IMAGE_TIME,DateUtil.FormatServerTime3(self.activityData.startTime),DateUtil.FormatServerTime(self.activityData.receiveEndTime))
    self.uiElemsBinder.activityTimeText.text = time_desc
    CommonHelper.GameFlowLog("activity_furinkazan_activity_click")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.jumpBtn, self.OnClickJoinBtn)
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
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

function M:OnClickJoinBtn()
    local isActEnd = self.starActivityModel:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    UIHelper.ShowView(UIViewDef.StarActivity)
end

function M:OnClickItemGo(go,index)
    if index == 5 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemsMap[index], go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemsMap[index], num = 1}, go.transform.position)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
