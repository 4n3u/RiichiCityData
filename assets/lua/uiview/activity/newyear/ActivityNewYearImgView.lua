--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/22 17:03:51
    Comment: 新年签到，海报界面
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
local function get_time_str(time)
    local date = DateUtil.FormatUnixTime2Date(time)
    return string.format("%s/%s", date.month, date.day)
end

local award_ids ={
    14040, 30444, 10007
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    local award_binders = {}
    for _, go in ipairs(uiElemsBinder.awards) do
        local id = award_ids[_]
        local binder = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self, binder.icon.gameObject, self.OnClickIcon, id)
        local cfg_item = Configuration.item_config[id]
        binder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        binder.icon:SetNativeSize()
        binder.nameTxt.text = cfg_item.name
    end
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.timeDesc2 ~= nil then
        uiElemsBinder.timeDesc2.text = i18NStr.EXCHANGE_TIME_ROUND
    end
    
    -- body
    if uiElemsBinder.timeTxt ~= nil then
        uiElemsBinder.timeTxt.text = string.format(i18NStr.ACTIVITY_IMAGE_TIME, DateUtil.FormatServerTime3(activity_data.startTime), DateUtil.FormatServerTime(activity_data.endTime))          
    end
    if uiElemsBinder.exTime ~= nil then
        uiElemsBinder.exTime.text = string.format("%s - %s",get_time_str(activity_data.receiveStartTime),get_time_str(activity_data.receiveEndTime))          
    end

    --3个道具
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.btnGet, self.OnClickGo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.activityImg, self.OnClickGo)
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

function M:OnClickIcon(go, id)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
end

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.ActivityNewYear, self.activity_data)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
