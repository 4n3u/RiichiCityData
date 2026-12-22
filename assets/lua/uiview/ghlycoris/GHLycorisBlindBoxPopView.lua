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
---@class GHLycorisBlindBoxPopViewBinder
---@field closeBtn UnityEngine.GameObject
---@field confirmBtn UnityEngine.GameObject
---@field cancleBtn UnityEngine.GameObject
---@field confirm_txt UnityEngine.UI.Text
---@field cancle_txt UnityEngine.UI.Text
---@field title UnityEngine.UI.Text
---@field content UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type GHLycorisBlindBoxPopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(ok_cb,cancel_cb)
    self.ok_cb = ok_cb
    self.cancel_cb = cancel_cb
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickOK)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancel)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOK()
    self:Close()
    if self.ok_cb then
        self.ok_cb()
    end
end

function M:OnClickCancel()
    self:Close()
    if self.cancel_cb then
        self.cancel_cb()
    end
end


--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
