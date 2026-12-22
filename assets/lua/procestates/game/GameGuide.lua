
local GameBase = require("ProceStates/Game/GameBase")
local GameTable = require("ProceStates.Game.Unit.GameTable")
local EGameCmptType = require "ProceStates/Game/EGameCmptType"

local csharp = csharp
local M = class(GameBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local GameHelper = GameHelper
local FunctionUtil = FunctionUtil

function M:Init()
    self.game_type = EGameType.PlayGuide
    local mjTableGo = csharp.GameObject.Find("Mj_Table")
    local elemsBinder = CommonHelper.GetUIElemBinder(mjTableGo)
    local sceneRootGo = csharp.GameObject.Find("MjSceneRoot")
    local sceneElemsBinder = CommonHelper.GetUIElemBinder(sceneRootGo)
    self.gameTable = GameTable.new(elemsBinder, sceneElemsBinder)
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local enter_room_data = guideModel:GetEnterRoomData()
    self.room_data = enter_room_data

    self.super.Init(self)

    
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    normalGameModel:ResetOperateSet()

    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.S2CGameStart)
    Event.AddSelfListener(self, NetEvt.cmd_send_current_action, self.OnCMDSendCurrentAction)
    Event.AddSelfListener(self, NetEvt.cmd_in_card_brc, self.CMDInCardBrc)
    --Event.AddSelfListener(self, NetEvt.s2c_req_game_action, self.S2CReqGameAction)
    Event.AddSelfListener(self, NetEvt.cmd_game_action_brc, self.OnGameActionBrc)
    Event.AddSelfListener(self, NetEvt.cmd_send_other_action, self.OnCMDSendOtherAction)
    Event.AddSelfListener(self, NetEvt.cmd_gang_bao_brc, self.OnCMDGangBaoBrc)
    Event.AddSelfListener(self, NetEvt.cmd_li_zhi_brc, self.OnCMDLiZhiBrc)
    Event.AddSelfListener(self, NetEvt.cmd_user_zhen_ting, self.OnCMDUserZhenTing)
    --听牌事件
    Event.AddSelfListener(self, NetEvt.cmd_ting_brc, self.OnCMDTingBrc)

    Event.AddSelfListener(self, NetEvt.cmd_game_end, self.OnCMDGameEnd)
    Event.AddSelfListener(self, NetEvt.cmd_room_end, self.OnCMDRoomEnd)
    Event.AddSelfListener(self, NetEvt.rsp_game_action, self.OnRspGameAction)

    Event.AddSelfListener(self, NetEvt.cmd_official_room_over, self.OnOfficeRoomOver)
    Event.AddSelfListener(self, NetEvt.cmd_user_salvage, self.OnUserSalvage)
    Event.AddSelfListener(self, NetEvt.cmd_stage_upgrade, self.OnCMDStageUpgrade)
    Event.AddSelfListener(self, NetEvt.cmd_stage_end_award, self.OnCMDStageEndAward)
    --新增加
    Event.AddSelfListener(self, NetEvt.cmd_stage_activity_award, self.OnCMDStageActivityAward)
    Event.AddSelfListener(self, NetEvt.cmd_online_state, self.OnCMDOnlineState)

    Event.AddSelfListener(self, NetEvt.cmd_show_termination, self.OnCMDShowTermination)
    Event.AddSelfListener(self, NetEvt.cmd_termination_result, self.OnCMDTerminationResult)

    Event.AddSelfListener(self, NetEvt.cmd_toward_end, self.OnCMDTowardEnd)
    Event.AddSelfListener(self, NetEvt.cmd_room_pause, self.OnCMDRoomPause)
    Event.AddSelfListener(self, NetEvt.cmd_action_start,self.OnCmdActionStart)
    Event.AddSelfListener(self, InternalEvt.update_operate_set, self.OnUpdateOperateSet)
    Event.AddSelfListener(self, NetEvt.cmd_out_card_flag,self.OnCmdOutCardFlag)
    Event.AddSelfListener(self, NetEvt.cmd_out_card_ban,self.OnCmdOutCardBan)
    Event.AddSelfListener(self, NetEvt.cmd_uno_xuan_gao_ting,self.OnCmdXuanGaoTing)


    Event.AddSelfListener(self, InternalEvt.on_youyou_action_pass,self.OnYouYouActionPass)

    
    self.look_user_id = guideModel:GetGuideUserId()
    self:UpdateRoomData(enter_room_data)
    local showActionComp = self:GetComponent(EGameCmptType.ShowAction)
    if enter_room_data.options.is_not_effect ~= nil then
        showActionComp:DisableEffect(enter_room_data.options.is_not_effect)
    end

    if enter_room_data.options.is_not_show_hand ~= nil then
        showActionComp:DisableHand(enter_room_data.options.is_not_show_hand)
    end

    local start_data = guideModel:GetGameStartData()
    if start_data ~= nil then
        self:S2CGameStart(start_data)
    end
end

function M:InitGameComponents()

    self.super.InitGameComponents(self)
    self:AddComponent(EGameCmptType.GuideTip)
    self:AddComponent(EGameCmptType.Oper)
    self:AddComponent(EGameCmptType.Closeup)
    self:AddComponent(EGameCmptType.DealCard)
    self:AddComponent(EGameCmptType.ShowAction)
    self:AddComponent(EGameCmptType.AutoSound)
end

function M:Release()
    self.is_pause = nil
    Event.RemoveSelfListener(self)
    if self.wait_timer ~= nil then
        self.wait_timer:Stop()
        self.wait_timer = nil
    end
    self.super.Release(self)
end

function M:DealFromHeap(is_gang_incard)
    local card = self.gameTable:DealFromHeap(is_gang_incard)
    self.gameTable.leftCardNum = self.gameTable.leftCardNum - 1
    return card
end

function M:ProcessVote(data)
    local is_vote_agree --友人房投票
    local options = data.options
    local launch_user_id = options.launch_user_id
    if launch_user_id == 0 or launch_user_id == nil then
        return
    end
    local vote_data = {AgreeNum = options.agree_num, LeftTime = options.vote_left, DisagreeUser = 0}
    if launch_user_id == GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID() then
        self:OnCMDTerminationResult(vote_data)
        return
    end

    for _, player_info in ipairs(data.players) do
        if self.look_chair_id == player_info.position_at + 1 then
            is_vote_agree = player_info.is_vote_agree
        end
    end
    if is_vote_agree then
        self:OnCMDTerminationResult(vote_data)
        return
    end
    --显示等待同意界面
    vote_data.LaunchUserID = launch_user_id
    self:OnCMDShowTermination(vote_data)
end

function M:InitGameData(data)
    self.select_card = nil
    local FavorabilitySettlementModel = GameModules.ModelMgr:GetModel(EModelType.FavorabilitySettlement)
    FavorabilitySettlementModel:SetIsNeedPop(false) 
    UIHelper.HideView(UIViewDef.GameResultLiuJu)
    UIHelper.HideView(UIViewDef.GameResultSingle)
    UIHelper.HideView(UIViewDef.BleedResultSingle)
    UIHelper.HideView(UIViewDef.YiMan)
    --游戏开始通知UI清理之前的信息
    Event.Brocast(InternalEvt.on_game_start, data)
    local operComp = self:GetComponent(EGameCmptType.Oper)
    operComp:Reset()
    operComp.startOperate = true
    local actionTipsCom = self:GetComponent(EGameCmptType.GuideTip)
    actionTipsCom:Reset()
    self.startData = data
    self.banker = data.dealer_pos + 1

    self.gameTable:Reset(self.look_chair_id)
    self.is_select_action = false
    self.is_auto_out_card = false

    self.gameTable:SetLocalChairId(self.look_chair_id)
    self.gameTable:SetLookChairId(self.look_chair_id)

    --当前坐东方
    self.gameTable:UpdateBanker(data.dealer_pos + 1, self.look_chair_id)
    self.gameTable:HideLightTips()
    self.gameTable:UpdateGameInfo(data)

    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    for _, user_info in ipairs(data.user_info_list) do
        local player = guideModel:GetPlayerData(user_info.user_id)
        if  player ~= nil then
            self.gameTable:UpdateScore(player.position_at + 1, user_info.hand_points)
        else
            logError("player is nil user_id:%s, enter_game_dta:%s", user_info.user_id, TableUtil.ToString(normalGameModel:GetEnterRoomData()))
        end
    end
end

--[[
    牌局开始
    myPlayerType:自己当前坐的方位
    庄家的方位
    disable_anim:牌谱跳转的时候需要禁用动画
]]
function M:S2CGameStart(data, disable_anim)
    self.is_game_start = true
    self:InitGameData(data)

    --打骰子，初始化牌堆
    local dealCardComp = self:GetComponent(EGameCmptType.DealCard)
    dealCardComp:StartDice(data, disable_anim or self.room_data.options.is_not_show_hand)

    local showActionComp = self:GetComponent(EGameCmptType.ShowAction)
    showActionComp:DisableAnim(disable_anim)
    for _, player in ipairs(self.gameTable.playerChairList) do
        player:SetSortAnim(not disable_anim)
    end
    self:ShowAllLast()
    self:OnGameStartBefore()
end

function M:StartGame()
    local data = self.startData
    self.isGameStart = true
    --听牌信息
    if data.ting_list ~= nil and #data.ting_list > 0 then
        --进行排序
        GameHelper.SortTableCards(data.ting_list, "ting_card")
        local lookPlayer = self.gameTable:GetLookPlayer()
        if not FunctionUtil.IsLuaNil(data.ting_list) then
            lookPlayer:SetTingList(data.ting_list)
        end
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = data.ting_list})
    end
end

function M:OnDealEnd(is_reconnect)
    self.gameTable:OnDealEnd(self.startData)
    self:PlayDefaultBGM()

end

function M:UpdateCurrentAction(data)
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    if self.gameTable.look_chair_id == self.look_chair_id then
        --Event.Brocast(InternalEvt.start_check_action, ECheckActionPhase.DrawCard, self.look_chair_id, data.in_card)
    end

    Event.Brocast(InternalEvt.show_oper_cd_time, true, data.oper_fixed_time, data.oper_var_time)
    if data.in_ting_info ~= nil and data.in_ting_info ~= "" and #data.in_ting_info > 0 then
        --进行排序
        for _, ting_info in ipairs(data.in_ting_info) do
            GameHelper.SortTableCards(ting_info.ting_list, "ting_card")
        end
    else
        data.in_ting_info = nil
    end
    local lookPlayer = self.gameTable:GetLookPlayer()
    --立直后不用更新听牌信息了
    if not lookPlayer:GetIsLiZhi() then
        lookPlayer:UpdateInTingInfo(data.in_ting_info)
    end

    Event.Brocast(InternalEvt.recv_current_action_tips, data)
    --数据传递给OperCompoenent
    Event.Brocast(InternalEvt.update_ting_info, data)
end

function M:OnCMDSendCurrentAction(src_data,user_id)

    local data = TableUtil.CloneTable(src_data)
    --in_card:玩家摸得牌，0是本次没有摸牌。对应开始庄家有14张牌,或者是吃碰杠操作后的提示
    local player_data = self:GetPlayerData(user_id)
    local chair_id = player_data.position_at + 1

    local is_draw_card = false
    if data.in_card == 0 or data.in_card == nil then
        --庄家开始后的提示，不是摸牌
    else
        is_draw_card = true
        self.gameTable:Draw(chair_id, data.in_card, data.is_gang_incard)
    end

    if chair_id == self.look_chair_id and self.is_real_time then
        Event.Brocast(InternalEvt.show_oper_cd_time, true, data.oper_fixed_time, data.oper_var_time)
    end
    if data.in_ting_info ~= nil and data.in_ting_info ~= "" and #data.in_ting_info > 0 then
        --进行排序
        for _, ting_info in ipairs(data.in_ting_info) do
            GameHelper.SortTableCards(ting_info.ting_list, "ting_card")
        end
    else
        data.in_ting_info = nil
    end
    local player = self.gameTable.playerChairList[chair_id]
    --立直后不用更新听牌信息了
    if not player:GetIsLiZhi() then
        player:UpdateInTingInfo(data.in_ting_info)
    end

    if chair_id == self.look_chair_id then
        Event.Brocast(InternalEvt.recv_current_action_tips, data)
        --数据传递给OperCompoenent
        Event.Brocast(InternalEvt.update_ting_info, data)
    else
        --其他人摸牌后 立即取消
        if is_draw_card then
            Event.Brocast(InternalEvt.update_action_list, nil, false)
            Event.Brocast(InternalEvt.show_oper_cd_time, false)
        end
    end
end

function M:CMDInCardBrc(data)
    local curPlayer
    for _, player in ipairs(self.room_data.players) do
        if player.user.user_id == data.user_id then
            curPlayer = player
            break
        end
    end
    if curPlayer ~= nil then
        local flag
        if data.card ~= nil and data.card ~= 0 then
            --开立直下会有牌显示
            flag = data.card
        end
        self.gameTable:Draw(curPlayer.position_at + 1, flag, data.is_gang_incard)
    else
        logError("curPlayer is nil user_id = %s", data.user_id)
    end
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    --收到别人出牌操作提示后，然后下一个玩家摸牌后需要，隐藏cd
    Event.Brocast(InternalEvt.show_oper_cd_time, false)
end

--[[
    胡的结果可能会有多个，其他只会存在一个
]]
function M:OnGameActionBrc(src_data)
    local data = TableUtil.CloneTable(src_data)
    if not self.isGameStart then
        logWarn("OnGameActionBrc game not start..")
        return
    end
    --有可能是超时服务器自动出牌，需要隐藏UI
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    self:DoAction(data)
end


function M:DoAction(action_data)
    local cur_player_data = self:GetPlayerData(action_data.user_id)
    if cur_player_data == nil then
        logError("DoAction cur_player_data is nil user_id = %s", action_data.user_id)
    end
    if action_data.move_cards_pos == Json.null then
        --服务器自动摸切
        action_data.move_cards_pos = {}
    end

    if action_data.hand_cards == Json.null then
        action_data.hand_cards = nil
    end

    if action_data.group_cards == Json.null then
        action_data.group_cards = nil
    end

    local is_out_last_card = false
    if action_data.action == EMjActionType.ActionOutCard then
        if action_data.card == 0 then
            logError("out card 0?")
            return
        end
        local cur_chair_id = cur_player_data.position_at + 1
        local player = self.gameTable:GetPlayer(cur_chair_id)
        is_out_last_card = false
        if player.lastAction == EMjActionType.ActionDrawCard or player.lastAction == EMjActionType.ActionNotOperate then
            is_out_last_card = true
            if action_data.move_cards_pos ~= nil and action_data.move_cards_pos[1] ~= nil then
                if action_data.move_cards_pos[1] ~= #player.privateList then
                    --不是最後一張 模切
                    is_out_last_card = false
                end
            end
        end
    end
    self.super.DoAction(self, action_data)
    if is_out_last_card then
        self.gameTable.lastOutCard:ShowMoQieTips(false)
    end
end


--[[同步出牌后的操作]]
function M:OnCMDSendOtherAction(src_data,user_id)

    local data = TableUtil.CloneTable(src_data)

    if data.oper_fixed_time > 0 or data.oper_var_time > 0 then
        Event.Brocast(InternalEvt.show_oper_cd_time, true, data.oper_fixed_time, data.oper_var_time)
    end
    Event.Brocast(InternalEvt.recv_other_action_tips, data)
end

function M:OnCMDGangBaoBrc(data)
    self.super.OnCMDGangBaoBrc(self, data)
end

function M:OnCMDLiZhiBrc(data)

    local playerData = self:GetPlayerData(data.user_id)
    if playerData == nil then
        logError("OnCMDLiZhiBrc playerData is nil data %s", TableUtil.ToString(data))
        return
    end
    local cur_chair_id = playerData.position_at + 1
    for _, user_info in ipairs(self.startData.user_info_list) do
        if user_info.user_id == data.user_id then
            user_info.hand_points = user_info.hand_points - GameParam.LiZhiScore
            self.gameTable:UpdateScore(cur_chair_id, user_info.hand_points)
            break
        end
    end
    self.gameTable:OnLiZhiBrc(cur_chair_id, data)
    local player = self.gameTable:GetPlayer(cur_chair_id)
    if player then
       player:SetIsRealLiZhi(true)
    end  

    Event.Brocast(InternalEvt.action_lizhi_brc, data, self.gameTable.playerChairList[cur_chair_id])
end

--[[
    自己的振听信息更新(同巡振听)
]]
function M:OnCMDUserZhenTing(data)
    local lookPlayer = self.gameTable:GetLookPlayer()
    lookPlayer:UpdateTongXunZhenTing()
end

function M:OnCMDTingBrc(data)

    --更新显示
    local lookPlayer = self.gameTable:GetLookPlayer()
    lookPlayer:UpdateAfterLizhiTingInfo(data)
end

function M:OnCMDGameEnd(data)
    self.is_game_start = false
    SoundManager.StopBgMusic()
    --显示单局结算界面
    --填充信息
    self:DoGameEnd(data)
    self:OnGameEndBefore();
    Event.Brocast(InternalEvt.show_game_end, data)
    Event.Brocast(InternalEvt.show_oper_cd_time, false)
end

function M:OnCMDRoomEnd(data)
    data.look_chair_id = self.look_chair_id
    self.room_end_data = data
    self:OnRoomEndBefore();
    Event.Brocast(InternalEvt.show_room_end, data)
end

function M:OnOfficeRoomOver(data)
    self.office_game_end = data
    Event.Brocast(InternalEvt.on_office_match_end, data)
end

function M:OnUserSalvage(data)
    self.user_salvage_data = data
    Event.Brocast(InternalEvt.on_user_salvage, data)
end

function M:OnCMDStageUpgrade(data)
    self.stage_upgrade_data = data
    Event.Brocast(InternalEvt.on_stage_upgrade)
end

function M:OnCMDStageEndAward(data)
    self.stage_end_award_data = data
    Event.Brocast(InternalEvt.on_stage_upgrade)
end

function M:OnCMDStageActivityAward(data)
    self.stage_activity_award_data = data
    Event.Brocast(InternalEvt.on_stage_upgrade)
end

function M:OnCMDOnlineState(data)
    if self.online_state_data == nil then
        self.online_state_data = {}
    end
    self.online_state_data[data.UserID] = data.IsOnline
    Event.Brocast(InternalEvt.on_online_state, self.online_state_data)
end

function M:OnRspGameAction(success)
    if success then
        Event.Brocast(InternalEvt.show_oper_cd_time, false)
        Event.Brocast(InternalEvt.update_action_list, nil, false)
    end
end

function M:OnCMDShowTermination(data)
    local player_data = self:GetPlayerData(data.LaunchUserID)
    data.nickname = player_data.user.nickname
    UIHelper.ShowView(UIViewDef.Vote, data)
end

function M:OnCMDTerminationResult(data)
    UIHelper.ShowView(UIViewDef.VoteProgress, data)
end

function M:OnCMDTowardEnd(data)
    Event.Brocast(InternalEvt.on_show_tips_game_end, data)
end

function M:OnCMDRoomPause(data)
    self:ProcessPause(data.IsPause)
end

function M:OnCmdActionStart(data)

    log("收到uu麻将数据")
    local user_id = data.user_id
    local playerData = self:GetPlayerData(user_id)
    if playerData ~= nil then
        local chair_id = playerData.position_at + 1
        self.gameTable:UpdateCurOper(chair_id)
        self.gameTable:UpdateCurOperPlayer(chair_id)
        --不是我行动
        Event.Brocast(InternalEvt.show_oper_cd_time, false)
        if self.look_chair_id ~= chair_id then
            --手牌全部恢复可操作
            Event.Brocast(InternalEvt.update_action_list, nil, false)
            self.gameTable:RefreshYouYouPlayerCardAble(self.look_chair_id)
        end
    end
    local check_cards = data.check_card_status_map
    for id_str, flag in pairs(check_cards or {}) do
        local id = tonumber(id_str)
        local playerData = self:GetPlayerData(id)
        if playerData ~= nil then
            local chair_id = playerData.position_at + 1
            local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.room_data.options.player_count)
            local player = self.gameTable:GetPlayer(playerData.position_at + 1)
            player:RepositionHandCard(true)
            local dis_card_round = player:GetDisCardRound()
            if not (dis_card_round > 0 and flag) then
                Event.Brocast(InternalEvt.on_youyou_opt_skip,flag,idx)
            end
        end
    end
end

function M:OnUpdateOperateSet(t)
    --is_game_start 在游戏结束后会设置false(避免在播放推牌过程中出现理牌动画打乱顺序)
    if t == EMjOperateType.Li and self.isGameStart and self.is_game_start then
        local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
        local localPlayer = self.gameTable:GetLocalPlayer()
        if localPlayer ~= nil then
            localPlayer:SetSortCard(operateSet[t])
        end
    end
end

--当局中一些组件之间共享的数据（ActionTipsComponent设置）
function M:SetIsSelectAction(b)
    self.is_select_action = b
end

--[[
    OperComponent需要访问
]]
function M:GetIsSelectAction()
    return self.is_select_action
end

function M:GetEnterRoomData()
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    return guideModel:GetEnterRoomData()
end

function M:GetGameStartData()
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    return guideModel:GetGameStartData()
end

function M:IsGameStart()
    return self.isGameStart
end

function M:HandleOfficeEnd()

    return false
end

function M:HandleGrandPrixEnd( ... )
    return false;
end

function M:HandleUserSalvage()
    if self.user_salvage_data == nil then
        return
    end
    CommonHelper.ShowMessageBoxBtn1(string.format(i18NStr.USER_SALVEGE_TIPS, self.user_salvage_data.salvageMoney))
    self.user_salvage_data = nil
end


function M:SummerActRewardRec()

    local stage_activity_award_data = self.stage_activity_award_data
    if stage_activity_award_data then
        CommonHelper.ShowReward(stage_activity_award_data.itemList, function()
            self.stage_activity_award_data = nil
        end)
    end
end

function M:GetGameTable()

    return self.gameTable
end


function M:OnCmdOutCardFlag(data)
      --行牌指示器
      if data.UserID == nil then
        return
    end


    --影藏所有
    if data.UserID == 0 then
        if data.Card == -1 then
           self.gameTable:RefreshYouYouSignCard(nil,data.Card)
        end
        return
    end

    local card = data.Card
    local user_id = data.UserID
    local playerData = self:GetPlayerData(user_id)
    if playerData ~= nil then
        local chair_id = playerData.position_at + 1
        self.gameTable:RefreshYouYouSignCard(chair_id,card)
    end
end

function M:OnYouYouActionPass()
    local player = self:GetLookPlayer()
    if player then
        --當前玩家
        player:RefreshDisableCards({})
    end
end


function M:OnCmdOutCardBan(data)
    --悠悠麻将，玩家禁行牌function M:CmdOutCardBan(data)
    for user_id,ban_round in pairs(data.ban_map or {}) do
        local playerData = self:GetPlayerData(tonumber(user_id))
        if playerData ~= nil then
            local player = self.gameTable:GetPlayer(playerData.position_at + 1)
            player:SetDisCardRound(ban_round)
        end
    end
end

function M:OnCmdXuanGaoTing(data)
    
    local user_id = data.user_id
    local curPlayer = self:GetPlayerData(user_id)
    if curPlayer == nil then
        return
    end
    self.gameTable:XuanGaoTing(curPlayer.position_at + 1, true)
end


return M