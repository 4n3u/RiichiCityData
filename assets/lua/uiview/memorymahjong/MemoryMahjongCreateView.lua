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

local MAX_ROOM_ID_LEN = 6
local DEFAULT_FIXED_TIME = 20

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MemoryMahjongCreateViewBinder
---@field clearBtn UnityEngine.GameObject
---@field deleteBtn UnityEngine.GameObject
---@field inputTips UnityEngine.GameObject
---@field joinBtn UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field codeText UnityEngine.UI.Text
---@field code UnityEngine.GameObject
---@field createBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type MemoryMahjongCreateViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    self.roomId = ""
end

function M:OnShow()
    self:ClearNum()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.backBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.createBtn, self.OnCreateBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.clearBtn, self.OnClearBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.deleteBtn, self.OnDeleteBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.joinBtn, self.OnJoinBtnClick)

    for i, v in ipairs(uiElemsBinder.numBtns or {}) do
        UITools.AddSelfClickHandleSafe(self, v, self.OnNumBtnClick, i - 1)
    end

    Event.AddSelfListener(self, NetEvt.createMemoryFriendRoom, self.OnCreateMemoryFriendRoom)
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

function M:AddNum(num)
    if #self.roomId >= MAX_ROOM_ID_LEN then
        return
    end
    self.roomId = self.roomId .. tostring(num)
    self:RefreshInput()
end

function M:DelNum()
    local len = #self.roomId
    if len <= 0 then
        return
    end
    self.roomId = string.sub(self.roomId, 1, len - 1)
    self:RefreshInput()
end

function M:ClearNum()
    self.roomId = ""
    self:RefreshInput()
end

function M:RefreshInput()
    local uiElemsBinder = self.uiElemsBinder
    local len = #self.roomId
    uiElemsBinder.inputTips:SetActive(len <= 0)
    uiElemsBinder.code:SetActive(len > 0)
    uiElemsBinder.codeText.text = self.roomId
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("MemoryMahjongCreatePanel_Chu")
    self:DelayClose(0.25)
end

function M:OnCreateBtnClick()
    UIHelper.ShowView(UIViewDef.MemoryMahjongRoomSetting, true, { fixedTime = DEFAULT_FIXED_TIME }, nil, function(rule)
        self.memoryModel:createMemoryFriendRoom(rule)
    end)
end

function M:OnNumBtnClick(go, num)
    self:AddNum(num)
end

function M:OnClearBtnClick()
    self:ClearNum()
end

function M:OnDeleteBtnClick()
    self:DelNum()
end

function M:OnJoinBtnClick()
    if #self.roomId < MAX_ROOM_ID_LEN then
        return
    end
    self.memoryModel:enterMemoryFriendRoom(self.roomId)
end

function M:OnCreateMemoryFriendRoom(data)
    local roomNum = type(data) == "table" and data.roomNum or data
    if roomNum then
        self.memoryModel:enterMemoryFriendRoom(roomNum)
    end
end

return M
