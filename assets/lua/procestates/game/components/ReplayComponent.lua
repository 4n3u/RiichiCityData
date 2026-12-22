--[[
    回看
]]
---@class ReplayComponent
local M = class()
local csharp = csharp
local GameModules = GameModules
local CommonHelper = CommonHelper

local event_type_to_event_name = {
    [EMjReplayEventType.GameStart]          = NetEvt.s2c_cmd_game_start,
    [EMjReplayEventType.SendCurrentAction]  = NetEvt.cmd_send_current_action,
    [EMjReplayEventType.SendOtherAction]    = NetEvt.cmd_send_other_action,
    [EMjReplayEventType.ActionBrc]          = NetEvt.cmd_game_action_brc,
    [EMjReplayEventType.GameEnd]            = NetEvt.cmd_game_end,
    [EMjReplayEventType.RoomEnd]            = NetEvt.cmd_room_end,
    [EMjReplayEventType.GangBaoBrc]         = NetEvt.cmd_gang_bao_brc,
    [EMjReplayEventType.LiZhiBrc]           = NetEvt.cmd_li_zhi_brc,
    [EMjReplayEventType.UserZhenTing]       = NetEvt.cmd_user_zhen_ting,
    [EMjReplayEventType.Pause]              = NetEvt.cmd_room_pause,
    [EMjReplayEventType.Ting]               = NetEvt.cmd_ting_brc,
    [EMjReplayEventType.SeventeenChooseEnd] = NetEvt.cmd_seventeen_choose_end,
    [EMjReplayEventType.BleedSwapEnd]       = NetEvt.cmd_bleeding_swap_end,
    [EMjReplayEventType.BleedUserHu]        = NetEvt.cmd_bleeding_hu_info_brc,
    [EMjReplayEventType.BleedRevokeLizhi]   = NetEvt.cmd_bleeding_li_zhi_revoke_brc,
    [EMjReplayEventType.TaiwanBuHua]        = NetEvt.cmd_opening_bu_hua,
    [EMjReplayEventType.TaiwanGuoShui]      = NetEvt.cmd_user_guo_shui,
    [EMjReplayEventType.TaiwanXuanGaoTing]  = NetEvt.cmd_xuan_gao_ting,

}

local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init(gameReplay)
    self.lockCamera = gameReplay:GetLockCamera()
    self.gameTable = gameReplay:GetGameTable()
    self.componentOwner = gameReplay
    self.gameReplay = gameReplay

    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.replayModel = replayModel
    self.select_chair_id = replayModel:GetLookChairID()
    self.is_watching = replayModel:GetIsWatching()
    self.last_req_data_t = Time.realtimeSinceStartup
    --是否实时播放，观战状态下实时播放
    self.is_play_real_time = false
    --是否是AI牌局
    self.analyze_user_id = self.replayModel:GetAnalyzeUserId() --必要条件
    self.curTime = -1
    self.lastPlayTime = -1
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.replay_change_round_idx, self.OnChangeRoundIdx)
    Event.AddSelfListener(self, InternalEvt.replay_auto_playing, self.OnAutoPlaying)
    Event.AddSelfListener(self, InternalEvt.replay_play_forward, self.OnPlayForward)
    Event.AddSelfListener(self, InternalEvt.replay_play_back, self.OnPlayBack)
    Event.AddSelfListener(self, InternalEvt.replay_change_look_chair_id, self.OnChangeLookChairID)
    Event.AddSelfListener(self, InternalEvt.update_replay_set, self.OnUpdateReplaySet)

    Event.AddSelfListener(self,NetEvt.getGameData, self.OnGetGameData)

    Event.AddSelfListener(self, InternalEvt.on_game_end_action_over, self.OnGameEndActionOver)
    Event.AddSelfListener(self, InternalEvt.replay_play_in_real_time, self.OnPlayInRealTime)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_enter, self.OnReplayAnalyzeEnter)


end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetCurTime(t)
    self.curTime = t
    self.lastPlayTime = t
end

function M:Release()
    if self.auto_play_cor ~= nil then
        coroutine.stop(self.auto_play_cor)
        self.auto_play_cor = nil
    end
    
    if self.auto_update_timer ~= nil then
        self.auto_update_timer:Stop()
        self.auto_update_timer = nil
    end

    if self.check_wait_timer ~= nil then
        self.check_wait_timer:Stop()
        self.check_wait_timer = nil
    end
end

function M:OnChangeRecordIdx(record_idx, select_chair_id)
    if self.auto_play_cor ~= nil then
        coroutine.stop(self.auto_play_cor)
        self.auto_play_cor = nil
    end
    self.is_auto_playing = false

    self.record_idx = record_idx
    self.select_chair_id = select_chair_id
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local cur_room_data = replayModel:GetCurRoomData()
    local cur_hand_record = cur_room_data.handRecord[record_idx]
    self.cur_room_data = cur_room_data
    self.cur_hand_record = cur_hand_record
    -- log("cur_hand_record = %s", TableUtil.ToString(cur_hand_record))

    --local game_start_data = cur_hand_record.game_start_data
    local user_id_to_chair_id = cur_hand_record.user_id_to_chair_id
    local chair_id_to_game_start_data = {}
    local count = 0
    for _, record in ipairs(cur_hand_record.handEventRecord) do
        if record.eventType == EMjReplayEventType.GameStart then
            local cur_chair_id = user_id_to_chair_id[record.userId]
            chair_id_to_game_start_data[cur_chair_id] = record.data
            count = count + 1
            if count >= 4 then
                break
            end
        end
    end
    local game_start_data = chair_id_to_game_start_data[select_chair_id]
    self.game_start_data = game_start_data

    self.gameReplay:S2CGameStart(game_start_data, select_chair_id)
    --初始化
    local localPlayer = self.gameTable:GetLookPlayer()
    local elemsBinder = self.gameReplay.elemsBinder

    elemsBinder.middleGo:SetActive(true)
    --elemsBinder.middleGo.transform.localEulerAngles = GameParam.chair_id_to_rot[localPlayer.chair_id]
    elemsBinder.diceRoots[1].gameObject:SetActive(false)
    elemsBinder.diceRoots[2].gameObject:SetActive(false)

    self.gameTable:InitGame(game_start_data.dices[1], game_start_data.dices[2],game_start_data.dices[3], {[localPlayer.chair_id] = game_start_data.hand_cards})
    self.gameTable:InitCardHeap()
    
    self.gameTable:PositionWanPai()

    local baoCard = self.gameTable:GetBaoCard()
    if baoCard then
        baoCard.cardTrans.localEulerAngles = cache_vec3:Set(-180, 0, 0)
        baoCard:SetIsBaoIndicate(true)
        baoCard:ChangeFlag(game_start_data.bao_pai_card)
        self.gameTable:UpdateBaoPaiLight()
        baoCard:ChangeToSmallTex()
    end
    elemsBinder.diceRoots[1].gameObject:SetActive(false)
    elemsBinder.diceRoots[2].gameObject:SetActive(false)

    for i = 1, cur_room_data.options.player_count do
        local player = self.gameTable.playerChairList[i]
        local hand_cards = chair_id_to_game_start_data[i].hand_cards
        for _, flag in ipairs(hand_cards) do
            local card = self.gameTable:DealFromHeap()
            card:ChangeFlag(flag)
            player:Deal(card)
            if select_chair_id ~= i then
                card:ChangeToSmallTex()
            end
        end
        local xiang_num = chair_id_to_game_start_data[i].diff_ting
        player:SortHandCard(true)
        player:RepositionHandCard(false)
        player:SetXiangTingNum(xiang_num)
    end

    if cur_room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
        -- 十七步没有摸牌
    else
        --庄家的最后一张手牌离开一点距离
        local bankerPlayer = self.gameReplay:GetBankerPlayer()
        local last_card = bankerPlayer.privateList[#bankerPlayer.privateList]
        local pos = last_card:GetPos()
        cache_vec3:Set(pos.x + GameParam.DrawOffsetDis, pos.y, pos.z)
        last_card:SetPos(cache_vec3)
    end

    self.gameTable:UpdateCurOper(self.gameTable.banker)
    --设置王牌位置
    self.gameTable:PlaceWangPai()
    self.componentOwner:OnDealEnd()
    self.componentOwner:StartGame(chair_id_to_game_start_data)

    if not replayModel:GetIsWatching() and cur_room_data.options.game_mode ~= EnumDefine.GameModeType.Seventeen and cur_room_data.options.game_mode ~= EnumDefine.GameModeType.TaiWan then
        --初始化自己要摸的牌
        self.gameTable:UpdateHeapFlags(cur_hand_record)
        self.gameTable:RefreshGangBao(self.event_idx)
    end
end

--[[
    直接快進或者快退到某一巡
]]
function M:OnChangeRoundIdx(record_idx, cur_event_pos,is_change_chair)

    
    if self.gameTable.show_score_diff_timer then
        self.gameTable:RestoreScore()
    end

    if is_change_chair ~= nil then
        self.gameReplay:SetIsDisableBGM(true)
    end 
    -- self.gameReplay:PlayDefaultBGM() 
    self.gameReplay:DisableAnim(true)
    self.gameReplay:SetIsDisableSound(true)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.select_chair_id = replayModel:GetLookChairID()
    local cur_room_data = replayModel:GetCurRoomData()
    self:OnChangeRecordIdx(record_idx, self.select_chair_id)
    Event.Brocast(InternalEvt.disable_auto_sound, true)

    local cur_hand_record = self.cur_hand_record
    self.event_idx = 1
    self.event_count = #cur_hand_record.handEventRecord
    self.cur_event_pos = cur_event_pos

    for _, player in ipairs(self.gameTable.playerChairList) do
        player:SetIsDelaySort(false)
    end

    local need_call_playbgm = true

    for _, event_data in ipairs(cur_hand_record.handEventRecord) do

        if event_data.eventPos > self.cur_event_pos then
            break
        end
        self.event_idx = _
        if event_data.isvr and event_data.eventPos >= self.cur_event_pos then
            break
        end

        if event_data.eventType ~= EMjReplayEventType.GameStart and event_data.eventType ~= EMjReplayEventType.Pause then
            local event_name = event_type_to_event_name[event_data.eventType]
            if event_name == nil then
                logError("event_name is nil eventType:%s", event_data.eventType)
            end
            if not event_data.isvr then
                self:SetCurTime(event_data.startTime)
                Event.Brocast(event_name, event_data.data, event_data.userId)
            end
        end

        if  event_data.eventType == EMjReplayEventType.GameEnd then
            need_call_playbgm = false
        end
    end
    
    local replaySet = replayModel:GetCurSetting()
    local is_show_anim = replaySet[EMjSettingType.ShowAnim]
    if is_show_anim ~= nil then
        self.gameReplay:DisableAnim(not is_show_anim)
    else
        self.gameReplay:DisableAnim(false)
    end
    self.gameReplay:SetIsDisableSound(false)

    if need_call_playbgm then
        self.gameReplay:PlayBGM()
    end

    Event.Brocast(InternalEvt.disable_auto_sound, false)
    --EMjSettingType.ShowChongCards
    self:UpdateChongPaiTips()

    if replaySet[EMjSettingType.ShowHands] then
        self.gameTable:SetIsShareHands(true)
        for _, player in ipairs(self.gameTable.playerChairList) do
            local private_show_tips = player.isShareHands or player.isLook
            for __, card in ipairs(player.privateList) do
                card:UpdateChongPaiTips(private_show_tips)
            end
        end
    end

    for _, player in ipairs(self.gameTable.playerChairList) do
        player:SetSortAnim(true)
    end
    
    if replaySet[EMjSettingType.ShowHeapCards] then
        self.gameTable:ShowHeapCards(true)
    end

    if is_change_chair ~= nil then
        self.gameReplay:SetIsDisableBGM(false)
    end 

    --切巡完成
    Event.Brocast(InternalEvt.replay_change_round_done,record_idx, cur_event_pos)
end

local REPLAY_DELAY_TIME = 300
function M:OnAutoPlayCor()
    while self.event_idx < self.event_count do
        --观战状态下的回看限制范围
        if self.limit_record_idx ~= nil and self.record_idx == self.limit_record_idx then
            if self.event_idx >= self.limit_event_idx then
                Event.Brocast(InternalEvt.replay_to_limit_pos)
                break
            end
        end

        local handEventRecord = self.cur_hand_record.handEventRecord
        if self.event_idx < self.event_count then
            local cur_event_idx = self.event_idx + 1
            local event_data = handEventRecord[self.event_idx + 1]
            local next_event_idx = cur_event_idx + 1
            self.event_idx = cur_event_idx

            --show all last 牌谱模式下自动播放
           if not self.is_watching then
              self.gameReplay:ShowAllLast()
           end
           
            local cur_event_type = event_data.eventType
            if cur_event_type ~= EMjReplayEventType.GameStart and cur_event_type ~= EMjReplayEventType.Pause then
                local event_name = event_type_to_event_name[cur_event_type]
                if event_name == nil then
                    logError("event_name is nil eventType:%s", event_data.eventType)
                end

       
                if not event_data.isvr then
                    self:SetCurTime(event_data.startTime)
                    --换牌需要特殊处理
                    Event.Brocast(event_name, event_data.data, event_data.userId)
                    if cur_event_type == EMjReplayEventType.BleedUserHu then
                        --中途胡牌，需要暂停
                        Event.Brocast(InternalEvt.replay_stop)
                        break
                    end
                end

                --更新一些提示信息
                if self.analyze_user_id then
                    if ( event_data.userId == self.analyze_user_id and cur_event_type == EMjReplayEventType.SendOtherAction ) or cur_event_type == EMjReplayEventType.ActionBrc or (cur_event_type == EMjReplayEventType.SendCurrentAction) then
                        self:UpdateChongPaiTips()
                        --通知UI更新当前巡数
                        Event.Brocast(InternalEvt.update_event_idx, self.event_idx, event_data.eventPos)
                    end
                else
                    if  cur_event_type == EMjReplayEventType.ActionBrc or (cur_event_type == EMjReplayEventType.SendCurrentAction) then
                        self:UpdateChongPaiTips()
                        --通知UI更新当前巡数
                        Event.Brocast(InternalEvt.update_event_idx, self.event_idx, event_data.eventPos)
                    end
                end
                
                self.last_event_type = cur_event_type
                Event.Brocast(InternalEvt.shacode_play_update)
                if next_event_idx <= self.event_count then
                    local netxt_event_data = handEventRecord[next_event_idx]
                    local delta_time = netxt_event_data.startTime - event_data.startTime
                    delta_time = delta_time
                    -- log("delta_time %s, next_event_idx:%s,%s,%s", delta_time, next_event_idx, self.event_count, event_data.eventPos)
                    if not self.is_play_real_time then
                        delta_time = GameParam.ReplayDeltaTime
                    else
                        --检测接下来的事件是否有暂停消息，需要提前暂停
                        --暂停和恢复离现在的时间 (只需要关注最后一次的暂停事件即可)
                        local revert_delta_t, pause_event_data,  revert_event_data, last_record_idx, last_event_idx = self.replayModel:GetCurPauseTime(self.record_idx, next_event_idx)
                        if pause_event_data ~= nil then
                            if revert_event_data ~= nil then
                                if revert_delta_t <= 0 then
                                    --时间已经过了, 不用管暂停了
                                else
                                    Event.Brocast(event_type_to_event_name[EMjReplayEventType.Pause], pause_event_data.data, pause_event_data.userId)
                                    coroutine.wait(revert_delta_t)
                                    Event.Brocast(event_type_to_event_name[EMjReplayEventType.Pause], revert_event_data.data, revert_event_data.userId)
                                end
                            else
                                --没有恢复消息，一直等
                                Event.Brocast(event_type_to_event_name[EMjReplayEventType.Pause], pause_event_data.data, pause_event_data.userId)
                                local find_revert_data
                                local is_room_end = false
                                while true do
                                    coroutine.wait(5)
                                    local delta_t, pause_data,  revert_data, idx1, idx2, room_end = self.replayModel:GetCurPauseTime(last_record_idx, last_event_idx)
                                    find_revert_data = revert_data
                                    revert_delta_t = delta_t
                                    is_room_end = room_end
                                    if find_revert_data ~= nil then
                                        break
                                    end
                                    if is_room_end then
                                        break
                                    end
                                end
                                if find_revert_data == nil and not is_room_end then
                                   logError("find_revert_data is nil")
                                end
                                if not is_room_end then
                                    if revert_delta_t > 0 then
                                        coroutine.wait(revert_delta_t)
                                    end
                                    Event.Brocast(event_type_to_event_name[EMjReplayEventType.Pause], find_revert_data.data, find_revert_data.userId)
                                else
                                    Event.Brocast(event_type_to_event_name[EMjReplayEventType.Pause], {IsPause = false})
                                end
                            end
                        end
                    end
                   
                    if delta_time > 0 then
                        coroutine.wait(delta_time)
                    end
                else
                    break
                end
            end
        else
            break
        end
    end

    self.auto_play_cor = nil
end

function M:OnAutoPlaying(is_auto_playing)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:SetLastReplayBack(false)
    self.is_auto_playing = is_auto_playing
    
    if self.auto_play_cor ~= nil then
        coroutine.stop(self.auto_play_cor)
        self.auto_play_cor = nil
    end

    if is_auto_playing then
        self.auto_play_cor = coroutine.start(self.OnAutoPlayCor, self)
    end
end

function M:GetIsAutoPlaying()

    return self.is_auto_playing
end

function M:OnPlayForward()
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:SetLastReplayBack(false)
    --观战状态下的回看限制范围
    if self.limit_record_idx ~= nil and self.record_idx == self.limit_record_idx then
        if self.event_idx >=  self.limit_event_idx then

            if not  replayModel:GetIsWatching() then
                --直接跳到结束
                local record_idx = self.record_idx
                local cur_room_data = replayModel:GetCurRoomData()
                local cur_hand_record = cur_room_data.handRecord[record_idx]
                local handEventRecord = cur_hand_record.handEventRecord
                local lastIndex = #handEventRecord
                local last_data = handEventRecord[lastIndex]
                self:OnChangeRoundIdx(self.record_idx,last_data.eventPos)
            end
            return
        end
    end

    if self.event_idx < self.event_count then
        self.event_idx = self.event_idx + 1
        local eventPos
        local handEventRecord = self.cur_hand_record.handEventRecord
        for i = self.event_idx, self.event_count do
            local event_data = handEventRecord[i]
            if event_data.eventType ~= EMjReplayEventType.GameStart then
                local event_name = event_type_to_event_name[event_data.eventType]
                if event_name == nil then
                    logError("event_name is nil eventType:%s", event_data.eventType)
                end

                if not event_data.isvr then
                    self:SetCurTime(event_data.startTime)
                    Event.Brocast(event_name, event_data.data, event_data.userId)
                end

                eventPos = event_data.eventPos

                if self.analyze_user_id then
                    --AI牌谱分析
                    if (event_data.userId == self.analyze_user_id and event_data.eventType == EMjReplayEventType.SendOtherAction) or event_data.eventType == EMjReplayEventType.ActionBrc or (event_data.eventType == EMjReplayEventType.SendCurrentAction) then
                        self.event_idx = i
                        break
                    else
                        self.event_idx = i
                    end
                else
                    if event_data.eventType == EMjReplayEventType.TaiwanBuHua or event_data.eventType == EMjReplayEventType.BleedRevokeLizhi or  event_data.eventType == EMjReplayEventType.BleedSwapEnd or event_data.eventType == EMjReplayEventType.ActionBrc or (event_data.eventType == EMjReplayEventType.SendCurrentAction) then
                        self.event_idx = i
                        break
                    else
                        self.event_idx = i
                    end
                end
            end
        end

        self:UpdateChongPaiTips()
        --通知UI更新当前巡数
        Event.Brocast(InternalEvt.update_event_idx, self.event_idx, eventPos)
    else
        if self.is_auto_playing then
            Event.Brocast(InternalEvt.replay_play_in_end)
        end
    end

    if self.event_idx >= self.event_count then
        if self.auto_play_cor ~= nil then
            coroutine.stop(self.auto_play_cor)
            self.auto_play_cor = nil
        end
    end
end

function M:OnPlayBack()
    if self.event_idx > 1 then
        self.event_idx = self.event_idx - 1
        local handEventRecord = self.cur_hand_record.handEventRecord
        local to_indx = self.event_idx
        for i = 1, to_indx do
            local event_data = handEventRecord[i]
            if event_data.eventType ~= EMjReplayEventType.GameStart then
                if self.analyze_user_id then
                    if (event_data.userId == self.analyze_user_id and event_data.eventType == EMjReplayEventType.SendOtherAction ) or  event_data.eventType == EMjReplayEventType.ActionBrc or (event_data.eventType == EMjReplayEventType.SendCurrentAction ) then

                        self.event_idx = i
                    end
                else
                    if event_data.eventType == EMjReplayEventType.ActionBrc or (event_data.eventType == EMjReplayEventType.SendCurrentAction ) then
                        self.event_idx = i
                    end

                    if event_data.eventType == EMjReplayEventType.BleedSwapEnd then
                        self.event_idx = i
                    end

                    if event_data.eventType == EMjReplayEventType.BleedRevokeLizhi then
                        self.event_idx = i
                    end

                    if event_data.eventType == EMjReplayEventType.TaiwanBuHua then
                        self.event_idx = i
                    end
                end

                if event_data.eventType == EMjReplayEventType.SeventeenChooseEnd then
                    self.event_idx = i + 1
                end
            end
        end

        local event_pos = handEventRecord[self.event_idx].eventPos

        self:OnChangeRoundIdx(self.record_idx, event_pos)
        --通知UI更新当前巡数
        Event.Brocast(InternalEvt.update_event_idx, self.event_idx, event_pos)
    end
end

--[[
    更新下当前的铳牌，只有玩家听牌之后才会有提示
]]
function M:UpdateChongPaiTips()
    local cur_setting = self.replayModel:GetCurSetting()
    local is_show_chong_tips = cur_setting[EMjSettingType.ShowChongCards]
    if not is_show_chong_tips then
        return
    end
    
   self:DoChongPaiTips(true)
end

function M:DoChongPaiTips(is_show_chong_tips)
    local cur_ting_list
    local has_ting_player = false
    for _, player in ipairs(self.gameTable.playerChairList) do
        local ting_list = player:GetTingList()
        if ting_list ~= nil and #ting_list > 0 then
            if cur_ting_list == nil then
                cur_ting_list = {}
            end
            for _, info in ipairs(ting_list) do
                cur_ting_list[info.ting_card] = true
                has_ting_player = true
            end
        end
    end

    if cur_ting_list ~= nil and has_ting_player then
        for _, player in ipairs(self.gameTable.playerChairList) do
            local private_show_tips = player.isShareHands or player.isLook
            for __, card in ipairs(player.privateList) do
                if cur_ting_list[card:GetRealFlag()] ~= nil then
                    card:ShowChongPaiTips(is_show_chong_tips)
                    card:UpdateChongPaiTips(private_show_tips)
                else
                    card:ShowChongPaiTips(false)
                end
            end

            for __, card in ipairs(player.discardList) do
                if cur_ting_list[card:GetRealFlag()] ~= nil then
                    card:ShowChongPaiTips(is_show_chong_tips,true)
                else
                    card:ShowChongPaiTips(false)
                end
            end

            for __, card in ipairs(player.northList) do
                if cur_ting_list[card:GetRealFlag()] ~= nil then
                    card:ShowChongPaiTips(is_show_chong_tips)
                    card:UpdateChongPaiTips(true)
                else
                    card:ShowChongPaiTips(false)
                end
            end

            for __, card in ipairs(player.publicList) do
                card:ShowChongPaiTips(false)
            end

            for _,item in pairs(player.groupList or {}) do
                for _,card in pairs(item.cards or {} ) do
                    if cur_ting_list[card:GetRealFlag()] ~= nil then
                        card:ShowChongPaiTips(is_show_chong_tips)
                        card:UpdateChongPaiTips(true)
                    else
                        card:ShowChongPaiTips(false)
                    end   
                end
            end
        end
    elseif is_show_chong_tips and cur_ting_list == nil then
        for _, player in ipairs(self.gameTable.playerChairList) do
            local private_show_tips = player.isShareHands or player.isLook
            for __, card in ipairs(player.privateList) do
                card:ShowChongPaiTips(false)
            end

            for __, card in ipairs(player.discardList) do
                card:ShowChongPaiTips(false)
            end

            for __, card in ipairs(player.northList) do
                card:ShowChongPaiTips(false)
            end

            for __, card in ipairs(player.publicList) do
                card:ShowChongPaiTips(false)
            end

            for _,item in pairs(player.groupList or {}) do
                for _,card in pairs(item.cards or {} ) do
                    card:ShowChongPaiTips(false)
                end
            end
        end
    end
end


function M:OnChangeLookChairID(is_change_chair)
    if self.is_play_real_time then
        --在实时播放状态下UI没有打开不会处理
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        local last_data = self.cur_hand_record.handEventRecord[self.event_idx]
        self:OnChangeRoundIdx(self.record_idx, last_data.eventPos,is_change_chair)
        --self:OnPlayInRealTime(true)
       
        if self.auto_update_timer ~= nil then
            self.auto_update_timer:Stop()
            self.auto_update_timer = nil
        end
        self.auto_update_timer = Timer.New(self.OnAutoUpdateTimer, 25, -1, false, self)
        self.auto_update_timer:Start()
        self:OnAutoPlaying(true)
        --self.componentOwner:UpdateLookChairId(replayModel:GetLookChairID())
    end
end

function M:OnUpdateReplaySet(setting_type, is_on)
    if setting_type == EMjSettingType.ShowHands then
        self.gameTable:SetIsShareHands(is_on)
        for _, player in ipairs(self.gameTable.playerChairList) do
            local private_show_tips = player.isShareHands or player.isLook
            for __, card in ipairs(player.privateList) do
                card:UpdateChongPaiTips(private_show_tips)
            end
            for __, card in ipairs(player.privateListSeventeen) do
                card:UpdateChongPaiTips(private_show_tips)
            end
        end
    elseif setting_type == EMjSettingType.ShowHeapCards then
        self.gameTable:ShowHeapCards(is_on)
    elseif setting_type == EMjSettingType.ShowAnim then
        self.gameReplay:DisableAnim(not is_on)
    elseif setting_type == EMjSettingType.ShowChongCards then
        self:DoChongPaiTips(is_on)
    elseif setting_type == EMjSettingType.ShowReplayView then
        if self.check_wait_timer ~= nil then
            self.check_wait_timer:Stop()
            self.check_wait_timer = nil
        end
        if is_on then
            UIHelper.ShowView(UIViewDef.GameWatch, self.select_chair_id, self.record_idx, self.event_idx)
            self:OnPlayInRealTime(false)
            self.componentOwner:OnChangeToRealTime(false)
            self.limit_record_idx = self.record_idx
            self.limit_event_idx = self.event_idx
        else
            UIHelper.HideView(UIViewDef.GameWatch)
            self.limit_record_idx = nil
            self.limit_event_idx = nil
            self:OnPlayInRealTime(true)
            self.componentOwner:OnChangeToRealTime(true)
        end
    end
end

function M:OnAutoUpdateTimer()
    if self.is_watching and self.cur_hand_record ~= nil and not self.replayModel:IsWatchEnd() and self.is_auto_playing then
        local handEventRecord = self.cur_hand_record.handEventRecord
        local last_event_type = handEventRecord[self.event_count].eventType
        if last_event_type ~= EMjReplayEventType.RoomEnd then
            self.replayModel:UpdateWatchRoomData()
        end
    end
end

function M:OnGetGameData(is_data_change, data, req_data)
    if is_data_change and self.is_auto_playing then
        local handEventRecord = self.cur_hand_record.handEventRecord
        self.event_count = #handEventRecord
        if self.last_event_type ~= EMjReplayEventType.GameEnd and self.auto_play_cor == nil and self.is_auto_playing and self.is_play_real_time then
            self:OnAutoPlaying(true)
        end
    end
end

function M:OnGameEndActionOver()

    if self.is_play_real_time then
        --直接继续播放下一局
        local record_count = #self.cur_room_data.handRecord
        if self.record_idx < record_count then
            local gameIdx, eventIdx, event_pos = self.replayModel:GetCurWatchEventIdx()
            log("OnGameEndActionOver gameIdx:%s,eventIdx:%s,event_pos:%s", gameIdx, eventIdx, event_pos)
            if gameIdx > self.record_idx then
                self.record_idx = self.record_idx + 1
                Event.Brocast(InternalEvt.replay_change_round_idx, self.record_idx, 0)
                Event.Brocast(InternalEvt.replay_auto_playing, true)
            else
                log("OnGameEndActionOver record_idx:%s, record_count:%s", self.record_idx, record_count)
                if (self.record_idx + 1) <= record_count then
                    --等待一段时间再播放
                    local wait_time = self.replayModel:GetWatchWaitTime(self.record_idx + 1)
                    log("OnGameEndActionOver wait_time:%s, record_idx", wait_time, self.record_idx + 1)
                    if wait_time > 0 then
                        self.check_wait_timer = Timer.New(function()
                            self.record_idx = self.record_idx + 1
                            Event.Brocast(InternalEvt.replay_change_round_idx, self.record_idx, 0)
                            Event.Brocast(InternalEvt.replay_auto_playing, true)
                            self.check_wait_timer = nil
                        end, wait_time, 1, false)
                        self.check_wait_timer:Start()
                    else
                        self.record_idx = self.record_idx + 1
                        Event.Brocast(InternalEvt.replay_change_round_idx, self.record_idx, 0)
                        Event.Brocast(InternalEvt.replay_auto_playing, true)
                    end
                else
                    --沒有拿到最新數據開啟定時器等
                    self.check_wait_timer = Timer.New(function()
                        self.check_wait_timer = nil
                        self:OnGameEndActionOver()
                    end, 5, 1, false)
                    self.check_wait_timer:Start()
                end
            end
        else
            if not self.replayModel:IsWatchEnd() then
                --沒有拿到最新數據開啟定時器等
                self.check_wait_timer = Timer.New(function()
                    self.check_wait_timer = nil
                    self:OnGameEndActionOver()
                end, 5, 1, false)
                self.check_wait_timer:Start()
            else
                log("OnGameEndActionOver watch end...")
            end
        end
    else
        Event.Brocast(InternalEvt.replay_game_end)
    end
end

function M:OnPlayInRealTime(b)
    self.is_play_real_time = b
    if b then
        if self.auto_update_timer ~= nil then
            self.auto_update_timer:Stop()
            self.auto_update_timer = nil
        end
        self.auto_update_timer = Timer.New(self.OnAutoUpdateTimer, 25, -1, false, self)
        self.auto_update_timer:Start()

        local gameIdx, eventIdx, event_pos = self.replayModel:GetCurWatchEventIdx()
        Event.Brocast(InternalEvt.replay_change_round_idx, gameIdx, event_pos)
        Event.Brocast(InternalEvt.replay_auto_playing, true)
    else
        Event.Brocast(InternalEvt.chat_stop_all)
        if self.auto_update_timer ~= nil then
            self.auto_update_timer:Stop()
            self.auto_update_timer = nil
        end
        if self.auto_play_cor ~= nil then
            coroutine.stop(self.auto_play_cor)
            self.auto_play_cor = nil
        end
    end
end

function M:OnReplayAnalyzeEnter(userId)

    if userId then
        self.analyze_user_id = userId
    end
end

return M