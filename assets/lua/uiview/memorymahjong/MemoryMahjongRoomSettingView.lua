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

local FixedTimeOptions = { 10, 20, 30, 60, 120 }
local DefaultFixedTime = 20

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MemoryMahjongRoomSettingViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field okBtn UnityEngine.GameObject
---@field toogle UnityEngine.GameObject
---@field title UnityEngine.UI.Image
---@field okText UnityEngine.UI.Text
---@field toogleLayout UnityEngine.RectTransform
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type MemoryMahjongRoomSettingViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.toggleItems = {}
    self.selectedFixedTime = DefaultFixedTime
    self.isOwner = false
    self.roomId = nil
    self.confirmCallback = nil
    self:InitToggles()
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
end

function M:OnShow(isOwner, rule, roomId, confirmCallback)
    self.isOwner = isOwner == true
    self.roomId = roomId
    self.confirmCallback = confirmCallback
    self.selectedFixedTime = rule and rule.fixedTime or DefaultFixedTime
    self:RefreshToggles()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.confirmCallback = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:InitToggles()
    if #self.toggleItems > 0 then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.toogle:SetActive(false)
    self.toggleItems = {}

    for i, fixedTime in ipairs(FixedTimeOptions) do
        local go = FunctionUtil.newObject(uiElemsBinder.toogle, uiElemsBinder.toogleLayout)
        go:SetActive(true)
        local binder = CommonHelper.GetUIElemBinder(go)
        self.toggleItems[i] = {
            go = go,
            binder = binder,
            fixedTime = fixedTime,
        }

        if binder.unSelectText then
            binder.unSelectText.text = fixedTime .. "s"
        end
        if binder.selectText then
            binder.selectText.text = fixedTime .. "s"
        end

        UITools.AddSelfClickHandleSafe(self, binder.toogleClick or go, self.OnToggleClick, fixedTime)
    end
end

function M:RefreshToggles()
    for _, item in ipairs(self.toggleItems or {}) do
        local selected = item.fixedTime == self.selectedFixedTime
        if item.binder.select then
            item.binder.select:SetActive(selected)
        end
        if item.binder.unSelect then
            item.binder.unSelect:SetActive(not selected)
        end
    end
end

function M:OnToggleClick(go, fixedTime)
    self.selectedFixedTime = fixedTime
    self:RefreshToggles()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local rule = {
        fixedTime = self.selectedFixedTime,
    }
    if self.confirmCallback then
        self.confirmCallback(rule)
    end
    self:Close()
end

return M
