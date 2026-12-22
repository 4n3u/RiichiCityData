--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/8 14:58:54
    Comment: 
]]
local TimerTable      = require "Common/TimerTable"
local UIListView      = require "UIView/Common/UIListView"
local UIViewBase      = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M               = class(UIViewBase)
local PlayGameState   = EnumDefine.PlayGameState

local friend_line_state = {
    [1] = "FR_ONLINE",
    [2] = "FR_STATE_2",
    [3] = "FR_STATE_3"
}

local color_format = {
    [1] = "<color=#27D15B>%s</color>",
    [2] = "<color=#DB8C27>%s</color>",
    [3] = "<color=#768689>%s</color>"
}

local color_list = {
    [1] = Color.New(255 / 255,177 / 255,53 / 255,1),
    [2] = Color.New(117 / 255,135 / 255,137 / 255,1),
    [3] = Color.New(162 / 255,202 / 255,7 / 255,1),
}

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(38 / 255, 56 / 255, 94 / 255, 1),
}



local rank_pos_config = {

    [4] = {
        [1] = -84,
        [2] = -87.4,
        [3] = -87.4,
        [4] = -87.4,
        [5] = -87.4,
        [6] = -87.4,
        [7] = -87.4,
        [8] = -87.4,
        [9] = -87.4,
        [10] = -87.4,
        [11] = -85.3,
        [12] = -85.3,
        [13] =-85.3,
        [14] = -85.3,
        [15] = -84.1,
        [16] = -84.1,
        [17] = -81.7,
        [18] = -82.8,
        [19] = -85.6,
        [20] = -78.8,
        [21] = -75.4
    },
    [3]={
        [1] = -84,
        [2] = -87.1,
        [3] = -87.1,
        [4] = -87.1,
        [5] = -87.1,
        [6] = -87.1,
        [7] = -87.1,
        [8] = -87.1,
        [9] = -87.1,
        [10] = -87.1,
        [11] = -85,
        [12] = -85,
        [13] = -85,
        [14] = -85,
        [15] = -83.5,
        [16] = -83.5,
        [17] = -81,
        [18] = -82,
        [19] = -85.5,
        [20] = -77.9,
        [21] = -75.9
    }
}

local get_game_start_time = function(time)
    local minutes = math.floor((time  / 60 % 60))
    local seconds = math.floor((time  % 60))
    return string.format("%.2d:%.2d",minutes,seconds)
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.clubModel   =  GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.invite_list_view = UIListView.new(uiElemsBinder.inviteListView,self.OnInitInviteItem, self.OnUpdateInviteItem, self)
    self.tabs =  MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.rule = nil
    self.gameMode = nil
    self.selectTabIdx = 0
end

function M:OnShow(room_data,players,rule,gameMode)
    self.room_data = room_data
    self.rule = rule or self.room_data.rule
    self.gameMode = gameMode
    self.room_players = players or {}
    self.timerTable = TimerTable.new()
    self.showTable = TimerTable.new()
   
    self:OnTabChange(1)
end

--订阅事件
function M:OnInitEvent()
  
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose) 
    ---Net Event
    
    Event.AddSelfListener(self, NetEvt.clubMemberList, self.OnClubMemberList)
    Event.AddSelfListener(self, InternalEvt.inviteFriend, self.OnInviteFriend)
    Event.AddSelfListener(self, InternalEvt.friendList, self.OnFriendList)
    Event.AddSelfListener(self, InternalEvt.refreshRoomPlayer, self.OnRefreshRoomPlayer)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.showTable ~= nil then
        self.showTable:Clear()
        self.showTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnTabChange(idx,per_idx)
    self.selectTabIdx = idx
    if idx == 1 then
        self.friendModel:friendList()
    else
        local join_info = self.clubModel:GetClubJoinInfo()
        if join_info.clubId ~= 0 then
            self.clubModel:clubMemberList(0,false)
        else
            --没有社团
            self.uiElemsBinder.empty:SetActive(true)
            self.uiElemsBinder.emptyTxt.text =  i18NStr.Club_Join_Error_3 
            self.invite_list_view:UpdateListData({})
        end
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animRoot:Play("FriendInvitePanel_close")
    self.timerTable:Append(function()
        self:Close()
    end,0.8,1)
end

function M:OnInitInviteItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.inviteBtn, self.OnClickInvite, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.head, self.OnClickHead, item_info)
    return item_info
end

function M:OnUpdateInviteItem(item_info, data, data_idx)
    
    local ele = item_info.elemsBinder 
   
    if self.selectTabIdx == 1 then
        local f_data = data
        local cur_state = f_data.currentStatus
        local frame_id = f_data.profileFrameID
        CommonHelper.SetAvatarFrame(frame_id,ele.frame.transform)
        if data_idx <= 5 then
            ele.animator:Update(-0.05 * data_idx)
        end
        if f_data.remark ~= nil and f_data.remark ~= "" then
            local arg = {
                userID = f_data.userID,
                nickname = f_data.remark,
                roleID = f_data.roleID
            }
            ele.name.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,arg)
            UIHelper.SetCommNameTagShow(ele.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,arg),f_data.userTag,EnumDefine.NameTagLayoutType.Left)
        else
            ele.name.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,f_data)
            UIHelper.SetCommNameTagShow(ele.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,f_data),f_data.userTag,EnumDefine.NameTagLayoutType.Left)
        end
    
        if cur_state == EnumDefine.PlayGameState.Playing then
            ele.state.color = color_list[1]
            ele.state.text = get_game_start_time(f_data.statusTime)
        elseif cur_state == EnumDefine.PlayGameState.OffLine then
            ele.state.color = color_list[2]
            ele.state.text = DateUtil.GetTimeOffset(f_data.statusTime)
        else
            ele.state.color = color_list[3]
            ele.state.text = i18NStr.FR_STATE_1
        end
    
        ele.inviteBtn:SetActive(cur_state == PlayGameState.Leisure and (not self:IsInRoom(f_data.userID)))
    
        UIHelper.LoadRankedIcon(ele.rank4,f_data.fourLevel, 4,self.uiResLoaderCmptCache)
        UIHelper.LoadRankedIcon(ele.rank3,f_data.threeLevel, 3,self.uiResLoaderCmptCache)
        
        ele.headImg.sprite = UIHelper.LoadCustomHead(f_data.headID,f_data.roleID, f_data.skinID,f_data.model, self.uiResLoaderCmptCache)
        ele.stateIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FriendNew", "friends_frame_state_"..cur_state)
        ele.stateTxt.text = i18NStr[friend_line_state[cur_state]] 
    else
        local cur_state = data.currentStatus or EnumDefine.PlayGameState.OffLine
        ele.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
        local frame_id = data.profileFrameID
        CommonHelper.SetAvatarFrame(frame_id,ele.frame.transform)
        UIHelper.LoadRankedIcon(ele.rank4,data.fourLevel, 4,self.uiResLoaderCmptCache)
        UIHelper.LoadRankedIcon(ele.rank3,data.threeLevel, 3,self.uiResLoaderCmptCache)

        if cur_state == EnumDefine.PlayGameState.Playing then
            ele.state.color = color_list[1]
            ele.state.text = get_game_start_time(data.statusTime)
        elseif cur_state == EnumDefine.PlayGameState.OffLine then
            ele.state.color = color_list[2]
            ele.state.text = DateUtil.GetTimeOffset(data.statusTime)
        else
            ele.state.color = color_list[3]
            ele.state.text = i18NStr.FR_STATE_1
        end
        ele.inviteBtn:SetActive(cur_state == PlayGameState.Leisure and (not self:IsInRoom(data.userId)))
        ele.stateIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FriendNew", "friends_frame_state_"..cur_state)
        ele.stateTxt.text = i18NStr[friend_line_state[cur_state]] 
        ele.name.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,data)
        UIHelper.SetCommNameTagShow(ele.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,data),data.userTag,EnumDefine.NameTagLayoutType.Left)
    end   
end

function M:IsInRoom(user_id)
    for k,v in pairs(self.room_players or {}) do
        if v and v.userID == user_id then
            return true
        end
    end
    return false
end

function M:OnClickInvite(go,item_info)

    local f_data = item_info.data
    if f_data == nil or self.room_data == nil then
        return 
    end
    local player_count = self.rule.playerCount
    if #self.room_players >= player_count then
        CommonHelper.ShowTips(i18NStr.FR_ROOM_FULL)
        return 
    end
    local friendID = f_data.userID
    local is_club_invite = false
    if self.selectTabIdx == 2 then
        friendID = f_data.userId
        is_club_invite = true
    end

    local nickname = self.playerModel:GetNickName()
    local roleId = self.playerModel:GetHallRoleID()
    local roomNum = self.room_data.roomNum
    local playerCount = self.rule.playerCount
    local stageType = 0
    local gamePlay = EnumDefine.GamePlayType.Friend
    local round = self.rule.round
    self.friendModel:inviteFriend(friendID,roomNum,nickname,roleId,playerCount,stageType,gamePlay,round,self.gameMode,is_club_invite)
end

function M:OnClickHead(go,item_info)
    local f_data = item_info.data
    if f_data == nil or self.room_data == nil then
        return 
    end
    local userId = f_data.userID
    UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
end

function M:OnInviteFriend(ret_data,req_data)
    --其他表現
    local friendID = req_data.friendID
    if friendID then
    end
end

function M:OnClubMemberList(data,req_data)

    if self.selectTabIdx == 1 then
        return
    end
    local new_list = {}
    for k,v in pairs(data.list or {}) do
        if v.userId ~= self.my_user_id then
            table.insert(new_list,v)
        end
    end
    self.uiElemsBinder.empty:SetActive(#new_list <= 0)
    self.uiElemsBinder.emptyTxt.text =  i18NStr.Club_Join_Error_4 
    for k,v in pairs(new_list or {}) do
        v.createTime = 0
        v.userID = v.userId
    end
    self:SortList(new_list)
    self.invite_list_view:UpdateListData(new_list)
end

function M:OnFriendList(ret_data,req_data)

    local friend_data = self.friendModel:GetFriendData()
    if friend_data == nil then
        return 
    end
    if self.selectTabIdx == 2 then
        return
    end
    local friend_list = friend_data.friendList or {}
    self.uiElemsBinder.empty:SetActive(#friend_list <= 0)
    self.uiElemsBinder.emptyTxt.text = i18NStr.FR_NOT_ANY_FR
    self:SortList(friend_list)
    self.invite_list_view:UpdateListData(friend_list)
end

function M:SortList(list)  
    --排序 空闲->游戏中->离线时间
    table.sort(list,function(a,b)
        local state_a = a.currentStatus
        local state_b = b.currentStatus
        if state_a == PlayGameState.Leisure then
            if state_b == PlayGameState.OffLine then
                return true
            elseif state_b == PlayGameState.Playing then
                return true
            elseif state_b == PlayGameState.Leisure then
                if a.createTime > b.createTime then
                    return false
                elseif a.createTime < b.createTime then
                    return true
                else
                    return a.userID > b.userID
                end
            end
        elseif state_a == PlayGameState.Playing then
            if state_b == PlayGameState.OffLine then
                return true
            elseif state_b == PlayGameState.Playing then
                return a.statusTime < b.statusTime
            elseif state_b == PlayGameState.Leisure then
                return false
            end
        elseif state_a == PlayGameState.OffLine then
            if state_b == PlayGameState.OffLine then
                return a.statusTime < b.statusTime
            elseif state_b == PlayGameState.Playing then
                return false
            elseif state_b == PlayGameState.Leisure then
                return false
            end
        end
    end)
end

function M:OnRefreshRoomPlayer(players)
    self.room_players = players
    self.invite_list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.FRIEND_ROOM_BTN_INVITE
    local invite_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.invitedItem)
    invite_ele.rankTxt4.text = i18NStr.FR_RANK_4
    invite_ele.rankTxt3.text = i18NStr.FR_RANK_3
    invite_ele.inviteTxt.text = i18NStr.FR_BTN_INVITE
    self.tabs:UpdateName({i18NStr.FR_TITLE,i18NStr.Club_Name})
end

return M
