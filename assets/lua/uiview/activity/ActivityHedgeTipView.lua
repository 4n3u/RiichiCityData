--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/21 10:17:04
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local function get_time_m_d(timestamp)

    local m = os.date("%m", timestamp)
    local d = os.date("%d", timestamp)
    return m,d
end
local function get_h_m(timestamp)
    local time = os.date("%H:%M", timestamp)
    return time
end

local function get_time_en(timestamp)
    local time = os.date("%m/%d",timestamp)
    return time
end

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow(acitivity_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.ACTIVITY_HEDGE_RULE_TITLE
    local tempStr = i18NStr.ACTIVITY_HEDGE_DESC_1 

    uiElemsBinder.cTitle1.text = i18NStr.ACTIVITY_HEDGE_TITLE_1
    uiElemsBinder.cTitle2.text = i18NStr.ACTIVITY_HEDGE_TITLE_2
    uiElemsBinder.cTitle3.text = i18NStr.ACTIVITY_HEDGE_TITLE_3
    
    if acitivity_data then
        uiElemsBinder.infoText1.text = DateUtil.TransLocalTimeByStr(tempStr)
        --if LocalizationUtil.GetLanguage() == LanguageType.English then
        --
        --    local start1 = get_time_en(acitivity_data.startTime)
        --    local time0 = get_h_m(acitivity_data.startTime)
        --    local end1 = get_time_en(acitivity_data.endTime)
        --    local time1= get_h_m(acitivity_data.endTime)
        --    local exstart = get_time_en(acitivity_data.receiveStartTime)
        --    local exend = get_time_en(acitivity_data.receiveEndTime)
        --    local time2 =  get_h_m(acitivity_data.receiveStartTime)
        --    local time3 =  get_h_m(acitivity_data.receiveEndTime)
        --    local content = string.format(tempStr,start1,time0,end1,time1,exstart,time2,exend,time3)
        --    uiElemsBinder.infoText1.text = content
        --
        --elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional or LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        --    local startm,startd = get_time_m_d(acitivity_data.startTime)
        --    local endm,endd = get_time_m_d(acitivity_data.endTime)
        --    local exstartm,exstartd = get_time_m_d(acitivity_data.receiveStartTime)
        --    local time0 =  get_h_m(acitivity_data.startTime)
        --    local time1 = get_h_m(acitivity_data.endTime)
        --    local time2 = get_h_m(acitivity_data.receiveStartTime)
        --    local time3 = get_h_m(acitivity_data.receiveEndTime)
        --    local exendm,exendd = get_time_m_d(acitivity_data.receiveEndTime)
        --    local content = string.format(tempStr,startm,startd,time0,endm,endd,time1,exstartm,exstartd,time2,exendm,exendd,time3)
        --    uiElemsBinder.infoText1.text = content
        --end
    end
    uiElemsBinder.infoText2.text = i18NStr.ACTIVITY_HEDGE_DESC_2
    uiElemsBinder.infoText3.text = i18NStr.ACTIVITY_HEDGE_DESC_3
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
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

function M:OnClickClose()
    self:Close()
end


return M
