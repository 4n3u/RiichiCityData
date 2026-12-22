--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/6 18:22:00
    Comment: 
]]
local TimerTable       = require "Common/TimerTable"
local UIViewBase       = require "Modules/UIView/UIViewBase"
local MultiToggleComp  = require "UIView.Common.MultiToggleComp"
local M                = class(UIViewBase)
local PlayGameState    = EnumDefine.PlayGameState
local UIListView       = require "UIView/Common/UIListView"
local cache_vec3       = Vector3.New(0, 0, 0)
local isMobilePlatform = csharp.Application.isMobilePlatform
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


local MenuType = {
    Game = 1,
    Request = 2,
    Search = 3,
    Black = 4
}

local SubMenuType = {
    Find = 1,
    Recently= 2
}

local RemarkType = {
    Friend = 1,
    Black = 2
}

local tab_clolors = {
    Color.New(38 / 255, 56 / 255, 94 / 255, 1),
    Color.New(1, 1, 1, 1),
}

local tab_clolors2 = {
    Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}

local friend_line_state = {
    [1] = "FR_ONLINE",
    [2] = "FR_STATE_2",
    [3] = "FR_STATE_3"
}

local friend_find_type = {
    [MenuType.Game] = 1,
    [MenuType.Search] = 2,
    [MenuType.Black] = 3,
    [MenuType.Request] = 4
}

local get_game_start_time = function(time)
    local minutes = math.floor((time  / 60 % 60))
    local seconds = math.floor((time  % 60))
    return string.format("%.2d:%.2d",minutes,seconds)
end

local get_today_start_time = function()
    local now_time = os.time()
    local tab = os.date("*t",now_time)
    tab.hour = 0
    tab.min = 0
    tab.sec = 0
    local start_time = os.time(tab)
    return start_time
end

local check_is_in_today = function(time)
    local start_time = get_today_start_time()
    local end_time = start_time + 86400
    if time >= start_time and time <= end_time then
        return true
    end
    return false
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.chatview = nil
    self.chat_datas = {1}

    self.gameElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.gameContent)
    self.reqElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.reqContent)
    self.searchElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.searchContent)
    self.blackElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.blackContent)

    self.menu_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.sub_tabs  = MultiToggleComp.new(self.searchElemsBinder.sub_tabs, 1, tab_clolors2, self.OnSubTabChange, self)
    self.my_user_id =  GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

    self.cur_select_tab = MenuType.Game
    self.cur_sub_select_tab = SubMenuType.Find

    self.friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend)
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)

    --5种不同列表
    self.game_list_view = UIListView.new(self.gameElemsBinder.gameListView, self.OnInitGameItem,self.OnUpdateGameItem, self)
    self.req_list_view = UIListView.new(self.reqElemsBinder.reqListView,self.OnInitReqItem, self.OnUpdateGameItem, self)
    self.search_list_view = UIListView.new(self.searchElemsBinder.searchListView,self.OnInitSearchItem,self.OnUpdateGameItem, self)
    self.black_list_view = UIListView.new(self.blackElemsBinder.blackListView,self.OnInitBlackItem,self.OnUpdateGameItem, self)
    self.recently_list_view = UIListView.new(self.searchElemsBinder.recentlyListView, self.OnInitPlayerItem,self.OnUpdatePlayerItem, self)
    self.search_delay_timer = nil
    self.select_player_uid = nil
    self.more_friend_data = nil
    self.check_roll_timer = nil
    self:InitDefaultUI()
end

function M:InitDefaultUI()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameContent:SetActive(true)
    uiElemsBinder.reqContent:SetActive(false)
    uiElemsBinder.searchContent:SetActive(false)
    uiElemsBinder.blackContent:SetActive(false)
end

function M:OnShow(main_tab,sub_tab)
    local uiElemsBinder = self.uiElemsBinder
    self.cur_select_tab = main_tab or MenuType.Game
    self.cur_sub_select_tab = sub_tab or SubMenuType.Find
    self.timerTable = TimerTable.new()
    self:UpdateTabSelectImg()
    self.menu_tabs:SetSelect(self.cur_select_tab)
    self.sub_tabs:SetSelect(self.cur_sub_select_tab)
    self:OnTabChange(self.cur_select_tab)
    self:OnSubTabChange(self.cur_sub_select_tab)
    self:OnCmdUserRedDot()
    self.replayModel:readOnlineRoom()
    uiElemsBinder.uIdTxt.text = string.format("ID: %s",self.my_user_id)
    self:RegisterRed(RedEnumDefine.RedName.FriendTab,self.uiElemsBinder.friendApplyRed)
end

function M:UpdateTabSelectImg()
    local uiElemsBinder = self.uiElemsBinder
    if self.is_cut_out then
        for k,v in pairs(uiElemsBinder.tabs or {}) do
            local ele = CommonHelper.GetUIElemBinder(v)
            ele.selectBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
            ele.selectBg:SetNativeSize()
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.uidBtn,self.OnClickUid)

    --------------游戏好友
    local gameElemsBinder = self.gameElemsBinder
    UITools.AddSelfClickHandle(self,gameElemsBinder.toAddFriendBtn,self.OnClickToAddFriend)
    UITools.AddSelfClickHandle(self,gameElemsBinder.suggessAddFriendBtn,self.OnClickSuggessAddFriend)
    UITools.AddSelfClickHandle(self,gameElemsBinder.okGameBtn,self.OnClickOkGame)
    UITools.AddSelfClickHandle(self,gameElemsBinder.cleanBtn,self.OnClickCleanGame)
    UITools.AddInputValueChange(gameElemsBinder.gameInput.gameObject,function(value)
        self:OnInputChange(gameElemsBinder.gameInput,gameElemsBinder.cleanBtn, friend_find_type[MenuType.Game])
    end)
    UITools.AddSelfClickHandle(self,gameElemsBinder.moreDeleteBtn,self.OnClickMoreDelete)
    UITools.AddSelfClickHandle(self,gameElemsBinder.moreShieldBtn,self.OnClickMoreShiled)

    gameElemsBinder.moreNodeRay.onPointEvent = function()
        gameElemsBinder.moreNode:SetActive(false)
        gameElemsBinder.moreWin:SetActive(false)
        self:StopCheckRollTimer()
    end
    
    --------------申请列表
    local reqElemsBinder = self.reqElemsBinder
    UITools.AddSelfClickHandle(self,reqElemsBinder.okReqBtn,self.OnClickOkReq)
    UITools.AddSelfClickHandle(self,reqElemsBinder.cleanBtn,self.OnClickCleanReq)
    UITools.AddInputValueChange(reqElemsBinder.reqInput.gameObject,function(value)
        self:OnInputChange(reqElemsBinder.reqInput,reqElemsBinder.cleanBtn,friend_find_type[MenuType.Request])
    end)

    --------------查找好友
    local searchElemsBinder = self.searchElemsBinder
    UITools.AddSelfClickHandle(self,searchElemsBinder.okSearchBtn,self.OnClickOkSearch)
    UITools.AddSelfClickHandle(self,searchElemsBinder.cleanBtn,self.OnClickCleanSearch)
    UITools.AddInputValueChange(searchElemsBinder.searchInput.gameObject,function(value)
        self:OnInputChange(searchElemsBinder.searchInput,searchElemsBinder.cleanBtn,friend_find_type[MenuType.Search])
    end)
    --------------黑名单
    local blackElemsBinder = self.blackElemsBinder
    UITools.AddSelfClickHandle(self,blackElemsBinder.okBlackBtn,self.OnClickOkBlack)
    UITools.AddSelfClickHandle(self,blackElemsBinder.cleanBtn,self.OnClickCleanBlack)
    UITools.AddInputValueChange(blackElemsBinder.blackInput.gameObject,function(value)
        self:OnInputChange(blackElemsBinder.blackInput,blackElemsBinder.cleanBtn,friend_find_type[MenuType.Black])
    end)

    ---------NET EVENT
    Event.AddSelfListener(self, InternalEvt.findFriend, self.OnFindFriend)
    Event.AddSelfListener(self, InternalEvt.friendList, self.OnFriendList)
    Event.AddSelfListener(self, InternalEvt.friendApplyList, self.OnFriendApplyList)
    Event.AddSelfListener(self, InternalEvt.latestGame, self.OnLatestGame)
    Event.AddSelfListener(self, InternalEvt.friendBlacklistList, self.OnFriendBlacklistList)
    Event.AddSelfListener(self, InternalEvt.findFriendApply, self.OnFindFriendApply)
    Event.AddSelfListener(self, InternalEvt.friendApply, self.OnFriendApply)
    Event.AddSelfListener(self, InternalEvt.addFriendRemark, self.OnAddFriendRemark)
    Event.AddSelfListener(self, InternalEvt.updateFriendList, self.OnUpdateFriendList)
    Event.AddSelfListener(self, InternalEvt.friendLogList, self.OnFriendLogList)

    ---观战
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot, self.OnCmdUserRedDot)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTabChange(idx, pre_select_idx)
    if idx == MenuType.Game then
        self:SwitchToGame()
    elseif idx == MenuType.Request then
        self:SwitchToReq()
    elseif idx == MenuType.Search then
        self:SwitchToSearch()
    elseif idx == MenuType.Black then
        self:SwitchToBlack()
    end

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.limitTag:SetActive(idx ~= MenuType.Black)
    uiElemsBinder.limitTagBlack:SetActive(idx == MenuType.Black)
    self.cur_select_tab = idx
end

function M:OnSubTabChange(idx,pre_select_idx)

    if idx == SubMenuType.Find then
        self:SwitchToSubFind()
    elseif idx == SubMenuType.Recently then
        self:SwitchToSubRecently()
    end
    self.cur_sub_select_tab = idx
end

function M:SwitchToGame()
    self.isReset = true
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameContent:SetActive(true)
    uiElemsBinder.reqContent:SetActive(false)
    uiElemsBinder.searchContent:SetActive(false)
    uiElemsBinder.blackContent:SetActive(false)
    if self.gameElemsBinder.gameInput.text == "" then
        self.friendModel:friendList()
    end
end

function M:SwitchToReq()
   
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.reqContent:SetActive(true)
    uiElemsBinder.gameContent:SetActive(false)
    uiElemsBinder.searchContent:SetActive(false)
    uiElemsBinder.blackContent:SetActive(false)
    if self.reqElemsBinder.reqInput.text == "" then
        self.friendModel:friendApplyList()
    end

    --若是有红点，记得消除红点  改成后端根据friendApplyList取消红点了
    --self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.FriendTab)
end

function M:SwitchToSearch()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.searchContent:SetActive(true)
    uiElemsBinder.reqContent:SetActive(false)
    uiElemsBinder.gameContent:SetActive(false)
    uiElemsBinder.blackContent:SetActive(false)
end

function M:SwitchToBlack()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.blackContent:SetActive(true)
    uiElemsBinder.searchContent:SetActive(false)
    uiElemsBinder.reqContent:SetActive(false)
    uiElemsBinder.gameContent:SetActive(false)

    if self.blackElemsBinder.blackInput.text == "" then
       self.friendModel:friendBlacklistList()
    end  
end

function M:SwitchToSubFind()

    local searchElemsBinder = self.searchElemsBinder
    searchElemsBinder.findNode:SetActive(true)
    searchElemsBinder.recentlyNode:SetActive(false)
    local find_type = friend_find_type[MenuType.Search]
    local find_data = self.friendModel:GetFindData(find_type)
    if find_data == nil then
        searchElemsBinder.empty:SetActive(true)
        searchElemsBinder.searchEmpty:SetActive(false)
    else
        local arg = searchElemsBinder.searchInput.text 
        local friend_list = find_data.friendList
        if #friend_list <= 0 then
            searchElemsBinder.empty:SetActive(arg == "")
            searchElemsBinder.searchEmpty:SetActive(arg ~= "")
        else
            if arg == "" then
                searchElemsBinder.empty:SetActive(true)
                searchElemsBinder.searchEmpty:SetActive(false)

            else
                searchElemsBinder.empty:SetActive(false)
                searchElemsBinder.searchEmpty:SetActive(false)
            end
        end
    end
end

function M:SwitchToSubRecently()
    local searchElemsBinder = self.searchElemsBinder
    searchElemsBinder.recentlyNode:SetActive(true)
    searchElemsBinder.findNode:SetActive(false)
    self.friendModel:latestGame()
end

function M:InitItemEvent(elemsBinder,item_info)
    
    UITools.AddSelfButtonClick(self, elemsBinder.watchBtn, self.OnClickWatch, item_info)
    UITools.AddSelfButtonClick(self,elemsBinder.logBtn,self.OnClickLog,item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.chatBtn, self.OnClickChat, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.giftBtn, self.OnClickGift, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.deleteBtn, self.OnClickDelete, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.shieldBtn, self.OnClickShield, item_info)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.addBtn,self.OnClickAdd,item_info)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.agreeBtn,self.OnClickAgree,item_info)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.rejectBtn,self.OnClickReject,item_info)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.removeBtn,self.OnClickRemove,item_info)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.headNode,self.OnClickHeadNode,item_info)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.moreBtn,self.OnClickMore,item_info)
   
    if elemsBinder.remarkBtn then
        UITools.AddSelfClickHandleSafe(self,elemsBinder.remarkBtn,self.OnClickRemark,item_info)
    end
end

function M:OnInitGameItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.menu_type = MenuType.Game
    self:InitItemEvent(elemsBinder,item_info)
    return item_info
end

function M:OnInitReqItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.menu_type = MenuType.Request
    self:InitItemEvent(elemsBinder,item_info)
    return item_info
end

function M:OnInitSearchItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.menu_type = MenuType.Search
    self:InitItemEvent(elemsBinder,item_info)
    return item_info
end

function M:OnInitBlackItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.menu_type = MenuType.Black
    self:InitItemEvent(elemsBinder,item_info)
    return item_info
end

function M:InitBtns(ele,menu_type)
    ele.watchBtn.gameObject:SetActive(menu_type == MenuType.Game)
    ele.logBtn.gameObject:SetActive(menu_type == MenuType.Game)
    ele.moreBtn:SetActive(menu_type == MenuType.Game)

    ele.shieldBtn:SetActive(menu_type == MenuType.Request)
    ele.addBtn:SetActive(menu_type == MenuType.Search)
    ele.agreeBtn:SetActive(menu_type == MenuType.Request)
    ele.rejectBtn:SetActive(menu_type == MenuType.Request)
    ele.removeBtn:SetActive(menu_type == MenuType.Black)

    ele.stateBg.gameObject:SetActive(menu_type == MenuType.Game)
    ele.stateReq:SetActive(menu_type == MenuType.Request)
    ele.stateBlack:SetActive(menu_type == MenuType.Black)
    ele.stateBlack:SetActive(menu_type == MenuType.Black)
    ele.remarkBtn:SetActive(menu_type ~= MenuType.Search )
end

function M:OnUpdateGameItem(item_info, data, data_idx)

    local menu_type = item_info.menu_type
    local f_data = data
    local ele = item_info.elemsBinder 
    
    local cur_state = f_data.currentStatus
    local frame_id = f_data.profileFrameID
    local state_time = f_data.statusTime --時間間隔
    local apply_time = f_data.applyTime

    --动画控制
    if data_idx <= 4 then
        ele.animator:Update(-0.05 * data_idx)
    else
        ele.animator:Update(1)
    end

    ele.chatBtn:SetActive(false)
    ele.giftBtn:SetActive(false)
    self:InitBtns(ele,menu_type)

    if menu_type == MenuType.Game then
       local state = (f_data.observeRoomID ~= "" and f_data.observeGamePlay ~= EnumDefine.GamePlayType.OneRoundFightLobby and f_data.observeGamePlay ~= EnumDefine.GamePlayType.AIChallenge) and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
       ele.watchBtn:SetState(state)

       local state2 = (f_data.showGameToFriend and f_data.isMutual) and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
       ele.logBtn:SetState(state2)
    end

    local spr = UIHelper.LoadCustomHead(f_data.headID,f_data.roleID, f_data.skinID,f_data.model, self.uiResLoaderCmptCache)
    if spr == nil  then
        ele.headImg.sprite = UIHelper.LoadHeadSimple(10001, 0,0, self.uiResLoaderCmptCache)
    else
        ele.headImg.sprite = spr
    end

    CommonHelper.LoadTitle(ele.title, f_data.titleID, self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(ele.icon4,f_data.fourLevel, 4,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(ele.icon3,f_data.threeLevel, 3,self.uiResLoaderCmptCache)
    --设置坐标
    --ele.icon4Rtf.anchoredPosition = cache_vec3:Set(-110,rank_pos_config[4][f_data.fourLevel],0)
    --ele.icon3Rtf.anchoredPosition = cache_vec3:Set(193,rank_pos_config[3][f_data.threeLevel],0)
    local playerName
    --昵称
    if f_data.remark ~= nil and f_data.remark ~= "" then
        local args = {
            roleID = f_data.roleID,
            userID = f_data.userID,
            nickname = f_data.remark,
            skinID = f_data.skinID,
        }
        playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,args)
    else
        playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,f_data)
    end
    UIHelper.SetCommNameTagShow(ele.commNameShow,self.uiResLoaderCmptCache,playerName,f_data.userTag,EnumDefine.NameTagLayoutType.Mid)
    ele.stateTxt.text = i18NStr[friend_line_state[cur_state]]  

    if menu_type == MenuType.Search then
        if f_data.userID == self.my_user_id then
            ele.addBtn:SetActive(false)
        else
            ele.addBtn:SetActive(f_data.isCanApply == true)
        end
    end

    if menu_type == MenuType.Request then
        ele.statusReq.text = DateUtil.GetTimeOffset(apply_time)
    else
        if cur_state == PlayGameState.Playing then
            ele.status.text = string.format("<color=#FFB135>%s</color>",get_game_start_time(state_time))
        elseif cur_state == PlayGameState.OffLine then
            ele.status.text = string.format("<color=#758789>%s</color>",DateUtil.GetTimeOffset(state_time))
        else
            ele.status.text = string.format("<color=#A2DC07>%s</color>",i18NStr.FR_STATE_1) 
        end
    end

    if cur_state then
        ele.stateBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FriendNew", "friends_frame_state_"..cur_state)
        ele.stateTxt.text = i18NStr[friend_line_state[cur_state]] 
    end
    CommonHelper.SetAvatarFrame(frame_id,ele.avatarFrame.transform)
end

function M:OnInitPlayerItem(itemGo)

    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    for k,go in pairs(elemsBinder.players or {}) do
       local role_ele = CommonHelper.GetUIElemBinder(go.gameObject)
       UITools.AddSelfClickHandleSafe(self, role_ele.addBtn, self.OnClickRecentlyAdd, item_info,k)
       UITools.AddSelfClickHandleSafe(self, role_ele.head, self.OnClickRecentlyRole, item_info,k)
    end
    return item_info
end

function M:OnUpdatePlayerItem(item_info, data, data_idx)

    local rec_data = data
    local ele = item_info.elemsBinder

    if data_idx <= 4 then
        ele.animator:Update(-0.05 * data_idx)
    else
        ele.animator:Update(1)
    end

    ele.time_txt.text = DateUtil.Date("%Y/%m/%d %H:%M", data.roomTime)
    ele.game_name.text = CommonHelper.GetGameName(rec_data)
    local role_list_temp = rec_data.roomInfo
    local role_list = {}
    for k,v in pairs(role_list_temp or {}) do
        if v and v.userID ~= self.my_user_id then
            table.insert(role_list,v)
        end
    end

    rec_data.roomInfo = role_list
    for k,v in pairs(ele.players or {}) do
        local role_ele = CommonHelper.GetUIElemBinder(v.gameObject)
        if k > #role_list then
            v.gameObject:SetActive(false)
        else
            v.gameObject:SetActive(true)
            local player_data = role_list[k]
            local player_count = #role_list + 1 
            local spr =  UIHelper.LoadCustomHead(player_data.headID, player_data.roleID, player_data.skinID,player_data.model, self.uiResLoaderCmptCache)
            if spr then
                role_ele.headImg.sprite = spr
            else
                role_ele.headImg.sprite = UIHelper.LoadHeadSimple(10001, 0,0, self.uiResLoaderCmptCache)
            end

            if player_data.identity == 1 or  player_data.identity == 2 or rec_data.playerCount == EnumDefine.PlayerCount.Two then
                role_ele.level_img.gameObject:SetActive(false)
            else
                role_ele.level_img.gameObject:SetActive(true)
                UIHelper.LoadRankedIcon(role_ele.level_img,player_data.level, player_count,self.uiResLoaderCmptCache,rec_data.gamePlay == EnumDefine.GamePlayType.TaiWanRank)
            end

            local playerName
            if player_data.remark ~= nil and player_data.remark ~= "" then
                --role_ele.name_txt.text = player_data.remark
                playerName = player_data.remark
            else
                playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,player_data)
            end
            --logError(string.format("1111  playerName:%s    userTag:%s",playerName,player_data.userTag))
            UIHelper.SetCommNameTagShow(role_ele.commNameShow,self.uiResLoaderCmptCache,playerName,player_data.userTag,EnumDefine.NameTagLayoutType.Left)

            role_ele.addBtn:SetActive(player_data.isCanApply == true and player_data.identity ~= 1 and player_data.identity~=2)
            CommonHelper.SetAvatarFrame(player_data.profileFrameID,role_ele.frame.transform)
        end
    end
end

function M:OnClickWatch(go,item_info)
    local f_data = item_info.data
    if f_data == nil then
        return
    end

    local observeGamePlay = f_data.observeGamePlay

    if observeGamePlay == EnumDefine.GamePlayType.OneRoundFightLobby
    or observeGamePlay == EnumDefine.GamePlayType.AIChallenge
    or observeGamePlay == EnumDefine.GamePlayType.YouYou 
    or observeGamePlay == EnumDefine.GamePlayType.HiddenWar
    or observeGamePlay == EnumDefine.GamePlayType.BleedMahjong
    or observeGamePlay == EnumDefine.GamePlayType.MemoryMahjong
    or observeGamePlay == EnumDefine.GamePlayType.MemoryMahjongFriend then
        CommonHelper.ShowTips(i18NStr.ONE_ROUND_NO_SPECTATORS_TIP)
        return
    end

    if not f_data.isMutual then
        CommonHelper.ShowTips(i18NStr.FR_TIPS_NOTFRIEND)
        return 
    end

    if f_data.observeRoomID and f_data.observeRoomID == "" then
        CommonHelper.ShowTips(i18NStr.FR_TIPS_NOTSTARTED)
        return 
    end

    
    if f_data.roomStartTime ~= nil and f_data.nowTime ~= nil then
        local elapse_time = f_data.nowTime - f_data.roomStartTime
        local delta_time = Time.realtimeSinceStartup - f_data.recv_time
        local cd_time = 300 - elapse_time
        local roomId = f_data.observeRoomID
        cd_time = cd_time - delta_time
        self.select_player_uid = f_data.userID
        if cd_time > 0 then
            --弹窗倒计时
            UIHelper.ShowView(UIViewDef.WatchCD, math.ceil(cd_time), roomId)
            return
        else
            self.replayModel:getRoomData(true, roomId)
        end
    end
end

function M:OnClickChat(go,item_info)

end

function M:OnClickGift(go,item_info)

end

function M:OnClickMoreDelete(go)
    if self.more_friend_data then
        self:OnClickDelete(go,self.more_friend_data)
    end
    self:StopCheckRollTimer()
end

function M:OnClickMoreShiled(go)
    if self.more_friend_data then
        self:OnClickShield(go,self.more_friend_data)
    end
    self:StopCheckRollTimer()
end

function M:OnClickDelete(go,item_info)

    local f_data = item_info.data
    if f_data == nil then
        return
    end
    local friendID = f_data.userID
    local nickname = f_data.nickname
    if f_data.remark ~= nil and f_data.remark ~= "" then
        nickname = f_data.remark
    end
    local arg = {
        nickname = nickname,
        roleID = f_data.roleID,
        userID = f_data.userID,
    }
    nickname = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,arg)
    self.gameElemsBinder.moreNode:SetActive(false)
    self.gameElemsBinder.moreWin:SetActive(false)
    local tip = string.format(i18NStr.FR_DEL_TIP,nickname)
    CommonHelper.ShowConfirm(tip,function()
        ---执行删除操作
        self.friendModel:delFriend(friendID)
    end)
end

function M:OnClickShield(go,item_info)
    local f_data = item_info.data
    if f_data == nil then
        return
    end
    local friendID = f_data.userID
    local nickname = f_data.nickname
    local menu_type = item_info.menu_type

    self.gameElemsBinder.moreNode:SetActive(false)
    self.gameElemsBinder.moreWin:SetActive(false)
    if f_data.remark ~= nil and f_data.remark ~= "" then
        nickname = f_data.remark
    end

    local arg = {
        userID = f_data.userID,
        nickname = nickname,
        roleID = f_data.roleID
    }
    nickname = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,arg)
    if LocalizationUtil.GetLanguage() == LanguageType.Korean or LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        local tip = string.format(i18NStr.FR_SHIELD_TIP,nickname,nickname)
        CommonHelper.ShowConfirm(tip,function()
            ---执行屏蔽作（拉黑）
            self.friendModel:addBlacklistFriend(friendID,menu_type)
        end)
    else
        local tip = string.format(i18NStr.FR_SHIELD_TIP,nickname)
        CommonHelper.ShowConfirm(tip,function()
            ---执行屏蔽作（拉黑）
            self.friendModel:addBlacklistFriend(friendID,menu_type)
  
        end)
    end
end

function M:OnClickAdd(go,item_info)

    local f_data = item_info.data
    if f_data == nil then
        return
    end

    local friend_data = self.friendModel:GetFriendData()

    if friend_data then
        local friend_list = friend_data.friendList or {}
        local cur_num = #friend_list
        local max_num = friend_data.friendLimit
        if cur_num >= max_num then
            CommonHelper.ShowTips(i18NStr.error_code_801)
            return 
        end
    end
    
    local friendID = f_data.userID
    if friendID ~= self.my_user_id then
        local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,f_data)
        self.friendModel:friendApply(friendID,SubMenuType.Find,show_nick_name) 
    end    
end

function M:OnClickAgree(go,item_info)
  
    local f_data = item_info.data
    if f_data == nil then
        return 
    end
    local isAgree = true
    local friendID = f_data.userID
    self.friendModel:operateFriendApply(friendID,isAgree)
end

function M:OnClickReject(go,item_info)
    local f_data = item_info.data
    if f_data == nil then
        return 
    end
    local isAgree = false
    local userID = f_data.userID
    self.friendModel:operateFriendApply(userID,isAgree)
end

function M:OnClickRemove(go,item_info)
    local f_data = item_info.data
    if f_data == nil then
        return 
    end
    local blackID = f_data.userID
    self.friendModel:delFriendBlacklist(blackID)
end

function M:OnClickHeadNode(go,item_info)
    local f_data = item_info.data
    if f_data == nil then
        return 
    end
    local userId = f_data.userID
    UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
end

function M:OnClickMore(go,item_info)

    self.more_friend_data = item_info
    local gameElemsBinder = self.gameElemsBinder
    gameElemsBinder.moreNode:SetActive(true)
    gameElemsBinder.moreWin:SetActive(true)
    local moreWin = gameElemsBinder.moreWin
    moreWin.transform.position = go.transform.position
    self:TryCheckRoll()
end

function M:OnClickLog(go,item_info)
    local f_data = item_info.data
    if f_data == nil then
        return 
    end

    if not f_data.showGameToFriend then
        CommonHelper.ShowTips(i18NStr.error_code_403)
        return 
    end

    if not f_data.isMutual then
        CommonHelper.ShowTips(i18NStr.FR_TIPS_NOTFRIEND)
        return 
    end

    self.friendModel:friendLogList(f_data.userID,f_data)
end

function M:OnClickRemark(go,item_info)
    local f_data = item_info.data
    local menu_type = item_info.menu_type
    local remark_type = menu_type == MenuType.Game and RemarkType.Friend or RemarkType.Black 
    if f_data == nil then
        return 
    end
    UIHelper.ShowView(UIViewDef.FriendRemark,f_data,remark_type)
end

function M:OnClose()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickUid()
    local content = self.my_user_id
    csharp.NativeBridge.CopyTextToClipboard(content)
    CommonHelper.ShowTips(i18NStr.FR_ID_COPY_DONE)
end

function M:OnClickOpenChat()

end

function M:OnClickToAddFriend()
    self.menu_tabs:SetSelect(MenuType.Search)
    self:OnTabChange(MenuType.Search)
end

function M:OnClickSuggessAddFriend()
    --跳转去搜索
    self.menu_tabs:SetSelect(MenuType.Search)
    self:OnTabChange(MenuType.Search)
    local content = self.gameElemsBinder.gameInput.text
    self.searchElemsBinder.searchInput.text = content
end

function M:OnInputChange(input,cleanBtn,search_type)

    local cur_search_type = search_type
    local arg = input.text
    cleanBtn:SetActive(arg ~= "")

    if self.search_delay_timer ~= nil then
        self.search_delay_timer:Stop()
        self.search_delay_timer = nil
    end
    
    if arg ~= "" then
        self.search_delay_timer = self.timerTable:Append(function()
            if search_type == friend_find_type[MenuType.Request] then
                self.friendModel:findFriendApply(arg)
            else
                self.friendModel:findFriend(arg,cur_search_type)
            end
        end,0.8,1)
    else
        if cur_search_type == friend_find_type[MenuType.Game] then
            self.friendModel:friendList()
        elseif cur_search_type == friend_find_type[MenuType.Request] then
            self.friendModel:friendApplyList()
        elseif cur_search_type == friend_find_type[MenuType.Search] then
            self.friendModel:findFriend(arg,cur_search_type)
        elseif cur_search_type == friend_find_type[MenuType.Black] then
            self.friendModel:friendBlacklistList()
        end
    end
end

function M:OnClickOkGame()

    local content = self.gameElemsBinder.gameInput.text
    if content == "" then
        CommonHelper.ShowTips(i18NStr.FR_MSG_EMPTY)
        return 
    end
    local find_type = friend_find_type[MenuType.Game]
    self.friendModel:findFriend(content,find_type)
end

function M:OnClickCleanGame()
    self.gameElemsBinder.gameInput.text = ""
end

function M:OnClickOkReq()
    local content = self.reqElemsBinder.reqInput.text
    if content == "" then
        CommonHelper.ShowTips(i18NStr.FR_MSG_EMPTY)
        return 
    end
    local find_type = friend_find_type[MenuType.Request]
    self.friendModel:findFriend(content,find_type)
end

function M:OnClickCleanReq()
    self.reqElemsBinder.reqInput.text = ""
end

function M:OnClickOkBlack()

    local content = self.blackElemsBinder.blackInput.text
    if content == "" then
        CommonHelper.ShowTips(i18NStr.FR_MSG_EMPTY)
        return 
    end
    local find_type = friend_find_type[MenuType.Black]
    self.friendModel:findFriend(content,find_type)
end

function M:OnClickCleanBlack()
    self.blackElemsBinder.blackInput.text = ""
end

function M:OnClickOkSearch()
    local content = self.searchElemsBinder.searchInput.text
    if content == "" then
        CommonHelper.ShowTips(i18NStr.FR_MSG_EMPTY)
        return 
    end
    local find_type = friend_find_type[MenuType.Search]
    self.friendModel:findFriend(content,find_type)
end

function M:OnClickCleanSearch()
    self.searchElemsBinder.searchInput.text = ""
end

function M:OnClickRecentlyAdd(go,item_info,index)

    local rec_data = item_info.data
    if rec_data == nil then
        return
    end

    local friend_data = self.friendModel:GetFriendData()
    if friend_data then
        local friend_list = friend_data.friendList or {}
        local cur_num = #friend_list
        local max_num = friend_data.friendLimit
    
        if cur_num >= max_num then
            CommonHelper.ShowTips(i18NStr.error_code_801)
            return 
        end
    end
    local player_list = rec_data.roomInfo
    local player_data = player_list[index]
    local friendID = player_data.userID
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,player_data)
    self.friendModel:friendApply(friendID,SubMenuType.Recently,show_nick_name)
end

function M:OnClickRecentlyRole(go,item_info,index)
    local rec_data = item_info.data
    if rec_data == nil  then
        return
    end
    local player_list = rec_data.roomInfo
    local player_data = player_list[index]
    local userID = player_data.userID

    if player_data.identity == 1 or player_data.identity ==2 then
        return 
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, userID)
end

--界面销毁
function M:OnDestroy()

    self:StopCheckRollTimer()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.search_delay_timer ~= nil then
        self.search_delay_timer:Stop()
        self.search_delay_timer = nil
    end
end

function M:TryCheckRoll()
    if not isMobilePlatform and  self.gameElemsBinder.moreNode.activeSelf then
        self:StopCheckRollTimer()
        self.check_roll_timer = self.timerTable:Append(function()
            local offset = csharp.Input.GetAxis("Mouse ScrollWheel")
            if math.abs(offset) >= 0.1 then
                self.gameElemsBinder.moreNode:SetActive(false)
                self.gameElemsBinder.moreWin:SetActive(false)
                self:StopCheckRollTimer()
            end
        end,0,-1)
    end
end

function M:StopCheckRollTimer()

    if self.check_roll_timer then
        self.check_roll_timer:Stop()
        self.check_roll_timer = nil
    end
end

------------------------NET EVENT-----------------------------
function M:OnFindFriend(data,req_data)
 

    local find_type = req_data.findType
    local find_data = self.friendModel:GetFindData(find_type)
    local find_list = find_data.friendList or {}
    
    if find_list == nil then
        return 
    end
    local arg = req_data.content
    local is_empty = #find_list <= 0
    self:SortList(find_list)
    if find_type ==  friend_find_type[MenuType.Game] then
        self.game_list_view:UpdateListData(find_list)
        self.gameElemsBinder.searchEmpty:SetActive(is_empty)
        self.gameElemsBinder.empty:SetActive(false)
    elseif find_type == friend_find_type[MenuType.Search] then

        self.search_list_view:UpdateListData(find_list)
        self.searchElemsBinder.searchEmpty:SetActive(is_empty and arg ~= "")
        self.searchElemsBinder.empty:SetActive(is_empty and arg == "")
    elseif find_type == friend_find_type[MenuType.Black] then
        self.black_list_view:UpdateListData(find_list)
        self.blackElemsBinder.searchEmpty:SetActive(is_empty)
        self.blackElemsBinder.empty:SetActive(false)
    end
end

function M:OnFindFriendApply(ret_data,req_data)
    
    local find_data = self.friendModel:GetApplyFindData()
    local find_list = find_data.applyList
    local is_empty = #find_list <= 0
    log("the find_list is %s",TableUtil.ToString(find_list))
    self.req_list_view:UpdateListData(find_list)
    self.reqElemsBinder.searchEmpty:SetActive(is_empty)
    self.reqElemsBinder.empty:SetActive(false)
end

function M:OnFriendApply(ret_data,req_data)

    local menu_type = req_data.menu_type
    local arg = self.searchElemsBinder.searchInput.text
    if menu_type == SubMenuType.Find then
        if arg ~= "" then
            self.friendModel:findFriend(arg, friend_find_type[MenuType.Search])
        end
    elseif menu_type == SubMenuType.Recently then
        self.friendModel:latestGame()
    else
        if arg ~= "" then
            self.friendModel:findFriend(arg, friend_find_type[MenuType.Search])
        end
        self.friendModel:latestGame()
    end
end

function M:OnAddFriendRemark(data,req_data)
    local f_type = req_data.remarkType 
    if f_type == 1 then
        self.game_list_view:ReloadDatas()
    else
        self.black_list_view:ReloadDatas()
    end
end

function M:OnUpdateFriendList()
    self.game_list_view:ReloadDatas()
end

function M:OnFriendLogList(data,req_data)

    local f_data = req_data.f_data
    UIHelper.ShowView(UIViewDef.FriendLog,f_data)
end

function M:OnFriendList(data,req_data)
    local friend_data = self.friendModel:GetFriendData()
    if friend_data == nil then
        return 
    end
    local friend_list = friend_data.friendList or {}

    -- 空闲->游戏中->离线时间
    self:SortList(friend_list)

    local cur_num = #friend_list
    local max_num = friend_data.friendLimit
    local gameElemsBinder = self.gameElemsBinder
    gameElemsBinder.empty:SetActive(cur_num <= 0)
    gameElemsBinder.searchEmpty:SetActive(false)
    if self.cur_select_tab == MenuType.Game then
        self.uiElemsBinder.limitNum.text = string.format("%s/%s" ,cur_num,max_num)
    end
    self.game_list_view:UpdateListData(friend_list,self.isReset)
    self.isReset = false
end

function M:OnFriendApplyList(data,req)

    local req_data = self.friendModel:GetReqData()
    if req_data == nil then
        return 
    end
    local apply_list = req_data.applyList or {}
    --排序  申请时间越早越靠前
    table.sort(apply_list,function(a,b)
        local time_a = a.applyTime
        local time_b = b.applyTime
        return time_a < time_b
    end)
    local cur_num = req_data.friendNumber
    local max_num = req_data.friendLimit
    self.reqElemsBinder.empty:SetActive(#apply_list <= 0)
    self.reqElemsBinder.searchEmpty:SetActive(false)
    if self.cur_select_tab == MenuType.Request then
        self.uiElemsBinder.limitNum.text = string.format("%s/%s",cur_num,max_num)
    end
    self.req_list_view:UpdateListData(apply_list)
end

function M:OnLatestGame(data,req_data)

    local recently_data = self.friendModel:GetRecentlyData()
    if recently_data == nil then
        return 
    end
    local room_list = recently_data.roomList or {}
    local cur_num = #room_list
    self.searchElemsBinder.empty2:SetActive(cur_num <= 0)
    self.recently_list_view:UpdateListData(room_list)
end

function M:OnFriendBlacklistList(data,req_data)
  
    local black_data = self.friendModel:GetBlackData()
    if black_data == nil then
        return 
    end
    local black_list = black_data.friendList or {}
    --排序
    self:SortList(black_list)
  
    local cur_num = #black_list
    local max_num = black_data.limitNum
    self.blackElemsBinder.empty:SetActive(cur_num <= 0)
    self.blackElemsBinder.searchEmpty:SetActive(false)
    self.uiElemsBinder.limitBlackNum.text = string.format("%s/%s",cur_num,max_num)
    self.black_list_view:UpdateListData(black_list)
end

function M:OnGetRoomData(data,req_data)
    local replayModel = self.replayModel
    if req_data.isObserve then
        --观战
        replayModel:SetIsWatching(true)
        --ignoreLoading
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.Friend
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options, self.select_player_uid)
    end
end

function M:SortList(list)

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

function M:OnCmdUserRedDot()
    local uiElemsBinder = self.uiElemsBinder
    local apply_red = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.FriendApplyShow)
    if self.cur_select_tab == MenuType.Request and self.reqElemsBinder.reqInput.text == "" and apply_red then
        self.friendModel:friendApplyList()
    else
        uiElemsBinder.redpoints[MenuType.Request]:SetActive(apply_red)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    local gameElemsBinder = self.gameElemsBinder
    local reqElemsBinder = self.reqElemsBinder
    local searchElemsBinder = self.searchElemsBinder
    local blackElemsBinder = self.blackElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(gameElemsBinder)
    LocalizationUtil.UpdateUILanguage(reqElemsBinder)
    LocalizationUtil.UpdateUILanguage(searchElemsBinder)
    LocalizationUtil.UpdateUILanguage(blackElemsBinder)

    local names =  {i18NStr.FR_TAB_NAME_1 ,i18NStr.FR_TAB_NAME_2,i18NStr.FR_TAB_NAME_3,i18NStr.FR_TAB_NAME_4}
    self.menu_tabs:UpdateName(names)

    local sub_names = {i18NStr.FR_SUB_TAB_NAME_1,i18NStr.FR_SUB_TAB_NAME_2}
    self.sub_tabs:UpdateName(sub_names)

    uiElemsBinder.limitDesc.text = i18NStr.FR_FRIEND_LIMIT
    uiElemsBinder.limitBlackDesc.text = i18NStr.FR_BLACK_LIMIT
    uiElemsBinder.title.text = i18NStr.FR_TITLE

    gameElemsBinder.placeholder.text = i18NStr.FR_INPUT_TIP
    gameElemsBinder.emptyTxt.text = i18NStr.FR_TO_ADD
    gameElemsBinder.searchEmptyTxt.text = i18NStr.FR_FIND_EMPTY
    gameElemsBinder.goTxt.text = i18NStr.FR_BTN_JUMP
    gameElemsBinder.moreDeleteName.text = i18NStr.FR_BTN_DELETE
    gameElemsBinder.moreShieldName.text = i18NStr.FR_BTN_SHIELD
    gameElemsBinder.suggessTxt.text = i18NStr.FR_TO_ADD
    gameElemsBinder.suggessBtnTxt.text = i18NStr.FR_BTN_JUMP


    reqElemsBinder.placeholder.text = i18NStr.FR_INPUT_TIP
    reqElemsBinder.emptyTxt.text = i18NStr.FR_APP_EMPTY
    reqElemsBinder.searchEmptyTxt.text = i18NStr.FR_FIND_EMPTY

    searchElemsBinder.placeholder.text = i18NStr.FR_INPUT_TIP
    searchElemsBinder.emptyTxt.text = i18NStr.FR_FIND_TIP
    searchElemsBinder.searchEmptyTxt.text = i18NStr.FR_FIND_EMPTY
    searchElemsBinder.emptyTxt2.text = i18NStr.FR_RECENTLY_EMPTY

    blackElemsBinder.placeholder.text = i18NStr.FR_INPUT_TIP
    blackElemsBinder.emptyTxt.text = i18NStr.FR_BLACK_EMPTY
    blackElemsBinder.searchEmptyTxt.text = i18NStr.FR_FIND_EMPTY

    local eles = {
        gameElemsBinder.gameItem,
    }

    for k,ele in pairs(eles) do
        local game_ele = CommonHelper.GetUIElemBinder(ele)
        game_ele.rankName3.text = i18NStr.FR_RANK_3
        game_ele.rankName4.text = i18NStr.FR_RANK_4
        game_ele.watchName.text = i18NStr.FR_BTN_WATCH
        game_ele.deleteName.text = i18NStr.FR_BTN_DELETE
        game_ele.shieldName.text = i18NStr.FR_BTN_SHIELD
        game_ele.agreeName.text = i18NStr.FR_BTN_AGREE
        game_ele.rejectName.text = i18NStr.FR_BTN_REJECT
        game_ele.removeName.text = i18NStr.FR_BTN_NOT_SHIELD
        game_ele.addName.text = i18NStr.FR_BTN_ADD
        game_ele.reqTxt.text  = i18NStr.FR_REQ_TIME
        game_ele.blackTxt.text = i18NStr.FR_NOT_MSG
        game_ele.logName.text = i18NStr.PERSONAL_RENEWAL_EDIT_HIGHLIGHT_PAIFU
        game_ele.moreName.text = i18NStr.FR_BTN_MORE
    end
end

return M
