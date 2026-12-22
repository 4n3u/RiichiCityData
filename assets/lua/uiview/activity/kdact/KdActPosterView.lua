--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/08/07 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
    
end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activity_data = nil
end
function M:OnShow(activity_data)
    self.activity_data = activity_data
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn.gameObject, self.OnClickGo)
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
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.MemoryMahjong)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.KdActMain,activity_data)
    end  
end

function M:OnClickGoods(go,idx)
    if idx == 1 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, 13033, go.transform.position)
    end
    if idx == 2 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 15213, num = 1}, go.transform.position)
    end

    if idx == 3 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10007, num = 1}, go.transform.position)
    end    
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)    
end

return M
