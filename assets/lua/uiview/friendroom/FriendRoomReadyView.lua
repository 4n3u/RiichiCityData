--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/29 15:20:22
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local FMAction = EnumDefine.FriendMatchPlayerAction
local DOTween = csharp.DOTween

local UserType = {
    Player = 0, --真实玩家
    CPU = 1, --机器人
}

local FRoomType = {
    Private = 0,--私有
    Public  = 1,--公开
}

local OutLineColorEnum = {

    Normal = Color.New(54 / 255,95 / 255,133 / 255,1),
    Gray = Color.New(119 / 255,124 / 255,130 / 255,1)
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    for k,go in pairs(self.uiElemsBinder.players or {}) do
        go:SetActive(false) 
    end
    self.is_directive_game = false
    self.playersEle = {}
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(room_id,room_data,not_re_enter)

    UIHelper.CloseOtherFriendRoom(UIViewDef.FriendRoomReady)

    self.players = {}
    self.room_data = nil
    self.room_id = room_id
    self.cur_player = 4
    self.gameMode = EnumDefine.GameModeType.Normal
    self.friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    self.friendRoomModel:resetKickInfo()
    self.friendRoomModel:resetTimeOutKickInfo()
    self.friendRoomModel:resetLeaveInfo()
    
    local uiElemsBinder = self.uiElemsBinder
    for k,v in ipairs(uiElemsBinder.players) do
        local ele = CommonHelper.GetUIElemBinder(v)
        self.playersEle[k] = ele
        -- 踢人按钮
        UITools.AddSelfClickHandle(self,ele.outBtn,self.OnClickOut,k)
        UITools.AddSelfClickHandle(self,ele.changeRoleBtn,self.OnClickChangeRole,k)
        UITools.AddSelfClickHandle(self,ele.rectMaskBtn,self.OnClickUserInfo,k)
        UITools.AddSelfDoubleClickHandle(self, ele.empty, self.OnClickPlayerEmpty,k)
    end

     --自己的id
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

    --没有房间数据就请求一次
    if room_data then
        self:OnGetFriendMatchInfo(room_data)
    else
        if self.room_id then
            if not_re_enter then
               self.friendRoomModel:getFriendMatchInfo(self.room_id)
            else
               self.friendRoomModel:enterFriendMatch(self.room_id)
            end 
        end
    end   

    if UIHelper.IsViewShow(UIViewDef.FriendInvite) then
        UIHelper.HideView(UIViewDef.FriendInvite)
    end
    if GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel):GetCPUGuide() then
        GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel):SetCPUGuide(false)
        local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
        guideModel:StartSpecialGuide(1007)
    end
    Event.Brocast(InternalEvt.enter_friend_room_ready)

    self:UpdateMatchRole()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okBtn,self.OnClickOk)
    UITools.AddSelfClickHandle(self,uiElemsBinder.settingBtn,self.OnClickSetting)
    UITools.AddSelfClickHandle(self,uiElemsBinder.roomRuleBtn,self.OnClickRoomRule)
    UITools.AddSelfClickHandle(self,uiElemsBinder.viewRuleBtn,self.OnViewRoomRule)
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleBtn,self.OnClickRole)
    UITools.AddSelfClickHandle(self,uiElemsBinder.copyBtn,self.OnClickCopy)
    if uiElemsBinder.tipBtn then
        UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    end
    UITools.AddSelfClickHandle(self,uiElemsBinder.guideBtn,self.OnClickGuide)
    UITools.AddSelfClickHandle(self,uiElemsBinder.readyBtn,self.OnClickReady)
    UITools.AddSelfClickHandle(self,uiElemsBinder.unReadyBtn,self.OnClickUnReady)
    UITools.AddSelfClickHandle(self,uiElemsBinder.inviteBtn,self.OnClickInvite)
    UITools.AddSelfButtonClick(self,uiElemsBinder.addCPUBtn,self.OnClickAddCPU)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.designBtn, self.OnClickDesignBtn)
    Event.AddSelfListener(self,InternalEvt.friendPlayerAction,self.OnFriendPlayerAction)
    Event.AddSelfListener(self, InternalEvt.getFriendMatchInfo, self.OnGetFriendMatchInfo)
    Event.AddSelfListener(self,NetEvt.cmd_friend_match_action,self.OnFriendMatchAction)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.UpdateMatchRole)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    Event.AddSelfListener(self, InternalEvt.on_guide_click_event,self.OnGuideCickEvent)
    Event.AddSelfListener(self, InternalEvt.updateLiveModelSetting,self.OnUpdateLiveModelSetting)
end

function M:OnGuideCickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.AddCpu then
        self:OnClickAddCPU();
    end
end

function M:OnUpdateLiveModelSetting()
    self:RefreshPlayers()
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

function M:UpdateMatchRole()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local isRoleRandom = hallDiyDesignModel:GetMatchRoleIsRandom()
    self.uiElemsBinder.randomFlag:SetActive(isRoleRandom)
    local curModel = self.playerModel:GetUseModel()
    local curRoleID = self.playerModel:GetCurRoleID()
    local curSkinID = self.playerModel:GetUseSkinID()
    self.uiElemsBinder.matchHeadImg.sprite = UIHelper.LoadHeadSimple(curRoleID, curSkinID, curModel, self.uiResLoaderCmptCache)
end

function M:OnClickClose()
    local main_show = GameModules.UIMgr:IsViewShow(UIViewDef.FriendRoomMain.viewName)
    local other_player_but_cup = self:GetPlayerCountButCpu()
    if other_player_but_cup >= 2 then
        local tip = i18NStr.ROOM_CLOSE_TIP
        CommonHelper.ShowConfirm(tip,function()
            if self.room_data then
                local match_id = self.room_data.Id
                self.friendRoomModel:friendPlayerAction(match_id,FMAction.Leave)    
            end

            --重新回到二级界面---->
            if main_show == false then
                UIHelper.ShowView(UIViewDef.FriendRoomMain)
            end
            self:Close()
        end)
    else
        if self.room_data then
            local match_id = self.room_data.Id
            self.friendRoomModel:friendPlayerAction(match_id,FMAction.Leave)    
        end

        --重新回到二级界面---->
        if main_show == false then
            UIHelper.ShowView(UIViewDef.FriendRoomMain)
        end
        self:Close()
    end
end

function M:OnClickOk()
    
    --是否满员
    local isfull = #self.players == self.room_rule.playerCount
    if not isfull then
        CommonHelper.ShowTips(i18NStr.FRIEND_ROOM_NOT_FULL)
        return
    end

    --是否全部准备好了
    local all_ready = true
    for k,v in pairs(self.players) do
        if v and v.status == 0 and v.userID ~= self.my_user_id then
            all_ready = false
            break
        end
    end

    if not all_ready then
        CommonHelper.ShowTips(i18NStr.error_code_303)
        return 
    end

    if self.room_data then
        local match_id = self.room_data.Id
        self.friendRoomModel:friendPlayerAction(match_id,FMAction.Start)
        if self.room_data.rule.GameMode == EnumDefine.GameModeType.QingYiSeTrial then
            CommonHelper.GameFlowLog("friendly_match_public_start_success",2,4)
        else
            CommonHelper.GameFlowLog("friendly_match_public_start_success",self.room_data.rule.playerCount,self.room_data.rule.round)
        end

        if self.room_data.rule.IsOpenGuFang then
            CommonHelper.GameFlowLog("friendly_match_old_yaku_open", self.room_data.rule.playerCount)
        end

        self:SeventeenLog()
    end
end

function M:OnClickSetting()

    UIHelper.ShowView(UIViewDef.GameSet)
end

function M:OnClickRoomRule()
    UIHelper.ShowView(UIViewDef.FriendRoomCreate,self.room_rule,true,self.room_data.Id)
end

function M:OnViewRoomRule()
    UIHelper.ShowView(UIViewDef.FriendRoomCreate,self.room_rule,true,self.room_data.Id,true)
end

function M:OnClickRole()

    UIHelper.ShowView(UIViewDef.Role)
end

function M:OnClickGuide()
    if self.is_directive_game then
        UIHelper.ShowView(UIViewDef.DirectiveCardRuleTips)
    elseif self.gameMode == EnumDefine.GameModeType.Seventeen then
        UIHelper.ShowView(UIViewDef.SeventeenFriendGuide)
    end
end

function M:OnClickTip()
    --二麻
    if self.gameMode == EnumDefine.GameModeType.QingYiSeTrial then
        UIHelper.ShowView(UIViewDef.TwoPlayerGameTip)
        return
    end
    if self.gameMode == EnumDefine.GameModeType.Seventeen then
        UIHelper.ShowView(UIViewDef.SeventeenFriendRule)
        return
    end
    if self.is_directive_game then
        UIHelper.ShowView(UIViewDef.DirectiveCardRule)
        return
    end
end

function M:OnClickCopy()
    if self.room_data == nil then
        return 
    end
    local playerset = {
        [4] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,
        [3] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3,
        [2] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2,
    }
    local playernum = playerset[self.room_data.rule.playerCount]
    local temp = i18NStr.FRIEND_ROOM_LIN_DESC.."%s".."(%s)： https://www.mahjong-jp.com/resource/arouse.html?room_id=%s"
    local content = string.format(temp,tostring(self.room_data.roomNum),playernum,tostring(self.room_data.roomNum))
    csharp.NativeBridge.CopyTextToClipboard(content)
    CommonHelper.ShowTips(i18NStr.COPY_LINK_SUCCESS)
end

function M:OnClickReady()
    if self.room_data == nil then
        return
    end
    self:TryLogEv("friendly_match_public_prepare")
    self.friendRoomModel:friendPlayerAction(self.room_data.Id,FMAction.Ready)
end

function M:OnClickUnReady()
    if self.room_data == nil then
        return 
    end
    self:TryLogEv("friendly_match_public_prepare_cancel")
    self.friendRoomModel:friendPlayerAction(self.room_data.Id,FMAction.Cancel)
end

function M:TryLogEv(log_key)
    if self.room_data == nil then
        return 
    end
    --是否是公共房间
    if self.room_data.rule.RoomType == FRoomType.Public then
        local log_idx = 0
        local round = self.room_data.rule.round 
        if round == 1 then
            log_idx = 1
        elseif round == 2 then
            log_idx = 2
        elseif round == 3 then
            log_idx = 3
        end
        if self.room_data.rule.GameMode == EnumDefine.GameModeType.QingYiSeTrial then
            log_idx = 4
        end
        CommonHelper.GameFlowLog(log_key,self.room_data.rule.playerCount,log_idx) 
    end
end

function M:SeventeenLog()
    if self.room_data == nil then
        return
    end

    local rule = self.room_data.rule
    if rule.GameMode ~= EnumDefine.GameModeType.Seventeen then
        return
    end

    CommonHelper.GameFlowLog("friendly_match_nanaho_start", rule.playerCount)
    local value = 0
    if rule.playerCount == 2 then
        if rule.round == 2 then
            value = 1
        elseif rule.round == 4 then
            value = 2
        elseif rule.round == 8 then
            value = 3
        end
    elseif rule.playerCount == 3 then
        if rule.round == 3 then
            value = 4
        elseif rule.round == 6 then
            value = 5
        elseif rule.round == 9 then
            value = 6
        end
    end
    CommonHelper.GameFlowLog("friendly_match_nanaho_start_game_num", value)
    CommonHelper.GameFlowLog("friendly_match_nanaho_num_open")
end

function M:OnClickInvite()
    local room_data = self.room_data
    UIHelper.ShowView(UIViewDef.FriendInvite,room_data,self.players,nil,self.gameMode)
end

function M:OnClickAddCPU()
    local isfull = #self.players == self.room_rule.playerCount
    if isfull then
        CommonHelper.ShowTips(i18NStr.error_code_221)
        return
    end
    self.friendRoomModel:friendPlayerAction(self.room_data.Id, FMAction.AddRobot)
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.GameHelp)
end

--点击装饰方案按钮
function M:OnClickDesignBtn()
    UIHelper.ShowView(UIViewDef.DecoratDesign,2)
end

function M:GetPlayerNickName(player)
    if player.identity == UserType.CPU then
        --CPU
        return CommonHelper.GetCPUName(player.roleId)
    else
        local name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,player)
        return name
    end
end

--踢人
function M:OnClickOut(go,k)
    if self.players == nil then
        return 
    end
    local player = nil
    for idx,v in pairs(self.players) do
        if v and v.location == k then
            player = v
            break
        end
    end

    if player == nil then
        -- CommonHelper.ShowTips("player 为nil")
        return 
    end
    if player.identity == UserType.CPU then
        --CPU
        self.friendRoomModel:friendPlayerAction(self.room_data.Id, FMAction.DelRobot, player.userID, nil, player.userID) 
    else
        local tip = string.format(i18NStr.FRIEND_ROOM_OUT, self:GetPlayerNickName(player))
        -- 确定将玩家XXXX提出房间？
        CommonHelper.ShowConfirm(tip,function()
            self.friendRoomModel:friendPlayerAction(self.room_data.Id,FMAction.Kick,player.userID) 
        end)
    end
end

function M:OnClickChangeRole(go,k)
    if self.players == nil then
        return
    end

    local player = nil
    for idx,v in pairs(self.players) do
        if v and v.location == k then
            player = v
            break
        end
    end

    if player == nil or player.identity ~= UserType.CPU  then
        return
    end

    UIHelper.ShowView(UIViewDef.FriendRoomChangeRobot, self.room_data.Id, player)
end

function M:OnClickUserInfo(go,k)

    if self.players == nil then
        return 
    end
    local player = nil
    for idx,v in pairs(self.players) do
        if v and v.location == k then
            player = v
            break
        end
    end

    if player == nil then
        return 
    end
    if player.identity == UserType.CPU then
        return
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, player.userID)
end

function M:OnClickPlayerEmpty(go,k)

    if self.players == nil then
        return 
    end

    local mine = self:GetPlayer(self.my_user_id)
    if mine.status == 1 and not mine.isOwner then
        CommonHelper.ShowTips(i18NStr.FRIEND_ROOM_TIPS_TRANSPOSITION)
        return 
    end
    local player = nil
    for idx,v in pairs(self.players) do
        if v and v.location == k then
            player = v
            break
        end
    end
    if player == nil then
        --换位
        local match_id = self.room_data.Id
        self.friendRoomModel:friendPlayerAction(match_id,FMAction.Move,nil,nil,nil,k)
        return 
    end
end

function M:OnGetFriendMatchInfo(data,req_data)

   local players = data.players
   local rule = data.rule
   local room_data = data

   self.is_directive_game = rule.GameMode == EnumDefine.GameModeType.DirectiveWar
   self.gameMode = rule.GameMode
   self.cur_player = data.rule.playerCount
   if self.friendRoomModel:GetPopTwoPlayTip()  and self.gameMode == EnumDefine.GameModeType.QingYiSeTrial then
        UIHelper.ShowView(UIViewDef.TwoPlayerGameTip)
        self.friendRoomModel:SetPopTwoPlayDone()
   end
   local isShowTipsBtn = self:IsShowTips()
   self.uiElemsBinder.tipBtn:SetActive(self:IsShowTips())
   self.uiElemsBinder.guideBtn:SetActive(self:IsShowGuide())
   self.players = players
   self.room_rule = rule
   self.room_data = room_data

   self:RefreshBackInfo()
   self:RefreshPlayers()
   self:RefreshRoomNum()
   self:RefreshRoomRule()
   self:CreateRollTxt()
   self:RefreshBtnState()
   --是否是第一次进入，指令战
   local first_enter_directive = self.friendRoomModel:CheckIsDirectiveFirstEnter()
   if first_enter_directive and self.is_directive_game then
       UIHelper.ShowView(UIViewDef.DirectiveCardRuleTips)
       self.friendRoomModel:SetDirectiveFirstEnterDone()
   end

    if self.gameMode == EnumDefine.GameModeType.Seventeen and self.friendRoomModel:CheckSeventeenIsFirstEnter() then
        UIHelper.ShowView(UIViewDef.SeventeenFriendGuide)
        self.friendRoomModel:SetSeventeenRoomFirstEnterDone()
    end
end

function M:IsShowTips()
    return self.is_directive_game
    or self.gameMode == EnumDefine.GameModeType.QingYiSeTrial
    or self.gameMode == EnumDefine.GameModeType.Seventeen
end

function M:IsShowGuide()
    return self.is_directive_game
    or self.gameMode == EnumDefine.GameModeType.Seventeen
end

function M:RefreshBackInfo()
    local uiElemsBinder = self.uiElemsBinder
  --修改返回按钮的文本
    if self.room_rule and self.room_rule.RoomType == FRoomType.Public then
       --公共房间
       uiElemsBinder.title.text = i18NStr.FRIEND_ROOM_PUBLIC_CREATE
    else
       uiElemsBinder.title.text = i18NStr.FRIEND_ROOM_PRIVATE_CREATE
    end
end


function M:RefreshRoomNum()

    if self.room_data == nil then
        return 
    end
    local room_num = self.room_data.roomNum
    if room_num == nil then
        return 
    end
    self.uiElemsBinder.roomIdTxt.text = string.format(i18NStr.FRIEND_ROOM_ID,room_num)
end

function M:RefreshRoomRule()

    self.uiElemsBinder.ruleLessTxt.text = self:GetRuleDesc()
end

function M:RefreshPlayers()

    local players = self.players
    if players == nil then
        return
    end
    local mine = self:GetPlayer(self.my_user_id)
    
    --2人or3人or4人
    self.uiElemsBinder.players[1]:SetActive(true)
    self.uiElemsBinder.players[2]:SetActive(true)
    self.uiElemsBinder.players[4]:SetActive(self.cur_player >= 4)
    self.uiElemsBinder.players[3]:SetActive(self.cur_player >= 3)
    self.uiElemsBinder.space1:SetActive(self.cur_player == 3 or self.cur_player == 2)
    self.uiElemsBinder.space2:SetActive(self.cur_player == 3)
    
    for idx = 1,self.cur_player do
        local data = players[idx]
        if data then
            local player = self.playersEle[data.location]
            player.nameTxt.text = self:GetPlayerNickName(data)
            UIHelper.SetCommNameTagShow(player.commNameShow,self.uiResLoaderCmptCache,self:GetPlayerNickName(data),data.userTag,EnumDefine.NameTagLayoutType.Mid)
            player.readyTag:SetActive(data.status == 1)
            player.notReadyTag:SetActive(data.status == 0)
            player.outBtn.gameObject:SetActive(not data.isOwner and mine.isOwner)
            player.changeRoleBtn.gameObject:SetActive(not data.isOwner and mine.isOwner and data.identity == UserType.CPU)
            player.master:SetActive(data.isOwner)
            player.empty:SetActive(false)
            player.notEmpty:SetActive(true)
            player.title.gameObject:SetActive(false)
            player.rankBg.gameObject:SetActive(false)

            if data.titleID ~= nil then
                player.title.gameObject:SetActive(true)
                CommonHelper.LoadTitle(player.title, data.titleID, self.uiResLoaderCmptCache)
            else
                player.title.gameObject:SetActive(false)
            end

            --二麻没有段位信息
            if data.stageLevel ~= nil or data.casualLevel ~= nil then
                if self.gameMode == EnumDefine.GameModeType.QingYiSeTrial then
                    player.rankBg.gameObject:SetActive(false)
                elseif self.gameMode == EnumDefine.GameModeType.Normal or self.gameMode == EnumDefine.GameModeType.DirectiveWar then
                    player.rankBg.gameObject:SetActive(true)
                    local playerCnt = self.cur_player == 2 and 4 or self.cur_player
                    local cur_lv = data.stageLevel[tostring(playerCnt)]
                    if cur_lv ~= nil and cur_lv ~= 0 then
                        UIHelper.LoadRankedIcon(player.rank,cur_lv, playerCnt,self.uiResLoaderCmptCache)
                    else
                        player.rankBg.gameObject:SetActive(false)
                    end
                elseif data.casualLevel then
                    player.rankBg.gameObject:SetActive(true)
                    local commRankShowBinder = CommonHelper.GetUIElemBinder(player.rank)
                    local gameType = self.playerModel:TranslateFriendLeisureType(self.gameMode)
                    local level = data.casualLevel[tostring(gameType)]
                    if gameType and level then
                        UIHelper.LoadLeisureRankedIcon(commRankShowBinder.rankIcon,gameType,level,self.uiResLoaderCmptCache)
                        commRankShowBinder.rankIcon.transform.localScale = cache_vec3:Set(1.2,1.2,1.2)
                    else
                        player.rankBg.gameObject:SetActive(false)
                    end
                else
                    player.rankBg.gameObject:SetActive(false)
                end
            else
                player.rankBg.gameObject:SetActive(false)
            end
            if data.identity == UserType.CPU then
                player.title.gameObject:SetActive(false)
                player.rankBg.gameObject:SetActive(false)
            end
            UIHelper.LoadRoleImg(data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache, player.rolePoster,EnumDefine.ShowRolePanel.FriendRoomReady) 
        end
        
        local hide = true
        for k,v in ipairs(players) do
            if v.location == idx then
                hide = false
                break
            end
        end

        if hide then
            local player = self.playersEle[idx]
            player.empty:SetActive(true)
            player.notEmpty:SetActive(false)
        end
    end
end

function M:OnFriendMatchAction(data)

    if data == nil then
        return
    end
    --改变规则
    if data.action == FMAction.ChangeRule then
        self.room_rule = data.rule
        self.room_data.rule = data.rule
        self:RefreshRoomRule()
        --如果是公共房间，全部除房主外，除CPU，全部取消准备
        if self.room_rule.RoomType == FRoomType.Public then
            for k,player in pairs(self.players or {}) do
                if not player.isOwner and player.identity ~= UserType.CPU then
                    player.status = 0
                end
            end
            self:RefreshPlayers()
            self:RefreshBtnState()
            local msg = i18NStr.FRIEND_ROOM_PUBLIC_READY_TIPS
            CommonHelper.ShowConfirm1(msg)
        end
        return
    end

    if data.action == FMAction.Start then
        self:TryLogEv("friendly_match_public_start_success")
    end

    if data.action == FMAction.StartOverTime then
        
        if self.my_user_id == data.userID then
            --自己被踢了
            --且这之前，我是房主
            local master = self:GetRoomMaster()
            if master and master.userID == self.my_user_id then
                local msg = i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_3
                CommonHelper.ShowConfirm1(msg)
                self:TryLogEv("friendly_match_public_force_quit_confirm")
                self:Close()
                return
            end
        end
        --产生新的房主
        local newTeam = self:RemovePlayer(data.userID)
        self.players = newTeam
        local newmaster = self:GetPlayer(data.ownerId)
        if newmaster then
            newmaster.isOwner = true
            newmaster.status = 1
        end
        local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,newmaster)
        local msg = string.format(i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_1,show_nick_name)
        CommonHelper.ShowConfirm1(msg)
        Event.Brocast(InternalEvt.refreshRoomPlayer,self.players)
    end

      --換位置
    if data.action == FMAction.Move then
        local player = self:GetPlayer(data.userID)
        if player then
            player.location = data.moveLocation
        end
        Event.Brocast(InternalEvt.refreshRoomPlayer,self.players)
    end

    if data.action == FMAction.Enter or data.action == FMAction.AddRobot then
        local player = self:GetPlayer(data.userID)
        if player == nil then
            table.insert(self.players,data.player)
        end
        Event.Brocast(InternalEvt.refreshRoomPlayer,self.players)
    end

    if data.action == FMAction.Ready then
        local aimplayer = self:GetPlayer(data.userID)
        if aimplayer then
            aimplayer.status = 1
        end
    end

    if data.action == FMAction.Cancel then
        local aimplayer = self:GetPlayer(data.userID)
        if aimplayer then
            aimplayer.status = 0
        end
    end

    if data.action == FMAction.Kick or data.action == FMAction.DelRobot then
        if self.my_user_id == data.userID then
            local master = self:GetRoomMaster()
            if master then
                local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,master)
                --如果是公开房间，提示不一样
                if self.room_rule.RoomType == FRoomType.Public then
                    local msg = string.format(i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_2,show_nick_name)
                    CommonHelper.ShowConfirm1(msg)
                else
                    local tip = string.format(i18NStr.OUT_ROOM_TIP,show_nick_name)
                    CommonHelper.ShowTips(tip)
                end
            end
            --自己被踢
            self:Close()
            return
        else
            local newTeam = self:RemovePlayer(data.userID)
            self.players = newTeam
        end
        Event.Brocast(InternalEvt.refreshRoomPlayer,self.players)
    end

    if data.action == FMAction.Leave then
        --离开
        local player = self:GetPlayer(data.userID) 
        if player and  data.userID ~= self.my_user_id then

            local newTeam = self:RemovePlayer(data.userID)
            self.players = newTeam
            if player.isOwner then
                --产生新房主 
                local newmaster = self:GetPlayer(data.ownerId)
                if newmaster then
                    newmaster.isOwner = true
                    newmaster.status = 1
                end
            end
        end
        Event.Brocast(InternalEvt.refreshRoomPlayer,self.players)
    end

    if data.action == FMAction.ChangeRoleSkin then
        local player = self:GetPlayer(data.userID)
        if player then
            player.roleId = data.player.roleId
            player.skinId = data.player.skinId
            player.model = data.player.model
        end
    end
    self:RefreshPlayers()
    self:RefreshBtnState()
end

function M:OnUpdateRoleInfo(data,req_data)
    if not req_data.inGame then
        local mine = self:GetPlayer(self.my_user_id)
        if mine then
            mine.roleId = req_data.roleID
            mine.skinId = req_data.skinID
            mine.model = req_data.model
        end
    end
    self:RefreshPlayers()
    self:UpdateMatchRole()
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        local main_show = GameModules.UIMgr:IsViewShow(UIViewDef.FriendRoomMain.viewName)
        if main_show then
            self:Close()
        else
            UIHelper.ShowView(UIViewDef.FriendRoomMain)
        end
    end
end


function M:GetRoomMaster()

    local master = nil
    for k,v in pairs(self.players or {}) do
        if v and v.isOwner then
            master = v
            break
        end
    end
    return master
end

function M:IsHideAddNPC()
    return self.is_directive_game or self.gameMode == EnumDefine.GameModeType.Seventeen
end

function M:RefreshBtnState()

    if self.players == nil or self.room_rule == nil then
        return 
    end

    local uiElemsBinder = self.uiElemsBinder

    local isfull = #self.players == self.room_rule.playerCount
    local mine = self:GetPlayer(self.my_user_id)

    if mine == nil then
        return 
    end

    if mine.isOwner then
       --房主
       if isfull then
            --all ready?
            local all_ready = true
            for k,v in pairs(self.players) do
                if v and v.status == 0 and v.userID ~= self.my_user_id then
                    all_ready = false
                    break
                end
            end
            if all_ready then
                uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Normal)
            else
                uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
            end

            uiElemsBinder.addCPUBtn:SetState(EnumDefine.ButtonState.Gray)
            FunctionUtil.SetOutLineColor(uiElemsBinder.cpuTxtOutLine,OutLineColorEnum.Gray)
        else
            uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
            uiElemsBinder.addCPUBtn:SetState(EnumDefine.ButtonState.Normal)
            FunctionUtil.SetOutLineColor(uiElemsBinder.cpuTxtOutLine,OutLineColorEnum.Normal)
        end
        uiElemsBinder.readyBtn:SetActive(false)
        uiElemsBinder.unReadyBtn:SetActive(false)
        uiElemsBinder.viewRuleBtn:SetActive(false)
        uiElemsBinder.roomRuleBtn:SetActive(true)
        uiElemsBinder.okBtn.gameObject:SetActive(true)

        local isShowAddNPC = not self:IsHideAddNPC()
        uiElemsBinder.addCPUBtn.gameObject:SetActive(isShowAddNPC)
    else
        --非房主
        if mine.status == 0 then
            uiElemsBinder.readyBtn:SetActive(true)
            uiElemsBinder.unReadyBtn:SetActive(false)
        else
            uiElemsBinder.readyBtn:SetActive(false)
            uiElemsBinder.unReadyBtn:SetActive(true)
        end
        uiElemsBinder.roomRuleBtn:SetActive(false)
        uiElemsBinder.viewRuleBtn:SetActive(true)
        uiElemsBinder.okBtn.gameObject:SetActive(false)
        uiElemsBinder.addCPUBtn.gameObject:SetActive(false)
    end
end

function M:OnFriendPlayerAction(data,req_data)

    local mine = self:GetPlayer(self.my_user_id)

    if req_data.action == FMAction.Ready then
        mine.status = 1
    end

    if req_data.action == FMAction.Cancel then
        mine.status = 0
    end

    --踢人
    if req_data.action == FMAction.Kick or req_data.action == FMAction.DelRobot then
        local newTeam = self:RemovePlayer(req_data.kickUserId)
        self.players = newTeam
    end

    self:RefreshPlayers()
    self:RefreshBtnState()
end

function M:GetPlayer(user_id)

    local mine = nil
    for k,v in pairs(self.players or {}) do
        if v and v.userID == user_id then
            mine = v
            break
        end
    end
    return mine
end

function M:GetPlayerCountButCpu()

    local count = 0
    for k,v in pairs(self.players or {}) do
        if v and v.identity ~= UserType.CPU then
            count = count + 1
        end
    end
    return count
end

function M:RemovePlayer(user_id)

    local newTeam = {}
    for k,v in pairs(self.players or {}) do
        if v and v.userID ~= user_id then
            table.insert(newTeam,v)
        end
    end
    return newTeam
end

function M:CreateRollTxt(flag)

    DOTween.Kill("roll_text")
    local t_with = 1103
    self.uiElemsBinder.ruleLessTxtRtf.anchoredPosition = Vector2.New(t_with,0)
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.ruleLessTxtRtf)
    local text_len = self.uiElemsBinder.ruleLessTxtRtf.rect.width
    local ac1 = self.uiElemsBinder.ruleLessTxtRtf.transform:DOLocalMoveX(-text_len - (t_with / 2),20)
    ac1:SetEase(csharp.Ease.Linear)
    local ac2 = self.uiElemsBinder.ruleLessTxtRtf.transform:DOLocalMoveX(t_with,0)
    local seq = DOTween.Sequence()
    seq:SetId("roll_text")
    seq:SetAutoKill(true)
    seq:Append(ac1)
    seq:Append(ac2)
    seq:SetLoops(-1)

end

function M:GetRuleDesc()
    local rule = self.room_rule
    local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
    local desc = i18NStr.FRIEND_ROOM_CHANGE_RULE .. (isEnglish and ": " or " : ")
    local str1 = isEnglish and ", " or "、"
    local str2 = isEnglish and ": " or "："
    if rule.GameMode == EnumDefine.GameModeType.QingYiSeTrial then

        --模式
        local modelset = {
            [0] = i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,--普通
            [1] = i18NStr.act_lycoris_game_title_001, --清一色试炼
            [2] = i18NStr.activity_afterschool_title_002,--指令战
        }    

        --2麻
        local cardsset = {
            [1] = i18NStr.GUIDE_MJ_WANZI,
            [2] = i18NStr.GUIDE_MJ_SUOZI,
            [3] = i18NStr.GUIDE_MJ_TONGZI,
        }
        local onoroff = {
            [true] = i18NStr.TOURNAMENT_CREATE_OPEN,
            [false] = i18NStr.TOURNAMENT_CREATE_CLOSE
        }

        if rule.GameMode  then
            desc = desc..string.format("%s%s",modelset[rule.GameMode],str1)
        end

        if rule.playerCount  then
            desc = desc..string.format("%s%s",i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2,str1)
        end

        if rule.operFixedTime and rule.operVarTime then
            desc = desc..(string.format("%d+%d%s%s",rule.operFixedTime,rule.operVarTime,i18NStr.COMMON_NAME_SECOND,str1))
        end

        if rule.CardType then
            desc = desc..string.format("%s%s%s",i18NStr.FRIEND_ROOM_CREATE_CHINITSU_1,cardsset[rule.CardType],str1)
        end

        if rule.initialPoints then
            desc = desc..string.format("%s%s%s",i18NStr.FRIEND_ROOM_CREATE_4,tostring(rule.initialPoints),str1)
        end
        desc = desc..string.format("%s%s%s",i18NStr.OPER_SET_TIP_1,str2,onoroff[rule.IsAutoLi])
        return desc

    elseif self.is_directive_game then

        --指令战
        local modelset = {
            [0] = i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,--普通
            [1] = i18NStr.act_lycoris_game_title_001, --清一色试炼
            [2] = i18NStr.activity_afterschool_title_002,--指令战
        }

        local playerset = {
            [4] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,
            [3] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3
        }

        local roundset = {
            [1] = i18NStr.TOURNAMENT_CREATE_ROUND_2,
            [2] = i18NStr.TOURNAMENT_CREATE_ROUND_1,
            [3] = i18NStr.TOURNAMENT_CREATE_ROUND_3,
        }

        if rule.GameMode  then
            desc = desc..string.format("%s%s",modelset[rule.GameMode],str1)
        end

        if rule.playerCount then
            desc = desc..string.format("%s%s",playerset[rule.playerCount],str1)
        end

        if rule.round then
            desc = desc..string.format("%s%s",roundset[rule.round],str1)
        end

        if rule.operFixedTime and rule.operVarTime then
            desc = desc..(string.format("%d+%d%s%s",rule.operFixedTime,rule.operVarTime,i18NStr.COMMON_NAME_SECOND,str1))
        end
        
        if rule.initialPoints then
            desc = desc..string.format("%s%s",i18NStr.FRIEND_ROOM_CREATE_4,tostring(rule.initialPoints))
        end

        if rule.round == 1 then
            --东风才需要显示一位必要点数，且连庄
            if not rule.IsNotKeepDealer then
                if rule.fristReqPoints then
                    local str = string.gsub(i18NStr.FRIEND_ROOM_CREATE_6,"\n","")
                    desc = desc..string.format("%s%s%s",str1,str,tostring(rule.fristReqPoints))
                end
            end
        end
    elseif rule.GameMode == EnumDefine.GameModeType.Seventeen then

        local playerset = {
            [3] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3,
            [2] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2
        }

        local numRedCard = {
            [0] = i18NStr.TOURNAMENT_CREATE_BAO_NUM_1,
            [3] = i18NStr.TOURNAMENT_CREATE_BAO_NUM_2,
            [4] = i18NStr.TOURNAMENT_CREATE_BAO_NUM_3,
        }

        desc = desc..string.format("%s%s",i18NStr.Casual_Game_Seventeen_Steps,str1)

        if rule.playerCount then
            desc = desc..string.format("%s%s",playerset[rule.playerCount],str1)
        end

        if rule.GameCount then
            local str = string.format(i18NStr.FRIEND_ROOM_CREATE_SEVENTEEN_STEPS_1, rule.GameCount)
            desc = desc..string.format("%s%s",str,str1)
        end

        if rule.ChooseFixedtime then
            desc = desc..string.format("%s%s",rule.ChooseFixedtime..i18NStr.COMMON_NAME_SECOND,str1)
        end

        if rule.operFixedTime and rule.operVarTime then
            desc = desc..(string.format("%d+%d%s%s",rule.operFixedTime,rule.operVarTime,i18NStr.COMMON_NAME_SECOND,str1))
        end

        if rule.initialPoints then
            desc = desc..string.format("%s%s%s",i18NStr.FRIEND_ROOM_CREATE_4,tostring(rule.initialPoints),str1)
        end

        if rule.numRedCard then
            desc = desc..string.format("%s%s",i18NStr.FRIEND_ROOM_CREATE_8,numRedCard[rule.numRedCard])
        end
    elseif rule.GameMode == EnumDefine.GameModeType.TaiWan then
        --台麻
        local roundset = {
            [3] = i18NStr.TAI_MAHJONG_CREATE_ROUND_1,
            [1] = i18NStr.TAI_MAHJONG_CREATE_ROUND_2,
        }

        desc = desc .. string.format("%s%s",i18NStr.PLAY_NAME_7,str1)
        if rule.playerCount then
            desc =  desc..string.format("%s%s",i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,str1) 
        end

        if rule.round then
            desc = desc..string.format("%s%s",roundset[rule.round],str1)
        end

        if rule.operFixedTime and rule.operVarTime then
            desc = desc..(string.format("%s%s%s",rule.operFixedTime,i18NStr.COMMON_NAME_SECOND,str1))
        end

        if rule.initialPoints then
            desc = desc..string.format("%s%s%s",i18NStr.FRIEND_ROOM_CREATE_4,tostring(rule.initialPoints),str1)
        end

        --底
        desc = desc..(string.format("%s%s%s",i18NStr.TAI_MAHJONG_CREATE_TAILIST_TITLE,rule.BottomScore,str1))

        --台
        desc = desc..(string.format("%s%s",i18NStr.TAI_MAHJONG_CREATE_DILIST_TITLE,rule.TaiScore))
    else
        --模式
        local modelset = {
            [0] = i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,--普通
            [1] = i18NStr.act_lycoris_game_title_001, --清一色试炼
            [2] = i18NStr.activity_afterschool_title_002,--指令战
        }    
        local roundset = {
            [1] = i18NStr.TOURNAMENT_CREATE_ROUND_2,
            [2] = i18NStr.TOURNAMENT_CREATE_ROUND_1,
            [3] = i18NStr.TOURNAMENT_CREATE_ROUND_3,
        }
    
        local numRedCard = {
            [4] = {
                [0] = i18NStr.TOURNAMENT_CREATE_BAO_NUM_1,
                [3] = i18NStr.TOURNAMENT_CREATE_BAO_NUM_2, 
                [4] = i18NStr.TOURNAMENT_CREATE_BAO_NUM_3
            },
            [3] = {
                [0]= i18NStr.TOURNAMENT_CREATE_BAO_NUM_1,
                [2]= i18NStr.TOURNAMENT_CREATE_BAO_NUM_4,
                [4] = i18NStr.TOURNAMENT_CREATE_BAO_NUM_3
            },
        }
    
        local playerset = {
            [4] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,
            [3] = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3
        }
        if rule.GameMode  then
            desc = desc..string.format("%s%s",modelset[rule.GameMode],str1)
        end
        
        if rule.playerCount  then
            desc = desc..string.format("%s%s",playerset[rule.playerCount],str1)
        end
    
        if rule.round then
            desc = desc..string.format("%s%s",roundset[rule.round],str1)
        end
    
        if rule.operFixedTime and rule.operVarTime then
            desc = desc..(string.format("%d+%d%s%s",rule.operFixedTime,rule.operVarTime,i18NStr.COMMON_NAME_SECOND,str1))
        end
    
        if rule.initialPoints then
            desc = desc..string.format("%s%s%s",i18NStr.FRIEND_ROOM_CREATE_4,tostring(rule.initialPoints),str1)
        end
    
        if not rule.IsNotKeepDealer then
            if rule.fristReqPoints then
                local str = string.gsub(i18NStr.FRIEND_ROOM_CREATE_6,"\n","")
                desc = desc..string.format("%s%s%s",str,tostring(rule.fristReqPoints),str1)
            end
        end
     
        if rule.numRedCard then
            desc = desc..string.format("%s%s%s",i18NStr.FRIEND_ROOM_CREATE_8,numRedCard[self.cur_player][rule.numRedCard],str1)
        end
        
        --场棒
        if rule.changBang then
            desc = desc..string.format("%s%s",i18NStr.FRIEND_ROOM_CREATE_21,rule.changBang)
        end
        
    end
    return desc
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder,self.uiResLoaderCmptCache)
    uiElemsBinder.unReady_Txt.text = i18NStr.ROOM_UNREADY
    uiElemsBinder.ready_Txt.text = i18NStr.ROOM_READY
    uiElemsBinder.ready_Txt.text = i18NStr.READY
    uiElemsBinder.ok_Txt.text = i18NStr.FRIEND_ROOM_START

    for k,v in pairs(uiElemsBinder.players) do
        local ele = CommonHelper.GetUIElemBinder(v)
        LocalizationUtil.UpdateUILanguage(ele,self.uiResLoaderCmptCache)
        ele.emptyTxt.text = i18NStr.FRIEND_ROOM_EMPTY
        ele.maskTxt.text = i18NStr.FRIEND_ROOM_SIGN_OWNER
    end

    if self.IsShow then
        self:RefreshRoomRule()
        self:CreateRollTxt()
        self:RefreshRoomNum()
        self:RefreshPlayers()
        self:RefreshBackInfo()
    end

    uiElemsBinder.inviteTxt.text = i18NStr.Club_Manage_Invite
    uiElemsBinder.viewRuleTxt.text = i18NStr.FRIEND_ROOM_BTN_VIEW_RULE
    uiElemsBinder.roomRuleTxt.text = i18NStr.FRIEND_ROOM_BTN_CHANGE_RULE
    uiElemsBinder.copyTxt.text = i18NStr.FRIEND_ROOM_BTN_COPYLINK
    uiElemsBinder.cpuTxt.text = i18NStr.FRIEND_ROOM_BTN_ADDAI
    uiElemsBinder.roleTxt.text = i18NStr.In_Match_Character
    uiElemsBinder.designTxt.text = i18NStr.DECORATION_PLAN_BTN
end

return M
