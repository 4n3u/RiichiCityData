--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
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
---@class ShiningLadderFirstPosterViewBinder
---@field role UnityEngine.UI.Image
---@field logo UnityEngine.UI.Image
---@field name UnityEngine.UI.Text
---@field shiningVal UnityEngine.UI.Text
---@field close UnityEngine.GameObject
---@field screen UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ShiningLadderFirstPosterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(roleData)
    --self.timerTable = TimerTable.new()
    ---@type sparkleRoleRankInfo
    self.roleData = roleData;
    self.uiElemsBinder.name.text = i18NStr["role_name_" .. self.roleData.roleID];
    self.uiElemsBinder.shiningVal.text = self.roleData.value;
    UIHelper.LoadRoleImg(self.roleData.roleID, 0,0, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.GameResultFinal)
    SoundManager.Play("shining_ladder_top1",SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.close, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.screen, self.OnClickScreen)
end

function M:OnClickScreen()
    CommonHelper.CaptureScreenshot()
end

function M:OnClickClose()
    self:Close();
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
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

return M
