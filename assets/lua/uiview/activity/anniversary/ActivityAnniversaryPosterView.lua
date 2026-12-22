--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/1/4 18:50:01
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local get_time_desc = function(time_stamp)
    return os.date("%m/%d", time_stamp)
end




function M:ctor()
end

function M:OnInit(viewGo)
    self.activity_data = nil
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    local uiElemsBinder = self.uiElemsBinder
    local time_start = string.format("%s-%s",get_time_desc(activity_data.startTime),get_time_desc(activity_data.endTime))
    local time_end =  string.format("%s-%s",get_time_desc(activity_data.startTime),get_time_desc(activity_data.receiveEndTime))
    uiElemsBinder.timeTxt.text = string.format(i18NStr.ACT_ANN_TIME_DESC,time_start,time_end)
    uiElemsBinder.infoTxt.text = i18NStr.ACT_ANN_ING  
    
    local curTime = self.activity_data.currentTime
    local endTime = self.activity_data.endTime
    local is_exchange_time = curTime >= endTime
    if is_exchange_time then
        uiElemsBinder.goTxt.text = i18NStr.SET_REDEEM_BTN
    else
        uiElemsBinder.goTxt.text = i18NStr.ACT_ANN_GO_TO
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.activityImg,self.OnClickGo)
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

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.ActivityAnniversaryMain,self.activity_data)
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
