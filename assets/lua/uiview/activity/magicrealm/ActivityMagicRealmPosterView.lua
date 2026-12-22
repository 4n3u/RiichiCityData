--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/28 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local goods = {10007,10903,24002}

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
        local time_close = get_time_desc(activity_data.endTime)
        local time_recend = get_time_desc(activity_data.receiveEndTime)
        if activity_data.currentTime >= activity_data.endTime then
            uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_xmas2023_time_02)
        else
            uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_xmas2023_time_01)
        end
    end

    if activity_data.currentTime >= activity_data.endTime then
        uiElemsBinder.goTxt.text = i18NStr.act_xmas2023_btn_enter2
    else
        uiElemsBinder.goTxt.text = i18NStr.act_xmas2023_btn_enter
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bg, self.OnClickGo)
    for k,icon in pairs(uiElemsBinder.awards or {}) do
        UITools.AddSelfClickHandle(self, icon.gameObject, self.OnClickGoods,k) 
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
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.MagicRealm)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityMagicRealmMain,activity_data)
        CommonHelper.GameFlowLog("activity_Xmas2023_activity_click")
    end
end

function M:OnClickGoods(go,idx)
    local id = goods[idx]
    if id then
        if idx == 2 then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.rewardTitle.text = i18NStr.act_goldship_rw_pw
end

return M
