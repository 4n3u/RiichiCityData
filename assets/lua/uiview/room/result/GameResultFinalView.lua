--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/6/22 17:22:42
    Comment: 终局结算界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local VamAvatar  = require "UIView/Avatar/VamAvatar"
local WeddingAvatar  = require "UIView/Avatar/WeddingAvatar"
local AvatarBase = require "UIView/Avatar/AvatarBase"
local KJGameConst = require "UIView/KJGame/KJGameConst"
local PurgatoryTableHelper = require "ProceStates/Game/PurgatoryTableHelper"
local M          = class(UIViewBase)

local INS_CLASS = {
    [30428] = VamAvatar,
    [30443] = WeddingAvatar,
}

function M:ctor()
    
end

function M:OnInit(viewGo)
    self.uiPlayEffectCmpt = self:GetComponent(EUIComponentType.PlayEffect)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.cur_collection_state = nil
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.GameResultFinal.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.player_count = 4
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.avatar_ins_list = {}
    self.bleedSelectIdx = 1
    self.cache_bleed_info = {}
    self.lr_qingyise_show_idx = 1
end

function M:OnShow(room_end_data, room_data, start_data)
    
    log("the self.room_data.options is %s",TableUtil.ToString(room_data.options))
    UIHelper.HideView(UIViewDef.Vote)
    UIHelper.HideView(UIViewDef.VoteConfirm)
    UIHelper.HideView(UIViewDef.VoteProgress)
    UIHelper.HideView(UIViewDef.RoomPause)
    self.timerTable = TimerTable.new()
    ---称号获得延迟播放
    local broadcastModel = GameModules.ModelMgr:GetModel(EModelType.Broadcast)
    if broadcastModel.cmdAddTitleData then
        self.timerTable:Append(function()
            CommonHelper.PopTitleNewGet(broadcastModel.cmdAddTitleData.titles)
            broadcastModel.cmdAddTitleData = nil
        end,1.5,1)
    else
        --成就弹框
        self.timerTable:Append(function()
            local achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
            achievementModel:TryPopAchNotice()
        end,1.5,1)
    end

    local user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local uiElemsBinder = self.uiElemsBinder
    self.room_data = room_data
    self.room_end_data = room_end_data
    self.player_elembinders = {}
    self.idx_to_user_info = {}
    self.idx_to_init_score = {}
    self.my_idx = nil
    self.player_count = room_data.options.player_count
    local look_player_data
    local first_player_data
    local playerList = uiElemsBinder.playerList
    --血流玩法3人
    if room_data.options.player_count == 3 then
        playerList = uiElemsBinder.player3PList
        uiElemsBinder.left:SetActive(false)
        uiElemsBinder.left2P:SetActive(false)
        uiElemsBinder.left3P:SetActive(true)
        uiElemsBinder.winner.localPosition = Vector3(823,715,0)
    elseif room_data.options.player_count == 2 then
        playerList = uiElemsBinder.player2PList
        uiElemsBinder.left:SetActive(false)
        uiElemsBinder.left3P:SetActive(false)
        uiElemsBinder.left2P:SetActive(true)
        uiElemsBinder.winner.localPosition = Vector3(803,604,0)
    else
        uiElemsBinder.winner.localPosition = Vector3(835,816,0)
    end

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.is_replay = game.game_type == EGameType.Replay
    self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    self.is_guide = CommonHelper.IsInGuide()

    for _, player in ipairs(self.room_data.players or {}) do
        self.idx_to_init_score[player.user.user_id] = player.init_points
    end
    for _, user_info in ipairs(room_end_data.user_data) do
        local player = GameHelper.GetPlayerData(room_data.players, user_info.user_id)
        if room_end_data.look_chair_id == player.position_at + 1 then
            look_player_data = player
        end
        if _ == 1 then
            first_player_data = player
        end
        local isMe = user_id == user_info.user_id or ( _==1 and self.is_guide )
        local playerGo = playerList[_]
        local elemsBinder = self:InitPlayer(playerGo, user_info, player, isMe, _)
        self.player_elembinders[_] = elemsBinder
        self.idx_to_user_info[_] = user_info
        if isMe then
            self.my_idx = _
        end
    end

    if self.my_idx ~= nil then
        self.timerTable:Append(self.OnPlayMyEffTimer, 1, 1, self)
    end

    local options = self.room_data.options
    local is_office_match = self:IsMatchRankMode()
    local is_youyou = options.game_play == EnumDefine.GamePlayType.YouYou
    uiElemsBinder.playAgainBtn:SetActive(false)
    uiElemsBinder.bleedInfoBtn:SetActive(false)
     --是否显示牌谱收藏按钮
    if (self.is_replay and not self.is_watching) and (not self.is_guide) then
        
        local catch_data =  self.replayModel:GetPaiPuViewData()
        if catch_data then
            uiElemsBinder.collectBtn:SetActive(true)
            --已经收藏？
            local is_collect = catch_data.isCollect
            uiElemsBinder.collected:SetActive(is_collect)
            uiElemsBinder.collect:SetActive(not is_collect)
        else

            local cur_room_data = self.replayModel:GetCurRoomData()
            if cur_room_data then
                uiElemsBinder.collectBtn:SetActive(true)
                uiElemsBinder.collected:SetActive(cur_room_data.isCollect)
                uiElemsBinder.collect:SetActive(not cur_room_data.isCollect)
            else
                uiElemsBinder.collectBtn:SetActive(false)
            end
        end
        
    else
        if (self.room_end_data and  self.room_end_data.pai_pu_id) and (not is_office_match) and (not is_youyou) then
            uiElemsBinder.collectBtn:SetActive(true)
            uiElemsBinder.collected:SetActive(false)
            uiElemsBinder.collect:SetActive(true)
        else
            uiElemsBinder.collectBtn:SetActive(false)
        end  

        if options.game_play == EnumDefine.GamePlayType.YouYou then
            --悠悠麻将需要再来一场
            uiElemsBinder.playAgainBtn:SetActive(true)
        end
    end

    if options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        uiElemsBinder.bleedInfoBtn:SetActive(true)
    end

    if options.game_mode == EnumDefine.GameModeType.AK2P then
        uiElemsBinder.collectBtn:SetActive(false)
    end



     --段位战，打开总结按钮
    if CommonHelper.IsShowSummarizeBtn(options.game_play,options.match_type,options.game_mode) then
        uiElemsBinder.summarizeBtn:SetActive(true)
    end       

    --牌谱优化，牌谱模式下不进行倒计时操作
    if (self.is_replay and not self.is_watching) or self.is_guide then

        uiElemsBinder.backTableBtn:SetActive(true and self.is_guide ~= true)
        uiElemsBinder.backTableName.text = i18NStr.BACK_ROOM
        uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>", i18NStr.COMMON_NAME_OK)
    else
       --[[ -- 比赛时需要倒计时
        self.count_time = 5
        self.timerTable:Append(self.OnCountDownTimer, 1,self.count_time, self)]]
        uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>", i18NStr.COMMON_NAME_OK)
        uiElemsBinder.backTableBtn:SetActive(false)
    end

    if first_player_data ~= nil then

        local role_cfg = Configuration.role_config[first_player_data.user.role_id]
        if role_cfg ~= nil then
            uiElemsBinder.logo.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultFinalNew","result_img_logo_"..role_cfg.camp);
            uiElemsBinder.logo:SetNativeSize()
        end
        UIHelper.LoadRoleImg(first_player_data.user.role_id, first_player_data.user.skin_id,first_player_data.user.model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.GameResultFinal)
        
    else
        logWarn("look_user_info is nil look_chair_id %s", room_end_data.look_chair_id)
    end
    SoundManager.Play(EnumDefine.SoundName.GameResultFinal, SoundType.Extension)

    local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
    gameReplay:HandleUserSalvage()
    if not (self.room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFight or self.room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby) then
        self:OnHandleReward()
    end

    local isShowAILogBtn = self:IsShowAIBtn(room_end_data,room_data)
    self.uiElemsBinder.aILogBtn:SetActive(isShowAILogBtn)

    --自己终局一位时触发播放，即游戏结束到了终局结算画面时触发
    if self.my_idx ~= nil and self.my_idx == 1 and first_player_data ~= nil then
        local voiceMdoel = self:GetVoiceModel(room_data,first_player_data.user.user_id)
        SoundManager.PlayWithRole(first_player_data.user.role_id,first_player_data.user.skin_id,first_player_data.user.model, 4009, SoundType.RoleAuto,nil,voiceMdoel)
    end 

    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.photoBtn:SetActive(false)
    end

    Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.FinalOpen)

    --adjust 打点
    if game.game_type == EGameType.Normal and room_data.options.game_play == EnumDefine.GamePlayType.Rank then
        if GameModules.ModelMgr:GetModel(EModelType.SDK):IsFirstDayRegist() then
            CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.FirstDayFinishOneRank)
        end
    end


    -- --清一色试炼活动玩法才会出现按钮
    -- if room_data.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then
    --     if room_data.options.game_play == EnumDefine.GamePlayType.TwoPlay then
    --         uiElemsBinder.twoSwitchBtn:SetActive(true)
    --         uiElemsBinder.collectBtn:SetActive(false)
    --     end
    -- end


    self:OnHandleNoAward()
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        ---@type boolean
        self.purgatoryExitSent = false
        ---@type number
        self.purgatoryResultDeadline = UnityEngine.Time.realtimeSinceStartup + KJGameConst.TableResultExitSeconds
        self:OnPurgatoryResultTimer()
        self.timerTable:Append(self.OnPurgatoryResultTimer, 1, -1, self)
        -- 逃杀不允许查看或收藏牌谱，也不提供 AI 分析入口。
        uiElemsBinder.collectBtn:SetActive(false)
        uiElemsBinder.aILogBtn:SetActive(false)
        uiElemsBinder.summarizeBtn:SetActive(false)
    end
end

function M:GetVoiceModel(roomData,userId)
    local voiceModel = 0
    if roomData == nil or roomData.players == nil then
        return voiceModel
    end
    for i,player in pairs(roomData.players or {}) do
        if player.user.user_id == userId then
            voiceModel = player.user.voice_model
            break
        end
    end
    return voiceModel
end

function M:IsShowAIBtn(room_end_data,enter_room_data)
    local isShowAIBtn = false
    local isMyPaiPu = false
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local myUserId = playerModel:GetUserID()
    for k,v in pairs(enter_room_data.players or {}) do
        if v.user.user_id == myUserId then
            isMyPaiPu = true
            break
        end
    end
    if isMyPaiPu and not self.is_replay then
        if room_end_data and room_end_data.is_can_ai_analysis then
            isShowAIBtn = true
        end
    end
    local isAiFianl = self.replayModel:GetIsAiAnalyzeLog()
    if isAiFianl then
        isShowAIBtn = false
    end
    return isShowAIBtn
end

--是否是比赛排名模式
function M:IsMatchRankMode( ... )
    local options = self.room_data.options
    local is_office_match = (options.game_play == EnumDefine.GamePlayType.Match and (options.match_type == EnumDefine.MatchType.Full or options.match_type == EnumDefine.MatchType.GrandPrix))
    return is_office_match;
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExit)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickExit)
    UITools.AddSelfClickHandle(self, uiElemsBinder.photoBtn, self.OnClickPhotoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.playAgainBtn, self.OnClickPlayAgain)
    UITools.AddSelfClickHandle(self,uiElemsBinder.backTableBtn,self.OnClickBackTable)
    UITools.AddSelfClickHandle(self,uiElemsBinder.collectBtn,self.OnClickCollect)
    UITools.AddSelfClickHandle(self,uiElemsBinder.aILogBtn,self.OnClickAILogBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.summarizeBtn,self.OnClickSummarizeBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.bleedInfoBtn,self.OnClickBleedInfo)
    -- UITools.AddSelfClickHandle(self,uiElemsBinder.twoSwitchBtn,self.OnClickTwoSwitch)
    for idx,go in pairs(uiElemsBinder.playerList or {}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickBleedPlayerInfo,idx)
    end


    Event.AddSelfListener(self, InternalEvt.on_user_salvage, self.OnUserSalvage)
    Event.AddSelfListener(self, InternalEvt.on_stage_upgrade, self.OnStageUpgrade)
    Event.AddSelfListener(self, InternalEvt.on_leisure_stage_upgrade, self.OnStageUpgrade)

    Event.AddSelfListener(self, NetEvt.readOneGame, self.OnReadOneGame)
    Event.AddSelfListener(self, NetEvt.oneGameSign, self.OnOneGameSign)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetPaipuRoomData)

    Event.AddSelfListener(self,InternalEvt.on_guide_click_event,self.OnGuideClickEvent)
    Event.AddSelfListener(self, NetEvt.collectPaiPu, self.OnCollectPaiPu)

    Event.AddSelfListener(self, NetEvt.paiPuAnalysis, self.OnPaiPuAnalysis)
    Event.AddSelfListener(self, NetEvt.paiPuAnalysisOverview, self.OnPaiPuAnalysisOverview)
    Event.AddSelfListener(self, NetEvt.cmd_paipu_analysis_result, self.OnCmdPaiPuAnalysisResult)
    Event.AddSelfListener(self, NetEvt.unoGameConfig, self.OnunoGameConfig)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.my_idx = nil
    self.idx_to_user_info = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    for k,v in pairs(self.avatar_ins_list or {}) do
        v:Destroy()
    end
    self.avatar_ins_list = {}
end

--界面销毁
function M:OnDestroy()
end

function M:InitPlayer(playerGo, user_info, player_data, isMe, idx)
    local elemsBinder = CommonHelper.GetUIElemBinder(playerGo)
    playerGo:SetActive(true)
    -- if idx ~= 1 then
        if idx ~= 1 then
            self.timerTable:Append(function ( ... )
                playerGo:SetActive(true)
            end,0.5+0.2*idx,1)
        else
            self.timerTable:Append(function ( ... )
                playerGo:SetActive(true)
            end,0.2,1)
        end
    -- end
    local playerName = ""
    local mortal_module=nil
    if player_data.mortal_module ~= nil then
        mortal_module=player_data.mortal_module
    else
        mortal_module=player_data.mortalModule
    end
    
    local robot_level = player_data.robot_level

    if self.is_replay and not self.is_watching then
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        if replayModel:IsHideName() or not replayModel:GetCurRoomData().isWithUser then
            --是否是自己？
            if self.my_user_id == player_data.user.user_id then
                playerName = i18NStr.GUIDE_STYLE_TITLE_2
            else
                playerName = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, player_data.position_at + 1)
            end
        else
            playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity,mortal_module,robot_level)
        end
    else
        playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity,mortal_module,robot_level)
    end
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        local nameKey = KJGameConst.RobotNameKey[player_data.purgatory_robot_type]
        if nameKey then
            playerName = i18NStr[nameKey]
        end
    end
    elemsBinder.nameTxt.text = playerName
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,player_data.user.user_tag,EnumDefine.NameTagLayoutType.Left)

    elemsBinder.rTxt.text = string.format("%s", user_info.rate_value / 1000)

    if self.room_data.options.game_play == EnumDefine.GamePlayType.LeisureTaiWan  then
        --台麻
        elemsBinder.scoreTxt.text = ""
        local cal_score = user_info.point_num - self.idx_to_init_score[player_data.user.user_id]
        if cal_score > 0 then
            elemsBinder.pointTxt.text = string.format("     + %s", cal_score)
        elseif cal_score == 0 then
            elemsBinder.pointTxt.text = "     0"
        else
            elemsBinder.pointTxt.text = string.format("      - %s", -cal_score)
        end

        --破产
        if user_info.point_num <=0 then
            elemsBinder.poChan.gameObject:SetActive(true)
            local sprite = LocalizationUtil.GetLanSprite("pochan", "RoomResultFinalNew", self.uiResLoaderCmptCache)
            elemsBinder.poChan.sprite = sprite
        else
            elemsBinder.poChan.gameObject:SetActive(false)
        end
    elseif self.room_data.options.game_mode == EnumDefine.GameModeType.Hidden then
        elemsBinder.pointTxt.text = user_info.point_num
        elemsBinder.bottomRoot:SetActive(false)
        elemsBinder.scoreTxt.text = ""
        log("-----xxxx")
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.YouYou then
        elemsBinder.scoreTxt.text = ""
        if user_info.coin >= 0 then
            elemsBinder.pointTxt.text =  string.format("     +%s",user_info.coin)
        else
            elemsBinder.pointTxt.text =  string.format("     %s",user_info.coin)
        end
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        --血流玩法
        elemsBinder.bleedNode:SetActive(true)
        elemsBinder.bottomRoot:SetActive(false)
        elemsBinder.scoreTxt.text = ""
        if user_info.coin >= 0 then
            elemsBinder.pointTxt.text =  string.format("     +%s",user_info.coin)
        else
            elemsBinder.pointTxt.text =  string.format("     %s",user_info.coin)
        end
        local hu_times = self:GetBleedHuTimes(player_data.user.user_id)
        elemsBinder.huTimes.text = string.format("x %s",hu_times)
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self:RefreshPurgatoryResult(elemsBinder, user_info,player_data,idx)
    else
        elemsBinder.pointTxt.text = user_info.point_num
        if self.player_count == EnumDefine.PlayerCount.Two or self.room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
            elemsBinder.scoreTxt.text = ""
        else
            if user_info.score > 0 then
                elemsBinder.scoreTxt.text = string.format("+ %.1f", user_info.score / 10)
            elseif user_info.score == 0 then
                elemsBinder.scoreTxt.text = "0"
            else
                elemsBinder.scoreTxt.text = string.format("- %.1f", -user_info.score / 10)
            end
        end
    end

    if elemsBinder.aK2PResult then
        elemsBinder.aK2PResult:SetActive(self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P)
    end

    elemsBinder.myFlag:SetActive(isMe)
    elemsBinder.select:SetActive(isMe)
    if isMe then
        self.bleedSelectIdx = idx
    end


    elemsBinder.moneyTxt.text = user_info.coin
    if user_info.pt_value == 0 then
        elemsBinder.progressTxt.text = string.format("%s", user_info.pt_value)
    elseif user_info.pt_value > 0 then
        elemsBinder.progressTxt.text = string.format("+ %s", user_info.pt_value)
    else
        elemsBinder.progressTxt.text = string.format("- %s", math.abs(user_info.pt_value))
    end
    
    local progress = 0
    if user_info.next_pt_value ~= nil and user_info.next_pt_value ~= 0 then
        progress = user_info.user_pt_value / user_info.next_pt_value
    else
        progress = 1
    end

    elemsBinder.progress.progress = progress
    elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(player_data.user.role_id, player_data.user.skin_id,player_data.user.model, self.uiResLoaderCmptCache)

    local the_shao_ji_score = 0

    if user_info.shao_ji_score then
        the_shao_ji_score = user_info.shao_ji_score
    end

    local stageLevel = user_info.stage_level;
    if stageLevel == nil then
        stageLevel = user_info.StageLevel;
    end
    
    if stageLevel ~= nil and stageLevel > 0 and self.room_data.options.player_count ~= EnumDefine.PlayerCount.Two then
        UIHelper.LoadRankedIcon(elemsBinder.segment,stageLevel, self.room_data.options.player_count,self.uiResLoaderCmptCache,self.room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank)
        elemsBinder.segment.gameObject:SetActive(true)
        elemsBinder.progressTxt.transform.localPosition = Vector3(30,-35.4,0);
        elemsBinder.ptTitle.transform.localPosition = Vector3(-53.6,-38.9,0);
    else
        elemsBinder.segment.gameObject:SetActive(false)
        elemsBinder.progressTxt.transform.localPosition = Vector3(38,0.5,0);
        elemsBinder.ptTitle.transform.localPosition = Vector3(-45,-3,0);
    end
    --[[ --这边又不需要显示休闲场段位了
    local gameModel = self.room_data.options.game_mode
    if UIHelper.IsLoadLeisureRank(gameModel) then
        if user_info.new_level then
            elemsBinder.segment.gameObject:SetActive(true)
            elemsBinder.progressTxt.transform.localPosition = Vector3(30,-35.4,0);
            elemsBinder.ptTitle.transform.localPosition = Vector3(-53.6,-38.9,0);
            local commRankShowBinder = CommonHelper.GetUIElemBinder(elemsBinder.segment)
            UIHelper.LoadLeisureRankedIcon(commRankShowBinder.rankIcon,gameModel,user_info.new_level,self.uiResLoaderCmptCache)
        else
            elemsBinder.segment.gameObject:SetActive(false)
            elemsBinder.progressTxt.transform.localPosition = Vector3(38,0.5,0);
            elemsBinder.ptTitle.transform.localPosition = Vector3(-45,-3,0);
        end
    else
        if stageLevel ~= nil and stageLevel > 0 and self.room_data.options.player_count ~= EnumDefine.PlayerCount.Two then
            UIHelper.LoadRankedIcon(elemsBinder.segment,stageLevel, self.room_data.options.player_count,self.uiResLoaderCmptCache)
            elemsBinder.segment.gameObject:SetActive(true)
            elemsBinder.progressTxt.transform.localPosition = Vector3(30,-35.4,0);
            elemsBinder.ptTitle.transform.localPosition = Vector3(-53.6,-38.9,0);
        else
            elemsBinder.segment.gameObject:SetActive(false)
            elemsBinder.progressTxt.transform.localPosition = Vector3(38,0.5,0);
            elemsBinder.ptTitle.transform.localPosition = Vector3(-45,-3,0);
        end
    end]]

    --友人房相关
    local ttscore = user_info.score / 10 + the_shao_ji_score
    if ttscore >= 0 then
        elemsBinder.fScore.text = string.format("+%.1f",ttscore)
    else
        elemsBinder.fScore.text = string.format("%.1f",ttscore)
    end
    elemsBinder.fScoreTxt.text = i18NStr.RESULT_TOTALSCORE
    
    if user_info.score >= 0 then
        elemsBinder.sValTxt.text = string.format("%s",tostring(user_info.point_num))
        elemsBinder.sAddTxt.text = string.format("+ %.1f",user_info.score / 10)
    else
        elemsBinder.sValTxt.text = string.format("%s",tostring(user_info.point_num))
        elemsBinder.sAddTxt.text = string.format("- %.1f",math.abs(user_info.score / 10))
    end

    if user_info.shao_ji_score and user_info.shao_ji_score >= 0 then
        elemsBinder.chickenTxt.text = string.format("+%s",tostring(user_info.shao_ji_score))
    else
        elemsBinder.chickenTxt.text = string.format("%s",tostring(user_info.shao_ji_score))
    end

    if user_info.luck_score and user_info.luck_score >= 0 then
        elemsBinder.zhuyiTxt.text = string.format("+%s",tostring(user_info.luck_score))
    else
        elemsBinder.zhuyiTxt.text = string.format("%s",tostring(user_info.luck_score))
    end

    --烧鸡tag
    if user_info.is_shao_ji then
        elemsBinder.shaoJiTag:SetActive(true)
    else
        elemsBinder.shaoJiTag:SetActive(false)
    end
    --
    if self.room_data.options.is_shao_ji then
        elemsBinder.chickenItem:SetActive(true)
    else
        elemsBinder.chickenItem:SetActive(false)
    end

    --祝仪
    if self.room_data and self.room_data.options.is_luck then
        elemsBinder.zhuyiItem:SetActive(true)
    else
        elemsBinder.zhuyiItem:SetActive(false)
    end

    --头像框
    if elemsBinder.frame ~= nil then
        local avatar_id = player_data.user.profile_frame_id 
        local user_id = player_data.user.user_id
        local avatar_ins = self.avatar_ins_list[user_id]
        if avatar_ins then
            avatar_ins:SetParentRoot(elemsBinder.frame.transform)
        else
            local go = CommonHelper.SetAvatarFrame(avatar_id,elemsBinder.frame.transform)
            local ins_class = INS_CLASS[avatar_id] or AvatarBase
            avatar_ins = ins_class.new(go,avatar_id)
            avatar_ins:InitPlayer(self.room_data.options.init_points,user_id)  
            self.avatar_ins_list[user_id] = avatar_ins
            --台灣
            if self.room_data.options.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
                local cal_score = user_info.point_num - self.idx_to_init_score[player_data.user.user_id]
                avatar_ins:RefreshDisplayByTaiWanEnd(cal_score)
            else
                avatar_ins:RefreshDisplayByGameEndData(self.room_end_data)
            end
        end
    end

    if self.room_data.options.game_play == EnumDefine.GamePlayType.Friend or self.room_data.options.game_play == EnumDefine.GamePlayType.MahjongStudy or self.room_data.options.game_play == EnumDefine.GamePlayType.Match or self.room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFight or self.room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
       --友人房
        elemsBinder.bottomRoot:SetActive(false)
        if self.room_data.options.is_luck == true or self.room_data.options.is_shao_ji == true then
            elemsBinder.pointTxt.gameObject:SetActive(false)
            elemsBinder.scoreTxt.gameObject:SetActive(false)
            elemsBinder.friendRoomRoot:SetActive(true)
        else
            if elemsBinder.bg then
                -- elemsBinder.bg.sizeDelta = Vector2.New(bg_width, 200)
            end
            elemsBinder.friendRoomRoot:SetActive(false)
        end
    elseif self.room_data.options.game_mode == EnumDefine.GamePlayType.DirectiveWar then
        elemsBinder.bottomRoot:SetActive(false)
        --指令战
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.LeisureDirectiveWar
    or self.room_data.options.game_play == EnumDefine.GamePlayType.LeisureQingYiSeTrial
    or self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P
    or self.room_data.options.game_play == EnumDefine.GamePlayType.AIChallenge
    or self.room_data.options.game_mode == EnumDefine.GameModeType.Hidden
    or self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen
    or self.room_data.options.game_play == EnumDefine.GamePlayType.MemoryMahjong
    or self.room_data.options.game_play == EnumDefine.GamePlayType.MemoryMahjongFriend then
        -- 休闲场（指令战、清一色试炼）
        elemsBinder.bottomRoot:SetActive(false)
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
        --台麻
        elemsBinder.bottomRoot:SetActive(false)
        elemsBinder.currencyIcon:SetActive(true)
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.YouYou then 
        elemsBinder.bottomRoot:SetActive(false)
        elemsBinder.currencyIcon:SetActive(true)
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        elemsBinder.bottomRoot:SetActive(false)
        elemsBinder.currencyIcon:SetActive(true)
    else
        elemsBinder.friendRoomRoot:SetActive(false)
        elemsBinder.bottomRoot:SetActive(true)
        if elemsBinder.bg then
            -- elemsBinder.bg.sizeDelta = Vector2.New(bg_width, 292)
        end
    end
    local bgImg = "result_frame_ranking_01"
    local ptBg = "result_frame_pts_01"
    local ptTitle = "result_icon_pt_01"
    local pointBg = "result_frame_samllpts_01"
    elemsBinder.scoreTxt.color = Color.New(255 / 255, 249 / 255, 101 / 255, 1)
    elemsBinder.nameTxt.color = Color.New(39 / 255, 76 / 255, 117 / 255, 1)
    elemsBinder.pointTxt.color = Color.New(255 / 255, 255 / 255, 255 / 255, 1)
    elemsBinder.progressTxt.color = Color.New(255 / 255, 255 / 255, 255 / 255, 1)

    elemsBinder.fScore.color = Color.New(255 / 255, 249 / 255, 101 / 255, 1)
    elemsBinder.sValTxt.color = Color.New(255 / 255, 255 / 255, 255 / 255, 1)
    elemsBinder.sAddTxt.color = Color.New(255 / 255, 249 / 255, 101 / 255, 1)
    elemsBinder.chickenTxt.color = Color.New(255 / 255, 249 / 255, 101 / 255, 1)
    elemsBinder.zhuyiTxt.color = Color.New(255 / 255, 255 / 255, 255 / 255, 1)
    elemsBinder.fScoreTxt.color = Color.New(255 / 255, 255 / 255, 255 / 255, 1)
    if idx == 1 then--第一名
        if isMe then
            bgImg = "result_frame_ranking_02"
            ptBg = "result_frame_pts_02"
            ptTitle = "result_icon_pt_02"
            pointBg = "result_frame_samllpts_02"
            elemsBinder.scoreTxt.color = Color.New(20 / 255, 80 / 255, 139 / 255, 1)
            elemsBinder.nameTxt.color = Color.New(88 / 255, 51 / 255, 12 / 255, 1)
            elemsBinder.pointTxt.color = Color.New(236 / 255, 123 / 255, 13 / 255, 1)
            elemsBinder.progressTxt.color = Color.New(236 / 255, 123 / 255, 13 / 255, 1)

            --友人房
            elemsBinder.fScore.color = Color.New(20 / 255, 80 / 255, 139 / 255, 1)
            elemsBinder.sValTxt.color = Color.New(236 / 255, 123 / 255, 13 / 255, 1)
            elemsBinder.sAddTxt.color = Color.New(20 / 255, 80 / 255, 139 / 255, 1)
            elemsBinder.chickenTxt.color = Color.New(20 / 255, 80 / 255, 139 / 255, 1)
            elemsBinder.zhuyiTxt.color = Color.New(236 / 255, 123 / 255, 13 / 255, 1)
            elemsBinder.fScoreTxt.color = Color.New(88 / 255, 51 / 255, 12 / 255, 1)
        end
    else
        if isMe then
            ptBg = "result_frame_pts_03"
            pointBg = "result_frame_samllpts_03"
        end
    end
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultFinalNew", bgImg)
    elemsBinder.ptBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultFinalNew", ptBg)
    elemsBinder.friendBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultFinalNew", ptBg)
    elemsBinder.ptTitle.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultFinalNew", ptTitle)
    elemsBinder.pointBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultFinalNew", pointBg)
    CommonHelper.SetHeadTag(elemsBinder.headTag, player_data.user.head_tag, self.uiResLoaderCmptCache, idx == 1)
    playerGo:SetActive(false)
    return elemsBinder
end

---@class PurgatoryFinalResultBinder
---@field notRobotGo UnityEngine.GameObject
---@field huTimes UnityEngine.UI.Text
---@field purgatoryPointTxt UnityEngine.UI.Text
---@field purgatoryScoreTxt UnityEngine.UI.Text
---@field greenSlider UnityEngine.UI.Image
---@field orangeSlider UnityEngine.UI.Image
---@field redSlider UnityEngine.UI.Image

-- 逃杀结算沿用血流的和牌统计，真人轮将通用点数与评分移到血条区域。
---@param elemsBinder table 当前玩家项的根 binder
---@param user_info UserEndData
function M:RefreshPurgatoryResult(elemsBinder, user_info,player_data,idx)
    elemsBinder.purgatoryNode:SetActive(true)
    elemsBinder.pointBg.gameObject:SetActive(false)
    elemsBinder.bleedNode:SetActive(false)
    elemsBinder.bottomRoot:SetActive(false)
    elemsBinder.currencyIcon:SetActive(false)
    elemsBinder.pointTxt.text = ""
    elemsBinder.scoreTxt.text = ""
    ---@type PurgatoryFinalResultBinder
    local binder = CommonHelper.GetUIElemBinder(elemsBinder.purgatoryNode)
    binder.huTimes.text = string.format("x %s", PurgatoryTableHelper.GetHuTimes(self.room_end_data, user_info.user_id))
    local model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local roomInfo = normalModel:GetPurgatoryRoomInfo()
    local types = KJGameConst.PurgatoryRoundType
    local isRealRound = roomInfo ~= nil and roomInfo.round_type == types.PurgatoryRoundReal
    binder.notRobotGo:SetActive(isRealRound)
    binder.robotGo:SetActive(not isRealRound)
    binder.purgatoryPointTxt.text = ""
    binder.purgatoryScoreTxt.text = ""
    binder.greenSlider.gameObject:SetActive(false)
    binder.orangeSlider.gameObject:SetActive(false)
    binder.redSlider.gameObject:SetActive(false)
    local curPointNum =  user_info.point_num
    local changePointNum = 0
    if user_info.point_change then
        if user_info.point_change > 0 then
            changePointNum = "+ " .. user_info.point_change
        elseif user_info.point_change == 0 then
            changePointNum = "0"
        else
            changePointNum = "- " .. math.abs(user_info.point_change)
        end
    end

    local scoreTextColor = idx == 1 and Color.New(20/255, 80/255, 139/255) or Color.New(255/255, 249/255, 101/255)
    if isRealRound then
        binder.purgatoryPointTxt.text = curPointNum
        binder.purgatoryScoreTxt.text = changePointNum
        binder.purgatoryScoreTxt.color = scoreTextColor
        elemsBinder.pointTxt.text = ""
        elemsBinder.scoreTxt.text = ""
        elemsBinder.pointBg.gameObject:SetActive(false)
        -- 使用本桌结算点数，避免场外玩家快照尚未更新导致血量回跳。
        local health = model:GetPlayerHealth({points = curPointNum})
        local images = {green = binder.greenSlider, orange = binder.orangeSlider, red = binder.redSlider}
        for color, image in pairs(images) do
            image.gameObject:SetActive(health.color == color)
            image.fillAmount = health.fill
        end
    else
        binder.robotPointTxt.text = curPointNum
        binder.robotlScoreTxt.text = changePointNum
        binder.robotlScoreTxt.color = scoreTextColor
    end

    elemsBinder.purgatoryCpuBg:SetActive(not isRealRound)
    if not isRealRound and player_data.purgatory_robot_type ~= nil then
        local cpuNodeBinder = CommonHelper.GetUIElemBinder(elemsBinder.purgatoryCpuBg)
        local robotType = player_data.purgatory_robot_type
        local robots = KJGameConst.PurgatoryRobotType
        local chipCpu = robotType == robots.PurgatoryRobotChipCpu
        local mahjongCpu = robotType == robots.PurgatoryRobotMjCpu
        local mirrorCpu = robotType == robots.PurgatoryRobotMirror
        cpuNodeBinder.chipCpu:SetActive(chipCpu)
        cpuNodeBinder.mahjongCpu:SetActive(mahjongCpu)
        cpuNodeBinder.mirrorCpu:SetActive(mirrorCpu)
        if mirrorCpu then  cpuNodeBinder.mirrorCpuText.text = i18NStr.Kj_Game_Table_Icon_Text  end
    end
end

-- 血流与逃杀共用现有结算明细中的和牌次数统计。
---@param user_id number 玩家 ID
---@return number
function M:GetBleedHuTimes(user_id)
   

    local room_end_data = self.room_end_data
    local count = 0
    local find = false
    if room_end_data.room_hu_details == nil then
        for k,v in pairs(room_end_data.user_hu_details or {}) do
            if tonumber(k) == user_id then
                if v.hu_info_list then--
                    count = #v.hu_info_list
                end
                break
            end
        end 
    else
       --胡牌信息
       for _,item in pairs(room_end_data.room_hu_details or {}) do
           for k,v in pairs(item.user_hu_details or {}) do
               if tonumber(k) == user_id then
                  count = #v.hu_info_list
                  find = true
                  break
               end
            end 
            if find then
                break
            end
       end
    end
    return count
end

function M:OnReadOneGame(data)
   self:OnClickPlayAgain() 
end

function M:OnOneGameSign( ... )
 
    --[[local model = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
    local match_info = model:GetRoomData(self.room_data.options.classify_id)
    match_info.rule = {playerCount=3};
    self:Close()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.OneRoundFightMatch3P, match_info)]]
end

function M:OnClickExit()
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        if self.purgatoryExitSent then
            return
        end
        self.purgatoryExitSent = true
        self.timerTable:Clear()
        -- 保留结算画面遮住牌桌，等大厅场景就绪后统一关闭。
        Event.Brocast(InternalEvt.on_game_final_click_exit, self.room_end_data)
        return
    end
    local isOneFight,again_handler = self:CheckOneRoundFightReward()
    if isOneFight then
        return;
    end
    local options = self.room_data.options
    local is_office_match = self:IsMatchRankMode();
    local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()

    self:OnStageUpgrade(function()
        if gameReplay:HandleOfficeEnd() or gameReplay:HandleGrandPrixEnd() then
            --進入官方賽結果界面
            self:Close()
            return
        end
        local back_handler = function()
            if is_office_match and self.is_replay == false then
                logWarn("wait for office_game_end room_data = %s", TableUtil.ToString(self.room_data))
                return
            end
            Event.Brocast(InternalEvt.on_game_final_click_exit, self.room_end_data)
        end
        --检查是否有好感度变化,如果有,先播放完好感度相关再执行下面的
        ---@type FavorabilitySettlementModel
        local FavorabilitySettlementModel = GameModules.ModelMgr:GetModel(EModelType.FavorabilitySettlement)
        local isPop = FavorabilitySettlementModel:CheckPopFavorability(back_handler,again_handler,again_handler ~= nil)
        if not isPop then
            back_handler()
        end
    end)
end

function M:OnClickPlayAgain( ... )
    if self.room_data.options.game_play == EnumDefine.GamePlayType.YouYou then
        --再次匹配
        local model = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
        local data = model:GetMainPageData()
        if data == nil then
            model:unoGameConfig()
        else
            model:PlayAgain( self.room_data.options.player_count,self.room_data.options.round)
        end
    else
        local model = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
        local room_data = model:GetRoomData(self.room_data.options.classify_id)
        if room_data ~= nil then
            local signItemID = room_data.signItemID
            local item_num = room_data.signItemNum
            
            self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
            local own = self.bagpackModel:GetItemNumDir(signItemID)
            if own ~= nil and own >= item_num then
                model:oneGameSign(room_data.id,function ( ... )
                    
                end,1,signItemID == EnumDefine.ItemID.FangCoupon)
            else
                if signItemID == EnumDefine.ItemID.FangCoupon then--FangCoupon GoldenTicket
                    CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
                        UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
                    end)
                else
                    CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10002, function()
                        UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
                    end)
                end
            end
        end
    end
end

function M:OnClickPhotoBtn()
    CommonHelper.CaptureScreenshot()
    local eventStr = UIHelper.CreateEventKey("endgame_settlement_screenshot");
    CommonHelper.GameFlowLog(eventStr);
end

--返回房间
function M:OnClickBackTable()
    --回到牌谱内
    Event.Brocast(InternalEvt.back_log_table)
    self:Close()
end

--点击AI牌谱分析
function M:OnClickAILogBtn(go)
    ---@type ReplayModel
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type AILogModel
    local aILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    ---@type NormalGameModel
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local roomId
    if self.is_replay and not self.is_watching then
        roomId = replayModel:GetRoomID()
    else
        roomId = normalGameModel:GetRoomID()
    end

    if roomId then
        UIHelper.ShowView(UIViewDef.AILogCheck,roomId,self.room_end_data)
        aILogModel:SetResultJumpFun(function(select_user_id)
            local pai_pu_id
            if self.room_end_data and  self.room_end_data.pai_pu_id then
                pai_pu_id = self.room_end_data.pai_pu_id
            end
            if pai_pu_id then
                local aILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
                aILogModel:SetWatchUserId(select_user_id or self.my_user_id)
                self.replayModel:getRoomData(false, pai_pu_id,nil,select_user_id or self.my_user_id)
            end
        end)
    end
end

--点击对局总结
function M:OnClickSummarizeBtn()
    CommonHelper.GameFlowLog("match_summary_click")
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local aILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local roomId
    if self.is_replay then
        roomId = replayModel:GetRoomID()
    else
        roomId = normalGameModel:GetRoomID()
    end

    if roomId then
        --请求数据
        aILogModel:paiPuAnalysis(roomId)
    end
end

function M:OnClickTwoSwitch()
    self.lr_qingyise_show_idx = self.lr_qingyise_show_idx == 1 and 2 or 1
    for  k,v in pairs(self.idx_to_user_info or {}) do
         local binder = self.player_elembinders[k]
         if self.lr_qingyise_show_idx == 1 then
            binder.pointTxt.text = v.point_num
         else
            binder.pointTxt.text = v.room_hu_points
         end
    end
end

function M:OnClickBleedInfo()
    local room_end_data = self.room_end_data
    local player_data = room_end_data.user_data[self.bleedSelectIdx]
    local aim_user_id = player_data.user_id
    local cache_data = self.cache_bleed_info[aim_user_id]
    local user_info = self.idx_to_user_info[self.bleedSelectIdx]
    if room_end_data.room_hu_details == nil then
        if cache_data then
            UIHelper.ShowView(UIViewDef.BleedRecord,cache_data,1,self.room_data.options.round)
        else
            cache_data = {}
            local hu_datas = {}
            --胡牌信息
            local game_item = {quan_feng = 1,chang_ci = 1,data = nil}
            for k,v in pairs(room_end_data.user_hu_details or {}) do
                if tonumber(k) == aim_user_id then
                    v.game_profit_point =  user_info.point_num - self.room_data.options.init_points
                    game_item.data = v
                    table.insert(hu_datas,game_item)
                    break
                end
            end 
            cache_data.hu_datas = hu_datas

            local chong_datas = {}
            --放铳信息
            local game_item2 = {quan_feng = 1,chang_ci = 1,data = nil}
            for k,v in pairs(room_end_data.user_chong_details or {}) do
                if tonumber(k) == aim_user_id then
                    v.game_profit_point =  user_info.point_num  - self.room_data.options.init_points
                    game_item2.data  = v
                    table.insert(chong_datas,game_item2)
                    break
                end
            end
            cache_data.chong_datas = chong_datas
            self.cache_bleed_info[aim_user_id] = cache_data 
            UIHelper.ShowView(UIViewDef.BleedRecord,cache_data,1,self.room_data.options.round)
        end
    else
        if cache_data then
            UIHelper.ShowView(UIViewDef.BleedRecord,cache_data,#room_end_data.room_hu_details,self.room_data.options.round)
        else
            cache_data = {}
            local hu_datas = {}
            --胡牌信息
            for _,item in pairs(room_end_data.room_hu_details or {}) do
                local game_item = {quan_feng = item.quan_feng,chang_ci = item.chang_ci,data = nil}
                for k,v in pairs(item.user_hu_details or {}) do
                    if tonumber(k) == aim_user_id then
                        v.res_point = user_info.point_num - self.room_data.options.init_points
                        game_item.data = v
                        break
                    end
                end 
                table.insert(hu_datas,game_item)
            end
            cache_data.hu_datas = hu_datas
            local chong_datas = {}
            --放铳信息
            for _,item in pairs(room_end_data.room_chong_details or {}) do
                local game_item = {quan_feng = item.quan_feng,chang_ci = item.chang_ci,data = nil}
                for k,v in pairs(item.user_chong_details or {}) do
                    if tonumber(k) == aim_user_id then
                        v.res_point =  user_info.point_num  - self.room_data.options.init_points
                        game_item.data = v
                        break
                    end
                end
                table.insert(chong_datas,game_item)
            end
            cache_data.chong_datas = chong_datas
            self.cache_bleed_info[aim_user_id] = cache_data 
            UIHelper.ShowView(UIViewDef.BleedRecord,cache_data,#room_end_data.room_hu_details,self.room_data.options.round)
        end
    end
end



function M:OnClickBleedPlayerInfo(go,idx)
    local options = self.room_data.options
    if options.game_mode ~= EnumDefine.GameModeType.Bleed then
        return
    end
    if self.bleedSelectIdx then
        local preEle = self.player_elembinders[self.bleedSelectIdx]
        preEle.select:SetActive(false)
    end
    local ele = self.player_elembinders[idx] 
    ele.select:SetActive(true)
    self.bleedSelectIdx = idx
end

function M:OnGetPaipuRoomData(data,req_data)
    local analyze_user_id = req_data.analyze_user_id or self.my_user_id
    GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, self.room_data.options,analyze_user_id,true)
end

--收藏牌谱
function M:OnClickCollect()
    local pai_pu_id = nil
    local is_collect = self.cur_collection_state
    if self.is_replay and not self.is_watching then
        local catch_data = self.replayModel:GetPaiPuViewData()
        if catch_data  then
            if catch_data.paiPuId == nil or catch_data.paiPuId == "" then
                pai_pu_id = catch_data.paiPuNotId
            else
                pai_pu_id = catch_data.paiPuId
            end
            is_collect = catch_data.isCollect
        else
            local cur_room_data = self.replayModel:GetCurRoomData()
            if cur_room_data then
                pai_pu_id = cur_room_data.paiPuId
                is_collect = cur_room_data.isCollect
            end
        end
    else
        if self.room_end_data and  self.room_end_data.pai_pu_id then
            pai_pu_id = self.room_end_data.pai_pu_id
        end
    end
    if pai_pu_id then
        if is_collect then
            UIHelper.ShowView(UIViewDef.CancleCollectLog, pai_pu_id)
        else
            UIHelper.ShowView(UIViewDef.CollectLog, pai_pu_id)
        end
    end
end

function M:OnPlayMyEffTimer()
    local elemsBinder = self.player_elembinders[self.my_idx]
    elemsBinder.my_flag_animator:Play("Myflag_vfx_Anima")
    elemsBinder.my_flag_animator:Update(0)
end

function M:CheckOneRoundFightReward( ... )
    local again_handler = nil
    if self.room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFight or self.room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
        again_handler = function()
            local model = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
            local room_data = model:GetRoomData(self.room_data.options.classify_id)
            if room_data ~= nil then
                model.againSignItemID = room_data.signItemID
                self:OnClickExit()
                --[[local signItemID = room_data.signItemID
                local item_num = room_data.signItemNum
                local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
                local own = bagpackModel:GetItemNumDir(signItemID)
                if own ~= nil and own >= item_num then
                    model:oneGameSign(room_data.id,function ( ... )
                    end,1,signItemID == EnumDefine.ItemID.FangCoupon)
                else
                    if signItemID == EnumDefine.ItemID.FangCoupon then--FangCoupon GoldenTicket
                        CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
                            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
                        end)
                    else
                        CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10002, function()
                            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
                        end)
                    end
                end]]
            end
        end
        local broadcastModel = GameModules.ModelMgr:GetModel(EModelType.Broadcast)
        local oneRoundFightData = broadcastModel:GetOneGameEndAwardData();
        if oneRoundFightData ~= nil then
            local back_handler = function()
                local back_handler2 = function()
                    self:OnClickExit()
                end
                self:OnStageUpgrade(function()
                    --检查是否有好感度变化,如果有,先播放完好感度相关再执行下面的
                    ---@type FavorabilitySettlementModel
                    local FavorabilitySettlementModel = GameModules.ModelMgr:GetModel(EModelType.FavorabilitySettlement)
                    FavorabilitySettlementModel:PopFavorabilityPanel(again_handler,back_handler2)
                end)
            end

            if oneRoundFightData.sizeType == EnumDefine.HuSizeType.YiMan or oneRoundFightData.sizeType == EnumDefine.HuSizeType.TwoYiMan then--GameResultFinal
                UIHelper.ShowView(UIViewDef.ActivityOneRoundFightReward,oneRoundFightData,function()
                    back_handler()
                    self:OnHandleReward()
                end)
            else
                CommonHelper.ShowReward(oneRoundFightData.itemList,function()
                    back_handler()
                    self:OnHandleReward()
                end,"yijuzhan2_biaoti_jiangli_"..oneRoundFightData.sizeType.."fan")
            end
            broadcastModel:ClearOneGameEndAwardData();
            return true;
        end
        self:OnHandleReward()
    end
    return false,again_handler
end

-- 结算停留用单调时钟，切后台后按真实经过时间退出，不累计漏掉的 tick。
function M:OnPurgatoryResultTimer()
    local left = math.max(0, math.ceil(self.purgatoryResultDeadline - UnityEngine.Time.realtimeSinceStartup))
    self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color> (%ss)", i18NStr.COMMON_NAME_OK, left)
    if left <= 0 then
        self:OnClickExit()
    end
end

function M:OnCountDownTimer()
    self.count_time = self.count_time - 1
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color> (%ss)", i18NStr.COMMON_NAME_OK, self.count_time)
    local options = self.room_data.options
    local is_office_match = self:IsMatchRankMode();
    if self.count_time <= 0 then
        --进入官方赛结算界面
        if is_office_match and self.room_data.options.game_play ~= EnumDefine.GamePlayType.OneRoundFight and self.room_data.options.game_play ~= EnumDefine.GamePlayType.OneRoundFightLobby then
            self:OnClickExit()
        else
            uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>", i18NStr.COMMON_NAME_OK)
        end
    end
end

function M:OnUserSalvage()
    local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
    gameReplay:HandleUserSalvage()
end

function M:OnStageUpgrade(call_back)
    local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
    gameReplay:HandleStageUpgrade(call_back)
end

function M:OnHandleReward()
    local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
    gameReplay:HandleReward()
end

function M:OnHandleNoAward()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    game:TryPopAbnormalNoAward()
end

function M:OnGuideClickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.CloseFinal then
        self:OnClickExit()
    end
end

function M:OnCollectPaiPu(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    if data.isCancel then
        self.cur_collection_state = false
        --取消收藏
        uiElemsBinder.collected:SetActive(false)
        uiElemsBinder.collect:SetActive(true)
    else
        self.cur_collection_state = true
        uiElemsBinder.collected:SetActive(true)
        uiElemsBinder.collect:SetActive(false)
    end
end

function M:OnPaiPuAnalysis(data,req_data)
    
    --数据总结
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local aILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local roomId
    if self.is_replay and not self.is_watching then
        roomId = replayModel:GetRoomID()
    else
        roomId = normalGameModel:GetRoomID()
    end
    if roomId == nil and self.is_watching then
        roomId = replayModel:GetRoomID()
    end
    --稳妥兼容 年后优化  实际上应该直接  roomId = req_data.roomID 就好了
    if req_data and req_data.roomID and req_data.roomID ~= roomId then
        roomId = req_data.roomID
    end

    if data and data.needWait then
        --打开loading页面，10秒后关闭并且申请数据
        UIHelper.ShowView(UIViewDef.AILogAnalyze,roomId,self.my_user_id)
    else
        
        local pai_pu_id = nil
        if self.is_replay and not self.is_watching then
            local catch_data = self.replayModel:GetPaiPuViewData()
            if catch_data  then
                if catch_data.paiPuId == nil or catch_data.paiPuId == "" then

                    pai_pu_id = catch_data.paiPuNotId
                else
                    pai_pu_id = catch_data.paiPuId
                end
            else
                local cur_room_data = self.replayModel:GetCurRoomData()
                if cur_room_data then
                    pai_pu_id = cur_room_data.paiPuId
                end
            end

        else
            if self.room_end_data and  self.room_end_data.pai_pu_id then
                pai_pu_id = self.room_end_data.pai_pu_id
            end
        end
        aILogModel:paiPuAnalysisOverview(roomId,pai_pu_id)
    end
end

function M:OnPaiPuAnalysisOverview(data,req_data)
    UIHelper.ShowView(UIViewDef.MatchSummarize)
end

function M:OnCmdPaiPuAnalysisResult(data)
    local aILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    local pai_pu_id = nil
    if self.is_replay and not self.is_watching then
        local catch_data = self.replayModel:GetPaiPuViewData()
        if catch_data  then
            if catch_data.paiPuId == nil or catch_data.paiPuId == "" then

                pai_pu_id = catch_data.paiPuNotId
            else
                pai_pu_id = catch_data.paiPuId
            end
        else
            local cur_room_data = self.replayModel:GetCurRoomData()
            if cur_room_data then
                pai_pu_id = cur_room_data.paiPuId
            end
        end
    else
        if self.room_end_data and  self.room_end_data.pai_pu_id then
            pai_pu_id = self.room_end_data.pai_pu_id
        end
    end   
    aILogModel:paiPuAnalysisOverview(data.roomID,pai_pu_id)
end

function M:OnunoGameConfig()
    --再玩一次
    local model = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
    model:PlayAgain( self.room_data.options.player_count,self.room_data.options.round)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.bleedInfoTxt.text = i18NStr.Fury_Waves_Result_Button
end

return M
