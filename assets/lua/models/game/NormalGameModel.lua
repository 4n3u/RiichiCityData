---@class NormalGameModel
local M = class()
local _instance
local json = require "cjson"
--网络消息
--local C2S = {}
local S2C = {}
NetEvt.s2c_cmd_enter_room_notify      = "s2c_cmd_enter_room_notify"
NetEvt.s2c_cmd_enter_room      = "s2c_cmd_enter_room"
NetEvt.s2c_cmd_game_start      = "s2c_cmd_game_start"
NetEvt.cmd_send_current_action = "cmd_send_current_action"
NetEvt.cmd_in_card_brc         = "cmd_in_card_brc"
NetEvt.cmd_user_prepare        = "cmd_user_prepare"--玩家准备消息

--NetEvt.s2c_req_game_action = "s2c_req_game_action"
NetEvt.cmd_game_action_brc   = "cmd_game_action_brc"
NetEvt.cmd_send_other_action = "cmd_send_other_action"
NetEvt.cmd_gang_bao_brc      = "cmd_gang_bao_brc"
NetEvt.cmd_li_zhi_brc        = "cmd_li_zhi_brc"
NetEvt.cmd_user_zhen_ting    = "cmd_user_zhen_ting"
NetEvt.cmd_game_end          = "cmd_game_end"
NetEvt.cmd_room_end          = "cmd_room_end"
NetEvt.cmd_ting_brc          = "cmd_ting_brc"
NetEvt.cmd_opening_bu_hua    = "cmd_opening_bu_hua"
NetEvt.cmd_xuan_gao_ting     = "cmd_xuan_gao_ting"
NetEvt.cmd_user_guo_shui     = "cmd_user_guo_shui"
NetEvt.cmd_uno_xuan_gao_ting = "cmd_uno_xuan_gao_ting"

NetEvt.rsp_game_action  = "rsp_game_action"
NetEvt.rsp_send_symbol  = "rsp_send_symbol"
NetEvt.cmd_send_symbol  = "cmd_send_symbol"
NetEvt.rsp_send_hu_auto = "rsp_send_hu_auto"
NetEvt.cmd_online_state = "cmd_online_state"

NetEvt.cmd_auto_discard_tips = "cmd_auto_discard_tips"
NetEvt.cmd_table_hosting     = "cmd_table_hosting"
NetEvt.cmd_user_quit         = "cmd_user_quit"
NetEvt.rsp_termination_room  = "rsp_termination_room"
NetEvt.rsp_termination_vote  = "rsp_termination_vote"

NetEvt.cmd_termination_result = "cmd_termination_result"
NetEvt.cmd_user_voice         = "cmd_user_voice"
NetEvt.cmd_show_termination   = "cmd_show_termination"
NetEvt.rsp_user_voice         = "rsp_user_voice"

--广播即将结束信息（剩余多少时间结束）
NetEvt.cmd_toward_end = "cmd_toward_end"
NetEvt.cmd_room_pause = "cmd_room_pause"
NetEvt.cmd_user_show  = "cmd_user_show"

NetEvt.rsp_send_gang_auto     = "rsp_send_gang_auto"
NetEvt.rsp_auth_switch        = "rsp_auth_switch"
NetEvt.rsp_bleeding_game_swap = "rsp_bleeding_game_swap"

--指令战相关----
NetEvt.rsp_command_game_confirm           = "rsp_command_game_confirm"
NetEvt.rsp_command_game_change_cards      = "rsp_command_game_change_cards"
NetEvt.rsp_command_game_use_card          = "rsp_command_game_use_card"
NetEvt.rsp_command_game_other_ting_info   = "rsp_command_game_other_ting_info"
NetEvt.rsp_command_game_event_log         = "rsp_command_game_event_log"
NetEvt.cmd_command_game_use_card          = "cmd_command_game_use_card"
NetEvt.cmd_command_game_confirm_done      = "cmd_command_game_confirm_done"
NetEvt.cmd_command_game_change_cards_done = "cmd_command_game_change_cards_done"
NetEvt.cmd_command_game_event_log         = "cmd_command_game_event_log"

-- AK二人麻将 --
NetEvt.cmd_stage_change     = "cmd_stage_change"
NetEvt.cmd_guess_card_start = "cmd_guess_card_start"
NetEvt.cmd_ak_xuan_gao_ting = "cmd_ak_xuan_gao_ting"
NetEvt.cmd_ak_round_change  = "cmd_ak_round_change"

--悠悠麻将
NetEvt.cmd_out_card_ban  = "cmd_out_card_ban"
NetEvt.cmd_action_start  = "cmd_action_start"
NetEvt.cmd_out_card_flag = "cmd_out_card_flag"

--自建賽優化
NetEvt.cmd_declare_ting_operate = "cmd_declare_ting_operate"
NetEvt.rsp_declare_ting_operate = "rsp_declare_ting_operate"

-- 十七步
NetEvt.rsp_seventeen_game_choose  = "rsp_seventeen_game_choose"
NetEvt.cmd_seventeen_choose_start = "cmd_seventeen_choose_start"
NetEvt.cmd_seventeen_choose_end   = "cmd_seventeen_choose_end"

--血流玩法
NetEvt.cmd_bleeding_swap_start        = "cmd_bleeding_swap_start"
NetEvt.cmd_bleeding_swap_end          = "cmd_bleeding_swap_end"
NetEvt.cmd_bleeding_hu_info_brc       = "cmd_bleeding_hu_info_brc"
NetEvt.cmd_bleeding_li_zhi_revoke_brc = "cmd_bleeding_li_zhi_revoke_brc"

-- 逃杀牌桌独立命令
NetEvt.cmd_purgatory_hu_info_brc = "cmd_purgatory_hu_info_brc"
NetEvt.cmd_purgatory_li_zhi_revoke_brc = "cmd_purgatory_li_zhi_revoke_brc"
InternalEvt.on_purgatory_hu_display = "on_purgatory_hu_display"
InternalEvt.on_purgatory_select_zimo_card = "on_purgatory_select_zimo_card"
InternalEvt.on_purgatory_hu_update_state = "on_purgatory_hu_update_state"
InternalEvt.on_purgatory_hu_card_update_state = "on_purgatory_hu_card_update_state"
InternalEvt.on_purgatory_disuse_update_state = "on_purgatory_disuse_update_state"
InternalEvt.on_purgatory_pulldown_handcard = "on_purgatory_pulldown_handcard"
InternalEvt.on_purgatory_table_result_close = "on_purgatory_table_result_close"
InternalEvt.on_purgatory_draw_result_close = "on_purgatory_draw_result_close"
NetEvt.rsp_out_leave_room             = "rsp_out_leave_room"

--隐牌战
NetEvt.cmd_kai_lizhi_ting_brc         = "cmd_kai_lizhi_ting_brc"

InternalEvt.rsp_exit_room = "rsp_exit_room"
InternalEvt.on_game_start = "on_game_start"
--操作消息
InternalEvt.update_action_list        = "update_action_list"
InternalEvt.update_replay_action_list = "update_replay_action_list"
InternalEvt.on_click_oper             = "on_click_oper"
InternalEvt.on_click_ex               = "on_click_ex"
--点击了立直返回按钮
InternalEvt.on_click_lizhi_ret = "on_click_lizhi_ret"
--在可以听牌时，选择某张牌后给出听牌信息的提示
InternalEvt.show_hu_cards_tips = "show_hu_cards_tips"
--显示手牌上的箭头
InternalEvt.show_hand_card_tips_arrow = "show_hand_card_tips_arrow"

--显示/隐藏操作倒计时
InternalEvt.show_oper_cd_time = "show_oper_cd_time"
--更新振听状态
InternalEvt.update_zhenting_state = "update_zhenting_state"
--出牌后显示听牌的提示（役满提示）
InternalEvt.show_ting_tips_after_out_card    = "show_ting_tips_after_out_card"
InternalEvt.update_cartoon_type_in_reconnect = "update_cartoon_type_in_reconnect"
InternalEvt.update_guo_shui_state            = "update_guo_shui_state"

--游戏中的UI消息
--chat
InternalEvt.chat_stop_all        = "chat_stop_all"
InternalEvt.chat_show_txt        = "chat_show_txt"
InternalEvt.chat_show_img        = "chat_show_img"
InternalEvt.chat_show_voice      = "chat_show_voice"
InternalEvt.update_operate_set   = "update_operate_set"
InternalEvt.on_reset_operate_set = "on_reset_operate_set"
InternalEvt.on_run_qie           = "on_run_qie"
--InternalEvt.on_voice_begindrag = "on_voice_begindrag"
InternalEvt.on_voice_drag        = "on_voice_drag"
--断线重连进入房间
InternalEvt.on_enter_room = "on_enter_room"
--监听全屏事件
InternalEvt.on_full_screen = "on_full_screen"

--RoomAnimView 主要是ShowActionComponent通知
InternalEvt.show_room_anim   = "show_room_anim"
InternalEvt.show_big_hu_anim = "show_big_hu_anim"
--结算
InternalEvt.on_game_result_single_close  = "on_game_result_single_close"
InternalEvt.on_game_result_score_close   = "on_game_result_score_close"
InternalEvt.on_game_result_liuju_close   = "on_game_result_liuju_close"
InternalEvt.on_game_final_click_exit     = "on_game_final_click_exit"
InternalEvt.on_game_result_vote_show     = "on_game_result_vote_show" --显示投票结算结果界面
InternalEvt.on_game_result_vote_close    = "on_game_result_vote_close"
InternalEvt.on_game_resule_upgrade_close = "on_game_resule_upgrade_close"
--
InternalEvt.show_all_last = "show_all_last"
--对局开始后的基础信息
InternalEvt.update_game_info = "update_game_info"

InternalEvt.on_user_salvage  = "on_user_salvage"
InternalEvt.on_stage_upgrade = "on_stage_upgrade"
InternalEvt.on_online_state  = "on_online_state"
InternalEvt.on_feel_value    = "on_feel_value"

InternalEvt.on_leisure_stage_upgrade    = "on_leisure_stage_upgrade"

InternalEvt.req_send_symbol = "req_send_symbol"


InternalEvt.open_chat_panel  = "open_chat_panel"
InternalEvt.close_chat_panel = "close_chat_panel"

InternalEvt.on_official_end          = "on_official_end"
InternalEvt.on_update_table_hosting  = "on_update_table_hosting"
InternalEvt.on_official_start_effect = "on_official_start_effect"

InternalEvt.on_update_shao_ji = "on_update_shao_ji" --更新烧鸡状态

InternalEvt.on_update_first_banker = "on_update_first_banker"
InternalEvt.on_show_tips_game_end  = "on_show_tips_game_end"
InternalEvt.on_room_pause          = "on_room_pause"

InternalEvt.on_after_lizhi_ting_info = "on_after_lizhi_ting_info"

InternalEvt.on_update_moqie_tips = "on_update_moqie_tips"
--更新 自动杠和自动拔北
InternalEvt.on_update_auto_switch  = "on_update_auto_switch"
InternalEvt.on_update_paishan_show = "on_update_paishan_show"

--窗口观战消息处理
InternalEvt.window_exit_room = "window_exit_room"

--某些角色有大胡特殊机制
InternalEvt.big_hu_special_display = "big_hu_special_display"
--tip信息
InternalEvt.tip_any_where   = "tip_any_where"
InternalEvt.sign_cards_inui = "sign_cards_inui"
--指令战相关
InternalEvt.trigger_directive_state                = "trigger_directive_state"
InternalEvt.update_directive_effect_ui             = "update_directive_effect_ui"
InternalEvt.update_directive_state                 = "update_directive_state"
InternalEvt.on_game_result_directive_effect_close  = "on_game_result_directive_effect_close"
InternalEvt.on_directive_start_card_animation_done = "on_directive_start_card_animation_done"
InternalEvt.refresh_directive_group_info           = "refresh_directive_group_info"
InternalEvt.push_new_directive_card                = "push_new_directive_card"
InternalEvt.fly_replenish_to_player_done           = "fly_replenish_to_player_done"
InternalEvt.on_driective_replenish_animation_done  = "on_driective_replenish_animation_done"
InternalEvt.on_xuan_gao_ting_state                 = "on_xuan_gao_ting_state"

-- AK二人麻将 --
InternalEvt.on_start_guess_mahjong       = "on_start_guess_mahjong"
InternalEvt.on_end_guess_mahjong         = "on_end_guess_mahjong"
InternalEvt.on_update_ak2p_guess_mahjong = "on_update_ak2p_guess_mahjong"
InternalEvt.on_update_ak2p_round_info    = "on_update_ak2p_round_info"
InternalEvt.on_update_remain_round       = "on_update_remain_round"
InternalEvt.show_maybe_wu_yi_tips        = "show_maybe_wu_yi_tips"

--悠悠麻将
InternalEvt.on_youyou_dis_card_state     = "on_youyou_dis_card_state"
InternalEvt.on_youyou_action_pass        = "on_youyou_action_pass"
InternalEvt.on_youyou_out_card_info      = "on_youyou_out_card_info"
InternalEvt.on_youyou_hand_draw_card_opt = "on_youyou_hand_draw_card_opt"
InternalEvt.on_youyou_opt_skip           = "on_youyou_opt_skip"
InternalEvt.on_youyou_draw_card          = "on_youyou_draw_card"
InternalEvt.on_youyou_pullyou_before     = "on_youyou_pullyou_before"

--自建賽優化
InternalEvt.update_ting_or_notting_display = "update_ting_or_notting_display"

--血流玩法
InternalEvt.on_bleed_exchange_card_ready          = "on_bleed_exchange_card_ready"
InternalEvt.on_bleed_select_exchange_card         = "on_bleed_select_exchange_card"
InternalEvt.on_bleed_exchange_card_complate       = "on_bleed_exchange_card_complate"
InternalEvt.on_bleed_exchange_card_uianim         = "on_bleed_exchange_card_uianim"
InternalEvt.on_bleed_exchange_card_animation_done = "on_bleed_exchange_card_animation_done"
InternalEvt.on_bleed_hu_display                   = "on_bleed_hu_display"
InternalEvt.on_bleed_hu_update_state              = "on_bleed_hu_update_state"
InternalEvt.on_bleed_hu_card_update_state         = "on_bleed_hu_card_update_state"
InternalEvt.on_bleed_disuse_update_state          = "on_bleed_disuse_update_state"
InternalEvt.on_bleed_pulldown_handcard            = "on_bleed_pulldown_handcard"
InternalEvt.on_bleed_replay_change_look           = "on_bleed_replay_change_look"
InternalEvt.on_bleed_select_zimo_card             = "on_bleed_select_zimo_card"
InternalEvt.on_bleed_income_update                = "on_bleed_income_update"
InternalEvt.on_update_xiang_ting_num              = "on_update_xiang_ting_num"
InternalEvt.on_update_xiang_ting_tip_set          = "on_update_xiang_ting_tip_set"
InternalEvt.on_update_recommend_out_cards         = "on_update_recommend_out_cards"
--更新玩家分数
InternalEvt.on_update_player_score                = "on_update_player_score"
--隐牌战
InternalEvt.on_update_kailizhi_ting_info          = "on_update_kailizhi_ting_info"
InternalEvt.on_show_hidden_war_player_ting        = "on_show_hidden_war_player_ting"
InternalEvt.on_kai_lizhi_ting_info_update         = "on_kai_lizhi_ting_info_update"

local TimerTable = require "Common/TimerTable"

--记录上一次参加的段位战信息
local last_join_stage_key = "last_join_stage_key"

local colorIdx_2_colorType ={
    [1] = EMjColorType.Gray,
    [2] = EMjColorType.Purple,
    [3] = EMjColorType.Azure
}


function M:GetLastJoinStageInfo()
    local userid = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local key = string.format("%s_%s", last_join_stage_key, userid)
    local json_str = csharp.PlayerPrefs.GetString(key, nil)
    if json_str == nil or json_str == "" then
        return
    end
    return Json.decode(json_str)
end

function M:Init()
    _instance = self
    ---@type MsgPurgatoryRoomInfo|nil
    self.purgatoryRoomInfo = nil

    local settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    --操作设置
    self:ResetOperateSet()
    --有时候客户端比较卡，游戏没加载完成，或者动画没有播放完成，收到服务器已经开始打牌消息先缓存。
    self.cache_msg_queue = Queue.new()
    if not csharp.Application.isMobilePlatform then
        GameParam.OperOutCardType = csharp.PlayerPrefs.GetInt(PrefsKey.OPER_OUT_CARD_TYPE, EMjOperOutCardType.SingleClick)
    else
        GameParam.OperOutCardType = csharp.PlayerPrefs.GetInt(PrefsKey.OPER_OUT_CARD_TYPE, EMjOperOutCardType.DoubleClick)
    end
    csharp.PlayerPrefs.SetInt(PrefsKey.OPER_OUT_CARD_TYPE, GameParam.OperOutCardType)

    if not csharp.PlayerPrefs.HasKey(PrefsKey.PAI_SHAN_SHOW_TYPE) then
        CommonHelper.GameFlowLog("common_setting_wall_click",EMjPaiShanType.Show)
    end
    GameParam.PaiShanShowType = csharp.PlayerPrefs.GetInt(PrefsKey.PAI_SHAN_SHOW_TYPE, EMjPaiShanType.Show)
    csharp.PlayerPrefs.SetInt(PrefsKey.PAI_SHAN_SHOW_TYPE, GameParam.PaiShanShowType)

    GameParam.DoubleClickPassCardType = csharp.PlayerPrefs.GetInt(PrefsKey.DOUBLE_CLICK_PASS_CARD,EMjPassCardType.DoubleClick)
    GameParam.RightClickPassCardType = csharp.PlayerPrefs.GetInt(PrefsKey.RIGHT_CLICK_PASS_CARD,EMjPassCardType.RightClick)
    GameParam.MoQieTips = csharp.PlayerPrefs.GetInt(PrefsKey.Mo_QIE_TIPS, 0)
    GameParam.YourTurnVarible = csharp.PlayerPrefs.GetInt(PrefsKey.YOUR_TURN_VARIBLE,0)
    GameParam.ChiPengGangVarible = csharp.PlayerPrefs.GetInt(PrefsKey.CHIPENGGANG_VARIBLE,1)
    GameParam.AutoHuNextGameType = csharp.PlayerPrefs.GetInt(PrefsKey.AUTO_HU_NEXT_GAME_SET,1)
    GameParam.ShienceType = csharp.PlayerPrefs.GetInt(PrefsKey.GAME_SHIELD_SET,1)
    GameParam.MoQieColorType = csharp.PlayerPrefs.GetInt(PrefsKey.MO_QIE_COLOR_TYPE,EMjColorType.Gray)
    GameParam.XiangTingTip = csharp.PlayerPrefs.GetInt(PrefsKey.XIANG_TING_TIP_SET,1)
    --宝牌，听牌，同牌设置
    local baopai_set = settingModel:GetBaoPaiSetting()
    local tingpai_set = settingModel:GetTingPaiSetting()
    local tongpai_set = settingModel:GetTongPaiSetting()

    local tingpai_yi_set = settingModel:GetTingPaiYiSetting()
    local tingpai_fan_set = settingModel:GetTingPaiFanSetting()

    local wuyi_set = settingModel:GetWuYiSetting()
    GameParam.BaoPaiTipType = baopai_set.type
    GameParam.TingPaiTipFlag = tingpai_set.type == 1
    GameParam.TongPaiTipFlag = tongpai_set.type ==1
    GameParam.WuYiTipFlag = wuyi_set.type == 1

    --上层 GameParam.TingPaiTipFlag
    GameParam.TingPaiYiTip = tingpai_yi_set.type == 1
    GameParam.TingPaiFanTip = tingpai_fan_set.type == 1

    
    --控制牌桌内消息， 做一些延迟处理
    self.timerTable = TimerTable.new()
    self.is_auto_gang = false
    self.is_auto_babei = false
    self.chatemoji_req_flag = false
    self:ClearGameEndRoomId()
    self.directive_logs = {}
    self.game_play = nil
    self.room_end_tips = nil
    self.myGameRank={}
    self.yiManPlayers={}
    self.cache_send_times = {}
    self.send_time_cd = 5
    self.seventeenSelectCardData = nil
    self.isIgnoreSeventeenNotTingTips = false
    self.cache_chat_idx = 1
end

function M:Release()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    _instance = nil
end

function M:GetCacheChatIdx()
    return self.cache_chat_idx
end

function M:SetCacheChatIdx(idx)
    self.cache_chat_idx = idx
end

function M:IsReconnectJustInTime()
    return self.enter_room_data ~= nil and self.enter_room_data.is_reconnect
end

function M:IsNeedShowMatchingView()
    if self.enter_room_data == nil then
        return false
    end
    --顯示匹配成功界面
    local is_office_match = false
    local game_mode = self.enter_room_data.options.game_mode
    local options =  self.enter_room_data.options
    if (options.game_play == EnumDefine.GamePlayType.Match and options.match_type == EnumDefine.MatchType.Full) or options.game_play == EnumDefine.GamePlayType.OneRoundFight or options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby then
        --官方赛 有自己的匹配界面
        is_office_match = true
    end

    if not self.enter_room_data.is_reconnect and not is_office_match then
        if self.enter_room_data.options.player_count == 3 then
            UIHelper.ShowView(UIViewDef.MatchingResult3P, self.enter_room_data)
        elseif self.enter_room_data.options.player_count == 4 then
            UIHelper.ShowView(UIViewDef.MatchingResult, self.enter_room_data)
        elseif game_mode == EnumDefine.GameModeType.AK2P then
            UIHelper.ShowView(UIViewDef.MatchingResult, self.enter_room_data)
        elseif game_mode == EnumDefine.GameModeType.Seventeen then
            UIHelper.ShowView(UIViewDef.MatchingResult, self.enter_room_data)
        end
    end
    return true
end

function M:GetRealUserCount()
    if self.enter_room_data == nil then
        return 0,0
    end
    local count = 0;
    for i, v in pairs(self.enter_room_data.players) do
        if v.identity == 0 then
            count = count + 1;
        end
    end
    return #self.enter_room_data.players,count;
end

function M:GetChatEmojiFlag()
    return self.chatemoji_req_flag 
end

function M:SetChatEmojiFlag(flag)
    self.chatemoji_req_flag = flag
end


function M:ResetOperateSet(defalut_set)
    self.operateSet = {
        [EMjOperateType.Li] = true,
        [EMjOperateType.Hu] = false,
        [EMjOperateType.Ming] = false,
        [EMjOperateType.Qie] = false,
    }
    --设置默认值
    if defalut_set then
        for k, v in pairs(defalut_set or {}) do
            self.operateSet[k] = v
        end
    end
    Event.Brocast(InternalEvt.on_reset_operate_set)
end

function M:GetOperateSet()
    return self.operateSet
end

function M:UpdateYourTurnVarible(t)
    GameParam.YourTurnVarible = t
    csharp.PlayerPrefs.SetInt(PrefsKey.YOUR_TURN_VARIBLE, t)
end

function M:UpdateChiPengGangVarible(t)
    GameParam.ChiPengGangVarible = t
    csharp.PlayerPrefs.SetInt(PrefsKey.CHIPENGGANG_VARIBLE, t)
end

function M:UpdateOutCardType(t)
    GameParam.OperOutCardType = t
    csharp.PlayerPrefs.SetInt(PrefsKey.OPER_OUT_CARD_TYPE, t)
end

function M:UpdateDoubleClickPassCardType(t)
    GameParam.DoubleClickPassCardType = t
    csharp.PlayerPrefs.SetInt(PrefsKey.DOUBLE_CLICK_PASS_CARD,t)
end

function M:UpdateRightClickPassCardType(t)
    GameParam.RightClickPassCardType = t
    csharp.PlayerPrefs.SetInt(PrefsKey.RIGHT_CLICK_PASS_CARD,t)
end

function M:UpdatePaiShanShowType(t)
    GameParam.PaiShanShowType = t
    csharp.PlayerPrefs.SetInt(PrefsKey.PAI_SHAN_SHOW_TYPE,t)
    Event.Brocast(InternalEvt.on_update_paishan_show,t)
end

function M:GetDoubleClickPassCardType()
    return GameParam.DoubleClickPassCardType
end

function M:GetRightClickPassCardType()
    return GameParam.RightClickPassCardType
end

function M:GetOutCardType()
    return GameParam.OperOutCardType
end

function M:GetPaiShanShowType()
    return GameParam.PaiShanShowType
end

function M:UpdateMoQieTips(t)
    GameParam.MoQieTips = t
    csharp.PlayerPrefs.SetInt(PrefsKey.Mo_QIE_TIPS, t)
    Event.Brocast(InternalEvt.on_update_moqie_tips, t)
end

function M:GetMoQieTips()
    return GameParam.MoQieTips
end

function M:UpdateMoQieColorIdx(color_idx)

    local color_type = colorIdx_2_colorType[color_idx]
    if color_type then
        GameParam.MoQieColorType = color_type
        csharp.PlayerPrefs.SetInt(PrefsKey.MO_QIE_COLOR_TYPE, color_type)
        if GameParam.MoQieTips == 1 then
            Event.Brocast(InternalEvt.on_update_moqie_tips, 1)
        end
    end
end

function M:GetSelectMoQieColorIdx()
    local color_type = GameParam.MoQieColorType
    for idx,v in pairs(colorIdx_2_colorType or {}) do
        if color_type == v then
            return idx
        end
    end
    return 1
end

function M:GetAutoGang()
    return self.is_auto_gang
end

function M:GetAutoHuNextGameType()
    return GameParam.AutoHuNextGameType
end

--当前是否正在进行玩家本人参与的对局
function M:GetCurGameState()
    return self.curGameIsRacingState
end

function M:SetCurGameState(state)
    self.curGameIsRacingState = state
end

---获取对局中所有玩家装备的装饰品 角色 皮肤 角色音效 表情 桌框 桌布 立直音乐 背景音乐
function M:GetAllPlayersEquips()
    local enter_room_data = self.enter_room_data;
    local mustLoads = {};
    local notImportantLoads = {};
    local roleSkill = {};
    if enter_room_data == nil then
        return mustLoads, notImportantLoads,roleSkill
    end
    local myUserID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    for i,playerData in pairs(enter_room_data.players or {}) do
        local userData = playerData.user
        if playerData.user.user_id == myUserID then
            if mustLoads[EResType.DeskTexture] == nil  then
                mustLoads[EResType.DeskTexture] = {};
            end
            if mustLoads[EResType.DeskEdge] == nil  then
                mustLoads[EResType.DeskEdge] = {};
            end
            mustLoads[EResType.DeskTexture][userData.tablecloth_id] = userData.tablecloth_id;--桌布
            mustLoads[EResType.DeskEdge][userData.table_frame_id] = userData.table_frame_id;--桌框
        end
        if notImportantLoads[EResType.Audios] == nil then
            notImportantLoads[EResType.Audios] = {};
        end
        if notImportantLoads[EResType.Audio] == nil  then
            notImportantLoads[EResType.Audio] = {};
        end
        if notImportantLoads[EResType.Icon_Gif] == nil  then
            notImportantLoads[EResType.Icon_Gif] = {};
        end
        local skillRes = CommonHelper.GetSkillSpineResName(userData.role_id,userData.skin_id, userData.model);
        if not CommonHelper.CheckRoleSpineExist(skillRes,false) then
            roleSkill[skillRes] = skillRes;
        end
        local path = SoundManager.GetRoleAudioPathAndName(userData.role_id,userData.skin_id, userData.model,EMjActionType.ActionChiHu,userData.voice_model)
        notImportantLoads[EResType.Audios][userData.role_id] = path--角色语音
        notImportantLoads[EResType.Icon_Gif][userData.role_id] = userData.role_id--角色表情
        notImportantLoads[EResType.Audio][userData.riichi_music_id] = userData.riichi_music_id--立直音乐
    end
    return mustLoads, notImportantLoads,roleSkill;
end

function M:GetMyShowIdByItemTypeData(enter_room_data,ItemType, isRole)
    local showId
    local isNormal = self:GetCurGameState()
    if nil == enter_room_data or not isNormal then
        showId = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(ItemType)
        return showId
    end
    local myUserID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    for i,playerData in pairs(enter_room_data.players or {}) do
        if playerData.user.user_id == myUserID then
            local userData = playerData.user
            if isRole then
                return userData.role_id,userData.skin_id
            elseif ItemType == EnumDefine.ItemType.Tablecloth then
                showId = userData.tablecloth_id
            elseif ItemType == EnumDefine.ItemType.CardBack then
                showId = userData.card_back_id
            elseif ItemType == EnumDefine.ItemType.CardFace then
                showId = userData.card_face_id
            elseif ItemType == EnumDefine.ItemType.RiichiStick then
                showId = userData.riichi_stick_id
            elseif ItemType == EnumDefine.ItemType.SpecialEffect then
                showId = userData.special_effect_id
            elseif ItemType == EnumDefine.ItemType.LiZhiEffect then
                showId = userData.riichi_effect_id
            elseif ItemType == EnumDefine.ItemType.TableEdge then
                showId = userData.table_frame_id
            elseif ItemType == EnumDefine.ItemType.RankBGM then
                showId = userData.game_music_id
            elseif ItemType == EnumDefine.ItemType.LZBGM then
                showId = userData.riichi_music_id
            elseif ItemType == EnumDefine.ItemType.MingpaiEff then
                showId = userData.ming_effect_id
            end
            break
        end
    end
    if showId == nil then
        showId = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(ItemType)
    end
    return showId
end

function M:UpdateAutoGang(is_auto)
    self.is_auto_gang = is_auto
    self:ReqSendGangAuto(is_auto)
end

function M:UpdateAutoBoBei(is_auto)
    self.is_auto_babei = is_auto
    self:ReqAuthSwitch(is_auto)
end

function M:UpdateAutoPullYou(is_auto)
    self.is_auto_pull_you = is_auto
    self:ReqAuthPullYou(is_auto)
end

function M:UpdateAutoHuNextGameSet(t)
    --更新下一小局，自动和牌设置
    GameParam.AutoHuNextGameType = t
    csharp.PlayerPrefs.SetInt(PrefsKey.AUTO_HU_NEXT_GAME_SET,t)

end

function M:GetAutoBoBei()
    return self.is_auto_babei
end

function M:GetAutoPullYou()
    return self.is_auto_pull_you
end

--设置当前的SetConfig
function M:SetTableCatchHuSet(id,chang_ci,quan_feng,ben_chang_num,flag)
    if id == nil or chang_ci == nil or flag == nil or quan_feng == nil or ben_chang_num == nil then
        return
    end
    local set_config = {}
    set_config["id"] = string.format("%s_%s_%s_%s",id,chang_ci,quan_feng,ben_chang_num)
    set_config["flag"] = flag
    local str = Json.encode(set_config)
    csharp.PlayerPrefs.SetString(PrefsKey.AUTO_HU_TABLE_SET_CFG,str)
end

--获取当前SetConfig
function M:GetTableCatchHuSet()
    local str = csharp.PlayerPrefs.GetString(PrefsKey.AUTO_HU_TABLE_SET_CFG,"")
    if str == "" then
        return {id = "1_1_1_1", flag = false}
    end
    local tb = Json.decode(str)
    if tb then
        return {id = tb.id ,flag = tb.flag}
    end
    return {id = nil,flag = false}
end


--获取当前向听提示设置
function M:GetXiangTingTipSet()
    return GameParam.XiangTingTip
end

function M:SetXiangTingTip(val)
    GameParam.XiangTingTip = val
    csharp.PlayerPrefs.SetInt(PrefsKey.XIANG_TING_TIP_SET,val)
    Event.Brocast(InternalEvt.on_update_xiang_ting_tip_set,GameParam.XiangTingTip)
end

function M:OnExitRoom()
    log("OnExitRoom")
    self.enter_room_data = nil
    self.game_start_data = nil
    self.cache_msg_queue:ClearAll()
    self.isGameStart = false
    self.isRecvMsg = false
    self.chatemoji_req_flag = false
    self:ClearGameEndRoomId()
    self.directive_logs = {}
end

function M:OnStartGame()
    self.gang_bao = nil
    self.isGameStart = true
    --指令战：初始化杠宝牌
    if self.game_start_data then
        local command_game_info = GameHelper.GetCommandGameInfo(self.game_start_data)
        if command_game_info and command_game_info.show_gang_bao_card then
            local gang_cards = {}
            for _,v in ipairs(command_game_info.show_gang_bao_card or {}) do
                table.insert(gang_cards,v)
            end
            local gang_bao_data = {cards = gang_cards}
            self.gang_bao = gang_bao_data
        end     
    end
end

--初始化杠宝牌
function M:InitGangBao(cards)
    self.gang_bao = cards
end

function M:OnEndGame()

end

function M:SetGamePlay(game_play)
    self.game_play = game_play
end

function M:GetGamePlay()
    return self.game_play
end

--是否开始接收消息，否则消息会现缓存
function M:OnStartRecvMsg()
    self.isRecvMsg = true
end

function M:GetEnterRoomData()
    return self.enter_room_data
end

-- 返回当前房间的逃杀轮次信息，禁止以场外轮次作为兜底。
---@return MsgPurgatoryRoomInfo|nil
function M:GetPurgatoryRoomInfo()
    if self.enter_room_data and self.enter_room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        return self.purgatoryRoomInfo
    end
end

function M:GetGameStartData()
    return self.game_start_data
end

function M:GetRoomID()
    return self.room_id
end

function M:ClearGameEndRoomId()
    self.isReconnect = false
    self.game_end_roomId = nil
end

function M:IsReconnect()
    return self.isReconnect
end

function M:SetGameEndRoomId(isReconnect)
    local game_start = self:GetGameStartData();
    if game_start ~= nil then
        self.isReconnect = isReconnect or false
        self.game_end_roomId = string.format("%s_%s_%s_%s",self.room_id,game_start.quan_feng,game_start.chang_ci,game_start.ben_chang_num)
    end
end

function M:GetGameEndRoomID()
    return self.game_end_roomId
end

function M:GetGangBaoPaiData()
    return self.gang_bao
end

function M:GetPlayerData(user_id)
    if self.enter_room_data == nil then
        logError("enter_room_data is nil")
        return
    end
    local curplayer
    for _, player in ipairs(self.enter_room_data.players) do
        if player.user.user_id == user_id then
            curplayer = player
            break
        end
    end
    return curplayer
end

function M:GetCurPlayerInfo(user_id)
    if self.enter_room_data == nil then
        return
    end
    local roleId,skinId,model
    for _, player in ipairs(self.enter_room_data.players) do
        if player.user.user_id == user_id then
            roleId = player.user.role_id
            skinId = player.user.skin_id
            model = player.user.model
            break
        end
    end
    return roleId,skinId,model
end

function M:GetBanker()
    if self.game_start_data == nil then
        logError("game_start_data is nil?")
        return
    end
    local banker
    for _, player in ipairs(self.enter_room_data.players) do
        if player.position_at == self.game_start_data.dealer_pos then
            banker = player
            return
        end
    end
    return banker
end

--[[
    版本兼容一些玩家数据
]]
function M:FixVersionRoomPlayerData(enter_room_data)
    local item_config = Configuration.item_config
    local role_config = Configuration.role_config
    local role_skin_config = Configuration.role_skin_config
    local title_config = Configuration.title_config
    for _, player_data in ipairs(enter_room_data.players) do
        local user = player_data.user
        --胡牌特效
        local special_effect_id = user.special_effect_id
        if special_effect_id == nil or item_config[special_effect_id] == nil then
            user.special_effect_id = 16001
        end
        
        --角色，皮肤
        --user.role_id
        if user.role_id == nil or role_config[user.role_id] == nil then
            user.role_id = 10001
        end
        --player_data.user.skin_id
        if user.skin_id == nil or role_skin_config[user.skin_id] == nil then
            user.skin_id = 0
        end
        --称号
        --user.title_id
        if user.title_id == nil or title_config[user.title_id] == nil then
            user.title_id = 0
        end
        --user.head_tag
        if user.head_tag ~= nil and not CommonHelper.IsHeadTagExist(user.head_tag) then
            user.head_tag = 0
        end
        --头像框
        --user.profile_frame_id
        if user.profile_frame_id == nil or item_config[user.profile_frame_id] == nil then
            user.profile_frame_id = 30000
        end
    end
end

function M:GetDirectiveLogData(hand_record_num)
    if self.directive_logs then 
        return self.directive_logs[hand_record_num]
    end
    return nil
end

function M:CleanDirectiveLogData(hand_record_num)
    if self.directive_logs and hand_record_num then 
        self.directive_logs[hand_record_num] = nil
    end
end
--设置每一小局 自身的排名
function M:SetMyRankInRound(rank_list)
    local myRank=4
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    for k,v in pairs(rank_list or {}) do
        if v.user_id == my_user_id then
            myRank= k
        end
    end
    local gameRound=#self.myGameRank
    self.myGameRank[gameRound+1]=myRank
    log("当前玩家排名："..tostring(myRank))

end

function M:SetYiManPlayerInRound(info)
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    table.insert(self.yiManPlayers,{user_id=info.user_id,all_fang_num=info.all_fang_num})
    log("玩家出现役满："..tostring(info.user_id).."当前玩家id："..tostring(my_user_id))
end
function M:IsPlayerYiman(user_id)
    if self.yiManPlayers then
        for k,v in pairs(self.yiManPlayers) do
            if v.user_id == user_id then
                return true
            end
        end
    end
    return false
end
--这些数据在整个房间完全退出，返回大厅时清除
function M:ClearRoomData()
    self.myGameRank={}
    self.yiManPlayers={}
end
--region --------CMD -----------------
--[[
    li_zhi_operate:立直类型 0:普通立直 1：开立直
]]
function M:ReqOutCard(flag, index, toIndex, is_li_zhi, li_zhi_operate,is_xuan_gao_ting,is_ak_xuan_gao_ting,is_uno_xuan_gao_ting)
    --这是一个容错处理
    local can_send = true
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game and self.enter_room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        if not game:GetLookPlayer():CanPurgatoryDiscard(flag) then
            return
        end
    end
    if game then
        can_send = game:CheckHasSuchCard(index)
        index = game:CheckOutCardIndex(index)    
    end
    if can_send == false then
        return
    end
    
    local data = {  
                    action = EMjActionType.ActionOutCard, 
                    card = flag, 
                    move_cards_pos = {index, toIndex},
                    is_li_zhi = is_li_zhi,
                    li_zhi_operate = li_zhi_operate,
                    is_xuan_gao_ting = is_xuan_gao_ting,
                    is_ak_xuan_gao_ting = is_ak_xuan_gao_ting,
                    is_uno_xuan_gao_ting = is_uno_xuan_gao_ting,
                }
    MessageManager.SendPlayingData("req_game_action", data)
end

function M:ReqGameOpt(action, card, handIdxs, group_cards)

    if action == EMjActionType.ActionBuGang then
        MessageManager.SendPlayingData("req_game_action", {action = action, card = card, move_cards_pos = handIdxs})
    else
        MessageManager.SendPlayingData("req_game_action", {action = action, card = card, move_cards_pos = handIdxs, group_cards = group_cards})
    end

    if action == EMjActionType.ActionPullNorth then
        log("the handIdxs is %s",handIdxs)
    end

    if action == EMjActionType.ActionPass then
        Event.Brocast(InternalEvt.on_youyou_action_pass,true)
    end

    --隐藏操作UI
    Event.Brocast(InternalEvt.update_action_list, nil, false)
end

function M:GetMyShowIdByItemType(ItemType, isRole)
    local enter_room_data = self:GetEnterRoomData()
    return self:GetMyShowIdByItemTypeData(enter_room_data,ItemType, isRole,true)
end


--[[
    游戏资源加载完成后
    计算动画播放完成后
]]
function M:ReqUserPrepare()
    MessageManager.SendPlayingData("req_user_prepare")
end

--[[

]]
function M:ReqSendSymbol(type, id)
    MessageManager.SendPlayingData("req_send_symbol", {Type = type, SymbolID = id})
    --启用发表情CD
    Event.Brocast(InternalEvt.req_send_symbol)
end

function M:ReqSendHuAuto(isAuto)
    MessageManager.SendPlayingData("req_send_hu_auto", {IsAuto = isAuto})
end

function M:ReqUserVoice(bytes, samples, channels)
    local base64str = FunctionUtil.BytesToBase64String(bytes)
    local voice_data = {VoiceByte = base64str, Samples = samples, Channels = channels}
    self.req_voice_data = voice_data
    MessageManager.SendPlayingData("req_user_voice", voice_data)
end

function M:ReqTerminationRoom()
    MessageManager.SendPlayingData("req_termination_room")
end

function M:ReqTerminationVote(IsAgree)
    MessageManager.SendPlayingData("req_termination_vote", {IsAgree = IsAgree})
end


function M:ReqExitRoom()
    MessageManager.SendPlayingData("req_exit_room")
end

--[[
    发牌完成后发送
]]
function M:ReqActionPrepare()
    MessageManager.SendPlayingData("req_action_prepare")
end

function M:ReqSendGangAuto(IsAuto)
    MessageManager.SendPlayingData("req_send_gang_auto", {IsAuto = IsAuto})
end

function M:ReqAuthSwitch(IsAuthNorth)
    MessageManager.SendPlayingData("req_auth_switch", {IsAuthNorth = IsAuthNorth})
end

function M:ReqAuthPullYou(IsAuthYou)
    MessageManager.SendPlayingData("req_auth_switch", {IsAuthYou = IsAuthYou})
end

--指令战--------------------------------------------------------------------
function M:ReqCommandGameConfirm()
    MessageManager.SendPlayingData("req_command_game_confirm")
end

--换牌
function M:ReqCommandGameChangeCards(IndexList)
    MessageManager.SendPlayingData("req_command_game_change_cards",{IndexList = IndexList})
end

--出牌
function M:ReqCommandGameUseCard(CardIndex,ToUserID,ToCategory,ToCardIndex)
    MessageManager.SendPlayingData("req_command_game_use_card",{CardIndex = CardIndex,ToUserID = ToUserID,ToCategory = ToCategory,ToCardIndex = ToCardIndex})
end

--其他玩家的听牌信息
function M:ReqCommandGameOtherTingInfo()
    MessageManager.SendPlayingData("req_command_game_other_ting_info")
end

--请求指令战牌局log数据
function M:ReqCommandGameEventLog(HandRecordNum)
    MessageManager.SendPlayingData("req_command_game_event_log",{HandRecordNum = HandRecordNum})
end

--信誉系统是否勾选摸切
function M:ReqAutoDiscard(isMoqie)
    MessageManager.SendPlayingData("req_auto_discard",{AutoDiscard = isMoqie})
end

-- AK二人麻将 确认攻防方的动画播放完毕后通知服务器
function M:ReqAkStageBPrepare()
    MessageManager.SendPlayingData("req_ak_stage_b_prepare")
end

--自建賽優化，是否宣告不聽牌
function M:ReqDeclareTingOperate(IsDeclareNotTing)
    MessageManager.SendPlayingData("req_declare_ting_operate",{IsDeclareNotTing = IsDeclareNotTing})
end

function M:ReqSeventeenGameChoose(choose_cards, is_confirm)
    if next(choose_cards) == nil then
        choose_cards = nil
    end
    MessageManager.SendPlayingData("req_seventeen_game_choose",{ choose_cards = choose_cards, is_confirm = is_confirm })
end

--客户端判断鼠标异常作弊通知服务器
function M:ReqMouseAbnormal()
    MessageManager.SendPlayingData("req_mouse_abnormal")
end


--血流请求换牌
function M:ReqBleedingGameSwap(swap_cards)
    MessageManager.SendPlayingData("req_bleeding_game_swap",{swap_cards = swap_cards})
end

--请求退出房间
function M:ReqOutLeaveRoom()
    MessageManager.SendPlayingData("req_out_leave_room")
end

--endregion

--[[
    游戏还未开始、或者游戏缓存消息还未取完
]]
function M:IsCacheMsg()
    if not self.isRecvMsg then
        return true
    end
    if not self.cache_msg_queue:IsEmpty() then
        return true
    end
    return false
end

function M:CheckMsg(data)
    if data.room_id ~= nil and data.room_id ~= self.room_id then
        logError("CheckMsg error room_id:%s, %s, data:%s", data.room_id, self.room_id, TableUtil.ToString(data))
        return false
    end

    return true
end

function M:GetCacheMsg()
    return self.cache_msg_queue:DeQueue()
end

function M:ClearCacheMsg()
    if self.cache_msg_queue ~= nil then
        self.cache_msg_queue:ClearAll()
    end
end

function M:GetShienceType()
    return GameParam.ShienceType
end

function M:SetShienceType(shience_type)
    GameParam.ShienceType = shience_type
    csharp.PlayerPrefs.SetInt(PrefsKey.GAME_SHIELD_SET, shience_type)
    --修改当前的设置
    local str = csharp.PlayerPrefs.GetString(PrefsKey.GAME_SHIELD_CFG,"")
    if str == "" then
        return
    end
    local tb = Json.decode(str)
    if tb == nil then
        return
    end
    local flag = true
    if shience_type == EMjShienceType.Default then
        flag = false
    end
    for k,v in pairs(tb.setting or {}) do
        tb.setting[k] = flag
    end
    local str2 = Json.encode(tb)
    csharp.PlayerPrefs.SetString(PrefsKey.GAME_SHIELD_CFG,str2)
end

function M:SaveSlienceSet(id,flag)
    local str = csharp.PlayerPrefs.GetString(PrefsKey.GAME_SHIELD_CFG,"")
    if str == "" then
        return
    end
    id = tostring(id)
    local tb = Json.decode(str)
    tb.setting[id] = flag
    local str = Json.encode(tb)
    csharp.PlayerPrefs.SetString(PrefsKey.GAME_SHIELD_CFG,str)
end

function M:CheckIsSlience(id)
    if id == nil then
        return false
    end
    id = tostring(id)
    local str = csharp.PlayerPrefs.GetString(PrefsKey.GAME_SHIELD_CFG,"")
    if str == "" then
        return
    end
    local tb = Json.decode(str)
    if tb.setting and tb.setting[id] ~= nil then
        return tb.setting[id]
    end
    return false
end

function M:GetSlienceSetRoomId()
    local str = csharp.PlayerPrefs.GetString(PrefsKey.GAME_SHIELD_CFG,"")
    if str == "" then
        return 
    end
    local tb = Json.decode(str)
    return tb.room_id
end

function M:InitSlienceData(id,players,my_user_id)
    if id == nil then
        return
    end
    local cfg = {
        room_id = id,
        setting = {[0] = true}
    }
    local def_set = false
    if GameParam.ShienceType == EMjShienceType.DoShield then
        def_set = true
    end
    for _,v in pairs(players or {}) do
        local user_id = v.player_data.user.user_id
        if user_id and user_id ~= my_user_id then
            cfg.setting[user_id] = def_set
        end
    end
    local str = Json.encode(cfg)
    csharp.PlayerPrefs.SetString(PrefsKey.GAME_SHIELD_CFG,str)
end

function M:SetRoomEndTips(tips)
    self.room_end_tips = tips
end

function M:GetRoomEndTips()
    return self.room_end_tips
end

function M:ClearRoomEndTips()
    self.room_end_tips = nil
end

function M:PushSendTimes(time)
    if #self.cache_send_times >= 10 then
        table.remove(self.cache_send_times,1)
        table.insert(self.cache_send_times,time)
    else
        table.insert(self.cache_send_times,time)
    end
end

function M:GetCacheSendTime()
    return self.cache_send_times
end

function M:GetSendTimeCD()
    return self.send_time_cd
end

function M:SetSendTimeCD(time)
    self.send_time_cd = time
end

function M:GetSeventeenSelectCardData()
    return self.seventeenSelectCardData
end

function M:SetIgnoreSeventeenNotTingTips(isIgnore)
    self.isIgnoreSeventeenNotTingTips = isIgnore
end

function M:IsIgnoreSeventeenNotTingTips()
    return self.isIgnoreSeventeenNotTingTips
end

---------------------------------RSP-----------------------------------------------------------
function S2C.rsp_out_leave_room()
    Event.Brocast(NetEvt.rsp_out_leave_room)
end

function S2C.rsp_declare_ting_operate(ret_data)
    Event.Brocast(NetEvt.rsp_declare_ting_operate)
end

function S2C.rsp_command_game_event_log(ret_data)
    local hand_record_num = ret_data.data.Data[1].hand_record_num
    if hand_record_num then
        if _instance.directive_logs[hand_record_num] == nil then
            _instance.directive_logs[hand_record_num] = {}
        end
    end
    _instance.directive_logs[hand_record_num] = ret_data.data.Data
    Event.Brocast(NetEvt.rsp_command_game_event_log,hand_record_num,ret_data.data.Data)
end

function S2C.rsp_user_prepare(data)
end

--对应req_game_action
function S2C.rsp_game_action(data)
    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    if GameModules.CheckErrorCodeOK(data.data.code) then
        Event.Brocast(NetEvt.rsp_game_action, true)
    else
        Event.Brocast(NetEvt.rsp_game_action, false)
    end
end

function S2C.rsp_send_symbol(data)
    Event.Brocast(NetEvt.rsp_send_symbol, data.data)
end

function S2C.rsp_send_hu_auto(data)
    log("the back data is %s",TableUtil.ToString(data))
    Event.Brocast(NetEvt.rsp_send_hu_auto, data.data)
end

function S2C.cmd_online_state(data)
    Event.Brocast(NetEvt.cmd_online_state, data.data)
end

--[[
    GM指令返回
]]
function S2C.rsp_get_pai_shan(data)
    Event.Brocast(NetEvt.rsp_get_pai_shan, data.data)
end


function S2C.rsp_user_voice(proto_data)
    log("rsp_user_voice %s", proto_data.data.Code)
    if proto_data.data.Code == 0 then
        Event.Brocast(NetEvt.rsp_user_voice, _instance.req_voice_data)
        _instance.req_voice_data = nil
    end
end

function S2C.rsp_termination_room(proto_data)
    Event.Brocast(NetEvt.rsp_termination_room, proto_data.data)
end

function S2C.rsp_termination_vote(proto_data)
    Event.Brocast(NetEvt.rsp_termination_vote, proto_data.data)
end

function S2C.rsp_action_prepare(proto_data)
end

function S2C.cmd_user_prepare(proto_data)
    Event.Brocast(NetEvt.cmd_user_prepare, proto_data.data)
end

function S2C.rsp_send_gang_auto(proto_data)
    Event.Brocast(NetEvt.rsp_send_gang_auto, proto_data.data)
end

function S2C.rsp_auth_switch(proto_data)
    Event.Brocast(NetEvt.rsp_auth_switch, proto_data.data)
end

function S2C.rsp_exit_room(proto_data) 

end

---指令战RSP
function S2C.rsp_command_game_confirm(proto_data)
    log('the rsp_command_game_confirm is %s',TableUtil.ToString(proto_data))
    Event.Brocast(NetEvt.rsp_command_game_confirm, proto_data.data)
end

function S2C.rsp_command_game_change_cards(proto_data)
    Event.Brocast(NetEvt.rsp_command_game_change_cards,true,proto_data.data)
end

function S2C.rsp_command_game_other_ting_info(proto_data)
    Event.Brocast(NetEvt.rsp_command_game_other_ting_info,proto_data.data)
end

function S2C.rsp_command_game_use_card(proto_data)
    Event.Brocast(NetEvt.rsp_command_game_use_card,proto_data.data)
end

function S2C.rsp_seventeen_game_choose(proto_data)
    local self = _instance
    local data = proto_data.data

    if self.seventeenSelectCardData then
        self.seventeenSelectCardData.choose_info = FunctionUtil.IsLuaNil(data.choose_info) and {} or data.choose_info
        self.seventeenSelectCardData.confirm_choose = data.is_confirm
    end
    Event.Brocast(NetEvt.rsp_seventeen_game_choose, data)
end

function S2C.rsp_bleeding_game_swap(proto_data)
    Event.Brocast(NetEvt.rsp_bleeding_game_swap, proto_data.data)
end

function S2C.cmd_kai_lizhi_ting_brc(proto_data)

    Event.Brocast(NetEvt.cmd_kai_lizhi_ting_brc,proto_data.data)
end

---------------------------------S2C-----------------------------------------------------------
local msg_delay_time = 1

function S2C.cmd_command_game_event_log(proto_data)

    if _instance.directive_logs == nil then
      _instance.directive_logs = {}
    end
    local hand_record_num = proto_data.data.hand_record_num
    if hand_record_num then
        if _instance.directive_logs[hand_record_num] == nil then
            _instance.directive_logs[hand_record_num] = {}
        end
        table.insert(_instance.directive_logs[hand_record_num],proto_data.data)
    end
    Event.Brocast(NetEvt.cmd_command_game_event_log,proto_data.data)
end



function S2C.cmd_enter_room(data)
    log("收到进入房间的协议")
    log("Enter------------------------------>>>>")
    local self = _instance
    self:ClearCacheMsg();
    local enter_room_data = data.data
    local currProceType = GameModules.ProceMgr:GetCurrProceType();
    local curProce = GameModules.ProceMgr:GetCurrProce()
    if currProceType == EProceStateType.NormalRoom or currProceType == EProceStateType.ReplayRoom or currProceType == EProceStateType.Hall then--处理正在转场 被拉回牌桌
        local cmds = {};
        local funcs = {};
        local func2 = function ( ... )
            
            GameModules.ModelMgr:GetModel(EModelType.Room):ReqReconnect()
        end
        local options = GameModules.ProceMgr:GetCurrProce().options;
        local viewDef = nil;
        local viewParams = nil;
        if  curProce.isLoading == true then
             local func1 = function ( ... )
                if options ~= nil then
                    viewDef = options.viewDef;
                    viewParams = options.viewParams;
                end
                GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams)
            end
            if currProceType ~= EProceStateType.Hall then
                table.insert(funcs,func1);
                table.insert(cmds,options);

                table.insert(funcs,func2);
                table.insert(cmds,enter_room_data);
            else
                table.insert(funcs,func2);
                table.insert(cmds,enter_room_data);
            end
            GameModules.ProceMgr:SetWaitExcuteCMD(funcs,cmds);
            Event.Brocast(NetEvt.s2c_cmd_enter_room_notify, data.data)
            return;
        else
            if currProceType == EProceStateType.ReplayRoom then--在牌谱中 要拉出来
                if options ~= nil then
                    viewDef = options.viewDef;
                    viewParams = options.viewParams;
                end
                if CommonHelper.IsWatchingWindow() ~= true then
                    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams)
                else
                    Event.Brocast(InternalEvt.forceCloseVideoPanel);
                end
                table.insert(funcs,func2);
                table.insert(cmds,enter_room_data);
                GameModules.ProceMgr:SetWaitExcuteCMD(funcs,cmds);
                return;
            end
        end
    end
    self.enter_room_data = data.data
    -- 本桌类型只来自 tables；切房时清理，场外下一轮不能覆盖本桌结算。
    self.purgatoryRoomInfo = nil
    if self.enter_room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        local handStatus = self.enter_room_data.hand_status
        if not FunctionUtil.IsLuaNil(handStatus) then
            self.purgatoryRoomInfo = handStatus.purgatory_room_info
        end
    end
    self.isRecvMsg = false
    self.room_id = data.room_id

    --缓存当前对局bgm
    local myUserid = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    for _, player in ipairs(enter_room_data.players) do
        if player.user.user_id == myUserid then
            ---@type HallDiyDesignModel
            local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
            hallDiyDesignModel:ReSetPlayRankBGM(player.user.game_music_id,player.user.rand_game_music_model,player.user.rand_game_music_ids)
            break
        end
    end
    
    local is_reconnect = enter_room_data.is_reconnect
    if is_reconnect then
        local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
        local hand_status = enter_room_data.hand_status
        --hand_status 为空标识牌局还未开始
        if not FunctionUtil.IsLuaNil(hand_status) then
            if FunctionUtil.IsLuaNil(hand_status.dices) then
                logError("hand_status dices is nil")
                hand_status.dices = {3, 5}
            end
            --还原 cmd_game_start 信息
            local cmd_game_start = {}
            cmd_game_start.dealer_pos = hand_status.dealer_pos
            cmd_game_start.dices = hand_status.dices
            cmd_game_start.bao_pai_card = hand_status.bao_pai_list[1] or 0
            cmd_game_start.quan_feng = hand_status.quan_feng
            cmd_game_start.chang_ci = hand_status.chang_ci
            cmd_game_start.ben_chang_num = hand_status.ben_chang_num
            cmd_game_start.li_zhi_bang_num = hand_status.li_zhi_bang_num
            cmd_game_start.hand_record_num = hand_status.hand_record_num
            cmd_game_start.dong_pos = hand_status.dong_pos
            cmd_game_start.remain_out_card_round = hand_status.remain_out_card_round
            cmd_game_start.hand_cards_sha_256 = hand_status.hand_cards_sha_256
            cmd_game_start.purgatory_room_info = hand_status.purgatory_room_info

            log("the hand_status is %s",TableUtil.ToString(hand_status))

            --清空当前的指令log信息
            self:CleanDirectiveLogData(hand_status.hand_record_num)
            --指令战(场地卡信息)
            if hand_status.command_game_info and #hand_status.command_game_info > 0 then
                cmd_game_start.command_game_info = {[1] = {}}
                cmd_game_start.command_game_info[1].pre_cards = hand_status.command_game_info[1].pre_cards
                cmd_game_start.command_game_info[1].show_gang_bao_card = hand_status.command_game_info[1].show_gang_bao_card
                if self.enter_room_data.options then
                    cmd_game_start.command_game_info[1].fang_fu_type = self.enter_room_data.options.fang_fu_type
                end
            else
                cmd_game_start.command_game_info = {[1] = {}}
            end
            local user_info_list = {}
            cmd_game_start.user_info_list = user_info_list
            for _, player in ipairs(enter_room_data.players) do
                local cm_info = {[1] = {}}
                if player.command_game_info and player.command_game_info[1] then
                    cm_info[1].hand_cards_num = player.command_game_info[1].hand_cards_num
                    cm_info[1].to_effect_unknown_cards_num = player.command_game_info[1].to_effect_unknown_cards_num
                    cm_info[1].to_effect_cards = player.command_game_info[1].to_effect_cards
                    cm_info[1].effect_cards =  player.command_game_info[1].effect_cards
                    cm_info[1].supply_cards_num = player.command_game_info[1].supply_cards_num
                    cm_info[1].to_effect_unknown_cards = player.command_game_info[1].to_effect_unknown_cards
                else
                    cm_info = nil
                end

                user_info_list[_] = {user_id = player.user.user_id, hand_points = player.hand_chips,command_game_info = cm_info}
                if player.user.user_id == my_user_id then
                    cmd_game_start.hand_cards = player.hand_cards
                    cmd_game_start.purgatory_deck_cards = player.purgatory_deck_cards
                end
                --服务器是用0开始 -1为没有
                player.li_zhi_pos = player.li_zhi_pos + 1
                if player.xuan_ting_pos then
                    player.xuan_ting_pos = player.xuan_ting_pos + 1
                end
            end
            self.game_start_data = cmd_game_start
            local nowRoomId = string.format("%s_%s_%s_%s",self.room_id,self.game_start_data.quan_feng,self.game_start_data.chang_ci,self.game_start_data.ben_chang_num)
            if self.game_end_roomId == nowRoomId then--如果正在结算发生重连 不需要重复处理
                return;
            end
            if not FunctionUtil.IsLuaNil(enter_room_data.game_end_data) then--标记结算
                self:SetGameEndRoomId(true);
            else
                self:ClearGameEndRoomId()
            end
            --杠宝牌信息（去掉第一个宝牌信息）
            local gang_bao_cards = {}
            for i = 2, #hand_status.bao_pai_list do
                gang_bao_cards[i - 1] = hand_status.bao_pai_list[i]
            end
            self.gang_bao = {cards = gang_bao_cards}
        end
    else
        self.isIgnoreSeventeenNotTingTips = false
    end
    self:FixVersionRoomPlayerData(data.data)
    local is_office_matching_show = false
    --官方赛， 需要等匹配界面关闭才进入
    local options = enter_room_data.options
    if options.game_play == EnumDefine.GamePlayType.Match and options.match_type == EnumDefine.MatchType.Full then
        if enter_room_data.options.player_count == 3 then
            is_office_matching_show = UIHelper.IsViewShow(UIViewDef.OfficeMatching3P) or UIHelper.IsViewShow(UIViewDef.TournamentOfficeDetail)
        else
            is_office_matching_show = UIHelper.IsViewShow(UIViewDef.OfficeMatching) or UIHelper.IsViewShow(UIViewDef.TournamentOfficeDetail)
        end
    end
    
    if options.match_type == EnumDefine.MatchType.GrandPrix then
        CommonHelper.GameFlowLog("table_enter_grandprix_reconnect");
    end

    if options.game_mode == EnumDefine.GameModeType.Seventeen then
        if is_reconnect then
            local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

            for _, player in ipairs(enter_room_data.players) do
                if player.user.user_id == my_user_id then
                    self.seventeenSelectCardData = {
                        choose_card_pool = FunctionUtil.IsLuaNil(player.choose_card_pool) and {} or player.choose_card_pool,
                        out_card_pool = FunctionUtil.IsLuaNil(player.out_card_pool) and {} or player.out_card_pool,
                        choose_cards = FunctionUtil.IsLuaNil(player.choose_cards) and {} or player.choose_cards,
                        choose_info = FunctionUtil.IsLuaNil(player.choose_info) and {} or player.choose_info,
                        confirm_choose = player.confirm_choose,
                        choose_fixed_time = player.choose_fixed_time,
                    }

                    if not FunctionUtil.IsLuaNil(enter_room_data.hand_status) and enter_room_data.hand_status.is_choose_cards_end then
                        self.game_start_data.hand_cards = FunctionUtil.IsLuaNil(player.out_card_pool) and {} or player.out_card_pool
                    end

                    break
                end
            end
        end
    end
    self.enter_room_data = data.data
    -- 记忆麻将没有 cmd_memory_reconnect；登录重连时直接使用 cmd_enter_room 携带的 memory_game_info 预先恢复玩法快照。
    -- room_end == true 表示这局记忆麻将（对应的房间）在客户端离线期间已经正常结束，服务端只是把这条
    -- 迟到的重连数据补发过来，不能再把玩家拉回牌桌——否则牌桌里既没有快照也不会再有任何协议触发退出，
    -- 玩家会一直卡在空牌桌出不去。
    local memoryGameInfo = not FunctionUtil.IsLuaNil(enter_room_data.hand_status) and enter_room_data.hand_status.memory_game_info
    local isMemoryMahjongRoomEnded = options
        and options.game_mode == EnumDefine.GameModeType.MemoryMahjong
        and memoryGameInfo
        and memoryGameInfo.room_end == true
    if is_reconnect and options and options.game_mode == EnumDefine.GameModeType.MemoryMahjong and not isMemoryMahjongRoomEnded then
        local memoryMahjongModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
        memoryMahjongModel:ApplyEnterRoomReconnect(self.enter_room_data)
    end
    Event.Brocast(NetEvt.s2c_cmd_enter_room, data.data)

    if isMemoryMahjongRoomEnded then
        -- 房间已经结束，不拉入房间；不 ChangeProce，让登录流程按正常路径继续走到大厅。
    elseif is_reconnect and GameModules.ProceMgr:GetCurrProceType() ==  EProceStateType.NormalRoom then
        --直接在Proce里面处理，防止资源卸载了
    else
        if not is_office_matching_show then
            GameModules.ProceMgr:ChangeProce(EProceStateType.NormalRoom)
        end
    end

    self.enter_room_data = data.data
    if self.enter_room_data.options.game_play == EnumDefine.GamePlayType.Rank then
        local userid = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
        local key = string.format("%s_%s", last_join_stage_key, userid)
        local stage_data = {
            player_count = self.enter_room_data.options.player_count,
            round = self.enter_room_data.options.round,
            stage_type = self.enter_room_data.options.stage_type,
        }
        csharp.PlayerPrefs.SetString(key, Json.encode(stage_data))
    end

    --进入房间埋点
    local isFreeDom = false
    local curGamePlay = self.enter_room_data.options.game_play
    if curGamePlay == EnumDefine.GamePlayType.Rank then
        if self.enter_room_data.options.player_count == 4 then
            CommonHelper.GameFlowLog("aciton_rankedmatch_gaming_4p")
        else
            CommonHelper.GameFlowLog("aciton_rankedmatch_gaming_3p")
        end
    elseif curGamePlay == EnumDefine.GamePlayType.Seventeen then
        CommonHelper.GameFlowLog("aciton_casualgame_gaming_17")
        isFreeDom = true
    elseif curGamePlay == EnumDefine.GamePlayType.LeisureTaiWan then
        CommonHelper.GameFlowLog("aciton_casualgame_gaming_16")
        isFreeDom = true
    elseif curGamePlay == EnumDefine.GamePlayType.OneRoundFight or curGamePlay == EnumDefine.GamePlayType.OneRoundFightLobby then
        CommonHelper.GameFlowLog("aciton_casualgame_gaming_1round")
        isFreeDom = true
    elseif curGamePlay == EnumDefine.GamePlayType.LeisureDirectiveWar then
        CommonHelper.GameFlowLog("aciton_casualgame_gaming_commendchallenge")
        isFreeDom = true
    elseif curGamePlay == EnumDefine.GamePlayType.LeisureQingYiSeTrial then
        CommonHelper.GameFlowLog("aciton_casualgame_gaming_chinistuchallenge")
        isFreeDom = true
    elseif curGamePlay == EnumDefine.GamePlayType.Match then
        CommonHelper.GameFlowLog("aciton_casualgame_gaming_tournament")
        isFreeDom = true
    end
    if isFreeDom then
        CommonHelper.GameFlowLog("aciton_casualgame_gaming_all")
    end
end

--[[
    banker, dice1, dice2,
]]
function S2C.cmd_game_start(data)
    local self = _instance
    self:ClearGameEndRoomId()
    if not self:CheckMsg(data) then
        return
    end
    self.game_start_data = data.data
    if self.enter_room_data and self.enter_room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self.purgatoryRoomInfo = self.game_start_data.purgatory_room_info
    end

    if self.enter_room_data then
        self.enter_room_data.options.room_left_time = self.game_start_data.room_left_time
    end

    self.cache_send_times = {}
    self.send_time_cd = 5
    -- self.game_start_data.show_gang_bao_card = {1,2}
    self.isRecvMsg = false
    Event.Brocast(NetEvt.s2c_cmd_game_start, data.data)
end

--[[
    摸牌
]]
function S2C.cmd_send_current_action(data)
    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_send_current_action, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_send_current_action, data.data)
    end
end

--[[
    广播别人摸牌
]]
function S2C.cmd_in_card_brc(data)
    local self = _instance
    if not self:CheckMsg(data) then
        return
    end

    log("开始补牌 %s",TableUtil.ToString(data.data))
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_in_card_brc, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_in_card_brc, data.data)
    end
end

function S2C.cmd_game_action_brc(data)

    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_game_action_brc, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_game_action_brc, data.data)
    end
end

--[[
    广播玩家出牌后其他玩家可以进行的操作
]]
function S2C.cmd_send_other_action(data)
    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_send_other_action, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_send_other_action, data.data)
    end 
end

--[[
广播杠宝牌列表
]]
function S2C.cmd_gang_bao_brc(data)
    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    self.gang_bao = data.data
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_gang_bao_brc, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_gang_bao_brc, data.data)
    end
end

function S2C.cmd_li_zhi_brc(data)

    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_li_zhi_brc, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_li_zhi_brc, data.data)
    end
end

function S2C.cmd_user_zhen_ting(proto_data)
    local self = _instance
    if not self:CheckMsg(proto_data) then
        return
    end

    local data = proto_data.data

    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_user_zhen_ting, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_user_zhen_ting, proto_data.data)
    end
end

--[[
    单局有限结束
]]
function S2C.cmd_game_end(data)
    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    GameModules.ModelMgr:GetModel(EModelType.ReviewGuide):CheckLeisureYimanGuide(self.room_id, self.enter_room_data, data.data)
    self:SetGameEndRoomId();
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_game_end, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_game_end, data.data)
    end
end

--[[
    终局游戏结束
]]
function S2C.cmd_room_end(data)
    local self = _instance
    if not self:CheckMsg(data) then
        return
    end
    self:SetGameEndRoomId()
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_room_end, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_room_end, data.data)
    end
end

function S2C.cmd_ting_brc(data)

    log("收到听牌 信息 %s",TableUtil.ToString(data.data))

    local self = _instance
    if not self:CheckMsg(data) then
        return
    end

    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_ting_brc, data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_ting_brc, data.data)
    end
end

--[[
    Type:1,表情，2语言
    SymbolID,
    UserID
]]
function S2C.cmd_send_symbol(data)
    Event.Brocast(NetEvt.cmd_send_symbol, data.data)
end

--挂机
function S2C.cmd_table_hosting(data)
    Event.Brocast(NetEvt.cmd_table_hosting, data.data)
end

--挂机
function S2C.cmd_auto_discard_tips(data)
    Event.Brocast(NetEvt.cmd_auto_discard_tips, data.data)
end

--弃赛
function S2C.cmd_user_quit(data)
    Event.Brocast(NetEvt.cmd_user_quit, data.data)
end


function S2C.cmd_termination_result(proto_data)
    Event.Brocast(NetEvt.cmd_termination_result, proto_data.data)
end

function S2C.cmd_user_voice(proto_data)
    Event.Brocast(NetEvt.cmd_user_voice, proto_data.data)
end

function S2C.cmd_show_termination(proto_data)
    Event.Brocast(NetEvt.cmd_show_termination, proto_data.data)
end


function S2C.cmd_toward_end(proto_data)
    Event.Brocast(NetEvt.cmd_toward_end, proto_data.data)
end

function S2C.cmd_room_pause(proto_data)
    Event.Brocast(NetEvt.cmd_room_pause, proto_data.data)
end

function S2C.cmd_user_show(proto_data)
    Event.Brocast(NetEvt.cmd_user_show, proto_data.data)
end

function S2C.cmd_command_game_confirm_done(proto_data)
    Event.Brocast(NetEvt.cmd_command_game_confirm_done,proto_data.data)
end

function S2C.cmd_command_game_change_cards_done(proto_data)
    log("换卡准备完成。。。。。。%s",TableUtil.ToString(proto_data))
    Event.Brocast(NetEvt.cmd_command_game_change_cards_done,proto_data.data)
end


function S2C.cmd_command_game_use_card(proto_data)
   Event.Brocast(NetEvt.cmd_command_game_use_card,proto_data.data)
end


function S2C.cmd_opening_bu_hua(proto_data)
    local self = _instance
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_opening_bu_hua, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_opening_bu_hua,proto_data.data)
    end
end

function S2C.cmd_xuan_gao_ting(proto_data)
    local self = _instance
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_xuan_gao_ting, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_xuan_gao_ting,proto_data.data)
    end
end

function S2C.cmd_uno_xuan_gao_ting(proto_data)
    local self = _instance
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_uno_xuan_gao_ting, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_uno_xuan_gao_ting,proto_data.data)
    end
end


function S2C.cmd_ak_xuan_gao_ting(proto_data)
    local self = _instance
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_ak_xuan_gao_ting, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_ak_xuan_gao_ting,proto_data.data)
    end
end

function S2C.cmd_user_guo_shui(proto_data)
    
    local self = _instance
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_user_guo_shui, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_user_guo_shui,proto_data.data)
    end
end

function S2C.cmd_stage_change(proto_data)
    Event.Brocast(NetEvt.cmd_stage_change, proto_data.data)
end

function S2C.cmd_guess_card_start(proto_data)
    Event.Brocast(NetEvt.cmd_guess_card_start, proto_data.data)
end

function S2C.cmd_ak_round_change(proto_data)
    Event.Brocast(NetEvt.cmd_ak_round_change, proto_data.data)
end

function S2C.cmd_seventeen_choose_start(proto_data)
    local self = _instance
    local data = proto_data.data
    self.seventeenSelectCardData = {
        choose_card_pool = data.choose_card_pool,
        out_card_pool = {},
        choose_cards = {},
        choose_info = {},
        confirm_choose = false,
        choose_fixed_time = data.choose_fixed_time,
    }
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_seventeen_choose_start, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_seventeen_choose_start,proto_data.data)
    end
end

function S2C.cmd_seventeen_choose_end(proto_data)
    local self = _instance
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_seventeen_choose_end, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_seventeen_choose_end,proto_data.data)
    end
end

function S2C.cmd_out_card_ban(proto_data)
    Event.Brocast(NetEvt.cmd_out_card_ban,proto_data.data)
end

function S2C.cmd_action_start(proto_data)
    Event.Brocast(NetEvt.cmd_action_start,proto_data.data)
end

function S2C.cmd_out_card_flag(proto_data)
    Event.Brocast(NetEvt.cmd_out_card_flag,proto_data.data)
end

function S2C.cmd_declare_ting_operate(proto_data)
    --广播宣告是否听牌
    Event.Brocast(NetEvt.cmd_declare_ting_operate,proto_data.data)
end

--血流玩法 换牌开始
function S2C.cmd_bleeding_swap_start(proto_data)
    local self = _instance
    if self ~= nil and self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            Event.Brocast(NetEvt.cmd_bleeding_swap_start, proto_data.data)
        end)
    else
        Event.Brocast(NetEvt.cmd_bleeding_swap_start,proto_data.data)
    end
end

--血流玩法 换牌结束
function S2C.cmd_bleeding_swap_end(proto_data)
    local data = proto_data.data
    -- local swap_out_cards = data.swap_out_cards
    -- local swap_in_cards = data.swap_in_cards
    Event.Brocast(NetEvt.cmd_bleeding_swap_end,data)
end

--血流玩法 胡牌log
function S2C.cmd_bleeding_hu_info_brc(proto_data)
    local origin_data = proto_data.data
    local data = {
        hu_users      = origin_data.hu_users,      --胡牌的人
        hu_type       = origin_data.hu_type,       -- 0--吃糊，1-自摸
        chong_user_id = origin_data.chong_user_id, --放铳的人
        profit_list   = origin_data.profit_list,   --收益信息
        out_list      = origin_data.out_list,      --淘汰的人
    }
    Event.Brocast(NetEvt.cmd_bleeding_hu_info_brc,data)
end

--血流玩法 立直撤回
function S2C.cmd_bleeding_li_zhi_revoke_brc(proto_data)

    Event.Brocast(NetEvt.cmd_bleeding_li_zhi_revoke_brc,proto_data.data)
end

-- 逃杀和牌广播使用标准房间过滤和加载缓存，保持独立事件。
---@param message {room_id: string, data: CMDPurgatoryHuInfoBrc}
function S2C.cmd_purgatory_hu_info_brc(message)
    local self = _instance
    if not self:CheckMsg(message) then
        return
    end
    if self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            if self:CheckMsg(message) then
                Event.Brocast(NetEvt.cmd_purgatory_hu_info_brc, message.data)
            end
        end)
    else
        Event.Brocast(NetEvt.cmd_purgatory_hu_info_brc, message.data)
    end
end

-- 逃杀立直撤回广播不能绕过牌桌消息的缓存时序。
---@param message {room_id: string, data: CMDPurgatoryLiZhiRevokeBrc}
function S2C.cmd_purgatory_li_zhi_revoke_brc(message)
    local self = _instance
    if not self:CheckMsg(message) then
        return
    end
    if self:IsCacheMsg() then
        self.cache_msg_queue:EnQueue(function()
            if self:CheckMsg(message) then
                Event.Brocast(NetEvt.cmd_purgatory_li_zhi_revoke_brc, message.data)
            end
        end)
    else
        Event.Brocast(NetEvt.cmd_purgatory_li_zhi_revoke_brc, message.data)
    end
end

MessageManager.RegistCMDPlaying(S2C)

return M
