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
---@class TransformerCardFailViewBinder
---@field sysRateTxt UnityEngine.UI.Text
---@field sysRateProgressImg UnityEngine.UI.Image
---@field roleIconImg UnityEngine.UI.Image
---@field targetScoreTxt UnityEngine.UI.Text
---@field currentScoreTxt UnityEngine.UI.Text
---@field jixuButtonObj UnityEngine.GameObject
---@field touxiangImg UnityEngine.UI.Image
---@field bossNameTxt UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type TransformerCardFailViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder

    local roomInfo = self.transformerCardModel:GetRoomInfo()
    local basicInfo = self.transformerCardModel:GetBasicInfo()
    local nodeInfo = self.transformerCardModel:GetCurNodeInfo()

    uiElemsBinder.currentScoreTxt.text = roomInfo and roomInfo.totalPoint or nodeInfo.gamePoint
    uiElemsBinder.targetScoreTxt.text = nodeInfo.targetPoint
    uiElemsBinder.bossNameTxt.text = self.transformerCardModel:GetEnemyName(nodeInfo.modeEffectId, nodeInfo.type, basicInfo.mode)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.jixuButtonObj,self.OnClickClose);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.logButton,self.OnClickLog);
end

function M:OnClickLog()
    UIHelper.ShowView(UIViewDef.TransformerCardLog)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.TransformerCardOffline)
    self:Close()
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
