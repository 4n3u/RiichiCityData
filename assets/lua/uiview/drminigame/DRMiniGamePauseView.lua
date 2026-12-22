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
---@class DRMiniGamePauseViewBinder
---@field restart UnityEngine.GameObject
---@field exit UnityEngine.GameObject
---@field goOn UnityEngine.GameObject
---@field timeImg UnityEngine.UI.Image
---@field exitTextTxt UnityEngine.UI.Text
---@field restartTextTxt UnityEngine.UI.Text
---@field goOnTextTxt UnityEngine.UI.Text
---@field helpButtonObj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DRMiniGamePauseViewBinder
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
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.restart, self.OnClickRestart)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.exit, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.goOn, self.OnClickGoOn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.helpButtonObj, self.OnClickHelp)
end

function M:OnClickRestart()
    Event.Brocast(InternalEvt.drMusicGameRestart);
    self:Close();
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.drMusicGameExit);
    self:Close();
end

function M:OnClickGoOn()
    Event.Brocast(InternalEvt.drMusicGameContinue);
    self:Close();
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.DRMiniGameHelp)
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
