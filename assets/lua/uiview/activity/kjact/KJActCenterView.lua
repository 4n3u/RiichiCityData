--KJ 麻雀破戒录-活动中心界面
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local items = {13037, 15219, 10007}

function M:ctor()
end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activity_data = nil
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    self.uiElemsBinder.text_time.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kj_time)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn.gameObject, self.OnClickGo)
    for k,go in pairs(uiElemsBinder.awards or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,k)
    end
end

function M:OnClickGo()
    local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.KJ)
    if activity_data and self.activityModel:CheckActIsStart(activity_data) then
        CommonHelper.GameFlowLog("activity_kj_activity_click")
        UIHelper.ShowView(UIViewDef.KJActMain, activity_data)
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    
end

function M:OnClickGoods(go,idx)
    if idx == 1 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, items[1], go.transform.position)
    end
    if idx == 2 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = items[2], num = 1}, go.transform.position)
    end

    if idx == 3 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = items[3], num = 1}, go.transform.position)
    end    
end

return M