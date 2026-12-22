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

-- 自动生成绑定代码，请勿手动修改--------------------
-- 自动生成绑定代码，请勿手动修改--------------------
---@class FarewelGardenRuleViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field timeDesc UnityEngine.Component
---@field timeDesc2 UnityEngine.Component
---@field timeDesc3 UnityEngine.Component
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type FarewelGardenRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
-- 自动生成绑定代码，请勿手动修改--------------------
-- 自动生成绑定代码，请勿手动修改--------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

end

function M:OnShow()
    CommonHelper.GameFlowLog("activity_4_5rd_rule_display")
    --self.timerTable = TimerTable.new()
end

--璁㈤槄浜嬩欢
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--鍙栨秷璁㈤槄鏃堕棿
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_4_5anniv_rule_title_003)
    --uiElemsBinder.timeDesc2.text = DateUtil.TransLocalTimeByStr(i18NStr.act_4anniv_rule_title_009)
end

return M
