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
---@class ArchivesTeamOverviewViewBinder
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field logo UnityEngine.Component
---@field teamName UnityEngine.UI.Text
---@field teamDes UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
---@field bg UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ArchivesTeamOverviewViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(teamCfg)
    --self.timerTable = TimerTable.new()
    self.teamCfg=teamCfg
    self.uiElemsBinder.teamName.text=i18NStr[self.teamCfg.camp_name]
    self.uiElemsBinder.teamDes.text=i18NStr[self.teamCfg.camp_desc]
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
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
-------------------------------------------事件----------------------------------------------------
function M:OnClickClose()
    self:Close()
end

function M:OnClickBackMain()
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesTeamMain)
end

return M
