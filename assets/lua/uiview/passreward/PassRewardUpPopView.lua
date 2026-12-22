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
---@class PassRewardUpPopViewBinder
---@field mask UnityEngine.GameObject
---@field lvText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type PassRewardUpPopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type PassRewardModel
    self.PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
end

function M:OnShow(curLv,finalRewards)
    self.uiElemsBinder.lvText.text = curLv
    self.finalRewards = finalRewards
    SoundManager.Play("shining_ladder_lv_up",SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

function M:OnClickClose()
    if self.finalRewards then
        self.PassRewardModel:battlePassReceiveLevelAward()
        --[[CommonHelper.ShowReward(self.finalRewards)
        self.finalRewards = nil]]
    end
    self:Close()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
