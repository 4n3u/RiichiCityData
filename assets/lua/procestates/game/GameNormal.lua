
local GameBase = require("ProceStates/Game/GameBase")
local PurgatoryTableHelper = require "ProceStates/Game/PurgatoryTableHelper"
local GameTable = require("ProceStates.Game.Unit.GameTable")
local EGameCmptType = require "ProceStates/Game/EGameCmptType"

local csharp = csharp
local M = class(GameBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local GameHelper = GameHelper
local FunctionUtil = FunctionUtil
local Json = require "cjson"


function M:Init()
    self.game_type = EGameType.Normal
    local mjTableGo = csharp.GameObject.Find("Mj_Table")
    local elemsBinder = CommonHelper.GetUIElemBinder(mjTableGo)
    local sceneRootGo = csharp.GameObject.Find("MjSceneRoot")
    local sceneElemsBinder = CommonHelper.GetUIElemBinder(sceneRootGo)

    self:InitGameTable(elemsBinder,sceneElemsBinder)

    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.normalGameModel = normalGameModel
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    local enter_room_data = normalGameModel:GetEnterRoomData()
    self.room_data = enter_room_data
    self.abnormal_noaward = nil
    GameParam.MoQieColorTypeUse = GameParam.MoQieColorType
    -- if enter_room_data.initial_dealer_pos ~= nil then
    --     self:InitFirstBanker(enter_room_data.initial_dealer_pos + 1)
    -- end
    self.specialRewards = nil;
    self.isQingYiSeTrial = enter_room_data.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial
    self.ver_card_type = enter_room_data.options.card_type
    self.aK2PStage = EnumDefine.AK2PGameStage.A
    self.aK2PGameCount = 1
    
    self.super.Init(self)

    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnEnterRoom)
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
    Event.AddSelfListener(self, NetEvt.cmd_timing_room_over, self.OnGrandPrixRoomOver)

    Event.AddSelfListener(self, NetEvt.cmd_user_salvage, self.OnUserSalvage)
    Event.AddSelfListener(self, NetEvt.cmd_stage_upgrade, self.OnCMDStageUpgrade)
    Event.AddSelfListener(self, NetEvt.cmd_stage_end_award, self.OnCMDStageEndAward)

    Event.AddSelfListener(self, NetEvt.cmd_leisure_stage_upgrade, self.OnCMDLeisureStageUpgrade)

    --新增加
    Event.AddSelfListener(self, NetEvt.cmd_stage_activity_award, self.OnCMDStageActivityAward)
    Event.AddSelfListener(self,NetEvt.cmd_halloween_activity_award,self.OnCMDKeyHalloweenActivityAward) --活动已经过期
    Event.AddSelfListener(self,NetEvt.cmd_activity_award,self.OnCMDActivityAward)
    Event.AddSelfListener(self,NetEvt.cmd_command_game_rank_Award,self.OnCmdCommandGameRankAward)

    Event.AddSelfListener(self, NetEvt.cmd_online_state, self.OnCMDOnlineState)
    Event.AddSelfListener(self, NetEvt.cmd_table_hosting, self.OnCMDTableHosting)
    Event.AddSelfListener(self, NetEvt.cmd_auto_discard_tips, self.cmd_auto_discard_tips)
    Event.AddSelfListener(self, NetEvt.cmd_user_quit, self.OnCMDUserQuit)

    Event.AddSelfListener(self, NetEvt.cmd_show_termination, self.OnCMDShowTermination)
    Event.AddSelfListener(self, NetEvt.cmd_termination_result, self.OnCMDTerminationResult)

    Event.AddSelfListener(self, NetEvt.cmd_toward_end, self.OnCMDTowardEnd)
    Event.AddSelfListener(self, NetEvt.cmd_room_pause, self.OnCMDRoomPause)
    Event.AddSelfListener(self, NetEvt.cmd_user_show, self.OnCMDUserShow)

    Event.AddSelfListener(self, InternalEvt.update_operate_set, self.OnUpdateOperateSet)
    Event.AddSelfListener(self, InternalEvt.on_update_moqie_tips, self.OnUpdateMoQieTips)
    Event.AddSelfListener(self, NetEvt.cmd_sparkle_shan_yao_value_change, self.OnSparkleShanYaoValueChange)
    Event.AddSelfListener(self, NetEvt.cmd_dazzling_value_change, self.OnDazzlingValueChange)

    Event.AddSelfListener(self, NetEvt.cmd_game_abnormal_no_activity_award,self.OnCmdGameAbnormalNoActivityAward)
    Event.AddSelfListener(self, NetEvt.cmd_command_game_confirm_done, self.OnCmdCommandGameConfirmDone)
    Event.AddSelfListener(self, NetEvt.cmd_command_game_change_cards_done, self.OnCmdCommandGameChangeCardsDone)
    Event.AddSelfListener(self, NetEvt.rsp_command_game_change_cards, self.OnRspCommandGameChangeCards)
    Event.AddSelfListener(self, NetEvt.cmd_command_game_use_card, self.OnCmdCommandGameUseCard)
    Event.AddSelfListener(self, NetEvt.cmd_opening_bu_hua, self.OnCmdeOpeningBuHua)
    Event.AddSelfListener(self, NetEvt.cmd_xuan_gao_ting, self.OnCmdXuanGaoTing)
    Event.AddSelfListener(self, NetEvt.cmd_uno_xuan_gao_ting,self.OnCmdXuanGaoTing)
    --Event.AddSelfListener(self, NetEvt.cmd_ak_xuan_gao_ting, self.OnCmdAKXuanGaoTing)
    Event.AddSelfListener(self, NetEvt.cmd_user_guo_shui, self.OnCmdUserGuoShui)

    Event.AddSelfListener(self, NetEvt.cmd_stage_change, self.OnCmdStageChange)
    Event.AddSelfListener(self, NetEvt.cmd_guess_card_start, self.OnGuessCardStart)
    Event.AddSelfListener(self, NetEvt.cmd_ak_round_change, self.OnAKRoundChange)
    Event.AddSelfListener(self, NetEvt.cmd_out_card_ban,self.OnCmdOutCardBan)
    Event.AddSelfListener(self, NetEvt.cmd_action_start,self.OnCmdActionStart)
    Event.AddSelfListener(self, NetEvt.cmd_out_card_flag,self.OnCmdOutCardFlag)
    Event.AddSelfListener(self, NetEvt.cmd_declare_ting_operate,self.OnCmdDeclareTingOperate)

    Event.AddSelfListener(self, NetEvt.cmd_seventeen_choose_start, self.OnSeventeenChooseStart)
    Event.AddSelfListener(self, NetEvt.cmd_seventeen_choose_end, self.OnSeventeenChooseEnd)
    Event.AddSelfListener(self, NetEvt.cmd_seventeen_game_rank_Award,self.OnCmdSeventeenGameRankAward)

    Event.AddSelfListener(self,NetEvt.cmd_bleeding_swap_start,self.OnCmdBleedingSwapStart)
    Event.AddSelfListener(self,NetEvt.cmd_bleeding_swap_end,self.OnCmdBleedingSwapEnd)
    Event.AddSelfListener(self,NetEvt.rsp_bleeding_game_swap,self.OnRspBleedingGameSwap)
    Event.AddSelfListener(self,NetEvt.cmd_bleeding_hu_info_brc,self.OnCmdBleedingHuInfoBrc)
    Event.AddSelfListener(self,NetEvt.cmd_bleeding_li_zhi_revoke_brc,self.OnCmdBleedLiZhiRevokeBrc)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_hu_info_brc, self.OnCmdPurgatoryHuInfoBrc)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_li_zhi_revoke_brc, self.OnCmdPurgatoryLiZhiRevokeBrc)

    Event.AddSelfListener(self,NetEvt.cmd_kai_lizhi_ting_brc,self.OnCmdKaiLizhiTingBrc)

    Event.AddSelfListener(self, InternalEvt.on_directive_start_card_animation_done, self.OnDirectiveStartCardAnimationDone)
    Event.AddSelfListener(self, InternalEvt.on_driective_replenish_animation_done, self.OnDirectiveReplenishAnimationDone)
    Event.AddSelfListener(self, InternalEvt.fly_replenish_to_player_done, self.OnFlyReplenishToPlayerDone)
    Event.AddSelfListener(self, InternalEvt.directive_check_card, self.OnDirectiveCheckCard)
    Event.AddSelfListener(self, InternalEvt.directive_cancel_check_card, self.OnDirectiveCancelCheckCard)
    Event.AddSelfListener(self, InternalEvt.on_youyou_action_pass,self.OnYouYouActionPass)
    Event.AddSelfListener(self, InternalEvt.on_bleed_pulldown_handcard,self.OnBleedPullDownHandCard)
    Event.AddSelfListener(self, InternalEvt.on_purgatory_pulldown_handcard, self.OnPurgatoryPullDownHandCard)
    
    self.look_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:UpdateRoomData(enter_room_data)
    local showActionComp = self:GetComponent(EGameCmptType.ShowAction)
    if enter_room_data.options.is_not_effect ~= nil then
        showActionComp:DisableEffect(enter_room_data.options.is_not_effect)
    end
    
    log("the enter_room_data.options.is_not_show_hand is %s",tostring(enter_room_data.options.is_not_show_hand))
    if enter_room_data.options.is_not_show_hand ~= nil then
        showActionComp:DisableHand(enter_room_data.options.is_not_show_hand)
    end

    if enter_room_data.is_reconnect then
        self:OnEnterRoom(enter_room_data)
    else
        if self.online_state_data == nil then
            self.online_state_data = {}
        end
        for _, player_info in ipairs(enter_room_data.players) do
            if player_info.room_status ~= nil then
                self.online_state_data[player_info.user.user_id] = player_info.room_status == 0
            end
        end
        local start_data = normalGameModel:GetGameStartData()
        if start_data ~= nil then
            self:S2CGameStart(start_data)
        end
        local options = enter_room_data.options
        local is_office_match = (options.game_play == EnumDefine.GamePlayType.Match  and options.match_type == EnumDefine.MatchType.Full) or options.game_play == EnumDefine.GamePlayType.OneRoundFight or options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby
        if is_office_match then
            log("is_office_match ");
            --官方賽首次進入是沒有 段位戰的匹配動畫的
            --normalGameModel:ReqUserPrepare()
        else
            self.wait_timer = Timer.New(function()
                log("is_office_matchtimer ");
                --服务器资源加载完成
                --normalGameModel:ReqUserPrepare()
                self.wait_timer = nil
            end, 3, 1,false)
            self.wait_timer:Start()
        end

        --更新狀態
        Event.Brocast(InternalEvt.on_online_state, self.online_state_data)
    end
end

function M:InitGameTable(elemsBinder,sceneElemsBinder)

    self.gameTable = GameTable.new(elemsBinder, sceneElemsBinder)
end


function M:InitGameComponents()
    self.super.InitGameComponents(self)
    self:AddComponent(EGameCmptType.Oper)
    self:AddComponent(EGameCmptType.ActionTips)
    self:AddComponent(EGameCmptType.Closeup)
    self:AddComponent(EGameCmptType.DealCard)
    self:AddComponent(EGameCmptType.ShowAction)
    self:AddComponent(EGameCmptType.AutoSound)
    self:AddComponent(EGameCmptType.CameraEffect)
end

function M:Release()
    self.is_pause = nil
    Event.RemoveSelfListener(self)
    if self.wait_timer ~= nil then
        self.wait_timer:Stop()
        self.wait_timer = nil
    end

    if self.anim_timer ~= nil then
        self.anim_timer:Stop()
        self.anim_timer = nil
    end
    self.super.Release(self)
end

function M:DealFromHeap(is_gang_incard)
    -- 此方法供重连还原手牌、牌河与展示牌使用，逃杀不按展示牌数扣牌山。
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        return self.gameTable:CreatePurgatoryCard()
    end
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

--[[
    断线重连进来的
]]
function M:OnEnterRoom(data)
    if not data.is_reconnect then
        return
    end
    Event.Brocast(InternalEvt.on_enter_room)
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local start_game_data = normalGameModel:GetGameStartData()
    if start_game_data == nil then
        --游戏还未开始
        self:ProcessVote(data)
        return
    end
    self.is_game_start = true
    self:InitGameData(start_game_data,data.game_end_data);

    local dealCardComp = self:GetComponent(EGameCmptType.DealCard)
    local gang_bao_pai_data = normalGameModel:GetGangBaoPaiData()
    local gang_bao_len = 0
    local gang_bao_pai_list
    if gang_bao_pai_data ~= nil then
        gang_bao_pai_list = gang_bao_pai_data.cards
        gang_bao_len = #gang_bao_pai_list
    end
    dealCardComp:StartDice(start_game_data, true, true, gang_bao_len)
    --设置王牌位置
    self.gameTable:PlaceWangPai()
    --更新在線狀態
    if self.online_state_data == nil then
        self.online_state_data = {}
    end
    -- local cmd_gang_bao_brc = {}
    -- cmd_gang_bao_brc = data.hand_status.bao_pai_list
    --已经摸牌的数量
    local draw_card_num = 0
    
    if gang_bao_len > 0 then
        for i = 1, gang_bao_len do
            local gangBaoCard = self.gameTable:GetGangBaoPai(i)
            gangBaoCard:ChangeFlag(gang_bao_pai_list[i])
            gangBaoCard.cardTrans.localEulerAngles = cache_vec3:Set(-180, 0, 0)
        end
    end

    self:SetAK2PGameCount(data.hand_status.game_count)
    self:SetAK2PStage(data.hand_status.stage)

    if self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        Event.Brocast(InternalEvt.on_end_guess_mahjong, true)
        if UIHelper.IsViewShow(UIViewDef.AK2PGuessResult) then
            UIHelper.HideView(UIViewDef.AK2PGuessResult)
        end
    end


    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        local records = PurgatoryTableHelper.MakeHuRecords(data.hand_status.purgatory_hu_record)
        self:GetLookPlayer():SetPurgatoryHuData(records)
    elseif not FunctionUtil.IsLuaNil(data.hand_status.hu_record) then
        local log_list = {}
        for k,v in pairs(data.hand_status.hu_record or {}) do
            local log_data = {
                users = {},
                round = 0,
                hu_type = 0
            }
            local hu_type = 0
            for _,info in pairs(v.record or {}) do
                local item = nil
                --自摸的人
                if info.type == 0 then
                    hu_type = 1
                    item = {user_id = info.user_id,point = info.point, win = true}
                end
                --荣和的人
                if info.type == 1 then
                    hu_type = 0
                    item = {user_id = info.user_id,point = info.point, win = true}
                end

                --放铳的人
                if info.type == 2 then
                    item = {user_id = info.user_id,point = info.point, win = false}
                end
                if item then
                    table.insert(log_data.users,item)
                end
            end

            log_data.hu_type = hu_type
            log_data.round = v.round_num
            table.insert(log_list,log_data)
            local lookPlayer = self:GetLookPlayer()
            lookPlayer:SetBleedHuData(log_list)
        end
    end

    local look_player_info
    local ak_xuan_gao_ting_player_info
    local is_public_card = self.room_data.options.is_public_card

    for _, player_info in ipairs(data.players) do
    
        local player = self.gameTable.playerChairList[player_info.position_at + 1]
        if self.look_chair_id == player_info.position_at + 1 then
            look_player_info = player_info
        end
        if self.room_data.options.game_mode ~= EnumDefine.GameModeType.Seventeen then
            draw_card_num = draw_card_num + player_info.hand_card_num
        end
        --还原玩家手牌
        if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            UIHelper.HideView(UIViewDef.SeventeenSelectCard)

            if data.hand_status.is_choose_cards_end then
                if not FunctionUtil.IsLuaNil(player_info.hand_cards) and #player_info.hand_cards > 0 then
                    for _, flag in ipairs(player_info.hand_cards) do
                        local card
                        if gang_bao_len > 0 then
                            card = self.gameTable:DealFromHeap(true)
                            gang_bao_len = gang_bao_len - 1
                        else
                            card = self.gameTable:DealFromHeap()
                        end
                        card:ChangeFlag(flag)
                        player:DealSeventeen(card)
                    end
                    player:SortSeventeenHandCard()
                else
                    for i = 1, player_info.hand_card_num do
                        local card
                        if gang_bao_len > 0 then
                            card = self.gameTable:DealFromHeap(true)
                            gang_bao_len = gang_bao_len - 1
                        else
                            card = self.gameTable:DealFromHeap()
                        end
                        player:DealSeventeen(card)
                    end
                end

                if not FunctionUtil.IsLuaNil(player_info.out_card_pool) and #player_info.out_card_pool > 0 then
                    for _, flag in ipairs(player_info.out_card_pool) do
                        local card
                        if gang_bao_len > 0 then
                            card = self.gameTable:DealFromHeap(true)
                            gang_bao_len = gang_bao_len - 1
                        else
                            card = self.gameTable:DealFromHeap()
                        end
                        card:ChangeFlag(flag)
                        player:Deal(card)
                    end
                    player:RepositionHandCard(false)
                else
                    for i = 1, player_info.out_card_pool_num do
                        local card
                        if gang_bao_len > 0 then
                            card = self.gameTable:DealFromHeap(true)
                            gang_bao_len = gang_bao_len - 1
                        else
                            card = self.gameTable:DealFromHeap()
                        end
                        player:Deal(card)
                    end
                    player:RepositionHandCard(false)
                end
            end
        else
            if not FunctionUtil.IsLuaNil(player_info.hand_cards) and #player_info.hand_cards > 0 then
                for _, flag in ipairs(player_info.hand_cards) do
                    local card
                    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
                        card = self.gameTable:CreatePurgatoryCard()
                    elseif gang_bao_len > 0 then
                        card = self.gameTable:DealFromHeap(true)
                        gang_bao_len = gang_bao_len - 1
                    else
                        card = self.gameTable:DealFromHeap()
                    end
                    card:ChangeFlag(flag)
                    player:Deal(card)
                end
                player:RepositionHandCard(false)
             
            else
                for i = 1, player_info.hand_card_num do
                    local card
                    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
                        card = self.gameTable:CreatePurgatoryCard()
                    elseif gang_bao_len > 0 then
                        card = self.gameTable:DealFromHeap(true)
                        gang_bao_len = gang_bao_len - 1
                    else
                        card = self.gameTable:DealFromHeap()
                    end
                    player:Deal(card)
                end
                player:RepositionHandCard(false)
            end
            player:SetIsShareHands(is_public_card)
        end

        --翻转牌的下标
        local flips = {}
        --还原玩家指令牌
        local command_game_info = GameHelper.GetCommandGameInfo(player_info)
        if command_game_info then
            if command_game_info.hand_cards  then
                if self.look_chair_id == (player_info.position_at + 1) then
                    player:SetPlayerDirectives(command_game_info.hand_cards,0)
                end
            end
            if command_game_info.pai_he_flipped_card_indexes then
                for _,idx in pairs(command_game_info.pai_he_flipped_card_indexes or {}) do
                    flips[idx + 1] = true
                end
            end
        end

        if not FunctionUtil.IsLuaNil(player_info.pai_he_jian_tao_card_indexes) and self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
            for __, idx in ipairs(player_info.pai_he_jian_tao_card_indexes) do
                flips[idx + 1] = true
            end
        end

        --还原玩家的弃牌堆
        if not FunctionUtil.IsLuaNil(player_info.pai_he) then
            for __, flag in ipairs(player_info.pai_he) do
                local card = self:DealFromHeap()
                card:ChangeFlag(flag)
                local is_li_zhi_tag = __ == player_info.li_zhi_pos
                player:MoveToDiscard(card, is_li_zhi_tag)
                if flips[__] then
                    card:FlipZFormOrigin(true)
                end
                if __ == player_info.xuan_ting_pos then
                    self.gameTable:SetAK2PXuanGaoTingCard(card)
                end
                draw_card_num = draw_card_num + 1
            end
        end
        if not FunctionUtil.IsLuaNil(player_info.discard_state) then
            for __, state in ipairs(player_info.discard_state) do
                local card = player.discardList[__]
                if not card.flipZ or self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
                    card:SetIsMoQie(not state)
                end
            end
        end

        --还原台麻和AK二人麻将听牌状态and悠悠麻将
        player:SetIsXuanGaoTing(player_info.is_xuan_gao_ting or player_info.is_ak_xuan_gao_ting or player_info.is_uno_xuan_gao_ting)

        if player_info.is_ak_xuan_gao_ting then
            ak_xuan_gao_ting_player_info = player_info
        end

        --还原立直状态
        player.isLiZhi = player_info.is_li_zhi
        player.is_real_lizhi = player_info.is_li_zhi
        if player_info.is_li_zhi then
            --摆放立直棒
            Event.Brocast(InternalEvt.create_lizhibang, player)
            if FunctionUtil.IsLuaNil(data.game_end_data) and self.room_data.options.game_mode ~= EnumDefine.GameModeType.Seventeen then--已经结算时 不用算立直棒
                -- 十七步立直不支付点数
                for __, user_info in ipairs(start_game_data.user_info_list) do
                    if user_info.user_id == player_info.user.user_id then
                        user_info.hand_points = user_info.hand_points - GameParam.LiZhiScore
                        self.gameTable:UpdateScore(player_info.position_at + 1, user_info.hand_points)
                    end
                end
            end
            if player_info.li_zhi_operate == EMjLiZhiOperate.KaiLiZhi then
                if self.look_chair_id ~= (player_info.position_at + 1) then
                    player:SetShowHandCard(true)
                    player:SortHandCard(true)
                end
                player:ActionKaiLiZhi()
            end
        end

        self.gameTable:SetExistShaoJi(player_info.position_at + 1, player_info.is_exist_shao_ji)

        --设置满贯
        self.gameTable:SetIsManGuan(player_info.user.user_id,player_info.room_exist_man_guan)
        --还原附露信息
        if not FunctionUtil.IsLuaNil(player_info.fu_lou_list) then
            for __, info in ipairs(player_info.fu_lou_list) do
                local fromSeatType = info.player_type + 1
                local fromChairID = GameHelper.SeatTypeToChairID(player_info.position_at + 1, fromSeatType)
                if data.options.player_count == 3 then
                    if info.position ~= nil then
                        fromChairID = info.position + 1
                        local fromPlayer = self.gameTable.playerChairList[fromChairID]
                        fromSeatType = GameHelper.PosIdxToSeatType(player:GetPosIdx(), fromPlayer:GetPosIdx())
                    end
                elseif data.options.player_count == 2 then
                    -- 照猫画虎，理论上所有人数都能直接这么算，可以直接忽略服务器的 player_type
                    if info.position ~= nil then
                        fromChairID = info.position + 1
                        local fromPlayer = self.gameTable.playerChairList[fromChairID]
                        fromSeatType = GameHelper.PosIdxToSeatType(player:GetPosIdx(), fromPlayer:GetPosIdx())
                    end
                end
                
                local fromPlayer = self.gameTable.playerChairList[fromChairID]
                if GameHelper.IsActionChi(info.action_type) then
                    local card = self:DealFromHeap()
                    card:ChangeFlag(info.card)
                    local removeList = {}
    

                    for i = #info.group_cards, 1, -1 do
                        local flag = info.group_cards[i]
                        local g_card = self:DealFromHeap()
                        g_card:ChangeFlag(flag)
                        table.insert(removeList, g_card)
                    end
                    table.insert(removeList, card)
                    if self.room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
                        local new_list = {removeList[2],removeList[3],removeList[1] }
                        removeList = new_list
                    end
                    player:MoveToPublic(removeList, info.action_type, card)
                    table.insert(fromPlayer.outCardList, card)
                    draw_card_num = draw_card_num + 3
                elseif info.action_type == EMjActionType.ActionPeng then
                    local removeList = {}
                    for k, flag in ipairs(info.group_cards) do
                        local g_card = self:DealFromHeap()
                        g_card:ChangeFlag(flag)
                        table.insert(removeList, g_card)
                    end
                    local card = self:DealFromHeap()
                    card:ChangeFlag(info.card)
                    if fromSeatType == EMjSeatType.MST_FORMER then
                        table.insert(removeList, card)
                    elseif fromSeatType == EMjSeatType.MST_LATTER then
                        table.insert(removeList, 1, card)
                    else
                        table.insert(removeList, 2, card)
                    end
                    player:MoveToPublic(removeList, EMjActionType.ActionPeng, card)
                    table.insert(fromPlayer.outCardList, card)
                    draw_card_num = draw_card_num + 3
                elseif info.action_type == EMjActionType.ActionBuGang then
                    local removeList = {}
                    for k, flag in ipairs(info.group_cards) do
                        local g_card = self:DealFromHeap()
                        g_card:ChangeFlag(flag)
                        table.insert(removeList, g_card)
                    end
                    local pengCard = self:DealFromHeap()
                    pengCard:ChangeFlag(info.bu_gang_peng_card)
                    if fromSeatType == EMjSeatType.MST_FORMER then
                        table.insert(removeList, pengCard)
                    elseif fromSeatType == EMjSeatType.MST_LATTER then
                        table.insert(removeList, 1, pengCard)
                    else
                        table.insert(removeList, 2, pengCard)
                    end
                    player:MoveToPublic(removeList, EMjActionType.ActionPeng, pengCard)
                    --在加上补杠
                    local card = self:DealFromHeap()
                    card:ChangeFlag(info.card)
                    player:MoveBuGangToPublic(card)
                    table.insert(fromPlayer.outCardList, pengCard)
                    draw_card_num = draw_card_num + 4

                    --血流/炼狱逃杀 玩法處理 
                    if not FunctionUtil.IsLuaNil(info.is_chong) then
                        if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
                            pengCard:SetPurgatoryChongDisplay(info.is_chong)
                        else
                            pengCard:SetBleedChongDisplay(info.is_chong)
                        end
                    end
                elseif info.action_type == EMjActionType.ActionMingGang then
                    local removeList = {}
                    for k, flag in ipairs(info.group_cards) do
                        local g_card = self:DealFromHeap()
                        g_card:ChangeFlag(flag)
                        table.insert(removeList, g_card)
                    end
                    local card = self:DealFromHeap()
                    card:ChangeFlag(info.card)
                    if fromSeatType == EMjSeatType.MST_FORMER then
                        table.insert(removeList, card)
                    elseif fromSeatType == EMjSeatType.MST_LATTER then
                        table.insert(removeList, 1, card)
                    else
                        table.insert(removeList, 3, card)
                    end
                    player:MoveToPublic(removeList, EMjActionType.ActionMingGang, card)
                    table.insert(fromPlayer.outCardList, card)
                    draw_card_num = draw_card_num + 4
                elseif info.action_type == EMjActionType.ActionAnGang then
                
                    local removeList = {}
                    for k, flag in ipairs(info.group_cards) do
                        local g_card = self:DealFromHeap()
                        g_card:ChangeFlag(flag)
                        table.insert(removeList, g_card)
                    end
                    local card = self:DealFromHeap()
                    card:ChangeFlag(info.card)
                    table.insert(removeList, card)
                    player:MoveToPublic(removeList, EMjActionType.ActionAnGang)
                    draw_card_num = draw_card_num + 4
                else
                    logWarn("enter game fu_lou_list not process action_type:%s", info.action_type)
                end
            end
        end

        --拔北信息
        if not FunctionUtil.IsLuaNil(player_info.pull_north_list) then
            for __, flag in ipairs(player_info.pull_north_list) do
                local card = self:DealFromHeap(true)
                card:ChangeFlag(flag)
                player:MoveToNorthNode(card)
                draw_card_num = draw_card_num + 1
            end
        end

        --拔北模切状态
        if not FunctionUtil.IsLuaNil(player_info.pull_north_state) then
            for __,state in ipairs(player_info.pull_north_state) do
                local card = player.northList[__]
                if card then
                    card:SetIsMoQie(not state)
                end
            end
        end

        --补花状态
        if not FunctionUtil.IsLuaNil(player_info.bu_hua_list) then
            for __, flag in ipairs(player_info.bu_hua_list) do
                local card = self:DealFromHeap(true)
                card:ChangeFlag(flag)
                player:MoveToHuaNode(card)
                --补花是强制的
                card:SetIsMoQie(true)
                draw_card_num = draw_card_num + 1
            end
        end

        --拔悠信息
        if not FunctionUtil.IsLuaNil(player_info.pull_you_list) then
            for _,flag in ipairs(player_info.pull_you_list) do
               local card = self:DealFromHeap(true)
               card:ChangeFlag(flag)
               player:MoveToYouNode(card)
               draw_card_num = draw_card_num + 1
            end
        end

        --拔悠模切状态
        if not FunctionUtil.IsLuaNil(player_info.pull_you_state) then
            for _,state in ipairs(player_info.pull_north_state) do
                local card = player.youList[_]     
                if card then
                    card:SetIsMoQie(not state)
                end       
            end
        end

        --过牌状态还原
        if not FunctionUtil.IsLuaNil(player_info.check_card_status) then
            local chair_id = player_info.position_at + 1
            local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.room_data.options.player_count)
            Event.Brocast(InternalEvt.on_youyou_opt_skip,player_info.check_card_status,idx)
        end

        --胡牌
        if player_info.hu_card ~= nil and player_info.hu_card ~= 0 then
            player.hu_flag = player_info.hu_card
        end
        player.cartoon_type = player_info.cartoon_type

        self.online_state_data[player_info.user.user_id] = player_info.room_status == 0
        player:SetIsShowAutoGang(player_info.is_show_auto_gang)

        --显示宣告听牌
        if player_info.declare_left_time and player_info.declare_left_time > 0 then
            if player == self:GetLookPlayer() then
                --當前玩家
                self:OnCmdDeclareTingOperate({LeftTime = player_info.declare_left_time}) 
            end
        end

        if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
            draw_card_num = self:RestorePurgatoryPlayer(player, player_info, draw_card_num)
        else
            --血流玩法 还原手牌位置
            if player_info.is_bleeding_hu and (not player_info.is_bleeding_out) then
                --是否已经糊过了
                player:SetBleedHu(player_info.is_bleeding_hu)
                local lookPlayer = self:GetLookPlayer()
                if player == lookPlayer then
                    --当前视角的玩家
                    player:PutDownHandCards()
                end
            end

            --血流玩法 是否已经出局
            if player_info.is_bleeding_out then 
                player:SetBleedOut(player_info.is_bleeding_out)
            end

            --血流玩法 还原自摸牌列表
            if not FunctionUtil.IsLuaNil(player_info.zi_mo_cards) then
                for k,flag in ipairs(player_info.zi_mo_cards or {}) do
                    local card = self:DealFromHeap()
                    card:ChangeFlag(flag)
                    player:MoveToBleedZimoNode(card)
                    draw_card_num = draw_card_num + 1
                end
            end

            --血流玩法 胡牌数量
            if not FunctionUtil.IsLuaNil(player_info.hu_card_map) then
                local hu_card_list = {}
                for flag_str,num in pairs(player_info.hu_card_map or {}) do
                    local flag = tonumber(flag_str)
                    local item = {flag = flag,num = num}
                    table.insert(hu_card_list,item)
                end
                player:SetBleedHuCardData(hu_card_list)
            end

            --血流玩法 铳牌的序号
            if not FunctionUtil.IsLuaNil(player_info.chong_card_pos) then
                player:SetBleedChongCards(player_info.chong_card_pos)
            end

        end

        --向听数
        if not FunctionUtil.IsLuaNil(player_info.diff_ting) then
            if player_info.diff_ting > 0 then
                player:SetXiangTingNum(player_info.diff_ting)
            end
        end

        --开立直听牌信息
        if not FunctionUtil.IsLuaNil(player_info.kai_lizhi_ting_info) then
            player:PushKaiLizhiTingInfo(player_info.kai_lizhi_ting_info)
        end
    end

    if self:IsAK2PStageB() and ak_xuan_gao_ting_player_info then
        self:UpdateAKXuanGaoTingPrivate(ak_xuan_gao_ting_player_info.position_at)
    end

    self:OnDealEnd(data.is_reconnect, nil)

    if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen and not data.hand_status.is_choose_cards_end then
        UIHelper.ShowView(UIViewDef.SeventeenSelectCard, data.is_reconnect)
    end

    self:StartGame()
    normalGameModel:OnStartRecvMsg()
    --在更新下宝牌信息, StartGame里面会清理掉
    normalGameModel.gang_bao = gang_bao_pai_data
    if gang_bao_pai_list ~= nil then
        self.gameTable:UpdateGangBaoCards(gang_bao_pai_list)
        for i = 1, gang_bao_len do
            local gangBaoCard = self.gameTable:GetGangBaoPai(i)
            if self.gameTable:IsBaoPai(gangBaoCard:GetFlag()) then
                gangBaoCard:ShowBaoPaiLight()
            end
        end
        Event.Brocast(InternalEvt.action_gang_bao_pai_brc, {cards = gang_bao_pai_list})
    end

    --还原action_info
    local action_info = data.action_info
    --action_info為空，代表刚开局
    local is_new_start = false
    if FunctionUtil.IsLuaNil(action_info) then
        action_info = {}
        is_new_start = true
    end
    local lookPlayer = self:GetLookPlayer()

    local has_ting = false
    if not FunctionUtil.IsLuaNil(action_info.ting_list) and #action_info.ting_list > 0 then
        has_ting = true
        lookPlayer:SetTingListOnReconnect(action_info.ting_list, look_player_info.is_li_zhi_zhen_ting, look_player_info.is_tong_xun_zhen_ting, look_player_info.is_qi_pai_zhen_ting,look_player_info.is_guo_shui)
        GameHelper.SortTableCards(action_info.ting_list, "ting_card")
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = action_info.ting_list}, lookPlayer.isLiZhi, lookPlayer.cartoon_type)
    elseif self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
        for _, player_info in ipairs(data.players) do
            if self.look_chair_id == player_info.position_at + 1 then
                if not FunctionUtil.IsLuaNil(player_info.choose_info) and not FunctionUtil.IsLuaNil(player_info.choose_info.ting_info) and #player_info.choose_info.ting_info > 0 then
                    local ting_info = player_info.choose_info.ting_info
                    lookPlayer:SetTingListOnReconnect(ting_info, look_player_info.is_li_zhi_zhen_ting, look_player_info.is_tong_xun_zhen_ting, look_player_info.is_qi_pai_zhen_ting,look_player_info.is_guo_shui)
                    GameHelper.SortTableCards(ting_info, "ting_card")
                    Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list =ting_info}, lookPlayer.isLiZhi, lookPlayer.cartoon_type)
                    break
                end
            end
        end
    end
    --如果没有听牌，且有振听
    if not has_ting and (look_player_info.is_li_zhi_zhen_ting or  look_player_info.is_tong_xun_zhen_ting or look_player_info.is_qi_pai_zhen_ting)  then--已经结算时
        lookPlayer:SetNoTingZhenTing(look_player_info.is_li_zhi_zhen_ting,look_player_info.is_tong_xun_zhen_ting,look_player_info.is_qi_pai_zhen_ting)
    end

    local curPlayer
    self.gameTable.curOperPlayer = nil
    --开局是为0，摸牌完后是0
    local last_action_type = 0
    --当前玩家是空为刚开局
    local lastPlayer
    --current_user_id,last_user_id都未0證明是剛開始才發完牌
    if action_info.current_user_id ~= nil then
        local curPlayerData
        last_action_type = action_info.last_action_type
        if action_info.current_user_id == 0 then
            if action_info.last_user_id == 0 then
                --才剛開始
                local banker_player = self:GetPlayerDataByChairID(self.banker)
                if banker_player ~= nil then
                    action_info.current_user_id = banker_player.user.user_id
                end
                is_new_start = true
            else
                --已经结束了
                action_info.current_user_id = action_info.last_user_id
            end
        end
        curPlayerData = self:GetPlayerData(action_info.current_user_id)
        local cur_chair_id = curPlayerData.position_at + 1
        curPlayer = self.gameTable.playerChairList[cur_chair_id]
        if action_info.last_user_id ~= 0 then
            --==0刚开局，还未出牌的情况
            local lastPlayerData = self:GetPlayerData(action_info.last_user_id)
            local last_chair_id = lastPlayerData.position_at + 1
            lastPlayer = self.gameTable.playerChairList[last_chair_id]
            lastPlayer.lastAction = last_action_type
        end

        if self:IsAK2PStageB() and not curPlayer:GetIsXuanGaoTing() then
            Event.Brocast(InternalEvt.on_start_guess_mahjong, false)
        end

        self.gameTable.lastAction = last_action_type
        self.gameTable:UpdateCurOper(cur_chair_id)

        --自己玩家设置为操作等到current_action里面处理，没有收到则代表当前玩家已经出完牌了
        if lookPlayer ~= curPlayer then
            self.gameTable.curOperPlayer = curPlayer
        end

        if last_action_type == EMjActionType.ActionOutCard then
            --已经出完牌了，上次
            local last_out_card = lastPlayer.discardList[#lastPlayer.discardList]
            self.gameTable.lastOutCard = last_out_card 
            self.gameTable.curOutCard = last_out_card
            self.gameTable.outCardPlayer = lastPlayer

            if self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
                if self.gameTable.ak2pXuanGaoTingCard then
                    last_out_card = self.gameTable.ak2pXuanGaoTingCard
                end
            end
            
            if last_out_card ~= nil then
                self.gameTable:ShowArrowTips(true, last_out_card)
            end

        elseif last_action_type == EMjActionType.ActionAnGang then
            self.gameTable.lastAnGangplayer = lastPlayer
            local out_card, action = lastPlayer:GetLastActionOutCard()
            if action ~= last_action_type then
                logError("action not eq %s, %s", action, last_action_type)
            end
            lastPlayer.lastAnGangCard = out_card
        elseif last_action_type == EMjActionType.ActionBuGang then
            self.gameTable.lastBuGangPlayer = lastPlayer
            local out_card, action = lastPlayer:GetLastActionOutCard()
            if action ~= last_action_type then
                logError("action not eq %s, %s", action, last_action_type)
            end
            lastPlayer.lastBuGangCard = out_card
        elseif last_action_type == EMjActionType.ActionBuHua then
            self.gameTable.lastBuHuaPlayer = lastPlayer
        elseif last_action_type == EMjActionType.ActionAK2PGuess then
            if self.gameTable.ak2pXuanGaoTingCard then
                self.gameTable:ShowArrowTips(true, self.gameTable.ak2pXuanGaoTingCard)
            end
        end
    end

    --当前玩家操作
    local current_action = action_info.current_action
    if not FunctionUtil.IsLuaNil(current_action) then

        -- 将最后摸的牌放到最后
        local inCard = lookPlayer.privateList[#lookPlayer.privateList]
        local is_in_card = false
        --in_card为0是庄家开局，或者操作后等待出牌
        if not FunctionUtil.IsLuaNil(current_action.in_card) and current_action.in_card ~= 0 then
            if inCard:GetFlag() ~= current_action.in_card then
                logError("OnEnterRoom incard：%s, in_card:%s", inCard:GetFlag(), action_info.in_card)
            end
            is_in_card = true
        elseif self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            -- 十七步不会摸牌
        else
            if lookPlayer:GetChairID() == self.banker then
                if last_action_type == 0 then
                    is_in_card = true
                end
            end
        end
        
        lookPlayer:SortHandCard(true)
        if is_in_card then
            for _, card in ipairs(lookPlayer.privateList) do
                if card == inCard then
                    --移动到最后
                    table.remove(lookPlayer.privateList, _)
                    table.insert(lookPlayer.privateList, inCard)
                    break
                end
            end
        end
        lookPlayer:UpdateHandIndex()
        lookPlayer:RepositionHandCard(false)
        --跟手牌隔开一点距离
        if is_in_card then
            local posX = inCard:GetPos().x + GameParam.DrawOffsetDis
            cache_vec3:Set(posX, 0, 0)
            inCard:SetPos(cache_vec3)
            self.gameTable.curOperPlayer = lookPlayer
            lookPlayer.lastDrawCard = inCard
            if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory and lookPlayer:GetPurgatoryHu() then
                -- 快照已有摸牌待处理，恢复已和牌玩家的摸切状态。
                lookPlayer.lastAction = EMjActionType.ActionDrawCard
            end
        else
            self.gameTable.curOperPlayer = lookPlayer
            if lastPlayer ~= nil and GameHelper.IsActionChi(last_action_type) or last_action_type == EMjActionType.ActionPeng then
                --更新吃替信息
                local group_info = lastPlayer.groupList[#lastPlayer.groupList]
                if group_info ~= nil then
                    lookPlayer:UpdateHandsState(last_action_type, group_info.out_card:GetRealFlag())
                end
            end
        end

        self:UpdateCurrentAction(current_action)

        --如果有发振听则肯定不是同巡振听，需要显示振听
        if current_action.in_ting_info ~= nil and #current_action.in_ting_info > 0 then
            lookPlayer:UpdateInTingInfo(current_action.in_ting_info)
            Event.Brocast(InternalEvt.update_cartoon_type_in_reconnect, lookPlayer.cartoon_type)
        end

    else
        
        if is_new_start and lookPlayer:GetChairID() == self.banker and #lookPlayer.privateList > 0 then
            local inCard = lookPlayer.privateList[#lookPlayer.privateList]
            lookPlayer:SortHandCard(true)
            for _, card in ipairs(lookPlayer.privateList) do
                if card == inCard then
                    --移动到最后
                    table.remove(lookPlayer.privateList, _)
                    table.insert(lookPlayer.privateList, inCard)
                    break
                end
            end
            lookPlayer:UpdateHandIndex()
            lookPlayer:RepositionHandCard(false)

            local posX = inCard:GetPos().x + GameParam.DrawOffsetDis
            cache_vec3:Set(posX, 0, 0)
            inCard:SetPos(cache_vec3)
            self.gameTable.curOperPlayer = lookPlayer
            lookPlayer.lastDrawCard = inCard
        else
            local inCard = lookPlayer.privateList[#lookPlayer.privateList]
            lookPlayer.lastDrawCard = inCard
            lookPlayer:SortHandCard(true)
            lookPlayer:RepositionHandCard(false)
        end
    end

    if is_public_card then
        for _, player_info in ipairs(data.players) do
            local player = self.gameTable.playerChairList[player_info.position_at + 1]
            player:SortHandCard(true)
            player:RepositionHandCard(false)
        end
    end

    --还原行牌禁止信息
    if  not FunctionUtil.IsLuaNil(action_info.out_card_ban_info) then
        for user_id,num in pairs(action_info.out_card_ban_info or {}) do
            local playerData = self:GetPlayerData(user_id)
            if playerData ~= nil then
                local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                player:SetDisCardRound(num)
            end
        end
    end

    --其他操作
    if not FunctionUtil.IsLuaNil(action_info.other_action) then
        --self.gameTable.lastAction = EMjActionType.ActionOutCard
        --outCardPlayer在hand_status里面已经设置了
        --自己可以操作了，当前玩家应该是nil
        self.gameTable.curOperPlayer = nil
        self:OnCMDSendOtherAction(action_info.other_action)
    end

    --血流玩法还原推荐牌
    if self.room_data.options.game_mode == EnumDefine.GameModeType.Bleed then            
        for _, player_info in ipairs(data.players) do
           --换出的牌
           if self.look_chair_id == player_info.position_at + 1 then

            if (not FunctionUtil.IsLuaNil(player_info.swap_out_cards)) and #player_info.swap_out_cards > 0 then
                --请求换牌完成

                if data.hand_status.is_swap_cards_end then
                    --整个流程完成
                    self.gameTable:SetBleedExchangeCard(false)
                    self.gameTable:SetIsWaitExchangeCard(false)
                    local player = self.gameTable:GetPlayer(self.look_chair_id)
                    player:ReadyAllBleedCards()
                else
                    --换牌请求完成，等待中
                    Event.Brocast(NetEvt.cmd_bleeding_swap_start,{swap_fixed_time = player_info.swap_fixed_time or 1,swap_var_time =  player_info.swap_var_time},player_info.recommend_swap_cards,true)
                    local player = self.gameTable:GetPlayer(self.look_chair_id)
                    player:RePreparedBleedExchangeCard(player_info.swap_out_cards)
                    player:ReadyAllBleedCards()
                    self.gameTable:SetIsWaitExchangeCard(true)
                    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
                    local game_start_data = normalGameModel:GetGameStartData()
                    game_start_data.swap_type = data.hand_status.swap_type
                    Event.Brocast(NetEvt.rsp_bleeding_game_swap)
                end               
            else
                local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
                local game_start_data = normalGameModel:GetGameStartData()
                game_start_data.swap_type = data.hand_status.swap_type
                self.gameTable:SetIsWaitExchangeCard(false)
                self.gameTable:SetBleedExchangeCard(true)
                local player = self.gameTable:GetPlayer(self.look_chair_id)
                player:ReadyAllBleedCards()
                --开启倒计时
                Event.Brocast(NetEvt.cmd_bleeding_swap_start,{swap_fixed_time = player_info.swap_fixed_time or 1,swap_var_time =  player_info.swap_var_time},player_info.recommend_swap_cards)
            end
            break
           end
        end
    end


    --游戏结束
    if not FunctionUtil.IsLuaNil(data.game_end_data) then
        local game_end_data = data.game_end_data
        for _, win_info in ipairs(type(game_end_data.win_info) == "table" and game_end_data.win_info or {}) do
            local playerData = self:GetPlayerData(win_info.user_id)
            if playerData ~= nil then
                local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                if win_info.user_cards ~= nil then
                    if not player.isShowHandCard then
                        if game_end_data.end_type == EMjGameEndType.ZiMo or
                           game_end_data.end_type == EMjGameEndType.BaXianGuoHaiEnd or 
                           game_end_data.end_type == EMjGameEndType.BaXianGuoHaiAndZiMoEnd or 
                           game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd then

                             player:ShowHandCardZiMo(win_info.user_cards, player.hu_flag)
                             player:KeepLastDrawCardSpace()                        

                        elseif game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd then
                            --七抢一吃糊结束，表现上是自摸
                            player:ShowHandCard(win_info.user_cards)
                            player.huCard = player:MoveCardToLast(win_info.user_cards[#win_info.user_cards])
                            player:KeepLastDrawCardSpace()
                        elseif game_end_data.end_type == EMjGameEndType.AK2PGuessSuccess then
                            -- AK二人麻将玩法的猜牌成功结算单独处理
                        else
                            if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
                                player:ShowSeventeenHandCard(win_info.user_cards)
                            else
                                player:ShowHandCard(win_info.user_cards)
                            end
                            if lastPlayer ~= nil then
                                player.huCard = lastPlayer:GetLastOutCard()
                            else
                                logError("huCard is nil and lastPlayer is nil")
                            end
                        end
                    else
                        
                        --手已经摊开了
                        if game_end_data.end_type == EMjGameEndType.ZiMo or
                           game_end_data.end_type == EMjGameEndType.BaXianGuoHaiEnd or 
                           game_end_data.end_type == EMjGameEndType.BaXianGuoHaiAndZiMoEnd or 
                           game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd 
                        then
                            player.huCard = player:MoveCardToLast(win_info.user_cards[#win_info.user_cards])
                            player:KeepLastDrawCardSpace()

                        elseif game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd then
                            --七抢一吃糊结束
                            player.huCard = player:MoveCardToLast(win_info.user_cards[#win_info.user_cards])
                            player:KeepLastDrawCardSpace()
                        elseif game_end_data.end_type == EMjGameEndType.AK2PGuessSuccess then
                            -- AK二人麻将玩法的猜牌成功结算单独处理
                        else
                            if lastPlayer ~= nil then
                                player.huCard = lastPlayer:GetLastOutCard()
                            else
                                logError("huCard 2 is nil and lastPlayer is nil")
                            end
                        end
                    end
                end
            end
        end
        
        local zhong_liu_info = game_end_data.zhong_liu_info
        if game_end_data.end_type == EMjGameEndType.JiuZhongJiuPai then
            --isActionEnd
            for _, user_info in ipairs(zhong_liu_info) do
                local playerData = self:GetPlayerData(user_info.user_id)
                if playerData ~= nil then
                    local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                    player.isActionEnd = true
                    --player:ShowHandCard(user_info.user_cards)
                    --把最后一张牌放到到最后
                    player:ShowHandCardWithLastCard(user_info.user_cards, user_info.user_cards[#user_info.user_cards])
                    player:KeepLastDrawCardSpace()
                end
            end
        end
        
        if game_end_data.end_type == EMjGameEndType.SanJiaHuLe then
            for _, user_info in ipairs(zhong_liu_info) do
                local playerData = self:GetPlayerData(user_info.user_id)
                if playerData ~= nil then
                    local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                    player.lastAction = EMjActionType.ActionChiHu
                    player:ShowHandCard(user_info.user_cards)
                end
            end
        end
        
        self:OnCMDGameEnd(data.game_end_data)
    else
        --检查是否有立直
        if self.room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then

            local is_xuan_gao_ting = false
            local aim_player = nil
            for _, player in ipairs(self.gameTable.playerChairList) do
                local player_data = self:GetPlayerDataByChairID(player:GetChairID())
                if player:GetIsXuanGaoTing() and action_info.latest_xuan_gao_ting == player_data.user.user_id  then
                    is_xuan_gao_ting = true
                    aim_player = player
                    break
                end
            end
    
            local player_data = self:GetPlayerData(self.look_user_id)
            local sound_name = EnumDefine.SoundName.BGGame
            local options = self.room_data.options
            local game_play = options.game_play
            local isPlayRankBgm = true
        
           --[[ if player_data.user.game_music_id then
                sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM,player_data.user.game_music_id)
            end]]
            
            if is_xuan_gao_ting then
                sound_name = EnumDefine.SoundName.BGGameLiZhi
                if aim_player ~= nil then
                   player_data = self:GetPlayerDataByChairID(aim_player:GetChairID())
                   if player_data and player_data.user.riichi_music_id  then
                      sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.LZBGM,player_data.user.riichi_music_id)
                   end
                end
                isPlayRankBgm = false
            end
            if isPlayRankBgm then
                GameHelper.PlayDefaultRankBGM()
            else
                if not SoundManager.IsPlayBgMusic(sound_name) then
                    SoundManager.PlayBgMusic(sound_name)
                end
            end
        else
            local is_li_zhi = false
            local aim_player = nil
            for _, player in ipairs(self.gameTable.playerChairList) do
                local player_data = self:GetPlayerDataByChairID(player:GetChairID())
                if player:GetIsLiZhi() and action_info.latest_li_zhi == player_data.user.user_id  then
                    is_li_zhi = true
                    aim_player = player
                    break
                end
            end
    
            local player_data = self:GetPlayerData(self.look_user_id)
            local sound_name = EnumDefine.SoundName.BGGame
            local options = self.room_data.options
            local game_play = options.game_play
            local isPlayRankBgm = true
            
            if is_li_zhi then
                sound_name = EnumDefine.SoundName.BGGameLiZhi
                if aim_player ~= nil then
                   player_data = self:GetPlayerDataByChairID(aim_player:GetChairID())
                   if player_data and player_data.user.riichi_music_id  then
                      sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.LZBGM,player_data.user.riichi_music_id)
                   end
                end
                isPlayRankBgm = false
            end

            if isPlayRankBgm then
                GameHelper.PlayDefaultRankBGM()
            else
                if not SoundManager.IsPlayBgMusic(sound_name) then
                    SoundManager.PlayBgMusic(sound_name)
                end
            end
        end
    end
    --房间结束
    if not FunctionUtil.IsLuaNil(data.room_end_data) then
        self:OnCMDRoomEnd(data.room_end_data)
    end

    local leftCardNum = GameParam.MTCount - draw_card_num - GameParam.WangPaiIdx

    if self.room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
        leftCardNum = GameParam.MTCount - draw_card_num
    elseif self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
        local playCnt = GameParam.MTSeventeenPlayCount
        local player_count = data.options.player_count
        leftCardNum = playCnt * player_count - draw_card_num
    elseif self.room_data.options.game_mode == EnumDefine.GameModeType.Bleed then
        leftCardNum = GameParam.MTCount + 4 - draw_card_num - GameParam.WangPaiIdx
    end

    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        leftCardNum = data.hand_status.left_pai_shan
        self.gameTable:SetPurgatoryWallLeft(leftCardNum)
        -- 重连点数使用当前快照，避免通用立直恢复表现再次扣除立直棒。
        for _, player in ipairs(data.players) do
            self.gameTable:UpdateScore(player.position_at + 1, player.hand_chips)
        end
        self:GetLookPlayer():RefreshPurgatoryCards()
    end
    self.gameTable.leftCardNum = leftCardNum
    self.gameTable:UpdateLeftCardNum()
    --缓存消息
    dealCardComp:ExeCacheMsg()

    --更新狀態
    Event.Brocast(InternalEvt.on_online_state, self.online_state_data)
    Event.Brocast(InternalEvt.on_update_shao_ji)
    Event.Brocast(InternalEvt.big_hu_special_display)


    --友人房投票
    self:ProcessVote(data)
    --是否暂停中
    if data.hand_status ~= nil and data.hand_status.is_pause then
        self:ProcessPause(data.hand_status.is_pause)
    else
        if self.is_pause then
            self:ProcessPause(false)
        end
    end


    --模切提示
    if self.normalGameModel:GetMoQieTips() == 1 then
        self.gameTable:UpdateMoQieTips(true)
    else
        self.gameTable:UpdateMoQieTips(false)
    end
    self.gameTable:UpdateGameEndInfo(data);
end

function M:InitGameData(data,game_end_data)
    self.select_card = nil
    UIHelper.HideView(UIViewDef.GameResultLiuJu)
    UIHelper.HideView(UIViewDef.GameResultSingle)
	UIHelper.HideView(UIViewDef.BleedResultSingle)
	UIHelper.HideView(UIViewDef.KJGameTableResult)
    UIHelper.HideView(UIViewDef.YiMan)
    UIHelper.HideView(UIViewDef.GameResultScore)
    UIHelper.HideView(UIViewDef.GameResultDirectiveEffect)

    -- 首次刷新剩余牌山前提供权威初始值，正常开局与重连均走此入口。
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        ---@type number
        self.gameTable.purgatoryInitialLeft = data.purgatory_room_info.left_pai_shan
    end

    --游戏开始通知UI清理之前的信息
    Event.Brocast(InternalEvt.on_game_start, data)
    local operComp = self:GetComponent(EGameCmptType.Oper)
    operComp:Reset()
    local actionTipsCom = self:GetComponent(EGameCmptType.ActionTips)
    actionTipsCom:Reset()

    --开局重置
    --非常奇葩的设计!!!
    local options = self.room_data.options
    local game_play = options.game_play
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local set_config = normalGameModel:GetTableCatchHuSet()
    local cur_set_hu_id = ""
    local room_id = normalGameModel:GetRoomID()
    if room_id and data.chang_ci and data.quan_feng and data.ben_chang_num then
        cur_set_hu_id = string.format("%s_%s_%s_%s",room_id,data.chang_ci,data.quan_feng,data.ben_chang_num)
    end

    --初始化
    local auto_hu_flag = false
    if set_config.id == cur_set_hu_id or set_config.id == nil then
        --同一场设置
        if set_config.flag == false then
            auto_hu_flag = false
        elseif set_config.flag == true then
            auto_hu_flag = true
        end
        if set_config.id == nil then
            --初始化
            normalGameModel:SetTableCatchHuSet(cur_set_hu_id,false)
        end
    else
        --表示是新一场了
        if GameParam.AutoHuNextGameType == EMjAutoHuNextGameType.DefaultClose then
            auto_hu_flag = false
        elseif GameParam.AutoHuNextGameType == EMjAutoHuNextGameType.OpenNextGameAll then
            auto_hu_flag = true
        elseif GameParam.AutoHuNextGameType == EMjAutoHuNextGameType.OpenNextGameExceptOneModel then
            --判断是不是一局战玩法
            if game_play == EnumDefine.GamePlayType.OneRoundFight or game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
                auto_hu_flag = false
            else
                auto_hu_flag = true
            end
        end
    end
    local defalut_set = {[EMjOperateType.Hu] = auto_hu_flag}
    --奇葩2
    --这里如果是二麻的话，需要判断有没有开启自动理牌设置,且2麻没有自动胡牌
    if self.isQingYiSeTrial then
        defalut_set[EMjOperateType.Li] = options.is_auto_li
        defalut_set[EMjOperateType.Hu] = false
        auto_hu_flag = false
    end

    if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
        defalut_set[EMjOperateType.Li] = true
        defalut_set[EMjOperateType.Hu] = true
        auto_hu_flag = true
    end

    normalGameModel:ResetOperateSet(defalut_set)
    normalGameModel:ReqSendHuAuto(auto_hu_flag)

    self.startData = data
    self.banker = data.dealer_pos + 1
    --通过场次推到出首局庄家位置
    -- local first_banker = 5 - data.chang_ci + self.banker
    -- if first_banker > 4 then
    --     first_banker = first_banker - 4
    -- end
    -- self:InitFirstBanker(first_banker)
    self.gameTable:Reset(self.look_chair_id)
    self.is_select_action = false
    self.is_auto_out_card = false

    self.gameTable:SetLocalChairId(self.look_chair_id)
    
    self.gameTable:SetLookChairId(self.look_chair_id)

    -- Reset 会释放并重建 Player，牌组必须赋给重建后的本人，才能保持禁出限制。
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self:GetLookPlayer():SetPurgatoryDeck(data.purgatory_deck_cards)
    end

    --当前坐东方 dong_pos

    log("the game start data is %s",TableUtil.ToString(data))

    self.gameTable:UpdateBanker(data.dealer_pos + 1, self.look_chair_id,data.dong_pos)
    self.gameTable:HideLightTips()
    self.gameTable:UpdateGameInfo(data)

    for _, user_info in ipairs(data.user_info_list) do
        local player = normalGameModel:GetPlayerData(user_info.user_id)
        if  player ~= nil then
            if FunctionUtil.IsLuaNil(game_end_data) then
                self.gameTable:UpdateScore(player.position_at + 1, user_info.hand_points,player.init_points)
                self.gameTable:UpdateDirectiveState(player.position_at + 1,user_info.command_game_info)
            else
                local profit_info = self:GetPlayerGameEndData(game_end_data,user_info.user_id)
                if profit_info then--结算时 断线重连
                    self.gameTable:UpdateScore(player.position_at + 1, profit_info.user_point-profit_info.point_profit);--还原结算前的值
                else
                    self.gameTable:UpdateScore(player.position_at + 1, user_info.hand_points)
                end
                self.gameTable:UpdateDirectiveState(player.position_at + 1,user_info.command_game_info)
            end
        else
            logError("player is nil user_id:%s, enter_game_dta:%s", user_info.user_id, TableUtil.ToString(normalGameModel:GetEnterRoomData()))
        end
    end
end

function M:GetPlayerGameEndData(game_end_data,user_id)
    for _, profit_info in ipairs(game_end_data.user_profit) do
        if profit_info.user_id == user_id then
            return profit_info;
        end
    end
end

function M:OnSeventeenChooseStart(data)
    if UIHelper.IsViewShow(UIViewDef.SeventeenSelectCard) then
        UIHelper.HideView(UIViewDef.SeventeenSelectCard)
    end
    UIHelper.ShowView(UIViewDef.SeventeenSelectCard, false)
end

function M:OnSeventeenChooseEnd(data, disable_anim)
    local dealCardComp = self:GetComponent(EGameCmptType.DealCard)
    local startData = self.normalGameModel:GetGameStartData()
    startData.hand_cards = data.out_card_pool

    local localPlayer = self.gameTable:GetLookPlayer()
    local chair_id = localPlayer.chair_id
    self.gameTable.handCards = {[chair_id] = data.out_card_pool}
    self.gameTable.seventeenHandCards = {[chair_id] = data.hand_cards}
    dealCardComp:StartDealCardSeventeen(disable_anim or self.room_data.options.is_not_show_hand)

    local ting_info = data.ting_info
    local lookPlayer = self.gameTable:GetLookPlayer()
    if not FunctionUtil.IsLuaNil(ting_info) and #ting_info > 0 then
        GameHelper.SortTableCards(ting_info, "ting_card")
        lookPlayer:SetTingList(ting_info)
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = ting_info})
    else
        lookPlayer:SetTingList(nil)
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
    end
end

function M:OnCmdSeventeenGameRankAward(data)
    if self.activity_awards == nil then
        self.activity_awards = {}
    end
    local awards = {
        itemList = data.awards
    }
    self.activity_awards[0] = awards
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
    local room_data = self:GetEnterRoomData()
    local dealCardComp = self:GetComponent(EGameCmptType.DealCard)
    dealCardComp:StartDice(data, disable_anim or self.room_data.options.is_not_show_hand,nil,true,room_data)
    self.is_deal_end = false
    -- local operComp = self:GetComponent(EGameCmptType.Oper)
    -- operComp:OnGameStart()
    -- local actionTipsComp = self:GetComponent(EGameCmptType.ActionTips)
    -- actionTipsComp:OnGameStart()
    local showActionComp = self:GetComponent(EGameCmptType.ShowAction)
    showActionComp:DisableAnim(disable_anim)
    for _, player in ipairs(self.gameTable.playerChairList) do
        player:SetSortAnim(not disable_anim)
    end

    --初始化指令牌
    local command_game_info = GameHelper.GetCommandGameInfo(data)
    if command_game_info and command_game_info.hand_cards then
        local look_player = self:GetLookPlayer()
        local replenish_num = 0
        if look_player then
            replenish_num = command_game_info.supply_cards_num or 0
            look_player:SetPlayerDirectives(command_game_info.hand_cards,replenish_num)
        end
    end

    if self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        self:SetAK2PGameCount(data.game_count)
        self:SetAK2PStage(EnumDefine.AK2PGameStage.A)
    end

    --初始化向听数
    if not FunctionUtil.IsLuaNil(data.diff_ting) then
        if data.diff_ting > 0 then
            local look_player = self:GetLookPlayer()
            if look_player then
                look_player:SetXiangTingNum(data.diff_ting)
            end
        end
    end
    self:OnGameStartBefore();
end


function M:StartGame()
    local data = self.startData
    self.isGameStart = true
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):OnStartGame()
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

function M:OnDealEnd(is_reconnect,waitting)
    self.is_deal_end = true
    self.gameTable:OnDealEnd(self.startData)
    self:PlayDefaultBGM(is_reconnect)
    Event.Brocast(InternalEvt.on_deal_end, self.gameTable:GetLookPlayer().privateList)
    if not is_reconnect and (not waitting) then
        GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqActionPrepare()
    end
    --  if self.look_chair_id == self.banker then
    --      Event.Brocast(InternalEvt.start_check_action, ECheckActionPhase.DealCard, self.banker)
    --  end
end

function M:OnDirectivePrepare()

    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqActionPrepare()
end
function M:UpdateCurrentAction(data)
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    if self.gameTable.look_chair_id == self.look_chair_id then
        --Event.Brocast(InternalEvt.start_check_action, ECheckActionPhase.DrawCard, self.look_chair_id, data.in_card)
    end

    --这里修改听牌数据(虚假的)
    if self.isQingYiSeTrial then
        --判断听什么种类的牌
        local vr_ting_card = {}
        local vr_start_idx = 1
        if self.ver_card_type == EnumDefine.TwoPlayerCardType.WanZi then
            vr_start_idx = 33
        elseif self.ver_card_type == EnumDefine.TwoPlayerCardType.TiaoZi then
            vr_start_idx = 17
        end

        for i = 0,8 do
            local ting_card = vr_start_idx + i
            local info = {discard_card = ting_card, ting_list = {
                [1] = {
                    is_yi_man = false,
                    left_num = 1,
                    ting_card = ting_card,
                    fang_info = {},
                    is_wu_yi = false,
                    is_zhen_ting = false,
                    min_fan_num = 13,
                },
            }}
            table.insert(vr_ting_card,info)
        end
        data.in_ting_info = vr_ting_card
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
    if (not lookPlayer:GetIsLiZhi()) and (not lookPlayer:GetIsXuanGaoTing()) and (not lookPlayer:GetHasHu()) then
        lookPlayer:UpdateInTingInfo(data.in_ting_info)
    end
    local options = self.room_data.options
    local game_play = options.game_play

    
    Event.Brocast(InternalEvt.recv_current_action_tips, data)
    --数据传递给OperCompoenent
    Event.Brocast(InternalEvt.update_ting_info, data)
end

function M:OnCMDSendCurrentAction(data)
    --in_card:玩家摸得牌，0是本次没有摸牌。对应开始庄家有14张牌,或者是吃碰杠操作后的提示
    local is_draw_card = false

    if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
        self.gameTable:SeventeenNextPlayer(self.look_chair_id)
    else
        if data.in_card == 0 or data.in_card == nil then
            --庄家开始后的提示，不是摸牌
        else
            is_draw_card = true
            self.gameTable:Draw(self.look_chair_id, data.in_card, data.is_gang_incard)
        end
    end

    --fix any net error
    if self.room_data.options.game_mode == EnumDefine.GameModeType.Bleed then
        self.gameTable:SetIsWaitExchangeCard(false)
        self.gameTable:SetBleedExchangeCard(false)
    end


   self:UpdateCurrentAction(data)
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
        if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            self.gameTable:SeventeenNextPlayer(curPlayer.position_at + 1)
        else
            self.gameTable:Draw(curPlayer.position_at + 1, flag, data.is_gang_incard)
        end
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
function M:OnGameActionBrc(data)
    --30 
    if not self.isGameStart then
        logWarn("OnGameActionBrc game not start..")
        return
    end
    local action_info = data.action_info
    local action_len = #action_info
    if action_len <= 0 then
        logError("OnGameActionBrc action_info <= 0 %s", TableUtil.ToString(data))
        return
    end
    --有可能是超时服务器自动出牌，需要隐藏UI
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    Event.Brocast(InternalEvt.on_youyou_out_card_info,false)
    Event.Brocast(InternalEvt.on_youyou_hand_draw_card_opt,false)

    if action_len == 1 then
        local action_data = action_info[1]
        local is_out_last_card = self:IsLastOutCard(action_data)
        local is_last_pullnorth,last_draw_card = self:IsLastPullNorth(action_data)
        self:DoAction(action_data)
        if is_out_last_card then
            local lastOutCard = self.gameTable.lastOutCard
            lastOutCard:SetIsMoQie(true)
            if self.normalGameModel:GetMoQieTips() == 1 then
                lastOutCard:ShowMoQieTips(true)
            end
        end

        --拔北模切
        if is_last_pullnorth and last_draw_card then
            last_draw_card:SetIsMoQie(true)
            if self.normalGameModel:GetMoQieTips() == 1 then
                last_draw_card:ShowMoQieTips(true)
            end
        end
        
        if action_data.action ~= EMjActionType.ActionChiHu and action_data.action ~= EMjActionType.ActionZiMo then
            Event.Brocast(InternalEvt.on_update_auto_switch)
        end
    else
        for _, action_data in ipairs(action_info) do
            if action_data.action ~= EMjActionType.ActionChiHu then
                logError("OnGameActionBrc action error? data %s", TableUtil.ToString(data))
            end
            self:DoAction(action_data)
        end
        Event.Brocast(InternalEvt.show_oper_cd_time, false)
    end
end

--[[同步出牌后的操作]]
function M:OnCMDSendOtherAction(data)
    Event.Brocast(InternalEvt.show_oper_cd_time, true, data.oper_fixed_time, data.oper_var_time)
    --这里需要放后面，tips里面可能有自动点击pass的鸣操作，需要隐藏cd
    --这里的数据
    Event.Brocast(InternalEvt.recv_other_action_tips, data)
end

function M:OnCMDGangBaoBrc(data)
    self.super.OnCMDGangBaoBrc(self, data)
    Event.Brocast(InternalEvt.on_update_auto_switch)
end

function M:OnCMDLiZhiBrc(data)
    local playerData = self:GetPlayerData(data.user_id)
    if playerData == nil then
        logError("OnCMDLiZhiBrc playerData is nil data %s", TableUtil.ToString(data))
        return
    end
    local cur_chair_id = playerData.position_at + 1

     -- 十七步立直不支付点数
     if self.room_data.options.game_mode ~= EnumDefine.GameModeType.Seventeen then
        for _, user_info in ipairs(self.startData.user_info_list) do
            if user_info.user_id == data.user_id then
                user_info.hand_points = user_info.hand_points - GameParam.LiZhiScore
                self.gameTable:UpdateScore(cur_chair_id, user_info.hand_points)
                break
            end
        end
    end

    local player = self.gameTable:GetPlayer(cur_chair_id)
    if player then
       player:SetIsRealLiZhi(true)
    end  
   
    self.gameTable:OnLiZhiBrc(cur_chair_id, data)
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
    
    log("收到听牌提示  %s",TableUtil.ToString(data))
    --更新显示
    --进行排序
    GameHelper.SortTableCards(data.ting_info, "ting_card")
    local lookPlayer = self.gameTable:GetLookPlayer()
    lookPlayer:UpdateAfterLizhiTingInfo(data)
end

function M:OnCMDGameEnd(data)
    self.is_game_start = false
    GameHelper.StopRankBGMTimer()
    SoundManager.StopBgMusic()

    --显示单局结算界面
    --四家立值，手牌信息
    if data.end_type == EMjGameEndType.SanJiaLiZhi or data.end_type == EMjGameEndType.SiJiaLiZhi and data.zhong_liu_info ~= nil then
        for _, user_info in ipairs(data.zhong_liu_info) do
            local playerData = self:GetPlayerData(user_info.user_id)
            if playerData ~= nil then
                local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                player:ShowHandCard(user_info.user_cards)
            end
        end
    end
    --填充信息
    self:DoGameEnd(data)
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    data.gang_bao_cards = normalGameModel:GetGangBaoPaiData()
    self:OnGameEndBefore();
    Event.Brocast(InternalEvt.show_game_end, data)
    Event.Brocast(InternalEvt.show_oper_cd_time, false)
end

function M:OnCMDRoomEnd(data)
    data.look_chair_id = self.look_chair_id
    self.room_end_data = data

    --这里要缓存数据(记录最后一次段位战结算数据)
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Rank or self.room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank then
        --自己获得第一位
        local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
        local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
        local rank_info_list = {}
        local self_win = false
        for k,v in pairs(self.room_end_data.user_data or {}) do
            local player_data = self:GetPlayerData(v.user_id)
            local item = {
                nickname       = player_data.user.nickname,
                userID         = player_data.user.user_id,
                roleID         = player_data.user.role_id,
                skinID         = player_data.user.skin_id,
                model          = player_data.user.model,
                profileFrameId = player_data.user.profile_frame_id,
                score          = v.point_num,
            }
            if k == 1 and v.user_id == my_user_id then
                self_win = true
            end
            table.insert(rank_info_list,item)
        end
        if self_win then
            lobbyModel:SetCacheMatchRankData(rank_info_list)
        else
            lobbyModel:SetCacheMatchRankData(nil)
        end
    end

    self:OnRoomEndBefore();
    Event.Brocast(InternalEvt.show_room_end, data)
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:ClearRankBGM()
end

function M:OnOfficeRoomOver(data)
    self.office_game_end = data
    Event.Brocast(InternalEvt.on_office_match_end, data)
end

function M:OnGrandPrixRoomOver( data )
    self.grandprix_game_end = data
    Event.Brocast(InternalEvt.on_grandprix_match_end, data)
end

function M:OnUserSalvage(data)
    self.user_salvage_data = data
    Event.Brocast(InternalEvt.on_user_salvage, data)
end

function M:OnCMDStageUpgrade(data)
    self.stage_upgrade_data = data
    Event.Brocast(InternalEvt.on_stage_upgrade)
end

function M:OnCMDLeisureStageUpgrade(data)
    self.leisure_stage_upgrade_data = data
    Event.Brocast(InternalEvt.on_leisure_stage_upgrade)
end

function M:OnCMDStageEndAward(data)
    self.stage_end_award_data = data
    Event.Brocast(InternalEvt.on_stage_upgrade)
end

function M:OnCMDStageActivityAward(data)
    self.stage_activity_award_data = data
    Event.Brocast(InternalEvt.on_stage_upgrade)
end

function M:OnCMDKeyHalloweenActivityAward(data)
    self.stage_activity_award_data = data
    Event.Brocast(InternalEvt.on_stage_upgrade)
end

function M:OnCMDActivityAward(data)
    --本地存在这个活动
    if self.activity_awards == nil then
        self.activity_awards = {}
    end
    self.activity_awards[data.activityType] = data
    Event.Brocast(InternalEvt.on_stage_upgrade)   
end

function M:OnCmdCommandGameRankAward(data)
    --休闲场-指令战 玩法奖励
    if self.activity_awards == nil then
        self.activity_awards = {}
    end
    local awards = {
        itemList = data.awards
    }
    self.activity_awards[0] = awards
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

--挂机通知
function M:cmd_auto_discard_tips()
    local conentStr = i18NStr.reputation_text_012
    local isRank = false
    if CommonHelper.IsInGameScene() then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game ~= nil then
            local enter_room_data = game:GetEnterRoomData()
            isRank = enter_room_data and (enter_room_data.options.game_play == EnumDefine.GamePlayType.Rank or enter_room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank )
            if isRank then
                UIHelper.ShowView(UIViewDef.CreditSystemHangUpSmall, conentStr)
                return
            end
        end
    end
end

--挂机通知
function M:OnCMDTableHosting()
    self.is_table_hosting = true
    local conentStr = i18NStr.reputation_text_003..'\n\n'..i18NStr.reputation_text_002
    local newConentStr = '\n\n'..i18NStr.reputation_tips_common
    local isRank = false
    if CommonHelper.IsInGameScene() then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game ~= nil then
            local enter_room_data = game:GetEnterRoomData()
            isRank = enter_room_data and (enter_room_data.options.game_play == EnumDefine.GamePlayType.Rank or enter_room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank)
            if isRank then
                UIHelper.ShowView(UIViewDef.CreditSystemHangUpSmall, conentStr)
                return
            elseif enter_room_data and enter_room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
                newConentStr = '\n\n\n'..i18NStr.act_ak_2p_hangup
            end
        end
    end
    --显示托管界面
    UIHelper.ShowView(UIViewDef.CreditSystemHangUpSmall, newConentStr)
end

--弃赛通知
function M:OnCMDUserQuit()
    local conentStr = '\n\n'..i18NStr.reputation_tips_common
    local isRank = false
    if CommonHelper.IsInGameScene() then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game ~= nil then
            local enter_room_data = game:GetEnterRoomData()
            isRank = enter_room_data and (enter_room_data.options.game_play == EnumDefine.GamePlayType.Rank or enter_room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank)
            if isRank then
                conentStr= i18NStr.reputation_text_001..'\n\n'..i18NStr.reputation_text_002
            end
        end
    end
    UIHelper.ShowView(UIViewDef.CreditSystemHangUpSmall, conentStr)
end

function M:OnCMDShowTermination(data)
    local player_data = self:GetPlayerData(data.LaunchUserID)
    data.nickname = player_data.user.nickname
    data.roleID = player_data.user.role_id
    data.userID = player_data.user.user_id
    data.player_count = self.room_data.options.player_count
    UIHelper.ShowView(UIViewDef.Vote, data)
end

function M:OnCMDTerminationResult(data)

    if self.room_data.options.game_play == EnumDefine.GamePlayType.MahjongStudy then
        return
    end
    UIHelper.ShowView(UIViewDef.VoteProgress, data)
end

function M:OnCMDTowardEnd(data)
    Event.Brocast(InternalEvt.on_show_tips_game_end, data)
end

function M:OnCMDRoomPause(data)
    self:ProcessPause(data.IsPause)
end

function M:OnSparkleShanYaoValueChange(data)
    print("OnSparkleShanYaoValueChange ",data.addValue);
    data.pop_ui_type = "RoleFeedShinning"
    data.value_type_str = i18NStr.SHINING_LADDER_RadiancePoint
    self.specialRewards = data;
end

function M:OnDazzlingValueChange(data)
    print("OnDazzlingValueChange ",data.addValue);
    data.pop_ui_type = "RoleFeedResplendent"
    data.value_type_str = i18NStr.DAZZLING_DREAMS_point
    self.specialRewards = data;
end

function M:OnCmdGameAbnormalNoActivityAward(data)
    local has = false
    for _,v in pairs(EnumDefine.ActivityType or {}) do
        if v == data.activityType then
            has = true
            break
        end
    end
    if has then
        self.abnormal_noaward = data
    end
end

--场地卡确认完成
function M:OnCmdCommandGameConfirmDone(data)
    UIHelper.HideView(UIViewDef.DirectiveReady)
    local enter_room_data = self.normalGameModel:GetEnterRoomData()
    local start_data = self.normalGameModel:GetGameStartData()
    local command_game_info = GameHelper.GetCommandGameInfo(start_data)

    --手牌准备
    if enter_room_data and command_game_info then
        if command_game_info and command_game_info.can_change_cards then
            local lookPlayer = self.gameTable:GetLookPlayer()
            if lookPlayer then
                lookPlayer:SetReadyHandDirectiveCard(false)
            end
            --准备
            UIHelper.ShowView(UIViewDef.DirectiveStart,enter_room_data,start_data,self.look_chair_id)
            return
        end

        --补牌
        if command_game_info.hand_cards then
            local hand_cards = command_game_info.hand_cards
            local hand_num = #hand_cards
            local replenish_data = {}
            for k,data2 in pairs(start_data.user_info_list or {}) do
                local user_game_info = GameHelper.GetCommandGameInfo(data2)
                if user_game_info and user_game_info.supply_cards_num > 0 then
                    local add_num = user_game_info.supply_cards_num
                    for i = 1,add_num do
                        local item = {user_id = data2.user_id,card_data = hand_cards[hand_num - add_num + i]}
                        table.insert(replenish_data,item)
                    end
                end
            end

            if #replenish_data > 0 then
                UIHelper.ShowView(UIViewDef.DirectiveReplenish,enter_room_data,start_data,self.look_chair_id,replenish_data)
                return
            end
        end
    end
    self:OnDirectivePrepare()
end

--换卡完成
function M:OnCmdCommandGameChangeCardsDone(data)

end

function M:OnRspCommandGameChangeCards(flag,data)
    --刷新卡组
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer then
        lookPlayer:ReplaceDirective(data.NewCards)
    end
end

--手牌动画播完
function M:OnDirectiveStartCardAnimationDone()
    self:OnDirectivePrepare()
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer then
        lookPlayer:SetReadyHandDirectiveCard(true)
    end 
end

--补牌动画播完
function M:OnDirectiveReplenishAnimationDone()
    self:OnDirectivePrepare()
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer then
        lookPlayer:SetReadyHandDirectiveCard(true)
    end 
end

--补的牌飞向玩家完成
function M:OnFlyReplenishToPlayerDone(chair_id,data)
    self.gameTable:ReplenishDirectiveCard(chair_id,data)
end

--出指令牌
function M:OnCmdCommandGameUseCard(data)
    local user_id = data.user_id
    local curPlayer = self:GetPlayerData(user_id)
    if curPlayer == nil then
        return
    end
    local chair_id = curPlayer.position_at + 1
    local atk_chair_id = nil
    if data.to_user_id ~= 0 then
        local atkPlayer = self:GetPlayerData(data.to_user_id)
        atk_chair_id = atkPlayer.position_at + 1
    end
    self.gameTable:ActionDirective(chair_id,atk_chair_id,data)
end

function M:OnCmdeOpeningBuHua(data)
    local in_cards = data.in_cards
    local user_id = data.user_id
    local hu_cards = data.cards
    
    local curPlayer = self:GetPlayerData(user_id)
    if curPlayer == nil then
        return
    end
    
    local player = self.gameTable:GetPlayer(curPlayer.position_at + 1)
    if player == nil then
        return
    end
    
    player:ActionBuHua(hu_cards,data.move_cards_pos)
    --补玩花之后，重新摸牌
    if type(in_cards) ~= "userdata" and in_cards and #in_cards > 0 then
        for k,flag in pairs(data.in_cards or {}) do
            self.gameTable:BuHuaDraw(curPlayer.position_at + 1, flag, true,true)
        end
    else
        --非玩家本身
        for k,flag in pairs(hu_cards or {}) do
            self.gameTable:BuHuaDraw(curPlayer.position_at + 1, 0, true,true)
        end
    end    
end

--宣告听确定
function M:OnCmdXuanGaoTing(data)
    local user_id = data.user_id
    local curPlayer = self:GetPlayerData(user_id)
    if curPlayer == nil then
        return
    end
    self.gameTable:XuanGaoTing(curPlayer.position_at + 1, true)
end

function M:OnCmdAKXuanGaoTing(data)
    self:AKXuanGaoTing(data.user_id)
end

function M:SetAK2PStage(stage)
    self.aK2PStage = stage
    Event.Brocast(InternalEvt.on_update_ak2p_round_info, self.aK2PGameCount, stage)
end

function M:SetAK2PGameCount(gameCount)
    self.aK2PGameCount = gameCount
end

function M:RefreshAK2PRoundInfo()
    Event.Brocast(InternalEvt.on_update_ak2p_round_info, self.aK2PGameCount, self.aK2PStage)
end


function M:UpdateAKXuanGaoTingPrivate(position_at)
    local look_chair_id = self.gameTable:GetLookChairID()
    for _, player in ipairs(self.room_data.players) do
        if player.position_at ~= position_at then
            local chair_id = player.position_at + 1
            local player = self.gameTable:GetPlayer(chair_id)
            player:MoveToPrivateNode()
            player:SetPrivateDisable(chair_id == look_chair_id)
            if chair_id == look_chair_id then
                Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
                player:UpdateZhenTing(EMjZhenTingType.None)
            end
        end
    end
end

function M:OnCmdUserGuoShui(data)
    local lookPlayer = self.gameTable:GetLookPlayer()
    lookPlayer:UpdateGuoShui(true)
end

function M:OnDirectiveCheckCard(card_data)
    if card_data then
        UIHelper.ShowView(UIViewDef.DirectiveCardInfo,card_data)
    end
end

function M:OnDirectiveCancelCheckCard(card_data)

end

function M:OnCMDUserShow(data)
    local lookPlayer = self.gameTable:GetLookPlayer()
    lookPlayer:SetIsShowAutoGang(data.IsShowAutoGang)
    Event.Brocast(InternalEvt.on_update_user_show, data, lookPlayer:GetChairID())
end

function M:OnUpdateOperateSet(t)
    --is_game_start 在游戏结束后会设置false(避免在播放推牌过程中出现理牌动画打乱顺序)
    if t == EMjOperateType.Li and self.isGameStart and self.is_deal_end then
        local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
        local localPlayer = self.gameTable:GetLocalPlayer()
        if localPlayer ~= nil then
            --如果有刚摸上来的牌，则不排序
            localPlayer:SetSortCard(operateSet[t])
        end
    end
end

function M:OnUpdateMoQieTips(t)
    if self.isGameStart then
        GameParam.MoQieColorTypeUse = GameParam.MoQieColorType
        self.gameTable:UpdateMoQieTips(t == 1)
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
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    return normalGameModel:GetEnterRoomData()
end

function M:GetGameStartData()
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    return normalGameModel:GetGameStartData()
end

function M:IsGameStart()
    return self.isGameStart
end

function M:HandleOfficeEnd()
    if self.office_game_end == nil then
        return
    end
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.TournamentResult, self.office_game_end)
    return true
end

function M:HandleGrandPrixEnd()
    if self.grandprix_game_end == nil then
        return
    end
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.TournamentGrandPrixResult, self.grandprix_game_end)
    return true
end

function M:HandleUserSalvage()
    if self.user_salvage_data == nil then
        return
    end
    CommonHelper.ShowMessageBoxBtn1(string.format(i18NStr.USER_SALVEGE_TIPS, self.user_salvage_data.salvageMoney))
    self.user_salvage_data = nil
end

function M:HandleReward()

    if self.stage_end_award_data == nil and self.stage_activity_award_data == nil and self.activity_awards == nil and self.specialRewards == nil then
        return
    end
    local activity_awards = self.activity_awards or {}
    local stage_end_award_data = self.stage_end_award_data
    local stage_activity_award_data = self.stage_activity_award_data

    if self.stage_end_award_data ~= nil then
        CommonHelper.ShowReward(stage_end_award_data.itemList, function()
            if stage_activity_award_data ~= nil then
                CommonHelper.ShowReward(stage_activity_award_data.itemList,function()
                    self:PopActRewardsOneByOne()
                end)
            end
        end)
    elseif stage_activity_award_data ~= nil then
        CommonHelper.ShowReward(stage_activity_award_data.itemList,function()
            self:PopActRewardsOneByOne()
        end)
    elseif activity_awards ~= nil then
        self:PopActRewardsOneByOne()
    elseif self.specialRewards ~= nil then
        self:PopSpecialRewards();
    end
    self.stage_activity_award_data = nil
    self.stage_end_award_data = nil
end

function M:PopSpecialRewards()
    if self.specialRewards ~= nil then
        print("PopSpecialRewards : "..tostring(self.specialRewards.pop_ui_type).."_"..tostring(self.specialRewards.addValue));
        self.effect_id = GameModules.EffectMgr:PlayEffect(EResType.UI, self.specialRewards.pop_ui_type, EffectType.TOP,Vector3(0,0,0),2);
        local effect = GameModules.EffectMgr:GetEffectTrans(self.effect_id)
        if effect ~= nil then
            local binder = CommonHelper.GetUIElemBinder(effect.gameObject)

            binder.valueType.text = self.specialRewards.value_type_str
            binder.value.text = " +"..self.specialRewards.addValue

            if binder.bg then
                csharp.Util.ForceRebuildLayoutImmediate(binder.bg)
            end
        end
        self.specialRewards = nil;
    end
end


function M:PopActRewardsOneByOne()
    local activity_awards = self.activity_awards or {}
    local aim_item = nil
    for k,v in pairs(activity_awards or {}) do
        if v and v.clear == nil then
            aim_item = v
            v.clear = true
            break
        end
    end

    if aim_item then
        CommonHelper.ShowReward(aim_item.itemList,function()
            self:PopActRewardsOneByOne()
        end)
    else
        self.activity_awards = nil
        self:PopSpecialRewards();
    end
end

function M:HandleStageUpgrade(call_back)
    if self.stage_upgrade_data == nil then
        --若是有休闲场段位变化，播放休闲场段位变化界面
        if self.leisure_stage_upgrade_data ~= nil then
            local leisure_stage_upgrade_data = self.leisure_stage_upgrade_data
            UIHelper.ShowView(UIViewDef.LeisureStageUpgrade, leisure_stage_upgrade_data,call_back)
            self.leisure_stage_upgrade_data = nil
            return
        end
        if call_back then
            call_back()
        end
        return
    end
    local stage_upgrade_data = self.stage_upgrade_data
    UIHelper.ShowView(UIViewDef.StageUpgrade, stage_upgrade_data,call_back)
    self.stage_upgrade_data = nil
end

function M:HandleLeisureStageUpgrade(call_back)
    if self.leisure_stage_upgrade_data == nil then
        if call_back then
            call_back()
        end
        return
    end
    local leisure_stage_upgrade_data = self.leisure_stage_upgrade_data
    UIHelper.ShowView(UIViewDef.LeisureStageUpgrade, leisure_stage_upgrade_data,call_back)
    self.leisure_stage_upgrade_data = nil
end

function M:SummerActRewardRec()

    local stage_activity_award_data = self.stage_activity_award_data
    if stage_activity_award_data then
        CommonHelper.ShowReward(stage_activity_award_data.itemList, function()
            self.stage_activity_award_data = nil
        end)
    end
end

function M:TryPopAbnormalNoAward()
    if self.abnormal_noaward then
        CommonHelper.ShowMessageBoxBtn1(i18NStr.act_xmas2023_tip_013)
    end
    self.abnormal_noaward = nil
end

function M:IsAK2PStageB()
    return self.aK2PStage == EnumDefine.AK2PGameStage.B
end

function M:OnCmdStageChange(data)
    self:AKXuanGaoTing(data.attack_user)
    UIHelper.ShowView(UIViewDef.AK2PStageChange, data)
    self.gameTable:UpdateAK2PRoundText(0)
end

function M:AKXuanGaoTing(user_id)
    local curPlayer = self:GetPlayerData(user_id)
    if curPlayer == nil then
        return
    end
    self:SetAK2PStage(EnumDefine.AK2PGameStage.B)
    self.gameTable:XuanGaoTing(curPlayer.position_at + 1, true)
    self:UpdateAKXuanGaoTingPrivate(curPlayer.position_at)
end

function M:OnGuessCardStart(data)

    Event.Brocast(InternalEvt.on_start_guess_mahjong, false)
    local playerData = self:GetPlayerData(data.user_id)
    self.gameTable:UpdateCurOper(playerData.position_at + 1)
end

function M:OnAKRoundChange(data)
    if self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        self.gameTable:UpdateAK2PRoundText(data.remain_out_card_round)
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

--悠悠麻将，玩家回合
function M:OnCmdActionStart(data)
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

function M:OnCmdOutCardFlag(data)
    --行牌指示器
    if data.UserID == nil then
        return
    end

    --隐藏所有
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

function M:OnCmdDeclareTingOperate(data)
    local leftTime = 5
    if data ~= nil and data.LeftTime ~= nil then
        leftTime = tonumber(data.LeftTime)
    end
    Event.Brocast(InternalEvt.update_ting_or_notting_display,leftTime)
    Event.Brocast(InternalEvt.show_oper_cd_time,true,0,leftTime)
end

function M:OnYouYouActionPass()
    local player = self:GetLookPlayer()
    if player then
        --當前玩家
        player:RefreshDisableCards({})
    end
end

function M:OnRspBleedingGameSwap()
    local player = self:GetLookPlayer()
    if player then
        player:SetStartExchange(true)
    end
    self.gameTable:SetIsWaitExchangeCard(true)
end

--血流玩法胡牌信息下发
function M:OnCmdBleedingHuInfoBrc(data)

    local chong_user_id = data.chong_user_id
    local hu_chair_ids = {}
    local chong_chair_id = nil
    local lookPlayer = self:GetLookPlayer()
    --胡牌信息&糊的牌的信息
    for k,hu_user in pairs(data.hu_users or {}) do
        local playerData = self:GetPlayerData(hu_user.user_id)
        if playerData ~= nil then
            local chair_id = playerData.position_at + 1
            local huPlayer = self.gameTable:GetPlayer(playerData.position_at + 1)
            table.insert(hu_chair_ids,chair_id)
            local item = {flag = hu_user.hu_card,num = 1}
            huPlayer:PushBleedHuCardData(item)
            if chair_id == self.look_chair_id then
                self.gameTable:HideYiManEffect()
                if data.hu_type == 1 then
                    ---自己自摸的话
                    huPlayer:MakeSureBleedTingList(hu_user.hu_card)
                    huPlayer:UpdateTingInOtherOutCard(hu_user.hu_card)
                    local tingList = huPlayer:GetTingList()
                    Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = tingList})
                end
                Event.Brocast(InternalEvt.on_bleed_select_zimo_card,false)
            else
                --别人自摸，更新自己的听牌信息
                if data.hu_type == 1 then
                    lookPlayer:UpdateTingInOtherOutCard(hu_user.hu_card)
                end
            end
        end
    end
    
    --更新分数
    local room_data = self:GetEnterRoomData()
    local game_start_data = self.normalGameModel:GetGameStartData()
    for _, profit_info in ipairs(data.profit_list) do
        for _, user_info in ipairs(game_start_data.user_info_list) do
            if user_info.user_id == profit_info.user_id then
                user_info.hand_points = profit_info.user_point
                break
            end
        end
    end


    local log_data = {
        users = {},
        round = 0,
        hu_type = 0,
    }
    --获取点数数据
    local get_user_point = function(user_id)
        for k,v in pairs(data.profit_list or {}) do
            if v.user_id == user_id then            
                return v.point_profit
            end
        end
        return 0
    end
    --处理胡牌的人
    local find_round = 0 
    for k,hu_user in pairs(data.hu_users or {}) do
        local point = get_user_point(hu_user.user_id)
        local item = {user_id = hu_user.user_id,point = point,win = true}
        table.insert(log_data.users,item)
        find_round = hu_user.round
    end
    log_data.hu_type = data.hu_type
    log_data.round = find_round
    if data.hu_type == 0 then
        local chong_user = { user_id = data.chong_user_id, point = get_user_point(data.chong_user_id),win = false}
        table.insert(log_data.users,chong_user)
    end
    
    lookPlayer:PushBleedHuData(log_data)

    --淘汰信息
    for k,out_user_id in pairs(data.out_list or {}) do
        local outData = self:GetPlayerData(out_user_id)
        local outPlayer = self.gameTable:GetPlayer(outData.position_at + 1)
        outPlayer:SetBleedOut(true)
    end
    --清空立直数量
    self.gameTable:CleanLizhiNum()
    --胡牌表现
    Event.Brocast(InternalEvt.on_bleed_hu_display,data) 

  
end

-- 逃杀和牌更新权威点数，击飞归属保留原协议结构。
---@param data CMDPurgatoryHuInfoBrc
function M:OnCmdPurgatoryHuInfoBrc(data)
    if self.room_data.options.game_play ~= EnumDefine.GamePlayType.Purgatory then
        return
    end
    ---@type CMDPurgatoryKnockInfo[]
    self.purgatoryKnockList = data.knock_list
    self:ApplyPurgatoryHuInfo(data)
    self:GetLookPlayer():RefreshPurgatoryCards()
end

-- 撤回立直时复用桌面立直棒回收，不能推测协议未给出的返还数值。
---@param data CMDPurgatoryLiZhiRevokeBrc
function M:OnCmdPurgatoryLiZhiRevokeBrc(data)
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        local player = self:GetPlayerData(data.user_id)
        self.gameTable:RevokeLizhi(player.position_at + 1)
        self:GetLookPlayer():RefreshPurgatoryCards()
    end
end

-- 连续和牌的共用展示状态，不替换或重新派发另一玩法的 NetEvt。
---@param data CMDPurgatoryHuInfoBrc|table


--血流玩法撤回 立直
function M:OnCmdBleedLiZhiRevokeBrc(data)
    local playerData = self:GetPlayerData(data.user_id)
    self.gameTable:RevokeLizhi(playerData.position_at + 1)
end

--隐牌战 开立直 听牌信息更新
function M:OnCmdKaiLizhiTingBrc(data)
    if data == nil then
        return
    end
    for k,v in pairs(data.ting_user_info or {} ) do
        local player_data = self:GetPlayerData(v.user_id)
        local player = self.gameTable:GetPlayer(player_data.position_at + 1)
        player:PushKaiLizhiTingInfo(v.ting_list)
    end  
end


--换牌开始
function M:OnCmdBleedingSwapStart(data)
    local swap_fixed_time = data.swap_fixed_time
    local swap_var_time = data.swap_var_time
    --开启倒计时
    self.gameTable:SetBleedExchangeCard(true)
    self.gameTable:SetIsWaitExchangeCard(false)
    
end

--换牌结束
function M:OnCmdBleedingSwapEnd(data)
    --这里需要控制桌面的换牌动画流程
    local game_start_data = self.normalGameModel:GetGameStartData()
    if game_start_data then
        local player_data =self:GetPlayerData(data.user_id)
        local chair_2_swap_out_cards = {
            [player_data.position_at + 1] = data.swap_out_cards
        }
        local chair_2_swap_in_cards = {
            [player_data.position_at + 1] = data.swap_in_cards
        }
        --是否确认换牌完成
        local player = self:GetLookPlayer()
        if player then
    
            local is_ready_exchange = true
            local kvs = {}
            local ready_ex_cards = player:GetBleedReadyExChangeCards()
            for k,card in pairs(ready_ex_cards or {}) do
                kvs[card:GetFlag()] = true
            end
            for k,flag in pairs(data.swap_out_cards or {}) do
                if not  kvs[flag] then
                    is_ready_exchange = false
                    break
                end
            end
            if not is_ready_exchange then
                --未准备好
                player:RePreparedBleedExchangeCard(data.swap_out_cards)
            end
            player:ReadyAllBleedCards()
        end
        Event.Brocast(InternalEvt.on_bleed_exchange_card_complate,game_start_data.swap_type or 1,chair_2_swap_out_cards,chair_2_swap_in_cards)
    end

    self.gameTable:SetBleedExchangeCard(false)
    self.gameTable:SetIsWaitExchangeCard(false)
    --更新听牌信息
    if not FunctionUtil.IsLuaNil(data.ting_list) then
        local player_data =self:GetPlayerData(data.user_id)
        if player_data then
            -- 获取到玩家
            local player = self.gameTable:GetPlayer(player_data.position_at + 1)
            GameHelper.SortTableCards(data.ting_list, "ting_card")
            player:SetTingList(data.ting_list)
            Event.Brocast(InternalEvt.show_ting_tips_after_out_card, #data.ting_list > 0, {ting_list = data.ting_list})
        end
    end
end

--血流玩法 视角玩家 放下手牌
function M:OnBleedPullDownHandCard()
    self.gameTable:HideYiManEffect()
end

--出牌容错
function M:CheckHasSuchCard(index)
    local lookPlayer = self:GetLookPlayer()
    if index == nil then
        return true
    end
    if lookPlayer then
        local has_card = lookPlayer:CheckCardIdx(index)
        if has_card == false then
            logError("ReqOutCard is error !!!!! %s",tostring(index))
            ServerConnecter.StopConnect()
            ServerConnecter.ReconnectGame()
        end
        return has_card
    end
    return true
end

--判断到底是不是模切
function M:CheckOutCardIndex(index)
    local lookPlayer = self:GetLookPlayer()
    if lookPlayer then
        local lastAction = lookPlayer.lastAction
        if lastAction == EMjActionType.ActionDrawCard then --最后一个动作是摸牌
            local outCard = lookPlayer.privateList[index]
            local outCard2 = lookPlayer.privateListSeventeen[index]
            local lastDrawCard = lookPlayer.lastDrawCard
            if lastDrawCard == nil then
                return index
            else
                if lastDrawCard == outCard then
                    return #lookPlayer.privateList
                elseif lastDrawCard == outCard2 then
                    return #lookPlayer.privateListSeventeen
                elseif index == #lookPlayer.privateList then
                    return math.max(1,index - 1)
                end
            end
        end       
    end
    return index
end

-- 应用和牌通知中的记录、听牌和击飞信息。
---@param data CMDPurgatoryHuInfoBrc
function M:ApplyPurgatoryHuInfo(data)
    local chong_user_id = data.chong_user_id
    local hu_chair_ids = {}
    local chong_chair_id = nil
    local lookPlayer = self:GetLookPlayer()
    --胡牌信息&糊的牌的信息
    for k, hu_user in pairs(data.hu_users or {}) do
        local playerData = self:GetPlayerData(hu_user.user_id)
        if playerData ~= nil then
            local chair_id = playerData.position_at + 1
            local huPlayer = self.gameTable:GetPlayer(playerData.position_at + 1)
            table.insert(hu_chair_ids, chair_id)
            local item = { flag = hu_user.hu_card, num = 1 }
            huPlayer:PushPurgatoryHuCardData(item)
            if chair_id == self.look_chair_id then
                self.gameTable:HideYiManEffect()
                if data.hu_type == 1 then
                    ---自己自摸的话
                    huPlayer:MakeSurePurgatoryTingList(hu_user.hu_card)
                    huPlayer:UpdateTingInOtherOutCard(hu_user.hu_card)
                    local tingList = huPlayer:GetTingList()
                    Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, { ting_list = tingList })
                end
            else
                --别人自摸，更新自己的听牌信息
                if data.hu_type == 1 then
                    lookPlayer:UpdateTingInOtherOutCard(hu_user.hu_card)
                end
            end
        end
    end

    --更新分数
    local room_data = self:GetEnterRoomData()
    local game_start_data = self.normalGameModel:GetGameStartData()
    for _, profit_info in ipairs(data.profit_list) do
        for _, user_info in ipairs(game_start_data.user_info_list) do
            if user_info.user_id == profit_info.user_id then
                user_info.hand_points = profit_info.user_point
                break
            end
        end
    end

    local log_data = {
        users = {},
        round = 0,
        hu_type = 0,
    }
    --获取点数数据
    local get_user_point = function(user_id)
        for k, v in pairs(data.profit_list or {}) do
            if v.user_id == user_id then
                return v.point_profit
            end
        end
        return 0
    end
    --处理胡牌的人
    local find_round = 0
    for k, hu_user in pairs(data.hu_users or {}) do
        local point = get_user_point(hu_user.user_id)
        local item = { user_id = hu_user.user_id, point = point, win = true }
        table.insert(log_data.users, item)
        find_round = hu_user.round
    end
    log_data.hu_type = data.hu_type
    log_data.round = find_round
    if data.hu_type == 0 then
        local chong_user = { user_id = data.chong_user_id, point = get_user_point(data.chong_user_id), win = false }
        table.insert(log_data.users, chong_user)
    end

    lookPlayer:PushPurgatoryHuData(log_data)

    -- Go 可空 out_list 为 cjson.null 时表示尚无人击飞，不遍历 userdata。
    local outList = type(data.out_list) == "table" and data.out_list or {}
    for k, out_user_id in pairs(outList) do
        local outData = self:GetPlayerData(out_user_id)
        local outPlayer = self.gameTable:GetPlayer(outData.position_at + 1)
        if not outPlayer:GetIsPurgatoryOut() then
            outPlayer:SetPurgatoryOut(true)
        end
    end
    --清空立直数量
    self.gameTable:CleanLizhiNum()
    --胡牌表现
    Event.Brocast(InternalEvt.on_purgatory_hu_display, data)
end

-- 放下当前玩家的手牌。
function M:OnPurgatoryPullDownHandCard()
    self.gameTable:HideYiManEffect()
end

-- 恢复场内玩家的和牌、击飞、自摸牌和牌河标记。
---@param player Player
---@param player_info MsgPlayer
---@param draw_card_num number
---@return number
function M:RestorePurgatoryPlayer(player, player_info, draw_card_num)
    local hasHu = player_info.is_purgatory_hu
    local isOut = player_info.is_purgatory_out
    local ziMoCards = player_info.purgatory_zi_mo_cards
    local huCardMap = player_info.purgatory_hu_card_map
    local chongCardPos = player_info.purgatory_chong_card_pos

    --逃杀玩法 还原手牌位置
    if hasHu and not isOut then
        --是否已经糊过了
        player:SetPurgatoryHu(hasHu)
        local lookPlayer = self:GetLookPlayer()
        if player == lookPlayer then
            --当前视角的玩家
            player:PutDownPurgatoryHandCards()
        end
    end

    --逃杀玩法 是否已经出局
    if isOut then
        player:SetPurgatoryOut(isOut)
    end

    --逃杀玩法 还原自摸牌列表
    if not FunctionUtil.IsLuaNil(ziMoCards) then
        for k, flag in ipairs(ziMoCards or {}) do
            local card = self:DealFromHeap()
            card:ChangeFlag(flag)
            player:MoveToPurgatoryZimoNode(card)
            draw_card_num = draw_card_num + 1
        end
    end

    --逃杀玩法 胡牌数量
    if not FunctionUtil.IsLuaNil(huCardMap) then
        local hu_card_list = {}
        for flag_str, num in pairs(huCardMap or {}) do
            local flag = tonumber(flag_str)
            local item = { flag = flag, num = num }
            table.insert(hu_card_list, item)
        end
        player:SetPurgatoryHuCardData(hu_card_list)
    end

    --逃杀玩法 铳牌的序号
    if not FunctionUtil.IsLuaNil(chongCardPos) then
        player:SetPurgatoryChongCards(chongCardPos)
    end

    return draw_card_num
end

-- 补齐结算显示上下文；其他玩法使用原通用结算处理。
---@param data CMDGameEnd
function M:DoGameEnd(data)
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self.select_card = nil
        data.li_zhi_num = self.gameTable:GetLiZhiNum()
        data.look_chair_id = self.look_chair_id
        data.pull_north_num = self.gameTable:GetPullNorthNum()
        data.pull_you_num = self.gameTable:GetPullYouNum()
        return
    end
    self.super.DoGameEnd(self, data)
end

return M