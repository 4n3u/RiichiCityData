--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/22 11:04:30
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local function get_time_str(timestamp)
    return os.date("%Y/%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow(activity_data)
    if activity_data then
        local uiElemsBinder = self.uiElemsBinder
        local start_time = activity_data.startTime
        local rec_end_time = activity_data.receiveEndTime
        local time_desc = string.format("%s~%s",get_time_str(start_time),get_time_str(rec_end_time))
        uiElemsBinder.timeDes.text = time_desc
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.activityImg,self.OnClickImg)
    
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
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin)
end

function M:OnClickImg()
    self:OnClickGo()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.roleName1.text = i18NStr.role_name_10005
    uiElemsBinder.roleName2.text = i18NStr.role_name_10004
    uiElemsBinder.skinName1.text = i18NStr.skin_name_1000502
    uiElemsBinder.skinName2.text = i18NStr.skin_name_1000402
    uiElemsBinder.goTxt.text = i18NStr.ACT_SKIN_BACK_BUY
end

return M
