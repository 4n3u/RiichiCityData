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
---@class ResplendentLadderFirstPosterViewBinder
---@field role UnityEngine.UI.Image
---@field logo UnityEngine.UI.Image
---@field name UnityEngine.UI.Text
---@field shiningVal UnityEngine.UI.Text
---@field close UnityEngine.GameObject
---@field screen UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ResplendentLadderFirstPosterViewBinder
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
    ---@type dazzlingRoleRankInfo
    self.roleData = roleData;
    self.uiElemsBinder.name.text = i18NStr["role_name_" .. self.roleData.roleID];
    self.uiElemsBinder.shiningVal.text = self.roleData.value;
    UIHelper.LoadRoleImg(self.roleData.roleID, 0,0, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.FriendRoomReady)
    SoundManager.Play("shining_ladder_top1",SoundType.UIBg)

    if self.roleData.roleID == 10012 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.5, 1.5, 1.5)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-329.07,-323.1)
    elseif self.roleData.roleID == 10016 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.5, 1.5, 1.5)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-337.9,-402.98)
    elseif self.roleData.roleID == 10024 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.5, 1.5, 1.5)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-585,-314)
    elseif self.roleData.roleID == 10035 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.5, 1.5, 1.5)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-359.65,-608.9)
    elseif self.roleData.roleID == 10048 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.7, 1.7, 1.7)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-358.7,-451.1)
    elseif self.roleData.roleID == 10041 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.6, 1.6, 1.6)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-321.1,-33.5)
    elseif self.roleData.roleID == 10057 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.6, 1.6, 1.6)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-387.45,-35.4)
    elseif self.roleData.roleID == 10066 then
        self.uiElemsBinder.role.transform.localScale = Vector3.New(1.4, 1.4, 1.4)
        self.uiElemsBinder.role.transform.anchoredPosition = Vector2.New(-394.8,-346.3)
    end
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
