--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local goods = { 30422,10915,34010}

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%Y/%m/%d", timestamp)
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
        uiElemsBinder.timeTxt.text = string.format("%s ~ %s",time_start,time_close)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    
    for k,go in pairs(uiElemsBinder.goods or {}) do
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
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Anniversary35rd)
    UIHelper.ShowView(UIViewDef.Anniversary35rdMain,activity_data)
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
    uiElemsBinder.goTxt.text = i18NStr.activity_3_5anniv_btn_008
end

return M
