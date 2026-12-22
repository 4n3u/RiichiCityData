--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/4/29 13:00:13
    Comment: 房间主界面
]]
local TimerTable = require "Common/TimerTable"
local SpriteLoader = require "Modules/Resource/SpriteLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local pos_desc = {
    [1] ="Inning_pic_start_dong",
    [2] ="Inning_pic_start_dong",
    [3] ="Inning_pic_start_dong",
    [4] ="Inning_pic_start_dong",
    [5] ="Inning_pic_start_nan",
    [6] ="Inning_pic_start_nan",
    [7] ="Inning_pic_start_nan",
    [8] ="Inning_pic_start_nan",
    [9] ="Inning_pic_start_xi",
    [10] ="Inning_pic_start_xi",
    [11] ="Inning_pic_start_xi",
    [12] ="Inning_pic_start_xi",
    [13] ="Inning_pic_start_bei",
    [14] ="Inning_pic_start_bei",
    [15] ="Inning_pic_start_bei",
    [16] ="Inning_pic_start_bei",
}
local blue_color = Color.New(122 / 255, 177 / 255, 229 / 255, 1)
local white_color = Color.New(1, 1, 1, 1)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --加载桌子关效
    self.mjTable_light_id = GameModules.EffectMgr:PlayEffect(EResType.Effect, "e2d_mjtable_light", EffectType.UI_FISHCOMBAT)
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.turnInfoBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.turnInfo);
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)

    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.Room.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.sign_gang_bao_list = nil
    self.aK2PCountDownTimer = nil
    self.roomEndTime = 0
    self.is_be_out = false

end

function M:OnInitChildView()
    local tmpParentTrans = self.uiElemsBinder.childViewRootTrans

    self:CreateChildView(
        tmpParentTrans,
        UISubViewDef.RoomPlayersInfo,
        self.uiElemsBinder.roomPlayersInfoViewGo
    )
end

--[[
]]
function M:OnShow(enter_room_data, is_replay)
    self.timerTable = TimerTable.new()
    self.is_replay = is_replay
    self.is_guide = CommonHelper.IsInGuide()
    self:ShowAllChildView(enter_room_data, is_replay)
    self:UpdateNetQuality()
    if enter_room_data.options.game_mode == EnumDefine.GameModeType.YouYou then
        UIHelper.ShowView(UIViewDef.YouYouOper,enter_room_data) 
    end
    
    --血流麻将
    if enter_room_data.options.game_mode == EnumDefine.GameModeType.Bleed then
        UIHelper.ShowView(UIViewDef.BleedOper,enter_room_data)
    end
    
    UIHelper.ShowView(UIViewDef.PlayerOper, is_replay, enter_room_data)

    local options = enter_room_data.options
    self.room_data = enter_room_data
    local is_friend_room = options.game_play == EnumDefine.GamePlayType.Friend
    
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.chatBtn:SetActive(not is_replay and options.is_open_face)
    uiElemsBinder.spaceXt:SetActive(not is_replay and options.is_open_face)
    

    uiElemsBinder.chatVoiceRoot:SetActive(not is_replay and is_friend_room and options.is_open_voice)
    self:OnUpdateGameInfo(0, 0)

    self.uiElemsBinder.exitBtn:SetActive(is_replay)
    if not (is_replay or self.is_guide) then
        local isShowExitBtn = is_friend_room or options.game_play == EnumDefine.GamePlayType.LeisureQingYiSeTrial or  options.game_play == EnumDefine.GamePlayType.MahjongStudy or options.game_play == EnumDefine.GamePlayType.TwoPlay
        self.uiElemsBinder.exitBtn:SetActive(isShowExitBtn)
    end
    
    if enter_room_data.hand_status and type(enter_room_data.hand_status) == "table" then
        self:OnUpdateShaCode(enter_room_data.hand_status.hand_cards_sha_256)
    end
    --Sha256按钮
    self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    if options.game_play == EnumDefine.GamePlayType.Purgatory and not (is_replay or self.is_watching) then
        self.purgatoryExitRequested = false
        self.purgatoryTableEnded = false
        GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
        Event.AddSelfListener(self, NetEvt.cmd_purgatory_player_out, self.OnPurgatoryPlayerOut)
        self:RefreshPurgatoryExitButton()
    end

    self.shaShowTimer = nil
 
    self.uiElemsBinder.settingBtn:SetActive(self.is_guide == false)
    self.uiElemsBinder.ruleBtn:SetActive(self.is_guide == false)
    if self.room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
        self.uiElemsBinder.oneRoundHelpBtn:SetActive(true)
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.YouYou and (not self.is_guide) then
        self.uiElemsBinder.oneRoundHelpBtn:SetActive(true)
    else
        self.uiElemsBinder.oneRoundHelpBtn:SetActive(false)
    end
    self.uiElemsBinder.ak2PRuleBtn:SetActive(options.game_mode == EnumDefine.GameModeType.AK2P)

    --是否显示AI牌谱分析按钮
    local isShowAIBtn = self:IsShowAIBtn(options,enter_room_data)
    self.uiElemsBinder.aILogBtn:SetActive(isShowAIBtn)

    self.uiElemsBinder.gmBtnGo.gameObject:SetActive(AppInfo.GM)
    self:UpdateLanguage()
    self.is_voice_down = false
    self.has_sha_code = true
    self:UpdateBaoCards()

    --韩语半grac
    if CommonHelper.IsDisplayGrac() and not enter_room_data.is_reconnect then
        uiElemsBinder.gracRoot:SetActive(false)
        local duration = 5
        if is_replay then
            duration = 3
        end
        self.timerTable:Append(function()
            uiElemsBinder.gracRoot:SetActive(false)
        end, duration, 1)
    else
        uiElemsBinder.gracRoot:SetActive(false)
    end

    --引导不显示宝牌等其他信息,但是悠悠麻将引导需要显示
    local is_in_guide = CommonHelper.IsInGuide()
    local stage = self.guideModel:GetGuideStage()
    if is_in_guide then
        if stage == 2065 then
            uiElemsBinder.infoBg:SetActive(true)
        else
            uiElemsBinder.infoBg:SetActive(false) 
        end
    else
        uiElemsBinder.infoBg:SetActive(true)
    end

    if not enter_room_data.is_reconnect then
        self:RandomPlayAudios()
    end

    --台湾麻将
    if options.game_mode == EnumDefine.GameModeType.TaiWan then
        uiElemsBinder.taiWanNode:SetActive(true)
        uiElemsBinder.infoBg:SetActive(false)
        uiElemsBinder.twoPlayer:SetActive(false)
    elseif options.game_mode == EnumDefine.GameModeType.AK2P then
        uiElemsBinder.taiWanNode:SetActive(false)
        uiElemsBinder.infoBg:SetActive(true)
        uiElemsBinder.aK2PNode:SetActive(true)

        self:OnUpdateAK2PRoundInfo(1, EnumDefine.AK2PGameStage.A)
    else
        ---清一色试炼
        uiElemsBinder.taiWanNode:SetActive(false)
        if options.game_mode == EnumDefine.GameModeType.QingYiSeTrial then
            if options.game_play == EnumDefine.GamePlayType.TwoPlay then
                uiElemsBinder.twoPlayer:SetActive(false)
                uiElemsBinder.actNode:SetActive(true)
            else
                uiElemsBinder.twoPlayer:SetActive(true)
                uiElemsBinder.actNode:SetActive(false)
            end
            uiElemsBinder.infoBg:SetActive(false)
        else
            uiElemsBinder.twoPlayer:SetActive(false)
        end
    end

    --自建赛--房主显示菜单按钮
    local is_master = false
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    if options.game_play == EnumDefine.GamePlayType.Match and not is_replay then
        if options.match_type == EnumDefine.MatchType.SelfBuild then
            --是否是管理员
            for k,v in pairs(enter_room_data.players or {}) do
                if v.user.user_id == my_user_id then
                    is_master = v.user.is_self_manager
                    break
                end
            end
        end
    end

    uiElemsBinder.menuBtn:SetActive(is_master)
    local isWatchingWindow = CommonHelper.IsWatchingWindow()
    self.uiElemsBinder.netBg.gameObject:SetActive(not isWatchingWindow)
    self.uiElemsBinder.rightTop:SetActive(not isWatchingWindow)

    DeviceManager.AdjustAntiAliasing(true);
    print("AdjustAntiAliasingRoom ",UnityEngine.QualitySettings.antiAliasing);
    --血流玩法修改
    if options.game_mode == EnumDefine.GameModeType.DirectiveWar or (options.game_mode == EnumDefine.GameModeType.Bleed and (not self.is_replay)) then

        uiElemsBinder.directiveLogBtn:SetActive(true)
        uiElemsBinder.layoutRtf.anchoredPosition = cache_vec3:Set(-52,294,0)
        --做UI变换
        local chat_img = uiElemsBinder.chatBtnImg
        if chat_img then
            chat_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DirectiveWar","btn_expression_z")
            chat_img:SetNativeSize()
        end
        local dir_img = uiElemsBinder.directiveLogImg
        if dir_img then
            dir_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DirectiveWar","btn_card_record_z")
            dir_img:SetNativeSize()
        end
        local voice_img = uiElemsBinder.chatVoiceImg
        if voice_img then
            voice_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DirectiveWar","btn_voice")
            voice_img:SetNativeSize()
        end
        uiElemsBinder.space:SetActive(false)
        if options.game_mode == EnumDefine.GameModeType.DirectiveWar then
            self.directiveMiddleModel:SetSpaceCardInfo(uiElemsBinder.siteBtn)
            self.directiveMiddleModel:SetCardSpawnInfo(uiElemsBinder.directiveLogBtn)
            uiElemsBinder.siteBtn:SetActive(true)    
        end
    else
        uiElemsBinder.directiveLogBtn:SetActive(false)
        uiElemsBinder.siteBtn:SetActive(false)
    end
    self:UpdateRuleRed()

    --牌效入口
    local show_px_cal = self:IsShowPaiXiaoCal(options)
    uiElemsBinder.paiXiaoBtn:SetActive(show_px_cal and (self.is_replay and (not self.is_watching)))

    if not self.is_replay and not self.is_guide then
        --新用户进入牌桌可能需要在退出牌桌后弹出特殊礼包
        ---@type ActivityModel
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:CheckNewUserPopGift()
    end
    
    if options.game_play == EnumDefine.GamePlayType.TwoPlay then
        local lycorisRecoilModel =  GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
        if lycorisRecoilModel:GetIsFirstEnterRoom() then 
            UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilGameTip)
            lycorisRecoilModel:SetIsEnterRoomDone()
        end
    end

    local turnInfoBinder = self.turnInfoBinder
    if options.is_game_logo then   
        turnInfoBinder.logo:SetActive(true)
    else
        turnInfoBinder.logo:SetActive(false)
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.chatBtn, self.OnClickChat)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBtn, self.OnClickInfo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExitBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.settingBtn, self.OnClickSetting)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.oneRoundHelpBtn, self.OnClickOneRoundHelpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ak2PRuleBtn, self.OnClickAK2PRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.siteBtn, self.OnClickSite)
    UITools.AddSelfClickHandle(self, uiElemsBinder.directiveLogBtn, self.OnClickDirectiveLog)
    
    UITools.AddSelfClickHandle(self, uiElemsBinder.gmBtnGo, self.OnClickGM)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shaContent, self.OnClickShaContent)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBg, self.OnClickInfoContent)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taiWanNode, self.OnClickInfoContent)
    
    UITools.AddSelfClickHandle(self, uiElemsBinder.aILogBtn,self.OnClickAILogBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.paiXiaoBtn,self.OnClickPaiXiao)
    --自建赛优化
    UITools.AddSelfClickHandle(self, uiElemsBinder.menuBtn, self.OnClickMenu)
    UITools.AddSelfClickHandle(self, uiElemsBinder.pauseBtn, self.OnClickPause)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reStartBtn, self.OnClickReStart)
    UITools.AddSelfClickHandle(self, uiElemsBinder.endBtn, self.OnClickEnd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.netBg, self.OnClickNet)

    uiElemsBinder.eventReaycastFilter.onPointEvent = function() 
        uiElemsBinder.menuBox:SetActive(false)
    end
    UITools.AddSelfLongPressHandle(self, uiElemsBinder.chatVoice, self.OnLongPressChatVoice)
    UITools.AddSelfPointHandle(self, uiElemsBinder.chatVoice, self.OnPressChatVoice)
    UITools.AddSelfOnDrag(self, uiElemsBinder.chatVoice, self.OnDragVoice, self.OnBeginDragVoice, self.OnEndDragVoice)
    Event.AddSelfListener(self, InternalEvt.on_show_baopai_camera_anim, self.OnShowBaoPaiCameraAnim)
    Event.AddSelfListener(self, InternalEvt.UPDATE_NET_QUALITY, self.UpdateNetQuality)
    Event.AddSelfListener(self, InternalEvt.show_all_last, self.OnShowAllLast)
    Event.AddSelfListener(self, InternalEvt.update_game_info, self.OnUpdateGameInfo)
    Event.AddSelfListener(self, InternalEvt.on_official_end, self.OnOfficailEnd)
    Event.AddSelfListener(self, InternalEvt.on_official_start_effect, self.OnOfficialStartEffect)

    Event.AddSelfListener(self, InternalEvt.on_game_final_click_exit, self.OnGameFinalClickExit)
    Event.AddSelfListener(self, InternalEvt.req_send_symbol, self.OnReqSendSymbol)
    Event.AddSelfListener(self, InternalEvt.open_chat_panel, self.OnOpenChatPanel)
    Event.AddSelfListener(self, InternalEvt.close_chat_panel, self.OnCloseChatPanel)
    Event.AddSelfListener(self, InternalEvt.update_sha_code,self.OnUpdateShaCode)
    Event.AddSelfListener(self, InternalEvt.action_gang_bao_pai_brc, self.OnGangBaoPaiBrc)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
    Event.AddSelfListener(self, InternalEvt.sign_cards_inui, self.OnSignCardsInUI)
    --接受好友邀请
    Event.AddSelfListener(self, InternalEvt.inviteAccept, self.OnInviteAccept)

    --引导中途退出
    Event.AddSelfListener(self, InternalEvt.on_stu_guide_exit, self.OnStuGuideExit)

    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_TILE_WG, self.OnChangeTileWG)
    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_CHANG_TYPE, self.OnChangeChangType)

    Event.AddSelfListener(self, InternalEvt.window_exit_room, self.OnClickExitBtn)
    Event.AddSelfListener(self, InternalEvt.UPDATE_NET_LINE, self.OnUpdateNetLine)
    Event.AddSelfListener(self,InternalEvt.tip_any_where,self.OnTipAnyWhere)
    Event.AddSelfListener(self, InternalEvt.on_show_tips_game_end, self.OnShowTipsGameEnd)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_overwrite, self.OnReplayAnalyzeOverWrite)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.UpdateRuleRed)
    Event.AddSelfListener(self, InternalEvt.on_bleed_disuse_update_state, self.OnBleedDisuseUpdateState)
    Event.AddSelfListener(self, InternalEvt.on_purgatory_disuse_update_state, self.RefreshPurgatoryExitButton)
    
    
    --暂停
    Event.AddSelfListener(self, NetEvt.cmd_room_pause, self.OnCMDRoomPause)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.OnCMDGameStart)
    Event.AddSelfListener(self, NetEvt.cmd_game_end, self.OnCMDGameEnd)
    Event.AddSelfListener(self, NetEvt.rsp_out_leave_room, self.OnRspOutLeaveRoom)

    -- AK二人麻将
    Event.AddSelfListener(self, InternalEvt.on_update_ak2p_round_info, self.OnUpdateAK2PRoundInfo)
    Event.AddSelfListener(self, InternalEvt.on_bleed_hu_display, self.OnBleedHuDisplay)
    Event.AddSelfListener(self,InternalEvt.on_update_player_score,self.OnUpdatePlayerScore)

    Event.AddSelfListener(self, InternalEvt.on_purgatory_hu_display, self.OnPurgatoryHuDisplay)
end

function M:OnOpenChatPanel( ... )
    self.uiElemsBinder.chatBtn:SetActive(false)
end

function M:OnCloseChatPanel( ... )
    self.uiElemsBinder.chatBtn:SetActive(true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    DeviceManager.AdjustAntiAliasing(false);
    if self.mjTable_light_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.mjTable_light_id)
        self.mjTable_light_id = nil
    end
    self:StopAK2PCountDownTimer()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopAllLastTimer()
    self:StopOfficeEndTimer()
    self:StopTipsEndTimer()
    self:StopOfficialStartEffect()
end

--界面销毁
function M:OnDestroy()
    
end

function M:OnClickChat()
    if GameModules.UIMgr:IsViewShow(UIViewDef.Chat.viewName) then
        UIHelper.HideView(UIViewDef.Chat)
    else
        UIHelper.ShowView(UIViewDef.Chat)
    end
end

function M:OnShowBaoPaiCameraAnim()
    local gameTable = GameModules.ProceMgr:GetCurrProce():GetGame().gameTable;
    if gameTable ~= nil then
        UIHelper.HideView(UIViewDef.PersonalPopup)
        UIHelper.HideView(UIViewDef.GameHelpDetail)
        UIHelper.HideView(UIViewDef.GameSet)
        UIHelper.HideView(UIViewDef.ChatVoice)
        UIHelper.HideView(UIViewDef.Chat)
        self.uiElemsBinder.root:SetActive(false)
        local ben_chang_num = gameTable.ben_chang_num;
        local idx = gameTable.round_idx
        self.uiElemsBinder.turnInfo:SetActive(true);
        local nodeAnimator = self.uiElemsBinder.turnInfo:GetComponent(typeof(csharp.Animator))
        nodeAnimator:Update(0)
        Event.Brocast(InternalEvt.baopai_anim_done,false)
        self.timerTable:Append(function ( ... )
            self.uiElemsBinder.turnInfo:SetActive(false);
            Event.Brocast(InternalEvt.baopai_anim_done,true)
        end,1.6,1);
        self.timerTable:Append(function ( ... )
            self.uiElemsBinder.root:SetActive(true)
            self.uiElemsBinder.roomPanelAnim:Play("RoomPanel_Into",0,0)
            self.uiElemsBinder.chatBtnAnim:Play("ChatBtn_Open",0,0)
            Event.Brocast(InternalEvt.hide_operate_btn,false)
        end,2,1);

        local pos = math.ceil(idx/4);
        local turn = idx%4;
        if turn == 0 then
            turn = 4;
        end
        if self.room_data.options.round == 3 then--一局战

        end
        self.turnInfoBinder.leftTurnPos.sprite = LocalizationUtil.GetLanSprite("Inning_pic_start_pos_"..pos, "RoomUI", self.uiResLoaderCmptCache, SpriteStrategy.CNUseJP)  --self.uiResLoaderCmptCache:LoadAtlasSpr("RoomUI", "Inning_pic_start_pos_"..pos)
        
        self.turnInfoBinder.leftTurnPos:SetNativeSize();
        self.turnInfoBinder.leftTurnCount:SetNativeSize();
        --leftTurn
        self.turnInfoBinder.rightTurnCount.text = ben_chang_num;
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            self.turnInfoBinder.leftTurn.gameObject:SetActive(false)
            self.turnInfoBinder.leftTurnCount.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomUI", "Inning_pic_start_"..turn)
            self.turnInfoBinder.leftTurnCount:SetNativeSize()
        else
            self.turnInfoBinder.leftTurn.gameObject:SetActive(true)
            self.turnInfoBinder.leftTurnCount.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomUI", "Inning_pic_start_turn_"..turn)
            self.turnInfoBinder.leftTurnCount:SetNativeSize()
        end
    end
end
function M:OnClickInfo()
    --test
    -- if self.is_show_sprite then
    --     self.is_show_sprite = false
    -- else
    --     self.is_show_sprite = true
    -- end
    -- local gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
    --local tong_card

    --local player = gameReplay.gameTable.playerChairList[3]
    -- for __, card in ipairs(player.discardList) do
    --     if card:GetFlag() & 0xF0 == 0x00 then
    --         tong_card = card
    --         local main_tex = tong_card.dataBinder.smallTextureCmp.meshRender.sharedMaterial:GetTexture("_MeshMainTex")
    --         local log_str = string.format("%x calculatedMipmapLevel:%s, desiredMipmapLevel:%s, mipMapBias:%s", tong_card:GetFlag(), main_tex.calculatedMipmapLevel, main_tex.desiredMipmapLevel, main_tex.mipMapBias)
    --         logWarn(log_str)
    --         main_tex.mipMapBias = -2
    --     end
    -- end
    -- if tong_card ~= nil then
    --     --local main_tex = tong_card.dataBinder.smallTextureCmp.meshRender.sharedMaterial.mainTexture
    --     local main_tex = tong_card.dataBinder.smallTextureCmp.meshRender.sharedMaterial:GetTexture("_MeshMainTex")
    --     CommonHelper.ShowTips(string.format("%x calculatedMipmapLevel:%s, desiredMipmapLevel:%s, mipMapBias:%s", tong_card:GetFlag(), main_tex.calculatedMipmapLevel, main_tex.desiredMipmapLevel, main_tex.mipMapBias))
    -- end
    --local test_res = "MjTile_TestMipMap"
    -- local resLoad = self:GetComponent(EUIComponentType.ResLoader)
    -- local test_res = "MjTile_TestSprite"
    -- if not self.is_show_sprite then
    --     test_res = "MjTile"
    -- end
    -- local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, test_res)
    -- local flag_to_small_tex = GameHelper.GetSamllTexCfg()
    -- local flags = {}
    -- for flag, _ in pairs(flag_to_small_tex) do
    --     table.insert(flags, flag)
    -- end
    -- local flag_idx = 1
    -- for _, player in ipairs(gameReplay.gameTable.playerChairList) do
    --     UIHelper.DestroyChildObj(player.discardNode)
    --     for i = 1, 6 do
    --         if flag_idx > #flags then
    --             flag_idx = 1
    --         end
    --         local flag = flags[flag_idx]
    --         local go = FunctionUtil.newObject(prefab, player.discardNode)
    --         go.transform.localPosition = Vector3.New((i - 1) * GameParam.MjCardW, 0, 0)
    --         go.transform.localEulerAngles = Vector3.New(0, 0, 0)
    --         if self.is_show_sprite then
    --             local sprite = go.transform:Find("MjTile/New Sprite"):GetComponent(typeof(csharp.SpriteRenderer))
    --             sprite.sprite = resLoad:LoadAtlasSpr(EnumDefine.AtlasName.Cards, GameHelper.GetTexNameByFlag(flag))
    --         else
    --             local dataBinder = csharp.LuaDataBinderComp.GetOrAdd(go)
    --             dataBinder.textureCmp.gameObject:SetActive(false)
    --             dataBinder.smallTextureCmp.gameObject:SetActive(true)
    --             dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
    --         end
            
    --         flag_idx = flag_idx + 1
    --     end

    --     for i = 1, 6 do
    --         if flag_idx > #flags then
    --             flag_idx = 1
    --         end
    --         local flag = flags[flag_idx]

    --         local go = FunctionUtil.newObject(prefab, player.discardNode)
    --         go.transform.localPosition = Vector3.New((i - 1) * GameParam.MjCardW, 0, GameParam.MjCardH)
    --         go.transform.localEulerAngles = Vector3.New(0, 0, 0)
    --         if self.is_show_sprite then
    --             local sprite = go.transform:Find("MjTile/New Sprite"):GetComponent(typeof(csharp.SpriteRenderer))
    --             sprite.sprite = resLoad:LoadAtlasSpr(EnumDefine.AtlasName.Cards, GameHelper.GetTexNameByFlag(flag))
    --         else
    --             local dataBinder = csharp.LuaDataBinderComp.GetOrAdd(go)
    --             dataBinder.textureCmp.gameObject:SetActive(false)
    --             dataBinder.smallTextureCmp.gameObject:SetActive(true)
    --             dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
    --         end
            
    --         flag_idx = flag_idx + 1
    --     end
    -- end
end

function M:OnUpdateNetLine()
    if ServerConnecter.IsConnecting() == false then
        ServerConnecter.StopConnect()
        ServerConnecter.ReconnectGame()
    end
end

function M:OnTipAnyWhere(tip_where)

    if tip_where == EnumDefine.TipWhereType.RoomSet then
        local show_red = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.SlienceSet)
        if show_red then
            local pos = self.uiElemsBinder.settingBtn.transform.position
            UIHelper.ShowView(UIViewDef.TipAnyWhere,tip_where,pos) 
            self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.SlienceSet})
        end
    end
end

function M:IsGameStart()
    local normalGame = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    return normalGame:GetGameStartData() ~= nil
end

function M:OnClickExitBtn()

    if self.is_be_out and (not self.is_replay) then
        --血流玩法自己被击飞
        local tips = i18NStr.Fury_Waves_Exit_Tips
        CommonHelper.ShowConfirm(tips,function ()
            local normalGame = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
            normalGame:ReqOutLeaveRoom()
        end)
        return
    end

    if not self.is_replay and self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        local exitBtn = self.uiElemsBinder.exitBtn
        if exitBtn.activeSelf and not self.is_watching then
            CommonHelper.ShowConfirm(i18NStr.Fury_Waves_Exit_Tips, function()
                if self.IsShow and exitBtn.activeSelf then
                    self.purgatoryExitRequested = true
                    exitBtn:SetActive(false)
                    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqOutLeaveRoom()
                end
            end)
        end
        return
    end

    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local is_review_guide,is_continuous_review,is_newbieArea,is_fromZhique = guideModel:GetIsReview()
    

    if not self.is_replay and (self.room_data.options.game_play == EnumDefine.GamePlayType.Friend or self.room_data.options.game_play == EnumDefine.GamePlayType.LeisureQingYiSeTrial) then
        if not self:IsGameStart() then
            -- 没有game_start不给按退出
            return
        end

        if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            if UIHelper.IsViewShow(UIViewDef.SeventeenSelectCard) then
                CommonHelper.ShowTips(i18NStr.Seventeen_Steps_Exit_Error)
                return
            end
        end

        if UIHelper.IsViewShow(UIViewDef.Vote) then
            local voteView = UIHelper.FindView(UIViewDef.Vote)
            voteView:PutAway(false)
            return
        end
        if UIHelper.IsViewShow(UIViewDef.VoteProgress) then
            local voteProgressView = UIHelper.FindView(UIViewDef.VoteProgress)
            voteProgressView:PutAway(false)
            return
        end

        UIHelper.ShowView(UIViewDef.VoteConfirm,self.room_data.options.player_count)
        return
    end

    if not self.is_replay and self.room_data.options.game_play == EnumDefine.GamePlayType.MahjongStudy then
        local msg = i18NStr.ai_study_academy_training_game_popup
        CommonHelper.ShowConfirm(msg,function ()
            local normalGame = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
            normalGame:ReqTerminationRoom()
        end)
        return
    end

    if not self.is_replay and self.room_data.options.game_play == EnumDefine.GamePlayType.TwoPlay then
        local tip = string.format("%s\n%s",i18NStr.act_lycoris_game_tip_006,i18NStr.act_lycoris_game_tip_007)
        UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilConfirm,tip,function ()
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqExitRoom()
        end)
        return
    end

    local exit_func = function()
        local viewDef = self.room_data.options.viewDef
        local viewParams = self.room_data.options.viewParams
        local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
        local self_del = false
        local options = self.room_data.options
        if options.game_play == EnumDefine.GamePlayType.Match then
            if options.match_type == EnumDefine.MatchType.SelfBuild then
                local be_del_data = matchModel:GetCacheMatchBeDel()
                if  be_del_data then
                    self_del = true
                end
            end
        end

        if self_del then
            --自建賽被刪除
            GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil,nil,function ()
                 local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
                UIHelper.ShowView(UIViewDef.TournamentBuildHall)
                matchModel:PopDelTip()
            end,nil,self.room_data.options.isTinyWatch)
        else
            GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams,nil,nil,nil,self.room_data.options.isTinyWatch)
        end
    end

    local exit_func2 = function()
        UIHelper.HideView(UIViewDef.GuideGame)
        local viewDef = UIViewDef.Hall
        local viewParams = self.room_data.options.viewParams
        GameModules.ProceMgr:ChangeProce(EProceStateType.Guide, viewDef, viewParams,nil,nil,nil,self.room_data.options.isTinyWatch)        
    end
    
    --引导回放用
    local exit_func3 = function()
        UIHelper.HideView(UIViewDef.GuideGame)
        local viewDef = nil
        local viewParams = nil
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams,nil,function ()
            if is_continuous_review then
                --连续回放触发
                guideModel:StartGuide()
            else
                if is_newbieArea == true then
                    if is_fromZhique then
                        UIHelper.ShowView(UIViewDef.MahjongStudyMain)
                        UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgradeStarted,2,false,true)
                    else
                        UIHelper.ShowView(UIViewDef.NewbieAreaMain)
                        UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgrageMain,2)
                    end
                else
                    UIHelper.ShowView(UIViewDef.GuideReview)
                end

            end
        end,nil,self.room_data.options.isTinyWatch)
    end

      --悠悠麻将引导
      local exit_func4 = function()
        UIHelper.HideView(UIViewDef.GuideGame)
        local viewDef = nil
        local viewParams = nil
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams,nil,function ()
            UIHelper.ShowView(UIViewDef.YouYouMahjongMain)
        end,nil,self.room_data.options.isTinyWatch)
    end
    
    --引导内(不可维护)
    if self.is_guide then
        local stage = guideModel:GetGuideStage()
        local root_select = guideModel:GetGuideSelect()
        local sub_select = guideModel:GetGuideSubSelect()
        local is_last = guideModel:IsLastStep()
        local nodeId = guideModel:GetNodeId() --当前的节点

        log("the node id is %s;stage is %s",nodeId,stage)
        if not is_review_guide then

            --基础教学
            if nodeId == 6 then
                if is_last then
                    guideModel:SkipToStage(stage + 1)
                    GameModules.ProceMgr:ChangeProce(EProceStateType.Guide, nil, nil)
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,false,stage,function()
                        --跳过标记结束
                        guideModel:SetCacheGuide(2,nodeId)
                        guideModel:SkipToStage(stage + 1)
                        exit_func2()
                    end)
                end
            end


            if nodeId == 10 then
                --A 不看剧情
                UIHelper.ShowView(UIViewDef.StuGuideExit,false,stage,function()
                    guideModel:SetCacheGuide(2,nodeId)
                    guideModel:SkipToStage(stage + 1)
                    guideModel:StartGuide()
                end)
            end

            if nodeId == 11 then
                
                UIHelper.ShowView(UIViewDef.StuGuideExit,false,stage,function()
                    guideModel:SetCacheGuide(2,nodeId)
                    guideModel:SkipToStage(stage + 1)
                    guideModel:StartGuide()
                end)
            end

            if nodeId == 12 then
                if sub_select == 2 then
                    --不看剧情
                    UIHelper.ShowView(UIViewDef.StuGuideExit,false,stage,function()
                        guideModel:SetCacheGuide(2,nodeId)
                        guideModel:SkipToStage(stage + 1)
                        guideModel:StartGuide()
                    end)
                else
                    if is_last then
                        guideModel:SetCacheGuide(2,nodeId)
                        guideModel:SkipToStage(stage + 1)
                        exit_func2() 
                    else
                        UIHelper.ShowView(UIViewDef.StuGuideExit,false,stage,function()
                            guideModel:SetCacheGuide(2,nodeId)
                            guideModel:SkipToStage(stage + 1)
                            exit_func2()
                        end)
                    end
                end
            end

            if nodeId == 14 then
                if is_last then
                    guideModel:SetCacheGuide(2,nodeId)
                    guideModel:SkipToStage(stage + 1)
                    exit_func2()
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,false,stage,function()
                        guideModel:SetCacheGuide(2,nodeId)
                        guideModel:SkipToStage(stage + 1)
                        exit_func2()
                    end)
                end
            end

            if stage == 2065 then
                if is_last then
                    exit_func4()
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,false,stage,function()
                        exit_func4()
                    end)
                end
            end
        else
            --新手回放
            --第一场
            if stage == 8 then
                if is_last then
                    if is_continuous_review then
                        guideModel:SkipToStage(9)
                    end
                    exit_func3()
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,true,stage,function()
                        if is_continuous_review then
                            guideModel:SkipToStage(9)
                        end
                        exit_func3()
                    end)
                end
            end

            if stage == 11 then
                if is_last then
                    if is_continuous_review then
                        guideModel:SkipToStage(12)
                        guideModel:StartGuide()
                    else
                        exit_func3()
                    end
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,true,stage,function()
                        if is_continuous_review then
                            guideModel:SkipToStage(12)
                            guideModel:StartGuide()
                        else
                            exit_func3()
                        end
                    end)
                end
            end

            if stage == 12 then
                if is_last then
                    if is_continuous_review then
                        guideModel:SkipToStage(13)
                        guideModel:StartGuide()
                    else
                        exit_func3()
                    end
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,true,stage,function()
                        if is_continuous_review then
                            guideModel:SkipToStage(13)
                            guideModel:StartGuide()
                        else
                            exit_func3()
                        end
                    end)
                end
            end

            if stage == 13 then
                if is_last then
                    if is_continuous_review then
                        guideModel:SkipToStage(14)
                        exit_func3()
                    else
                        exit_func3()
                    end
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,true,stage,function()
                        if is_continuous_review then
                            guideModel:SkipToStage(14)
                            exit_func3()
                        else
                            exit_func3()
                        end
                    end)
                end
            end

            if stage == 15 then
                if is_last then
                    if is_continuous_review then
                        guideModel:SkipToStage(16)
                    end
                    exit_func3()
                else
                    UIHelper.ShowView(UIViewDef.StuGuideExit,true,stage,function()
                        if is_continuous_review then
                            guideModel:SkipToStage(16)
                        end
                        exit_func3()
                    end)
                end
            end
        end
    else
        exit_func()
    end
end

function M:OnInviteAccept(roomNum, gameMode)
    local viewDef
    if gameMode == EnumDefine.GameModeType.AK2P then
        viewDef = UIViewDef.AK2PFriendReady
    elseif gameMode == EnumDefine.GameModeType.MemoryMahjong then
        viewDef = UIViewDef.MemoryMahjongRoom
    else
        viewDef = UIViewDef.FriendRoomReady
    end

    local viewParams = roomNum
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams)
end

function M:OnStuGuideExit()
    self:OnClickExitBtn()
end

function M:OnChangeChangType()
    local proce =  GameModules.ProceMgr:GetCurrProce();
    local game = proce:GetGame();
    local gameTable = nil;
    if proce ~= nil and game ~= nil then
        gameTable = game.gameTable;
    end
    if gameTable ~= nil then
        gameTable:UpdateChangFengImg();
    end
end

function M:OnChangeTileWG()
    local is_show_wg = GameParam.ShowMjTileWG
    for idx, card in ipairs(self.uiElemsBinder.baoList) do
        local ele = CommonHelper.GetUIElemBinder(card)
        if ele and ele.cardWG and (ele.cardFlag.gameObject.activeSelf or ele.cardWG.sprite.name == "white") then
            ele.cardWG.gameObject:SetActive(is_show_wg)
        end
    end
end

function M:OnCMDRoomPause(data)
    if data then
        local is_pause = data.IsPause
        local uiElemsBinder = self.uiElemsBinder
        if is_pause then
            uiElemsBinder.pauseBtn:SetActive(false)
            uiElemsBinder.reStartBtn:SetActive(true)
        else
            uiElemsBinder.pauseBtn:SetActive(true)
            uiElemsBinder.reStartBtn:SetActive(false)
        end
        uiElemsBinder.menuBox:SetActive(false)
    end
end


function M:OnCMDEnterRoom( data )
    self.timerTable:Append(function()
        self:UpdateGrandPrixTurn();
    end, 0.1, 1)

    self:TryStartAK2PCountDown()
    self:TryRestorePurgatoryExitButton(data)
end

function M:OnCMDGameStart(data)
    self:TryStartAK2PCountDown()
end

function M:OnCMDGameEnd()
    self:TryStopAK2PCountDown()
    self:TryHidePurgatoryExitButton()
end

function M:OnRspOutLeaveRoom()
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        return
    end

    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil , nil, function()
        UIHelper.ShowView(UIViewDef.LeisureGames, EnumDefine.LeisureGameModeType.Bleed)
        UIHelper.ShowView(UIViewDef.LeisureBleed)
    end,nil)
end

function M:OnPurgatoryPlayerOut()
    if self.purgatoryExitRequested and GameModules.ProceMgr:GetCurrProceType() == EProceStateType.NormalRoom then
        self.purgatoryExitRequested = false
        self:TryHidePurgatoryExitButton()
        local kjGame = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
        kjGame.pendingTableResult = nil
        kjGame:ReturnFromTable()
    end
end

function M:TryStartAK2PCountDown()
    if self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        self:StartAK2PCountDownTimer()
    end
end

function M:TryStopAK2PCountDown()
    if self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        self:StopAK2PCountDownTimer()
    end
end

function M:StartAK2PCountDownTimer()
    self.roomEndTime = self.room_data.options.room_left_time or 0
    self:StopAK2PCountDownTimer()
    self:UpdateAK2PCountDown()
    self.aK2PCountDownTimer = self.timerTable:Append(function()
        self:UpdateAK2PCountDown()
    end, 1, -1)
end

function M:UpdateAK2PCountDown()
    local orgRemainTime = self.roomEndTime - CommonHelper.GetCurrSrvTime()
    local remainTime = math.max(0, orgRemainTime)

    if remainTime > 0 then
        local str = remainTime > 60 and "<color=#58CCF7>%s</color>" or "<color=#FB891B>%s</color>"
        self.uiElemsBinder.aK2PTimeText.text = string.format(str, DateUtil.FormatTime2HMS(remainTime))
    else
        local str = "<color=#D73C3C>%s</color>"
        self.uiElemsBinder.aK2PTimeText.text = string.format(str, i18NStr.act_ak_2p_final)
    end
    self.uiElemsBinder.aK2PTimeout:SetActive(remainTime <= 0)

    if orgRemainTime == 60 then
        SoundManager.Play(EnumDefine.SoundName.AK2P_Time60, SoundType.GameAct)
    elseif orgRemainTime == 0 then
        SoundManager.Play(EnumDefine.SoundName.AK2P_Time0, SoundType.GameAct)
    end
end

function M:StopAK2PCountDownTimer()
    if self.aK2PCountDownTimer then
        self.aK2PCountDownTimer:Stop()
        self.aK2PCountDownTimer = nil
    end
end

function M:OnLongPressChatVoice()
    if not self.is_micro_permission then
        return
    end

    local len = csharp.Microphone.devices.Length
    if len <= 0 then
        CommonHelper.ShowTips(i18NStr.MICROPHONE_DEVICE_NON_EXIST)
        return
    end
    if not CommonHelper.CheckMicroPhonePermission() then
        return
    end
    UIHelper.ShowView(UIViewDef.ChatVoice)
end

function M:OnPressChatVoice(is_down)
    if is_down then
        self.is_micro_permission = true
        if not CommonHelper.CheckMicroPhonePermission() then
            self.is_micro_permission = false
            log("check micro permission fail")
            CommonHelper.RequestMicroPhonePermission(function()
                log("roomview on get microphone permission")
                UIHelper.HideView(UIViewDef.ChatVoice)
            end)
            return
        end
    end
    local uiElemsBinder = self.uiElemsBinder
    if not is_down then
        self.is_voice_down = false
        UIHelper.HideView(UIViewDef.ChatVoice)
        uiElemsBinder.chatVoice.transform.sizeDelta = Vector2.New(110, 110)
    else
        self.is_voice_down = true
        uiElemsBinder.chatVoice.transform.sizeDelta = Vector2.New(1100, 1100)
    end
end

function M:OnDragVoice(eventData)
    local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.chatVoice.transform, eventData.position)
    --log("b:%s, localPos:%s,%s", b, localPos.x, localPos.y)
    --log("drag pos %s,%s", eventData.position.x, eventData.position.y)
    if localPos.y > 50 then
        Event.Brocast(InternalEvt.on_voice_drag, true)
    else
        Event.Brocast(InternalEvt.on_voice_drag, false)
    end
end

function M:OnBeginDragVoice(eventData)
    --self.voice_begin_pos = eventData.position
    --log("drag start pos %s,%s", eventData.position.x, eventData.position.y)
end

function M:OnEndDragVoice(eventData)
    -- local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.chatVoice.transform, eventData.position)
    -- log("b:%s, localPos:%s,%s", b, localPos.x, localPos.y)
    -- log("drag end pos %s,%s", eventData.position.x, eventData.position.y)
    -- if localPos.y > 50 then
    --     Event.Brocast(InternalEvt.on_voice_enddrag, true)
    -- else
    --     Event.Brocast(InternalEvt.on_voice_enddrag, false)
    -- end
end

function M:GetNearPos(user_id)

    for k,v in pairs(self.table_set_list or {}) do
        if v.user_id == user_id then
            return k
        end
    end
    return  0
end

function M:OnGameFinalClickExit(room_end_data)
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        -- 逃杀使用进桌时记录的场次和轮次返回小游戏。
        if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Hall then
            GameModules.ModelMgr:GetModel(EModelType.KJGameModel):ReturnFromTable()
        end
        return
    end
    if self.is_replay or self.is_guide then
        self:OnClickExitBtn()
    else
        local options = self.room_data.options
        local roll_aim = nil
        if options.game_play ~= EnumDefine.GamePlayType.Match and options.game_play ~= EnumDefine.GamePlayType.OneRoundFight and options.game_play ~= EnumDefine.GamePlayType.OneRoundFightLobby and
         options.game_play ~= EnumDefine.GamePlayType.Friend and options.game_play ~= EnumDefine.GamePlayType.LeisureDirectiveWar and options.game_play ~= EnumDefine.GamePlayType.LeisureQingYiSeTrial
         and options.game_play ~= EnumDefine.GamePlayType.LeisureTaiWan and options.game_mode ~= EnumDefine.GameModeType.AK2P and options.game_play ~= EnumDefine.GamePlayType.AIChallenge
         and options.game_play ~= EnumDefine.GamePlayType.YouYou and options.game_mode ~= EnumDefine.GameModeType.Seventeen
         and options.game_play ~= EnumDefine.GamePlayType.MahjongStudy 
         and options.game_play ~= EnumDefine.GamePlayType.BleedMahjong 
         and options.game_mode ~= EnumDefine.GameModeType.QingYiSeTrial
         and options.game_mode ~= EnumDefine.GameModeType.Hidden
         then
            roll_aim = EnumDefine.RollAimType.ToInQuick
        end
        local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local reviewGuide = GameModules.ModelMgr:GetModel(EModelType.ReviewGuide)
        local returnReviewType = reviewGuide:TakeRoomReturnGuide(normalModel:GetRoomID(), options, room_end_data)
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil , nil, function()
            if options.game_play == EnumDefine.GamePlayType.Match then
                if options.match_type == EnumDefine.MatchType.SelfBuild then
             
                    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
                    local be_del_data = matchModel:GetCacheMatchBeDel()
                    if not be_del_data then
                        UIHelper.ShowView(UIViewDef.TournamentBuildHall)
                        --在請求進入自建賽
                        matchModel:enterSelfBuild(options.self_match_id, options.enter_password, true)
                    else
                        matchModel:PopDelTip()
                    end
                elseif options.match_type == EnumDefine.MatchType.FLHSRace then
                    local param = 3
                    if options.viewDef and options.viewParams and options.viewDef.viewName == UIViewDef.StarActivity.viewName then
                        param = options.viewParams
                    end
                    UIHelper.ShowView(UIViewDef.StarActivity,param)
                else
                    UIHelper.ShowView(UIViewDef.TournamentOffice)
                end
            elseif options.game_play == EnumDefine.GamePlayType.OneRoundFight or options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
                --2025.01 一局战出现役满，回到一局战界面后  需要弹出好评弹窗
                local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
                local firstSeat=room_end_data ~= nil and room_end_data.user_data[1].user_id == my_user_id
                if normalModel:IsPlayerYiman(my_user_id) and firstSeat then
                    log("引导弹窗打印：引导弹窗打印：一局战出现役满：")
                    CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.OneRoundFight)
                end
                UIHelper.ShowView(UIViewDef.ActivityOneRoundFight,nil,true)

            elseif options.game_play == EnumDefine.GamePlayType.Friend then
                if options.game_mode == EnumDefine.GameModeType.AK2P then
                    local ak2PModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
                    ak2PModel:JumpFriendRoomReady(options.friend_number)
                else
                    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
                    local friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
                    friendRoomModel:JumpFriendRoomReady(options.friend_number,my_user_id)
                    --顯示好評
                    --2025.01 取消 友人场，总分第一名结束，回到段位场二级界面时弹出
                    --[[
                    if room_end_data ~= nil and room_end_data.user_data[1].user_id == my_user_id then
                        --第一名
                        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.FriendResult)
                    end
                    --]]
                end
            elseif options.game_play == EnumDefine.GamePlayType.LeisureTaiWan then

                UIHelper.ShowView(UIViewDef.TaiwanMahjongEnter)
            elseif options.game_play == EnumDefine.GamePlayType.YouYou then
                UIHelper.ShowView(UIViewDef.YouYouMahjongMain)
            elseif options.game_play == EnumDefine.GamePlayType.TwoPlay then
                local activityModel =  GameModules.ModelMgr:GetModel(EModelType.Activity)
                local aimActivty = activityModel:GetAimActivityByType(EnumDefine.ActivityType.LycorisRecoil)
                if aimActivty then
                    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilMain,aimActivty)
                    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilGame,aimActivty)
                end
            elseif options.game_play == EnumDefine.GamePlayType.BleedMahjong then
                UIHelper.ShowView(UIViewDef.LeisureGames, EnumDefine.LeisureGameModeType.Bleed)
                UIHelper.ShowView(UIViewDef.LeisureBleed)
                reviewGuide:CheckRoomReturnGuidePop(returnReviewType)
            elseif options.game_play == EnumDefine.GamePlayType.MahjongStudy then
               UIHelper.ShowView(UIViewDef.MahjongStudyMain,2,true)
            elseif options.game_play == EnumDefine.GameModeType.DirectiveWar then
                local activityModel =  GameModules.ModelMgr:GetModel(EModelType.Activity)
                local aimActivty = activityModel:GetAimActivityByType(EnumDefine.ActivityType.AfterSchool)
                if activityModel:CheckActIsStart(aimActivty) then
                    UIHelper.ShowView(UIViewDef.ActivityAfterSchoolMain,aimActivty)
                end
            elseif options.game_play == EnumDefine.GamePlayType.LeisureDirectiveWar then
                UIHelper.ShowView(UIViewDef.LeisureDirectiveWar)
            elseif options.game_play == EnumDefine.GamePlayType.LeisureQingYiSeTrial then
                UIHelper.ShowView(UIViewDef.LeisureQingYiSeTrial)
            elseif options.game_mode == EnumDefine.GameModeType.AK2P then
                UIHelper.ShowView(UIViewDef.AK2PMain)
            elseif options.game_mode == EnumDefine.GameModeType.Seventeen then
                UIHelper.ShowView(UIViewDef.LeisureSeventeen)
                reviewGuide:CheckRoomReturnGuidePop(returnReviewType)
            elseif options.game_play == EnumDefine.GamePlayType.AIChallenge then
                local activityModel =  GameModules.ModelMgr:GetModel(EModelType.Activity)
                local activity_data = activityModel:GetAimActivityByType(EnumDefine.ActivityType.AIChallenge)
                if activityModel:CheckActIsStart(activity_data) then
                    UIHelper.ShowView(UIViewDef.ActivityAIChallengeMain, activity_data)
                end
            elseif options.game_mode == EnumDefine.GameModeType.Hidden then
                UIHelper.ShowView(UIViewDef.FarewelGardenMain)
                UIHelper.ShowView(UIViewDef.HiddenWarGameEnter)
            else

                --段位
                local isTaiWanRank = options.game_play == EnumDefine.GamePlayType.TaiWanRank
                UIHelper.ShowView(UIViewDef.Matching, false, options.player_count,true,options.stage_type,options.round,EnumDefine.RollAimType.ToInQuick,isTaiWanRank or nil)
                GameModules.ModelMgr:GetModel(EModelType.Lobby):readStageClassifies(true)
                local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
                local playerCount=options.player_count
                local stageLevel= GameModules.ModelMgr:GetModel(EModelType.Player):GetHomeUserBaseData(playerCount).stageLevel
                --2025.01 新增段位赛好评规则

                if isTaiWanRank then
                    reviewGuide:CheckRoomReturnGuidePop(returnReviewType)
                elseif playerCount == 3 or playerCount ==4 then
                    local showReview=false
                    local firstSeat=room_end_data ~= nil and room_end_data.user_data[1].user_id == my_user_id

                    --P0：四麻或三麻段位战和出役满、且最终1位结束对局后，回到段位战界面弹出好评弹窗
                    if not showReview and normalModel:IsPlayerYiman(my_user_id) and firstSeat then
                        log("引导弹窗打印：出现役满  且一位")
                        showReview=true
                        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.RankYimanFirst)
                    end

                    --P1：初段及以上用户四麻段位战最后一小局由4位逆转为1位或三麻段位战最后一小局由3位逆转为1位，回到段位战界面弹出好评弹窗
                    if not showReview then
                        --初段及以上  最后一局 从末位跃升到1位
                        local myGameRank=normalModel.myGameRank
                        if  stageLevel>=11 and myGameRank  and #myGameRank>1 then
                            local maxRound=#myGameRank
                            local lastRound=myGameRank[maxRound]
                            local secondLastRound=myGameRank[maxRound-1]
                            log("引导弹窗打印：最后一局排名："..lastRound.."     倒数第二局排名："..secondLastRound)
                            if secondLastRound == playerCount and lastRound==1 then
                                log("引导弹窗打印：。。逆转。。。")
                                showReview=true
                                CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.RankResult)
                            end
                        end
                    end

                    --P2：段位战四麻或三麻任意段位首次升至初段及后续段位时，播放完升段动画、回到段位战界面弹出好评弹窗
                    if not showReview then
                        --首次达到天下一番
                        local txyfKey=my_user_id..PrefsKey.review_first_tianxiayifan..playerCount
                        local fristTxyf = csharp.CryptoPrefs.GetInt(txyfKey, 0)

                        if fristTxyf ==1 then
                            showReview=true
                            csharp.CryptoPrefs.SetInt(txyfKey, fristTxyf+1)
                            log("引导弹窗打印：首次达到天下一番")
                            CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.UpLevel)
                        end
                    end

                    if not showReview then
                        for level = 11, 20 do
                            local reviewKey=my_user_id..PrefsKey.review_first_stage..level.."_"..playerCount
                            local fristUpgrade=csharp.CryptoPrefs.GetInt(reviewKey, 0)
                            if fristUpgrade ==1 then
                                showReview=true
                                csharp.CryptoPrefs.SetInt(reviewKey, fristUpgrade+1)
                                log("引导弹窗打印：首次达到段位："..level)
                                CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.UpLevel)
                                break
                            end
                        end
                    end
                    if not showReview then
                        showReview = reviewGuide:CheckRoomReturnGuidePop(returnReviewType)
                    end
                    --[[该条件触发过于频繁，本次删除  12.15
                    --P3：段位赛，总分第一名结束（含三人、四人），回到段位场二级界面时弹出【原线上逻辑、非新增内容】
                    if not showReview and firstSeat then
                        showReview=true
                        log("引导弹窗打印：总分第一名结束")
                        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.RankResult)
                    end]]
                end
            end
            normalModel:ClearRoomData()
        end,roll_aim)

        if options.game_play == EnumDefine.GamePlayType.Rank then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            playerModel:userBaseData(playerModel:GetUserID(), EnumDefine.GamePlayType.Rank, options.player_count)
            playerModel:homeUserData()
        end
    end
end

function M:OnClickSetting()
    --GameModules.ProceMgr:ChangeProce(EProceStateType.Hall)

    if CommonHelper.IsInGuide() then
        return
    end
    UIHelper.ShowView(UIViewDef.GameSet, nil, nil, nil, EnumDefine.SettingFromType.Room)
end

function M:OnClickOneRoundHelpBtn( ... )
    if self.room_data.options.game_play == EnumDefine.GamePlayType.YouYou  then
        UIHelper.ShowView(UIViewDef.YouYouMahjongRule)
    else
        UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.OneRoundFight,1)
    end
end

function M:OnClickAK2PRuleBtn()
    UIHelper.ShowView(UIViewDef.AK2PGameRule)
end

function M:OnClickSite()
    UIHelper.ShowView(UIViewDef.DirectiveReady,self.game_starat_data,true)
end

function M:OnClickDirectiveLog()
    local options = self.room_data.options
    --血流
    if options.game_mode == EnumDefine.GameModeType.Bleed then
        UIHelper.ShowView(UIViewDef.BleedLog,self.room_data,self.game_starat_data)
    elseif options.game_mode == EnumDefine.GameModeType.DirectiveWar then
        UIHelper.ShowView(UIViewDef.DirectiveLog,self.room_data,self.game_starat_data)
    end
end

function M:OnClickRuleBtn()

    local options = self.room_data.options
    if options.game_play == EnumDefine.GamePlayType.Purgatory then
        UIHelper.ShowView(UIViewDef.KJGameRule)
    elseif options.game_play == EnumDefine.GamePlayType.TaiWanRank then
        UIHelper.ShowView(UIViewDef.GameHelp,EnumDefine.HelpFromType.Room,false,false,true)
    elseif options.game_mode == EnumDefine.GameModeType.TaiWan then
        UIHelper.ShowView(UIViewDef.TaiwanMahjongRule,2)
    else
        UIHelper.ShowView(UIViewDef.GameHelp,EnumDefine.HelpFromType.Room)
    end
end

function M:UpdateNetQuality()
    local pingModel = GameModules.ModelMgr:GetModel(EModelType.Ping)
    local quality = pingModel:GetNetQuality()
    self.uiElemsBinder.netImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Room, "common_icon_signal_"..quality)
end

function M:OnShowAllLast()
    self:StopAllLastTimer()
    self.uiElemsBinder.all_last_img.sprite = LocalizationUtil.GetLanSprite("gameroom_text_alllast", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
    self.uiElemsBinder.all_last_img:SetNativeSize();
    self.uiElemsBinder.all_last_node:SetActive(true)
    local nodeAnimator = self.uiElemsBinder.all_last_node:GetComponent(typeof(csharp.Animator))
    nodeAnimator:Update(0)
    self.uiElemsBinder.allMask:SetActive(true)
    self.uiElemsBinder.all_last_light.sprite = LocalizationUtil.GetLanSprite("gameroom_text_alllast", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
    -- Event.Brocast(InternalEvt.hide_operate_btn,true)
    self.all_last_timer = Timer.New(function()
        self.all_last_timer = nil
        self.uiElemsBinder.all_last_node:SetActive(false)
        self.uiElemsBinder.allMask:SetActive(false)
        -- Event.Brocast(InternalEvt.hide_operate_btn,false)
    end, 1.5, 1, false)

    self.all_last_timer:Start()
end

function M:StopOfficeEndTimer()
    if self.office_end_timer ~= nil then
        self.office_end_timer:Stop()
        self.office_end_timer = nil
    end
end

function M:OnUpdatePlayerScore(chair_id,score)
    local uiElemsBinder = self.uiElemsBinder
    local gameTable = GameModules.ProceMgr:GetCurrProce():GetGame().gameTable
    local look_chair_id = gameTable:GetLookChairID()
    if look_chair_id == chair_id then
        uiElemsBinder.passTime.text = score  
    end
end

function M:OnOfficailEnd()
    self:StopOfficeEndTimer()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.final_table:SetActive(true)
    local nodeAnimator = uiElemsBinder.final_table:GetComponent(typeof(csharp.Animator))
    nodeAnimator:Update(0)
    uiElemsBinder.allMask:SetActive(true)
    -- Event.Brocast(InternalEvt.hide_operate_btn,true)
    self.office_end_timer = Timer.New(function()
        self.office_end_timer = nil
        uiElemsBinder.final_table:SetActive(false)
        uiElemsBinder.allMask:SetActive(false)
        -- Event.Brocast(InternalEvt.hide_operate_btn,false)
    end, 1.5, 1, false)
    self.office_end_timer:Start()
end

function M:StopOfficialStartEffect()
    if self.office_start_effect_timer ~= nil then
        self.office_start_effect_timer:Stop()
        self.office_start_effect_timer = nil
    end
end

function M:OnOfficialStartEffect(room_data, look_player_data)
    self:StopOfficialStartEffect()
    local uiElemsBinder = self.uiElemsBinder
    local options = room_data.options
    self:UpdateGrandPrixTurn();
    if look_player_data.official_match_stage == options.official_stage_num then--决赛
        --显示决胜轮
        self:OnOfficailEnd()
    else
        local best_num = 0
        --玩家当前所处的轮次official_match_stage, official_qualified_num：每桌晋级人数
        if look_player_data.official_match_stage == 1 then
            best_num = options.official_join_num
        else
            -- if options.match_type == EnumDefine.MatchType.GrandPrix and options.official_stage_num - look_player_data.official_match_stage == 1 then--半决赛
            --     uiElemsBinder.semi_final_table:SetActive(true)
            --     self.office_start_effect_timer = Timer.New(function()
            --         uiElemsBinder.semi_final_table:SetActive(false)
            --         self.office_start_effect_timer = nil
            --     end, 3, 1, false)
            --     self.office_start_effect_timer:Start()
            -- else
                local qualified_num = 0
                local left_num = options.official_join_num
                for round = 1, (look_player_data.official_match_stage - 1) do
                    local total_desk = left_num / options.player_count
                    local clean_out_num = (options.player_count - options.official_qualified_num) * total_desk
                    left_num = left_num - clean_out_num
                    best_num = math.floor(total_desk * options.official_qualified_num)
                end
            -- end
        end
        uiElemsBinder.best_num_txt.text = best_num
        uiElemsBinder.best_node:SetActive(true)
        local nodeAnimator = uiElemsBinder.best_node:GetComponent(typeof(csharp.Animator))
        nodeAnimator:Update(0)
        uiElemsBinder.allMask:SetActive(true)
        -- Event.Brocast(InternalEvt.hide_operate_btn,true)
        self.office_start_effect_timer = Timer.New(function()
            uiElemsBinder.best_node:SetActive(false)
            uiElemsBinder.allMask:SetActive(false)
            self.office_start_effect_timer = nil
            -- Event.Brocast(InternalEvt.hide_operate_btn,false)
        end, 1.5, 1, false)
        self.office_start_effect_timer:Start()
    end
end
function M:RandomPlayAudios()
    local enter_room_data = self.room_data
    local options = enter_room_data.options
    local is_office_match = (options.game_play == EnumDefine.GamePlayType.Match and options.match_type == EnumDefine.MatchType.Full)
    local sound_type = nil
    local is_first_round = true  --是否是第一场
    local is_promotion = false    --是否晋级
    local is_final = false        --是否决赛
  
    if is_office_match then
        local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
        local over_data = matchModel:GetTempRoomOverData()
        if over_data and options.classify_id == over_data.officialID then
            local cur_stage = over_data.matchStage
            if over_data.status ~= EnumDefine.OfficialSign.Deal then
                cur_stage = cur_stage - 1
            end
            local cur_progress = cur_stage / over_data.stageNum
            local final_progress = 1 / over_data.stageNum * (over_data.stageNum - 1)

            if cur_progress >= final_progress then
                is_final = true
            elseif cur_progress > 0 then
                is_promotion = true
            end
        end

        if is_final then
            sound_type = EMjActionType.ActionOfficalFinal
        elseif is_promotion  then
            sound_type = nil
        elseif is_first_round then
            sound_type = EMjActionType.ActionOfficalEnter
        end
        SoundManager.PlayRandomOfficalInterestingSound(sound_type)
    end
end

function M:OnUpdateGameInfo(chang_bang, li_zhi)
    self.uiElemsBinder.changbang_num.text = chang_bang
    if self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
        li_zhi = 0
    end
    self.uiElemsBinder.li_zhi_num.text = li_zhi
end

function M:OnUpdateAK2PRoundInfo(round, stage)
    local stageText = stage == EnumDefine.AK2PGameStage.B and i18NStr.act_ak_2p_B or i18NStr.act_ak_2p_A
    self.uiElemsBinder.aK2PRoundText.text = string.format(i18NStr.act_ak_2p_game_times, round, stageText)
end

-- 和牌后刷新立直棒和本场显示。
---@param data CMDPurgatoryHuInfoBrc
function M:OnPurgatoryHuDisplay(data)
    self:OnUpdateGameInfo(0, 0)
end

function M:OnBleedHuDisplay()
    
    self:OnUpdateGameInfo(0, 0)
end

function M:OnGameStart(data)
    self.game_starat_data = data
    self.sign_gang_bao_list = nil
    self:OnCMDEnterRoom();
    --指令战：更新杠宝牌
    local gang_bao = {}
    local command_game_info = GameHelper.GetCommandGameInfo(self.game_starat_data)
    if command_game_info and command_game_info.show_gang_bao_card then
        for k,v in ipairs(command_game_info.show_gang_bao_card or {}) do
            table.insert(gang_bao,v)
        end
    end

    local init_gang_bao = nil
    if #gang_bao > 0 then
        init_gang_bao = {cards = gang_bao}
    end
    self:UpdateBaoCards(data, init_gang_bao)
    self:OnSignCardsInUI(false)
    
    local uiElemsBinder = self.uiElemsBinder
    local ben_chang_num = self.game_starat_data.ben_chang_num
    uiElemsBinder.zhuangName.text = string.format(i18NStr.TAI_MAHJONG_GAME_DEALER,ben_chang_num)

    

end

function M:OnGangBaoPaiBrc(data)
    self.sign_gang_bao_list = data
    self:UpdateBaoCards(self.game_starat_data, data)
end

function M:UpdateBaoCards(start_data, gang_bao_data)
    
    local uiElemsBinder = self.uiElemsBinder
    for idx, card in ipairs(uiElemsBinder.baoList) do

        local flag
        if idx == 1 then
            if start_data ~= nil then
                flag = start_data.bao_pai_card
            end
        else
            if gang_bao_data ~= nil then
                flag = gang_bao_data.cards[idx - 1]
            end
        end
        --local card2 = uiElemsBinder.baoList2[idx]
        ---@type NormalGameModel
        local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local card_bg_id = gameModel:GetMyShowIdByItemTypeData(self.room_data,EnumDefine.ItemType.CardBack)
        local card_face_id = gameModel:GetMyShowIdByItemTypeData(self.room_data,EnumDefine.ItemType.CardFace)
        if flag == nil or flag == 0 then
            UIHelper.ShowCardBack(card, self.uiResLoaderCmptCache,card_bg_id)
            --UIHelper.ShowCardBack(card2, self.uiResLoaderCmptCache)
        else
            log("the flag >>>>>>>>>>>>>>>>> is %s",flag)
            UIHelper.ShowCardFlag(card, flag, self.uiResLoaderCmptCache,card_bg_id,card_face_id)
            --UIHelper.ShowCardFlag(card2, flag, self.uiResLoaderCmptCache)
        end
    end
end


function M:OnSignCardsInUI(isSign,realFlag)

    if not GameParam.TongPaiTipFlag then
        return
    end
    
    local start_data = self.game_starat_data
    local uiElemsBinder = self.uiElemsBinder
    local gang_bao_data = self.sign_gang_bao_list
    for idx, card in ipairs(uiElemsBinder.baoList) do
        local elemsBinder = CommonHelper.GetUIElemBinder(card)
        if not isSign or realFlag == nil  then
            elemsBinder.cardBg.color = white_color
        else
            local flag
            if idx == 1 then
                if start_data ~= nil then
                    flag = start_data.bao_pai_card
                end
            else
                if gang_bao_data ~= nil then
                    flag = gang_bao_data.cards[idx - 1]
                end
            end
            if flag ~= nil and flag ~= 0 then
                local curSign = false
                if isSign then
                    if flag == realFlag then
                        curSign = true
                    end
                end
                elemsBinder.cardBg.color = curSign and blue_color or white_color
            end
        end 
    end
end

function M:IsShowAIBtn(options,enter_room_data)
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
    if isMyPaiPu and self.is_replay then
        ---@type ReplayModel
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        local cur_room_data = replayModel:GetCurRoomData()
        if cur_room_data and cur_room_data.isCanAiAnalysis then
            isShowAIBtn = true
        end
        --[[local paipuData = replayModel:GetPaiPuViewData()
        if paipuData and paipuData.isCanAiAnalysis then
            isShowAIBtn = true
        end]]
    end
    return isShowAIBtn
--[[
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

    if isMyPaiPu and self.is_replay and (options.game_play == EnumDefine.GamePlayType.Rank or options.game_play == EnumDefine.GamePlayType.Match)
            and self.room_data.options.player_count == EnumDefine.PlayerCount.Four and self.room_data.options.round == 2 then
        isShowAIBtn = true
    else
        isShowAIBtn = false
    end
    return isShowAIBtn]]
end

function M:StopAllLastTimer()
    if self.all_last_timer ~= nil then
        self.all_last_timer:Stop()
        self.all_last_timer = nil
    end
end

function M:StopTipsEndTimer()
    if self.tips_end_timer ~= nil then
        self.tips_end_timer:Stop()
        self.tips_end_timer = nil
    end
end

function M:OnClickGM()
    UIHelper.ShowView(UIViewDef.GM)
end

function M:OnClickShaContent()
    if not self.has_sha_code then
        return 
    end
    self.uiElemsBinder.shaContent:SetActive(false)
    local options = self.room_data.options 
    if options.game_mode == EnumDefine.GameModeType.TaiWan then
        self.uiElemsBinder.taiWanNode:SetActive(true)
    else
        self.uiElemsBinder.infoBg:SetActive(true)
    end
end

--点击AI牌谱分析
function M:OnClickAILogBtn()
    ---@type ReplayModel
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local roomId = replayModel:GetRoomID()
    if roomId then
        UIHelper.ShowView(UIViewDef.AILogCheck,roomId,true)
    end
end

function M:OnClickPaiXiao()
    local gameTable = GameModules.ProceMgr:GetCurrProce():GetGame();
    if gameTable ~= nil then
        local player = gameTable:GetLookPlayer()
        local input_info = player:GetPaiXiaoInputCardInfo()
        UIHelper.ShowView(UIViewDef.MahjongStudyPxCal,input_info)
    end
end

function M:OnClickInfoContent()

    if not self.has_sha_code then
        return 
    end

    local content = self.uiElemsBinder.shaCodeTxt.text
    csharp.NativeBridge.CopyTextToClipboard(content)
    self.uiElemsBinder.shaContent:SetActive(true)
    self.uiElemsBinder.infoBg:SetActive(false)
    self.uiElemsBinder.taiWanNode:SetActive(false)
    self:StartDelayTimer()
    local eventStr = UIHelper.CreateEventKey("sha256_code_click");
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnClickMenu()
    local is_show = self.uiElemsBinder.menuBox.activeSelf
    self.uiElemsBinder.menuBox:SetActive(not is_show)
end

function M:OnClickPause()
    CommonHelper.ShowConfirm(i18NStr.MAKE_PAUSE_ASK,function()
        local options = self.room_data.options 
        local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        self.matchModel:controlSelfRoom(1, normalModel.room_id, options.self_match_id)
    end)
end

function M:OnClickReStart()
    CommonHelper.ShowConfirm(i18NStr.MAKE_RS_ASK,function()
    
        local options = self.room_data.options 
        local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        self.matchModel:controlSelfRoom(2, normalModel.room_id, options.self_match_id)
    end)
end

function M:OnClickNet()
    UIHelper.ShowView(UIViewDef.NetSelect)
end

function M:OnClickEnd()
    CommonHelper.ShowConfirm(i18NStr.MAKE_END_ASK,function ()
        local options = self.room_data.options 
        local normalModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        self.matchModel:controlSelfRoom(3, normalModel.room_id, options.self_match_id)
    end)
end

function M:StartDelayTimer()

    if self.shaShowTimer then
        self.shaShowTimer:Stop()
        self.shaShowTimer = nil
    end
    self.shaShowTimer = self.timerTable:Append(function()
        self:OnClickShaContent()
    end,5,1)
end


function M:OnReqSendSymbol()
    -- self.uiElemsBinder.chatBtnImg.color = Color.New(0.5, 0.5, 0.5, 0.5)
    -- self.uiElemsBinder.chatBtnImg.raycastTarget = false
    -- self.timerTable:Append(function()
    --     self.uiElemsBinder.chatBtnImg.color = Color.New(1, 1, 1, 1)
    --     self.uiElemsBinder.chatBtnImg.raycastTarget = true
    -- end, 5, 1)
end

function M:OnUpdateShaCode(code)
    if code and code ~= "" then
        self.uiElemsBinder.shaCodeTxt.text = code
        self.has_sha_code = true
    else
        if not self.is_watching and self.is_replay then
            self.has_sha_code = false
        end
    end
end

function M:OnShowTipsGameEnd()
    self:StopTipsEndTimer()
    self.uiElemsBinder.tips_end_img.sprite = LocalizationUtil.GetLanSprite("gameroom_text_5min", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
    self.uiElemsBinder.tips_end_img:SetNativeSize()
    self.uiElemsBinder.tips_end_img.gameObject:SetActive(true)
    self.uiElemsBinder.tips_end_light.sprite = LocalizationUtil.GetLanSprite("gameroom_text_5min", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
    self.uiElemsBinder.tips_end_light:SetNativeSize()
    self.tips_end_timer = Timer.New(function()
        self.tips_end_timer = nil
        self.uiElemsBinder.tips_end_img.gameObject:SetActive(false)
    end, 3, 1, false)

    self.tips_end_timer:Start()
end

function M:UpdateRuleRed()
    if self.uiElemsBinder.ruleRed then
        if self.room_data and self.room_data.options then
            local options = self.room_data.options
            if options.game_mode == EnumDefine.GameModeType.TaiWan then
                self.uiElemsBinder.ruleRed:SetActive(false)
            else
                local value = csharp.PlayerPrefs.GetInt("MahjongGlossary_Red", 1)
                local isShow = value == 0
                self.uiElemsBinder.ruleRed:SetActive(isShow)
            end
        else
            self.uiElemsBinder.ruleRed:SetActive(false)
        end
    end
end


function M:OnBleedDisuseUpdateState(chair_id,flag)
    --血流玩法自己被击飞
    local uiElemsBinder = self.uiElemsBinder
    local gameTable = GameModules.ProceMgr:GetCurrProce():GetGame().gameTable
    local look_chair_id = gameTable:GetLookChairID()
    if self.is_be_out then
        return
    end

    if look_chair_id == chair_id and flag then
        uiElemsBinder.exitBtn:SetActive(true)
        self.is_be_out = flag
    else
        if (not self.is_replay) and (not self.is_watching) then
            uiElemsBinder.exitBtn:SetActive(false)
        end
    end

end

function M:TryRestorePurgatoryExitButton(data)
    if data and data.is_reconnect and data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self.purgatoryExitRequested = false
        self.purgatoryTableEnded = false
        self:RefreshPurgatoryExitButton()
    end
end

function M:TryHidePurgatoryExitButton()
    if self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self.purgatoryTableEnded = true
        self:RefreshPurgatoryExitButton()
    end
end

function M:RefreshPurgatoryExitButton()
    if not self.room_data or self.room_data.options.game_play ~= EnumDefine.GamePlayType.Purgatory
        or self.is_replay or self.is_watching then
        return
    end

    local canExit = false
    local roomInfo = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetPurgatoryRoomInfo()
    if not self.purgatoryTableEnded and not self.purgatoryExitRequested
        and type(roomInfo) == "table" and roomInfo.can_out_leave == true then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local gameTable = game and game.gameTable
        local player = gameTable and gameTable.local_chair_id and gameTable:GetLocalPlayer()
        canExit = player ~= nil and player:GetIsPurgatoryOut() == true
    end

    self.uiElemsBinder.exitBtn:SetActive(canExit)
end

function M:OnReplayAnalyzeOverWrite(isShow,is_cout_out)
    if isShow then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.rightTop:SetActive(not isShow)
        uiElemsBinder.leftTopRoot.transform.localScale = cache_vec3:Set(0.85,0.85,0.85) 
        uiElemsBinder.netBg.transform.localScale = cache_vec3:Set(0.85,0.85,0.85)
        local offset_x = is_cout_out and (-322 - 80) or -322
        uiElemsBinder.netBg.transform.localPosition = cache_vec3:Set(offset_x,191,0)
    end
end

function M:UpdateGrandPrixTurn( ... )
    if self.room_data.options.match_type == EnumDefine.MatchType.GrandPrix then
        local gameTable = GameModules.ProceMgr:GetCurrProce():GetGame();
        if gameTable ~= nil then
            local player = gameTable:GetLookPlayer();
            if player ~= nil then
                local data = gameTable:GetPlayerDataByChairID(player.chair_id);
                if data ~= nil then
                    if data.official_match_stage == self.room_data.options.official_stage_num then
                        self.uiElemsBinder.gameNameTxt.text = i18NStr.GRAND_PRIX_SCHEDULE_STATE_3;
                    elseif data.official_match_stage == self.room_data.options.official_stage_num - 1 then
                        self.uiElemsBinder.gameNameTxt.text = i18NStr.GRAND_PRIX_SCHEDULE_STATE_2;
                    else
                        self.uiElemsBinder.gameNameTxt.text = string.format(i18NStr.GRAND_PRIX_SCHEDULE_STATE_1,data.official_match_stage);
                    end
                end
            end
        end
    end
end

function M:UpdateLanguage()

    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder,self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(self.turnInfoBinder,self.uiResLoaderCmptCache)

    if not self.IsShow then
        return
    end

    local options = self.room_data.options
    local stageName
    if options.stage_type == 0 then
        if options.game_play == EnumDefine.GamePlayType.Friend then
            stageName = i18NStr.GAME_TYPE_FRIEND
        else
            stageName = ""
        end
    else
        stageName = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. options.stage_type]
    end
    if self.room_data.options.match_type == EnumDefine.MatchType.FLHSRace then
        ---@type StarActivityModel
        local StarActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
        ---@type TeamMatchPageData
        local curTeamMatchPageData = StarActivityModel:GetTeamMatchPage()
        local stage = self.room_data.options.Period
        if nil == stage then
            if curTeamMatchPageData then
                stage = curTeamMatchPageData.stage
            else
                stage = csharp.CryptoPrefs.GetInt("newTeamMatchStage", 0)
            end
        end
        local stageName = stage == 0 and i18NStr.FLKZ_DUEL_MATCH_FIRST or i18NStr.FLKZ_DUEL_MATCH_FINAL
        local raceName = i18NStr.FLKZ_RULE_TITLE_6 .. "-" .. stageName
        self.uiElemsBinder.gameNameTxt.text = raceName
    elseif self.room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
        local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. options.player_count]
        if self.room_data.options.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
            local round_2_name = {
                [3] = "TAI_MAHJONG_GAMING_TYPE_1",
                [2] = "TAI_MAHJONG_GAMING_TYPE_2",
                [1] = "TAI_MAHJONG_GAMING_TYPE_3",
            }
            local game_name = i18NStr[round_2_name[options.round]]
            self.uiElemsBinder.gameNameTwTxt.text = game_name
        elseif self.room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank then
            local round_2_name = {
                [3] = i18NStr.TAI_MAHJONG_CREATE_ROUND_1,
                [1] = i18NStr.TAI_MAHJONG_CREATE_ROUND_2,
            }
            local game_name = string.format("%s · %s",i18NStr.TAI_MAHJONG_RANK_3, round_2_name[options.round])
            self.uiElemsBinder.gameNameTwTxt.text = game_name
        else
            local round_2_name = {
                [3] = i18NStr.TAI_MAHJONG_CREATE_ROUND_1,
                [1] = i18NStr.TAI_MAHJONG_CREATE_ROUND_2,
            }
            local game_name = string.format("%s · %s",stageName, round_2_name[options.round])
            self.uiElemsBinder.gameNameTwTxt.text = game_name
        end
    elseif self.room_data.options.match_type == EnumDefine.MatchType.GrandPrix then
        self:OnCMDEnterRoom()
    elseif self.room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        self.uiElemsBinder.gameNameTxt.text = i18NStr.act_ak_2p_gamename
        local gameNormal = GameModules.ProceMgr:GetCurrProce():GetGame()
        if gameNormal then
            gameNormal:RefreshAK2PRoundInfo()
        end
    elseif self.room_data.options.game_mode == EnumDefine.GameModeType.Hidden then
        self.uiElemsBinder.gameNameTxt.text =  string.format("%s · %s · %s",i18NStr.RANK_3Players2,i18NStr.Tiles_12_name,i18NStr.TOURNAMENT_CREATE_ROUND_2)
    elseif self.room_data.options.game_play ==EnumDefine.GamePlayType.AIChallenge then
        self.uiElemsBinder.gameNameTxt.text =i18NStr["ai_study_challenge"]
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.YouYou then
        local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. options.player_count]
        local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. options.round]
        self.uiElemsBinder.gameNameTxt.text = string.format("%s · %s", playerCountName, roundName)
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self.uiElemsBinder.gameNameTxt.text = i18NStr.Kj_Game_Entrance_Title
    elseif self.room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. options.player_count]
        self.uiElemsBinder.gameNameTxt.text = string.format("%s · %s", playerCountName, i18NStr.Casual_Game_Fury_Waves)
    else
        local is_mahjongstudy = self.room_data.options.game_play == EnumDefine.GamePlayType.MahjongStudy
        local is_directive_game = self.room_data.options.game_mode == EnumDefine.GameModeType.DirectiveWar
        local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. options.player_count]
        if is_directive_game then
            self.uiElemsBinder.gameNameTxt.text = string.format("%s · %s", playerCountName,i18NStr.activity_afterschool_title_002)
        elseif self.room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            self.uiElemsBinder.gameNameTxt.text = string.format("%s · %s", playerCountName, i18NStr.Casual_Game_Seventeen_Steps)
        elseif is_mahjongstudy then
            local roundName = i18NStr["RULE_ROUND_" .. options.round]

            local diff_level = {
                [1] = i18NStr.ai_study_academy_training_easy,
                [2] = i18NStr.ai_study_academy_training_normal,
                [3] = i18NStr.ai_study_academy_training_hard
            }
            local diff = diff_level[options.practice_level]
            local game_name = i18NStr.ai_study_academy_training
            local str = LocalizationUtil.GetLanguage() == LanguageType.English and "%s · %s %s" or "%s · %s%s"
            self.uiElemsBinder.gameNameTxt.text = string.format(str, playerCountName, roundName, game_name)
        else
            local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. options.round]
            self.uiElemsBinder.gameNameTxt.text = string.format("%s · %s%s", playerCountName, stageName, roundName)
        end
    end

    if  self.game_starat_data then
        local ben_chang_num = self.game_starat_data.ben_chang_num
        self.uiElemsBinder.zhuangName.text = string.format(i18NStr.TAI_MAHJONG_GAME_DEALER,ben_chang_num)
    end
    self.uiElemsBinder.shaTxt.text = i18NStr.CUR_SHA_CODE
end

function M:OnClickClose()
    if self.uiElemsBinder.exitBtn.activeSelf then
        if CommonHelper.IsWatchingWindow() then
            Event.Brocast(InternalEvt.forceCloseVideoPanel)
        else
            self:OnClickExitBtn()
        end
    else
        UIHelper.ShowView(UIViewDef.ReconnectConfirm,i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
            UnityEngine.Application.Quit()
        end)
    end
end

function M:IsShowPaiXiaoCal(options)
    local can_show = false
    -- 仅支持：段位战、一局战、大会战、以及友人房中普通模式的玩法
    if options.game_mode == 0 or options.game_mode == EnumDefine.GameModeType.Normal then
        can_show = true
    end
    return can_show
end

return M
