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
---@class SgGamePauseViewBinder
---@field closeButton ButtonAnimation
---@field playButton ButtonAnimation
---@field ruleButton ButtonAnimation
---@field fanButton ButtonAnimation
---@field animRoot UnityEngine.Animator
function M:OnBindVariable()
    ---@type SgGamePauseViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
end

function M:OnShow(fnOnClearing,fnOnRestart,fnOnContinue,fnOnClose)
    self.uiElemsBinder.animRoot:Update(0)
    self.fnOnClearing = fnOnClearing
    self.fnOnContinue = fnOnContinue
    self.fnOnRestart = fnOnRestart
    self.fnOnClose = fnOnClose
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self, uiElemsBinder.closeButton, self.OnClearClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.continueButton, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.ruleButton, self.OnRuleBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.restartButton, self.OnRestartButtonClick)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRestartButtonClick()
    CommonHelper.GameFlowLog("activity_sg_game_stop_btn_re_click")
    if self.fnOnRestart then
        self.fnOnRestart()
        self.fnOnRestart = nil
    end
    self:Close()
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_sg_game_stop_btn_continue_click")
    if self.fnOnContinue then
        self.fnOnContinue()
        self.fnOnContinue = nil
    end
    self:Close()
end

function M:OnClearClick()
    CommonHelper.GameFlowLog("activity_sg_game_stop_btn_end_click")
    if self.fnOnClearing then
        self.fnOnClearing()
        self.fnOnClearing = nil
    end
    self:Close()
end

function M:OnFanBtnClick()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.DropMjGameFanType)
end

function M:OnRuleBtnClick()
    CommonHelper.GameFlowLog("activity_sg_game_stop_btn_info_click")
    UIHelper.ShowView(UIViewDef.ActivitySgGuide,3)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClose()
    if self.fnOnClose then
        self.fnOnClose()
        self.fnOnClose = nil
    end
end

return M
