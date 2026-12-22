--[[
    Auto generated activity center view template.
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local itemsMap = {14342,13031,10007}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LoveCareCenterViewBinder
---@field goButton UnityEngine.GameObject
---@field activityTimeText UnityEngine.UI.Text
---@field itemList table

function M:OnBindVariable()
    ---@type LoveCareCenterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goButton, self.OnClickJoinBtn)
    if uiElemsBinder.itemList then
        for index, itemGo in pairs(uiElemsBinder.itemList) do
            UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo, index)
        end
    end
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickJoinBtn()
    local isActEnd = self.activityModel:CheckIsActivityEnd(EnumDefine.ActivityType.LoveCare, 2, true, true)
    if isActEnd then
        return
    end
    UIHelper.ShowView(UIViewDef.LoveCareMain)
end

function M:OnClickItemGo(go, index)
    if index == 2 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemsMap[index], go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemsMap[index], num = 1}, go.transform.position)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_nurse_time)
end

return M
