--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/7 18:59:48
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend)
    self.friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
end

function M:OnShow()

    self:ShowInviteMsg()
end

function M:ShowInviteMsg()

    local invite_data = self.friendModel:PopInviteData()
    if invite_data then
        self.invite_data = invite_data
        local uiElemsBinder = self.uiElemsBinder
        local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,invite_data)
        local game_name = self:GetGameName(invite_data)
        uiElemsBinder.askTxt.text = string.format(i18NStr.FR_INVITE_NOTICE,show_nick_name or "",game_name or "")
    else
        self:OnClickClose()
    end
end

function M:GetGameName(data)
    if data == nil then
        return 
    end
    
    if data.gamePlay == EnumDefine.GamePlayType.Match then
        if data.period == 2 then--大奖赛
            if data.matchStage == data.stageNum then--决赛
                return i18NStr.GRAND_PRIX_SCHEDULE_STATE_3;
            elseif data.matchStage == data.stageNum - 1 then--半决赛
                return i18NStr.GRAND_PRIX_SCHEDULE_STATE_2;
            else
                return string.format(i18NStr.GRAND_PRIX_SCHEDULE_STATE_1,data.matchStage)
            end
        else
            local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. data.round]
            local playerCountName
            if data.playerCount == 3 then
                playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
            else
                playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
            end
            return string.format("%s-%s",playerCountName, roundName)
        end
    elseif data.gamemode == EnumDefine.GameModeType.AK2P then
        return i18NStr.act_ak_2p_gamename
    elseif data.gamemode == EnumDefine.GameModeType.MemoryMahjong then
        return i18NStr.act_kakegurui_event_mg_private_title
    elseif data.gamemode == EnumDefine.GameModeType.Seventeen then
        return string.format("%s- %s",i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount],i18NStr.Casual_Game_Seventeen_Steps)
    elseif data.gamemode == EnumDefine.GameModeType.QingYiSeTrial then
        return string.format("%s- %s",i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount],i18NStr.FRIEND_ROOM_CREATE_CHINITSU)
    elseif data.gamemode == EnumDefine.GameModeType.DirectiveWar then
        return string.format("%s- %s",i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount],i18NStr.PLAY_NAME_6)
    else
        local stageName
        if data.stageType == 0 then
            stageName = ""
        else
            stageName = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. data.stageType]
        end
        local arg = {
            [1] = i18NStr.TOURNAMENT_CREATE_ROUND_2,
            [2] = i18NStr.TOURNAMENT_CREATE_ROUND_1,
            [3] = i18NStr.TOURNAMENT_CREATE_ROUND_3,
        }
        local roundName = arg[data.round]
        local playerCountName
        if data.playerCount == 3 then
            playerCountName = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3
        else
            playerCountName = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4
        end

        local format_str = "%s-%s-%s"
        if stageName == "" then
            format_str = "%s-%s%s"
        end
        return string.format(format_str,playerCountName, stageName, roundName)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOk) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.cancelBtn,self.OnClickClose)
    ---NET EVENT
    Event.AddSelfListener(self, InternalEvt.enterFriendMatch,self.OnEnterFriendMatch)
    Event.AddSelfListener(self, NetEvt.cmd_invite_friend,self.OnCmdInviteFriend)
    Event.AddSelfListener(self, NetEvt.enterAkFriendRoom, self.OnEnterAkFriendRoom)
    Event.AddSelfListener(self, NetEvt.enterMemoryFriendRoom, self.OnEnterAkFriendRoom)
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

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    if self.invite_data == nil then
        return
    end
    local room_num = self.invite_data.roomNum
    if room_num then
        self.friendModel:CleanInviteList()
        local curProceType = GameModules.ProceMgr:GetCurrProceType()
        local gameMode = self.invite_data.gamemode

        if curProceType == EProceStateType.Hall then
            if gameMode == EnumDefine.GameModeType.AK2P then
                self.ak2pModel:enterAkFriendRoom(room_num)
            elseif gameMode == EnumDefine.GameModeType.MemoryMahjong then
                self.memoryModel:enterMemoryFriendRoom(room_num)
            else
                self.friendRoomModel:enterFriendMatch(room_num)
            end
        else
            --先退出。。。
            Event.Brocast(InternalEvt.inviteAccept,room_num,gameMode)
        end
    end
end

function M:OnEnterFriendMatch(data,req_data)
    self:OnClickClose()
end

function M:OnEnterAkFriendRoom()
    self:OnClickClose()
end

function M:OnCmdInviteFriend(data)

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
    uiElemsBinder.title.text = i18NStr.FR_INVITE_TIT
end

return M
