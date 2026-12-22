local EGameCmptType = {
    Oper = "ProceStates/Game/Components/OperComponent",
    ReplayOper = "ProceStates/Game/Components/ReplayOperComponent",
    Closeup = "ProceStates/Game/Components/CloseupComponent",
    ActionTips = "ProceStates/Game/Components/ActionTipsComponent",
    DealCard = "ProceStates/Game/Components/DealCardComponent",
    ShowAction = "ProceStates/Game/Components/ShowActionComponent",
    Replay = "ProceStates/Game/Components/ReplayComponent",
    AutoSound = "ProceStates/Game/Components/AutoSoundComponent",
    GameGuide = "ProceStates/Game/Components/GameGuideComponent",
    GuideOper = "ProceStates/Game/Components/GuideOperComponent",
    GuideTip = "ProceStates/Game/Components/GuideTipsComponent",
    CameraEffect = "ProceStates/Game/Components/CameraEffectComponent"
}

--compoent相关的事件
--Closeup
-- 震屏
InternalEvt.CMD_SHAKE_CAMERA = "CMD_SHAKE_CAMERA"
--开局后显示宝牌动画
InternalEvt.on_show_baopai_camera_anim = "on_show_baopai_camera_anim"
InternalEvt.hide_operate_btn = "hide_operate_btn"
InternalEvt.baopai_anim_done = "baopai_anim_done"

--DealCard
--发牌结束
InternalEvt.on_deal_end = "on_deal_end"
--InternalEvt.fan_bao_pai = "fan_bao_pai"

--ShowAction
--播放碰的动画
InternalEvt.show_dice_anim = "show_dice_anim"
InternalEvt.show_action_peng = "show_action_peng"
InternalEvt.show_action_chi = "show_action_chi"
InternalEvt.show_action_minggang = "show_action_minggang"
InternalEvt.show_action_bugang = "show_action_bugang"
InternalEvt.show_action_angang = "show_action_angang"
InternalEvt.show_action_zimo = "show_action_zimo"
InternalEvt.show_action_chihu = "show_action_chihu"
InternalEvt.show_action_pull_north = "show_action_pull_north"
--通过 action_brc消息里面的actionType为gameend,一般为九种九牌等
InternalEvt.show_action_game_end = "show_action_game_end"
--摸牌动画
InternalEvt.show_action_draw_card = "show_action_draw_card"
--出牌表现(如果带有立直，需要立直棒表现)
InternalEvt.show_action_outcard = "show_action_outcard"
--单局结算
InternalEvt.show_game_end = "show_game_end"
--终局结算
InternalEvt.show_room_end = "show_room_end"
--自己操作的提示(显示在操作的麻将子上, 一般是别人出牌后)
InternalEvt.show_oper_tips_in_mjtile = "show_oper_tips_in_mjtile"
--直接摆放立直棒
InternalEvt.create_lizhibang = "create_lizhibang"
--当局结算的表现播放完成(Replay模式下回继续播放下一局)
InternalEvt.on_game_end_action_over = "on_game_end_action_over"
InternalEvt.on_office_match_end = "on_office_match_end"
InternalEvt.on_grandprix_match_end = "on_grandprix_match_end"
InternalEvt.show_action_kai_li_zhi = "show_action_kai_li_zhi"
InternalEvt.back_log_table = "back_log_table" --牌谱（回到牌桌内）

--ActionTips
--通知组件检测操作(由桌子发起，然后由具体的组件去判断ActionTipsComponent)
--InternalEvt.start_check_action = "start_check_action"
--当前玩家操作后的提示信息(包括庄家开局、摸牌、吃、碰、杠)
InternalEvt.recv_current_action_tips = "recv_current_action_tips"
--其他玩家出牌后，当前玩家收到的操作提示
InternalEvt.recv_other_action_tips = "recv_other_action_tips"
--杠牌后翻开宝牌指示牌
InternalEvt.action_gang_bao_pai_brc = "action_gang_bao_pai_brc"
InternalEvt.action_lizhi_brc = "action_lizhi_brc"
InternalEvt.on_out_card = "on_out_card"
--cmd_game_action_brc消息处理结束
InternalEvt.on_do_action_end = "on_do_action_end"

--OperCompoent
--更新听牌信息（选择出牌的时候tips需要用到）
InternalEvt.update_ting_info = "update_ting_info"
--选择立直后的出牌
InternalEvt.on_lizhi_select_out_card = "on_lizhi_select_out_card"
--当前选中的牌更新
InternalEvt.on_update_select_card = "on_update_select_card"
--当前玩家理牌后
InternalEvt.on_player_sort_card = "on_player_sort_card"
--发牌后
--InternalEvt.on_draw_card = "on_draw_card"
--自動模切中，不允許自己手動出牌
InternalEvt.wait_auto_moqie_ing = "wait_auto_moqie_ing"

--ReplayComponent
--更換局
InternalEvt.replay_change_round_idx = "replay_change_round_idx"
InternalEvt.replay_auto_playing = "replay_auto_playing"
InternalEvt.replay_play_forward = "replay_play_forward"
InternalEvt.replay_play_back = "replay_play_back"
InternalEvt.replay_play_in_end = "replay_play_in_end"
--sha256
InternalEvt.update_sha_code = "update_sha_code"
InternalEvt.update_card_encode = "update_card_encode"
InternalEvt.shacode_play_update = "shacode_play_update"
-----
InternalEvt.game_refresh_zhuyi = "replay_refresh_zhuyi"

--观战下的实时播放模式
InternalEvt.replay_play_in_real_time = "replay_play_in_real_time"

--AutoSound 回看快进的时候需要禁用掉音效
InternalEvt.disable_auto_sound = "disable_auto_sound"

--对应cmd_user_show消息，数据处理后，再抛此消息给UI处理
InternalEvt.on_update_user_show = "on_update_user_show"

--指令战相关
InternalEvt.show_action_directive_out_card = "show_action_directive_out_card"
InternalEvt.directive_out_card = "directive_out_card"--使用卡牌
InternalEvt.directive_check_card = "directive_check_card"--查看牌
InternalEvt.directive_cancel_check_card = "directive_hide_card"--取消查看
InternalEvt.on_directive_select_out_card = "on_directive_select_out_card"--指令战进入立直模切之后

--牌谱切巡，完成
InternalEvt.replay_change_round_done = "replay_change_round_done"
-- 向听更新
InternalEvt.replay_change_xiangting = "replay_change_xiangting"
--AI牌谱loadfinish
InternalEvt.replay_analyze_overwrite = "replay_analyze_overwrite"

InternalEvt.play_yiman_card_effect = "play_yiman_card_effect"
InternalEvt.start_play_yiman = "start_play_yiman"
InternalEvt.end_play_yiman = "end_play_yiman"
InternalEvt.play_yimaneffect_by_event = "play_yimaneffect_by_event"
InternalEvt.on_result_view_open = "on_result_view_open"

InternalEvt.show_action_bu_hua = "show_action_bu_hua"
InternalEvt.show_action_qiang_hua_hu = "show_action_qiang_hua_hu"

--刷新役满特效
InternalEvt.on_refresh_yiman_after_action = "on_refresh_yiman_after_action"

--台湾
InternalEvt.on_xuangao_ting_select_out_card = "on_xuangao_ting_select_out_card"

--修改宝牌显示设置
InternalEvt.on_update_baopaidisplay_set = "on_update_baopaidisplay_set"
--修改听牌显示设置
InternalEvt.on_update_tingpai_display_set = "on_update_tingpai_display_set"
--修改小白无役提升设置
InternalEvt.on_update_wuyi_display_set = "on_update_wuyi_display_set"

--AK二人麻将
InternalEvt.on_ak_xuangao_ting_select_out_card = "on_ak_xuangao_ting_select_out_card"
InternalEvt.on_ak_guess_card_select = "on_ak_guess_card_select"

--悠悠麻将
InternalEvt.show_action_pull_you = "show_action_pull_you"
InternalEvt.on_youyou_xuangao_ting_select_out_card = "on_youyou_xuangao_ting_select_out_card"

InternalEvt.update_seventeen_hand_cards_page_btn = "update_seventeen_hand_cards_page_btn"

InternalEvt.player_play_action_done = "player_play_action_done"


return EGameCmptType

