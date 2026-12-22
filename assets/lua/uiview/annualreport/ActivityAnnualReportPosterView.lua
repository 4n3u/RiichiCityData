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
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(activity_data)
    GameModules.ModelMgr:GetModel(EModelType.Activity):UpdateActivityTabRedPoint(EnumDefine.ActivityType.AnnualReport)
    self.activity_data = activity_data
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.timeTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.ACTIVITY_ANNUAL3_TIME)--string.format(i18NStr.ACTIVITY_ANNUAL_TIME,get_time_desc(activity_data.startTime), get_time_desc(activity_data.endTime))
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.activityImg.gameObject, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.btnGet, self.OnClickGo)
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
    UIHelper.ShowView(UIViewDef.AnnualReport)
    CommonHelper.GameFlowLog("activity_report2022_activity_click")
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
