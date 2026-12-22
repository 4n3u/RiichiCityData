local UIViewBase = require "Modules/UIView/UIViewBase"
local PlayerHead = require "UIView/Common/PlayerHead"

local FMAction = EnumDefine.FriendMatchPlayerAction

local BtnStateType = {
    None = 0,
    Start = 1,
    CanNotStart = 2,
    Ready = 3,
    NotReady = 4
}

local BtnStateSpriteName = {
    [BtnStateType.Start] = "StartBtn",
    [BtnStateType.CanNotStart] = "StartBtnGrey",
    [BtnStateType.Ready] = "CancelReady",
    [BtnStateType.NotReady] = "ReadyBtn",
}

local RankPlayerCnt = 4

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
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
    UIHelper.CloseOtherFriendRoom(UIViewDef.AK2PFriendReady)

    self.ak2pModel:ClearAllRoomUserFlag()

    if data then
        self:UpdateRoomInfo(data)
    elseif roomId then
        self.ak2pModel:getAkFriendRoomInfo(roomId)
    end
end

function M:UpdateRoomInfo(data)
    self.roomInfo = data
    self.roomId = data.Id

    self.uiElemsBinder.roomNumText.text = string.format(i18NStr.act_ak_2p_room_number, data.roomNum)
    self:UpdatePlayersInfo()
end

function M:UpdateOwnerInfo()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.ownerInfo:SetActive(true)
    self:InnerUpdatePlayerInfo(self.ownerPlayerInfo, self.ownerPlayerHead, uiElemsBinder.ownerTitle, uiElemsBinder.ownerRankedIcon, uiElemsBinder.ownerName, uiElemsBinder.ownerReadyTips)
end

function M:UpdateFriendInfo()
    local uiElemsBinder = self.uiElemsBinder
    local playerInfo = self.friendPlayerInfo

    uiElemsBinder.friendInfo:SetActive(playerInfo ~= nil)
    uiElemsBinder.friendNullTips:SetActive(playerInfo == nil)

    if playerInfo then
        self:InnerUpdatePlayerInfo(playerInfo, self.friendPlayerHead, uiElemsBinder.friendTitle, uiElemsBinder.friendRankedIcon, uiElemsBinder.friendName, uiElemsBinder.friendReadyTips)
        uiElemsBinder.kickBtn:SetActive(self.isOwner)
    end
end

function M:InnerUpdatePlayerInfo(playerInfo, head, titleImg, rankImg, nameObj, readyTipsImg)
    head:SetData(playerInfo.profileFrameId, playerInfo.roleId, playerInfo.skinId, playerInfo.model)

    CommonHelper.LoadTitle(titleImg, playerInfo.titleID or 0, self.uiResLoaderCmptCache)
    local stageLevel = playerInfo.stageLevel[tostring(RankPlayerCnt)]
    rankImg.sprite = self.uiResLoaderCmptCache:LoadRankedIcon(stageLevel, RankPlayerCnt)

    local nickName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game, playerInfo)
    UIHelper.SetCommNameTagShow(nameObj, self.uiResLoaderCmptCache, nickName, playerInfo.userTag, EnumDefine.NameTagLayoutType.Mid)

    local isReady = playerInfo.status == 1
    local spriteName = isReady and "ReadyTips" or "NotReadyTips"
    readyTipsImg.sprite = LocalizationUtil.GetLanSprite(spriteName, "AK2PFriendReady", self.uiResLoaderCmptCache)
end

function M:UpdateReadyOrStartBtnState()
    local uiElemsBinder = self.uiElemsBinder

    local isReady = self.friendPlayerInfo and self.friendPlayerInfo.status == 1
    if self.isOwner then
        self.btnStateType = isReady and BtnStateType.Start or BtnStateType.CanNotStart
    else
        self.btnStateType = isReady and BtnStateType.Ready or BtnStateType.NotReady
    end
    local spriteName = BtnStateSpriteName[self.btnStateType]
    uiElemsBinder.startOrReadyBtnImg.sprite = LocalizationUtil.GetLanSprite(spriteName, "AK2PFriendReady", self.uiResLoaderCmptCache)
    uiElemsBinder.startOrReadyBtn:SetActive(true)
end

function M:UpdatePlayersInfo()
    self.ownerPlayerInfo = nil
    self.friendPlayerInfo = nil
    self.isOwner = false
    for i, v in ipairs(self.roomInfo.players) do
        if v.isOwner then
            self.ownerPlayerInfo = v
            self.isOwner = v.userID == self.loginModel:GetUserID()
        else
            self.friendPlayerInfo = v
        end
    end

    self:UpdateOwnerInfo()
    self:UpdateFriendInfo()
    self:UpdateReadyOrStartBtnState()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleBtn, self.OnRuleBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.roomRuleBtn, self.OnRoomRuleBtnClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.quitBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.startOrReadyBtn, self.OnStartOrReadyBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.kickBtn, self.OnKickBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.inviteBtn, self.OnInviteBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.copyBtn, self.OnCopyBtnClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ownerPlayerHead, self.OnPlayerHeadClick, true)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.friendPlayerHead, self.OnPlayerHeadClick, false)

    Event.AddSelfListener(self, NetEvt.getAkFriendRoomInfo, self.OnGetAkFriendRoomInfo)
    Event.AddSelfListener(self, NetEvt.cmd_Ak_friend_room_action, self.OnCmdAkFriendRoomAction)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
end

function M:OnRuleBtnClick()
    UIHelper.ShowView(UIViewDef.AK2PGameRule)
end

function M:OnRoomRuleBtnClick()
    if not self.roomId then
        return
    end

    UIHelper.ShowView(UIViewDef.AK2PRoomSetting, self.isOwner, self.roomInfo.rule, self.roomId)
end

function M:OnPlayerHeadClick(go, isOwner)
    local playerInfo

    if isOwner then
        playerInfo = self.ownerPlayerInfo
    else
        playerInfo = self.friendPlayerInfo
    end

    if playerInfo then
        UIHelper.ShowView(UIViewDef.PersonalPopup, playerInfo.userID)
    end
end

function M:OnClickClose()
    if #self.roomInfo.players > 1 then
        local tip = i18NStr.ROOM_CLOSE_TIP
        CommonHelper.ShowConfirm(tip,function()
            self:InnerClose()
        end)
    else
        self:InnerClose()
    end
end

function M:InnerClose()
    if self.roomId then
        self.ak2pModel:friendAkPlayerAction(self.roomId, FMAction.Leave)
    end
    self:Close()
end

function M:OnStartOrReadyBtnClick()
    if not self.roomId then
        return
    end

    if self.btnStateType == BtnStateType.Start then
        self.ak2pModel:friendAkPlayerAction(self.roomId, FMAction.Start)
    elseif self.btnStateType == BtnStateType.Ready then
        self.ak2pModel:friendAkPlayerAction(self.roomId, FMAction.Cancel)
    elseif self.btnStateType == BtnStateType.NotReady then
        self.ak2pModel:friendAkPlayerAction(self.roomId, FMAction.Ready)
    end
end

function M:OnKickBtnClick()
    if not self.friendPlayerInfo or not self.roomId then
        return
    end

    self.ak2pModel:friendAkPlayerAction(self.roomId, FMAction.Kick, self.friendPlayerInfo.userID)
end

function M:OnInviteBtnClick()
    if not self.roomInfo then
        return
    end

    local rule = {
        round = 1,
        playerCount = 2,
    }

    UIHelper.ShowView(UIViewDef.FriendInvite, self.roomInfo, self.roomInfo.players, rule, EnumDefine.GameModeType.AK2P)
end

function M:OnCopyBtnClick()
    local content = self.roomInfo.roomNum
    csharp.NativeBridge.CopyTextToClipboard(content)
    CommonHelper.ShowTips(i18NStr.COPY_LINK_SUCCESS)
end

function M:OnGetAkFriendRoomInfo(data)
    self:UpdateRoomInfo(data)
end

function M:OnCmdAkFriendRoomAction(data)
    if not data or not self.roomInfo then
        return
    end

    local player, index = self:GetPlayerInfo(data.userID)

    if data.action == FMAction.Enter then
        if not player then
            table.insert(self.roomInfo.players, data.player)
        else
            self.roomInfo.players[index] = player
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
            local nickName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend, newOwnerPlayerInfo)
            local msg = string.format(i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_1, nickName)
            CommonHelper.ShowConfirm1(msg)
            self:UpdatePlayersInfo()
        end
    elseif data.action == FMAction.Kick then
        local myUserId = self.playerModel:GetUserID()
        if myUserId == data.userID then
            if self.ownerPlayerInfo then
                local nickName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend, self.ownerPlayerInfo)
                local msg = string.format(i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_2, nickName)
                CommonHelper.ShowConfirm1(msg)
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
                --产生新房主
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
    for i, v in ipairs(self.roomInfo.players) do
        if v.userID == userId then
            return v, i
        end
    end
    return nil
end

function M:RemovePlayerInfo(userId)
    for i, v in ipairs(self.roomInfo.players) do
        if v.userID == userId then
            table.remove(self.roomInfo.players, i)
            return
        end
    end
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