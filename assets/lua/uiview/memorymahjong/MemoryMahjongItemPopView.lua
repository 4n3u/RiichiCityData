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
---@class MemoryMahjongItemPopViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field cancelBtn UnityEngine.GameObject
---@field okBtn UnityEngine.GameObject
---@field title UnityEngine.UI.Image
---@field cancelText UnityEngine.UI.Text
---@field okText UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type MemoryMahjongItemPopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.cancelBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.okBtn, self.OnClickSure)
    Event.AddSelfListener(self, InternalEvt.memoryMahjongOverTimeChangePlayer, self.OnMemoryMahjongOverTimeChangePlayer)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnMemoryMahjongOverTimeChangePlayer()
    self:OnClickClose()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickSure()
    if not self.memoryModel:CanUseItem() then
        -- 二次确认前再次按当前状态提示，避免弹窗打开期间回合切换后仍使用道具。
        local tip = self.memoryModel:GetUseItemFailureTip()
        if tip then
            CommonHelper.ShowTips(tip)
        end
        self:Close()
        return
    end
    self.memoryModel:ReqMemoryUseItem()
    self:Close()
end

return M
