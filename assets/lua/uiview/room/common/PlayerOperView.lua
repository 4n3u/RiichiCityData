--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/7 17:17:59
    Comment: 玩家操作界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local EGameCmptType = require "ProceStates/Game/EGameCmptType"
local TingDetailCmp = require "UIView/Room/Common/TingDetailCmp"

--local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec2 = Vector2.New(0, 0)
local csharp = csharp
local Application = csharp.Application
local RuntimePlatform = csharp.RuntimePlatform
local isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor  or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer
local isMobilePlatform = Application.isMobilePlatform
local Input = csharp.Input
local Util = csharp.Util

local GoldColor = Color.New(243 / 255,219 / 255,2 / 255,1)
local WhiteColor = Color.New(1,1,1,1)

local action_type_to_idx = {
    [EMjActionType.ActionCheck] = 1,
    [EMjActionType.ActionZiMo] = 2,
    [EMjActionType.ActionChiHu] = 3,
    [EMjActionType.ActionLiZhi] = 4,
    [EMjActionType.ActionKaiLiZhi] = 5,
    [EMjActionType.ActionEndGame] = 6,
    [EMjActionType.ActionMingGang] = 7,
    [EMjActionType.ActionAnGang] = 7,
    [EMjActionType.ActionBuGang] = 7,

    [EMjActionType.ActionPeng] = 8,

    [EMjActionType.ActionZuoChi] = 9,
    [EMjActionType.ActionZhongChi] = 9,
    [EMjActionType.ActionYouChi] = 9,

    [EMjActionType.ActionPullNorth] = 10,

    [EMjActionType.ActionQiangHuaHu] = 3,
    [EMjActionType.ActionXuanGaoTing] = 11,
    [EMjActionType.ActionAKXuanGaoTing] = 11,
    [EMjActionType.ActionPullYou] = 12,
    [EMjActionType.ActionHandDrawCard] = 13,
    [EMjActionType.ActionPass] = 14,
    [EMjActionType.ActionYouYouXuanGaoTing] = 11,

}

local YiManTipsType = 
{
    None = 0,
    Probably = 1,
    Sure = 2,
}

local ZhenTingTipsTextConfig = {
    [EnumDefine.GameModeType.Normal] = {
        [1] = "retention_Furiten_tips_1",
        [2] = "retention_Furiten_tips_2",
        [3] = "retention_Furiten_tips_3",
    },
    [EnumDefine.GameModeType.Seventeen] = {
        [1] = "retention_Furiten_tips_1",
        [2] = "retention_Furiten_Seventeen_Steps_tips_2",
        [3] = "retention_Furiten_Seventeen_Steps_tips_3",
    },
}

local BtnsEn2Taiwan = {
    ["Inning_btn_operate_chi"] = {
        aim = LanguageType.English,
        lan = false,
        src = "Inning_btn_operate_chi_en_tw"
    },
    ["Inning_btn_operate_peng"] = {
        aim = LanguageType.English,
        lan = false,
        src = "Inning_btn_operate_peng_en_tw",
    },
    ["Inning_btn_operate_gang"] = {
        aim = LanguageType.English,
        lan = false,
        src = "Inning_btn_operate_gang_en_tw",
    },
    ["Inning_btn_operate_zimo"] = {
        aim = LanguageType.English,
        lan = false,
        src = "Inning_btn_operate_zimo_en_tw",
    },
    ["Inning_btn_operate_ronghe"] = {
        lan = true,
        src = "Inning_btn_operate_hu"
    },
    ["Inning_btn_operate_xuangaotingpai"] = {
        lan = true,
        src = "Inning_btn_operate_DeclareReady"
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    --EMjActionType
    self.is_mobile = csharp.Application.isMobilePlatform
    ---@type NormalGameModel
    self.gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.operList = self.uiElemsBinder.operList
    self.exList = self.uiElemsBinder.exList
    self.timerTable = TimerTable.new()
    self.inputTimerTable = TimerTable.new()
    self.auto_gang_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.autoGangNode)
    self.auto_gang_toggle = UIToggleComp.new(uiElemsBinder.autoGangNode, false, nil, function(is_select, params)
        self:OnAutoGangToggle(is_select)
    end)

    self.auto_babei_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.autoBaBeiNode)
    self.auto_babei_toggle = UIToggleComp.new(uiElemsBinder.autoBaBeiNode, false, nil, function(is_select, params)
        self:OnAutoBaBeiToggle(is_select)
    end)

    self.auto_pullyou_toggle = UIToggleComp.new(uiElemsBinder.autoBaYouNode,false,nil,function(is_select,params)
        self:OnAutoPullYouToggle(is_select)
    end)
    self:OnResolutionChange()

    self.tingDetailCmp = TingDetailCmp.new(uiElemsBinder.tingInfoNode,self)

    self.is_first_xun_in = false --是否第一巡摸牌
    self.isQingYiSe = false
    self.is_game_end = false
    self.isShowArrow = false
    self.orgCDTextPos = self.uiElemsBinder.bigCDTxt.transform.anchoredPosition
    self.orgAddCDNodePos = self.uiElemsBinder.addCDNode.transform.anchoredPosition
    self.zhenTingTipsType = nil
    self.cache_recommend_list = {}
    self.active_recommend_list = {}
    self.cur_xiang_ting_num = nil
    self.recommend_card_list = {}
    self.bao_anim_done = false
end

function M:OnShow(is_replay, enter_room_data)
    if CommonHelper.IsWatchingWindow() then
        self.ViewGo:SetActive(false)
    end
    self.is_replay = is_replay
    self.enter_room_data = enter_room_data
    self.is_convenient_tips = enter_room_data.options.is_convenient_tips

    if enter_room_data and  enter_room_data.options then
        self.isQingYiSe = enter_room_data.options.game_mode == EnumDefine.GameModeType.QingYiSeTrial
    end
    local uiElemsBinder = self.uiElemsBinder

    if enter_room_data.options.game_play == EnumDefine.GamePlayType.YouYou then
        uiElemsBinder.operBtnList.transform.localPosition = Vector3.New(960,-460,0)
    end

    --是否断线重连进来
    if  enter_room_data.is_reconnect then
        self.bao_anim_done = true
    end

 
    self:HideOperBtns()
    uiElemsBinder.addCDNode:SetActive(false)
    uiElemsBinder.bigCDTxt.gameObject:SetActive(false)
    uiElemsBinder.tipsBgNormal.gameObject:SetActive(false)

    self.is_watching = false
    if is_replay then
        self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    end
    local is_guide = GameModules.ProceMgr:GetCurrProceType() == EProceStateType.GuideGame
    self.is_guide = is_guide
 
    self:StartFasterCtrl()
    if enter_room_data ~= nil and enter_room_data.is_reconnect then
        GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateAutoGang(false)
        --self:OnLiZhiBrc()
    end
    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(enter_room_data,EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(enter_room_data,EnumDefine.ItemType.CardFace)
    self:UpdateOperBtnsLanguage();
    self:UpdateGangName()

end

function M:UpdateOperBtnsLanguage()
    local btns = self.uiElemsBinder.operBtns;
    local lan_name = string.format("_language_%s", "operBtns")
    local lan_keys = self.uiElemsBinder[lan_name]
    local enter_room_data = self.enter_room_data
    local langType = LocalizationUtil.GetLanguage() 
    for idx, lan_key in pairs(lan_keys) do
        --台麻英文需要转换
        if enter_room_data and enter_room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
            local change_cfg = BtnsEn2Taiwan[lan_key]
            if change_cfg then
                if change_cfg.lan then --所有按钮都替换
                    UIHelper.LoadTableBtnsIcon(btns[idx],change_cfg.src,self.uiResLoaderCmptCache,change_cfg.lan)
                elseif change_cfg.aim == langType then --不分语言替换
                    UIHelper.LoadTableBtnsIcon(btns[idx],change_cfg.src,self.uiResLoaderCmptCache,change_cfg.lan)
                else --没有
                    UIHelper.LoadTableBtnsIcon(btns[idx],lan_key,self.uiResLoaderCmptCache,true)
                end
            else
                UIHelper.LoadTableBtnsIcon(btns[idx],lan_key,self.uiResLoaderCmptCache,true)
            end
        else
            UIHelper.LoadTableBtnsIcon(btns[idx],lan_key,self.uiResLoaderCmptCache,true)
        end      
    end
    UIHelper.LoadTableBtnsIcon(self.uiElemsBinder.kaiLiZhi,"Inning_btn_operate_open",self.uiResLoaderCmptCache,false)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local operList = self.uiElemsBinder.operList
    for _, actionGo in ipairs(operList) do
        UITools.AddSelfClickHandle(self, actionGo, self.OnClickActionBtn, _)
    end

    for _,btn in ipairs(self.exList) do
        UITools.AddSelfClickHandle(self, btn, self.OnClickEx, _)
    end

    UITools.AddSelfClickHandle(self, uiElemsBinder.retBtn, self.OnClickRetBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.liZhiRetBtn, self.OnClickLiZhiRet)
    UITools.AddSelfClickHandle(self, uiElemsBinder.xiangTingNode, self.OnClickXiangTingTip)

    -- UITools.AddSelfClickHandle(self, uiElemsBinder.tingTipsBtn, self.OnClickTingTipsBtn)
    UITools.AddSelfPointHandle(self, uiElemsBinder.tingTipsBtn, self.OnPointTingTipsBtn)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.zhenTingBtn, self.OnZhenTingBtnClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.seventeenPageLeftBtn, self.OnSeventeenPageLeftBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.seventeenPageRightBtn, self.OnSeventeenPageRightBtnClick)

    Event.AddSelfListener(self, InternalEvt.update_action_list, self.OnUpdateActionList)
    Event.AddSelfListener(self, InternalEvt.update_replay_action_list , self.OnUpdateReplayActionList)
    Event.AddSelfListener(self, InternalEvt.show_oper_cd_time, self.OnShowOperCDTime)
    Event.AddSelfListener(self, InternalEvt.show_hu_cards_tips, self.OnShowHuCardsTips)
    Event.AddSelfListener(self, InternalEvt.show_hand_card_tips_arrow, self.OnShowHandCardTipsArrow)
    Event.AddSelfListener(self, InternalEvt.update_zhenting_state, self.OnUpdateZhenTingState)
    Event.AddSelfListener(self, InternalEvt.update_guo_shui_state, self.OnUpdateGuoShuiState)
    Event.AddSelfListener(self, InternalEvt.on_youyou_dis_card_state, self.OnUpdateDisCardState)

    Event.AddSelfListener(self, InternalEvt.on_deal_end, self.OnDealEnd)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)

    Event.AddSelfListener(self, InternalEvt.update_operate_set, self.OnUpdateOperateSet)
    Event.AddSelfListener(self, InternalEvt.show_ting_tips_after_out_card, self.OnShowTingTipsAfterOutCard)
    Event.AddSelfListener(self, InternalEvt.update_cartoon_type_in_reconnect, self.OnUpdateCarttonTypeInReconenct)
    Event.AddSelfListener(self, InternalEvt.show_room_end, self.OnRoomEnd)
    Event.AddSelfListener(self, InternalEvt.show_game_end, self.OnGameEnd)
    Event.AddSelfListener(self, InternalEvt.on_room_pause, self.OnRoomPause)
    Event.AddSelfListener(self, InternalEvt.on_after_lizhi_ting_info,self.OnAfterLizhiTingInfo)
    Event.AddSelfListener(self, InternalEvt.on_kai_lizhi_ting_info_update,self.OnKaiLizhiTingInfoUpdate)
    

    Event.AddSelfListener(self, InternalEvt.on_out_card, self.OnOutCard)
    Event.AddSelfListener(self, InternalEvt.action_lizhi_brc, self.OnLiZhiBrc)
    Event.AddSelfListener(self, InternalEvt.on_xuan_gao_ting_state, self.OnLiZhiBrc)
    Event.AddSelfListener(self, InternalEvt.on_update_user_show, self.OnUpdateUserShow)
    Event.AddSelfListener(self, InternalEvt.on_update_auto_switch, self.OnUpdateAutoSwitch)

    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_TILE_WG, self.OnChangeTileWG)
    Event.AddSelfListener(self, InternalEvt.update_ting_info, self.OnUpdateTingInfo)
    Event.AddSelfListener(self, InternalEvt.on_update_tingpai_display_set, self.OnUpdateTingPaiDisplaySet)
    Event.AddSelfListener(self, InternalEvt.on_update_ak2p_guess_mahjong, self.OnUpdateAK2PGuessMahjong)

    Event.AddSelfListener(self,InternalEvt.update_ting_or_notting_display,self.OnUpdateTingOrNotTingDisplay)
    Event.AddSelfListener(self,InternalEvt.on_update_wuyi_display_set,self.OnUpdateWuYiDisplaySet)
    Event.AddSelfListener(self,InternalEvt.update_seventeen_hand_cards_page_btn, self.UpdateSeventeenHandCardsPageBtn)
    Event.AddSelfListener(self,InternalEvt.on_update_recommend_out_cards, self.OnUpdateRecommendOutCards)
    Event.AddSelfListener(self,InternalEvt.on_update_xiang_ting_num, self.OnUpdateXiangTingNum)
    Event.AddSelfListener(self,InternalEvt.on_update_xiang_ting_tip_set, self.OnUpdateXiangTingTipSet)
    Event.AddSelfListener(self,InternalEvt.on_update_select_card, self.OnUpdateSelectCard)
    Event.AddSelfListener(self,InternalEvt.baopai_anim_done, self.OnBaoPaiAnimDone)
    Event.AddSelfListener(self,InternalEvt.on_show_hidden_war_player_ting, self.OnShowHiddenWarPlayerTing)
    Event.AddSelfListener(self,NetEvt.NET_CMD_LOGIN_BACK, self.OnInnerEvtLoginBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_replay = nil
    self.is_first_xun_in = false
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.inputTimerTable ~= nil then
        self.inputTimerTable:Clear()
        self.inputTimerTable = nil
    end
    self.tingDetailCmp:Destroy()
end

function M:HideOperBtns()
    self.uiElemsBinder.operBtnList:SetActive(false)
    for _, actionGo in ipairs(self.operList) do
        actionGo:SetActive(false)
    end
    for _,go in pairs(self.exList or {}) do
        go:SetActive(false)
    end
    Event.Brocast(InternalEvt.show_maybe_wu_yi_tips, false)
end

function M:GetLookPlayer( ... )
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local look_player = gameNormal:GetLookPlayer()
    return look_player
end

function M:OnClickActionBtn(go, idx)
    if self.is_replay then
        return
    end

    CommonHelper.GameFlowLog("table_operbtns_click",idx);
    local look_player = self:GetLookPlayer()
    if idx == action_type_to_idx[EMjActionType.ActionLiZhi] then--立直后 播放立直特效
        if look_player ~= nil then
            look_player:RemoveCanLizhiEffect()
            look_player:PlayCallLizhiEffect()
        end
    else
        look_player:RemoveCanLizhiEffect()
    end

    if idx == action_type_to_idx[EMjActionType.ActionCheck] then
        local has_qi_qiang = false
        for k,v in pairs(self.actions or {}) do
            if v.action == EMjActionType.ActionQiangHuaHu then
                has_qi_qiang = true
                break
            end
        end
        self:OnUpdateActionList(nil, false)
        Event.Brocast(InternalEvt.on_click_oper, EMjActionType.ActionCheck,nil,false,has_qi_qiang)
        return
    end

    if idx == action_type_to_idx[EMjActionType.ActionPass] then
        self:OnUpdateActionList(nil, false)
        Event.Brocast(InternalEvt.on_click_oper, EMjActionType.ActionPass,nil,false,false)
        return
    end

    local actionInfo
    for _, info in ipairs(self.actions) do
        local actionIdx = action_type_to_idx[info.action]
        if actionIdx == idx then
            actionInfo = info
            break
        end
    end

    --判断是否是血流玩法，天和
    local options = self.enter_room_data.options
    if options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        if actionInfo.action == EMjActionType.ActionZiMo and actionInfo.is_tian_he then
            --手动选一张和牌
            local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
            local gameNormal = proceNormalRoom:GetGame()
            local camera3D = gameNormal.lockCamera
            local lookPlayer = self:GetLookPlayer()
            local card_list = lookPlayer:SetAndGetBleedTianHeCardList()
            self:OnShowHandCardTipsArrow(true,camera3D,card_list)
            self:HideOperBtns()
            Event.Brocast(InternalEvt.on_bleed_select_zimo_card,true)
            return
        end
    end 

    if options.game_play == EnumDefine.GamePlayType.Purgatory and actionInfo
        and actionInfo.action == EMjActionType.ActionZiMo and actionInfo.is_tian_he then
        look_player:RefreshPurgatoryCards()
        local candidates = {}
        for _, card in ipairs(look_player.privateList) do
            if not card:IsDisable() then
                table.insert(candidates, card)
            end
        end
        if #candidates > 0 then
            self:HideOperBtns()
            self.selectingPurgatoryZiMo = true
            self.uiElemsBinder.purgatorySelectZiMoNode:SetActive(true)
            local game = GameModules.ProceMgr:GetCurrProce():GetGame()
            self:OnShowHandCardTipsArrow(true, game:GetLockCamera(), candidates)
            Event.Brocast(InternalEvt.on_purgatory_select_zimo_card, candidates)
        end
        return
    end

    if actionInfo == nil then
        logError("OnClickActionBtn actionInfo is nil idx:%s", idx)
    end
    self.last_select_action_info = actionInfo
    self:ShowSelectActionTips(actionInfo)
end

function M:EndPurgatoryZiMoSelection()
    if self.selectingPurgatoryZiMo then
        self.selectingPurgatoryZiMo = false
        self.uiElemsBinder.purgatorySelectZiMoNode:SetActive(false)
        self:OnShowHandCardTipsArrow(false)
        Event.Brocast(InternalEvt.on_purgatory_select_zimo_card, nil)
    end
end

function M:OnClickEx(go,idx)
    if self.is_replay then
        return
    end
    for k,go in pairs(self.exList or {}) do
        go:SetActive(false)
    end
    Event.Brocast(InternalEvt.on_click_ex,idx)
end

function M:OnClickRetBtn(go)
    self.uiElemsBinder.tipsBgNormal.gameObject:SetActive(false)
    if self.actions ~= nil then
        self:OnUpdateActionList(self.actions, true)
    end
end

function M:OnClickLiZhiRet(go)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tipsTingRoot.gameObject:SetActive(false)
    uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
    uiElemsBinder.liZhiRetBtn:SetActive(false)
    if self.actions ~= nil then
        self:OnUpdateActionList(self.actions, true,self.isMyTurn)
    end
    Event.Brocast(InternalEvt.on_click_lizhi_ret)
end


function M:OnUpdateActionList(actions, isShow, isMyTurn)
    self:EndPurgatoryZiMoSelection()
    
    if self.is_replay and not self.is_watching then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    local is_varible = false;
    if isMyTurn == true and GameParam.YourTurnVarible == 1 and not self.is_watching and not self.is_replay then
        CommonHelper.VibrateHaptic(MoreMountains.NiceVibrations.HapticTypes.MediumImpact);
        is_varible = true;
    end
    self:HideOperBtns()
    if not isShow then
        self.actions = nil
        if self.lastActionCard then
            self.lastActionCard:RemoveMingpaiEffect()
            self.lastActionCard = nil
        end
        return
    end

    self:ShowHuCardTips(false)
    uiElemsBinder.operBtnList:SetActive(true)
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()

    --hu, gang, peng, chi , pass
    for _, info in ipairs(actions) do
        local idx = action_type_to_idx[info.action]
        self.operList[idx]:SetActive(true)
        if info.action == EMjActionType.ActionLiZhi then--立直
            local look_player = gameNormal:GetLookPlayer()
            look_player:PlayCanLizhiEffect()
        end
    end

    ---引导是没有跳过按钮的,且如果可以過牌，沒有跳過
    local is_guide = GameModules.ProceMgr:GetCurrProce():GetGame().game_type == EGameType.PlayGuide
    local has_pass = false
    for k,v in pairs(actions or {}) do
        if v.action == EMjActionType.ActionPass then
            has_pass = true
            break
        end
    end

    if #actions > 0 then
        local checkIdx = action_type_to_idx[EMjActionType.ActionCheck]

        local options = self.enter_room_data.options
        local isShowCheck = true
        if is_guide or has_pass  then
            isShowCheck = false
        elseif options.game_mode == EnumDefine.GameModeType.Seventeen then
            -- 十七步的立直是不能取消的
            for k,v in pairs(actions or {}) do
                if v.action == EMjActionType.ActionLiZhi then
                    isShowCheck = false
                    break
                end
            end
        elseif options.game_mode == EnumDefine.GameModeType.YouYou then
            --悠悠麻将
            if #actions == 1 and actions[1].action == EMjActionType.ActionPullYou then
                local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
                local is_auto_pullyou = normalGameModel:GetAutoPullYou()
                if is_auto_pullyou then
                    isShowCheck = false
                end
            end
        end
        
        self.operList[checkIdx]:SetActive(isShowCheck)
        self.actions = actions
        self.isMyTurn = isMyTurn
        local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
        if is_varible == false and GameParam.ChiPengGangVarible == 1 and not self.is_watching and not self.is_replay and operateSet[EMjOperateType.Ming] ~= true then
            CommonHelper.VibrateHaptic(MoreMountains.NiceVibrations.HapticTypes.MediumImpact);
        end
    end 
    self:UpdateOperSet(self.actions)

    --add log
    local uiElemsBinder = self.uiElemsBinder
    local active_go_list = {}
    for k,go in ipairs(uiElemsBinder.operList or {}) do
        active_go_list[k] = go.activeSelf
    end
    --跳过，自摸，立直 激活
    if active_go_list[1] and active_go_list[2] and active_go_list[4] then
        local look_player = self:GetLookPlayer()
        local last_draw_card = look_player.lastDrawCard
        local flag = -1
        if last_draw_card then
            flag = last_draw_card:GetFlag()            
        end
        local log_msg = string.format("lizhi & zimo &skip active and last draw card is %s",flag)
        logError(log_msg)
    end
    
end

--开始快速操作
function M:StartFasterCtrl()

    -- 十七步不支持
    local options = self.enter_room_data.options
    if options.game_mode == EnumDefine.GameModeType.Seventeen then
        return
    end

    if self.inputTimer ~= nil then
        self.inputTimer:Stop()
        self.inputTimer = nil
    end

    local isTouchDown = function()
        if isMobilePlatform then
            if csharp.Input.touchCount > 0 then 
                local touch = csharp.Input.GetTouch(0)
                if touch.phase == csharp.TouchPhase.Began then
                    return true
                else
                    return false
                end
            else
                return false
            end
        else
            --在电脑上
            return Input.GetMouseButtonDown(0)
        end
    end

    local dbClickTime = 0
    local clickPass = function()
        self:OnUpdateActionList(nil, false)
        Event.Brocast(InternalEvt.on_click_oper, EMjActionType.ActionCheck)       
    end

    local moQie = function()
        Event.Brocast(InternalEvt.on_run_qie)       
    end

    --其他界面不打开的情况下
    local otherViewShow = function()
        local set = GameModules.UIMgr:IsViewShow(UIViewDef.GameSet.viewName)
        local person = GameModules.UIMgr:IsViewShow(UIViewDef.PersonalPopup.viewName)

        return set or person     
    end

    --是否 存在 杠 立直 胡牌 可操作
    local hasNextSkipAction = function()

        local action_list = {
            EMjActionType.ActionAnGang,
            EMjActionType.ActionLiZhi,
            EMjActionType.ActionZiMo,
            EMjActionType.ActionPullNorth,
            EMjActionType.ActionEndGame
        }

        for k,v in pairs(action_list) do
            local idx = action_type_to_idx[v]
            local active = self.operList[idx].activeSelf
            if active then
                return true
            end
        end
        return false
    end

    local normalGame = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.inputTimer = self.inputTimerTable:Append(function()
        if self.selectingPurgatoryZiMo then
            return
        end

        local operateSet = normalGame:GetOperateSet()
        if normalGame:GetDoubleClickPassCardType() == 1 then
            if isTouchDown() then
               
                if not Util.IsPointerOverUIObject() then
                    local now = os.time()
                    if now - dbClickTime <= 0.2 and not otherViewShow() then
                        --跳过 or 模切
                        local checkIdx = action_type_to_idx[EMjActionType.ActionCheck]
                        if self.operList[checkIdx].activeSelf then
                            local has_next_step =  hasNextSkipAction()
                            clickPass()
                            if has_next_step and operateSet[EMjOperateType.Qie] == false then
                                moQie()
                            end
                        elseif operateSet[EMjOperateType.Qie] == false then
                            moQie()
                        end
                        dbClickTime = 0
                    else
                        dbClickTime = now
                    end
                else
                    dbClickTime = 0
                end 
            end
        end
        
        --悠悠没有这个操作
        if normalGame:GetRightClickPassCardType() == 1 and isPcPlatform and self.enter_room_data.options.game_play ~= EnumDefine.GamePlayType.YouYou then   
            if csharp.Input.GetMouseButtonDown(1) and not otherViewShow()  then
                local checkIdx = action_type_to_idx[EMjActionType.ActionCheck]
                if self.operList[checkIdx].activeSelf then
                    local has_next_step = hasNextSkipAction() 
                    clickPass()
                    if has_next_step and operateSet[EMjOperateType.Qie] == false then
                        moQie()
                    end
                elseif operateSet[EMjOperateType.Qie] == false then
                    if self.uiElemsBinder.liZhiRetBtn.activeSelf == false then
                        moQie()
                    else
                        self:OnClickLiZhiRet()
                    end
                end
            end
        end
    end,0,-1)
end

--[[
    回看
]]
function M:OnUpdateReplayActionList(actions, isShow)
    self:HideOperBtns()
    if not isShow then
        self.actions = nil
        return
    end

    self.uiElemsBinder.operBtnList:SetActive(true)
    --hu, gang, peng, chi , pass
    for _, info in ipairs(actions) do
        local idx = action_type_to_idx[info.action]
        self.operList[idx]:SetActive(true)
    end
end

function M:OnShowOperCDTime(isShow, oper_fixed_time, oper_var_time)
    if not isShow then
        self:StopCDTime()
        --隐藏了CD 出牌提示也肯定会隐藏
        SoundManager.StopAudioByName(EnumDefine.SoundName.GameOperCountDown)
        
        self.uiElemsBinder.tipsBgNormal.gameObject:SetActive(false)
        return
    end
    self.uiElemsBinder.addCDNode:SetActive(false)
    self.uiElemsBinder.bigCDTxt.gameObject:SetActive(false)
    self:UpdateAddCDTime(oper_fixed_time, oper_var_time)
    
    if self.cdTimer ~= nil then
        self.cdTimer:Stop()
    end
    self.cdTimer = self.timerTable:Append(function()
        if oper_fixed_time > 0 then
            oper_fixed_time = oper_fixed_time - 1
        else
            oper_var_time = oper_var_time - 1
        end
        self:UpdateAddCDTime(oper_fixed_time, oper_var_time)
    end, 1, oper_fixed_time + oper_var_time)
end

function M:UpdateAddCDTime(fixed_time, var_time)

    if fixed_time > 0 and var_time > 0 then
        self.uiElemsBinder.addCDNode:SetActive(true)
        self.uiElemsBinder.cDTxt.text = fixed_time
        self.uiElemsBinder.addCDTxt.text = var_time
        if fixed_time + var_time == 3 then
            SoundManager.Play(EnumDefine.SoundName.GameOperCountDown, SoundType.GameAct)
        end
    else
        local bigCDTxt = self.uiElemsBinder.bigCDTxt
        self.uiElemsBinder.addCDNode:SetActive(false)
        bigCDTxt.gameObject:SetActive(true)
        local cur_time = 0
        if var_time > 0 then
            cur_time = var_time
        else
            cur_time = fixed_time
        end
        bigCDTxt.text = cur_time
        if cur_time <= 3 then
            if cur_time == 3 then
                SoundManager.Play(EnumDefine.SoundName.GameOperCountDown, SoundType.GameAct)
            end
            self.uiElemsBinder.bigCDTween:DORestart(false)
        end
        if cur_time <= 0 then
            self.cdTimer = nil
            --引导才使用
            Event.Brocast(InternalEvt.on_guide_cd_timer_out)
        end
    end
    
end

function M:StopCDTime()
    if self.cdTimer ~= nil then
        self.cdTimer:Stop()
        self.cdTimer = nil
    end

    self.uiElemsBinder.addCDNode:SetActive(false)
    self.uiElemsBinder.bigCDTxt.gameObject:SetActive(false)
end

--[[
    action有多个选择时，展示是否需要选择提示
]]
function M:ShowSelectActionTips(action_info)
    local action = action_info.action
    if GameHelper.IsActionChi(action) then
        local action_tab = {}
        for _, info in ipairs(self.actions) do
            if GameHelper.IsActionChi(info.action) then
                table.insert(action_tab, info)
            end
        end
        if #action_tab <= 1 then
            Event.Brocast(InternalEvt.on_click_oper, action, action_info)
            --self:StopCDTime()
        else
            self:HideOperBtns()
            self:ShowSelectChiPeng(action_tab)
            self.uiElemsBinder.tipsBgNormal.gameObject:SetActive(true)
        end
    elseif GameHelper.IsActionGang(action) then
        local action_tab = {}
        for _, info in ipairs(self.actions) do
            if GameHelper.IsActionGang(info.action) then
                table.insert(action_tab, info)
            end
        end
        if #action_tab <= 1 then
            Event.Brocast(InternalEvt.on_click_oper, action, action_info)
            --self:StopCDTime()
        else
            self:HideOperBtns()
            self:ShowSelectGang(action_tab)
            self.uiElemsBinder.tipsBgNormal.gameObject:SetActive(true)
        end
    elseif action == EMjActionType.ActionPeng then
        local action_tab = {}
        for _, info in ipairs(self.actions) do
            if info.action == EMjActionType.ActionPeng then
                table.insert(action_tab, info)
            end
        end
        if #action_tab <= 1 then
            Event.Brocast(InternalEvt.on_click_oper, action, action_info)
            --self:StopCDTime()
        else
            self:HideOperBtns()
            self:ShowSelectChiPeng(action_tab)
            self.uiElemsBinder.tipsBgNormal.gameObject:SetActive(true)
        end
    elseif action == EMjActionType.ActionLiZhi or action == EMjActionType.ActionKaiLiZhi then
        --显示立直出牌提示
        --显示一个大的返回按钮
        local is_gudie = CommonHelper.IsInGuide()
        self:HideOperBtns()
        self.uiElemsBinder.liZhiRetBtn:SetActive(true and not is_gudie)
        Event.Brocast(InternalEvt.on_lizhi_select_out_card, action_info)

    elseif action == EMjActionType.ActionXuanGaoTing then
        self:HideOperBtns()
        self.uiElemsBinder.liZhiRetBtn:SetActive(true)
        Event.Brocast(InternalEvt.on_xuangao_ting_select_out_card,action_info)
    elseif action == EMjActionType.ActionAKXuanGaoTing then
        self:HideOperBtns()
        self.uiElemsBinder.liZhiRetBtn:SetActive(true)
        Event.Brocast(InternalEvt.on_ak_xuangao_ting_select_out_card,action_info)
    elseif action == EMjActionType.ActionYouYouXuanGaoTing then
        self:HideOperBtns()
        self.uiElemsBinder.liZhiRetBtn:SetActive(true)
        Event.Brocast(InternalEvt.on_youyou_xuangao_ting_select_out_card,action_info)
    else
        Event.Brocast(InternalEvt.on_click_oper, action, action_info)
        --self:StopCDTime()
    end
end

--[[
    在收到听牌信息后，在选择一张牌后提示可以胡的牌
]]
function M:OnShowHuCardsTips(is_show, opt_info, isLiZhi, is_select_lizhi,lizhi_type,need_add_val)
    local uiElemsBinder = self.uiElemsBinder
    self.isLiZhi = isLiZhi
    if not self.is_convenient_tips then
        return
    end

    if not GameParam.TingPaiTipFlag then
        return
    end

    --点击了牌，需要更新下箭头位置
    self:UpdateHandCardTipsArrowPos()
    self:OnUpdateSelectCard()
    self:ShowHuCardTips(is_show, opt_info, is_select_lizhi,lizhi_type,nil,need_add_val)
end

function M:IsAllWuYi(opt_info, is_select_lizhi)
    if self.isLiZhi or is_select_lizhi then
        return false
    end

    local options = self.enter_room_data.options
    local fang_fu_type = options.fang_fu_type
    local new_set_type = self:GetDirectiveFangType()
    if options.game_mode == EnumDefine.GameModeType.DirectiveWar and new_set_type then
        fang_fu_type = new_set_type
    end

    for _, tingInfo in ipairs(opt_info.ting_list) do
        local isYouYi = false
        if options and ( fang_fu_type == nil or fang_fu_type == EMFanFuType.WuFanFu or fang_fu_type == EMFanFuType.OneFangFu) then
            isYouYi = not tingInfo.is_wu_yi
        end
        if isYouYi then
            return false
        end
    end

    return true
end

function M:ShowHuCardTips(is_show, opt_info, is_select_lizhi,lizhi_type,other_player,need_add_val)

    if not self.is_convenient_tips then
        return
    end

    if not GameParam.TingPaiTipFlag then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    if not is_show then
        uiElemsBinder.tipsTingRoot.gameObject:SetActive(false)
        uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
        self.tingDetailCmp:SetActive(false)
        return
    end
    local has_zhen_ting = false
    local is_show = true and (not self.isQingYiSe)
    if not other_player then
        self.select_ting_info = opt_info
    end

    local huNum = #opt_info.ting_list
    local in_big_layout = false  --是否在大的布局里面展示
    local options = self.enter_room_data.options
    if options.game_mode == EnumDefine.GameModeType.TaiWan then
        uiElemsBinder.tipsTingRoot.gameObject:SetActive(is_show)
        uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
        for _, tingInfo in ipairs(opt_info.ting_list) do
            local card = self:GetTingCard(_)
            local elemsBinder = CommonHelper.GetUIElemBinder(card.gameObject)
            self:ShowCardFlag(card.gameObject, tingInfo.ting_card)
            elemsBinder.zhenTing:SetActive(tingInfo.is_guo_shui)
            elemsBinder.cardNumTxt.text = tingInfo.left_num .. i18NStr.GAME_COMMON_ZHANG
            elemsBinder.zhenTingTxt.text = i18NStr.TAI_MAHJONG_GAMING_GUOSHUI
            UITools.RemoveSelfClickHandle(self, card.gameObject)
            UITools.AddSelfClickHandle(self, card.gameObject, self.OnClickSelecTingCard, _)
        end
    else
        if huNum > 13 then
            in_big_layout = true
            uiElemsBinder.tipsTingRoot.gameObject:SetActive(false)
            uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(is_show)
        else
            uiElemsBinder.tipsTingRoot.gameObject:SetActive(is_show)
            uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
        end

        local show_ting_list = TableUtil.CloneTable(opt_info.ting_list)
        --血流玩法或者隐牌战才会进行这种处理
        if options.game_play == EnumDefine.GamePlayType.BleedMahjong or options.game_play == EnumDefine.GamePlayType.HiddenWar then
            if huNum >= 34 then
                --全部有役？
                local is_all_yi = true
                local is_all_wu_yi = true
                local is_all_zhen = true

                for k,tingInfo in ipairs(show_ting_list or {}) do
                   if tingInfo.is_wu_yi then
                       is_all_yi = false
                   end
                   if not tingInfo.is_wu_yi then
                       is_all_wu_yi = false
                   end
                   if not tingInfo.is_zhen_ting then
                      is_all_zhen = false
                   end
                end

                if is_all_yi then
                    --都有役
                    uiElemsBinder.tipsTingRoot.gameObject:SetActive(is_show)
                    uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
                    in_big_layout = false
                    huNum = 1
                    show_ting_list = {{ting_card = GameHelper.GetUni(),is_wu_yi = false,is_any = true,is_zhen_ting = is_all_zhen}}

                elseif is_all_wu_yi then
                    --都无役
                    in_big_layout = false
                    uiElemsBinder.tipsTingRoot.gameObject:SetActive(is_show)
                    uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
                    huNum = 1
                    show_ting_list = {{ting_card = GameHelper.GetUni(),is_wu_yi = true,is_any = true,is_zhen_ting = is_all_zhen}}

                elseif is_all_zhen and (is_all_yi or is_all_wu_yi) then
                    --都振听
                    uiElemsBinder.tipsTingRoot.gameObject:SetActive(is_show)
                    uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
                    in_big_layout = false
                    huNum = 1
                    show_ting_list = {{ting_card = GameHelper.GetUni(),is_wu_yi = is_all_wu_yi,is_any = true,is_zhen_ting = is_all_zhen}}
                else
                    uiElemsBinder.tipsTingRoot.gameObject:SetActive(false)
                    uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(is_show)
                    in_big_layout = true
                end
            end
        end

        if GameParam.TingPaiFanTip and self:HasTingFanAndYiEeffect() then
            if in_big_layout then
                local offsetMax = uiElemsBinder.tingbgRtfBig.offsetMax
                offsetMax.y = 13
                uiElemsBinder.tingbgRtfBig.offsetMax = offsetMax
            else
                local offsetMax = uiElemsBinder.tingbgRtf.offsetMax
                offsetMax.y = 22
                uiElemsBinder.tingbgRtf.offsetMax = offsetMax
            end
        else
            if in_big_layout then 
                local offsetMax = uiElemsBinder.tingbgRtfBig.offsetMax
                offsetMax.y = 15
                uiElemsBinder.tingbgRtfBig.offsetMax = offsetMax
            else
                local offsetMax = uiElemsBinder.tingbgRtf.offsetMax
                offsetMax.y = -7
                uiElemsBinder.tingbgRtf.offsetMax = offsetMax
            end
        end

        for _, tingInfo in ipairs(show_ting_list) do
            local card = self:GetTingCard(_,in_big_layout)
            local elemsBinder = CommonHelper.GetUIElemBinder(card.gameObject)
            self:ShowCardFlag(card.gameObject, tingInfo.ting_card)
           
            local fang_fu_type = options.fang_fu_type
            local new_set_type = self:GetDirectiveFangType()
            if options.game_mode == EnumDefine.GameModeType.DirectiveWar and new_set_type then
                fang_fu_type = new_set_type
            end
            --三人番缚处理
            if options and ( fang_fu_type == nil or fang_fu_type == EMFanFuType.WuFanFu or fang_fu_type == EMFanFuType.OneFangFu) then
                elemsBinder.wuYiTxt.text = i18NStr.GAME_COMMON_WUYI
                elemsBinder.wuYi:SetActive(tingInfo.is_wu_yi and not self.isLiZhi and not is_select_lizhi)
            elseif fang_fu_type == EMFanFuType.MenQingFu then
                --门清缚
                --选择立直 ，肯定有役
                if is_select_lizhi or self.isLiZhi then
                    elemsBinder.wuYi:SetActive(false)
                else
                    elemsBinder.wuYi:SetActive(tingInfo.is_wu_yi)
                    elemsBinder.wuYiTxt.text = i18NStr.GAME_COMMON_FANFU
                end
            else
                local broken_fan = 2
                if fang_fu_type == EMFanFuType.SiFangfu then
                    broken_fan = 4
                elseif fang_fu_type == EMFanFuType.ManGuanFu then
                    broken_fan = 5
                elseif fang_fu_type == EMFanFuType.ThreeFangFu then
                    broken_fan = 3
                end
    
                local all_fan = 0
                if not FunctionUtil.IsLuaNil(tingInfo.fang_info) then
                    for fan_type,fang_num in pairs( tingInfo.fang_info or {} ) do
                        all_fan = all_fan + fang_num
                    end
                end
                
                if self.isLiZhi or tingInfo.is_wu_yi == false  then
                    --走服务器逻辑
                    elemsBinder.wuYi:SetActive(tingInfo.is_wu_yi)
                    elemsBinder.wuYiTxt.text = i18NStr.GAME_COMMON_FANFU
                else
                    --有番缚
                    if all_fan < broken_fan then
                        --本地加番
                        local add_effect = self.is_first_xun_in and 1 or 0
                        if is_select_lizhi and lizhi_type == EMjActionType.ActionKaiLiZhi then
                            all_fan = all_fan + 2 + add_effect 
                        elseif is_select_lizhi then
                            all_fan = all_fan + 1 + add_effect 
                        end
    
                        if all_fan < broken_fan then
                            elemsBinder.wuYiTxt.text = i18NStr.GAME_COMMON_FANFU
                            elemsBinder.wuYi:SetActive(true and tingInfo.is_wu_yi) 
                        else
                            elemsBinder.wuYi:SetActive(false)
                        end
                    else
                        elemsBinder.wuYi:SetActive(false)
                    end
                end
            end

            elemsBinder.zhenTing:SetActive(tingInfo.is_zhen_ting)

            if tingInfo.is_zhen_ting then
                has_zhen_ting = true
            end

            if tingInfo.is_any then
                elemsBinder.cardNumTxt.text = i18NStr.Fury_Waves_tenpai_all
            else
                elemsBinder.cardNumTxt.text = tingInfo.left_num .. i18NStr.GAME_COMMON_ZHANG
            end

            if GameParam.TingPaiFanTip and self:HasTingFanAndYiEeffect() then
                local offset = 0
                if need_add_val  then
                   offset = need_add_val
                end


                elemsBinder.fanNum.gameObject:SetActive(true)
                if tingInfo.min_fan_num and (tingInfo.min_fan_num + offset) >= GameParam.YiManNum then
                    elemsBinder.fanNum.text = i18NStr.ai_study_mahjong_learning_mahjong_yakuman
                    elemsBinder.fanNum.color = GoldColor
                elseif tingInfo.min_fan_num and (tingInfo.min_fan_num + offset) >= 1 then
                    elemsBinder.fanNum.text = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,(tingInfo.min_fan_num + offset))
                    elemsBinder.fanNum.color = WhiteColor
                else
                    elemsBinder.fanNum.text = ""
                end
            else
                elemsBinder.fanNum.gameObject:SetActive(false)
            end

            elemsBinder.zhenTingTxt.text = i18NStr.GAME_COMMON_ZHENTING
            UITools.RemoveSelfClickHandle(self, card.gameObject)
            UITools.AddSelfClickHandle(self, card.gameObject, self.OnClickSelecTingCard, _)
        end
    end

    self:HideLeftTingCard(huNum,in_big_layout)

    if self:IsCanShowWuYiZhenTingTips() and self:IsAllWuYi(opt_info, is_select_lizhi) then
        local lookPlayer = self:GetLookPlayer()
        local isMenQing = lookPlayer and lookPlayer:IsMenQing()
        local maybeYis
        if isMenQing then
            maybeYis = {1, 3, 4, 5, 6}
        else
            maybeYis = {3, 4, 5, 6}
        end
        self:UpdateTingYiTips(true, {}, maybeYis)
    else
        self:UpdateTingYiTips(false)
        --听牌役设置
        if GameParam.TingPaiYiTip and self:HasTingFanAndYiEeffect() then
            self.tingDetailCmp:SetActive(is_show)
            self.tingDetailCmp:SetData(opt_info.ting_list,has_zhen_ting)
            if GameParam.TingPaiFanTip then
                self.tingDetailCmp:SetPosY(164)
            else
                self.tingDetailCmp:SetPosY(132)
            end
        else
            self.tingDetailCmp:SetActive(false)
        end
    end
end

function M:UpdateTingYiTips(isShow, certainYis, maybeYis)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tingYiTips:SetActive(isShow)

    if not isShow then
        return
    end

    uiElemsBinder.certainYiText.text = self:YiListToString(certainYis)
    uiElemsBinder.maybeYiText.text = self:YiListToString(maybeYis)
end

function M:YiListToString(yiList)
    local str = ""

    local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
    local separator = isEnglish and ", " or "、"

    if #yiList <= 0 then
        str = i18NStr.retention_noyaku_no
    else
        for i, v in ipairs(yiList) do
            local yiName = i18NStr["GAME_FANG_NAME_" .. v]
            if i == 1 then
                str = yiName
            else
                str = str .. separator .. yiName
            end
        end
    end
    return str
end

function M:GetDirectiveFangType()
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local game_start_data = normalGameModel:GetGameStartData()

    if game_start_data then
        local command_game_data = GameHelper.GetCommandGameInfo(game_start_data)
        if command_game_data then
            return command_game_data.fang_fu_type
        end
    end
    return nil
end


function M:GetTingCard(num,inbig)

    local uiElemsBinder = self.uiElemsBinder
    local tipCards = uiElemsBinder.tipTingCards
    if inbig then
        tipCards = uiElemsBinder.tipsTingCardsBig
    end
    local card = self.uiElemsBinder.tingCard
    local childCount = tipCards.childCount
    if childCount > num then
        local go = tipCards:GetChild(num)
        go.gameObject:SetActive(true)
        return go
    else
        return FunctionUtil.newObject(card, tipCards)
    end
end

function M:HideLeftTingCard(activeNum,inbig)
    local tipCards = self.uiElemsBinder.tipTingCards
    if inbig then
        tipCards = self.uiElemsBinder.tipsTingCardsBig
    end
    local childCount = tipCards.childCount
    if childCount > (activeNum + 1) then
        for i = activeNum + 1, (childCount - 1) do
            local go = tipCards:GetChild(i)
            go.gameObject:SetActive(false)
        end
    end
end

function M:GetCardPair(num)
    local tipCards = self.uiElemsBinder.tipCards
    local cardPair = self.uiElemsBinder.cardPair
    local childCount = tipCards.childCount
    
    if childCount >= num then
        local go = tipCards:GetChild(num - 1)
        go.gameObject:SetActive(true)
        return go
    else
        return FunctionUtil.newObject(cardPair, tipCards)
    end
end

--[[
    隐藏除了活跃的意外的cardpair
    activeNum：当前使用中的数量
]]
function M:HideLeftCardPair(activeNum)
    local tipCards = self.uiElemsBinder.tipCards
    local childCount = tipCards.childCount
    if childCount > activeNum then
        for i = activeNum + 1, childCount do
            local go = tipCards:GetChild(i - 1)
            go.gameObject:SetActive(false)
        end
    end
end

function M:GetArrow(num)
    local root = self.uiElemsBinder.arrowsRoot
    local arrowGo = self.uiElemsBinder.arrowGo
    local childCount = root.childCount
    if childCount >= num then
        local go = root:GetChild(num - 1)
        go.gameObject:SetActive(true)
        return go
    else
        return FunctionUtil.newObject(arrowGo, root)
    end
end

function M:HideLeftArrow(activeNum)
    local root = self.uiElemsBinder.arrowsRoot
    local childCount = root.childCount
    if childCount > activeNum then
        for i = activeNum + 1, childCount do
            local go = root:GetChild(i - 1)
            go.gameObject:SetActive(false)
        end
    end
end

function M:ShowCardFlag(cardGo, flag)
    UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
end

function M:ShowCardBack(cardGo)
    UIHelper.ShowCardBack(cardGo, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
end

--[[
    一些UI常量的定义
]]
local cardWidth = 78
local cardHeigh = 117
local cardSpace = 2
local pairSpace = 30

function M:ShowSelectChiPeng(action_tab)
    local tipCards = self.uiElemsBinder.tipCards
    local cardPair = self.uiElemsBinder.cardPair
    local actionLen = #action_tab
    local pairWith = cardWidth * 2 + cardSpace * 2

    for _, info in ipairs(action_tab) do
        local cardPair = self:GetCardPair(_)
        local elemsBinder = CommonHelper.GetUIElemBinder(cardPair.gameObject)
        local startX = -(cardWidth + cardSpace) / 2
        for __, card in ipairs(elemsBinder.cards) do
            card.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
            if __ <= 2 then
                card:SetActive(true)
                self:ShowCardFlag(card, info.group_cards[__])
                card.transform.anchoredPosition = cache_vec3:Set(startX, 0, 0)
                startX = startX + cardWidth + cardSpace
            else
                card:SetActive(false)
            end
        end
        UITools.RemoveSelfClickHandle(self, cardPair.gameObject)
        UITools.AddSelfClickHandle(self, cardPair.gameObject, self.OnClickSelectCard, info)
        cardPair.gameObject.transform.sizeDelta = cache_vec2:Set(pairWith, cardHeigh)
    end

    self.uiElemsBinder.tipsBgNormal.sizeDelta = cache_vec2:Set(pairWith * actionLen + pairSpace * actionLen + 120, 220)

    self:HideLeftCardPair(actionLen)
end

function M:ShowSelectGang(action_tab)
    local tipCards = self.uiElemsBinder.tipCards
    local cardPair = self.uiElemsBinder.cardPair
    local actionLen = #action_tab
    local totalWidth = 0
    local extraAddHeight = 0
    local enter_room_data = self.enter_room_data

    
    if enter_room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
        for _,info in  ipairs(action_tab) do
            local cardPair = self:GetCardPair(_)
            local elemsBinder = CommonHelper.GetUIElemBinder(cardPair.gameObject)
            local action = info.action
            local cards = elemsBinder.cards
            local one_card = cards[4]
            for idx,go in pairs(cards or {}) do
                if idx ~= 4 then
                    go:SetActive(false)
                end
            end
            one_card:SetActive(true)
            one_card.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
            one_card.transform.localPosition = cache_vec3:Set(-10,0,0)
            self:ShowCardFlag(one_card, info.group_cards[1])
            totalWidth = totalWidth + cardWidth * 2
            UITools.RemoveSelfClickHandle(self, cardPair.gameObject)
            UITools.AddSelfClickHandle(self, cardPair.gameObject, self.OnClickSelectCard, info)
        end
    else

        for _, info in ipairs(action_tab) do
            local cardPair = self:GetCardPair(_)
            local elemsBinder = CommonHelper.GetUIElemBinder(cardPair.gameObject)
            local action = info.action
            local cards = elemsBinder.cards
            for __, card in ipairs(cards) do
                card:SetActive(true)
                card.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
                if action == EMjActionType.ActionAnGang then
                    local group_cards = {info.card}
                    for i, flag in ipairs(info.group_cards) do
                        table.insert(group_cards, flag)
                    end
                    GameHelper.SortAnGangFlags(group_cards)
                    if __ == 1 or __ == 4 then
                        self:ShowCardBack(card)
                    else
                        self:ShowCardFlag(card, group_cards[__])
                    end
                elseif action == EMjActionType.ActionBuGang then
                    --补杠
                    if __ == 4 then
                        self:ShowCardFlag(card, info.card)
                        card.transform.localEulerAngles = cache_vec3:Set(0, 0, -90)
                    else
                        self:ShowCardFlag(card, info.group_cards[__])
                    end
                    if __ == info.gangCardIdx then
                        card.transform.localEulerAngles = cache_vec3:Set(0, 0, -90)
                    end
                else
                    --明杠
                    if __ == info.gangCardIdx then
                        card.transform.localEulerAngles = cache_vec3:Set(0, 0, -90)
                        self:ShowCardFlag(card, info.card)
                    else
                        if __ > info.gangCardIdx  then
                            self:ShowCardFlag(card, info.group_cards[__ - 1])
                        else
                            self:ShowCardFlag(card, info.group_cards[__])
                        end
                    end
                end
            end
    
            if action == EMjActionType.ActionAnGang then
                local pairWidth =  (cardWidth + cardSpace) * 4
                cards[1].transform.anchoredPosition = cache_vec3:Set(-120, 0, 0)
                cards[2].transform.anchoredPosition = cache_vec3:Set(-40, 0, 0)
                cards[3].transform.anchoredPosition = cache_vec3:Set(40, 0, 0)
                cards[4].transform.anchoredPosition = cache_vec3:Set(120, 0, 0)
                cardPair.gameObject.transform.sizeDelta = cache_vec2:Set(pairWidth, cardHeigh)
                totalWidth = totalWidth + pairWidth
            elseif action == EMjActionType.ActionBuGang then
                local pairWidth = cardWidth * 2 + cardSpace * 3 + cardHeigh
                local startX = -pairWidth / 2
                if info.gangCardIdx == 1 then
                    cards[1].transform.anchoredPosition = cache_vec3:Set(-80, -18, 0)
                    cards[2].transform.anchoredPosition = cache_vec3:Set(18, 0, 0)
                    cards[3].transform.anchoredPosition = cache_vec3:Set(98, 0, 0)
                    cards[4].transform.anchoredPosition = cache_vec3:Set(-80, 62, 0)
                elseif info.gangCardIdx == 2 then
                    cards[1].transform.anchoredPosition = cache_vec3:Set(-98, 0, 0)
                    cards[2].transform.anchoredPosition = cache_vec3:Set(0, -18, 0)
                    cards[3].transform.anchoredPosition = cache_vec3:Set(98, 0, 0)
                    cards[4].transform.anchoredPosition = cache_vec3:Set(0, 62, 0)
                else
                    cards[1].transform.anchoredPosition = cache_vec3:Set(-98, 0, 0)
                    cards[2].transform.anchoredPosition = cache_vec3:Set(-19, 0, 0)
                    cards[3].transform.anchoredPosition = cache_vec3:Set(80, -18, 0)
                    cards[4].transform.anchoredPosition = cache_vec3:Set(80, 62, 0)
                end
                
                cardPair.gameObject.transform.sizeDelta = cache_vec2:Set(pairWidth, cardHeigh)
                cards[4].transform.localEulerAngles = cache_vec3:Set(0, 0, -90)
                totalWidth = totalWidth + pairWidth
                extraAddHeight = 20
            else
                --明杠
                local pairWidth =  (cardWidth + cardSpace) * 4 + (cardWidth + cardSpace) / 2
                local startX = -pairWidth / 2 + (cardWidth + cardSpace) / 2
                for i = 1, 4 do
                    local x = (i - 1) * (cardWidth + cardSpace)
                    if i == info.gangCardIdx then
                        x = x + (cardWidth + cardSpace) / 4
                    elseif i > info.gangCardIdx then
                        x = x + (cardWidth + cardSpace) / 2
                    end
                    cards[i].transform.anchoredPosition = cache_vec3:Set(startX + x, 0, 0)
                end
                
                cardPair.gameObject.transform.sizeDelta = cache_vec2:Set(pairWidth, cardHeigh)
                totalWidth = totalWidth + pairWidth
            end
            
            UITools.RemoveSelfClickHandle(self, cardPair.gameObject)
            UITools.AddSelfClickHandle(self, cardPair.gameObject, self.OnClickSelectCard, info)
        end
    end
    self.uiElemsBinder.tipsBgNormal.sizeDelta = cache_vec2:Set(totalWidth + pairSpace * actionLen + 120, 220 + extraAddHeight)
    self:HideLeftCardPair(actionLen)
end

function M:OnClickSelectCard(go, info)
    if info.group_cards ~= nil then
        log("OnClickSelectCard, card:%s, %s", info.card, TableUtil.ToString(info.group_cards))
    else
        log("OnClickSelectCard, card:%s", info.card)
    end
    self:StopCDTime()
    self.uiElemsBinder.tipsBgNormal.gameObject:SetActive(false)
    --info.action
    --GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(info.action, info.card, handIdxs, src_chair_id, info.group_cards)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(info.action, info.card, info.idxs, info.group_cards)
end

function M:OnClickSelecTingCard(go, idx)
    local flag = self.select_ting_info.hu_cards[idx]
    log("OnClickSelecTingCard %s", flag)
end

function M:UpdateHandCardTipsArrowPos()
    if self.card_list == nil then
        logWarn("UpdateHandCardTipsArrowPos self.card_list is nil")
        return
    end
    local options = self.enter_room_data.options
    local uiCamera = GameModules.UIMgr:GetCamera()
    for _, card in ipairs(self.card_list) do
        local screenPos = self.camera3D:WorldToScreenPoint(card:GetWorldPos())
        local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
        local arrowGo = self:GetArrow(_)
        local arrowTrans = arrowGo.transform
        arrowTrans.position = worldPos
        local localPos = arrowTrans.anchoredPosition
        if options.game_play == EnumDefine.GamePlayType.YouYou then
            if card.isUp then
                localPos.y = localPos.y + 190
            else
                localPos.y = localPos.y + 120
            end
        else
            if card.isUp then
                localPos.y = 250
            else
                localPos.y = 190
            end
        end
    
        arrowTrans.anchoredPosition = localPos
    end
end

function M:OnShowHandCardTipsArrow(isShow, camera3D, card_list)

    self.isShowArrow = isShow
    if not isShow then
        ---///
        self.uiElemsBinder.arrowsRoot.gameObject:SetActive(false)
        self.uiElemsBinder.liZhiRetBtn:SetActive(false)
        return
    end
    if not self.is_convenient_tips then
        return
    end

 
    self.card_list = card_list
    self.camera3D = camera3D

    if not GameParam.TingPaiTipFlag then
        return
    end
    local options = self.enter_room_data.options
    self.tingDetailCmp:SetGameMode(options.game_mode)
    self.uiElemsBinder.arrowsRoot.gameObject:SetActive(true and not self.isQingYiSe)
    local uiCamera = GameModules.UIMgr:GetCamera()
    for _, card in ipairs(card_list) do
        local screenPos = camera3D:WorldToScreenPoint(card:GetWorldPos())
        local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
        local arrowGo = self:GetArrow(_)
        local arrowTrans = arrowGo.transform
        arrowTrans.position = worldPos
        local localPos = arrowTrans.localPosition

        if options.game_play == EnumDefine.GamePlayType.YouYou then
            if card.isUp then
                localPos.y = localPos.y + 190
            else
                localPos.y = localPos.y + 120
            end
        else
            if card.isUp then
                localPos.y = 250
            else
                localPos.y = 190
            end
    
        end
        arrowTrans.localPosition = localPos
    end
    
    self:HideLeftArrow(#card_list)
end

function M:UpdateSeventeenHandCardsPageBtn(hideBtn)
    local uiElemsBinder = self.uiElemsBinder

    if hideBtn then
        uiElemsBinder.seventeenPageLeftBtn:SetActive(false)
        uiElemsBinder.seventeenPageRightBtn:SetActive(false)
        return
    end

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lookPlayer = game.gameTable:GetLookPlayer()

    local page = lookPlayer.privateListSeventeenPage
    local privateList = lookPlayer.privateList
    local showMaxCnt = GameParam.MTInitHandCountSeventeenShow
    if page > 1 then
        -- 显示左按钮
        local index = (page - 1) * showMaxCnt + 1
        local worldPos = self:CalcFistCardWorldPos(privateList[index])
        local trans = uiElemsBinder.seventeenPageLeftBtn.transform
        trans.position = worldPos
        local localPos = trans.localPosition
        localPos.x = localPos.x - 160
        trans.localPosition = localPos

        uiElemsBinder.seventeenPageLeftBtn:SetActive(true)
    else
        uiElemsBinder.seventeenPageLeftBtn:SetActive(false)
    end

    if #privateList > page * showMaxCnt then
        -- 显示右按钮
        local index = page * showMaxCnt
        local worldPos = self:CalcFistCardWorldPos(privateList[index])
        local trans = uiElemsBinder.seventeenPageRightBtn.transform
        trans.position = worldPos
        local localPos = trans.localPosition
        localPos.x = localPos.x + 160
        trans.localPosition = localPos

        uiElemsBinder.seventeenPageRightBtn:SetActive(true)
    else
        uiElemsBinder.seventeenPageRightBtn:SetActive(false)
    end
end

function M:OnUpdateRecommendOutCards(flag,cards,in_ting_info)

    for k,go in pairs(self.active_recommend_list or {}) do
        go:SetActive(false)
    end
    self.active_recommend_list = {}
    self.recommend_card_list = {}
    if flag == false then
        return
    end

    if in_ting_info and #in_ting_info > 0 then
        return
    end

    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local camera3D = gameNormal.lockCamera
    local uiCamera = GameModules.UIMgr:GetCamera()
    local options = self.enter_room_data.options
    local lookPlayer = self:GetLookPlayer()

    for k,flag in pairs(cards or {}) do
        local card_list = lookPlayer:GetRealCardList(flag)
        for k,card in pairs(card_list or {}) do
            local pos = card:GetWorldPos()
            local screenPos = camera3D:WorldToScreenPoint(pos)
            local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
            local go = self:GetOrCreateRecommendGo(k)
            go:SetActive(true)
            go.transform.position = worldPos
            local localPos =  go.transform.anchoredPosition
            if options.game_play == EnumDefine.GamePlayType.YouYou then
                if card.isUp then
                    localPos.y = localPos.y + 190
                else
                    localPos.y = localPos.y + 120
                end
            else
                if card.isUp then
                    localPos.y = 270
                else
                    localPos.y = 190
                end
            end
            table.insert(self.recommend_card_list,{card = card,go = go})
            go.transform.anchoredPosition = localPos
            table.insert(self.active_recommend_list,go)
        end
    end
end

function M:OnUpdateXiangTingTipSet()
    self:OnUpdateXiangTingNum(self.cur_xiang_ting_num)
end

function M:OnUpdateSelectCard()
    
    if #self.active_recommend_list <= 0 then
        return
    end
    if #self.recommend_card_list <= 0 then
        return
    end
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local camera3D = gameNormal.lockCamera
    local uiCamera = GameModules.UIMgr:GetCamera()
    for k,item in pairs(self.recommend_card_list or {}) do
        local pos = item.card:GetWorldPos()
        local screenPos = camera3D:WorldToScreenPoint(pos)
        local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
        item.go.transform.position = worldPos
        local localPos =  item.go.transform.anchoredPosition
        if item.card.isUp then
            localPos.y = 270
        else
            localPos.y = 190
        end
        item.go.transform.anchoredPosition = localPos
    end
end

function M:OnBaoPaiAnimDone(done)
    self.bao_anim_done = done
    self:OnUpdateXiangTingNum(self.cur_xiang_ting_num)
end

function M:OnShowHiddenWarPlayerTing(show,pos_idx,chair_id)

    if show == false then
        self:ShowHuCardTips(false)
        return
    end
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local player = game.gameTable:GetPlayer(chair_id)
    if player == nil then
        return
    end

    local kai_lizhi_ting_list = player:GetKaiLizhiTingInfo()
    if kai_lizhi_ting_list == nil then
        return
    end

    ---显示听牌信息
    self:ShowHuCardTips(true, {ting_list = kai_lizhi_ting_list} ,false,nil,true)
end

function M:OnInnerEvtLoginBack()
    self.bao_anim_done = true
end

function M:OnUpdateXiangTingNum(num)

    --是否播放完翻宝牌动画

    local uiElemsBinder = self.uiElemsBinder
    self.cur_xiang_ting_num = num
    if num == nil or num <= 0 then
        --无听
        uiElemsBinder.xiangTingNode:SetActive(false)
        return
    end

    if self.is_watching then
        uiElemsBinder.xiangTingNode:SetActive(false)
        return
    end

    if self.bao_anim_done == false  then
        uiElemsBinder.xiangTingNode:SetActive(false)
        return
    end

    if GameParam.XiangTingTip ~= 1 then  --不开启向听显示
        uiElemsBinder.xiangTingNode:SetActive(false)
        return
    end
    if self.is_watching then
        --观战，忽略自建赛设置
        uiElemsBinder.xiangTingNode:SetActive(true)
        uiElemsBinder.xiangTingNum.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GameXiangTing","xts_shuzi_"..num)
    else
        local options = self.enter_room_data.options
        if not options.is_convenient_tips then
            uiElemsBinder.xiangTingNode:SetActive(false)
            return
        end

        --古役没有向听数显示
        if options.is_open_gu_fang then
            uiElemsBinder.xiangTingNode:SetActive(false)
            return
        end
        uiElemsBinder.xiangTingNode:SetActive(true)
        uiElemsBinder.xiangTingNum.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GameXiangTing","xts_shuzi_"..num)
    end
end

function M:GetOrCreateRecommendGo(idx)
    local uiElemsBinder = self.uiElemsBinder
    local go = self.cache_recommend_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(uiElemsBinder.recommendGo, uiElemsBinder.recommendRoot)
    end
    return go
end

function M:OnResolutionChange()
    local is_match_with, screenRatio = DeviceManager.IsMatchWithWith()
    if  is_match_with then
        local pad_adapter_list = self.uiElemsBinder.pad_adapter_list 
        if pad_adapter_list ~= nil then
            for _, rect_trans in ipairs(pad_adapter_list) do
                local pos = rect_trans.anchoredPosition
                local height = screenRatio.y * 80
                rect_trans.anchoredPosition = cache_vec2:Set(pos.x, pos.y + height)
            end
        end
    end
end

function M:OnSeventeenPageLeftBtnClick()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lookPlayer = game.gameTable:GetLookPlayer()

    lookPlayer:SwitchPrivateListSeventeenPage(lookPlayer.privateListSeventeenPage - 1)
end

function M:OnSeventeenPageRightBtnClick()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lookPlayer = game.gameTable:GetLookPlayer()

    lookPlayer:SwitchPrivateListSeventeenPage(lookPlayer.privateListSeventeenPage + 1)
end

function M:OnClickXiangTingTip(go)
    local pos = go.transform.position
    pos.x = pos.x - 0.1
    pos.y = pos.y + 0.05
    UIHelper.ShowView(UIViewDef.GameXiangTingTip,pos)
    CommonHelper.GameFlowLog("table_shanten_click")
end

function M:OnUpdateZhenTingState(t,firstCard,putDown)

    
    local options = self.enter_room_data.options

    local isZhenTing = t ~= EMjZhenTingType.None
    local isShowZhenTing = isZhenTing and not self.isQingYiSe
    local uiElemsBinder = self.uiElemsBinder


    -- 振听提示段位战生效
    if not isShowZhenTing or options.game_play ~= EnumDefine.GamePlayType.Rank then
        uiElemsBinder.zhenTingTips:SetActive(false)
    else

        local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
        local key = "IsFirstZhenTing_" .. userID
        local isFirstZhenTing = csharp.CryptoPrefs.GetInt(key, 1)

        if isFirstZhenTing == 1 then
            csharp.CryptoPrefs.SetInt(key, 0)
            uiElemsBinder.zhenTingTips:SetActive(true)
        end
    end
    if isZhenTing then
        if not self.calInRunTime then
            --进行一次运算
            if not putDown then
                --手牌没放下的时候才计算
                local worldPos = self:CalcFistCardWorldPos(firstCard)
                self.firstCardWorldPos = worldPos
            end
            self.calInRunTime = true
        end

        uiElemsBinder.zhenTingRoot.position = self.firstCardWorldPos
        local localPos = uiElemsBinder.zhenTingRoot.localPosition
        localPos.x = localPos.x - 98
        uiElemsBinder.zhenTingRoot.localPosition = localPos   

        self.zhenTingTipsType = t
        uiElemsBinder.zhenTingTipsText.text = self:GetZhenTingTipsText()
    else
        self.zhenTingTipsType = nil
    end   
    uiElemsBinder.zhenTingRoot.gameObject:SetActive(isShowZhenTing)
end

function M:GetZhenTingTipsText()
    if self.zhenTingTipsType then
        local options = self.enter_room_data.options
        local config = ZhenTingTipsTextConfig[options.game_mode] or ZhenTingTipsTextConfig[EnumDefine.GameModeType.Normal]
        local key = config[self.zhenTingTipsType]
        return i18NStr[key]
    end
    return nil
end

function M:IsCanShowWuYiZhenTingTips()
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    return guideModel:IsCanShowWuYiZhenTingTips()
end

function M:OnZhenTingBtnClick()
    -- 振听提示段位战生效
    if self.enter_room_data.options.game_play ~= EnumDefine.GamePlayType.Rank then --修改成所有模式生效
        --return
    end

    if self.enter_room_data.options.game_mode == EnumDefine.GameModeType.Bleed then
        return
    end

    local zhenTingTips = self.uiElemsBinder.zhenTingTips

    zhenTingTips:SetActive(not zhenTingTips.activeSelf)
end

function M:OnUpdateGuoShuiState(isGuoShui,firstCard)
    local uiElemsBinder = self.uiElemsBinder
     --台麻，过水
     if isGuoShui then
        uiElemsBinder.guoShuiRoot:SetActive(true)
        --进行一次运算    
        local worldPos = self:CalcFistCardWorldPos(firstCard)
        self.firstCardWorldPos = worldPos
        self.calInRunTime = true      
        uiElemsBinder.guoShuiRoot.transform.position = self.firstCardWorldPos
        local localPos = uiElemsBinder.guoShuiRoot.transform.localPosition
        localPos.x = localPos.x - 98
        uiElemsBinder.guoShuiRoot.transform.localPosition = localPos
    else
        uiElemsBinder.guoShuiRoot:SetActive(false)
    end
end

--悠悠麻将，禁牌
function M:OnUpdateDisCardState(disCardRound,firstCard,chairId)
    local uiElemsBinder = self.uiElemsBinder
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local look_player = gameNormal:GetLookPlayer()
    if chairId == look_player:GetChairID() then
        if disCardRound > 0 then
            uiElemsBinder.disCardRoot:SetActive(true)
            local worldPos = self:CalcFistCardWorldPos(firstCard)
            self.firstCardWorldPos = worldPos
            self.calInRunTime = true      
            uiElemsBinder.disCardRoot.transform.position = self.firstCardWorldPos
            local localPos = uiElemsBinder.disCardRoot.transform.localPosition
            localPos.x = localPos.x - 98
            uiElemsBinder.disCardRoot.transform.localPosition = localPos
        else
            uiElemsBinder.disCardRoot:SetActive(false)
        end
    end
end

--记录下第一张牌的位置，振听显示的时候直接固定位置
function M:OnDealEnd(privateList)
    -- 十七步初始阶段手牌是空的
    if not privateList or #privateList <= 0 then
        return
    end

    local currProceType = GameModules.ProceMgr:GetCurrProceType()
    if EProceStateType.NormalRoom ~= currProceType and currProceType ~= EProceStateType.ReplayRoom and currProceType ~= EProceStateType.GuideGame then
        logError("OnDealEnd not in room? %s", currProceType)
        return
    end
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local firstCard = privateList[1]

    local look_player = gameNormal:GetLookPlayer()
    local worldPos =  nil
    if look_player:GetHasHu() then
        worldPos = self:CalcFistCardWorldPos2(firstCard)
    else
        worldPos = self:CalcFistCardWorldPos(firstCard)
    end
    self.firstCardWorldPos = worldPos
    self.calInRunTime = false
    --断线重连，可能已经立直了或者宣告听了
  
    if not self.is_guide and not self.is_replay and look_player ~= nil and (look_player:GetIsLiZhi() or look_player:GetIsXuanGaoTing()) then
        self:OnLiZhiBrc()
    end
end


function M:CalcFistCardWorldPos(firstCard)

    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local camera3D = gameNormal.lockCamera
    local uiCamera = GameModules.UIMgr:GetCamera()
    local screenPos = camera3D:WorldToScreenPoint(firstCard:GetWorldPos())
    screenPos.z = 3
    local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
    return worldPos
end

--牌桌相机
function M:CalcFistCardWorldPos2(firstCard)
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local camera3D = gameNormal.mainCamera
    local uiCamera = GameModules.UIMgr:GetCamera()
    local screenPos = camera3D:WorldToScreenPoint(firstCard:GetWorldPos())
    screenPos.z = 3
    local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
    return worldPos
end


function M:OnGameStart()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
    self.isShowArrow = false
    self.is_game_end = false
    self.card_list = nil
    self:OnShowOperCDTime(false)
    self:OnUpdateZhenTingState(EMjZhenTingType.None)
    self:OnUpdateGuoShuiState(false)
    self:OnUpdateActionList(nil, false)
    self:ShowYiManTips(false)
    self.yiManTipsType = YiManTipsType.None
    self.uiElemsBinder.tingTipsBtn:SetActive(false)
    self.uiElemsBinder.maybeWuYiTips:SetActive(false)
    self.isLiZhi = false
    self.uiElemsBinder.disCardRoot:SetActive(false)
    self.uiElemsBinder.autoGangNode:SetActive(false)
    self.uiElemsBinder.autoBaBeiNode:SetActive(false)
    self.uiElemsBinder.autoBaYouNode:SetActive(false)
    self.uiElemsBinder.xiangTingNode:SetActive(false)
    self.auto_gang_toggle:SetSelect(false)
    self.auto_babei_toggle:SetSelect(false)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateAutoGang(false)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateAutoBoBei(false)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateAutoPullYou(false)
end


function M:UpdateOperSet(actions)
    if actions == nil then
        return
    end

    --若有鸣牌，尝试播放鸣牌特效
    self.mingpai_eff_id = self.gameModel:GetMyShowIdByItemTypeData(self.enter_room_data,EnumDefine.ItemType.MingpaiEff)
    local mingpaiResName1,mingpaiResName2 = CommonHelper.GetCurMingpaiEffResName(self.mingpai_eff_id)
    if mingpaiResName1 and not self.isMyTurn then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local lastActionPlayer = game.gameTable:GetLastActionPlayer()
        if lastActionPlayer then
            self.lastActionCard = lastActionPlayer:GetLastOutCard()
            self.lastActionCard:PlayMingpaiEffect(mingpaiResName1)
        end
    end

    local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()

    local isMing = operateSet[EMjOperateType.Ming]
    local isTableHosting = gameNormal:IsTableHosting()
    
    --当前是否有鸣牌操作(吃、碰、杠)
    if (isMing or isTableHosting) and #actions > 0 and not self.isMyTurn then
        --除了鸣操作是否还有其他操作
        local hasOtherOper = false
        for _, info in ipairs(actions) do
            if GameHelper.IsActionChi(info.action) or GameHelper.IsActionGang(info.action) or info.action == EMjActionType.ActionPeng then
                local idx = action_type_to_idx[info.action]
                self.operList[idx]:SetActive(false)
            else
                hasOtherOper = true
            end
        end
        if not hasOtherOper or isTableHosting then
            self:OnUpdateActionList(nil, false)
            Event.Brocast(InternalEvt.on_click_oper, EMjActionType.ActionCheck)
            --self:StopCDTime()
            return
        end
    end
    local hasHu = false;
    --自动胡牌
    if operateSet[EMjOperateType.Hu] then
        for _, info in ipairs(actions) do
            if info.action == EMjActionType.ActionChiHu or info.action == EMjActionType.ActionZiMo then
                local action_info = info
                if info.action == EMjActionType.ActionZiMo
                    and self.enter_room_data.options.game_play == EnumDefine.GamePlayType.Purgatory
                    and (info.is_tian_he or not info.card or info.card == 0) then
                    local look_player = gameNormal:GetLookPlayer()
                    look_player:RefreshPurgatoryCards()
                    local hu_card = look_player:GetAutoOutCard()
                    local hu_flag = hu_card and hu_card:GetFlag()
                    if not hu_flag or hu_flag == 0 then
                        hasHu = true
                        break
                    end
                    action_info = {action = info.action, card = hu_flag}
                end
                Event.Brocast(InternalEvt.on_click_oper, info.action, action_info)
                self:StopCDTime()
                --服务器会自动胡， 不需要再发送
                return
            end
        end
    else
        for _, info in ipairs(actions) do
            if info.action == EMjActionType.ActionChiHu or info.action == EMjActionType.ActionZiMo then
                hasHu = true
                break
            end
        end
    end

    --自动杠牌
    if not self.is_guide and #actions > 0 and GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetAutoGang() and hasHu == false then
        local look_player = gameNormal:GetLookPlayer()
        if look_player ~= nil and look_player:GetIsLiZhi() then
            for _, info in ipairs(actions) do
                if GameHelper.IsActionGang(info.action) then
                    Event.Brocast(InternalEvt.on_click_oper, info.action, info, true)
                    self:StopCDTime()
                    return
                end
            end
        end
    end

    --自动拔北
    if not self.is_guide and #actions > 0 and GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetAutoBoBei() and hasHu == false then
        local look_player = gameNormal:GetLookPlayer()
        if look_player ~= nil then
            for _, info in ipairs(actions) do
                if info.action == EMjActionType.ActionPullNorth then
                    Event.Brocast(InternalEvt.on_click_oper, info.action, info, true)
                    self:StopCDTime()
                    return
                end
            end
        end
    end


    --自动拔悠
    if not self.is_guide and #actions > 0 and GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetAutoPullYou() and hasHu == false then
        local look_player = gameNormal:GetLookPlayer()
        if look_player ~= nil then
            for _, info in ipairs(actions) do
                if info.action == EMjActionType.ActionPullYou then
                    Event.Brocast(InternalEvt.on_click_oper, info.action, info, true)
                    self:StopCDTime()
                    return
                end
            end
        end
    end

    if #actions > 0 then
        SoundManager.Play(EnumDefine.SoundName.ActionTips, SoundType.UIBg)
    end
end

function M:OnUpdateOperateSet(t)
    if t == EMjOperateType.Ming or t == EMjOperateType.Hu then
        self:UpdateOperSet(self.actions)
    elseif t == EMjOperateType.Qie then
        self:UpdateAutoBoBei()
    end
end

function M:ShowYiManTips(isShow, _ting_list, cartoon_type)
    
    if self.yiManTimer ~= nil then
        self.yiManTimer:Stop()
        self.yiManTimer = nil
    end
    --这里把所有的left_num = 0的数据剔除掉，再往下计算
    local ting_list = {}
    local copy_list = TableUtil.CloneTable(_ting_list or {})
    for _, info in ipairs(copy_list) do
        if info.left_num > 0 then
           table.insert(ting_list,info)
        end
    end

    

    self.uiElemsBinder.yiManTips:SetActive(isShow and (not self.isQingYiSe))
    if not isShow then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        game.gameTable:PlayYiManEffect(false)
        return
    end

    if ting_list == nil or #ting_list <= 0 then
        self.uiElemsBinder.yiManTips:SetActive(false)
        --重置役满提示
        self.yiManTipsType = YiManTipsType.None
        self:TryShowYiManEffect(ting_list)
        return
    end

    local is_all_yi_man = true
    local has_yi_man = false
    --四暗刻时候就是溢满可能
    local has_si_an_ke = false
    --add8.26 全部是3或者4 则判定为役满
    local is_all_yiman_or_leijiyiman = true
    local is_ting_type = false

    ---加新役满 和役满确定逻辑
    local yiman_probably = false
    local yiman_sure = false
    for _, info in ipairs(ting_list) do
        if not info.is_yi_man or info.left_num <=0 then
            is_all_yi_man = false

        elseif info.is_yi_man and info.left_num > 0 then
            has_yi_man = true
        end

        if not FunctionUtil.IsLuaNil(info.fang_info) then
            local fang_info_num = 0
            local si_an_key_fan = false
            for fan_type, fan_num in pairs(info.fang_info) do
                fang_info_num = fang_info_num + 1
                if tonumber(fan_type) == EMjFangType.fangTypeSiAnKe then
                    si_an_key_fan = true
                end
            end
            if fang_info_num == 1 and si_an_key_fan then
                has_si_an_ke = true
            end
        end

        --add 0:无 1：无役 2：有役 3：役满 4：累积役满 5：役满可能 6:役满(无役】
        if info.ting_type ~= nil and info.left_num > 0 then
            is_ting_type = true
            if info.ting_type ~= 3 and info.ting_type ~= 4 then
                is_all_yiman_or_leijiyiman = false
            end
            if info.ting_type == 5  then
                yiman_probably = true;
            elseif info.ting_type == 3 or info.ting_type == 4 or info.ting_type == 6 then
                yiman_sure = true;
            end
        else
            is_ting_type = false
        end
    end

    yiman_sure = is_all_yi_man and yiman_sure;
    if yiman_probably then
        yiman_sure = false
    end

    is_all_yiman_or_leijiyiman = is_all_yiman_or_leijiyiman and is_ting_type
    
    if has_si_an_ke or yiman_probably then
        is_all_yi_man = false
    end

    if not has_yi_man and not is_all_yiman_or_leijiyiman and not yiman_sure and not yiman_probably then
        self.uiElemsBinder.yiManTips:SetActive(false)
        --重置役满提示
        self.yiManTipsType = YiManTipsType.None
        self:TryShowYiManEffect(ting_list)
        return
    end

    --服务下发的 证明之前已经播放过了
    if cartoon_type ~= nil and cartoon_type ~= 0 then
        self.yiManTipsType = cartoon_type
    end

    local curYiManTipsType = YiManTipsType.Probably
    if is_all_yi_man or is_all_yiman_or_leijiyiman or yiman_sure then
        curYiManTipsType = YiManTipsType.Sure
    end

    if self.yiManTipsType == curYiManTipsType then
        self.uiElemsBinder.yiManTips:SetActive(false)
        self:TryShowYiManEffect(ting_list)
        return
    end
    self.yiManTipsType = curYiManTipsType
    local yiManSprite
    local yiManImgEffSpr
    
    if is_all_yi_man or is_all_yiman_or_leijiyiman or yiman_sure then
        SoundManager.Play(EnumDefine.SoundName.YiManKeNeng, SoundType.UIBg)
        yiManSprite = LocalizationUtil.GetLanSprite("gameroom_text_yimanqueding", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
        yiManImgEffSpr = LocalizationUtil.GetLanSprite("gameroom_text_yimanqueding_ef", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache) 
    else
        SoundManager.Play(EnumDefine.SoundName.YiManKeNeng, SoundType.UIBg)
        yiManSprite = LocalizationUtil.GetLanSprite("gameroom_text_yimanjihui", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
        yiManImgEffSpr = LocalizationUtil.GetLanSprite("gameroom_text_yimanjihui_ef", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache) 
    end

    self.uiElemsBinder.yiManImgEff.sprite = yiManImgEffSpr
    self.uiElemsBinder.yiManImg.sprite = yiManSprite
    self.uiElemsBinder.yiManImg:SetNativeSize()
    self.uiElemsBinder.yiManImgEff:SetNativeSize()
    self.uiElemsBinder.yiManTips:SetActive(false)

    --延迟0.5s播放，避免和出牌重合
    self.timerTable:Append(function()
        self.uiElemsBinder.yiManTips:SetActive(true and (not self.isQingYiSe))
        if not self.is_game_end then
            self:TryShowYiManEffect(ting_list)
        end
    end, GameParam.YiManTipsDelay, 1)
    
    self.yiManTimer = self.timerTable:Append(function()
        self.uiElemsBinder.yiManTips:SetActive(false)
        self.yiManTimer = nil
    end, 3 + GameParam.YiManTipsDelay, 1)

end

function M:TryShowYiManEffect(ting_list)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if self.yiManTipsType == nil or self.yiManTipsType == YiManTipsType.None or ting_list == nil then
        --没有役满了
        game.gameTable:PlayYiManEffect(false)
        return
    end
    game.gameTable:PlayYiManEffect(true)
end

--[[
    cartoon_type断线重连才会有0：无1：役满可能 2：役满确定
]]
function M:OnShowTingTipsAfterOutCard(isShow, ting_info, isLiZhi, cartoon_type)

    if ting_info == nil then
        self:ShowYiManTips(isShow,nil, cartoon_type)
    else
        self:ShowYiManTips(isShow, ting_info.ting_list, cartoon_type)
    end

    self.ting_info = nil
    if isShow then
        self.ting_info = ting_info
    end
    self.isLiZhi = isLiZhi
    self.is_show_hu_card_tips = false
    if self.is_convenient_tips then
        local is_rep = not self.is_watching and self.is_replay
        local open_ting_tip = GameParam.TingPaiTipFlag
        local isShowTingTips = self.ting_info ~= nil and (not is_rep) and (not self.isQingYiSe) and open_ting_tip
        self.uiElemsBinder.tingTipsBtn:SetActive(isShowTingTips)
        self:OnUpdateWuYiDisplaySet()
    end
end

function M:OnAfterLizhiTingInfo(ting_info, chair_id,isLizhi)
    if self.is_replay then
        local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
        local gameNormal = proceNormalRoom:GetGame()
        if gameNormal ~= nil and gameNormal:GetLookChairID() == chair_id then
            self.ting_info = ting_info
            self:OnShowTingTipsAfterOutCard(true, self.ting_info, isLizhi==true, 0)
        end
    else
        self.ting_info = ting_info
        if not ting_info or not ting_info.ting_list or #ting_info.ting_list <= 0 then
            self.ting_info = nil
        end
        self:OnShowTingTipsAfterOutCard(self.ting_info ~= nil, self.ting_info, isLizhi==true, 0)
    end
end

function M:OnKaiLizhiTingInfoUpdate(ting_list)
    self.ting_info = {ting_list = ting_list} 
end

function M:OnUpdateCarttonTypeInReconenct(cartoon_type)
    if cartoon_type ~= nil and cartoon_type ~= 0 then
        self.yiManTipsType = cartoon_type
    end
end

function M:OnClickTingTipsBtn()
    if self.ting_info == nil then
        logError("OnClickTingTipsBtn self.ting_info is nil")
    end
    self.is_show_hu_card_tips = not self.is_show_hu_card_tips
    self:ShowHuCardTips(self.is_show_hu_card_tips, self.ting_info)
    Event.Brocast(InternalEvt.guide_click_ting)
end

function M:OnPointTingTipsBtn(isDown)
    if self.ting_info == nil then
        logError("OnPointTingTipsBtn self.ting_info is nil")
    end
    if isDown then

        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local operCmp = game:GetComponent(EGameCmptType.Oper)
        local is_select_lizhi = operCmp.is_select_lizhi
        self:ShowHuCardTips(true, self.ting_info,is_select_lizhi)
        Event.Brocast(InternalEvt.guide_click_ting)
    else
        self:ShowHuCardTips(false)
    end
end

function M:HideTingTipsBtn()
    self:ShowHuCardTips(false)
    self.uiElemsBinder.tingTipsBtn:SetActive(false)
    self.uiElemsBinder.maybeWuYiTips:SetActive(false)
end

function M:OnAutoGangToggle(is_select)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateAutoGang(is_select)
end

function M:OnAutoBaBeiToggle(is_select)
    local options = self.enter_room_data.options
    if options.game_mode ~= EnumDefine.GameModeType.Seventeen and options.player_count == 3 and (options.north_operate_type == EGameNorthType.BaBei or options.north_operate_type == nil)  then
        GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateAutoBoBei(is_select)
    end
end

function M:OnAutoPullYouToggle(is_select)
    local options = self.enter_room_data.options
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateAutoPullYou(is_select)
end

function M:UpdateAutoBoBei()
    --勾选自动模切或者立值后,且有已经出现的北牌少于4张，显示自动拔北
    local nromalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local lookPlayer = game.gameTable:GetLookPlayer()
    local options = self.enter_room_data.options
    local curPlayer = game.gameTable:GetCurOperPlayer()
    local operateSet = nromalGameModel:GetOperateSet()

    --自动拔悠操作
    if options.game_play == EnumDefine.GamePlayType.YouYou then
        --悠悠麻将不同的
        if lookPlayer:GetIsLiZhi() or lookPlayer:GetIsXuanGaoTing() then
            self.uiElemsBinder.autoBaYouNode:SetActive(true)
        elseif operateSet[EMjOperateType.Qie]  then
            self.uiElemsBinder.autoBaYouNode:SetActive(true)
        else
            self.uiElemsBinder.autoBaYouNode:SetActive(false)
            --通知服务器
            if nromalGameModel:GetAutoPullYou() then
                self.auto_pullyou_toggle:SetSelect(false)
                nromalGameModel:UpdateAutoPullYou(false)
            end
        end
        return
    end

    if options.game_mode ~= EnumDefine.GameModeType.Seventeen and options.player_count == 3 and (options.north_operate_type == EGameNorthType.BaBei or options.north_operate_type == nil) then
        --立值状态下,手上的北不能拔
        local hand_chair_id
        if lookPlayer:GetIsLiZhi() then
            if curPlayer == lookPlayer and lookPlayer.lastDrawCard ~= nil and lookPlayer.lastDrawCard:GetFlag() == GameHelper.GetNorth() then
                --判断 当前摸的牌是不是北
                hand_chair_id = nil
            else
                hand_chair_id = lookPlayer:GetChairID()
            end
        end
        if game and game.is_game_start ~= true then
            return 
        end
        local num = game.gameTable:GetShowCardNum(GameHelper.GetNorth(), hand_chair_id)
        if num >= 4 then
            self.uiElemsBinder.autoBaBeiNode:SetActive(false)
        else
        
            local game_play = self.enter_room_data.options.game_play
            if lookPlayer:GetIsLiZhi() or operateSet[EMjOperateType.Qie] then
                self.uiElemsBinder.autoBaBeiNode:SetActive(true)
            else
                self.uiElemsBinder.autoBaBeiNode:SetActive(false)
                --通知服务器
                if nromalGameModel:GetAutoBoBei() then
                    self.auto_babei_toggle:SetSelect(false)
                    nromalGameModel:UpdateAutoBoBei(false)
                end
            end         
        end
    end
end

function M:UpdateAutoGang()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if not self.is_guide and not self.is_replay and game ~= nil then
        local lookPlayer = game.gameTable:GetLookPlayer()
        if lookPlayer:IsShowAutoGang() and not self.isQingYiSe then
            self.uiElemsBinder.autoGangNode:SetActive(true)
        else
            self.uiElemsBinder.autoGangNode:SetActive(false)
        end
    end
end

function M:OnGameEnd()
    self:HideTingTipsBtn()
    self:HideOperBtns()
    self.uiElemsBinder.autoGangNode:SetActive(false)
    self.uiElemsBinder.autoBaBeiNode:SetActive(false)
    self.uiElemsBinder.autoBaYouNode:SetActive(false)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    game.gameTable:PlayYiManEffect(false)
    self.is_game_end = true
    self.isShowArrow = false
    self.bao_anim_done = false
    self.uiElemsBinder.xiangTingNode:SetActive(false)
end

function M:OnRoomEnd()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    game.gameTable:PlayYiManEffect(false)
    self.is_game_end = true    
    self.isShowArrow = false
end


function M:OnRoomPause(is_pause)
    if is_pause then
        if self.cdTimer ~= nil then
            self.cdTimer:Stop()
        end
    else
        if self.cdTimer ~= nil then
            self.cdTimer:Start()
        end
    end
end

function M:OnOutCard(cur_chair_id, card, action_data, out_card, look_chair_id)
    if not self.is_guide and not self.is_replay and cur_chair_id == look_chair_id then
        self:OnLiZhiBrc()
    end
end

function M:OnLiZhiBrc(data, player)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if not self.is_guide and not self.is_replay and game ~= nil then
        self:UpdateAutoGang()
        self:UpdateAutoBoBei()
    end
end



function M:OnUpdateUserShow(data, chair_id)
    self:UpdateAutoGang()
end

function M:OnUpdateAutoSwitch()
    self:UpdateAutoBoBei()
end

function M:OnUpdateTingInfo(data)
    if data then
        self.is_first_xun_in = data.is_first_xun_in
    end
end

function M:OnUpdateTingPaiDisplaySet(flag)

    local uiElemsBinder = self.uiElemsBinder
    if GameParam.TingPaiTipFlag then
        --开启听牌提示
        if self.is_convenient_tips then
            local is_rep = not self.is_watching and self.is_replay
            local isShowTingTips = self.ting_info ~= nil and not is_rep and not self.isQingYiSe
            uiElemsBinder.tingTipsBtn:SetActive(isShowTingTips)
            self:OnUpdateWuYiDisplaySet()
        
            if  self.isShowArrow then
                self:OnShowHandCardTipsArrow(self.isShowArrow,self.camera3D,self.card_list)
            end
        end
    else
        --关闭听牌提示
        --关闭箭头
        self:HideTingTipsBtn()
        uiElemsBinder.arrowsRoot.gameObject:SetActive(false)
        uiElemsBinder.tipsTingRoot.gameObject:SetActive(false)
        uiElemsBinder.tipsTingBigRoot.gameObject:SetActive(false)
    end
end

function M:OnUpdateAK2PGuessMahjong(isShowGuessMahjong)
    local pos1 = Vector2(self.orgCDTextPos.x, self.orgCDTextPos.y)
    local pos2 = Vector2(self.orgAddCDNodePos.x, self.orgAddCDNodePos.y)
    if isShowGuessMahjong then
        pos1.y = pos1.y + 350
        pos2.y = pos2.y + 370
    end
    self.uiElemsBinder.bigCDTxt.transform.anchoredPosition = pos1
    self.uiElemsBinder.addCDNode.transform.anchoredPosition = pos2
end

function M:OnUpdateTingOrNotTingDisplay(left_time)
    for k,go in pairs(self.exList or {}) do
        go:SetActive(true)
    end
end

function M:OnUpdateWuYiDisplaySet()
    local isShowTingTips = self.uiElemsBinder.tingTipsBtn.activeSelf
    self.uiElemsBinder.maybeWuYiTips:SetActive(isShowTingTips and self:IsCanShowWuYiZhenTingTips() and self:IsAllWuYi(self.ting_info))
end

-- 10028
function M:OnChangeTileWG()

    local show_WG = GameParam.ShowMjTileWG
    local parent = self.uiElemsBinder.tipTingCards
    if parent.childCount >= 1 then
        for i = 0,parent.childCount - 1 do
            local item = parent:GetChild(i)
            local ele = CommonHelper.GetUIElemBinder(item.gameObject)
            if ele and ele.cardWG then
                ele.cardWG.gameObject:SetActive(show_WG)
            end
        end      
    end
    
    local pairGo = self.uiElemsBinder.cardPair
    if pairGo then
        local elemsBinder = CommonHelper.GetUIElemBinder(pairGo)
        for k,v in pairs(elemsBinder.cards or {}) do
            if v then
                local ele = CommonHelper.GetUIElemBinder(v)
                if ele.cardWG then
                    ele.cardWG.gameObject:SetActive(show_WG)
                end
            end
        end
    end
end

-- 【牌桌】听牌役种、番数提示 有些玩法不一定生效
function M:HasTingFanAndYiEeffect()
    local enter_room_data = self.enter_room_data
    local game_mode = enter_room_data and enter_room_data.options.game_mode or nil
    local game_play = enter_room_data and enter_room_data.options.game_play or nil
    local stage_type = enter_room_data and enter_room_data.options.stage_type or nil
    local flag = true
    local not_effect = {
        EnumDefine.GameModeType.TaiWan,
        EnumDefine.GameModeType.DirectiveWar,
        EnumDefine.GameModeType.Bleed,
        EnumDefine.GameModeType.QingYiSeTrial,
    }
    for k,v in pairs(not_effect or {}) do
        if game_mode == v then
            flag = false
            break
        end
    end

    if flag then -- 炎阳和银河 不生效
        if game_play == EnumDefine.GamePlayType.Rank then     
            if stage_type == EnumDefine.StateType.HotSun or stage_type == EnumDefine.StateType.MilkyWay then
                flag = false
            end
        end
    end
    flag = flag and (not enter_room_data.options.is_open_gu_fang)

    if self.is_guide then
        flag = false
    end
    
    return flag
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tipsTxt.text = i18NStr.PLAYEROPER_VIEW_SELECT_TIPS
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.auto_babei_toggle:UpdateName({i18NStr.ROOM_AUTO_BABEI_NAME, i18NStr.ROOM_AUTO_BABEI_NAME})
    self.auto_pullyou_toggle:UpdateName({i18NStr.CHILL_MAHJONG_AUTO_NUKICHILL, i18NStr.CHILL_MAHJONG_AUTO_NUKICHILL})
    if self.zhenTingTipsType then
        uiElemsBinder.zhenTingTipsText.text = self:GetZhenTingTipsText()
    end
    self:UpdateOperBtnsLanguage();
    self:UpdateGangName()
    self.tingDetailCmp:UpdateLanguage()
end

function M:UpdateGangName()
    if self.enter_room_data  == nil then
        return
    end
    if self.enter_room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
        self.auto_gang_toggle:UpdateName({i18NStr.TAI_MAHJONG_AUTO_SET_PUNG, i18NStr.TAI_MAHJONG_AUTO_SET_PUNG})
    else
        self.auto_gang_toggle:UpdateName({i18NStr.ROOM_AUTO_GANG_NAME, i18NStr.ROOM_AUTO_GANG_NAME})
    end
end

return M
