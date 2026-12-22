
local GameBase = require("ProceStates/Game/GameBase")
local GameTable = require("ProceStates.Game.Unit.ReplayTable")
local EGameCmptType = require "ProceStates/Game/EGameCmptType"

local csharp = csharp
local M = class(GameBase)

function M:Init(room_data)
    self.game_type = EGameType.Replay
    local mjTableGo = csharp.GameObject.Find("Mj_Table")
    local elemsBinder = CommonHelper.GetUIElemBinder(mjTableGo)
    local sceneRootGo = csharp.GameObject.Find("MjSceneRoot")
    local sceneElemsBinder = CommonHelper.GetUIElemBinder(sceneRootGo)
    self.gameTable = GameTable.new(elemsBinder, sceneElemsBinder)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    if GameParam.MoQieTips == 1 then
        GameParam.MoQieColorTypeUse = GameParam.MoQieColorType
    else
        GameParam.MoQieColorTypeUse = EMjColorType.Gray
    end
    
    --local cur_room_data = replayModel:GetCurRoomData()
    self.record_idx = 1
    self.room_data = room_data
    
    self.super.Init(self)
    self.gameTable.isReplayMode = true
    self.is_real_time = false

    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.S2CGameStart)
    Event.AddSelfListener(self, NetEvt.cmd_send_current_action, self.OnCMDSendCurrentAction)
    Event.AddSelfListener(self, NetEvt.cmd_in_card_brc, self.CMDInCardBrc)
    Event.AddSelfListener(self, NetEvt.cmd_game_action_brc, self.OnGameActionBrc)
    Event.AddSelfListener(self, NetEvt.cmd_send_other_action, self.OnCMDSendOtherAction)
    Event.AddSelfListener(self, NetEvt.cmd_gang_bao_brc, self.OnCMDGangBaoBrc)
    Event.AddSelfListener(self, NetEvt.cmd_li_zhi_brc, self.OnCMDLiZhiBrc)
    Event.AddSelfListener(self, NetEvt.cmd_user_zhen_ting, self.OnCMDUserZhenTing)
    Event.AddSelfListener(self, NetEvt.cmd_ting_brc, self.OnCMDTingBrc)
    Event.AddSelfListener(self, NetEvt.cmd_seventeen_choose_end, self.OnCMDSeventeenChooseEnd)

    Event.AddSelfListener(self, NetEvt.cmd_game_end, self.OnCMDGameEnd)
    Event.AddSelfListener(self, NetEvt.cmd_room_end, self.OnCMDRoomEnd)
    Event.AddSelfListener(self, NetEvt.cmd_room_pause, self.OnCMDRoomPause)

    Event.AddSelfListener(self,NetEvt.cmd_bleeding_swap_end,self.OnCmdBleedingSwapEnd)
    Event.AddSelfListener(self,NetEvt.cmd_bleeding_hu_info_brc,self.OnCmdBleedingHuInfoBrc)
    Event.AddSelfListener(self,NetEvt.cmd_bleeding_li_zhi_revoke_brc,self.OnCmdBleedLiZhiRevokeBrc)
    Event.AddSelfListener(self, NetEvt.cmd_opening_bu_hua, self.OnCmdeOpeningBuHua)
    Event.AddSelfListener(self, NetEvt.cmd_xuan_gao_ting, self.OnCmdXuanGaoTing)
    Event.AddSelfListener(self, NetEvt.cmd_user_guo_shui, self.OnCmdUserGuoShui)

    Event.AddSelfListener(self, InternalEvt.on_update_moqie_tips, self.OnUpdateMoQieTips)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_enter, self.OnReplayAnalyzeEnter)


    self.look_chair_id = replayModel:GetLookChairID()
    for _, player_data in ipairs(self.room_data.players) do
        if (player_data.position_at + 1) == self.look_chair_id then
            self.look_user_id = player_data.user.user_id
        end
    end
    self:UpdateRoomData(self.room_data)
end

function M:GetGameCamera()
    return self.mainCamera
end

function M:GetLockCamera()
    return self.lockCamera
end

function M:GetGameTable()
    return self.gameTable
end

function M:GetLookPlayer()
    return self.gameTable.playerChairList[self.look_chair_id]
end

function M:DisableAnim(disable_anim)
    local showActionComp = self:GetComponent(EGameCmptType.ShowAction)
    showActionComp:DisableAnim(disable_anim)
end

function M:InitGameComponents()
    self.super.InitGameComponents(self)
    --self:AddComponent(EGameCmptType.Oper)
    self:AddComponent(EGameCmptType.ReplayOper)
    --self:AddComponent(EGameCmptType.Closeup)
    self:AddComponent(EGameCmptType.Replay)
    --self:AddComponent(EGameCmptType.ActionTips)
    self:AddComponent(EGameCmptType.ShowAction)
    self:AddComponent(EGameCmptType.AutoSound)
    self:AddComponent(EGameCmptType.CameraEffect)

end

function M:Release()
    Event.RemoveSelfListener(self)
    self.super.Release(self)
end

--[[
    牌局开始
    myPlayerType:自己当前坐的方位
    庄家的方位
]]
function M:S2CGameStart(src_data, look_chair_id)
    self.is_game_start = true
    local data = TableUtil.CloneTable(src_data)
    self.look_chair_id = look_chair_id
    for _, player_data in ipairs(self.room_data.players) do
        if (player_data.position_at + 1) == self.look_chair_id then
            self.look_user_id = player_data.user.user_id
        end
    end
    self:UpdateRoomData(self.room_data)
    
    UIHelper.HideView(UIViewDef.GameResultLiuJu)
    UIHelper.HideView(UIViewDef.GameResultSingle)
    UIHelper.HideView(UIViewDef.BleedResultSingle)
    UIHelper.HideView(UIViewDef.YiMan)

    --游戏开始通知UI清理之前的信息
    Event.Brocast(InternalEvt.on_game_start, data)
    --开局重置
    --GameModules.ModelMgr:GetModel(EModelType.NormalGame):ResetOperateSet()
    self.startData = data
    self.banker = data.dealer_pos + 1
    --self:InitFirstBanker(self.banker)
    self.gameTable:Reset(self.look_chair_id)
    self.is_select_action = false

    self.gameTable:SetLocalChairId(self.look_chair_id)
    self.gameTable:SetLookChairId(self.look_chair_id)

    --当前坐东方
    self.gameTable:UpdateBanker(data.dealer_pos + 1, self.look_chair_id,data.dong_pos)
    self.gameTable:HideLightTips()
    self.gameTable:UpdateGameInfo(data)
    local room_data = self:GetEnterRoomData()
    for _, user_info in ipairs(data.user_info_list) do
        local player = self:GetPlayerData(user_info.user_id)
        if  player ~= nil then
            
            self.gameTable:UpdateScore(player.position_at + 1, user_info.hand_points,player.init_points)
        end
    end
    
    --牌谱跳转的时候需要禁用动画
    --self:DisableAnim(true)

    for _, player in ipairs(self.gameTable.playerChairList) do
        player:SetSortAnim(false)
        player:SetShowHandCard(true)
    end


    --self.is_show_all_last = false
    self:ShowAllLast()
    if not self:IsAllLast() then
        self.is_show_all_last = false
    end
    self:OnGameStartBefore()
end

function M:GetBankerPlayer()
    return self.gameTable.playerChairList[self.banker]
end

function M:ShowAllLast()

    if self.is_show_all_last then
        return
    end

    local is_all_last = self:IsAllLast()
    if is_all_last   then
        self.is_show_all_last = true
        Event.Brocast(InternalEvt.show_all_last)
    end
end


function M:IsAllLast()
    local game_start_data = self:GetGameStartData()
    local room_data = self:GetEnterRoomData()
    local cur_round = GameHelper.GetQuanFengIdx(game_start_data.quan_feng)

    local needplay = true

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local is_replay = game.game_type == EGameType.Replay
    local is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()

    --牌谱下自动播放才播放all last
    if is_replay and (not is_watching) then
        needplay = false
        local replayCom = self:GetComponent(EGameCmptType.Replay)
        if replayCom then
            if replayCom:GetIsAutoPlaying() == true  then
                local roundIdx = GameModules.ModelMgr:GetModel(EModelType.Replay):GetCurRoundIdx()
                
                needplay = roundIdx == 1  
            end
        end
    end
    
    local is_all_last = false
    if room_data.options.round == EnumDefine.RoundType.East then
        --东风战
        if cur_round == 1 and game_start_data.chang_ci == room_data.options.player_count and needplay then
            is_all_last = true
        end
    elseif room_data.options.round == EnumDefine.RoundType.South then
        --半庄
        if cur_round == 2 and game_start_data.chang_ci == room_data.options.player_count and needplay then
            is_all_last = true
        end
    end

    if room_data.options.game_mode == EnumDefine.GameModeType.Seventeen and needplay then
        -- 十七步取服务器值
        is_all_last = game_start_data.is_all_last
    end

    return is_all_last
end

--[[
    牌谱里面跳转到某一帧
]]
function M:GoToFrame()

end

function M:StartGame(chair_id_to_game_start_data)
    local data = self.startData
    self.isGameStart = true
    self.gang_bao_cards = nil
    for chair_id, game_start_data in ipairs(chair_id_to_game_start_data) do
        --听牌信息
        if game_start_data.ting_list ~= nil and #game_start_data.ting_list > 0 then
            --进行排序
            GameHelper.SortTableCards(game_start_data.ting_list, "ting_card")
            local player = self.gameTable.playerChairList[chair_id]
            if not FunctionUtil.IsLuaNil(game_start_data.ting_list) then
                player:SetTingList(game_start_data.ting_list)
            end
            if self.look_chair_id == chair_id then
                Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = game_start_data.ting_list})
            end
        end
    end
    Event.Brocast(InternalEvt.replay_change_round_done,nil,nil)
end

function M:OnDealEnd()
    
    self.gameTable:OnDealEnd(self.startData)
    if not self.is_disable_sound  then
        local options = self.room_data.options
        local game_play = options.game_play
        local sound_name = EnumDefine.SoundName.BGGame
        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
        -- if  game_play == EnumDefine.GamePlayType.Match or game_play == EnumDefine.GamePlayType.OneRoundFight or game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
        --     --大会战
        --     local use_match_music_id =  bagpackModel:GetEquipID(EnumDefine.ItemType.MatchBGM) 
        --     sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.MatchBGM, use_match_music_id)

        -- elseif game_play ==  EnumDefine.GamePlayType.Rank or game_play == EnumDefine.GamePlayType.Friend  then
        --     local use_game_music_id =  bagpackModel:GetEquipID(EnumDefine.ItemType.RankBGM) 
        --     sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM, use_game_music_id)
        -- end
        --统一播放RankBGM
        local use_game_music_id =  bagpackModel:GetEquipID(EnumDefine.ItemType.RankBGM) 
        sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM, use_game_music_id)
        if not SoundManager.IsPlayBgMusic(sound_name) then
            SoundManager.PlayBgMusic(sound_name)
        end
    end
    
    Event.Brocast(InternalEvt.on_deal_end, self.gameTable:GetLookPlayer().privateList)
    --  if self.look_chair_id == self.banker then
    --      Event.Brocast(InternalEvt.start_check_action, ECheckActionPhase.DealCard, self.banker)
    --  end
end

function M:PlayBGM()
    local is_li_zhi = false
    local aim_player = nil
    for _, player in ipairs(self.gameTable.playerChairList) do
        if player:GetIsLiZhi() or player:GetIsXuanGaoTing() then --宣告听当立直处理
            is_li_zhi = true
            aim_player = player
            break
        end
    end

    
    local options = self.room_data.options
    local game_play = options.game_play
    local sound_name = EnumDefine.SoundName.BGGame
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)    
    local use_game_music_id =  bagpackModel:GetEquipID(EnumDefine.ItemType.RankBGM) 
    sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM, use_game_music_id)

    if is_li_zhi then   
        local aim_player_data = self:GetPlayerDataByChairID(aim_player:GetChairID())
        sound_name = EnumDefine.SoundName.BGGameLiZhi
        if aim_player_data and aim_player_data.user.riichi_music_id then 
            sound_name =  CommonHelper.GetBgmRes(EnumDefine.ItemType.LZBGM, aim_player_data.user.riichi_music_id)
        end
    end

    if not SoundManager.IsPlayBgMusic(sound_name) then
        SoundManager.PlayBgMusic(sound_name)
    end
end

function M:OnCMDSendCurrentAction(src_data, user_id)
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

function M:CMDInCardBrc(src_data)
    local data = TableUtil.CloneTable(src_data)
    local curPlayer
    for _, player in ipairs(self.room_data.players) do
        if player.user.user_id == data.user_id then
            curPlayer = player
            break
        end
    end
    if curPlayer ~= nil then
        self.gameTable:Draw(curPlayer.position_at + 1, nil, data.is_gang_incard)
    else
        logError("curPlayer is nil user_id = %s", data.user_id)
    end
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    Event.Brocast(InternalEvt.show_oper_cd_time, false)
end

function M:OnGameActionBrc(src_data, user_id)
    local data = TableUtil.CloneTable(src_data)
    if not self.isGameStart then
        logWarn("OnGameActionBrc game not start..")
        return
    end
    --有可能是超时服务器自动出牌，需要隐藏UI
    Event.Brocast(InternalEvt.update_action_list, nil, false)
    self:DoAction(data)
end

function M:DoPlayCard(chair_id, flag, index, toIndex, data, is_out_last_card)
    local player = self.gameTable.playerChairList[chair_id]
    --玩牌的时候，可能玩家是没有排序的，所以都需要校验下
    --容错处理, 判断牌是否正确
    if index ~= nil then
        local hand_card = player.privateList[index]
        if hand_card ~= nil and hand_card:GetFlag() ~= flag then
            --只有机器人的情况下会进来
            --logWarn("Player Play fixed a error card %s,%s", index, toIndex)
            if is_out_last_card then
                --是模切，从最后一张开始找
                for i = #player.privateList, 1, -1 do
                    if player.privateList[i].flag == flag then
                        index = i
                        break
                    end
                end
            else
                --手切，从头开始找
                for i = 1, #player.privateList, 1 do
                    if player.privateList[i].flag == flag then
                        index = i
                        break
                    end
                end
            end
        end
        toIndex = nil
    end


    return self.gameTable:Play(chair_id, flag, index, toIndex, data)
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

    local is_out_last_card = self:IsLastOutCard(action_data)
    local is_last_pullnorth,last_draw_card = self:IsLastPullNorth(action_data)
    self.super.DoAction(self, action_data, is_out_last_card)
    if is_out_last_card then
        self.gameTable.lastOutCard:SetIsMoQie(true)
        self.gameTable.lastOutCard:ShowMoQieTips(true)
    end
    --补充：拔北模切
    if is_last_pullnorth and last_draw_card then
        last_draw_card:SetIsMoQie(true)
        last_draw_card:ShowMoQieTips(true)
    end
end

--[[同步出牌后的操作]]
function M:OnCMDSendOtherAction(src_data, user_id)
    local data = TableUtil.CloneTable(src_data)
    local player_data = self:GetPlayerData(user_id)
    local chair_id = player_data.position_at + 1
    if chair_id == self.look_chair_id and self.is_real_time then
        Event.Brocast(InternalEvt.show_oper_cd_time, true, data.oper_fixed_time, data.oper_var_time)
        --这里需要放后面，tips里面可能有自动点击pass的鸣操作，需要隐藏cd
        Event.Brocast(InternalEvt.recv_other_action_tips, data)
    end
end

function M:OnCMDLiZhiBrc(src_data)
    log("DDDDD_D_D_D_D__D_D_D_D_D_3333333")
    local data = TableUtil.CloneTable(src_data)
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
                local score = user_info.hand_points - GameParam.LiZhiScore
                self.gameTable:UpdateScore(cur_chair_id, score)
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

function M:OnCMDGangBaoBrc(src_data)
    local data = TableUtil.CloneTable(src_data)
    self.super.OnCMDGangBaoBrc(self, data)
end

--[[
    自己的振听信息更新(同巡振听)
]]
function M:OnCMDUserZhenTing(data, user_id)
    local playerData = self:GetPlayerData(user_id)
    if playerData == nil then
        logError("OnCMDUserZhenTing playerData is nil data %s", TableUtil.ToString(data))
        return
    end
    local cur_chair_id = playerData.position_at + 1
    local player = self.gameTable:GetPlayer(cur_chair_id)
    player:UpdateTongXunZhenTing()
end

function M:OnCMDTingBrc(src_data, user_id)
    local data = TableUtil.CloneTable(src_data)
    local playerData = self:GetPlayerData(user_id)
    if playerData == nil then
        logError("OnCMDTingBrc playerData is nil data %s", TableUtil.ToString(data))
        return
    end
    local cur_chair_id = playerData.position_at + 1
    local player = self.gameTable:GetPlayer(cur_chair_id)
    GameHelper.SortTableCards(data.ting_info, "ting_card")
    player:UpdateAfterLizhiTingInfo(data)
end

function M:OnCMDSeventeenChooseEnd(src_data, user_id)
    local data = TableUtil.CloneTable(src_data)
    local playerData = self:GetPlayerData(user_id)
    local chair_id = playerData.position_at + 1
    local player = self.gameTable.playerChairList[chair_id]

    for i, flag in ipairs(data.out_card_pool) do
        local card = self.gameTable:DealFromHeap()
        card:ChangeFlag(flag)
        player:Deal(card)

        if self.look_chair_id ~= chair_id then
            card:ChangeToSmallTex()
        end
    end

    for i, flag in ipairs(data.hand_cards) do
        local card = self.gameTable:DealFromHeap()
        card:ChangeFlag(flag)
        player:DealSeventeen(card)
    end

    player:SortHandCard(true)
    player:RepositionHandCard(false)
    player:SortSeventeenHandCard()
    player:OnDealEnd(self.gameTable.bao_pai_card)

    local ting_info = data.ting_info
    if not FunctionUtil.IsLuaNil(ting_info) and #ting_info > 0 then
        GameHelper.SortTableCards(ting_info, "ting_card")
        player:SetTingList(ting_info)
        if self.look_chair_id == chair_id then
            Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = ting_info})
        end
    else
        player:SetTingList(nil)
        if self.look_chair_id == chair_id then
            Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
        end
    end
end

function M:OnCMDGameEnd(src_data)
    self.is_game_start = false
    local data = TableUtil.CloneTable(src_data)
    SoundManager.StopBgMusic()
    --显示单局结算界面
    self:DoGameEnd(data)
    data.gang_bao_cards = self.gang_bao_cards
    self:OnGameEndBefore();
    Event.Brocast(InternalEvt.show_game_end, data)
    Event.Brocast(InternalEvt.show_oper_cd_time, false)
end

function M:OnCMDRoomEnd(src_data)
    local data = TableUtil.CloneTable(src_data)
    data.look_chair_id = self.look_chair_id
    self:OnRoomEndBefore();
    Event.Brocast(InternalEvt.show_room_end, data)
end

function M:OnCMDRoomPause(data)
    local is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    if is_watching then
        self:ProcessPause(data.IsPause)
    end
end

function M:OnUpdateMoQieTips(t)
    if t == 1 then
        GameParam.MoQieColorTypeUse = GameParam.MoQieColorType
    else
        GameParam.MoQieColorTypeUse = EMjColorType.Gray
    end
    self.gameTable:UpdateMoQieTips(true)
end

function M:OnReplayAnalyzeEnter(user_id)
    if user_id then
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        local room_data = self:GetEnterRoomData()
        replayModel:SetAnalyzeUserId(user_id)
        --处理立直数据--
        replayModel:InitGameDataAccordingRichi()
        UIHelper.HideView(UIViewDef.AILogSheet)
        UIHelper.HideView(UIViewDef.Replay)
        UIHelper.ShowView(UIViewDef.AnalyzeInfo,room_data,true)
    end
end

function M:OnUpdateOperateSet(t)
    if t == EMjOperateType.Li and self.isGameStart then
        local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
        local localPlayer = self.gameTable:GetLocalPlayer()
        if localPlayer ~= nil then
            localPlayer:SetSortCard(operateSet[t])
        end
    end
end

function M:OnUpdateSelectCard(card)
    
    for _, player in ipairs(self.gameTable.playerChairList) do
        local show_hand = self.gameTable:GetIsShareHands()
        local check_private = player:GetChairID() ~= self.look_chair_id and show_hand
        if card ~= nil then
            player:SignCardsByFlag(true, card:GetRealFlag(),check_private)
        else
            player:SignCardsByFlag(false,nil,check_private)
        end
    end

    if card ~= nil then
        self.gameTable:SignCardsByFlag(true, card:GetRealFlag())
        Event.Brocast(InternalEvt.sign_cards_inui,true,card:GetRealFlag())
    else
        self.gameTable:SignCardsByFlag(false)
        Event.Brocast(InternalEvt.sign_cards_inui,false)
    end
end

function M:UpdateLookChairId(look_chair_id)
    self.super.UpdateLookChairId(self, look_chair_id)
    --隐藏下cd和操作按钮
    Event.Brocast(InternalEvt.show_oper_cd_time, false)
    Event.Brocast(InternalEvt.update_action_list, nil, false)

    local player = self.gameTable.playerChairList[look_chair_id]
    local isLiZhi = player:GetIsLiZhi()
    local ting_list = player:GetTingList()
    if ting_list ~= nil then
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, true, {ting_list = ting_list}, isLiZhi)
    else
        Event.Brocast(InternalEvt.show_ting_tips_after_out_card, false)
    end
end

--当局中一些组件之间共享的数据（ActionTipsComponent设置）
function M:SetIsSelectAction(b)
    self.is_select_action = b
end

--[[
    实时播放
]]
function M:OnChangeToRealTime(b)
    self.is_real_time = b
end

--[[
    OperComponent需要访问
]]
function M:GetIsSelectAction()
    return self.is_select_action
end

function M:SetIsDisableSound(b)
    self.is_disable_sound = b
end

function M:GetEnterRoomData()
    return self.room_data
end

function M:GetGameStartData()
    return self.startData
end

function M:Update()
    self.super.Update(self)

    if self.isStopUpdate or self.is_pause then
        return
    end

    local replayCom = self:GetComponent(EGameCmptType.Replay)

    if not replayCom or not replayCom.is_play_real_time or not replayCom.cur_hand_record or replayCom.curTime < 0 then
        return
    end

    if UIHelper.IsViewShow(UIViewDef.GameResultScore) then
        return
    end

    replayCom.curTime = replayCom.curTime + Time.deltaTime
    local symbolEventRecord = replayCom.cur_hand_record.symbolEventRecord

    if symbolEventRecord then
        for i, v in ipairs(symbolEventRecord) do
            if v.startTime > replayCom.lastPlayTime and v.startTime <= replayCom.curTime and not v.isPlayEnd then
                log("Play Symbol -> startTime:%s curTime:%s lastPlayTime:%s %s", v.startTime, replayCom.curTime, replayCom.lastPlayTime, TableUtil.ToString(v))
                v.isPlayEnd = true
                replayCom.lastPlayTime = v.startTime

                Event.Brocast(NetEvt.cmd_send_symbol, {
                    Type = v.symbolType,
                    SymbolID = v.symbolID,
                    UserID = v.userId,
                })
            end
        end
    end
end


function M:OnCmdBleedingSwapEnd(data)
    -- --这里需要控制桌面的换牌动画流程
    local game_start_data = self:GetGameStartData()
    if game_start_data then
        local chair_2_swap_out_cards = {}
        local chair_2_swap_in_cards = {}
        for k,v in pairs(data.result or {}) do
            local player_data =self:GetPlayerData(v.user_id)
            if player_data then
                chair_2_swap_out_cards[player_data.position_at + 1] = v.swap_out_cards
                chair_2_swap_in_cards[player_data.position_at + 1] = v.swap_in_cards
                local player = self.gameTable:GetPlayer(player_data.position_at + 1)
                if FunctionUtil.IsLuaNil(v.ting_list) then
                    player:SetTingList(nil)
                else
                    player:SetTingList(v.ting_list)
                end
            end
        end
        Event.Brocast(InternalEvt.on_bleed_exchange_card_complate,data.swap_type or 1,chair_2_swap_out_cards,chair_2_swap_in_cards)
    end
    self.gameTable:SetBleedExchangeCard(false)
end

function M:OnCmdBleedingHuInfoBrc(data)
    self:DoBleedHu(data)
   
    local room_data = self:GetEnterRoomData()
    --更新分數
    for _, profit_info in ipairs(data.profit_list) do
        local playerData = GameHelper.GetPlayerData(room_data.players, profit_info.user_id)
        local handScore = self:GetHandPoint(profit_info.user_id)
        local player = self.gameTable:GetPlayer(playerData.position_at + 1)
        local is_lizhi = false
        if player then
            is_lizhi = player:GetIsRealLiZhi() 
        end
        local last_score = 0
        if is_lizhi and self.is_replay  then
            handScore  = handScore -  GameParam.LiZhiScore
        end
        last_score = handScore + profit_info.point_profit
        last_score = profit_info.user_point
        self.gameTable:UpdateScore(playerData.position_at + 1, last_score)

        if self.look_chair_id == playerData.position_at + 1 then
            self.gameTable:HideYiManEffect()
        end

        for _, user_info in ipairs(self.startData.user_info_list) do
            if user_info.user_id == profit_info.user_id then
                user_info.hand_points = profit_info.user_point
                break
            end
        end
    end
end

function M:GetHandPoint(user_id)
    local game_start_data = self:GetGameStartData()
    for k,v in pairs(game_start_data.user_info_list or {}) do
        if user_id == v.user_id then
            return v.hand_points
        end
    end
    return 0
end


function M:OnCmdBleedLiZhiRevokeBrc(data)
    local playerData = self:GetPlayerData(data.user_id)
    self.gameTable:RevokeLizhi(playerData.position_at + 1)
end


function M:OnCmdeOpeningBuHua(data)
    local in_cards = data.in_cards
    local user_id = data.user_id
    local hu_cards = TableUtil.CloneTable(data.cards)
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
            player:RepositionHandCard(false)
        end
    else
        --非玩家本身
        for k,flag in pairs(hu_cards or {}) do
            local card = self.gameTable:BuHuaDraw(curPlayer.position_at + 1, 0, true,true,true)
            player:RepositionHandCard(false)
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

function M:OnCmdUserGuoShui(data)
    local lookPlayer = self.gameTable:GetLookPlayer()
    lookPlayer:UpdateGuoShui(true)
end

return M