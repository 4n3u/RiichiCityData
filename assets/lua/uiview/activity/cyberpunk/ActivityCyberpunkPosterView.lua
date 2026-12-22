local UIViewBase = require "Modules/UIView/UIViewBase"
---@class ActivityCyberpunkPosterView:UIViewBase
local M = class(UIViewBase)

local goods = { 10910, 30423, 10007 }

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkPosterViewBinder
---@field goBtn UnityEngine.GameObject
---@field bg UnityEngine.GameObject
---@field timeTxt UnityEngine.UI.Text
---@field goodsDes UnityEngine.UI.Text
---@field goTxt UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityCyberpunkPosterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    if activity_data then
        local time_start = os.date("%Y/%m/%d", activity_data.startTime)
        local time_close = os.date("%Y/%m/%d  %H:%M", activity_data.receiveEndTime)
        uiElemsBinder.timeTxt.text = string.format("%s ~ %s", time_start, time_close)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bg, self.OnClickGo)

    for k, go in pairs(uiElemsBinder.goods or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods, k)
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--region 注册事件

function M:OnClickGo()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Cyberpunk)
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkMain, activity_data)
end

function M:OnClickGoods(go, idx)
    local id = goods[idx]
    if id then
        if idx == 1 then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, { itemID = id, num = 1 }, go.transform.position)
        end
    end
end

--endregion

return M
