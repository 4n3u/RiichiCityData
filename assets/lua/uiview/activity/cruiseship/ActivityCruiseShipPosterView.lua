--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/28 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local goods = {10007,32003,14065}

local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end


function M:ctor()
end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    if activity_data then
        local time_start = get_time_desc2(activity_data.startTime)
        local time_close = get_time_desc(activity_data.receiveEndTime)
        uiElemsBinder.actTime.text = string.format("%s ~ %s",time_start,time_close)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bG, self.OnClickGo)
    
    for k,go in pairs(uiElemsBinder.awards or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,k) 
    end
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickGo()
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.CruiseShip)
    UIHelper.ShowView(UIViewDef.ActivityCruiseShipMain,activity_data)
    CommonHelper.GameFlowLog("activity_goldship_activity_click")
end

function M:OnClickGoods(go,idx)
    local id = goods[idx]
    if id then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.mainRw.text = i18NStr.act_goldship_rw_pw
end

return M
