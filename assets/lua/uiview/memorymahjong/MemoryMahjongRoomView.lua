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
local PlayerHead = require "UIView/Common/PlayerHead"

local FMAction = EnumDefine.FriendMatchPlayerAction

local BtnStateType = {
    None = 0,
    Start = 1,
    CanNotStart = 2,
    Ready = 3,
    NotReady = 4,
}

local BtnStateSpriteName = {
    [BtnStateType.Start] = "center_readybutton_frame",
    [BtnStateType.CanNotStart] = "center_readybutton_frame",
    [BtnStateType.Ready] = "center_unreadybutton_frame",
    [BtnStateType.NotReady] = "center_unreadybutton_frame",
}

local BtnStateName = {
    [BtnStateType.Start] = "act_kakegurui_event_mg_private_start",
    [BtnStateType.CanNotStart] = "act_kakegurui_event_mg_private_start",
    [BtnStateType.Ready] = "act_kakegurui_event_mg_private_ready",
    [BtnStateType.NotReady] = "act_kakegurui_event_mg_private_prepare",
}

local RankPlayerCnt = 4

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MemoryMahjongRoomViewBinder
---@field ownerName UnityEngine.GameObject
---@field ownerRankedIcon UnityEngine.UI.Image
---@field ownerReadyTips UnityEngine.UI.Image
---@field ownerPlayerHead UnityEngine.GameObject
---@field ownerTitle UnityEngine.UI.Image
---@field friendInfo UnityEngine.GameObject
---@field friendNullTips UnityEngine.GameObject
---@field friendName UnityEngine.GameObject
---@field friendRankedIcon UnityEngine.UI.Image
---@field friendReadyTips UnityEngine.UI.Image
---@field friendPlayerHead UnityEngine.GameObject
---@field friendTitle UnityEngine.UI.Image
---@field kickBtn UnityEngine.GameObject
---@field startOrReadyBtn UnityEngine.GameObject
---@field startOrReadyBtnImg UnityEngine.UI.Image
---@field roomNumText UnityEngine.UI.Text
---@field ruleBtn UnityEngine.GameObject
---@field inviteBtn UnityEngine.GameObject
---@field copyBtn UnityEngine.GameObject
---@field quitBtn UnityEngine.GameObject
---@field ownerInfo UnityEngine.GameObject
---@field roomRuleBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type MemoryMahjongRoomViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    self.loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.ownerPlayerHead = PlayerHead.new(uiElemsBinder.ownerPlayerHead, self.uiResLoaderCmptCache)
    self.friendPlayerHead = PlayerHead.new(uiElemsBinder.friendPlayerHead, self.uiResLoaderCmptCache)

    self.ownerPlayerInfo = nil
    self.friendPlayerInfo = nil
    self.roomId = nil
    self.roomInfo = nil
    self.isOwner = false
    self.btnStateType = BtnStateType.None
end

function M:OnShow(roomId, data)
    UIHelper.CloseOtherFriendRoom(UIViewDef.MemoryMahjongRoom)
    self.memoryModel:ClearAllRoomUserFlag()

    if data then
        self:UpdateRoomInfo(data)
    elseif roomId then
        self.memoryModel:getMemoryFriendRoomInfo(roomId)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleBtn, self.OnRoomRuleBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.roomRuleBtn, self.OnRoomRuleBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.quitBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.startOrReadyBtn, self.OnStartOrReadyBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.kickBtn, self.OnKickBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.inviteBtn, self.OnInviteBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.copyBtn, self.OnCopyBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ownerPlayerHead, self.OnPlayerHeadClick, true)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.friendPlayerHead, self.OnPlayerHeadClick, false)

    Event.AddSelfListener(self, NetEvt.getMemoryFriendRoomInfo, self.OnGetMemoryFriendRoomInfo)
    Event.AddSelfListener(self, NetEvt.cmd_memory_friend_room_action, self.OnCmdMemoryFriendRoomAction)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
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

function M:UpdateRoomInfo(data)
    self.roomInfo = data
    self.roomId = data.Id
    self.uiElemsBinder.roomNumText.text = string.format(i18NStr.act_kakegurui_event_mg_private_roomID,tostring(data.roomNum or ""))
    self:UpdatePlayersInfo()
end

function M:UpdatePlayersInfo()
    self.ownerPlayerInfo = nil
    self.friendPlayerInfo = nil
    self.isOwner = false

    for _, player in ipairs(self.roomInfo and self.roomInfo.players or {}) do
        if player.isOwner then
            self.ownerPlayerInfo = player
            self.isOwner = player.userID == self.loginModel:GetUserID()
        else
            self.friendPlayerInfo = player
        end
    end
    self:UpdateBtnShow()
    self:UpdateOwnerInfo()
    self:UpdateFriendInfo()
    self:UpdateReadyOrStartBtnState()
end

function M:UpdateBtnShow()
    self.uiElemsBinder.ruleBtn:SetActive(self.isOwner)
    self.uiElemsBinder.inviteBtn:SetActive(self.isOwner)
    self.uiElemsBinder.copyBtn:SetActive(self.isOwner)
    self.uiElemsBinder.quitBtn:SetActive(true)
end

function M:UpdateOwnerInfo()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.ownerInfo:SetActive(self.ownerPlayerInfo ~= nil)
    if self.ownerPlayerInfo then
        self:InnerUpdatePlayerInfo(self.ownerPlayerInfo, self.ownerPlayerHead, uiElemsBinder.ownerTitle, uiElemsBinder.ownerRankedIcon, uiElemsBinder.ownerName, uiElemsBinder.ownerNotReadyGo, uiElemsBinder.ownerReadyGo, uiElemsBinder.ownerReadyTipsText,uiElemsBinder.myHomeOwnerGo)
    end
end

function M:UpdateFriendInfo()
    local uiElemsBinder = self.uiElemsBinder
    local playerInfo = self.friendPlayerInfo
    uiElemsBinder.friendInfo:SetActive(playerInfo ~= nil)
    uiElemsBinder.friendNullTips:SetActive(playerInfo == nil)
    uiElemsBinder.kickBtn:SetActive(playerInfo ~= nil and self.isOwner)

    if playerInfo then
        self:InnerUpdatePlayerInfo(playerInfo, self.friendPlayerHead, uiElemsBinder.friendTitle, uiElemsBinder.friendRankedIcon, uiElemsBinder.friendName, uiElemsBinder.friendNotReadyGo, uiElemsBinder.friendReadyGo, uiElemsBinder.friendReadyTipsText,uiElemsBinder.otherHomeOwnerGo)
    end
end

function M:InnerUpdatePlayerInfo(playerInfo, head, titleImg, rankImg, nameObj, notReadyGo, readyGo, readyText, ownerGo)
    head:SetData(playerInfo.profileFrameId, playerInfo.roleId, playerInfo.skinId, playerInfo.model, playerInfo.headID)
    CommonHelper.LoadTitle(titleImg, playerInfo.titleID or 0, self.uiResLoaderCmptCache)

    local stageLevel = playerInfo.stageLevel and playerInfo.stageLevel[tostring(RankPlayerCnt)] or 0
    rankImg.sprite = self.uiResLoaderCmptCache:LoadRankedIcon(stageLevel, RankPlayerCnt)

    local nickName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game, playerInfo)
    UIHelper.SetCommNameTagShow(nameObj, self.uiResLoaderCmptCache, nickName, playerInfo.userTag, EnumDefine.NameTagLayoutType.Mid)

    local isReady = playerInfo.status == 1
    notReadyGo:SetActive(not isReady)
    readyGo:SetActive(isReady)
    readyText.text = isReady and i18NStr.act_kakegurui_event_mg_private_ready or i18NStr.act_kakegurui_event_mg_private_notReady

    ownerGo:SetActive(playerInfo.isOwner)
end

function M:UpdateReadyOrStartBtnState()
    local isReady = self.friendPlayerInfo and self.friendPlayerInfo.status == 1
    if self.isOwner then
        self.btnStateType = isReady and BtnStateType.Start or BtnStateType.CanNotStart
    else
        self.btnStateType = isReady and BtnStateType.Ready or BtnStateType.NotReady
    end

    local spriteName = BtnStateSpriteName[self.btnStateType]
    self.uiElemsBinder.startOrReadyBtnText.text = i18NStr[BtnStateName[self.btnStateType]]
    self.uiElemsBinder.startOrReadyBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MemoryMahjongInvite", spriteName)
    self.uiElemsBinder.startOrReadyBtn:SetActive(true)
end

function M:OnRuleBtnClick()
    UIHelper.ShowView(UIViewDef.MemoryMahjongRule)
end

function M:OnRoomRuleBtnClick()
    if self.roomInfo then
        UIHelper.ShowView(UIViewDef.MemoryMahjongRoomSetting, self.isOwner, self.roomInfo.rule, self.roomId,function(rule)
            self.memoryModel:friendMemoryPlayerAction(self.roomId, FMAction.ChangeRule, nil, rule)
        end)
    end
end

function M:OnPlayerHeadClick(go, isOwner)
    local playerInfo = isOwner and self.ownerPlayerInfo or self.friendPlayerInfo
    if playerInfo then
        UIHelper.ShowView(UIViewDef.PersonalPopup, playerInfo.userID)
    end
end

function M:OnClickClose()
    if self.roomInfo and #(self.roomInfo.players or {}) > 1 then
        CommonHelper.ShowConfirm(i18NStr.ROOM_CLOSE_TIP, function()
            self:InnerClose()
        end)
    else
        self:InnerClose()
    end
end

function M:InnerClose()
    if self.roomId then
        self.memoryModel:friendMemoryPlayerAction(self.roomId, FMAction.Leave)
    end
    self:Close()
end

function M:OnStartOrReadyBtnClick()
    if not self.roomId then
        return
    end

    if self.btnStateType == BtnStateType.Start then
        self.memoryModel:friendMemoryPlayerAction(self.roomId, FMAction.Start)
    elseif self.btnStateType == BtnStateType.Ready then
        self.memoryModel:friendMemoryPlayerAction(self.roomId, FMAction.Cancel)
    elseif self.btnStateType == BtnStateType.NotReady then
        self.memoryModel:friendMemoryPlayerAction(self.roomId, FMAction.Ready)
    end
end

function M:OnKickBtnClick()
    if self.friendPlayerInfo and self.roomId then
        local strs = string.format(i18NStr.act_kakegurui_event_mg_private_confirmRemove,self.friendPlayerInfo.nickName)
        CommonHelper.ShowConfirm(strs,function()
            self.memoryModel:friendMemoryPlayerAction(self.roomId, FMAction.Kick, self.friendPlayerInfo.userID)
        end)
    end
end

function M:OnInviteBtnClick()
    if not self.roomInfo then
        return
    end

    local rule = {
        round = 1,
        playerCount = 2,
    }
    UIHelper.ShowView(UIViewDef.FriendInvite, self.roomInfo, self.roomInfo.players, rule, EnumDefine.GameModeType.MemoryMahjong)
end

function M:OnCopyBtnClick()
    if self.roomInfo then
        csharp.NativeBridge.CopyTextToClipboard(self.roomInfo.roomNum)
        CommonHelper.ShowTips(i18NStr.COPY_LINK_SUCCESS)
    end
end

function M:OnGetMemoryFriendRoomInfo(data)
    self:UpdateRoomInfo(data)
end

function M:OnCmdMemoryFriendRoomAction(data)
    if not data or not self.roomInfo then
        return
    end

    local player, index = self:GetPlayerInfo(data.userID)
    if data.action == FMAction.Enter then
        if not player then
            table.insert(self.roomInfo.players, data.player)
        else
            self.roomInfo.players[index] = data.player or player
        end
        self:UpdatePlayersInfo()
    elseif data.action == FMAction.Ready then
        if player then
            player.status = 1
        end
        self:UpdatePlayersInfo()
    elseif data.action == FMAction.Cancel then
        if player then
            player.status = 0
        end
        self:UpdatePlayersInfo()
    elseif data.action == FMAction.StartOverTime then
        local myUserId = self.playerModel:GetUserID()
        if myUserId == data.userID and self.isOwner then
            CommonHelper.ShowConfirm1(i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_3)
            self:Close()
        else
            self:RemovePlayerInfo(data.userID)
            self:ChangeOwner(data.ownerId)
            self:UpdatePlayersInfo()
        end
    elseif data.action == FMAction.Kick then
        local myUserId = self.playerModel:GetUserID()
        if myUserId == data.userID then
            if self.ownerPlayerInfo then
                local nickName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend, self.ownerPlayerInfo)
                CommonHelper.ShowConfirm1(string.format(i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_2, nickName))
            end
            self:Close()
        else
            self:RemovePlayerInfo(data.userID)
            self:UpdatePlayersInfo()
        end
    elseif data.action == FMAction.Leave then
        local myUserId = self.playerModel:GetUserID()
        if player and data.userID ~= myUserId then
            self:RemovePlayerInfo(data.userID)
            if player.isOwner then
                self:ChangeOwner(data.ownerId)
            end
            self:UpdatePlayersInfo()
        end
    elseif data.action == FMAction.ChangeRule then
        self.roomInfo.rule = data.rule
    end
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        self:Close()
    end
end

function M:ChangeOwner(ownerId)
    local player = self:GetPlayerInfo(ownerId)
    if player then
        player.isOwner = true
        player.status = 1
    end
end

function M:GetPlayerInfo(userId)
    for i, player in ipairs(self.roomInfo and self.roomInfo.players or {}) do
        if player.userID == userId then
            return player, i
        end
    end
end

function M:RemovePlayerInfo(userId)
    for i, player in ipairs(self.roomInfo and self.roomInfo.players or {}) do
        if player.userID == userId then
            table.remove(self.roomInfo.players, i)
            return
        end
    end
end

return M
