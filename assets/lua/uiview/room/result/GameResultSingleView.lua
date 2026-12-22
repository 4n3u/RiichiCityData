--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/6/17 20:55:41
    Comment: 单局结算界面
]]
local TimerTable   = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local TaiwanHuaCmp = require "UIView/LeisureGames/TaiwanMahjong/TaiwanHuaCmp"
local SimpleListView = require "UIView/Common/SimpleListView"
local SpineInteractive = require "UIView/Common/SpineInteractive"
local M            = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)


function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.spineInteractive = SpineInteractive.new(self)
    self.timerTable = TimerTable.new()
    self.prefabLoader = PrefabLoader.new()
    local uiElemsBinder = self.uiElemsBinder
    self.nameBgBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.nameBg)
    self.nameBg3PBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.nameBg3P)
    --台湾麻将花牌cmp
    self.taiwanHuaCmp = TaiwanHuaCmp.new(uiElemsBinder.huaRoot,self.uiResLoaderCmptCache,self)
    self.targetFanRoot = nil
    self.targetFanCard = nil
    self.isFriendSpecialShow = false
    self.curPlayWinner = nil
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.FX_MIDLE)
    else
        self:SetUILayer(UIViewDef.GameResultSingle.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type NormalGameModel
    self.gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.interactiveModel = GameModules.ModelMgr:GetModel(EModelType.InteractiveModel)
  
    self.aK2PTingListView = SimpleListView.new(uiElemsBinder.aK2PTingListView, uiElemsBinder.aK2PTingCardItem, self.OnInitAK2PTingCardItem, self.OnUpdateAK2PTingCardItem, self)

    self.scoreNode = nil
    self.scoreText = nil
    self.fanNode = nil
    self.fanNumText = nil
    self.game_end_type = nil
    self.cur_game_play = nil
    self.cur_game_mode = nil
end

function M:OnUpdateAK2PTingCardItem(itemInfo, flag, index)
    UIHelper.ShowCardFlag(itemInfo.itemGo, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
end

function M:NeedDisableAnim()
    if self.is_replay and not self.is_watching and not self.is_guide then
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        local replaySet = replayModel:GetCurSetting()
        local is_show_anim = replaySet[EMjSettingType.ShowAnim]
        if is_show_anim ~= nil then
            return not is_show_anim;
        end
    end
    return false
end

function M:InitScoreElement()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taiWanScore:SetActive(false)
    uiElemsBinder.scoreRoot:SetActive(false)
    uiElemsBinder.fanBg:SetActive(false)
    uiElemsBinder.taiWanTai:SetActive(false)
    uiElemsBinder.youYou:SetActive(false)

    local fan_spr = nil
    if self.cur_game_mode == EnumDefine.GamePlayType.LeisureTaiWan then
        self.scoreNode = uiElemsBinder.taiWanScore
        self.scoreText = uiElemsBinder.taiWanscoreTxt
        self.fanNode = uiElemsBinder.taiWanTai
        self.fanNumText = uiElemsBinder.twFanNumTxt
        fan_spr = LocalizationUtil.GetLanSprite("settlement_text_tai", "RoomResultSingleNew", self.uiResLoaderCmptCache)
  
    elseif self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
        self.scoreNode = uiElemsBinder.scoreRoot
        self.scoreText = uiElemsBinder.scoreTxt
        self.fanNode = uiElemsBinder.taiWanTai
        self.fanNumText = uiElemsBinder.twFanNumTxt
        fan_spr = LocalizationUtil.GetLanSprite("settlement_text_tai", "RoomResultSingleNew", self.uiResLoaderCmptCache)
    elseif self.cur_game_play == EnumDefine.GamePlayType.YouYou then
        --悠悠麻将
        self.scoreNode = uiElemsBinder.scoreRoot
        self.scoreText = uiElemsBinder.scoreTxt
        self.fanNode = uiElemsBinder.fanBg
        self.fanNumText = uiElemsBinder.fanNumTxt
        fan_spr = LocalizationUtil.GetLanSprite("settlement_text_fan", "RoomResultSingleNew", self.uiResLoaderCmptCache)
    else
        self.scoreNode = uiElemsBinder.scoreRoot
        self.scoreText = uiElemsBinder.scoreTxt
        if self.game_end_type == EMjGameEndType.AK2PGuessSuccess then
            self.fanNode = uiElemsBinder.aK2PTing
        else
            self.fanNode = uiElemsBinder.fanBg
        end
        self.fanNumText = uiElemsBinder.fanNumTxt
        fan_spr = LocalizationUtil.GetLanSprite("settlement_text_fan", "RoomResultSingleNew", self.uiResLoaderCmptCache)
    end

    self.fanNode:SetActive(true)

    --初始化番spr 
    uiElemsBinder.fangname2.sprite = fan_spr
    uiElemsBinder.fangname2:SetNativeSize()
    uiElemsBinder.fangname3.sprite = fan_spr
    uiElemsBinder.fangname3:SetNativeSize()
    uiElemsBinder.fanName.sprite = fan_spr
    uiElemsBinder.twFanName.sprite = fan_spr
    uiElemsBinder.youYouFanName.sprite = fan_spr
    uiElemsBinder.fanName:SetNativeSize()
    uiElemsBinder.twFanName:SetNativeSize()
end

function M:OnShow(game_end_data, room_data, start_data)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.is_replay = game.game_type == EGameType.Replay
    self.is_guide = game.game_type == EGameType.PlayGuide
    self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    if self:NeedDisableAnim() then
        for i, v in pairs(self.uiElemsBinder.animatorList) do
            v.enabled = false;
        end
    end
    self.game_end_data = game_end_data
    local uiElemsBinder = self.uiElemsBinder

    self.room_data = room_data
    self.start_data = start_data

    self.cur_game_play = self.room_data.options.game_play
    self.cur_game_mode = self.room_data.options.game_mode
    self.game_end_type = self.game_end_data.end_type
    self.is_zi_mo = game_end_data.end_type == EMjGameEndType.ZiMo  or game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd or game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd or game_end_data.end_type == EMjGameEndType.BaXianGuoHaiAndZiMoEnd or game_end_data.end_type == EMjGameEndType.BaXianGuoHaiEnd

    --初始化组件
    self:InitScoreElement()

    --台麻
    if self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
        if self.is_zi_mo then
            if LocalizationUtil.GetLanguage() == LanguageType.English then
                uiElemsBinder.huImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultSingleNew","settlement_text_SelfDraw_en")
                uiElemsBinder.huImg:SetNativeSize()
            else
                uiElemsBinder.huImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_tsumo", "RoomResultSingleNew", self.uiResLoaderCmptCache)
            end
        else
            uiElemsBinder.huImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_hu", "RoomResultSingleNew", self.uiResLoaderCmptCache)
        end
        uiElemsBinder.doraRoot:SetActive(false)
        
    else
        uiElemsBinder.doraRoot:SetActive(true)
        if game_end_data.end_type == EMjGameEndType.ZiMo then
            if game_end_data.is_show_chi_hu then
                uiElemsBinder.huImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_ron", "RoomResultSingleNew", self.uiResLoaderCmptCache)
            else
                uiElemsBinder.huImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_tsumo", "RoomResultSingleNew", self.uiResLoaderCmptCache)
            end
        else
            uiElemsBinder.huImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_ron", "RoomResultSingleNew", self.uiResLoaderCmptCache)
        end
    end

    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(self.room_data,EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(self.room_data,EnumDefine.ItemType.CardFace)
    local player_count = room_data.options.player_count
    self.nameBinder = self.nameBgBinder
    if player_count == 3 then
        self.nameBinder = self.nameBg3PBinder
        uiElemsBinder.nameBg:SetActive(false)
        uiElemsBinder.nameBg3P:SetActive(true)
    else
        uiElemsBinder.nameBg:SetActive(true)
        uiElemsBinder.nameBg3P:SetActive(false)
    end
    self.player_count = player_count

    local doraElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.doraRoot)
    self.doraElemsBinder = doraElemsBinder
    local idx = GameHelper.GetRoundIdx(start_data.quan_feng, start_data.chang_ci)
    self.quan_feng_idx = GameHelper.GetQuanFengIdx(start_data.quan_feng)
    doraElemsBinder.roundTxt.text = i18NStr["REPLAY_VIEW_GAME_IDX_" .. idx]
    doraElemsBinder.liZhiTxt.text = "x" .. game_end_data.li_zhi_num
    local ben_chang_num = start_data.ben_chang_num or start_data.lian_zhuang_num
    doraElemsBinder.changBangTxt.text = "x" .. ben_chang_num
    if self.cur_game_play == EnumDefine.GamePlayType.YouYou then
        --悠悠麻将
        local youflag = GameHelper.GetYou()
        doraElemsBinder.baBeiRoot:SetActive(true)
        doraElemsBinder.bottom.localPosition = cache_vec3:Set(0, -75, 0)
        doraElemsBinder.baBeiTxt.text = game_end_data.pull_you_num --拔悠数量
        doraElemsBinder.liBaoBg.localScale = Vector3(0.9,0.9,0.9)
        doraElemsBinder.baoBg.localScale = Vector3(0.9,0.9,0.9)
        doraElemsBinder.liBaoRoot.localPosition = Vector3(-1053,3,0)
        UIHelper.ShowCardFlag(doraElemsBinder.beiCard, youflag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
        
    elseif self.cur_game_mode ~= EnumDefine.GameModeType.Seventeen and player_count == 3 and (room_data.options.north_operate_type == EGameNorthType.BaBei or room_data.options.north_operate_type == nil) then
        doraElemsBinder.bg:SetActive(false)
        doraElemsBinder.bg3P:SetActive(true)
        doraElemsBinder.bottom.localPosition = cache_vec3:Set(0, -75, 0)
        doraElemsBinder.baBeiRoot:SetActive(true)
        UIHelper.ShowCardFlag(doraElemsBinder.beiCard, 97, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
        doraElemsBinder.baBeiTxt.text = game_end_data.pull_north_num
        doraElemsBinder.liBaoBg.localScale = Vector3(0.9,0.9,0.9)
        doraElemsBinder.baoBg.localScale = Vector3(0.9,0.9,0.9)
        doraElemsBinder.liBaoRoot.localPosition = Vector3(-1053,3,0)
    elseif self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
        --台麻
        self.taiwanHuaCmp:SetActive(true)
    elseif self.cur_game_mode == EnumDefine.GameModeType.MemoryMahjong then
        --记忆麻将
        doraElemsBinder.liBaoRoot.gameObject:SetActive(false)
    else
        doraElemsBinder.liBaoBg.localScale = Vector3(1,1,1)
        doraElemsBinder.baoBg.localScale = Vector3(1,1,1)
        doraElemsBinder.liBaoRoot.localPosition = Vector3(-1006.8,1.9,0)
    end

    if (self.is_replay or self.is_guide) and not self.is_watching then
        uiElemsBinder.okBtn:SetActive(true)
        self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>",i18NStr.COMMON_NAME_OK)
    else
        uiElemsBinder.okBtn:SetActive(false)
    end

    self.show_win_idx = 1
    self.game_end_data = game_end_data
    if CommonHelper.IsWatchingWindow() then
        uiElemsBinder.photoBtn:SetActive(false)
        uiElemsBinder.okBtn:SetActive(false)
        self.isAutoNext = true
        --层级有bug，这里先关闭可能打开的其他界面
        UIHelper.HideView(UIViewDef.RankWeekVideoCoin)
        UIHelper.HideView(UIViewDef.RankWeekVideoLike)
        UIHelper.HideView(UIViewDef.ShareLog)
        UIHelper.HideView(UIViewDef.CollectLog)
    else
        self.isAutoNext = false
    end
    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.photoBtn:SetActive(false)
    end
    self:ShowNextWin()
    Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.SingleOpen)
    Event.Brocast(InternalEvt.on_result_view_open)
end

function M:ShowNextWin()
    
    if self.is_guide then
        --再播一次单局结算
        local show_truly_win_info = self.guideModel:GetTrulyWinInfo()
        if show_truly_win_info then
            if self.play_audio_cor ~= nil then
                coroutine.stop(self.play_audio_cor)
                self.play_audio_cor = nil
            end
            self.ViewGo:SetActive(false)
            self.ViewGo:SetActive(true)
            local win_info = show_truly_win_info
            self:ShowWin(win_info)
            self.show_win_idx = self.show_win_idx + 1
            --playing 
            local sound_list = self:GetWinPlayFanSoundList(win_info)
            self.play_audio_cor = coroutine.start(self.PlayAudioCor2, self, sound_list,win_info)
            return
        end
    end

    if self.show_win_idx > #self.game_end_data.win_info then
        if self.isAutoNext then
            Event.Brocast(InternalEvt.replay_showrestartbtn)
        else
            self:Close()
        end
    else

        if (not (self.is_replay and not self.is_watching)) and (not self.is_guide) then
            self.uiElemsBinder.okBtn:SetActive(false)
        end

        local win_info = self.game_end_data.win_info[self.show_win_idx]
        if FunctionUtil.IsLuaNil(win_info.fang_info) then
            self.show_win_idx = self.show_win_idx + 1
            self:ShowNextWin()
            return
        end
        if self.play_audio_cor ~= nil then
            coroutine.stop(self.play_audio_cor)
            self.play_audio_cor = nil
        end
        self.ViewGo:SetActive(false)
        self.ViewGo:SetActive(true)
        local win_info = self.game_end_data.win_info[self.show_win_idx]
        self:ShowWin(win_info)
        self.show_win_idx = self.show_win_idx + 1
        --playing 
        local sound_list = self:GetWinPlayFanSoundList(win_info)
        self.play_audio_cor = coroutine.start(self.PlayAudioCor2, self, sound_list,win_info)


    end
end

function M:ShowCountDown()
    self.uiElemsBinder.okBtn:SetActive(true)
    if self.cur_game_play == EnumDefine.GamePlayType.MahjongStudy then
        self.count_down = 60
    else
        self.count_down = 4
    end
    self.countDownTimer = self.timerTable:Append(self.OnCountDownTimer, 1, self.count_down, self)
    self:OnCountDownTimer()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.photoBtn, self.OnClickPhotoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)
    Event.AddSelfListener(self,InternalEvt.on_guide_click_event,self.OnGuideClickEvent)
    Event.AddSelfListener(self, InternalEvt.trigger_guide_event, self.OnTriggerGuideEvent)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self:NeedDisableAnim() then
        for i, v in pairs(self.uiElemsBinder.animatorList) do
            v.enabled = true;
        end
    end
    self.using_hand_cards = nil
    self.cache_hand_cards = nil
    self.using_hand_space = nil
    self.cache_hand_space = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.showRestartBtnTimer then
        self.showRestartBtnTimer:Clear()
        self.showRestartBtnTimer = nil
    end
    if self.showTimer ~= nil then
        self.showTimer:Stop()
        self.showTimer = nil
    end
    if self.play_audio_cor ~= nil then
        coroutine.stop(self.play_audio_cor)
        self.play_audio_cor = nil
    end
    if not CommonHelper.IsWatchingWindow() then
        local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
        local curGuideCfg = guideModel:GetCurGuideCfg()
        if curGuideCfg and  curGuideCfg.data and curGuideCfg.data.guide_close then
            return;
        end
        Event.Brocast(InternalEvt.on_game_result_single_close)
    end

    UIHelper.HideView(UIViewDef.MahjongStudyTip)
end

--界面销毁
function M:OnDestroy()
    
    if self.taiwanHuaCmp then
        self.taiwanHuaCmp:Destroy()
    end
end

function M:ShowHandCard(uiElemsBinder, idx, flag, is_hu_card, is_cover)
    local cardGo, cache_tab, using_tab = UIHelper.GetChildObjByCache(uiElemsBinder.handsRoot, uiElemsBinder.cardBg, idx, self.cache_hand_cards, self.using_hand_cards)
    local elemsBinder = UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
    if self.cache_hand_cards == nil then
        self.cache_hand_cards = cache_tab
        self.using_hand_cards = using_tab
    end
    elemsBinder.selectBg:SetActive(is_hu_card)
    if is_hu_card then
        cardGo.transform.localScale = cache_vec3:Set(1.1, 1.1, 1.1)
    else
        cardGo.transform.localScale = cache_vec3:Set(1, 1, 1)
    end
    if is_cover then
        UIHelper.ShowCardBack(cardGo, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
    end
end

function M:ShowHandCardSpace(uiElemsBinder, idx)
    local cardSpace, cache_tab, using_tab = UIHelper.GetChildObjByCache(uiElemsBinder.handsRoot, uiElemsBinder.cardSpace, idx, self.cache_hand_space, self.using_hand_space)
    if self.cache_hand_space == nil then
        self.cache_hand_space = cache_tab
        self.using_hand_space = using_tab
    end
end


function M:ShowWin(win_info)
    SoundManager.Play(EnumDefine.SoundName.GameResultSingle, SoundType.UI,false)
    local uiElemsBinder = self.uiElemsBinder
    local room_data = self.room_data
    local start_data = self.start_data
    local win_player
    local dealer_player --庄家
    for _, player in ipairs(room_data.players) do
        if player.user.user_id == win_info.user_id then
            win_player = player
        end
        if player.position_at == start_data.dealer_pos then
            dealer_player = player
        end
    end

    if win_player == nil or dealer_player == nil then
        logError("win_player or dealer_player is nil room_data = %s, win_info:%s, start_data:%s", TableUtil.ToString(room_data), TableUtil.ToString(win_info), TableUtil.ToString(start_data))
        return
    end
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    self.curPlayWinner = win_player;
    local role_id = win_player.user.role_id
    local skin_id = win_player.user.skin_id
    local model = win_player.user.model --使用的形态
    --地鐵模式
    skin_id = CommonHelper.TrySetSubWaySkinId(win_player.user.user_id,skin_id)
    if skin_id == 1002206 then --不破UR的皮肤要加载必杀技spine的一个状态，不走通用逻辑。逆天
        local role_spine_prefab = self.prefabLoader:Load(EResType.Spine, "skill_1002206")
        self.roleGo = FunctionUtil.newObject(role_spine_prefab,self.uiElemsBinder.roleNode)
        local idleName = model == 0 and "IDLE1" or "IDLE2"
        local elemsBinder = CommonHelper.GetUIElemBinder(self.roleGo)
        elemsBinder.skeleton.AnimationState:SetAnimation(0,idleName,true)
        self.roleGo.transform.localPosition = cache_vec3:Set(-60,-60,0)
        self.roleGo.transform.localScale = cache_vec3:Set(0.85,0.85,1)

    else
        local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
        if CommonHelper.CheckRoleSpineExist(resName) then
            self.uiElemsBinder.role2D:SetActive(false);
            local role_prfab = self.prefabLoader:Load(EResType.Spine, resName);
            self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
            if self.roleGo then
                if skin_id == 1002107 or skin_id == 1003606 or role_id == EnumDefine.SpecialRole.MiXiao then
                    if role_id == EnumDefine.SpecialRole.MiXiao then
                        if skin_id == 1005703 or skin_id == 1005702 then
                            model = 0 --不破弥霄氪金皮强制变成人形态
                        else
                            model = win_player.user.voice_model or 0
                        end
                    end
                    self.spineInteractive:InitAnim(self.roleGo,role_id,skin_id,model)
                end

                if skin_id == 1003406 then
                    local elemsBinder = CommonHelper.GetUIElemBinder(self.roleGo)
                    self.spineInteractive:SetAierXiUrSkinState(elemsBinder,"Normal")
                end
                
                if skin_id == 1003604 then
                    local elemsBinder = CommonHelper.GetUIElemBinder(self.roleGo)
                    self.spineInteractive:SetRobotSkinState(elemsBinder,nil,nil,"JIQIREN/YANHUA")
                end
            end
            -- 赤木茂的觉醒皮肤要根据主界面的状态进行切换
            -- DAL联动相关角色也得这样处理
            if self.roleGo and (skin_id == 2000801
                    or skin_id == 1005902 or skin_id == 1006002
                    or skin_id == 1006102 or skin_id == 1006202)
            then
                local elemsBinder = CommonHelper.GetUIElemBinder(self.roleGo)
                local idle_name = self.interactiveModel:GetIdleAnim(self.my_user_id,role_id,skin_id,model,"skeleton")
                if idle_name and idle_name ~= "" then
                    local len = FunctionUtil.GetSpineAnimationDuration2(elemsBinder.skeleton.AnimationState,idle_name)
                    if len ~= nil then
                        elemsBinder.skeleton.AnimationState:SetAnimation(0,idle_name,true)
                    end
                end
            end

            local pos_cfg = CommonHelper.GetSpinePosCfgByPanelName(role_id,skin_id,model,EnumDefine.ShowRolePanel.GameResultSingle)
            if pos_cfg and self.roleGo then
                local pos = pos_cfg.pos
                local scale = pos_cfg.scale
                local rot = pos_cfg.rot
                self.roleGo.transform.localPosition = cache_vec3:Set(pos.x,pos.y,0)
                self.roleGo.transform.localScale = cache_vec3:Set(scale.x,scale.y,0)
                self.roleGo.transform.localRotation = Quaternion.Euler(rot.x, rot.y, rot.z);
            end
        else
            self.uiElemsBinder.role2D:SetActive(true);
            UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.GameResultFinal)
        end
    end

    local playerName = ""
    local mortal_module=nil
    if win_player.mortal_module ~= nil then
        mortal_module=win_player.mortal_module
    else
        mortal_module=win_player.mortalModule
    end
    if self.is_replay and not self.is_watching then
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        if replayModel:IsHideName() or not replayModel:GetCurRoomData().isWithUser then
            if self.my_user_id == win_player.user.user_id then
                playerName = i18NStr.GUIDE_STYLE_TITLE_2
            else
                playerName = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, win_player.position_at + 1,mortal_module)
            end
        else
            playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,win_player.user,win_player.identity,mortal_module)
        end
    else
        playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,win_player.user,win_player.identity,mortal_module)
    end
    if CommonHelper.IsWatchingWindow() then
        ---@type RankWeekYimanModel
        local rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
        local curVideoData = rankWeekYimanModel:GetCurVideoData()
        if win_player.user.user_id == curVideoData.userID then
            playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,curVideoData)
        end
    end
    self.nameBinder.nameTxt.text = playerName

    local userTag = UIHelper.GetSpecialUserTag(win_player.user.user_id,win_player.user.user_tag,self.is_replay,self.is_watching,self.my_user_id)
    UIHelper.SetCommNameTagShow(self.nameBinder.commNameShow,self.uiResLoaderCmptCache,playerName,userTag)

    if self.cur_game_play == EnumDefine.GamePlayType.YouYou then
        self.doraElemsBinder.baBeiTxt.text = win_info.pull_you_num
    else
        self.doraElemsBinder.baBeiTxt.text = win_info.pull_north_num
    end
    --记忆麻将全部显示亲家
    if win_player == dealer_player or self.cur_game_mode == EnumDefine.GameModeType.MemoryMahjong then
        local show_name = i18NStr.GAME_COMMON_QING_1
        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
            show_name = i18NStr.TAI_MAHJONG_END_DEALER
        end
        self.nameBinder.bankerTxt.text = "<color=#fff1fb>"..show_name.."</color>"
        self.nameBinder.typeImage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultSingleNew","settlement_frame_oya_02")
    else
        local show_name = i18NStr.GAME_COMMON_ZI_1
        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
            show_name = i18NStr.TAI_MAHJONG_END_NONDEALER
        end
        self.nameBinder.bankerTxt.text = "<color=#5EEAFF>"..show_name.."</color>"
        self.nameBinder.typeImage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultSingleNew","settlement_frame_oya")
    end

    --番型信息
    --2000点以及以上为满贯
    local base_a = win_info.all_fu *  (2 ^ (win_info.all_fang_num + 2))
    local isSpecialFan = false
    local special_fan_type
    if win_info.fang_info[1] and win_info.fang_info[1].fang_num >= 13 then
        isSpecialFan = true
        special_fan_type = win_info.fang_info[1].fang_type
    end

    if win_info.bash_points ~= nil then
        base_a = win_info.bash_points
    end
    self.special_title_sprite_name = nil
    if base_a >= GameParam.ManGuanNum or win_info.all_fang_num >= 5 then
      
        local sprite_name = UIHelper.GetSpecialTitleName("settlement_text_", win_info.all_point, win_info.all_fang_num, isSpecialFan)
        self.special_title_sprite_name = sprite_name
        local sprite = LocalizationUtil.GetLanSprite(sprite_name, "RoomResultSingleNew", self.uiResLoaderCmptCache)
        uiElemsBinder.specialTitle.sprite = sprite
        uiElemsBinder.specialTitle:SetNativeSize()
        self.uiElemsBinder.specialTitle_Node:SetActive(false)
    elseif self.game_end_type == EMjGameEndType.AK2PGuessSuccess then
        local sprite_name = "game_Guess"
        self.special_title_sprite_name = sprite_name
        local sprite = LocalizationUtil.GetLanSprite(sprite_name, "AK2PGuessMahjong", self.uiResLoaderCmptCache)
        uiElemsBinder.specialTitle.sprite = sprite
        uiElemsBinder.specialTitle:SetNativeSize()
        uiElemsBinder.specialTitle_Node:SetActive(false)

        self.aK2PTingListView:UpdateListData(self.game_end_data.attack_ting_list)
    else
        uiElemsBinder.specialTitle_Node:SetActive(false)
    end
    
    --普通
    local fan_count = #win_info.fang_info
    local fanRoot
    local fanCard
    local isFriendSpecialShow = false

    local friendSpecialFanNum = EMjFangType.fangTypeKaiYiMan
    uiElemsBinder.specialFanFriendRoot:SetActive(false)
    if isSpecialFan or win_info.is_liujumanguan then
        -- 友人房特殊
        local isFriend = self.room_data.options.game_play == EnumDefine.GamePlayType.Friend
        if isFriend and special_fan_type == friendSpecialFanNum  then
            isFriendSpecialShow = true
        end
            --特殊番
            if fan_count <= 4 then
                uiElemsBinder.specialFanRoot:SetActive(true)
                uiElemsBinder.specialFanSmallRoot:SetActive(false)
                fanRoot = uiElemsBinder.specialFanRoot.transform
                fanCard = uiElemsBinder.specialFanObj
            else
                uiElemsBinder.specialFanRoot:SetActive(false)
                uiElemsBinder.specialFanSmallRoot:SetActive(true)
                fanRoot = uiElemsBinder.specialFanSmallRoot.transform
                fanCard = uiElemsBinder.specialFanSmallObj
            end
            uiElemsBinder.fanSmallRoots:SetActive(false)
            uiElemsBinder.fanBigRoots:SetActive(false)
        -- end
    elseif fan_count <= 8 then
        uiElemsBinder.specialFanSmallRoot:SetActive(false)
        uiElemsBinder.specialFanRoot:SetActive(false)
        uiElemsBinder.fanSmallRoots:SetActive(false)
        uiElemsBinder.fanBigRoots:SetActive(true)

        fanRoot = uiElemsBinder.fanBigRoots.transform
        fanCard = uiElemsBinder.fanObj
        --台麻适配修改字体大小
        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan and  LocalizationUtil.GetLanguage() == LanguageType.English then
            local ele = CommonHelper.GetUIElemBinder(fanCard)
            ele.fanNameTxt.fontSize = 28
        end
        
    else
        uiElemsBinder.specialFanSmallRoot:SetActive(false)
        uiElemsBinder.specialFanRoot:SetActive(false)
        uiElemsBinder.fanSmallRoots:SetActive(true)
        uiElemsBinder.fanBigRoots:SetActive(false)

        fanRoot = uiElemsBinder.fanSmallRoots.transform
        fanCard = uiElemsBinder.fanSmallObj

        --台麻适配修改字体大小
        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan and  LocalizationUtil.GetLanguage() == LanguageType.English then
            local ele = CommonHelper.GetUIElemBinder(fanCard)
            ele.fanNameTxt.fontSize = 28
        end
    end

    ---set root 
    self.targetFanRoot = fanRoot
    self.targetFanCard = fanCard
    self.isFriendSpecialShow = isFriendSpecialShow

    local real_all_fang_num = 0
  
    CommonHelper.SortFanList(win_info.fang_info)
    for i = 1, fan_count do
        local info = win_info.fang_info[i]
        real_all_fang_num = real_all_fang_num + info.fang_num
    end

    --反激活
    local childCount = fanRoot.childCount
    for i = 1, childCount do
        local go = fanRoot:GetChild(i - 1)
        go.gameObject:SetActive(false)
    end

    self.scoreNode:SetActive(false)
    uiElemsBinder.yiManBg:SetActive(false)

    self.fanNode:SetActive(false)
    uiElemsBinder.fuNumTxt.text = win_info.all_fu

    self.fanNumText.text = real_all_fang_num
    self.scoreText.text = win_info.all_point
    

    if self.room_data.options.is_luck then
        if win_info.luck_score and win_info.luck_score > 0 then
            uiElemsBinder.zhuyiTxt.text = "+ "..tostring(win_info.luck_score)
        else
            uiElemsBinder.zhuyiTxt.text = tostring(win_info.luck_score)
        end
        uiElemsBinder.zhuyi:SetActive(true)
    else
        uiElemsBinder.zhuyi:SetActive(false)
    end

    --花牌信息
    if self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local gameTable = game:GetGameTable()
        if gameTable then
            local player = gameTable:GetPlayer(win_player.position_at + 1)
            if player then
                local hua_cards = player:GetHuaListFlag()
                local dong_pos = self.start_data.dong_pos
                local self_wind = GameHelper.GetSelfWind(dong_pos + 1,win_player.position_at + 1)
                --如果是七抢1需要补一个抢的花牌
                if self.game_end_type == EMjGameEndType.QiQiangYiEnd or self.game_end_type == EMjGameEndType.QiQiangYiAndChiHuEnd 
                or self.game_end_type == EMjGameEndType.QiQiangYiAndZiMoEnd then
                    local hu_hua_card = gameTable:GetLastOneBuHuaCardFlag()
                    if hu_hua_card then
                        table.insert(hua_cards,hu_hua_card)
                    end
                end
                self.taiwanHuaCmp:SetDisplay(self_wind,hua_cards)
            end
        end
    end

    local handsRoot = uiElemsBinder.handsRoot
    if self.game_end_type == EMjGameEndType.BaXianGuoHaiEnd or self.game_end_type == EMjGameEndType.QiQiangYiEnd  then
        --这部分胡牌没有手牌
        handsRoot.gameObject:SetActive(false)
    else
        handsRoot.gameObject:SetActive(true)
        --手牌信息
        if self.using_hand_cards ~= nil then
            UIHelper.RecycleObj(self.cache_hand_cards, self.using_hand_cards)
            UIHelper.RecycleObj(self.cache_hand_space, self.using_hand_space)
        end

        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan  then
            --台湾麻将，先显示附露，再显示手牌，中间加一个space间隔
            local cardIdx = 0
            if not FunctionUtil.IsLuaNil(win_info.group_cards) then
                for _, group_info in ipairs(win_info.group_cards) do
                    cardIdx = cardIdx + 1
                    self:ShowHandCard(uiElemsBinder, cardIdx, group_info.flag, false, group_info.is_cover)
                end
            end

            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)
            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)

            --如果是7抢1chihu结束，这个hu_card就是最后一张牌
            if self.game_end_type == EMjGameEndType.QiQiangYiAndChiHuEnd and (not self.is_replay) then
                win_info.hu_card = win_info.user_cards[#win_info.user_cards]
            end

            local is_skip_hu = false --自摸的时候需要去掉手牌上的hu的牌
            for _, flag in ipairs(win_info.user_cards) do
                if (self.is_zi_mo or self.game_end_type == EMjGameEndType.QiQiangYiAndChiHuEnd) and flag == win_info.hu_card and not is_skip_hu then
                    is_skip_hu = true
                else
                    cardIdx = cardIdx + 1
                    self:ShowHandCard(uiElemsBinder, cardIdx, flag)
                end
            end
            
            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)
            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)

            if not win_info.is_liujumanguan then
                --胡的牌(自己填充)
                cardIdx = cardIdx + 1
                self:ShowHandCard(uiElemsBinder, cardIdx, win_info.hu_card, true)
            end
            if handsRoot.childCount - 4 >= 15 then
                handsRoot.localScale = Vector3(0.66,0.66,0.66);
            else
                handsRoot.localScale = Vector3(0.8,0.8,0.8);
            end
            uiElemsBinder.huImg.gameObject:SetActive(not win_info.is_liujumanguan)
            
            UIHelper.HideLeftObjByCache(self.cache_hand_cards)
            UIHelper.HideLeftObjByCache(self.cache_hand_space)

        else
            --先显示手牌，然后显示附露， 在显示胡的牌，中间的加一个Space间隔
            local cardIdx = 0
            local is_skip_hu = false --自摸的时候需要去掉手牌上的hu的牌

            if self.cur_game_mode == EnumDefine.GameModeType.MemoryMahjong  then
                --记忆麻将小游戏的摆法不一样,固定跳过最后的胡牌就行
                for index, flag in ipairs(win_info.user_cards) do
                    if self.is_zi_mo and flag == win_info.hu_card and not is_skip_hu and index == #win_info.user_cards then
                        is_skip_hu = true
                    else
                        cardIdx = cardIdx + 1
                        self:ShowHandCard(uiElemsBinder, cardIdx, flag)
                    end
                end
            else
                for _, flag in ipairs(win_info.user_cards) do
                    if self.is_zi_mo and flag == win_info.hu_card and not is_skip_hu then
                        is_skip_hu = true
                    else
                        cardIdx = cardIdx + 1
                        self:ShowHandCard(uiElemsBinder, cardIdx, flag)
                    end
                end
            end
            
            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)
            
            --自己收到服务器协议后填充的附露牌(特殊牌型或者流局滿貫不會有附露)
            if not FunctionUtil.IsLuaNil(win_info.group_cards) then
                for _, group_info in ipairs(win_info.group_cards) do
                    cardIdx = cardIdx + 1
                    self:ShowHandCard(uiElemsBinder, cardIdx, group_info.flag, false, group_info.is_cover)
                end
            end
            
            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)
            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)
            cardIdx = cardIdx + 1
            self:ShowHandCardSpace(uiElemsBinder, cardIdx)
            if not win_info.is_liujumanguan then
                --胡的牌(自己填充)
                cardIdx = cardIdx + 1
                local guess_success_card = self.game_end_data.guess_success_card
                if guess_success_card and guess_success_card > 0 then
                    self:ShowHandCard(uiElemsBinder, cardIdx, guess_success_card, true)
                else
                    self:ShowHandCard(uiElemsBinder, cardIdx, win_info.hu_card, true)
                end
            end
            if handsRoot.childCount - 4 >= 15 then
                handsRoot.localScale = Vector3(0.66,0.66,0.66);
            else
                handsRoot.localScale = Vector3(0.8,0.8,0.8);
            end

            if self.cur_game_mode == EnumDefine.GameModeType.AK2P then
                local guess_success_card = self.game_end_data.guess_success_card
                uiElemsBinder.huImg.gameObject:SetActive(not win_info.is_liujumanguan and (not guess_success_card or guess_success_card <= 0))
            else
                uiElemsBinder.huImg.gameObject:SetActive(not win_info.is_liujumanguan)
            end

            UIHelper.HideLeftObjByCache(self.cache_hand_cards)
            UIHelper.HideLeftObjByCache(self.cache_hand_space)

            --宝牌信息
            local doraElemsBinder = self.doraElemsBinder
            for idx, card in ipairs(doraElemsBinder.liBaoList) do
                local flag
                if not FunctionUtil.IsLuaNil(win_info.li_bao_card) then
                    flag = win_info.li_bao_card[idx]
                end
                if flag == nil or flag == 0 then
                    UIHelper.ShowCardBack(card, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
                else
                    UIHelper.ShowCardFlag(card, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
                end
            end
            local gang_bao_data = self.game_end_data.gang_bao_cards
            for idx, card in ipairs(doraElemsBinder.baoList) do
                local flag
                if idx == 1 then
                    flag = start_data.bao_pai_card
                else
                    if gang_bao_data ~= nil then
                        flag = gang_bao_data.cards[idx - 1]
                    end
                end
                
                if flag == nil or flag == 0 then
                    UIHelper.ShowCardBack(card, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
                else
                    UIHelper.ShowCardFlag(card, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
                end
            end
        end
    end
end

local special_name_to_audio = {
    settlement_text_manguan = 1104,
    settlement_text_tiaoman = 1105,
    settlement_text_beiman = 1106,
    settlement_text_sanbeiman = 1107,
    settlement_text_leijiyiman = 1103,
    settlement_text_yiman = 1108,
    settlement_text_erbeiyiman = 1109,
    settlement_text_sanbeiyiman = 1110,
    settlement_text_sibeiyiman = 1111,
    settlement_text_wubeiyiman = 1112,
    settlement_text_liubeiyiman = 1113,
}

function M:PlayAudioCor2(sound_list,win_info)
    self.uiElemsBinder.photoBtn:SetActive(false)
    self.uiElemsBinder.okBtn:SetActive(false)
    if self:NeedDisableAnim() ~= true then
        coroutine.wait(0.5)
    end
    -- playing 
    local play_interval = 0.1
    local hasYiMan = true

    -- 双子的藤原彩不换语音
    local isGemini = self.curPlayWinner.user.role_id == 10041 and self.curPlayWinner.user.skin_id ~= 1004102
    local idxOffset = 0
    if isGemini then
        idxOffset = math.random(0, 1)
    end

    for idx,v in ipairs(win_info.fang_info or {}) do
        local sound_item = sound_list.normal_list[idx]
        if v.fang_num < GameParam.YiManNum then
            hasYiMan = false
        end
        if self.showTimer ~= nil and self:NeedDisableAnim() ~= true then
            self.showTimer:Stop()
            self.showTimer = nil
        end
        --self.showTimer = self.timerTable:Append(function()
            local fanObj = UIHelper.GetChildObj(self.targetFanRoot, self.targetFanCard, idx)
            local elemsBinder = CommonHelper.GetUIElemBinder(fanObj)
            if elemsBinder.animator ~= nil then
                elemsBinder.animator.enabled = true;
                elemsBinder.animator:Update(0)
            end

            local info = win_info.fang_info[idx]
            if self.cur_game_play == EnumDefine.GamePlayType.MahjongStudy then
                UITools.AddSelfClickHandleSafe(self, fanObj, self.OnClickFanInfo,info.fang_type)
            end
        
            if self.isFriendSpecialShow then
                if LocalizationUtil.GetLanguage() == LanguageType.English then
                    elemsBinder.fanNameTxt.fontSize = 23
                elseif LocalizationUtil.GetLanguage() == LanguageType.Japanese then
                    elemsBinder.fanNameTxt.fontSize = 25
                elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
                    elemsBinder.fanNameTxt.fontSize = 25
                else
                    elemsBinder.fanNameTxt.fontSize = 36
                end
                elemsBinder.fanNameTxt.text = i18NStr.FRIEND_ROOM_SPEACIAL_FAN_TXT
            else

                local suffix = self.cur_game_mode == EnumDefine.GameModeType.TaiWan and "_TW" or ""
                elemsBinder.fanNameTxt.text = i18NStr["GAME_FANG_NAME_" .. info.fang_type..suffix]
                elemsBinder.fanNameTxt.fontSize = 36
                if self.cur_game_mode == EnumDefine.GameModeType.Hidden and info.fang_type == EMjFangType.fangTypeKaiYiMan then
                    elemsBinder.fanNameTxt.text = i18NStr.FRIEND_ROOM_SPEACIAL_FAN_TXT
                    local cur_lan = LocalizationUtil.GetLanguage() 
                    if cur_lan == LanguageType.English then
                        elemsBinder.fanNameTxt.fontSize = 22
                    elseif cur_lan == LanguageType.Japanese or cur_lan == LanguageType.Korean then
                        elemsBinder.fanNameTxt.fontSize = 26
                    else
                        elemsBinder.fanNameTxt.fontSize = 30
                    end

                end
            end

            --特殊背景
            if sound_item.bg and elemsBinder.bg then
                elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultSingleNew",sound_item.bg)
                elemsBinder.bg:SetNativeSize()
            end

            if elemsBinder.fanNumTxt ~= nil then
                elemsBinder.fanNumTxt.text = info.fang_num
            end
            
            if elemsBinder.snowFX_Node ~= nil then
                if self.curPlayWinner ~= nil and self.curPlayWinner.user.role_id == 10022 and self.curPlayWinner.user.skin_id == 1002202 then--不破真昼 播放冰雪特效
                    elemsBinder.snowFX_Node:SetActive(true)
                else
                    elemsBinder.snowFX_Node:SetActive(false)
                end
            end

            --元道雪UR
            if elemsBinder.ydxURFX_Node ~= nil then
                if self.curPlayWinner ~= nil and self.curPlayWinner.user.role_id == 10014 and self.curPlayWinner.user.skin_id == 1001405 then--元道雪
                    elemsBinder.ydxURFX_Node:SetActive(true)
                else
                    elemsBinder.ydxURFX_Node:SetActive(false)
                end
            end

            --夏海UR
            if elemsBinder.xhzlURFX_Node ~= nil then
                if self.curPlayWinner ~= nil and self.curPlayWinner.user.role_id == 10009 and self.curPlayWinner.user.skin_id == 1000905 then--夏海UR
                    elemsBinder.xhzlURFX_Node:SetActive(true)
                else
                    elemsBinder.xhzlURFX_Node:SetActive(false)
                end
            end

            --小仓奏UR
            if elemsBinder.xczURFX_Node ~= nil then
                if self.curPlayWinner ~= nil and self.curPlayWinner.user.role_id == 10021 and self.curPlayWinner.user.skin_id == 1002107 then--小仓奏UR
                    elemsBinder.xczURFX_Node:SetActive(true)
                else
                    elemsBinder.xczURFX_Node:SetActive(false)
                end
            end

            --不破UR
            if elemsBinder.buPoURFX_Node ~= nil then
                if self.curPlayWinner ~= nil and self.curPlayWinner.user.role_id == 10022 and self.curPlayWinner.user.skin_id == 1002206 then
                    elemsBinder.buPoURFX_Node:SetActive(true)
                else
                    elemsBinder.buPoURFX_Node:SetActive(false)
                end
            end

            if elemsBinder.arxURFX_Node ~= nil then
                if self.curPlayWinner ~= nil and self.curPlayWinner.user.role_id == 10034 and self.curPlayWinner.user.skin_id == 1003406 then
                    elemsBinder.arxURFX_Node:SetActive(false)
                    elemsBinder.arxURFX_Node:SetActive(true)
                    elemsBinder.animatorAx:Update(0)
                else
                    elemsBinder.arxURFX_Node:SetActive(false)
                end
            end

            --CXL ur
            if elemsBinder.cxlURFX_Node ~= nil then
                if self.curPlayWinner ~= nil and self.curPlayWinner.user.role_id == 10050 and self.curPlayWinner.user.skin_id == 1005005 then
                    elemsBinder.cxlURFX_Node:SetActive(false)
                    elemsBinder.cxlURFX_Node:SetActive(true)
                else
                    elemsBinder.cxlURFX_Node:SetActive(false)
                end

            end


       -- end, 0.0,1)
        if self:NeedDisableAnim() ~= true then
            local model = sound_item.model
            -- 双子轮换语音
            if isGemini then
                model = (idx + idxOffset) % 2 == 0 and EnumDefine.RoleModel.White or EnumDefine.RoleModel.Normal
            end

            if sound_item and sound_item.type == 1 then
                local len = SoundManager.PlayWithRole(sound_item.role_id,sound_item.skin_id, model, sound_item.sound, SoundType.FanType)
                if len ~= nil then
                    coroutine.wait(len + play_interval)
                else
                    coroutine.wait(play_interval)
                end
                --指令：没有音效的
            elseif sound_item and sound_item.type == 3 then
                coroutine.wait(0.4)

            elseif sound_item and sound_item.type == 2 then

                local len = SoundManager.PlayFan(sound_item.role_id,sound_item.skin_id, model, sound_item.sound, sound_item.quan_feng_idx, sound_item.player_type)
                if len ~= nil then
                    coroutine.wait(len + play_interval)
                else
                    coroutine.wait(play_interval)
                end   
            end

        end
    end




    if #sound_list.special_list > 0 then

    end    
    local diff = 0.3;
    if self:NeedDisableAnim() == true then
        diff = 9999;
    end
    self.timerTable:Append(function()
        --13番以及以上为役满 且不是累计役满
        if win_info.all_fang_num >= GameParam.YiManNum and hasYiMan == true then
            --役满
            self.uiElemsBinder.yiManBg:SetActive(true)
            self.fanNode:SetActive(false)
        else
            self.uiElemsBinder.yiManBg:SetActive(false)
            --流局满贯不需要显示
            self.fanNode:SetActive(not win_info.is_liujumanguan)
        end
    end, 0.4-diff, 1)
    self.timerTable:Append(function()
        self.scoreNode:SetActive(true)
    end, 0.4-diff, 1)

    self.timerTable:Append(function()
        SoundManager.Play("game_result_point_show", SoundType.Extension)
    end, 0.3-diff, 1)

    local okBtnTime = 1-diff
    if #sound_list.special_list > 0 then
        self.timerTable:Append(function()
            local sound_item = sound_list.special_list[1]
            if sound_item.sound and sound_item.sound ~= "" then
                self.timerTable:Append(function()
                    local len = SoundManager.PlayWithRole(sound_item.role_id,sound_item.skin_id,sound_item.model, sound_item.sound, SoundType.FanType)
                end,0.5,1)
            end
            
            if self.cur_game_mode ~= EnumDefine.GameModeType.TaiWan then
                self.uiElemsBinder.specialTitle_Node:SetActive(true)
            end
            
            if win_info.all_fang_num >= GameParam.YiManNum then
                self.uiElemsBinder.specialTitleAnim:Play("SpecialTitle_vfx_Anima",0,0)
                self.uiElemsBinder.specialTitle_VFX:SetActive(true)
                SoundManager.Play("game_result_specialfan_show", SoundType.GameAct,false)
            else
                self.uiElemsBinder.specialTitleAnim:Play("SpecialTitle_vfx_AnimaNoVFX",0,0)
                self.uiElemsBinder.specialTitle_VFX:SetActive(false)
                self.timerTable:Append(function()
                    SoundManager.Play("game_result_min_fan", SoundType.GameAct,false)
                end,0.1,1)
            end
        end,1.1-diff,1)
        okBtnTime = 1.8-diff
    end
    self.timerTable:Append(function()
        self.uiElemsBinder.photoBtn:SetActive(true)

        local show_truly_win_info = self.guideModel:GetTrulyWinInfo()
        if show_truly_win_info then
            self.uiElemsBinder.okBtn:SetActive(false) 
        else
            self.uiElemsBinder.okBtn:SetActive(true)
        end
    
        if (self.is_replay and not self.is_watching) or self.is_guide then
            self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>",i18NStr.COMMON_NAME_OK)
        else
            self:ShowCountDown()
        end
        if not DeviceManager.IsSupperSavePhone() then
            self.uiElemsBinder.photoBtn:SetActive(false)
        end
        if CommonHelper.IsWatchingWindow() then
            self.uiElemsBinder.photoBtn:SetActive(false)
            self.uiElemsBinder.okBtn:SetActive(false)
            self.showRestartBtnTimer = TimerTable.new()
            Event.Brocast(InternalEvt.replay_showrestartbtn)
        end
    end, okBtnTime, 1)
    if self.isAutoNext then
        self.uiElemsBinder.okBtn:SetActive(false)
        self.timerTable:Append(function()
            self:ShowNextWin()
        end,okBtnTime + 1,1)
    end

    --智雀学院的一个引导
    if self.cur_game_play == EnumDefine.GamePlayType.MahjongStudy then 
        local cache_key = string.format("mahjong_study_fan_guide_%s",self.my_user_id)
        local state = csharp.PlayerPrefs.GetInt(cache_key,0)
        if state == 0 then
            if self.show_win_idx >= #self.game_end_data.win_info then
                self.guideModel:StartSpecialGuide(4007)
                csharp.PlayerPrefs.SetInt(cache_key,1)
            end
        end
    end
    self.play_audio_cor = nil
end

--获取报番声音列表
function M:GetWinPlayFanSoundList(win_info)

    local fan_count = #win_info.fang_info
    local sound_list = {}
    sound_list.normal_list = {}
    sound_list.special_list = {}
    local win_player
    for _, player in ipairs(self.room_data.players) do
        if player.user.user_id == win_info.user_id then
            win_player = player
            break
        end
    end
    local role_id  = 10001
    local model = 0
    local skin_id = 0
    if win_player ~= nil then
        role_id = win_player.user.role_id
        skin_id = win_player.user.skin_id
        model = win_player.user.model
    end
    --满贯 溢满音效
    local special_audio_name
    
    if win_info.is_liujumanguan then
        special_audio_name = 1104
    else
        local special_name = self.special_title_sprite_name
        if special_name ~= nil then
            special_audio_name = special_name_to_audio[special_name] or ""
        end
    end

    local yi_fang_num = 0
    if fan_count >= 2 then

        for _, info in ipairs(win_info.fang_info) do
            if info.fang_type == 10 or info.fang_type == 11 then
                yi_fang_num = yi_fang_num + 1
                info.feng = yi_fang_num
            end
        end
    end

    local player = GameHelper.GetPlayerData(self.room_data.players, win_info.user_id)
    local player_type = GameHelper.ChairIDToPlayerType(self.start_data.dealer_pos + 1, player.position_at + 1, self.room_data.options.player_count)
    local is_same_feng = player_type == self.quan_feng_idx and yi_fang_num >= 2
    --- for it
    for idx,info in  pairs(win_info.fang_info) do
        --风
        if (info.fang_type == 10 or info.fang_type == 11) and is_same_feng and (info.feng and info.feng == 2) then
            --风
            local audio_name  = 1008 + player_type - 1
            local item = {sound = audio_name,type = 1,role_id = role_id,model = model,skin_id = skin_id}
            table.insert(sound_list.normal_list,item)
        elseif info.fang_type == EMjFangType.fangTypeYiPaiBei then--役牌北
            local audio_name  = 1004
            local item = {sound = audio_name,type = 1,role_id = role_id,model = model,skin_id = skin_id}
            table.insert(sound_list.normal_list,item)
        elseif info.fang_type == EMjFangType.fangTypeBaoPai then
            --宝牌
            local bao_num  = info.fang_num
            local audio_name = 1077 + bao_num - 1
            if bao_num > 12 then
                audio_name = 1089
            end
            local item = { sound = audio_name ,type = 1,role_id = role_id,model = model,skin_id = skin_id}
            table.insert(sound_list.normal_list,item)

        elseif info.fang_type == EMjFangType.fangTypePullNorth then
           --拔北
            local bao_north_num =  info.fang_num 
            local audio_name = 90000 + bao_north_num
            local item = { sound = audio_name ,type = 1,role_id = role_id,model = model,skin_id = skin_id}
            table.insert(sound_list.normal_list,item)
        elseif info.fang_type == EMjFangType.fangTypeLiBaoPai then
            --里宝
            local li_bao_num = info.fang_num
            local audio_name = 1077 + li_bao_num - 1
            if li_bao_num > 12 then
                audio_name = 1089
            end
            local item = { sound = audio_name ,type = 1,role_id = role_id,model = model,skin_id = skin_id}
            table.insert(sound_list.normal_list,item)
        elseif info.fang_type == EMjFangType.fangTypeQiBaoPai then
            --赤宝
            local chi_num =  info.fang_num
            local audio_name = 1090 + chi_num - 1
            local item = { sound = audio_name,type = 1,role_id = role_id,model = model,skin_id = skin_id}
            table.insert(sound_list.normal_list,item)
            --指令的特殊番型
        elseif info.fang_type == EMjFangType.fangTypeYiPaiMenDong then
            local item = { sound = 1001,type = 3,role_id = role_id,model = model,skin_id = skin_id,bg = "directive_frame_number"}
            table.insert(sound_list.normal_list,item)
        elseif info.fang_type == EMjFangType.fangTypeYiPaiMenNan then
            local item = { sound = 1002,type = 3,role_id = role_id,model = model,skin_id = skin_id,bg = "directive_frame_number"}
            table.insert(sound_list.normal_list,item)

        elseif info.fang_type == EMjFangType.fangTypeYiPaiMenXi then
            local item = { sound = 1003,type = 3,role_id = role_id,model = model,skin_id = skin_id,bg = "directive_frame_number"}
            table.insert(sound_list.normal_list,item)
        elseif info.fang_type == EMjFangType.fangTypeYiPaiMenBei then
            local item = { sound = 1004,type = 3,role_id = role_id,model = model,skin_id = skin_id,bg = "directive_frame_number"}
            table.insert(sound_list.normal_list,item)
        elseif info.fang_type == EMjFangType.fangTypeWeiLiuXiaoYing or info.fang_type == EMjFangType.fangTypeYouLiWusuan or info.fang_type == EMjFangType.fangTypeCuoWuJisuan then
            local item = { sound = "",type = 3,role_id = role_id,model = model,skin_id = skin_id,bg = "directive_frame_number"}
            table.insert(sound_list.normal_list,item)
        else
            local item = {role_id = role_id,model = model,skin_id = skin_id, sound = info.fang_type,type = 2,quan_feng_idx = self.quan_feng_idx,player_type = player_type}
            table.insert(sound_list.normal_list,item)
        end
    end

    if special_audio_name ~= nil then
        local item = {role_id = role_id,model = model,skin_id = skin_id,sound = special_audio_name,type = 1}
        table.insert(sound_list.special_list,item)
    end

    --如果是台麻(台麻不需要播放语音，不需要播放特效番型)
    if self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
        for k,v in pairs(sound_list.normal_list or {}) do
            v.type = 3
        end
        sound_list.special_list = {}
    end
    return sound_list
end

function M:OnCountDownTimer()
    self.count_down = self.count_down - 1
    if self.count_down <= 0 then
        if not (self.is_replay and not self.is_watching) then
            if self.countDownTimer ~= nil then
                self.countDownTimer:Stop()
                self.countDownTimer = nil
            end    
            self:ShowNextWin()
        end
    else
        self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color> (%ss)", i18NStr.COMMON_NAME_OK, self.count_down)
    end
end

function M:OnClickFanInfo(go,fan_type)
    local cfg = Configuration.mahjong_study_fan_config[fan_type]
    if cfg then
        UIHelper.ShowView(UIViewDef.MahjongStudyTip,cfg)  
    end
end

function M:OnClickPhotoBtn()
    CommonHelper.CaptureScreenshot()
    local eventStr = UIHelper.CreateEventKey("single_settlement_screenshot");
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnClickOkBtn()

    if self.countDownTimer ~= nil then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end      
    self:ShowNextWin()
end

function M:OnGuideClickEvent(event_type)
    if event_type ==EnumDefine.GuideEvent.CloseSingle then
        self:OnClickOkBtn()
    end
end

function M:OnTriggerGuideEvent(data)
    if data.single_click then
        self:OnClickOkBtn()
        self.guideModel:GoToNextStep()
    end
    if data.ok_show then
        local okBtn = self.uiElemsBinder.okBtn
        okBtn:SetActive(data.ok_show)
    end
end

function M:UpdateLanguage()
    local uiElemBinder = self.uiElemsBinder
    
    uiElemBinder.fuName.sprite = LocalizationUtil.GetLanSprite("settlement_text_fu", "RoomResultSingleNew", self.uiResLoaderCmptCache, SpriteStrategy.CNUseJP)
    uiElemBinder.fuName:SetNativeSize()
    uiElemBinder.totalTai.text = i18NStr.TAI_MAHJONG_END_TAI_1
    LocalizationUtil.UpdateUILanguage(uiElemBinder,self.uiResLoaderCmptCache)
    if self.taiwanHuaCmp then
        self.taiwanHuaCmp:UpdateLanguage()
    end
end


return M
