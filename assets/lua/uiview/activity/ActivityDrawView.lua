--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/6 14:53:45
    Comment: steam活动
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo) 

end

function M:OnShow(activity_data)
    if activity_data then
        local uiElemsBinder = self.uiElemsBinder
        local start_time = activity_data.startTime
        local rec_end_time = activity_data.receiveEndTime
        local m1 = tonumber(os.date("%m", start_time))
        local d1 = tonumber(os.date("%d", start_time))
        local m2 = tonumber(os.date("%m", rec_end_time))
        local d2 = tonumber(os.date("%d", rec_end_time))
        local hm = os.date("%H:%M", rec_end_time)
        local time_desc = string.format(i18NStr.ACT_SHOP_TIME_DESC,m1,d1,m2,d2,hm)
        uiElemsBinder.timeDes.text = time_desc
    end
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.goBtn,self.OnClickGo)
    UITools.AddSelfClickHandle(self,uiElemsBinder.activityImg,self.OnClickImg)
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

-------------------------------------------Other Event-------------------------------------------
function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.Draw)
end

function M:OnClickImg()
    self:OnClickGo()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
