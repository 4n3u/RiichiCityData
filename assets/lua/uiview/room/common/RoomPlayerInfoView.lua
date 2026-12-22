--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/4/29 13:04:53
    Comment: 玩家信息相关界面（属于RoomView子界面）
]]
local TimerTable     = require "Common/TimerTable"
local UIViewBase     = require "Modules/UIView/UIViewBase"
local DirectiveState = require "UIView/Room/Common/DirectiveState"
local TingCardState  = require "UIView/Replay/TingCardState"
local XiangTingState = require "UIView/Replay/XiangTingState"
local PrefabLoader   = require "Modules/Resource/PrefabLoader"
local VamAvatar      = require "UIView/Avatar/VamAvatar"
local WeddingAvatar  = require "UIView/Avatar/WeddingAvatar"
local AvatarBase     = require "UIView/Avatar/AvatarBase"
local HePaiRecord    = require "UIView/LeisureGames/BleedMahjong/HePaiRecord"
local BleedCurrency  = require "UIView/LeisureGames/BleedMahjong/BleedCurrency"
local PurgatoryPlayerInfo = require "UIView/KJGame/PurgatoryPlayerInfo"
local KJGameConst = require "UIView/KJGame/KJGameConst"
local EmoticonsPlayCmp = require "UIView/Role/EmoticonsPlayCmp"

local M              = class(UIViewBase)
local cache_vec3     = Vector3.New(0.67,0.67, 0.67)
local cache_vec3_2   = Vector3.New(1,1, 1)

local seat_type_to_idx = {
    [EMjSeatType.MST_OWNER]    = 1,
    [EMjSeatType.MST_LATTER]   = 2,
    [EMjSeatType.MST_OPPOSITE] = 3,
    [EMjSeatType.MST_FORMER]   = 4
}

local UserType = {
    Player = 0, --真实玩家
    CPU    = 1, --机器人
    AI     = 2, --Ai机器人
}


local INS_CLASS = {
    [30428] = VamAvatar,
    [30443] = WeddingAvatar,
}


function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader     = PrefabLoader.new()
    self.bagpackModel     = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.playersBinder    = {}
    self.directiveStates  = {}
    self.tingCardStates   = {}
    self.xiangTingStates  = {}
    self.taiwanTingStates = {}
    self.hePaiRecords     = {}
    self.disCardStates    = {}
    self.ak2pTings        = {}
    self.ak2pStages       = {}
    self.bleedCurrency    = {}
    ---@type PurgatoryPlayerInfo[]
    self.purgatoryPlayers = {}
    --平板适配下
    local is_match_with, screenRatio = DeviceManager.IsMatchWithWith()
    local wear_card_face_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    local wear_card_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack)

    for _, playerGo in ipairs(self.uiElemsBinder.players) do
        local elemsBinder = CommonHelper.GetUIElemBinder(playerGo)
        self.playersBinder[_] = elemsBinder
        elemsBinder.chatImgBg:SetActive(false)
        elemsBinder.chatTxtBg:SetActive(false)
        if elemsBinder.headPopUp ~= nil then
            elemsBinder.headPopUp:SetActive(false)
        end


        if is_match_with and _ == 3 then
            local infos = elemsBinder.infosRect
            if infos ~= nil then
                infos.anchoredPosition = Vector3.New(-751, -320, 0)
            end
        end
        self.taiwanTingStates[_] = elemsBinder.taiwanTing
        self.tingCardStates[_]  = TingCardState.new(elemsBinder.tingNode,self.uiResLoaderCmptCache,wear_card_id,wear_card_face_id,self)
        self.directiveStates[_] = DirectiveState.new(elemsBinder.directive,_,self.uiResLoaderCmptCache,self.prefabLoader,self)
        self.directiveStates[_]:BinderEvent(self,self.OnClickDirectiveEff)
        self.xiangTingStates[_] = XiangTingState.new(elemsBinder.xiangTingNode,self)
        self.ak2pTings[_] = elemsBinder.aK2PTing
        self.ak2pStages[_] = elemsBinder.aK2PStage
        self.disCardStates[_] = CommonHelper.GetUIElemBinder(elemsBinder.disCardNode) 
        self.hePaiRecords[_] = HePaiRecord.new(elemsBinder.huNode,self.uiResLoaderCmptCache,wear_card_id,wear_card_face_id,self)
        self.bleedCurrency[_] = BleedCurrency.new(elemsBinder.bleedCurrencyNode,self)
        self.purgatoryPlayers[_] = PurgatoryPlayerInfo.new(elemsBinder.purgatoryGameNode, elemsBinder.purgatoryCpuBg)
    end
    --每个玩家一个定时器
    self.playerTimers = {}
    self.playerTables = {}
    self.emojiTables = {}
    self.enter_analyze = false
    self.avatar_ins_list = {}
    self.game_start_data = nil

end

function M:OnUpdate(dt)
    local curTime = UnityEngine.Time.time;
    if self.emojiTables ~= nil and self.playersBinder ~= nil then
        for play_idx, v in pairs(self.emojiTables) do
            if v ~= nil and curTime - v.startTime >= v.last_time then
                if self.playersBinder[v.play_idx] ~= nil then
                    self.playersBinder[v.play_idx].chatImgBg:SetActive(false)
                end
                self.emojiTables[play_idx] = nil
            end
        end
    end
end

function M:OnShow(enter_room_data, is_replay)
    UpdateBeat:Remove(self.OnUpdate, self)
    UpdateBeat:Add(self.OnUpdate, self)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.is_guide = false
    if game then
        self.is_guide = game.game_type == EGameType.PlayGuide
    end

    self.timerTable = TimerTable.new()

    --用于emoji
    for i = 1,4 do
        self.playerTables[i] = TimerTable.new()
    end
    for i, v in pairs(self.playersBinder) do
        if v.chatTxtBg then
            v.chatTxtBg:SetActive(false)
        end
        if v.chatImgBg then
            v.chatImgBg:SetActive(false)
        end
        if v.voiceRoot then
            v.voiceRoot:SetActive(false)
        end
    end

    self.is_replay = is_replay
    self.enter_room_data = enter_room_data
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

    if is_replay then
        ---@type ReplayModel
        self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        self.look_chair_id = self.replayModel:GetLookChairID()
        self.is_watching =  self.replayModel:GetIsWatching()
        
        --听牌状态是否开启
        if CommonHelper.IsWatchingWindow() then
            for k,state in pairs(self.tingCardStates or {}) do
                state:SetIsShow(false)
            end

            for k,state in pairs(self.xiangTingStates or {}) do
                state:SetIsShow(false)
            end
        else
            local replay_set = self.replayModel:GetCurSetting()
            for k,state in pairs(self.tingCardStates or {}) do
                state:SetIsShow(replay_set[EMjSettingType.ShowTingCardState])
                state:SetGameMode(self.enter_room_data.options.game_mode)
            end
            for k,state in pairs(self.xiangTingStates or {}) do
                state:SetIsShow(replay_set[EMjSettingType.ShowTingCardState])
            end
        end
       
    elseif self.is_guide then
        local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
        local guide_user_id = guideModel:GetGuideUserId()
        for _, player_data in ipairs(enter_room_data.players) do
            if guide_user_id == player_data.user.user_id then
                self.look_chair_id = player_data.position_at + 1
                break
            end
        end
    else
        for _, player_data in ipairs(enter_room_data.players) do
            if self.my_user_id == player_data.user.user_id then
                self.look_chair_id = player_data.position_at + 1
                break
            end
        end
    end

    --指令战才有状态显示器
    if enter_room_data and enter_room_data.options then
        if enter_room_data.options.game_mode == EnumDefine.GameModeType.DirectiveWar then
            for k,state in pairs(self.directiveStates or {}) do
                state:SetActive(true)
            end
        else
            for k,state in pairs(self.directiveStates or {}) do
                state:SetActive(false)
            end
        end

        ---血流玩法设置大小额场
        for k,v in pairs(self.bleedCurrency or {}) do
           v:SetStageType(enter_room_data.options.stage_type)
        end
    end

    self:UpdateRoomData()
    self.cache_voice_queue = Queue.new()  
    self:UpdateTaiwanTing()
end

--订阅事件
function M:OnInitEvent()

    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    for _, elemsBinder in ipairs(self.playersBinder) do
        UITools.AddSelfClickHandle(self, elemsBinder.headGo, self.OnClickHead, _)
        UITools.AddSelfClickHandle(self, elemsBinder.lookBtn, self.OnClickLoockBtn, _)
        UITools.AddSelfClickHandle(self, elemsBinder.headBtn, self.OnClickHeadBtn, _)
        UITools.AddSelfButtonClick(self, elemsBinder.chatBtn, self.OnClickChatBtn, _)
        if elemsBinder.tingTipsBtn then
            UITools.AddSelfPointHandle(self, elemsBinder.tingTipsBtn, self.OnClickTingTips, _)  
        end
    end

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maybeWuYiTipsBtn, self.OnMaybeWuYiTipsBtnClick)

    Event.AddSelfListener(self, InternalEvt.chat_stop_all, self.OnStopAllChat)
    Event.AddSelfListener(self, InternalEvt.chat_show_txt, self.OnShowChatTxt)
    Event.AddSelfListener(self, InternalEvt.chat_show_img, self.OnShowChatImg)
    Event.AddSelfListener(self, InternalEvt.chat_show_voice, self.OnShowChatVoice)

    Event.AddSelfListener(self, InternalEvt.update_replay_set, self.OnUpdateReplaySet)
    Event.AddSelfListener(self, InternalEvt.on_online_state, self.OnOnlineState)
    Event.AddSelfListener(self, InternalEvt.on_update_shao_ji, self.OnUpdateShaoJi)
    Event.AddSelfListener(self, InternalEvt.game_refresh_zhuyi,self.OnGameRefreshZhuyiAndShaoji)


    Event.AddSelfListener(self, NetEvt.cmd_send_symbol, self.OnCMDSendSymbol)
    Event.AddSelfListener(self, NetEvt.rsp_send_symbol, self.OnRSPSendSymbol)
    Event.AddSelfListener(self, NetEvt.cmd_user_voice, self.OnCMDUserVoice)
    Event.AddSelfListener(self, NetEvt.rsp_user_voice, self.OnRSPUserVoice)

    Event.AddSelfListener(self, InternalEvt.on_update_first_banker, self.OnUpdateFirstBanker)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
    Event.AddSelfListener(self, InternalEvt.big_hu_special_display, self.OnUpdateRoleHeadDisplay)
    Event.AddSelfListener(self, InternalEvt.updateLiveModelSetting,self.OnUpdateLiveModelSetting)
    Event.AddSelfListener(self, InternalEvt.trigger_directive_state,self.OnTriggerDirectiveCardState)
    Event.AddSelfListener(self, InternalEvt.update_directive_state,self.OnUpDateDirectiveCardState)

    Event.AddSelfListener(self, InternalEvt.update_event_idx, self.OnUpdateTingCardState)
    Event.AddSelfListener(self, InternalEvt.replay_change_round_done, self.OnUpdateTingCardState)
    Event.AddSelfListener(self, InternalEvt.replay_change_xiangting, self.OnUpdateXiangTing)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_overwrite, self.OnReplayAnalyzeOverWrite)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_enter, self.OnReplayAnalyzeEnter)
    Event.AddSelfListener(self, InternalEvt.on_xuan_gao_ting_state, self.OnXuanGaoTingState)
    Event.AddSelfListener(self, InternalEvt.show_maybe_wu_yi_tips, self.OnShowMaybeWuYiTips)
    Event.AddSelfListener(self, InternalEvt.on_youyou_dis_card_state, self.OnYouYouDisCardState)
    --血流玩法，和牌信息更新
    Event.AddSelfListener(self, InternalEvt.on_bleed_hu_card_update_state, self.OnBleedHuCardUpdateState)
    Event.AddSelfListener(self, InternalEvt.on_bleed_disuse_update_state, self.OnBleedDisuseUpdateState)
    Event.AddSelfListener(self, InternalEvt.on_bleed_replay_change_look, self.OnClickLoockBtn)    
    Event.AddSelfListener(self, InternalEvt.on_bleed_exchange_card_complate, self.OnUpdateTingCardState)    
    Event.AddSelfListener(self, InternalEvt.on_bleed_income_update,self.OnRefreshBleedIncome)
    --隐牌战
    Event.AddSelfListener(self,InternalEvt.on_update_kailizhi_ting_info,self.OnUpdateKaiLiZhiTingInfo)
    Event.AddSelfListener(self, InternalEvt.on_update_tingpai_display_set, self.OnUpdateTingPaiDisplaySet)

    Event.AddSelfListener(self, InternalEvt.on_update_player_score, self.OnPurgatoryScoreChanged)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.OnPurgatoryStateChanged)
    Event.AddSelfListener(self, InternalEvt.on_purgatory_hu_card_update_state, self.OnPurgatoryHuCardUpdateState)
    Event.AddSelfListener(self, InternalEvt.on_purgatory_disuse_update_state, self.OnPurgatoryDisuseUpdateState)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    for _, playerInfo in ipairs(self.purgatoryPlayers) do
        playerInfo:Reset()
    end
    if self.playersBinder ~= nil then
        for i, v in pairs(self.playersBinder) do
            if v.chatTxtBg then
                v.chatTxtBg:SetActive(false)
            end
            if v.chatImgBg then
                v.chatImgBg:SetActive(false)
            end
            if v.voiceRoot then
                v.voiceRoot:SetActive(false)
            end
            if v.emoticonsPlayCmp then
                v.emoticonsPlayCmp:Destroy()
                v.emoticonsPlayCmp = nil
            end
        end
    end

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    for k,timer in pairs(self.playerTimers or {}) do
        timer:Stop()
    end
    for i = 1,4 do
        self.playerTables[i]:Clear()
    end

    self.playerTables = {}
    self.playerTimers = {}
    self.emojiTables = {}

    self.cache_voice_queue = nil
    self.is_voice_playing = false
    UpdateBeat:Remove(self.OnUpdate, self)
    --销毁指令状态
    for k,v in pairs(self.directiveStates or {}) do
        v:Destroy()
    end

    --销毁听牌状态
    for k,v in pairs(self.tingCardStates or {}) do
        v:Destroy()
    end

    for k,v in pairs(self.avatar_ins_list or {}) do
        v:Destroy()
    end

    for k,v in pairs(self.hePaiRecords or {}) do
        v:Destroy()
    end
    
    for k,v in pairs(self.bleedCurrency or {}) do
       v:Destroy()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateRoomData()
    for _, playerInfo in ipairs(self.purgatoryPlayers) do
        playerInfo:Reset()
    end
    local uiElemsBinder = self.uiElemsBinder
    local idx_to_player_info = {}

    for i = 1, 4 do
        uiElemsBinder.players[i]:SetActive(false)
    end
    local gameTable = nil
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        gameTable  = game:GetGameTable()
    end
    
    local game_mode = self.enter_room_data.options.game_mode

    for _, player_data in ipairs(self.enter_room_data.players) do
        local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, player_data.position_at + 1, self.enter_room_data.options.player_count)
        local player_info = {}
        local elemsBinder = self.playersBinder[idx]
        uiElemsBinder.players[idx]:SetActive(true)
        player_info.elemsBinder = elemsBinder
        player_info.player_data = player_data
        player_info.directiveState = self.directiveStates[idx]
        player_info.tingCardState = self.tingCardStates[idx]
        player_info.hePaiRecord   = self.hePaiRecords[idx]
        player_info.bleedCurrency = self.bleedCurrency[idx]
        idx_to_player_info[idx] = player_info

        if player_data.user.user_id == self.my_user_id or player_data.identity == 2 then
            elemsBinder.headBtn:SetActive(false)
            --elemsBinder.lookBtn.transform.position=elemsBinder.headBtn.transform.position
        else
            elemsBinder.headBtn:SetActive(true)
            --elemsBinder.lookBtn.transform.position=elemsBinder.lookBtnPos
        end

        if elemsBinder.frame ~= nil then
            --头像资源
            local avatar_id = player_data.user.profile_frame_id
            local user_id = player_data.user.user_id
            local avatar_ins = self.avatar_ins_list[user_id]
            if avatar_ins then
                avatar_ins:SetParentRoot(elemsBinder.frame.transform)
                avatar_ins:ReSizeGameTable()
            else
                local go = CommonHelper.SetAvatarFrame(avatar_id,elemsBinder.frame.transform,nil,cache_vec3)
                local ins_class = INS_CLASS[avatar_id] or AvatarBase
                avatar_ins = ins_class.new(go,avatar_id)
                avatar_ins:InitPlayer(self.enter_room_data.options.init_points,user_id)    
                self.avatar_ins_list[user_id] = avatar_ins
                avatar_ins:ReSizeGameTable()
            end
        end

        elemsBinder.headImg.sprite = UIHelper.LoadHeadSimpleInTable(player_data.user.role_id,player_data.user.skin_id,player_data.user.model,player_data.room_exist_man_guan,self.uiResLoaderCmptCache)
        CommonHelper.LoadTitle(elemsBinder.titleImg, player_data.user.title_id, self.uiResLoaderCmptCache)
        if (player_data.identity == UserType.CPU or player_data.identity== UserType.AI) and player_data.user.title_id == 0 then
            elemsBinder.titleImg.gameObject:SetActive(false)
        else
            elemsBinder.titleImg.gameObject:SetActive(true)
        end

        if player_data.luck_score then

            if player_data.luck_score >= 0  then
                elemsBinder.zhuyi_Num.text = string.format("+%s",tostring(player_data.luck_score))
            else
                elemsBinder.zhuyi_Num.text = string.format("%s",tostring(player_data.luck_score))
            end
        end
        if self.is_replay then
            local playerName
            if self.replayModel:IsHideName() or not self.replayModel:GetCurRoomData().isWithUser then
                playerName = self:GetAnonyMouseName(player_data)
            else
                playerName = self:GetPlayerNickName(player_data)
            end
            elemsBinder.nameTxt.text = playerName
            self:SetPlayerName(elemsBinder,playerName,player_data.user)
            if CommonHelper.IsWatchingWindow() then
                ---@type RankWeekYimanModel
                local rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
                local curVideoData = rankWeekYimanModel:GetCurVideoData()
                if player_data.user.user_id == curVideoData.userID then
                    elemsBinder.nameTxt.text = curVideoData.nickname
                    self:SetPlayerName(elemsBinder,curVideoData.nickname,player_data.user)
                end
            end
        else
            elemsBinder.nameTxt.text = self:GetPlayerNickName(player_data)

            self:SetPlayerName(elemsBinder,self:GetPlayerNickName(player_data),player_data.user)
        end
        elemsBinder.chatBtn.gameObject:SetActive(not self.is_replay and (player_data.user.user_id ~= self.my_user_id) )
        local show_lock = self.is_replay and (self.enter_analyze == false)
        elemsBinder.lookBtn:SetActive(show_lock)
        CommonHelper.SetHeadTag(elemsBinder.headTag, player_data.user.head_tag, self.uiResLoaderCmptCache)
    end

    --隐藏多余节点
    self.idx_to_player_info = idx_to_player_info

    --这里需要缓存玩家的头像等信息
    local directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    directiveMiddleModel:SetRoomHeadInfo(idx_to_player_info)

    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local room_id = normal.room_id
    --是否是同一场
    if room_id ~= normal:GetSlienceSetRoomId() then
        normal:InitSlienceData(room_id,self.idx_to_player_info,self.my_user_id)
    end
    self:InitChatBtnState()
    self:InitZhuyiState()
    self:RefreshPurgatoryPlayers()
end

-- 仅炼狱逃杀读取当前房间轮次，避免场外阶段提前推进造成显示串桌。
---@return number|nil
function M:GetPurgatoryRoundType()
    if self.is_replay or not self.enter_room_data or self.enter_room_data.options.game_play ~= EnumDefine.GamePlayType.Purgatory then
        return nil
    end
    local model = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local roomInfo = model:GetPurgatoryRoomInfo()
    return roomInfo and roomInfo.round_type
end

-- 进房、重连和座位视角重建后，按当前桌内点数刷新专属头像信息。
function M:RefreshPurgatoryPlayers()
    local roundType = self:GetPurgatoryRoundType()
    if not roundType then
        return
    end
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game and game:GetGameTable()
    for index, info in pairs(self.idx_to_player_info) do
        local player = info.player_data
        local points = gameTable and gameTable:GetScoreByChairId(player.position_at + 1) or player.hand_chips
        self.purgatoryPlayers[index]:Refresh(roundType, player.purgatory_robot_type, points)
        self.bleedCurrency[index]:SetActive(false)
    end
end

-- 当前牌桌开局快照就绪后刷新；场外推送不再改写本桌显示。
function M:OnPurgatoryStateChanged()
    if not self.enter_room_data or self.enter_room_data.options.game_play ~= EnumDefine.GamePlayType.Purgatory then
        return
    end
    for _, playerInfo in ipairs(self.purgatoryPlayers) do
        playerInfo:Reset()
    end
    if self.idx_to_player_info then
        self:RefreshPurgatoryPlayers()
    end
end

-- 分数通知使用真实椅子号，必须映射到当前视角的玩家项。
---@param chairId number 从 1 开始的桌内座位号
---@param score number 桌内实时点数
function M:OnPurgatoryScoreChanged(chairId, score)
    local roundType = self:GetPurgatoryRoundType()
    if not roundType or not self.idx_to_player_info then
        return
    end
    for index, info in pairs(self.idx_to_player_info) do
        local player = info.player_data
        if player.position_at + 1 == chairId then
            self.purgatoryPlayers[index]:Refresh(roundType, player.purgatory_robot_type, score)
            return
        end
    end
end

function M:SetPlayerName(binder,playerName,user)
    local userTag = UIHelper.GetSpecialUserTag(user.user_id,user.user_tag,self.is_replay,self.is_watching,self.my_user_id)
    UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,playerName,userTag)
end

---@param data CMDGameStart
function M:OnGameStart(data)
    
    self.game_start_data = data
    local options = self.enter_room_data.options
    local start_index = CommonHelper.GetOpenMount(data.dices[1],data.dices[2],options.player_count)
    local start_chair_id = data.dealer_pos + start_index
    if start_chair_id > options.player_count then
        start_chair_id = start_chair_id - options.player_count
    end

    for _, player_data in ipairs(self.enter_room_data.players) do
        local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, player_data.position_at + 1, self.enter_room_data.options.player_count)
        local elemsBinder = self.playersBinder[idx]
        if elemsBinder.geMu then
            if options and options.is_ge_mu then
                if start_chair_id == player_data.position_at + 1 then
                    elemsBinder.geMu:SetActive(true)
                else
                    elemsBinder.geMu:SetActive(false)
                end               
            else
                elemsBinder.geMu:SetActive(false)
            end
        end
        elemsBinder.outMask:SetActive(false)
    end
    --清空听牌灯泡
    for k,v in pairs(self.directiveStates or {}) do
        v:SetActiveLight(false)
    end

    --清空宣告听状态
    for k,go in pairs(self.xiangTingStates or {}) do
        go:SetActive(false)
    end

    for k,go in pairs(self.taiwanTingStates or {}) do
        go:SetActive(false)
    end

    for k,go in pairs(self.ak2pTings or {}) do
        go:SetActive(false)
    end

    for k,v in pairs(self.ak2pStages or {}) do
        v.gameObject:SetActive(false)
    end

    for k,v in pairs(self.disCardStates or {}) do
        v.go.gameObject:SetActive(false)
    end

    for k,v in pairs(self.hePaiRecords or {}) do
        v:SetActive(false)
    end

    for k,v in pairs(self.hePaiRecords or {}) do
        v:SetActive(false)
    end
    for k,v in pairs(self.bleedCurrency or {}) do
        v:SetActive(false)
    end

    for k,v in pairs(self.playersBinder) do
        if v and v.tingTipsBtn then
            v.tingTipsBtn:SetActive(false)
        end
    end


    if self.is_replay then
        --刷新
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game then
            local gameTable = game:GetGameTable()
            for _, player in ipairs(gameTable.playerChairList) do
                local ting_list = player:GetTingList()
                local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, _, self.enter_room_data.options.player_count)
                local state = self.tingCardStates[idx]
                if state then
                    local tingLeftMap = self:GetTingLeftNumMap(player,ting_list)
                    state:Refresh(ting_list,tingLeftMap)
                end
            end
        end
    end

    self:RefreshPurgatoryPlayers()
    local game_mode = options.game_mode
    if game_mode == EnumDefine.GameModeType.TaiWan then
        for k,ins in pairs(self.avatar_ins_list or {}) do
            ins:RefreshDisplayByTaiWanData(self.enter_room_data,data)
        end
    else
        --刷新头像的显示
        for k,ins in pairs(self.avatar_ins_list or {}) do
            ins:RefreshDisplayByGameStartData(data)
        end
    end
end

--刷新祝仪状态
function M:InitZhuyiState()

    local options = self.enter_room_data.options
    if options then
        for k,v in pairs(self.playersBinder) do
            if v and v.zhuyi then
                v.zhuyi:SetActive(options.is_luck)
            end
        end
    end
end

--刷新祝仪和烧鸡
function M:OnGameRefreshZhuyiAndShaoji(player_info)
    local getAimPlayer = function(user_id)
        for k,v in pairs(self.idx_to_player_info  or {}) do
            if v and v.player_data.user.user_id == user_id then
                return v.elemsBinder
            end
        end
    end

    if player_info then
        for k, v in pairs(player_info) do
            local ele = getAimPlayer(v.user_id) 
            if ele and v.luck_score then
                if  v.luck_score >= 0 then
                    ele.zhuyi_Num.text = string.format("+%s",tostring(v.luck_score))
                else
                    ele.zhuyi_Num.text = string.format("%s",tostring(v.luck_score))
                end
            end
            if ele and v.is_exist_shao_ji ~= nil then
                ele.shaoJiTag:SetActive(v.is_exist_shao_ji)
            end
        end
    end
end

function M:OnRefreshBleedIncome()
    local options = self.enter_room_data.options
    local game_mode = options.game_mode
    if game_mode ~= EnumDefine.GameModeType.Bleed then
        return
    end
    local gameTable = nil
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        gameTable = game:GetGameTable()
    end

    if gameTable == nil then
        return
    end

    for _,v in pairs(self.idx_to_player_info or {}) do
        local state = self.bleedCurrency[_]
        local player_data = v.player_data
        local cur_score = gameTable:GetScoreByChairId(player_data.position_at + 1)
        local init_point = player_data.init_points
        if init_point == 0 then
            state:SetActive(false)
        else
            local income = cur_score - init_point
            state:SetCurrency(income)
            state:SetActive(true)
        end
    end
end

--隐牌战，显示挺什么牌
function M:OnUpdateKaiLiZhiTingInfo(chair_id,info_data)
    local pos_idx = GameHelper.ChairIDToPosIdx(self.look_chair_id,chair_id, self.enter_room_data.options.player_count)
    local binder = self.playersBinder[pos_idx]
    if self.is_replay then
        local state = self.tingCardStates[pos_idx]
        state:SetIsShow(true)
        state:Refresh({})
    else
        if binder and binder.tingTipsBtn then
            if GameParam.TingPaiTipFlag then
                binder.tingTipsBtn:SetActive(#info_data > 0)
            end
        end
    end
end

function M:OnUpdateTingPaiDisplaySet(flag)
    
    if GameParam.TingPaiTipFlag then
        --遍历
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game then
            local gameTable = game:GetGameTable()
            if gameTable == nil then
                return
            end
            local player_count = self.enter_room_data.options.player_count       
            local game_mode = self.enter_room_data.options.game_mode
            if game_mode ~= EnumDefine.GameModeType.Hidden then
                return
            end     
            for i = 1,4 do
                local player = gameTable:GetPlayer(i)
                if player then
                    local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, i, player_count)
                    local binder = self.playersBinder[idx]
                    if binder.tingTipsBtn then
                        local kai_ting_list = player:GetKaiLizhiTingInfo()
                        if kai_ting_list and #kai_ting_list > 0 then
                            binder.tingTipsBtn:SetActive(true)
                        else
                            binder.tingTipsBtn:SetActive(false)
                        end
                    end
                end
               
            end
        end
    else
        for k,binder in pairs(self.playersBinder or {}) do
            if binder.tingTipsBtn then
                binder.tingTipsBtn:SetActive(false)
            end
        end
    end
end

-- 炼狱逃杀的两类 CPU 和镜像都不是可查看资料的真人座位。
function M:IsPurgatoryRobot(player_data)
    if self.enter_room_data.options.game_play ~= EnumDefine.GamePlayType.Purgatory then
        return false
    end
    local robotType = player_data.purgatory_robot_type
    local types = KJGameConst.PurgatoryRobotType
    return robotType == types.PurgatoryRobotMjCpu or robotType == types.PurgatoryRobotChipCpu
        or robotType == types.PurgatoryRobotMirror
end

-- 点击牌桌头像时，机器人不打开资料或头像菜单。
function M:OnClickHead(go, idx)
    if CommonHelper.IsInGuide() then
        return 
    end
    local player_info = self.idx_to_player_info[idx]
    if self:IsPurgatoryRobot(player_info.player_data) then
        return
    end

    local is_self = player_info.player_data.user.user_id == self.my_user_id
    if self.enter_room_data.options.viewDef == nil then
        CommonHelper.GameFlowLog("table_avatar_click");
    end

    if player_info.player_data.identity == UserType.CPU  then
        return
    end

    --正在战斗下，如果是机器人 则不能点击
    if not self.is_replay and  player_info.player_data.identity == UserType.AI then
        return
    end
    --牌谱状态下  第一位是机器人，则不能点击
    if self.is_replay and idx == 1 and  player_info.player_data.identity == UserType.AI then
        return
    end

    if not self.is_replay or (self.is_replay and idx == 1) then
        --直接弹出玩家信息界面
        local anonymous_name = self:GetAnonyMouseName(player_info.player_data)
        local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local state = normal:CheckIsSlience(player_info.player_data.user.user_id)
        UIHelper.ShowView(UIViewDef.PersonalPopup, player_info.player_data.user.user_id, self.enter_room_data.options.player_count,anonymous_name,nil,true,state==false)
        CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.Head, EnumDefine.HeadPosition.Room)
        return
    end

    local elemsBinder = self.playersBinder[idx]
    local headPopUp = elemsBinder.headPopUp
    local activeSelf = headPopUp.activeSelf
    headPopUp:SetActive(not activeSelf)
end

function M:OnClickLoockBtn(go, idx)

    local player_info = self.idx_to_player_info[idx]
    for _, elemsBinder in ipairs(self.playersBinder) do
        elemsBinder.headPopUp:SetActive(false)
    end

    for k,v in pairs(self.hePaiRecords or {}) do
        v:SetActive(false)
    end

    local change_chair_id = player_info.player_data.position_at + 1
    if self.look_chair_id ~= change_chair_id then
        self.look_chair_id = change_chair_id
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        replayModel:SetLookChairID(change_chair_id)
        self:UpdateRoomData()
        Event.Brocast(InternalEvt.replay_change_look_chair_id, change_chair_id,true)
    end
end

-- 从头像菜单打开资料时再次检查机器人座位。
function M:OnClickHeadBtn(go, idx)
    local player_info = self.idx_to_player_info[idx]
    if self:IsPurgatoryRobot(player_info.player_data) then
        return
    end
    for _, elemsBinder in ipairs(self.playersBinder) do
        elemsBinder.headPopUp:SetActive(false)
    end
    --Todo AI突围挑战赛  隐藏查看信息按钮
    local anonymous_name = self:GetAnonyMouseName(player_info.player_data)
    UIHelper.ShowView(UIViewDef.PersonalPopup, player_info.player_data.user.user_id, self.enter_room_data.options.player_count,anonymous_name)
    if not self.is_replay then
        CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.Head, EnumDefine.HeadPosition.Room)
    end
    if self.enter_room_data.options.viewDef == nil then
        CommonHelper.GameFlowLog("table_avatar_profile_click");
    end
end

function M:GetAnonyMouseName(player_data)
    local anonymous_name = nil
    if self.replayModel and self.is_replay and not self.is_watching then
        local is_anonymous = self.replayModel:IsHideName() or not self.replayModel:GetCurRoomData().isWithUser
        if is_anonymous then
            local is_me = self.my_user_id == player_data.user.user_id
            if is_me then
                anonymous_name = i18NStr.GUIDE_STYLE_TITLE_2
            else
                anonymous_name = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, player_data.position_at + 1)
            end
        end
    end
    return anonymous_name
end

function M:OnClickChatBtn(go, idx)

    local player_info = self.idx_to_player_info[idx]
    if player_info == nil then
        return 
    end

    local user_id = player_info.player_data.user.user_id
    local elemsBinder = self.playersBinder[idx]
    if elemsBinder then

        local chatBtn = elemsBinder.chatBtn
        local curState = tostring(chatBtn.state)
        local newState = EnumDefine.ButtonState.Gray

        if EnumDefine.ButtonState[curState] == EnumDefine.ButtonState.Gray then
            newState = EnumDefine.ButtonState.Normal
        end

        local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        normal:SaveSlienceSet(user_id,newState == EnumDefine.ButtonState.Gray)
        chatBtn:SetState(newState)
        if newState == EnumDefine.ButtonState.Gray then
            if self.enter_room_data.options.viewDef == nil then
                CommonHelper.GameFlowLog("table_avatar_mute_click");
            end
        end
    end

    for _,elemsBinder  in ipairs(self.playersBinder) do
        elemsBinder.headPopUp:SetActive(false)
    end
end

function M:OnClickTingTips(is_down,go,idx)
    if is_down then
        local player_info = self.idx_to_player_info[idx]
        Event.Brocast(InternalEvt.on_show_hidden_war_player_ting,true,idx,player_info.player_data.position_at + 1)
    else
        Event.Brocast(InternalEvt.on_show_hidden_war_player_ting,false)
    end

end

function M:OnClickDirectiveEff(idx)
    local player_info = self.idx_to_player_info[idx]
    if player_info == nil then
        return 
    end
    local states = nil
    local is_master = false
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local gameTable = game:GetGameTable()
        states = gameTable:GetDirectiveStateByChairId(player_info.player_data.position_at + 1)
        is_master = player_info.player_data.position_at + 1 == self.look_chair_id 
    end
    local user_id = player_info.player_data.user.user_id
    --触发
    UIHelper.ShowView(UIViewDef.DirectiveStateInfo,user_id,states,is_master)
end

function M:InitChatBtnState()
    --初始化
    for idx,elemsBinder  in ipairs(self.playersBinder) do
        local player_info = self.idx_to_player_info[idx]
        if player_info then
            local user_id = player_info.player_data.user.user_id
            if user_id and elemsBinder then
                local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
                local state = normal:CheckIsSlience(user_id) and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal
                elemsBinder.chatBtn:SetState(state)
            end
        end
    end
end

function M:OnStopAllChat()
    for i, v in pairs(self.playersBinder) do
        v.chatTxtBg:SetActive(false)
        v.chatImgBg:SetActive(false)
    end

    for i, timer in ipairs(self.playerTimers) do
        if timer then
            timer:Stop()
        end
    end
    self.emojiTables = {}
    self.playerTimers = {}

    SoundManager.StopAudioByType(SoundType.Chat)
end

function M:OnShowChatTxt(data, idx, role_id,skin_id,model)
    if data == nil then
        logError("OnShowChatTxt data is nil")
        return
    end

    local user_id = self:GetUserIdByIdx(idx)
    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)

   --禁言返回
    if normal:CheckIsSlience(user_id) then
        return 
    end
    local txt_key = CommonHelper.GetSoundContentName(role_id,skin_id,model,data.sound)
    self:StopPlayerTimerByIdx(idx)
    self.playersBinder[idx].chatImgBg:SetActive(false)
    self.playersBinder[idx].chatTxtBg:SetActive(true)
    self.playersBinder[idx].chatTxt.text = i18NStr[txt_key]
    local len = SoundManager.PlayWithRole(role_id,skin_id,model, data.sound, SoundType.Chat)
    if len == nil then
        len = 2
    end
    self.playerTimers[idx] = self.playerTables[idx]:Append(function()
        self.playersBinder[idx].chatTxtBg:SetActive(false)
    end,len,1,false)
end

function M:OnShowChatImg(data, idx, role_id)

    if data == nil then
        logError("OnShowChatImg data is nil")
        return
    end
    
    if self.ParentView == nil or (not self.ParentView.ViewGo.activeSelf) or (not self.ViewGo.activeSelf) then
        return
    end

    local user_id = self:GetUserIdByIdx(idx)
    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    --禁言返回
    if normal:CheckIsSlience(user_id) then
        return 
    end

    self:StopPlayerTimerByIdx(idx)
    local sprites = {}
    local times = {}
    local t = 0

    --容错 fixel 流局
    if data and data.name == nil then
        logError("send emoji name is nil %s",data.atlas_name or "")
        self.playersBinder[idx].chatImgBg:SetActive(false)
        self.playersBinder[idx].chatTxtBg:SetActive(false)
        return
    end

    if data.isSpine then
        local binder = self.playersBinder[idx]
        if binder.emoticonsPlayCmp then
            binder.emoticonsPlayCmp:OnActionEnd()
            binder.emoticonsPlayCmp = nil
        end
        binder.emoticonsPlayCmp = EmoticonsPlayCmp.new(data,binder.chatSpineRoot,self.uiResLoaderCmptCache,EnumDefine.EmoticonType.Room,idx)
        binder.emoticonsPlayCmp:Paly()
        return
    end

    for i, frame in ipairs(data.anim_info.frames) do
        local spriteName = data.name .. "_" .. frame[2]
        sprites[i] = self.uiResLoaderCmptCache:LoadAtlasSpr("Gif/" .. data.atlas_name, spriteName)
        if sprites[i] == nil then
            logError("OnShowChatImg sprites[i] is nil %s",spriteName)
            self.playersBinder[idx].chatImgBg:SetActive(false)
            self.playersBinder[idx].chatTxtBg:SetActive(false)
            return
        end
        t = t + frame[1]
        times[i] = t
    end

    --零为固定时间2s
    local total_time = 0
    if data.anim_info.loop == 0 then
        total_time = 2
    else
        total_time = t * data.anim_info.loop
    end
    
    self.emojiTables[idx] = {startTime=UnityEngine.Time.time,play_idx=idx,last_time=total_time};

    self.playersBinder[idx].chatTxtBg:SetActive(false)
    self.playersBinder[idx].chatImgBg:SetActive(true)
    self.playersBinder[idx].imageAnimation:ReAddSprites(sprites, times)
end

function M:OnShowChatVoice(uid, bytes, samples, channels)
    local float_data = FunctionUtil.Convert16BitByteArrayToAudioClipData(bytes)
    local audioClip = csharp.AudioClip.Create("RecordClip", samples, channels, const.chat.voice_frequency, false)
    audioClip:SetData(float_data, 0)

    local elemsBinder = self.playersBinder[1]
    local audioSource = elemsBinder.audioSource
    audioSource:Stop()
    audioSource.clip = audioClip
    audioSource:Play()
    local length = audioClip.length
    elemsBinder.voiceRoot:SetActive(true)
    self.timerTable:Append(function()
        elemsBinder.voiceRoot:SetActive(false)
    end, length, 1, false)
end

function M:GetUserIdByIdx(idx)
    local player_info = self.idx_to_player_info[idx]
    if player_info == nil then
        return 
    end
    local user_id = player_info.player_data.user.user_id 
    return user_id
end

function M:StopPlayerTimerByIdx(idx)
    local timer = self.playerTimers[idx]
    if timer then
        timer:Stop()
    end
    self.playerTimers[idx] = nil
    self.emojiTables[idx] = nil
end

function M:OnUpdateReplaySet(setting_type, is_on)
    local game_mode = self.enter_room_data.options.game_mode
    if setting_type == EMjSettingType.HideName then
        for _, player_info in pairs(self.idx_to_player_info) do
            local playerName
            if is_on then
                playerName = self:GetAnonyMouseName(player_info.player_data)
            else
                playerName = self:GetPlayerNickName(player_info.player_data)
            end
            player_info.elemsBinder.nameTxt.text = playerName
            self:SetPlayerName(player_info.elemsBinder,playerName,player_info.player_data.user)
        end
    end
    if setting_type == EMjSettingType.ShowTingCardState then
        if game_mode == EnumDefine.GameModeType.Bleed then
            if is_on then
                --开启听牌提示
                for k,state in pairs(self.tingCardStates or {}) do
                    local he_state = self.hePaiRecords[k]
                    if he_state:IsActive() then
                        state:SetIsShow(false)
                    else
                        state:SetIsShow(is_on)
                    end
                end
            else
                for k,state in pairs(self.tingCardStates or {}) do
                    state:SetIsShow(is_on)
                end
            end
        else
            for k,state in pairs(self.tingCardStates or {}) do
                state:SetIsShow(is_on)
            end
        end
        --如果是血流玩法
        for k,state in pairs(self.xiangTingStates or {}) do
            state:SetIsShow(is_on)
        end
    end
    if setting_type == EMjSettingType.ShowHands and self.is_replay then
        self:OnUpdateTingCardState()
    end
end

function M:OnOnlineState(online_state)
    --
    for idx, player_info in pairs(self.idx_to_player_info) do
        local player_data = player_info.player_data
        local elemsBinder = self.playersBinder[idx]
        local state = online_state[player_data.user.user_id]
        if state ~= nil and state == false then
            if self.enter_room_data.options.match_type == EnumDefine.MatchType.GrandPrix then
                elemsBinder.grandPrixBg:SetActive(true)
            else
                elemsBinder.offlineBg:SetActive(true)
            end
            
            if elemsBinder.frame ~= nil then
                elemsBinder.frame:SetActive(false)
            end
        else
            elemsBinder.offlineBg:SetActive(false)
            elemsBinder.grandPrixBg:SetActive(false)
            if elemsBinder.frame ~= nil then
                elemsBinder.frame:SetActive(true)
            end
        end
    end
end

function M:OnUpdateShaoJi()
    
    --烧鸡标识在牌谱另外处理了 
    if self.is_replay then
        return 
    end

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    for idx, player_info in pairs(self.idx_to_player_info) do
        local is_exist = game.gameTable:IsExistShaoJi(player_info.player_data.position_at + 1)
        local elemsBinder = self.playersBinder[idx]
        elemsBinder.shaoJiTag:SetActive(is_exist)
    end
end

function M:OnCMDSendSymbol(data)
    local idx = 1
    local player_data
    for _, player_info in pairs(self.idx_to_player_info) do
        if player_info.player_data.user.user_id == data.UserID then
            idx = _
            player_data = player_info.player_data
            break
        end   
    end
    local data_idx = data.SymbolID
    if player_data == nil or data_idx == nil then
        logError("OnCMDSendSymbol player_data or data_idx id nil %s", TableUtil.ToString(data))
        return
    end

    if data.Type == EnumDefine.ChatType.Img then
        local emojo_datas = Configuration.GetRoleEmojo(player_data.user.role_id)
        local emojo_data
        for _, v in ipairs(emojo_datas) do
            if v.anim_info.idx == data_idx then
                emojo_data = v
                break
            end
        end
        self:OnShowChatImg(emojo_data, idx, player_data.user.role_id)


    elseif data.Type == EnumDefine.ChatType.CustomerEmoji then
        local emojo_data = nil
        local id = data.SymbolID --这现在代表的是道具id
        local item_cfg = Configuration.item_config[id]
        local emoji_id = tonumber(item_cfg.poster_folder)
        local emojo_datas = Configuration.GetRoleEmojo(emoji_id)
        for _, v in ipairs(emojo_datas) do
            if v.name == item_cfg.anim_name then
                emojo_data = v
                break
            end
        end
        self:OnShowChatImg(emojo_data, idx, player_data.user.role_id)
    else
        local chat_txt_cfg_item = Configuration.chat_txt_config[player_data.user.role_id]
        self:OnShowChatTxt(chat_txt_cfg_item[data_idx], idx, player_data.user.role_id,player_data.user.skin_id,player_data.user.model)
    end
end

function M:OnRSPSendSymbol(data)
    data.UserID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    self:OnCMDSendSymbol(data)
end

function M:PlayUserVoice(data)
    local idx = 1
    local player_data
    for _, player_info in pairs(self.idx_to_player_info) do
        if player_info.player_data.user.user_id == data.UserID then
            idx = _
            player_data = player_info.player_data
            break
        end   
    end
    if player_data == nil then
        logError("PlayUserVoice player_data or data_idx id nil %s", TableUtil.ToString(data))
        return
    end

    local bytes = FunctionUtil.Base64StringToBytes(data.VoiceByte)
    local float_data = FunctionUtil.Convert16BitByteArrayToAudioClipData(bytes)
    local audioClip = csharp.AudioClip.Create("RecordClip", data.Samples, data.Channels, const.chat.voice_frequency, false)
    audioClip:SetData(float_data, 0)

    local elemsBinder = self.playersBinder[idx]
    local audioSource = elemsBinder.audioSource
    audioSource:Stop()
    audioSource.clip = audioClip
    audioSource:Play()
    local length = audioClip.length
    elemsBinder.voiceRoot:SetActive(true)
    self.timerTable:Append(function()
        elemsBinder.voiceRoot:SetActive(false)
        if self.cache_voice_queue:size() > 0 then
            local data = self.cache_voice_queue:DeQueue()
            self:PlayUserVoice(data)
        else
            self.is_voice_playing = false
        end

    end, length, 1, false)
end

function M:OnCMDUserVoice(data)
    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    --禁言返回
    if normal:CheckIsSlience(data.UserID) then
        return 
    end
    if self.is_voice_playing then
        self.cache_voice_queue:EnQueue(data)
        return
    end
    self:PlayUserVoice(data)
    self.is_voice_playing = true
end

function M:OnRSPUserVoice(data)
    if data == nil then
        return
    end
    data.UserID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    self:OnCMDUserVoice(data)
end

function M:OnUpdateFirstBanker()
    self:UpdateRoomData()
end

function M:OnUpdateRoleHeadDisplay()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    for idx, player_info in pairs(self.idx_to_player_info) do
        local player_data = player_info.player_data
        local is_man_guan = game.gameTable:GetIsManGuan(player_data.user.user_id)
        local elemsBinder = self.playersBinder[idx]
        elemsBinder.headImg.sprite = UIHelper.LoadHeadSimpleInTable(player_data.user.role_id,player_data.user.skin_id,player_data.user.model,is_man_guan,self.uiResLoaderCmptCache)
    end
end

function M:OnUpdateLiveModelSetting()
    --更新主播设置
    if self.idx_to_player_info ~= nil then
        for _, player_info in pairs(self.idx_to_player_info) do
            local elemsBinder = player_info.elemsBinder
            if self.is_replay then
                if self.replayModel:IsHideName() or not self.replayModel:GetCurRoomData().isWithUser then
                    elemsBinder.nameTxt.text = self:GetAnonyMouseName(player_info.player_data)
                    self:SetPlayerName(elemsBinder,self:GetAnonyMouseName(player_info.player_data),player_info.player_data.user)
                else
                    elemsBinder.nameTxt.text = self:GetPlayerNickName(player_info.player_data)
                    self:SetPlayerName(elemsBinder,self:GetPlayerNickName(player_info.player_data),player_info.player_data)
                end
            else
                elemsBinder.nameTxt.text = self:GetPlayerNickName(player_info.player_data)
                self:SetPlayerName(elemsBinder,self:GetPlayerNickName(player_info.player_data),player_info.player_data.user)
            end
        end
    end
end

function M:OnTriggerDirectiveCardState(look_chair_id,chair_id,seat_idx,trigger_data,new_data)
    if trigger_data == nil then
        return
    end
    local state_ins = self.directiveStates[seat_idx]
    if state_ins == nil then
        return 
    end
    state_ins:Trigger(look_chair_id,chair_id,trigger_data,new_data)
end

function M:OnUpDateDirectiveCardState(seat_idx,data,sixth_sense,trigger_effect_type,broken_data)
    if data == nil then
        return
    end
    local state_ins = self.directiveStates[seat_idx]
    if state_ins == nil then
        return
    end
    state_ins:Refresh(data,trigger_effect_type,broken_data)
    state_ins:SetActiveLight(sixth_sense)
end

function M:OnUpdateTingCardState(event_idx, eventPos)
    --刷新听牌信息
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game == nil then
        return
    end
    local gameTable = game:GetGameTable()
    if gameTable == nil then
        return
    end

    for _, player in ipairs(gameTable.playerChairList) do
        local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, _, self.enter_room_data.options.player_count)
        local state = self.tingCardStates[idx]
        local ting_list = player:GetTingList()
        if ting_list and #ting_list > 0 then
            local tingLeftMap = self:GetTingLeftNumMap(player,ting_list)
            state:Refresh(ting_list,tingLeftMap)
        else
            state:SetActive(false)
        end
        local he_state = self.hePaiRecords[idx]
        if he_state:IsActive() then
            state:SetActive(false)
        end
    end
end

function M:GetTingLeftNumMap(tingPlayer,ting_list)
    --刷新听牌信息
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game == nil then
        return {}
    end
    local gameTable = game:GetGameTable()
    if gameTable == nil then
        return {}
    end
    local excludeCardList = {}
    ---@type ReplayModel
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)

    local isWatching = replayModel:GetIsWatching()
    local replaySet
    if isWatching then
        replaySet = replayModel:GetWatchSet()
    else
        replaySet = replayModel:GetReplaySet()
    end
    local showHandsFlag =  replaySet[EMjSettingType.ShowHands]
    for _, player in ipairs(gameTable.playerChairList or {}) do
        for i,discardCard in pairs(player.discardList or {}) do
            table.insert(excludeCardList,discardCard)
        end
        for i,discardCard in pairs(player.publicList or {}) do
            table.insert(excludeCardList,discardCard)
        end
        --拔北信息
        if not FunctionUtil.IsLuaNil(player.northList) then
            for __, flag in ipairs(player.northList) do
                table.insert(excludeCardList,flag)
            end
        end

        local privateList
        if showHandsFlag then
            privateList = player.privateList
        else
            if self.look_chair_id == player.chair_id then
                privateList = player.privateList
            end
        end
        if privateList then
            for _,card in pairs(player.privateList or {}) do
                table.insert(excludeCardList,card)
            end
        end
    end

    --宝牌指示牌
    local baoCards =  gameTable:GetAllBaoPai()
    for i,baoCard in pairs(baoCards or {}) do
        table.insert(excludeCardList,baoCard)
    end

    local otherPlayerLeftMap = {}
    for i,card in pairs(ting_list or {}) do
        local flag = card.ting_card
        if flag then
            if otherPlayerLeftMap[flag] == nil then
                otherPlayerLeftMap[flag] = 0
            end
            local tingHaveNum = self:GetCardNum(flag,excludeCardList)
            otherPlayerLeftMap[flag] = otherPlayerLeftMap[flag] + tingHaveNum
        end
    end

    local remainCardMap = {}
    for flag,haveNum in pairs(otherPlayerLeftMap) do
        local remaimNum = math.max(0,4 - haveNum)
        remainCardMap[flag] = remaimNum
    end

    return remainCardMap
end

function M:GetCardNum(flag,cardList)
    local cardNum = 0
    local realFlag = flag & 0xFF
    for _,card in ipairs(cardList or {}) do
        local privateFlag = card.flag & 0xFF
        if realFlag == privateFlag then
            cardNum = cardNum + 1
        end
    end
    return cardNum
end

function M:OnUpdateXiangTing(is_show,ting_list)
    --更新向听
    if is_show then
        for idx,state in pairs(self.xiangTingStates or {}) do
            local userId = self:GetUserIdByIdx(idx)
            if ting_list[userId] then
                state:SetActive(true)
                state:Refresh(ting_list[userId].tingCount)
            else
                state:SetActive(false)
            end
        end
    else
        for k,state in pairs(self.xiangTingStates or {}) do
            state:SetActive(false)
        end
    end
end

function M:OnReplayAnalyzeOverWrite(isShow,is_cout_out)
    
    if isShow then
        --整体UI做偏移
        local infos = {
            [1] = {
                pos = {x = 13,y = 146,z = 0},
                scale = {x =0.9,y = 0.9,z = 0.9}
            },
            [2] = {
                pos = {x = is_cout_out and (-629 - 80 ) or -629,y = 15,z = 0},
                scale = {x =0.9,y = 0.9,z = 0.9}
            },
            [3] = {
                pos = {x = -900,y = -329,z = 0},
                scale = {x =0.9,y = 0.9,z = 0.9}
            },
            [4] = {
                pos = {x = is_cout_out and -121 + 80 or -121,y = -542,z = 0},
                scale = {x =0.9,y = 0.9,z = 0.9}
            },
        }
        --offset
        for idx,binder in pairs(self.playersBinder or {}) do
            local info = infos[idx]
            local pos = info.pos
            local scale = info.scale
            binder.infos.transform.localScale = cache_vec3_2:Set(scale.x,scale.y,scale.z)
            binder.infos.transform.localPosition = cache_vec3_2:Set(pos.x,pos.y,pos.z)
            --关闭切换视角按钮
            binder.lookBtn:SetActive(false)
        end
        self.enter_analyze = true
    else
        self.enter_analyze = false
    end
end

function M:OnReplayAnalyzeEnter(user_id)
    local change_chair_id = self.look_chair_id
    local idx = 1
    for _, player_info in pairs(self.idx_to_player_info) do
        if player_info.player_data.user.user_id == user_id then
            idx = _
            break
        end
    end
    self.enter_analyze = true
    self:OnClickLoockBtn(nil,idx)
end

--刷新台麻听牌状态
function M:OnXuanGaoTingState()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local gameTable = game:GetGameTable()
        if gameTable == nil then
            return
        end
        if self.enter_room_data == nil then
            return
        end
        local player_count = self.enter_room_data.options.player_count
        local game_mode = self.enter_room_data.options.game_mode
        for _, player_data in ipairs(self.enter_room_data.players) do
            local player = gameTable:GetPlayer(player_data.position_at + 1)
            if player then
                local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, player_data.position_at + 1, player_count)
                local is_xuan_gao_ting = player:GetIsXuanGaoTing()

                if game_mode == EnumDefine.GameModeType.TaiWan then
                    self.taiwanTingStates[idx]:SetActive(is_xuan_gao_ting)
                elseif game_mode == EnumDefine.GameModeType.AK2P then
                    if game:IsAK2PStageB() then
                        self.ak2pTings[idx]:SetActive(is_xuan_gao_ting)
                        self.ak2pStages[idx].gameObject:SetActive(true)
                        local imageName = is_xuan_gao_ting and "center_score_mark_gong" or "center_score_mark_shou"
                        self.ak2pStages[idx].sprite = LocalizationUtil.GetLanSprite(imageName, "AK2PRank", self.uiResLoaderCmptCache)
                    else
                        self.ak2pTings[idx]:SetActive(false)
                        self.ak2pStages[idx].gameObject:SetActive(false)
                    end
                elseif game_mode == EnumDefine.GameModeType.YouYou then
                    self.taiwanTingStates[idx]:SetActive(is_xuan_gao_ting)
                end
            end
        end
    end
end

function M:OnShowMaybeWuYiTips(isShow)
    self.uiElemsBinder.maybeWuYiTipsRoot:SetActive(isShow)
end

--悠悠麻将，禁牌tip
function M:OnYouYouDisCardState()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local gameTable = game:GetGameTable()
        if gameTable == nil then
            return
        end
        if self.enter_room_data == nil then
            return
        end
        local player_count = self.enter_room_data.options.player_count
        local game_mode = self.enter_room_data.options.game_mode
        for _, player_data in ipairs(self.enter_room_data.players) do
            local player = gameTable:GetPlayer(player_data.position_at + 1)
            local idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, player_data.position_at + 1, player_count)
            local dis_card_round = player:GetDisCardRound()
            local ele = self.disCardStates[idx]
            ele.go:SetActive(dis_card_round > 0)
            ele.round.text = string.format("(Round %s)",dis_card_round)
            ele.name.text = i18NStr.CHILL_MAHJONG_SKIP_ROUND
        end
    end
end

--胡牌张数数量变化
function M:OnBleedHuCardUpdateState(chair_id,hu_list)

    --听牌信息是否开启
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local replay_set = replayModel:GetCurSetting()
    local is_open = replay_set[EMjSettingType.ShowTingCardState]
    local pos_idx = GameHelper.ChairIDToPosIdx(self.look_chair_id,chair_id, self.enter_room_data.options.player_count)
    local record = self.hePaiRecords[pos_idx]
    if #hu_list > 0 then
        record:SetActive(true)
        record:Refresh(hu_list,false)
        local ting_state = self.tingCardStates[pos_idx]
        ting_state:SetActive(false)
    end
end

function M:OnBleedDisuseUpdateState(chair_id,state)
    local pos_idx = GameHelper.ChairIDToPosIdx(self.look_chair_id,chair_id, self.enter_room_data.options.player_count)
    local binder = self.playersBinder[pos_idx]
    binder.outMask:SetActive(true)
end

function M:OnMaybeWuYiTipsBtnClick()
    local maybeWuYiTips = self.uiElemsBinder.maybeWuYiTips
    maybeWuYiTips:SetActive(not maybeWuYiTips.activeSelf)
end

function M:GetPlayerNickName(player_data)
    if self.enter_room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        local nameKey = KJGameConst.RobotNameKey[player_data.purgatory_robot_type]
        if nameKey then
            return i18NStr[nameKey]
        end
    end
    local args = {
        user_id = player_data.user.user_id,
        nickname = player_data.user.nickname,
        role_id = player_data.user.role_id,
        identity = player_data.identity,
        skin_id = player_data.user.skin_id,
        robot_level = nil
    }
    if self.enter_room_data.options.game_play == EnumDefine.GamePlayType.MahjongStudy then
        args.robot_level = player_data.robot_level
    end
    
    if player_data.mortal_module ~= nil then
        args.mortalModule = player_data.mortal_module
    else
        args.mortalModule=player_data.mortalModule
    end
    local res = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,args)
    return res
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    if self.IsShow and self.idx_to_player_info ~= nil then
        for _, player_info in pairs(self.idx_to_player_info) do
            local elemsBinder = player_info.elemsBinder
            if self.is_replay then
                if self.replayModel:IsHideName() or not self.replayModel:GetCurRoomData().isWithUser then
                    elemsBinder.nameTxt.text = self:GetAnonyMouseName(player_info.player_data)
                    self:SetPlayerName(player_info.elemsBinder,self:GetAnonyMouseName(player_info.player_data),player_info.player_data.user)
                else
                    elemsBinder.nameTxt.text = self:GetPlayerNickName(player_info.player_data)
                    self:SetPlayerName(player_info.elemsBinder,self:GetPlayerNickName(player_info.player_data),player_info.player_data.user)
                end
            else
                elemsBinder.nameTxt.text = self:GetPlayerNickName(player_info.player_data)
                self:SetPlayerName(player_info.elemsBinder,self:GetPlayerNickName(player_info.player_data),player_info.player_data.user)
            end
        end

        for k,state in pairs(self.directiveStates or {}) do
            state:UpdateLanguage()
        end

        for k,state in pairs(self.tingCardStates or {}) do
            state:UpdateLanguage()
        end

        for k,state in pairs(self.xiangTingStates or {}) do
            state:UpdateLanguage()
        end

        for k,state in pairs(self.hePaiRecords or {}) do
            state:UpdateLanguage()
        end
    end

    self:UpdateTaiwanTing()
    self:OnXuanGaoTingState()
end

function M:UpdateTaiwanTing()

    local spr = nil
    local lan_type = LocalizationUtil.GetLanguage() 
    if self.enter_room_data and self.enter_room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
       if lan_type == LanguageType.English then
          spr = self.uiResLoaderCmptCache:LoadAtlasSpr("TaiwanTable","Inning_pic_tingpai_en_tw")
       elseif lan_type == LanguageType.Korean then
          spr = self.uiResLoaderCmptCache:LoadAtlasSpr("TaiwanTable","Inning_pic_tingpai_ko_tw")
       else
            spr = LocalizationUtil.GetLanSprite("Inning_pic_tingpai", "TaiwanTable", self.uiResLoaderCmptCache)
        end
    else
        spr = LocalizationUtil.GetLanSprite("Inning_pic_tingpai", "TaiwanTable", self.uiResLoaderCmptCache)
    end
    for k,go in pairs(self.taiwanTingStates or {}) do
        local img = go:GetComponent("Image")
        img.sprite = spr
        img:SetNativeSize()
    end
end

-- 刷新和牌牌种与次数。
---@param chair_id number
---@param hu_list table[]
function M:OnPurgatoryHuCardUpdateState(chair_id, hu_list)
    --听牌信息是否开启
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local replay_set = replayModel:GetCurSetting()
    local is_open = replay_set[EMjSettingType.ShowTingCardState]
    local pos_idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.enter_room_data.options.player_count)
    local record = self.hePaiRecords[pos_idx]
    if #hu_list > 0 then
        record:SetActive(true)
        record:Refresh(hu_list, false)
        local ting_state = self.tingCardStates[pos_idx]
        ting_state:SetActive(false)
    end
end

-- 刷新玩家击飞遮罩。
---@param chair_id number
---@param state boolean
function M:OnPurgatoryDisuseUpdateState(chair_id, state)
    local pos_idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, chair_id, self.enter_room_data.options.player_count)
    local binder = self.playersBinder[pos_idx]
    binder.outMask:SetActive(true)
end

return M
