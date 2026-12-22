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
---@class SelfBuildMainViewBinder
---@field closeBtn UnityEngine.GameObject
---@field createBtn UnityEngine.GameObject
---@field createTipBtn UnityEngine.GameObject
---@field rTPanel UnityEngine.GameObject
---@field ruleTipsBtn UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field friendRoomPanel UnityEngine.GameObject
---@field selfBuildPanel UnityEngine.GameObject
function M:OnBindVariable()
    ---@type SelfBuildMainViewBinder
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
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.friendRoomPanel, self.OnClickFriend)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.selfBuildPanel, self.OnClickSelfBuild)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleTipsBtn, self.OnClickTips)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

function M:OnClickClose()
    self:Close();
end

function M:OnClickFriend()
    CommonHelper.GameFlowLog("homepage3_core_game_friendly_click")
    UIHelper.ShowView(UIViewDef.FriendRoomMain)
end

function M:OnClickSelfBuild()
    CommonHelper.GameFlowLog("homepage3_core_game_custou_click")
    UIHelper.ShowView(UIViewDef.TournamentBuildHall,2,false)
end

function M:OnClickTips()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Friend)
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
