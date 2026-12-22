--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/7/14 17:12:03
    Comment: 回看model，包括观战和牌谱
]]
---@class ReplayModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.readPaiPuList = "readPaiPuList"
NetEvt.readOnlineRoom = "readOnlineRoom"
NetEvt.collectPaiPu = "collectPaiPu"
NetEvt.updateCollectInfo = "updateCollectInfo"
NetEvt.getRoomData = "getRoomData"
NetEvt.getGameData = "getGameData"
NetEvt.readCollectRoom = "readCollectRoom"
NetEvt.readAILogData = "readAILogData"
NetEvt.readCollectBriefInfo = "readCollectBriefInfo"
---AI牌谱
NetEvt.aiPaiPuAnalysisDetail = "aiPaiPuAnalysisDetail"
NetEvt.paiPuShow = "paiPuShow"

--ReplayComponent 通知UI更新round 信息
InternalEvt.update_event_idx = "update_event_idx"
InternalEvt.replay_game_end = "replay_game_end"
InternalEvt.replay_to_limit_pos = "replay_to_limit_pos"

InternalEvt.replay_change_look_chair_id = "replay_change_look_chair_id"
InternalEvt.update_replay_set = "update_replay_set"
InternalEvt.check_room_state = "check_room_state"

--外部调用事件
InternalEvt.replay_next_step = "replay_next_step"
InternalEvt.replay_pre_step = "replay_pre_step"
InternalEvt.replay_next_round = "replay_next_round"
InternalEvt.replay_pre_round = "replay_pre_round"
InternalEvt.replay_play = "replay_play"
InternalEvt.replay_stop = "replay_stop"
InternalEvt.replay_showpaishan = "replay_showpaishan"
InternalEvt.replay_showhandcard = "replay_showhandcard"
InternalEvt.replay_restart = "replay_restart"
InternalEvt.replay_showrestartbtn = "replay_showrestartbtn"
InternalEvt.getreplayview = "getreplayview"
InternalEvt.ongetreplayview = "ongetreplayview"
InternalEvt.cur_game_end = "cur_game_end"
InternalEvt.on_eventIdx_change = "on_eventIdx_change"
InternalEvt.on_curroom_init = "on_curroom_init"
InternalEvt.room_load_finish = "room_load_finish"
InternalEvt.yiman_load_finish = "yiman_load_finish"
InternalEvt.yiman_camera_enabled_change = "yiman_camera_enabled_change"
InternalEvt.yiman_hide_view = "yiman_hide_view"
--AI牌谱进入
InternalEvt.replay_analyze_enter = "replay_analyze_enter"
InternalEvt.refersh_paipu_list = "refersh_paipu_list"



--[[
    观战显示的延迟时间
]]
local REPLAY_DELAY_TIME = 300

local _instance
--初始化
function M:Init()
    _instance = self
    self:ResetReplaySet()
    self.ai_log_data = {}
    self.analyze_user_id = nil
    self.cache_log_info = nil
    self.cache_game_infos = {}
    self.watchSet = {
        [EMjSettingType.ShowHands] = false,
        [EMjSettingType.ShowChongCards] = true,
        [EMjSettingType.ShowReplayView] = true,
    }
end

--清理
function M:Release()
    _instance = nil
end

--test
function M:GetRSP()
    return RSP
end

--公用方法
--%@modle_public_fun
function M:ResetReplaySet()
    --读取设置
    local show_hand_set = csharp.PlayerPrefs.GetInt(PrefsKey.replay_show_hand_setting, 1)
    local show_chong_cards_set = csharp.PlayerPrefs.GetInt(PrefsKey.replay_show_chong_cards_setting, 1)
    local show_heap_cards_set = csharp.PlayerPrefs.GetInt(PrefsKey.replay_show_heap_cards_setting, 0)
    local show_anim_set = csharp.PlayerPrefs.GetInt(PrefsKey.replay_show_anim_setting, 1)
    local hide_name_set = csharp.PlayerPrefs.GetInt(PrefsKey.replay_hide_name_setting, 0)
    local show_ting_card_state_set = csharp.PlayerPrefs.GetInt(PrefsKey.replay_show_ting_card_state_setting, 1)
    
    self.replaySet = {
        [EMjSettingType.ShowHands] = show_hand_set == 1,
        [EMjSettingType.ShowChongCards] = show_chong_cards_set == 1,
        [EMjSettingType.ShowHeapCards] = show_heap_cards_set == 1,
        [EMjSettingType.ShowAnim] = show_anim_set == 1,
        [EMjSettingType.HideName] = hide_name_set == 1,
        [EMjSettingType.ShowTingCardState] = show_ting_card_state_set == 1,
    }
end

--刷新本地设置
function M:RefreshLocalReplaySetting(setting_type,isOn)
    local set_val = isOn and 1 or 0
    local key = nil
    if setting_type == EMjSettingType.ShowHands then
       key = PrefsKey.replay_show_hand_setting
    elseif setting_type == EMjSettingType.ShowChongCards then
        key = PrefsKey.replay_show_chong_cards_setting
    elseif setting_type == EMjSettingType.ShowHeapCards then
        key = PrefsKey.replay_show_heap_cards_setting
    elseif setting_type == EMjSettingType.ShowAnim then
        key = PrefsKey.replay_show_anim_setting
    elseif setting_type == EMjSettingType.HideName then
        key = PrefsKey.replay_hide_name_setting
    elseif setting_type == EMjSettingType.ShowTingCardState then
        key = PrefsKey.replay_show_ting_card_state_setting
    end

    if key then
        csharp.PlayerPrefs.SetInt(key,set_val)
    end
end

function M:GetReplaySet()
    return self.replaySet
end

function M:GetWatchSet()
    return self.watchSet
end

function M:GetLookChairID()
    return self.look_chair_id
end

function M:SetLookChairID(chair_id)
    self.look_chair_id = chair_id
end

function M:GetIsWatching()
    return self.is_watching
end

function M:SetIsWatching(b)
    self.is_watching = b
end

function M:IsWatchEnd()
    return self.is_watch_end
end

function M:GetCurSetting()
    if self.is_watching or CommonHelper.IsWatchingWindow() then
        return self.watchSet
    else
        return self.replaySet
    end
end

function M:ResetSetting()
    self.watchSet = {
        [EMjSettingType.ShowHands] = false,
        [EMjSettingType.ShowChongCards] = true,
        [EMjSettingType.ShowReplayView] = false,
        [EMjSettingType.ShowTingCardState] = true,
    }
    self:ResetReplaySet()
end

function M:ResetPaiPuData()
    self.pai_pu_list_data = {}
    self.filter_pai_pu_list_data = {}
    self.load_pai_pu_infos = {}
end

function M:IsHideName()
    if self.is_watching then
        return false
    end

    return self.replaySet[EMjSettingType.HideName]
end

function M:SetViewPaiPuData(data)
    self.view_pai_pu_data = data
end

function M:GetPaiPuViewData()
    return self.view_pai_pu_data
end

--获取牌谱收藏信息，--仅仅是数量
function M:GetLogCollectionInfo()
    return  self.log_collection_data 
end

function M:GetBefSelectMenuInfo()
    return self.bef_selct_menu_info
end

function M:SetBefSelectMenuInfo(info)
    self.bef_selct_menu_info = info
end

--是否可切换视角
function M:SetCanChangeLook(flag)
    self.can_change_look = flag
end

function M:GetCanChangeLook()

    if self.can_change_look == nil then
       return true
    end
    return self.can_change_look
end

function M:GetAiLogData(room_id)
    local data = self.ai_log_data[room_id]
    return data
end

function M:SetAnalyzeUserId(user_id)
    self.analyze_user_id = user_id
end

function M:GetAnalyzeUserId()
    return self.analyze_user_id 
end

function M:GetIsAiAnalyzeLog()
    return self.analyze_user_id ~= nil
end

---获取对局中所有玩家装备的装饰品 角色 皮肤 角色音效 表情 桌框 桌布 立直音乐 背景音乐
function M:GetAllPlayersEquips()
    local cur_room_data = self.cur_room_data;
    local enter_room_data = cur_room_data.handRecord[1]

    local mustLoads = {};
    local notImportantLoads = {};
    local roleSkill = {};
    if enter_room_data == nil then
        logError("ReplayModel GetAllPlayersEquips Error")
        return mustLoads, notImportantLoads,roleSkill;
    end
    local tablecloth_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.Tablecloth)
    if tablecloth_id == nil then
        tablecloth_id = 15001
    end

    local table_edge_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.TableEdge)
    if table_edge_id == nil then
        table_edge_id = 36001
    end
    if mustLoads[EResType.DeskTexture] == nil  then
        mustLoads[EResType.DeskTexture] = {};
    end
    if mustLoads[EResType.DeskEdge] == nil  then
        mustLoads[EResType.DeskEdge] = {};
    end
    mustLoads[EResType.DeskTexture][tablecloth_id] = tablecloth_id;--桌布
    mustLoads[EResType.DeskEdge][table_edge_id] = table_edge_id;--桌框

    for i,playerData in pairs(enter_room_data.players or {}) do
        local userData = playerData
        if notImportantLoads[EResType.Audios] == nil then
            notImportantLoads[EResType.Audios] = {};
        end
        if notImportantLoads[EResType.Audio] == nil  then
            notImportantLoads[EResType.Audio] = {};
        end
        if notImportantLoads[EResType.Icon_Gif] == nil  then
            notImportantLoads[EResType.Icon_Gif] = {};
        end
        local skillRes = CommonHelper.GetSkillSpineResName(userData.roleID,userData.skinID, userData.model);
        if not CommonHelper.CheckRoleSpineExist(skillRes,false) then
            roleSkill[skillRes] = skillRes;
        end
        local path = SoundManager.GetRoleAudioPathAndName(userData.roleID,userData.skinID, userData.model,EMjActionType.ActionChiHu,userData.voiceModel)
        notImportantLoads[EResType.Audios][userData.roleID] = path--角色语音
        notImportantLoads[EResType.Icon_Gif][userData.roleID] = userData.roleID--角色表情
        notImportantLoads[EResType.Audio][userData.riichiMusicId] = userData.riichiMusicId--立直音乐
    end
    return mustLoads, notImportantLoads,roleSkill;
end

function M:InitGameDataAccordingRichi()
    
    local cur_room_data = self.cur_room_data
    if cur_room_data == nil then
        return
    end

    if self.analyze_user_id then
        local hand_records = cur_room_data.handRecord
        for record_idx = 1,#hand_records do
            local cur_hand_record = hand_records[record_idx]
            local handEventRecord = cur_hand_record.handEventRecord
            for event_idx = 1, #handEventRecord do
                local event_data = handEventRecord[event_idx]
                if event_data.userId == self.analyze_user_id then
                    if event_data.data.is_li_zhi and event_data.isvr == nil then
                        local copy_event_data = event_data
                        local data = TableUtil.CloneTable(copy_event_data)
                        data.isvr = true --虚构的数据
                        table.insert(handEventRecord,event_idx,data)
                        break
                    end
                end
            end
        end
    end

end

function M:SetCacheLogInfo(info)
    self.cache_log_info = info
end

function M:GetCacheLogInfo()
    return self.cache_log_info
end

--[[
    不限制都为0
    classifyID:比赛为房间id（字符串）,其他不用传
    matchID:大奖赛 匹配ID  其他玩法可不传
]]

function M:readPaiPuList(params)
    local data = {
        startTime       = params.startTime    or 0,
        endTime         = params.endTime      or 0,
        gamePlay        = params.gamePlay     or nil,
        classifyID      = params.classifyID   or nil,
        skip            = params.skip         or 0,
        limit           = params.limit,
        isSelf          = params.isSelf,                 --是否自建赛里面查看牌谱（或者大奖赛里面查看牌谱）
        matchID         = params.matchID,                --官方赛单轮比赛的matchID
        stageType       = params.stageType,              --段位赛场次类型 0 为所有
        matchType       = params.matchType,              --大会战比赛类型 0 为所有
        playerCount     = params.playerCount,            --人数
        isAiAnalysis    = params.isAiAnalysis  or false, --是否AI分析
        stageTypeList   = params.stageTypeList,
        gamePlayList    = params.gamePlayList,           -- 游戏玩法类型列表
        roundList       = params.roundList,              -- 回合
        rankList        = params.rankList,               -- 名次
        playerCountList = params.playerCountList,        
        huSizeType      = params.huSizeType,             -- 胡牌大小类型
        gameModeList    = params.gameModeList,           --游戏模式列表
        matchTypeList   = params.matchTypeList,          --
        filter          = params.filter,
        classType       = params.classType,              --大分类
    }

    if params.classType == nil then
        
        logError("readPaiPuList  params.classType is nill!!")
    end


    HttpUtil.MjGamePost("record/readPaiPuList", data, RSP.readPaiPuList, data)
end

function M:collectPaiPu(paiPuId, isCancel, remark)
    local data = {paiPuId = paiPuId, isCancel = isCancel, remark = remark}
    HttpUtil.MjGamePost("record/collectPaiPu", data, RSP.collectPaiPu, data, true)
end

function M:updateCollectInfo(paiPuId, remark)
    local data = {paiPuId = paiPuId, isCancel = false, remark = remark}
    HttpUtil.MjGamePost("record/updateCollectInfo", data, RSP.updateCollectInfo, data, true)
end

--[[
    isStageMax:是否以獲取最高段位
]]
function M:readOnlineRoom(gamePlay, playerCount, stageType, round, classifyID, matchType, isStageMax,friend)
    local data = {gamePlay = gamePlay, playerCount = playerCount, stageType = stageType, round = round, classifyID = classifyID, matchType = matchType, isStageMax = isStageMax , friend = friend}
    HttpUtil.MjGamePost("record/readOnlineRoom", data, RSP.readOnlineRoom, data, true)
end

function M:getRoomData(isObserve,keyValue,handID,analyzeUserId)
    local look_chair_at = nil
    local send_val = keyValue
    local atIndex = string.find(keyValue, "@")
    if atIndex then
        local extracted = string.sub(keyValue, 1, atIndex - 1)
        send_val = extracted
        local extracted_seat = string.match(keyValue,"@(%d+)")
        if extracted_seat then
            look_chair_at = tonumber(extracted_seat)
        end
    end
    local data = {isObserve = isObserve, keyValue = send_val,handID = handID}
    local data2 = {isObserve = isObserve, keyValue = send_val,handID = handID,look_chair_at = look_chair_at,analyze_user_id = analyzeUserId}
    HttpUtil.MjGamePost("record/getRoomData", data, RSP.getRoomData, data2, true)
end

function M:getGameData(roomId, eventStartPos)
    local data = {roomId = roomId, eventStartPos = eventStartPos}
    HttpUtil.MjGamePost("record/getGameData", data, RSP.getGameData, data, true)
end

function M:readCollectRoom()
    local data = {isCollect = true}
    HttpUtil.MjGamePost("record/readPaiPuList", data, RSP.readPaiPuList, data)
end

function M:readAILogData(startTime,endTime,skip,limit)
    local data = {isAiAnalysis = true,startTime = startTime, endTime = endTime,skip = skip, limit = limit}
    HttpUtil.MjGamePost("record/readPaiPuList", data, RSP.readPaiPuList, data)
end

function M:readCollectBriefInfo()
    HttpUtil.MjGamePost("record/readCollectBriefInfo", nil, RSP.readCollectBriefInfo, nil, true)
end

function M:aiPaiPuAnalysisDetail(roomID,userID)
    local data = {roomID = roomID,userID = userID}
    HttpUtil.MjGamePost("record/aiPaiPuAnalysisDetail", data, RSP.aiPaiPuAnalysisDetail, data, true)
end

function M:paiPuShow(roomID,paiPuId)
    local data = {roomID = roomID,paiPuId = paiPuId}
    HttpUtil.MjGamePost("record/paiPuShow", data, RSP.paiPuShow, data)
end

function M:UpdateWatchRoomData()
    if self.is_watch_end then
        logWarn("UpdateWatchRoomData is_watch_end")
        return
    end
    local online_room_data = self.online_room_data
    if online_room_data == nil then
        logError("UpdateWatchRoomData online_room_data is nil")
        return
    end

    local cur_room_data = self.cur_room_data
    if cur_room_data == nil then
        logError("UpdateWatchRoomData cur_room_data is nil")
        return
    end

    self.last_event_pos = 0
    if cur_room_data.handRecord ~= nil then
        local last_handRecord = cur_room_data.handRecord[#cur_room_data.handRecord]
        if last_handRecord.handEventRecord ~= nil then
            local last_event_data = last_handRecord.handEventRecord[#last_handRecord.handEventRecord]
            self.last_event_pos = last_event_data.eventPos + 1
            if last_event_data.eventType == EMjReplayEventType.RoomEnd then
                --本局观战已经打完
                self.is_watch_end = true
                return
            end
        end
    else
        logError("handRecord == nil %s", TableUtil.ToString(cur_room_data))
        return
    end

    self:getGameData(cur_room_data.roomId, self.last_event_pos)
end

function M:GetPaiPuListData(classType)
    if self.pai_pu_list_data == nil then
        return
    end
    return self.pai_pu_list_data[classType]
end

function M:GetFilterPaiPuListData(class_type)
    return self.filter_pai_pu_list_data[class_type]
end

function M:IsLoadPaiPuOver(classType)
    if self.load_pai_pu_infos == nil then
        return false
    end

    return self.load_pai_pu_infos[classType]
end

function M:GetCollectListData()
    return self.collect_list_data
end

function M:GetAILogPaipuData()
    return self.ailog_list_data
end

function M:GetAILogFilterPaipuData()
    return self.filter_aipaipu_data
end

function M:GetAIPaiPuOver()
    return self.aiPaiPuOver
end


function M:GetOnlineRoomData()
    return self.online_room_data
end

function M:GetPaiPuData(paiPuId)
    for _, pai_pu_data in ipairs(self.pai_pu_list_data) do
        if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
            return pai_pu_data
        end
    end 

    if self.collect_list_data ~= nil then
        for _, pai_pu_data in ipairs(self.collect_list_data) do
            if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                return pai_pu_data
            end
        end 
    end
end

function M:GetCurRoomData()
    return self.cur_room_data
end

function M:GetRoomID()
    return self.cur_room_data.roomId
end

function M:SetCurPaiPuID(paiPuId)
    self.cur_paipu_id = paiPuId
end

function M:SetLastReplayBack(isBack)
    self.last_is_replay_back = isBack
end

function M:GetLastReplayBack()
    return self.last_is_replay_back
end

--[[
    初始化數據，記錄一些前端需要的數據
]]
function M:InitRoomData(cur_room_data)
    --将data数据decode
    for _, record_data in ipairs(cur_room_data.handRecord) do
        local pre_out_card_uid
        if record_data.symbolEventRecord then
            for __, event_data in ipairs(record_data.symbolEventRecord) do
                event_data.startTime = event_data.startTime / 1000
                event_data.isPlayEnd = false
            end
        end

        for __, event_data in ipairs(record_data.handEventRecord) do
            event_data.data = Json.decode(event_data.data)
            event_data.startTime = event_data.startTime / 1000
            local eventType = event_data.eventType
            if eventType == EMjReplayEventType.GameEnd then
      
                record_data.game_end_data = event_data.data
            elseif eventType == EMjReplayEventType.GameStart then
                record_data.game_start_data = event_data.data
            elseif eventType == EMjReplayEventType.TaiwanBuHua then
                pre_out_card_uid = event_data.data.user_id
            elseif eventType == EMjReplayEventType.ActionBrc then
                if event_data.data.action == EMjActionType.ActionOutCard then
                    pre_out_card_uid = event_data.data.user_id
                elseif event_data.data.action == EMjActionType.ActionBuHua then
                    pre_out_card_uid = event_data.data.user_id
                elseif event_data.data.action == EMjActionType.ActionPullNorth then
                        pre_out_card_uid = event_data.data.user_id
                elseif event_data.data.action == EMjActionType.ActionAnGang or event_data.data.action == EMjActionType.ActionBuGang then
                    --抢杠
                    pre_out_card_uid = event_data.data.user_id
                elseif event_data.data.action == EMjActionType.ActionChiHu then
                    record_data.fangchong_uid = pre_out_card_uid
                elseif event_data.data.action == EMjActionType.ActionQiangHuaHu then
                    record_data.fangchong_uid = pre_out_card_uid
                end
            end
        end

        if record_data.user_id_to_chair_id  == nil then
            local user_id_to_chair_id = {}
            for _, player in ipairs(record_data.players) do
                if player.position == record_data.game_start_data.dealer_pos then
                    record_data.banker = player
                    record_data.banker_user_id = player.userId
                end
                user_id_to_chair_id[player.userId] = player.position + 1
            end
            record_data.user_id_to_chair_id = user_id_to_chair_id
        end

        local bleed_hu_list = {}
        record_data.bleed_hu_list = nil
        for __, event_data in ipairs(record_data.handEventRecord) do
            local eventType = event_data.eventType
            if eventType == EMjReplayEventType.BleedUserHu then
                local insert_data = event_data.data
                insert_data.eventPos = event_data.eventPos       
                table.insert(bleed_hu_list,insert_data)
            end
        end

        record_data.bleed_hu_list = bleed_hu_list
    end
end

function M:InitRecordData(record_data)
    local pre_out_card_uid
    for __, event_data in ipairs(record_data.handEventRecord) do
        local eventType = event_data.eventType
        if eventType == EMjReplayEventType.GameEnd then
            record_data.game_end_data = event_data.data
        elseif eventType == EMjReplayEventType.GameStart then
            record_data.game_start_data = event_data.data
        elseif eventType == EMjReplayEventType.ActionBrc then
            if event_data.data.action == EMjActionType.ActionOutCard then
                pre_out_card_uid = event_data.data.user_id
            elseif event_data.data.action == EMjActionType.ActionChiHu then
                record_data.fangchong_uid = pre_out_card_uid
            end
        end
    end

    if record_data.user_id_to_chair_id == nil then
        local user_id_to_chair_id = {}
        for _, player in ipairs(record_data.players) do
            if player.position == record_data.game_start_data.dealer_pos then
                record_data.banker = player
                record_data.banker_user_id = player.userId
            end
            user_id_to_chair_id[player.userId] = player.position + 1
        end
        record_data.user_id_to_chair_id = user_id_to_chair_id
    end
end

--[[
    当前观看时跳转到的位置
]]
function M:GetCurWatchEventIdx()
    local cur_room_data = self.cur_room_data
    if cur_room_data == nil then
        logError("GetCurWatchIdx cur_room_data is nil")
        return
    end
    
    if not self.is_watching then
        logError("GetCurWatchIdx not in watching")
        return
    end
    local elapse_time = Time.realtimeSinceStartup - cur_room_data.recv_time
    local svr_time = cur_room_data.nowTime + elapse_time
    local replay_end_time = svr_time - REPLAY_DELAY_TIME
    local last_handRecord = cur_room_data.handRecord[#cur_room_data.handRecord]
    local gameIdx = 1
    local eventIdx = 1
    local event_pos = 0
    --判断是否有暂停(只用关注最后一次暂停)
    local pause_event_data
    local pause_revert_data
    local last_event_data
    local swap_event_data = {}
    for _, record_data in ipairs(cur_room_data.handRecord) do
        for __, event_data in ipairs(record_data.handEventRecord) do
            if event_data.eventType == EMjReplayEventType.Pause then
                if event_data.data.IsPause then
                    pause_event_data = event_data
                    pause_revert_data = nil
                else
                    pause_revert_data = event_data
                end
            elseif event_data.eventType == EMjReplayEventType.RoomEnd then
                pause_event_data = nil
                pause_revert_data = nil
            end
            last_event_data = event_data
        end
    end

    if pause_revert_data ~= nil then
        local revert_delta_t = last_event_data.startTime - pause_revert_data.startTime
        if revert_delta_t > 0 and revert_delta_t < REPLAY_DELAY_TIME then
            local move_forward_t = REPLAY_DELAY_TIME - revert_delta_t
            replay_end_time = replay_end_time - move_forward_t
        end
    else
        if pause_event_data ~= nil then
            --没有收到恢复的时间，则从暂停开始前5分钟开始播放
            replay_end_time = pause_event_data.startTime - REPLAY_DELAY_TIME
        end
    end

    for _, record_data in ipairs(cur_room_data.handRecord) do
        local is_break
        for __, event_data in ipairs(record_data.handEventRecord) do
            if event_data.startTime <= replay_end_time then
                eventIdx = __
                gameIdx = _
                event_pos = event_data.eventPos
            else
                is_break = true
                break
            end
        end
        if is_break then
            break
        end
    end

    return gameIdx, eventIdx, event_pos
end

function M:GetWatchWaitTime(gameIdx)
    local cur_room_data = self.cur_room_data
    if cur_room_data == nil then
        logError("GetWatchWaitTime cur_room_data is nil")
        return
    end
    
    if not self.is_watching then
        logError("GetWatchWaitTime not in watching")
        return
    end
    if gameIdx > #cur_room_data.handRecord or gameIdx <= 0 then
        logError("GetWatchWaitTime gameIdx:%s, %s", gameIdx, #cur_room_data.handRecord)
        return
    end

    local elapse_time = Time.realtimeSinceStartup - cur_room_data.recv_time
    local svr_time = cur_room_data.nowTime + elapse_time
    local replay_end_time = svr_time - REPLAY_DELAY_TIME
    local cur_handRecord = cur_room_data.handRecord[gameIdx]
    local wait_time = cur_handRecord.handEventRecord[1].startTime - replay_end_time
    log("GetWatchWaitTime wait_time:%s", wait_time)
    return wait_time
end

function M:SetCurRoundIdx(idx)

    self.cur_round_idx = idx
end

function M:GetCurRoundIdx()

    return self.cur_round_idx
end

function M:GetCurPauseTime(record_idx, event_idx)
    local cur_room_data = self.cur_room_data
    if cur_room_data == nil then
        logError("GetCurPauseTime cur_room_data is nil")
        return 0
    end
    
    if not self.is_watching then
        logError("GetCurPauseTime not in watching")
        return 0
    end
    local elapse_time = Time.realtimeSinceStartup - cur_room_data.recv_time
    local svr_time = cur_room_data.nowTime + elapse_time
    --判断是否有暂停(只用关注最后一次暂停)
    local pause_event_data
    local pause_revert_data
    --记录上次寻找的位置，下次直接从这里开始
    local last_record_idx = record_idx
    local last_event_idx = event_idx
    local is_room_end = false
    for idx = record_idx, #cur_room_data.handRecord do
        local record_data = cur_room_data.handRecord[idx]
        for __, event_data in ipairs(record_data.handEventRecord) do
            if (idx ~= record_idx) or (event_idx == nil or event_idx <= __) then
                if event_data.eventType == EMjReplayEventType.Pause then
                    if event_data.data.IsPause then
                        pause_event_data = event_data
                        pause_revert_data = nil
                    else
                        pause_revert_data = event_data
                    end
                elseif event_data.eventType == EMjReplayEventType.RoomEnd then
                    pause_event_data = nil
                    pause_revert_data = nil
                    is_room_end = true
                end
                last_record_idx = idx
                last_event_idx = __
            end
        end
    end
    local revert_delta_t = 0
    if pause_revert_data ~= nil then
        revert_delta_t =  (pause_revert_data.startTime - REPLAY_DELAY_TIME) - svr_time
    else
        if pause_event_data ~= nil then
            --没有收到恢复的时间，则从暂停开始前5分钟开始播放
            revert_delta_t = (pause_event_data.startTime - REPLAY_DELAY_TIME) - svr_time
        end
    end

    return revert_delta_t, pause_event_data, pause_revert_data, last_record_idx, last_event_idx, is_room_end
end


function M:ChangeAILogFlag(data)
    local roomID = data.roomID
    if self.pai_pu_list_data ~= nil then
        for __, list_data in pairs(self.pai_pu_list_data) do
            for _, pai_pu_data in ipairs(list_data) do
                if pai_pu_data.roomID == roomID then
                    pai_pu_data.isAiAnalysis = true

                    for k,item in pairs(pai_pu_data.players  or {}) do
                        if data.starMap then
                            local star = data.starMap[tostring(item.userId)]
                            if star then
                                item.aiAnalysisStar = star
                            end
                        end
                    end

                    break
                end
            end
        end
    end

    if self.filter_pai_pu_list_data ~= nil then
        for _, list in pairs(self.filter_pai_pu_list_data) do
            for _,pai_pu_data in pairs(list or {}) do
                if pai_pu_data.roomID == roomID then
                    pai_pu_data.isAiAnalysis = true

                    for k,item in pairs(pai_pu_data.players  or {}) do
                        if data.starMap then
                            local star = data.starMap[tostring(item.userId)]
                            if star then
                                item.aiAnalysisStar = star
                            end
                        end
                    end
                    break
                end
            end
        end
    end
    if self.collect_list_data ~= nil then
        for _, pai_pu_data in ipairs(self.collect_list_data) do
            if pai_pu_data.roomID == roomID then
                pai_pu_data.isAiAnalysis = true

                for k,item in pairs(pai_pu_data.players  or {}) do
                    if data.starMap then
                        local star = data.starMap[tostring(item.userId)]
                        if star then
                            item.aiAnalysisStar = star
                        end
                    end
                end
                break
            end
        end
    end
end

--获取牌谱详细信息
function M:GetGameInfo(roomId,paiPuId)
    local key = roomId.."_"..paiPuId
    local data = self.cache_game_infos[key]
    return data
end

--region--------------------------RSP----------------------
function RSP.readPaiPuList(ret_data, req_data)
    local self = _instance
    if self ~= nil then
        if self.pai_pu_list_data == nil then
            self.pai_pu_list_data = {}
        end
        if self.load_pai_pu_infos == nil then
            self.load_pai_pu_infos = {}
        end

       if req_data.isCollect then
            RSP.readCollectRoom(ret_data,req_data)
            return
       elseif req_data.isAiAnalysis then
           RSP.readAILogData(ret_data,req_data)
           return
        else

            if not (req_data.filter) then --非筛选的

                local classType = req_data.classType
                local cur_list_data = self.pai_pu_list_data[classType]
                if cur_list_data == nil or req_data.skip == 0 or req_data.skip == nil then
                    cur_list_data = ret_data.data
                    self.pai_pu_list_data[classType] = cur_list_data
               
                else
                    for _, item_data in ipairs(ret_data.data) do
                        table.insert(cur_list_data, item_data)
                    end
                end

                if req_data.limit ~= nil then
                    self.load_pai_pu_infos[classType] = req_data.limit > #ret_data.data
                else
                    self.load_pai_pu_infos[classType] = true
                end
            else
                local classType = req_data.classType
                if self.filter_pai_pu_list_data[classType] == nil then
                    self.filter_pai_pu_list_data[classType] = {}
                end

                if req_data.skip <= 0 then
                    self.filter_pai_pu_list_data[classType] = ret_data.data
                else
                    for k,v in pairs(ret_data.data or {}) do
                        table.insert(self.filter_pai_pu_list_data[classType],v)
                    end
                end
            end
        end
    end

    Event.Brocast(NetEvt.readPaiPuList, ret_data.data, req_data)
end

function RSP.collectPaiPu(ret_data, req_data)
    local self = _instance
    if GameModules.CheckHttpCode(ret_data, false) then
        local paiPuId = req_data.paiPuId
        if self.pai_pu_list_data ~= nil then
            for __, list_data in pairs(self.pai_pu_list_data) do
                for _, pai_pu_data in ipairs(list_data) do
                    if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                        pai_pu_data.isCollect = not req_data.isCancel
                        pai_pu_data.remark = req_data.remark
                        break
                    end
                end 
            end
        end
        if self.filter_pai_pu_list_data ~= nil then
            for _, list in pairs(self.filter_pai_pu_list_data) do
                for _,pai_pu_data in pairs(list or {}) do
                    if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                        pai_pu_data.isCollect = not req_data.isCancel
                        pai_pu_data.remark = req_data.remark
                        break
                    end
                end
            end 
        end

        if self.ailog_list_data ~= nil then
            for _, pai_pu_data in pairs(self.ailog_list_data) do
                if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                    pai_pu_data.isCollect = not req_data.isCancel
                    pai_pu_data.remark = req_data.remark
                    break
                end
            end
        end
        
        if self.filter_aipaipu_data ~= nil then
            for _, pai_pu_data in ipairs(self.filter_aipaipu_data) do
                if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                    pai_pu_data.isCollect = not req_data.isCancel
                    pai_pu_data.remark = req_data.remark
                    break
                end
            end
        end
    
        if self.collect_list_data ~= nil then
            for _, pai_pu_data in ipairs(self.collect_list_data) do
                if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                    pai_pu_data.isCollect = not req_data.isCancel
                    pai_pu_data.remark = req_data.remark
                    if req_data.isCancel then
                        table.remove(self.collect_list_data, _)
                    end
                    break
                end
            end 
        end
        
        if self.log_collection_data ~= nil then
            local curNum = self.log_collection_data.curNum
            if req_data.isCancel then
                self.log_collection_data.curNum = curNum - 1
            else
                self.log_collection_data.curNum = curNum + 1
            end
        end
        
        Event.Brocast(NetEvt.collectPaiPu, req_data)
        if req_data.isCancel then
            CommonHelper.ShowTips(i18NStr.COLLECT_CANCEL_SUCC)
        else
            CommonHelper.ShowTips(i18NStr.COLLECT_SUCC)
        end
    
        if not req_data.isCancel then
            GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.BookMark)
        end
    else
        if ret_data.code == ErrorCode.ErrCollectReachUpper then
            -- 抱歉，牌谱收藏数量已达上限
            UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.COLLECT_LOG_VIEW_LIMIT, function()
                --do someting
            end,nil,nil,nil,nil,false,true)
        else
            GameModules.CommonHelper.ShowTips(i18NStr["error_code_"..ret_data.code])
        end
    end
end

function RSP.updateCollectInfo(ret_data, req_data)
    local self = _instance
    if GameModules.CheckHttpCode(ret_data, true) then
        local paiPuId = req_data.paiPuId
        for __, list_data in pairs(self.pai_pu_list_data) do
            for _, pai_pu_data in ipairs(list_data) do
                if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                    pai_pu_data.remark = req_data.remark
                    break
                end
            end 
        end

        if self.filter_pai_pu_list_data ~= nil then
            for _, list in pairs(self.filter_pai_pu_list_data) do
                for _,pai_pu_data in pairs(list or {}) do
                    if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                        pai_pu_data.isCollect = not req_data.isCancel
                        pai_pu_data.remark = req_data.remark
                        break
                    end
                end
            end 
        end

        if self.ailog_list_data ~= nil then
            for _, pai_pu_data in pairs(self.ailog_list_data) do
                if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                    pai_pu_data.remark = req_data.remark
                    break
                end
            end
        end

        if self.filter_aipaipu_data ~= nil then
            for _, pai_pu_data in ipairs(self.filter_aipaipu_data) do
                if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                    pai_pu_data.isCollect = not req_data.isCancel
                    pai_pu_data.remark = req_data.remark
                    break
                end
            end
        end
    
        if self.collect_list_data ~= nil then
            for _, pai_pu_data in ipairs(self.collect_list_data) do
                if pai_pu_data.paiPuId == paiPuId or pai_pu_data.paiPuNotId == paiPuId then
                    pai_pu_data.remark = req_data.remark
                    break
                end
            end 
        end
        Event.Brocast(NetEvt.updateCollectInfo, req_data)
    end
end

function RSP.readOnlineRoom(ret_data, req_data)
    local self = _instance
    if GameModules.CheckHttpCode(ret_data, true) then
        self.online_room_data = ret_data.data
        -- local options = {}
        -- options.stage_type = req_data.stageType
        -- options.round = req_data.round
        -- options.player_count = req_data.playerCount
        -- options.init_points = ret_data.data.initPoints
        -- options.gameplay = ret_data.data.gamePlay
        -- self.cur_online_options = options
        --记录下收到的时间
        if ret_data.data ~= nil then
            for _, online_room in ipairs(ret_data.data) do
                online_room.recv_time = Time.realtimeSinceStartup
                online_room.playerCount = req_data.playerCount
            end
        end
        if req_data.isStageMax == true and ret_data.stageType ~= nil then
            req_data.stageType = ret_data.stageType
            req_data.round = ret_data.round
        end
        Event.Brocast(NetEvt.readOnlineRoom, ret_data.data, req_data)
    end
end

function RSP.getRoomData(ret_data, req_data)
    local self =_instance
    self.analyze_user_id = nil
    if GameModules.CheckHttpCode(ret_data, true) then
        self.is_watch_end = false
        local cur_room_data = ret_data.data
        self.cur_room_data = ret_data.data
        self:InitRoomData(ret_data.data)
        self.cur_room_data.paiPuId = req_data.keyValue
        self.cur_room_data.look_chair_at = req_data.look_chair_at
        self.cur_room_data.recv_time = Time.realtimeSinceStartup
        self.analyze_user_id = req_data.analyze_user_id 
        local options = {}
        options.stage_type = cur_room_data.stageType
        options.round = cur_room_data.round
        options.player_count = cur_room_data.playerCount
        options.init_points = cur_room_data.initPoints
        options.game_play = cur_room_data.gamePlay
        options.game_mode = cur_room_data.gameMode
        options.is_convenient_tips = true
        options.is_gang_pay = cur_room_data.isGangPay
        options.is_shao_ji = cur_room_data.isShaoJi
        options.is_luck = cur_room_data.isLuck
        options.is_kai_li_zhi = cur_room_data.isKaiLiZhi
        options.north_operate_type = cur_room_data.northOperateType
        options.is_ge_mu = cur_room_data.isGeMu
        options.match_type = cur_room_data.matchType
        options.official_stage_num = cur_room_data.stageNum
        options.isCanAiAnalysis = cur_room_data.isCanAiAnalysis
        options.practice_level   = cur_room_data.practiceLevel
        cur_room_data.options = options
        if self.analyze_user_id then
            local hand_records = cur_room_data.handRecord
            for record_idx = 1,#hand_records do
                local cur_hand_record = hand_records[record_idx]
                local handEventRecord = cur_hand_record.handEventRecord
                for event_idx = 1, #handEventRecord do
                    local event_data = handEventRecord[event_idx]
                    if event_data.userId == self.analyze_user_id then
                        if event_data.data.is_li_zhi and event_data.isvr == nil then
                            local copy_event_data = event_data
                            local data = TableUtil.CloneTable(copy_event_data)
                            data.isvr = true --虚构的数据
                            table.insert(handEventRecord,event_idx,data)
                            break
                        end
                    end
                end
            end
        end
        Event.Brocast(NetEvt.getRoomData, ret_data.data, req_data)
    end

  
    if req_data.isObserve then
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.WatchGame)
    else
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ReviewPaiPu)
    end

    Event.Brocast(InternalEvt.check_room_state,ret_data,req_data)
end

local function GetNewHandRecord(handId)
    local handRecord = {
        handID = handId,
        handEventRecord = {},
        symbolEventRecord = {},
        is_new_add = true,
    }
    return handRecord
end

function RSP.getGameData(ret_data, req_data)
    local self =_instance
    if GameModules.CheckHttpCode(ret_data, true) then
        if #ret_data.data.handEventRecord <= 0 then
            return
        end
        local cur_room_data = self.cur_room_data
        local is_data_change = false
        local hand_id_to_record = {}
        local last_handRecord
        for _, handRecord in ipairs(cur_room_data.handRecord) do
            hand_id_to_record[handRecord.handID] = handRecord
            last_handRecord = handRecord
        end

        if ret_data.data.handEventRecord ~= nil then
            if ret_data.data.symbolEventRecord ~= nil then
                for _, event_data in ipairs(ret_data.data.symbolEventRecord) do
                    event_data.startTime = event_data.startTime / 1000
                    event_data.isPlayEnd = false
                    local cur_handRecord = hand_id_to_record[event_data.handId]
                    if cur_handRecord == nil then
                        cur_handRecord = GetNewHandRecord(event_data.handId)
                        hand_id_to_record[event_data.handId] = cur_handRecord
                        table.insert(cur_room_data.handRecord, cur_handRecord)
                    end
                    cur_handRecord.is_change = true
                    table.insert(cur_handRecord.symbolEventRecord, event_data)
                    is_data_change = true
                end
            end

            for _, event_data in ipairs(ret_data.data.handEventRecord) do
                event_data.data = Json.decode(event_data.data)
                event_data.startTime = event_data.startTime / 1000
                local cur_handRecord = hand_id_to_record[event_data.handId]
                if cur_handRecord == nil then
                    cur_handRecord = GetNewHandRecord(event_data.handId)
                    hand_id_to_record[event_data.handId] = cur_handRecord
                    table.insert(cur_room_data.handRecord, cur_handRecord)
                end
                cur_handRecord.is_change = true
                table.insert(cur_handRecord.handEventRecord, event_data)
                is_data_change = true
            end
        end

        for _, handRecord in ipairs(cur_room_data.handRecord) do
            if handRecord.is_new_add then
                handRecord.is_new_add = nil
                local is_find = false
                for _, event_data in ipairs(handRecord.handEventRecord) do
                    if event_data.eventType == EMjReplayEventType.GameStart then
                        local game_start_data = event_data.data
                        handRecord.quanFeng = game_start_data.quan_feng
                        handRecord.changCi = game_start_data.chang_ci
                        handRecord.benChangNum = game_start_data.ben_chang_num
                        handRecord.game_start_data = game_start_data
                        local players = {}
                        for _, player in ipairs(last_handRecord.players) do
                            for __, user_info in ipairs(game_start_data.user_info_list) do
                                if player.userId == user_info.user_id then
                                    table.insert(players, {userId = player.userId, nickname = player.nickname, position = player.position, points = user_info.hand_points})
                                    break
                                end             
                            end
                        end
                        handRecord.players = players
                        is_find = true
                        break
                    end
                end

                if not is_find then
                    logError("getGameData not find game_start data %s, %s", TableUtil.ToString(ret_data.data), TableUtil.ToString(handRecord.handEventRecord))
                end
            end
            if handRecord.is_change then
                handRecord.is_change = nil
                --todo:更新round信息,牌局回看需要
                self:InitRecordData(handRecord)
            end
        end

        Event.Brocast(NetEvt.getGameData, is_data_change, ret_data.data, req_data)
    end
end

function RSP.readCollectRoom(ret_data, req_data)

    local self = _instance
    if GameModules.CheckHttpCode(ret_data, true) then
        self.collect_list_data = ret_data.data
        Event.Brocast(NetEvt.readCollectRoom, ret_data.data)
    end
end

function RSP.readAILogData(ret_data, req_data)
    local self = _instance
    if GameModules.CheckHttpCode(ret_data, true) then
        --self.ailog_list_data = ret_data.data
        if req_data.startTime == nil or req_data.startTime == 0 then --筛选的
            local cur_list_data = self.ailog_list_data
            if cur_list_data == nil or req_data.skip == 0 or req_data.skip == nil then
                cur_list_data = ret_data.data
                self.ailog_list_data = ret_data.data
            else
                for _, item_data in ipairs(ret_data.data) do
                    table.insert(cur_list_data, item_data)
                end
            end
            if req_data.limit ~= nil then
                self.aiPaiPuOver = req_data.limit > #ret_data.data
            else
                self.aiPaiPuOver = true
            end
        else
            if req_data.skip <= 0 then
                self.filter_aipaipu_data = ret_data.data
            else
                if self.filter_aipaipu_data == nil then
                    self.filter_aipaipu_data = {}
                end
                for k,v in pairs(ret_data.data or {}) do
                    table.insert(self.filter_aipaipu_data,v)
                end
            end
        end
        Event.Brocast(NetEvt.readAILogData, ret_data.data,req_data)
    end
end


function RSP.readCollectBriefInfo(ret_data,req_data)
    local self =_instance
    local data = ret_data.data 
    self.log_collection_data = {}
    if self.log_collection_data == nil then
        self.log_collection_data = {}
    end
    self.log_collection_data = data
    Event.Brocast(NetEvt.readCollectBriefInfo, data,req_data)
end

function RSP.aiPaiPuAnalysisDetail(ret_data,req_data)

    local data = ret_data.data
    _instance.ai_log_data[req_data.roomID] = data
    Event.Brocast(NetEvt.aiPaiPuAnalysisDetail, data,req_data)
end

function RSP.paiPuShow(ret_data,req_data)
    local data = ret_data.data
    local key = req_data.roomID.."_"..req_data.paiPuId
    _instance.cache_game_infos[key] = ret_data.data
    log("the back data is %s",TableUtil.ToString(data))
    Event.Brocast(NetEvt.paiPuShow,data,req_data)
end

return M
