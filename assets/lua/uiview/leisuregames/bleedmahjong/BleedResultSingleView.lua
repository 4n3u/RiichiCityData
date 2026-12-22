--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/6/17 20:55:41
    Comment: 单局结算界面
]]
local TimerTable       = require "Common/TimerTable"
local PrefabLoader     = require "Modules/Resource/PrefabLoader"
local UIViewBase       = require "Modules/UIView/UIViewBase"
local SimpleListView   = require "UIView/Common/SimpleListView"
local SpineInteractive = require "UIView/Common/SpineInteractive"
local M                = class(UIViewBase)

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
    self.interactiveModel =  GameModules.ModelMgr:GetModel(EModelType.InteractiveModel)
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.FX_MIDLE)
    else
        self:SetUILayer(UIViewDef.BleedResultSingle.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type NormalGameModel
    self.gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
         --血流玩法特有
    self.bleeding_win_info_list = {}
    self.roleGo = nil
    self.cards_go_list = {}
    self.spaces_go_list = {}
end


function M:NeedDisableAnim()
    if self.is_replay and not self.is_watching and not self.is_guide then
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        local replaySet = replayModel:GetCurSetting()
        local is_show_anim = replaySet[EMjSettingType.ShowAnim]
        if is_show_anim ~= nil then
            return not is_show_anim
        end
    end
    return false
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
    self.bleeding_win_info_list =self.game_end_data.bleeding_win_info_list or {}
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
    
    doraElemsBinder.liBaoBg.localScale = Vector3(1,1,1)
    doraElemsBinder.baoBg.localScale = Vector3(1,1,1)
    doraElemsBinder.liBaoRoot.localPosition = Vector3(-1006.8,1.9,0)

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
    if self.show_win_idx > #self.bleeding_win_info_list then
        if self.isAutoNext then
            Event.Brocast(InternalEvt.replay_showrestartbtn)
        else
            if self.is_replay then
                self.uiElemsBinder.okBtn:SetActive(true)
            else
                self:ShowCountDown()
            end
        end
    else
        if (not (self.is_replay and not self.is_watching)) and (not self.is_guide) then
            self.uiElemsBinder.okBtn:SetActive(false)
        end
        self.ViewGo:SetActive(false)
        self.ViewGo:SetActive(true)
        local win_info = self.bleeding_win_info_list[self.show_win_idx]
        self:ShowWin(win_info)
        self.show_win_idx = self.show_win_idx + 1
    end
end

function M:ShowCountDown()
    self.uiElemsBinder.okBtn:SetActive(true)
    self.count_down = 4
    self.countDownTimer = self.timerTable:Append(self.OnCountDownTimer, 1, self.count_down, self)
    self:OnCountDownTimer()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.photoBtn, self.OnClickPhotoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)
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

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if not CommonHelper.IsWatchingWindow() then
        Event.Brocast(InternalEvt.on_game_result_single_close)
    end
end

--界面销毁
function M:OnDestroy()

end

function M:ShowHandCard(uiElemsBinder, idx, flag, is_hu_card, is_cover)
    local cardGo = self:GetCardGo(idx)
    local elemsBinder = UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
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
    local uiElemsBinder = self.uiElemsBinder
    local space = self.spaces_go_list[idx]
    if space then
        space.transform.parent =  uiElemsBinder.handsRoot
    else
        local space = FunctionUtil.newObject(uiElemsBinder.cardSpace, uiElemsBinder.handsRoot)
        table.insert(self.spaces_go_list,space)
    end
end

function M:GetCardGo(idx)
    local uiElemsBinder = self.uiElemsBinder
    local go = self.cards_go_list[idx]
    if go then
        go:SetActive(true)
        go.transform.parent = uiElemsBinder.handsRoot
        return go
    end
    local cardGo = FunctionUtil.newObject(uiElemsBinder.cardBg, uiElemsBinder.handsRoot)
    table.insert(self.cards_go_list,cardGo)
    return cardGo
end

function M:ShowWin(win_info)
    if win_info == nil then
        --结束播报
        self:Close()
        return
    end
   
    for k,v in pairs(self.spaces_go_list or {}) do
        v:SetActive(false)
        v.transform.parent = self.ViewGo.transform
    end

    for k,v in pairs(self.cards_go_list or {}) do
        v:SetActive(false)
        v.transform.parent = self.ViewGo.transform
    end

    SoundManager.Play(EnumDefine.SoundName.GameResultSingle, SoundType.UI,false)
    local uiElemsBinder = self.uiElemsBinder
    local room_data = self.room_data
    local start_data = self.start_data
    local bleed_win_info = self.bleeding_win_info_list[self.show_win_idx] or {}
    local win_player = nil
    local win_position_at = nil
    for _, player in ipairs(room_data.players) do
        if player.user.user_id == bleed_win_info.user_id then
            win_player = player
            win_position_at = player.position_at
            break
        end
    end

     --先显示手牌，然后显示附露， 在显示胡的牌，中间的加一个Space间隔
     local handsRoot = uiElemsBinder.handsRoot
     local cardIdx = 0
     local is_skip_hu = false --自摸的时候需要去掉手牌上的hu的牌

     --给手牌排序
     GameHelper.SortHands(bleed_win_info.user_cards)
     
     for _, flag in ipairs(bleed_win_info.user_cards) do
         if self.is_zi_mo and flag == win_info.hu_card and not is_skip_hu then
             is_skip_hu = true
         else
             cardIdx = cardIdx + 1
             self:ShowHandCard(uiElemsBinder, cardIdx, flag)
         end
     end
     
     cardIdx = cardIdx + 1
     self:ShowHandCardSpace(uiElemsBinder, cardIdx)

     --处理附露信息
     local group_cards = {}
     for _,info in ipairs(bleed_win_info.fu_lou_list or {}) do
        for k,flag in ipairs(info.group_cards or {}) do
            local is_cover = info.action_type == EMjActionType.ActionAnGang
            is_cover = is_cover and (k == 1 or k == 4)
            table.insert(group_cards, {flag = flag, is_cover = is_cover})
        end

        if info.bu_gang_peng_card and info.bu_gang_peng_card ~= 0 then
            table.insert(group_cards, {flag = info.bu_gang_peng_card, is_cover = false})
        end

        table.insert(group_cards, {flag = info.card, is_cover = info.action_type == EMjActionType.ActionAnGang})
    end

    if not FunctionUtil.IsLuaNil(group_cards) then
         for _, group_info in ipairs(group_cards) do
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


     if handsRoot.childCount - 4 >= 15 then
         handsRoot.localScale = Vector3(0.66,0.66,0.66);
     else
         handsRoot.localScale = Vector3(0.8,0.8,0.8);
     end

     --宝牌信息
     local doraElemsBinder = self.doraElemsBinder
     for idx, card in ipairs(doraElemsBinder.liBaoList) do
         local flag
         if not FunctionUtil.IsLuaNil(bleed_win_info.li_bao_card) then
             flag = bleed_win_info.li_bao_card[idx]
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

     --展示胡牌的类型
     local zimo = nil
     local ronghe = nil
     for k,v in pairs(bleed_win_info.hu_type_list or {}) do
        if v == 0 then
            ronghe = true
        end
        if v == 1 then
            zimo = true
        end
     end

     if ronghe and zimo then
        uiElemsBinder.ziMoGo:SetActive(true)
        uiElemsBinder.andGo:SetActive(true)
        uiElemsBinder.huGo:SetActive(true)
     elseif ronghe then
        uiElemsBinder.ziMoGo:SetActive(false)
        uiElemsBinder.andGo:SetActive(false)
        uiElemsBinder.huGo:SetActive(true)
     elseif zimo then
        uiElemsBinder.ziMoGo:SetActive(true)
        uiElemsBinder.andGo:SetActive(false)
        uiElemsBinder.huGo:SetActive(false)
     end

     --展示胡过的牌
     for i = 0,uiElemsBinder.huRoots.childCount - 1 do
        local old = uiElemsBinder.huRoots:GetChild(i)
        old.gameObject:SetActive(false)
     end
 
     local count = 0 
     local cidx = 0 

     local hu_card_map = {}
     local game = GameModules.ProceMgr:GetCurrProce():GetGame()
     local gameTable = game.gameTable
     local playerCmp = gameTable:GetPlayer(win_position_at + 1)
     hu_card_map = playerCmp:GetBleedHuCardData()
     for _, item in pairs(hu_card_map or {}) do
        count = count + item.num
        cidx = cidx + 1
        local go = UIHelper.GetChildObj(uiElemsBinder.huRoots, uiElemsBinder.cardBg2, cidx)
        local ele = CommonHelper.GetUIElemBinder(go)
        UIHelper.ShowCardFlag(go, tonumber(item.flag), self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
        ele.huNum.text = item.num
     end
     
     --展示最好成绩
     local spr,num = self:GetBestHuInfo(bleed_win_info)
     uiElemsBinder.huTimes.text =  count
     if spr then
        uiElemsBinder.bestScore.sprite = spr
        uiElemsBinder.bestScore.gameObject:SetActive(true)
        uiElemsBinder.fanContent:SetActive(false)
     else
        uiElemsBinder.bestScore.gameObject:SetActive(false)
        uiElemsBinder.fanContent:SetActive(true)
        uiElemsBinder.fanNumTxt.text= num
     end
     uiElemsBinder.scoreTxt.text =  bleed_win_info.total_hu_point
     --展示角色
     local role_id = win_player.user.role_id
     local skin_id = win_player.user.skin_id
     local model = win_player.user.model --使用的形态

     if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
     end
     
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
            if skin_id == 1002107 or role_id == EnumDefine.SpecialRole.MiXiao then
                if role_id == EnumDefine.SpecialRole.MiXiao then
                    if skin_id == 1005703 or skin_id == 1005702 then
                        model = 0 --不破弥霄氪金皮强制变成人形态
                    else
                        model = win_player.user.voice_model or 0
                    end
                end
                self.spineInteractive:InitAnim(self.roleGo,role_id,skin_id,model)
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
            uiElemsBinder.role2D:SetActive(true);
            UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.GameResultFinal)
        end
    end

     local playerName = self:GetWinPlayerNickName(win_player)
     local userTag = UIHelper.GetSpecialUserTag(win_player.user.user_id,win_player.user.user_tag,self.is_replay,self.is_watching,self.my_user_id)
     UIHelper.SetCommNameTagShow(self.nameBinder.commNameShow,self.uiResLoaderCmptCache,playerName,userTag)


     self.timerTable:Append(function ()
        self:ShowNextWin()
     end,3,1)
end

function M:GetWinPlayerNickName(win_player)
    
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
    return playerName

end

function M:GetBestHuInfo(bleed_win_info)
    
    local max_hu_info = bleed_win_info.max_hu_info
    local base_a = max_hu_info.all_fu *  (2 ^ (max_hu_info.all_fang_num + 2))
    local isSpecialFan = false
    local special_fan_type
    if max_hu_info.fang_info[1] and max_hu_info.fang_info[1].fang_num >= 13 then
        isSpecialFan = true
        special_fan_type = max_hu_info.fang_info[1].fang_type
    end

    if max_hu_info.bash_points ~= nil then
        base_a = max_hu_info.bash_points
    end

    if base_a >= GameParam.ManGuanNum or max_hu_info.all_fang_num >= 5 then
        local sprite_name = UIHelper.GetBleedHuSpecialTitleName("settlement_text_", max_hu_info.all_point, max_hu_info.all_fang_num, isSpecialFan)
        self.special_title_sprite_name = sprite_name
        local sprite = LocalizationUtil.GetLanSprite(sprite_name, "RoomResultSingleNew", self.uiResLoaderCmptCache)
        return sprite
    end
    return nil,max_hu_info.all_fang_num
end



function M:OnCountDownTimer()
    self.count_down = self.count_down - 1
    if self.count_down <= 0 then
        if not (self.is_replay and not self.is_watching) then
            if self.countDownTimer ~= nil then
                self.countDownTimer:Stop()
                self.countDownTimer = nil
            end
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqUserPrepare()
            self:Close()
        end
    else
        self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color> (%ss)", i18NStr.COMMON_NAME_OK, self.count_down)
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
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqUserPrepare()
    -- 下一个
    if self.show_win_idx >= #self.bleeding_win_info_list then
        self:Close()
    else
        self:ShowNextWin()
    end  
end

function M:UpdateLanguage()
    local uiElemBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemBinder,self.uiResLoaderCmptCache)
    uiElemBinder.huTimesTxt.text = i18NStr.Fury_Waves_Match_Ron_Display
    uiElemBinder.huTimesEnd.text = i18NStr.Fury_Waves_Win_End
    uiElemBinder.bestTxt.text = i18NStr.Fury_Waves_Result_Log_Text_6

end

return M
