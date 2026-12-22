--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/6 11:58:12
    Comment: 活动展示页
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

local function get_time_str(timestamp)
    return os.date("%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.timeDesc1 ~= nil then
        uiElemsBinder.timeDesc1.text = i18NStr.ACTIVITY_TIME_ROUND
    end
    if uiElemsBinder.timeDesc2 ~= nil then
        uiElemsBinder.timeDesc2.text = i18NStr.EXCHANGE_TIME_ROUND
    end
    
    -- body
    if uiElemsBinder.timeTxt ~= nil then
        uiElemsBinder.timeTxt.text = string.format("%s - %s", get_time_str(activity_data.startTime), get_time_str(activity_data.endTime))          
    end
    if uiElemsBinder.exTime ~= nil then
        uiElemsBinder.exTime.text = string.format("%s - %s",get_time_str(activity_data.receiveStartTime),get_time_str(activity_data.receiveEndTime))          
    end
    --uiElemsBinder.activity_time.text = string.format(i18NStr.AC_XMAS_ACTIVITY_TIME, os.date("%m/%d", activity_data.receiveStartTime), os.date("%m/%d", activity_data.receiveEndTime))
    --uiElemsBinder.exchange_time.text = string.format(i18NStr.AC_XMAS_EXCHANGE_TIME, os.date("%m/%d", activity_data.startTime), os.date("%m/%d", activity_data.endTime))
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.btnGet, self.OnClickGo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.activityImg, self.OnClickGo)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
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

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.ActivityChristmasMain, self.activity_data)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
