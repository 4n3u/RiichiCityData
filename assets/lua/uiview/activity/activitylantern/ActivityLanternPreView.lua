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
---@class ActivityLanternPreViewBinder
---@field goButton UnityEngine.GameObject
---@field lanternItem1 UnityEngine.GameObject
---@field lanternItem2 UnityEngine.GameObject
---@field timeText1 UnityEngine.UI.Text
---@field timeText2 UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityLanternPreViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    CommonHelper.GameFlowLog("lantern_fair_activity_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goButton, self.OnClickGoButton)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickGoButton()
    CommonHelper.GameFlowLog("lantern_fair_activity_go_click")
    UIHelper.ShowView(UIViewDef.ActivityLantern)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.timeText1.text = DateUtil.TransLocalTimeByStr(i18NStr.LANTERN_FAIR_ACTIVITY_1_TIME)
    self.uiElemsBinder.timeText2.text = DateUtil.TransLocalTimeByStr(i18NStr.LANTERN_FAIR_ACTIVITY_2_TIME)
end

return M
