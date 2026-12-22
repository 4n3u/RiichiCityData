--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityAILogViewBinder
---@field joinBtn UnityEngine.GameObject
---@field timeDesc UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type ActivityAILogViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(activityData)
    self.activityData = activityData
    --CommonHelper.GameFlowLog("activity_25anniv_activity_click")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.joinBtn, self.OnClickJoinBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.paibeiBg, self.OnClickItemGo)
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

function M:OnClickItemGo(go,index)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 14268, num = 1}, go.transform.position)
end

function M:OnClickJoinBtn()
    UIHelper.ShowView(UIViewDef.Log,2)
    UIHelper.HideView(UIViewDef.Activity)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_activity_time)
    uiElemsBinder.supportTitle.text = i18NStr.ai_study_supportedmodes

    local names = {i18NStr.ai_study_4p_east,i18NStr.ai_study_4p_hanchan,i18NStr.ai_study_3p_east,i18NStr.ai_study_3p_hanchan}
    for k, go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.itemTxt1.text = names[k]
    end

end

return M
