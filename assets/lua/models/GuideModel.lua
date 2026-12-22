--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/23 11:50:56
    Comment: 引導管理
]]
---@class GuideModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.on_guide_start                    = "on_guide_start"
InternalEvt.on_guide_end                      = "on_guide_end"
InternalEvt.guide_next_test                   = "guide_next_test"
InternalEvt.guide_click_ting                  = "guide_click_ting"
InternalEvt.guide_out_card                    = "guide_out_card"
InternalEvt.on_guide_show_baopai_camera_anim  = "on_guide_show_baopai_camera_anim"
InternalEvt.on_guide_show_paishan_camera_anim = "on_guide_show_paishan_camera_anim"
InternalEvt.trigger_guide_event               = "trigger_guide_event"
InternalEvt.on_guide_cd_timer_out             = "on_guide_cd_timer_out"
--引导传出的事件
InternalEvt.on_guide_click_event = "on_guide_click_event"
--传入引导的事件
InternalEvt.on_guide_notice_event = "on_guide_notice_event"
--中途退出
InternalEvt.on_stu_guide_exit        = "on_stu_guide_exit"
InternalEvt.on_guide_close_game_menu = "on_guide_close_game_menu"
--背包预览按钮点击
InternalEvt.on_bagpack_guide_click = "on_bagpack_guide_click"
InternalEvt.on_guide_trigger_end = "on_guide_trigger_end"
InternalEvt.promotion_close_callback = "promotion_close_callback"
InternalEvt.selectGameFavor          = "selectGameFavor"

--[[
    引导分为4个类型
    1.播放视频.
    2.对话框介绍(包括命名)
    3.教学
    4.功能介绍

    引导UI分为4个界面
    1.GuideDialogView对话框类型
    2.GuideMask 遮罩类型
    3.GuideName 起名
    4.CommonConfirm 通用提示框
    5.GuideChoose 选择框
]]

local game_start_data_1 = {
    
    dealer_pos = 3,
    hand_cards = {35,35,35,7,8,9,18,19,24,24,65,129,129,41},
    quan_feng = 49,
    li_zhi_bang_num = 0,
    ting_list = {},
    ben_chang_num = 0,
    hand_cards_sha_256 = "000",
    bao_pai_card = 20,
    dices = {5,1},
    user_info_list = {
        {
            user_id = 114408529,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
        {
            user_id = 317540761,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
        {
            user_id = 111045477,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
        {
            user_id = 413617111,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
    },
    chang_ci = 1
}

local game_start_data_2 = {
        dealer_pos = 0,
        hand_cards = {35,35,6,6,6,8,8,18,19,49,65,129,129},
        quan_feng = 49,
        li_zhi_bang_num = 0,
        ting_list = {},
        ben_chang_num = 0,
        hand_cards_sha_256 = "000",
        bao_pai_card = 37,  --已经修改
        dices = {5,1},
        user_info_list = {
            {
                user_id = 317540761,
                is_exist_shao_ji = false,
                luck_score = 0,
                hand_points = 25000,
            },
            {
                user_id = 111045477,
                is_exist_shao_ji = false,
                luck_score = 0,
                hand_points = 25000,
            },
            {
                user_id = 413617111,
                is_exist_shao_ji = false,
                luck_score = 0,
                hand_points = 25000,
            },
            {
                user_id = 114408529,
                is_exist_shao_ji = false,
                luck_score = 0,
                hand_points = 25000,
            },
        },
        chang_ci = 1
}

local game_start_data_3 = {
    dealer_pos = 1,
    hand_cards = {38,38,38,7,8,9,22,23,65,65,97,97,97},
    quan_feng = 49,
    li_zhi_bang_num = 0,
    ting_list = {{ is_wu_yi= true,ting_card = 21,left_num = 4},{ is_wu_yi= true,ting_card = 24,left_num = 4}},
    ben_chang_num = 0,
    hand_cards_sha_256 = "000",
    bao_pai_card = 2,--已修改
    dices = {5,1},
    user_info_list = {
        {
            user_id = 317540761,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 23400,
        },
        {
            user_id = 111045477,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 24200,
        },
        {
            user_id = 413617111,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 24200,
        },
        {
            user_id = 114408529,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 28200,
        },
    },
    chang_ci = 2
}

local game_start_data_4 = {
    dealer_pos = 2,
    hand_cards = {35,36,37,37,38,4,6,8,19,20,25,97,129,65},
    quan_feng = 49,
    li_zhi_bang_num = 0,
    ting_list = {},
    ben_chang_num = 0,
    hand_cards_sha_256 = "000",
    bao_pai_card = 35, --已经修改
    dices = {5,1},
    user_info_list = {
        {
            user_id = 317540761,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 23400,
        },
        {
            user_id = 111045477,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 21000,
        },
        {
            user_id = 413617111,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 24200,
        },
        {
            user_id = 114408529,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 31400,
        },
    },
    chang_ci = 3
}

--做个大牌
local game_start_data_5 = {
    dealer_pos = 3,
    hand_cards = { 33,38,39,41,1,1,1,2,3,24,25,65,97,97},
    quan_feng = 49,
    li_zhi_bang_num = 0,
    ting_list = {},
    ben_chang_num = 0,
    hand_cards_sha_256 = "000",
    bao_pai_card = 39, --已经修改
    dices = {5,1},
    user_info_list = {
        {
            user_id = 317540761,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
        {
            user_id = 111045477,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
        {
            user_id = 413617111,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
        {
            user_id = 114408529,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 25000,
        },
    },
    chang_ci = 1
}

local GuideUIType = {
    Dialog = 1,
    Mask = 2,
    Name = 3,
    Confirm = 4,
    Choose = 5,
    Game = 6,
    TeachChoose = 7,
    PracticePreparationAnim = 8,
    GuideDir = 9,
}
local table_data_list = {
    {
        --自家出牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },   
    {
        -- 1- 9 巡
        --下家摸牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 113,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --下家出牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 113,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 41,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --对家出牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 41,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --上家摸牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 65,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --上家出牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --第二巡
        --自家摸牌 4筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 4,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --自家出牌 六万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 38,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --下家摸牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 129,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --下家出牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 8条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 24,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --对家出牌 8条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 24,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --上家摸牌 1万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 33,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
    
        --上家出牌 1万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 33,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --第三巡
        --自家摸牌 5筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 5,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --自家出牌 一万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 33,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --下家摸牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 129,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --下家出牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 六万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 38,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --对家出牌 六万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 38,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    
    {
        --上家摸牌 1条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 17,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --上家出牌 1条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 17,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --第四巡
        --自家摸牌 6筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 6,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --自家出牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --下家摸牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 145,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --下家出牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 145,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 8万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 40,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --对家出牌 8万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 40,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --上家摸牌 1条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 17,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --上家出牌 1条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 17,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --第五巡
        --自家摸牌 9筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 9,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --自家出牌 8条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 24,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --下家摸牌 1万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 33,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --下家出牌 1万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 33,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 1条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 17,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --对家出牌 1条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 17,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --上家摸牌 8条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 24,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --上家出牌 8条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 24,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --第六巡
        --自家摸牌 9筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 9,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --自家出牌 七万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 39,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --下家摸牌 5条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 21,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --下家出牌 5条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 21,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 9条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 25,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --对家出牌 9条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --上家摸牌 西
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 81,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --上家出牌 西
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 81,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --第七巡
        --自家摸牌 3索
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 19,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --自家出牌 一万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --下家摸牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 97,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --下家出牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 二万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 34,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --对家出牌 二万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 34,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --上家摸牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 113,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --上家出牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 113,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --第八巡
        --自家摸牌 东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 49,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --自家出牌 九万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 41,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    }, 
    {
        --下家摸牌 二万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 34,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --下家出牌 二万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 34,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --对家摸牌 东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 49,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --对家出牌 东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 49,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },  
    {
        --上家摸牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 145,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true    
    },
    {
        --上家出牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 145,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },
}



local guide_stage999_config = {
    {
        --右侧菜单可进行角色切换
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "roleNewSelect",
        content = "GUIDE_CHARACTER_1_1",
        pos = {x = -1294,y = 283.65 },
        size = {x = 928,y = 1638},
        btype = 7,
        target = "RC/RoleList/ScrollView"
    },
    {
        --右侧菜单可进行角色切换
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "roleNewSelect",
        content = "GUIDE_CHARACTER_1_2",
        pos = {x = -1294,y = 283.65 },
        size = {x = 928,y = 1638},
        btype = 7,
        target = "RC/RoleList/ScrollView"
    },
}

local guide_stage1001_config = {
    {
        --点击养成按钮进入养成
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "roleCult",
        content = "GUIDE_CHARACTER_2",
        pos = {x = -1294,y = 637 },
        size = {x = 928,y = 1638},
        target = "NormalRoot/PersonalRoot/ChargingTab/YuChengBtn"
    },
}

local guide_stage1003_config = {
    {
        --点击养成按钮进入养成
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "roleNickNameEditor",
        content = "GUIDE_CHARACTER_2",
        pos = {x = -1294,y = 637 },
        size = {x = 928,y = 1638},
        target = "LC/LEFT/RoleNameInfo"
    },
}
local guide_stage1009_config = {
    {
        --点击养成按钮进入养成
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "roleCult",
        content = "GUIDE_CHARACTER_2",
        pos = {x = -1294,y = 637 },
        size = {x = 928,y = 1638},
        target = "NormalRoot/PersonalRoot/ChargingTab/YuChengBtn"
    },
}

local guide_stage1005_config =
{
    {
        --队长试炼引导
        guide_type = 1,
        ui_type = GuideUIType.Game,
        role_show = false,
        style = 19,
        guide_target = "taskListArea",
        content = "NEWCAPTAIN_GUDIE_DORA_1",
        pos = {x = -1294,y = 637 },
        size = {x = 928,y = 1638},
        btype = 11,
        target = "Right/TaskList"
    },
    {
        --队长试炼引导
        guide_type = 1,
        ui_type = GuideUIType.Game,
        role_show = false,
        style = 19,
        guide_target = "chapterListArea",
        content = "NEWCAPTAIN_GUDIE_DORA_2",
        pos = {x = -1294,y = 637 },
        size = {x = 928,y = 1638},
        btype = 12,
        target = "LeftBottom/ChapterPanel/Image"
    },
}

local guide_stage1007_config = {
    {
        --点击养成按钮进入养成
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "addCPU",
        content = "GUIDE_CHARACTER_2",
        pos = {x = -1294,y = 637 },
        size = {x = 928,y = 1638},
        target = "RT/RTAnim/BtnLayout/AddCPUBtn"
    },
}

---抽卡的放这里

local guide_stage2001_config = {
    {
        show_new_tag = false,
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        wait = 0.5,
        guide_target = "banking",
        pos = {x = -831,y = 452},
        size = {x = 0,y = 0},
        target = "AnimRoot/LB/BankingIcon"
    },
    {
        show_new_tag = false,
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        wait = 0.5,
        guide_target = "welfare",
        pos = {x = -831,y = 452},
        size = {x = 0,y = 0},
        target = "AnimRoot/LT/LTROOT/LeftBar/MenuList/Viewport/MenuContent/MenuItem_4/Header"
    },
}
---引导麻将术语馆
local guide_stage2062_config={
    {
        show_new_tag = false,
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "setEnter",
        pos = {x = -831,y = 452},
        size = {x = 809,y = 1638},
        target = "ChildView/LPanel/LB/BtnRoot/MenuBtn",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "helpTips",
        content = "",
        role_show = false,
        wait = 1,
        pos = {x = -831,y = 452},
        size = {x = 809,y = 1638},
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        --guide_target = "stuBtn",
        guide_target = "glossaryBtn",
        role_show = false,
        wait = 0.5,
        content = "",
        target = "AnimRoot/CanvasGroup/rect/Viewport/Content/btnLayout/btnLayout2/MahjongGlossaryBtn",
    },

}

-- --在线队长助手引导
local guide_stage2063_config = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "customerTips",
        content = "ASSISTANT_GUIDE_1",
        role_show = false,
        wait = 1,
        btype = 14,
        bpos = {x = 525,y = -98},
     
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "fAQSelect",
        role_show = false,
        wait = 0.5,
        content = "ASSISTANT_GUIDE_2",
        btype = 3, 
        bpos = {x = 15, y = -165},
        Execute = true,
    },
    {
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "chatTips",
        content = "ASSISTANT_GUIDE_3",
        role_show = false,
        btype = 8, 
        wait = 1,
        bpos = {x = 528, y = -31}
    },
}

local skip_baopai_aim = {
    [4] = true,
    [7] = true 
}

--入境
local stage_1 = {
    {
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300101",
        cache_start = { type = 1, stage = 1},
        delay_close = true,
        active_log = 1,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 1},
    },
}

--命名
local stage_2 = {
    {
        ui_type = GuideUIType.Name,
        cache_start = { type = 1, stage = 2},
        active_log = 2,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 2},
    },
}

--欢迎回到天和市
local stage_3 = {
    {
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300103",
        cache_start = { type = 1, stage = 3},
        delay_close = true,
        active_log = 3,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 3},
    },
}

--做选择
local stage_4 = {
    {
        ui_type = GuideUIType.TeachChoose,
        cache_start = { type = 1, stage = 4},
        active_log = 4,
    },
}

--麻雀社
local stage_5 = {
    {
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300105",
        cache_start = { type = 1, stage = 5},
        delay_close = true,
        active_log = 5,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 5},
    },
}

--基础教学
local stage_6 = {
    {
        --进去牌桌
        guide_type = 4,
        ui_type = GuideUIType.Game,
        set_game_start_data ={data = game_start_data_1} ,
        not_in_table_run = true,
        auto = true,
        show_new_tag = false,
        active_log = 6,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 4,
        auto = true,
        cache_start = { type = 1, stage = 6},
    },
    {
        --欢迎来到麻将一番街，在成为真正的雀士之前，我们先来进行关于麻将的规则教学吧！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,

        content = "guide_new_study_6001",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        show_new_tag = false,
        show_exit_btn = true,
    },
    {
        --麻将，是一种4个人在一起对战的传统棋牌桌游；\n通过麻将牌的组合来分出胜负。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,

        content = "guide_new_study_6002",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        show_new_tag = false,
        show_exit_btn = true,
    },
    {
        --接下来我们来了解下麻将的组成
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,
        content = "guide_new_study_6003",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        show_new_tag = false,
        show_exit_btn = true,
    },
    {
        --立直麻将有34种牌 \n 每种4张，合计136张文本说明2：34种牌可以分为：数牌、字牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 22,
        content = "guide_new_study_6005",
        in_pos = { card = 65,index = 1},
        point_step = 1,

    },
    {
        --数牌，即牌本身具有数字含义，并且可以按照数字大小进行排序。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 26,
        content = "guide_new_study_6007",
        in_pos = { card = 65,index = 1},
        point_step = 1,
    },
    {
        --根据花色，我们可以将数牌再划分为：万子、筒子、索子
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 23,
        content = "guide_new_study_6007",
        in_pos = { card = 65,index = 1},
        point_step = 1,
    },
    {
        --万子与其他的数牌有所不同！是按照汉字的 1~9进行排序的！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 24,
        content = "guide_new_study_6015",
        in_pos = { card = 65,index = 1},
        point_step = 1,
    },
    {
        --这个是1索噢！和其他的索子不太一样呢！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 25,
        content = "guide_new_study_6017",
        in_pos = { card = 65,index = 1},
        point_step = 1,
    },
    {
        --字牌，可以理解为牌面上有一个汉字的牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 27,
        content = "guide_new_study_6018",
        in_pos = { card = 65,index = 1},
        point_step = 1,
        concentrated = {
            width = 340,
            height = 200,
            in_pos = {card = 65,index = 1},
            offset = {x = 105,y = 0}
        }
    },
    {
        --字牌，可以理解为牌面上有一个汉字的牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 28,
        content = "guide_new_study_6020",
        in_pos = { card = 65,index = 1},
        point_step = 1,
        concentrated = {
            width = 340,
            height = 200,
            in_pos = {card = 65,index = 1},
            offset = {x = 105,y = 0}
        }
    },
    {
        --通过这些麻将牌我们可以做出一些组合！如：刻子、顺子、对子。\n这可是很重要的事情！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,
        content = "guide_new_study_6023",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        show_new_tag = false,
        show_exit_btn = true,
    },
    {    
        --刻子：完全相同的3张牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 3,
        inner = 2,
        content = "GUIDE_PLAY_STEP_4",
        pos = {x = 110,y = 0},
        in_pos = {card = 35,index = 2},
   
        -- light = {35,35,35},
        point_step = 3,
        concentrated = {
            width = 340,
            height = 200,
            in_pos = {card = 35,index = 2},
            offset = {x = 105,y = 0}
        }
    },
    {
        --顺子：有花色的序数牌3张组合成顺序的数字
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 3,
        inner = 1,
        content = "GUIDE_PLAY_STEP_3",
        pos = {x = 10,y = 0},
        in_pos = {card = 8,index = 1},
        -- light = {7,8,9},
        -- unlight = {35,35,35},
        point_step = 2,
        concentrated = {
            width = 340,
            height = 200,
            in_pos = {card = 8,index = 1},
            offset = {x = 0,y = 0}
        }
    },
    {    
        -- 对子：完全相同的2张牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 3,
        inner = 3,
        content = "GUIDE_PLAY_STEP_5",
        pos = {x = 60,y = 0},
        in_pos = {card = 24,index = 2},
        ctpos = {x = -110,y = 204},
        -- unlight = {7,8,9},
        -- light = {24,24},
        point_step = 4,
        concentrated = {
            width = 230,
            height = 200,
            in_pos = {card = 24,index = 1},
            offset = {x = 50,y = 0}
        }
    },
    {
        --了解了这些，我们就对麻雀有了基础的认识！\n然后，我们再来了解下整个牌局是怎样进行的吧！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,
        content = "guide_new_study_6024",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        show_new_tag = false,
        show_exit_btn = true,
        -- unlight = {24,24},
    },

    {
        --每场牌局开始时，每人都会摸到13张牌来构成自己的手牌。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 8,
        content = "guide_new_study_6025",
        show_new_tag = false,
        show_exit_btn = true,
    },

    {
        --然后按照座次顺序轮流摸入一张牌、打出一张牌，保持手牌在13张。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 8,
        content = "guide_new_study_6027",
        show_new_tag = false,
        show_exit_btn = true,
    },
    {    
        --现在我们摸到了这张9万，我们双击它把它打出去吧。
        guide_type = 2, --同时有UI，出发有实际操作触发
        ui_type = GuideUIType.Game,
        style = 5,
        content = "guide_new_study_6028",
        card = 41,
        -- light = {41},
        in_pos = {card = 41,index = 1},
        error_tips = {

            [35] = "guide_new_study_6030",
            [7] = "guide_new_study_6030",
            [8] = "guide_new_study_6030",
            [9] = "guide_new_study_6030",
            [18] = "guide_new_study_6030",
            [19] = "guide_new_study_6030",
            [24] = "guide_new_study_6030",
            [65] = "guide_new_study_6030",
            [129] = "guide_new_study_6030",

        }
    },
    {    
        --自己打出一张牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        -- unlight = {41},
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 41,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4,
    },
    {
        --很好！接下来就是其他玩家的摸牌与打牌了。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 8,
        content = "guide_new_study_6029",
        show_new_tag = false,
        show_exit_btn = true,
    },
    {
        --下家摸牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 5,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4,
    },
    {    
        --下家出牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 5,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
     
    },
    {
        --对家摸牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 18,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4
    },
    {    
        --对家出牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 18,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --其他玩家摸一张牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 33,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4,
    },
    {    
        --自己打出一张牌 一万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 33,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4

    },
    {
        --自己摸入一张发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 129,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true
    },
    {    
        --就是这样。通过一系列的摸牌和打牌，让手牌加上摸上来的牌、或者是其他人的出来的牌，一共14张牌组成一个牌型，来获得胜利——也就是和牌。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,
        role_src = "guide_img_duola_02",
        content = "guide_new_study_6031",
        name = "GUIDE_STYLE_TITLE_1"
    },
    {    
        --通常情况下，当自己的手牌形成了4个（顺子或者刻子）+1个对子!，就形成了组成和牌的牌型了~和牌基本公式：n X AAA + m X ABC +DD
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 6,
        content = "GUIDE_PLAY_STEP_10",
        in_pos = { card = 65,index = 1},
        point_step = 6,
    },
    {    
        -- 和牌类型需要14张牌，但我们通常手里只会有13张牌，此时差1张牌和牌的情况我们称之为听牌，听牌是和牌前的必要步骤。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 7,
        content = "GUIDE_PLAY_STEP_11",
        in_pos = { card = 65,index = 1},
        point_step = 7,
    },
    {    
        -- 现在打出哪张牌，我们即可以达成听牌？
        guide_type = 2, --同时有UI，出发有实际操作触发
        ui_type = GuideUIType.Game,
        style = 8,
        error = 9,
        content = "GUIDE_PLAY_STEP_12",
        errror_content = "GUIDE_PLAY_STEP_13",
        card = 65,
        is_ask = true, --询问
        wait = 0.4,
        left_card = 35,
        error_tips = {
            [35] = "guide_new_study_6032",
            [7] = "guide_new_study_6033",
            [8] = "guide_new_study_6033",
            [9] = "guide_new_study_6033",
            [18] = "guide_new_study_6033",
            [19] = "guide_new_study_6033",
            [24] = "guide_new_study_6034",
            [129] = "guide_new_study_6032",
        }
    },
    {    
        --自己打出一张牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4,

    },
    ---开始听牌
    {    
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "show_ting_tips_after_out_card",
        data = {ting_list = {{ is_wu_yi= false,ting_card = 17,left_num = 4},{ is_wu_yi= false,ting_card = 20,left_num = 4}}},
        auto = true,
        wait = 0.4
    },
    {   
        -- 正确！听牌啦，点击查看按钮，显示您和牌所需的牌
        guide_type = 5, --同时有UI，出发有实际操作触发
        ui_type = GuideUIType.Game,
        style = 17,
        content = "GUIDE_PLAY_STEP_14",
        pos = {x = 834,y = -297},
        target = "RightBottom/TingTipsBtn",
        trigger_next = true,
        close_type = 4
    },
    {   
        -- 听牌啦，现在只要其他玩家打出或者自摸到这张牌即可以和牌！
        guide_type = 1, --同时有UI，出发有实际操作触发
        ui_type = GuideUIType.Game,
        style = 20,
        content = "GUIDE_PLAY_STEP_15",
        ting_card = { { ting_card = 17,card_num = 4},{ting_card = 20,card_num = 3}},
    },
    {
        --下家摸牌：三条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 19,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4,
        
    },
    {
        --下家出牌：三条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 19,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --对家摸牌：九筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 9,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4
    },
    {
        --对家出牌：九筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 9,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data =  {user_id = 413617111,in_card = 20,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 20,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    --荣和
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {7},oper_fixed_time = 0,out_card = 65,user_id = 114408529},
        auto = true,
        wait = 0.1
    },
    {   
        -- 有人打出了和牌所需要的牌！现在可以和牌啦！点击按钮即可和牌！
        guide_type = 2, --同时有UI，出发有实际操作触发
        ui_type = GuideUIType.Game,
        style = 11,
        content = "GUIDE_PLAY_STEP_16",
        action = 7,
        target = "OperBtnList/Nodes/Hu"
    },
    {
        --荣和胡牌结束
        guide_type = 3,
        show_new_tag = false,
        show_exit_btn = false,
        show_progress = false,
        mask = true,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_end",
        data = {
            user_id = 114408529,
            end_type = 0,
            zhong_liu_info = {},
            win_info = {
                {
                    user_id = 114408529,
                    all_fu = 50,
                    all_point = 2400,
                    user_cards = {35,35,35,7,8,9,18,19,24,24,129,129,129},
                    all_fang_num = 1,
                    hu_card = 20,
                    is_big_hu = false,
                    bash_points = 320,
                    fang_info = {
                        {
                            fang_type = 8,
                            fang_num = 1
                        }
                    },
                    luck_score = 0,
                },
            },
            user_profit = {
                {
                    li_zhi_profit = 0,
                    user_id = 317540761,
                    is_bao_pai = false,
                    point_profit = 0
                },
                {
                    li_zhi_profit = 0,
                    user_id = 111045477,
                    is_bao_pai = false,
                    point_profit = 0
                },
                {
                    li_zhi_profit = 0,
                    user_id = 413617111,
                    is_bao_pai = false,
                    point_profit = -2400
                },
                {
                    li_zhi_profit = 0,
                    user_id = 114408529,
                    is_bao_pai = false,
                    point_profit = 2400
                }
            }
        },
        auto = true,
        wait = 1,
    },
    {
        --房间结束
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_room_end",
        mask = true,
        data = {
            user_data = {
                [1] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = 474,
                    user_id = 114408529,
                    pt_value = 0,
                    point_num = 27400,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
                [2] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = 50,
                    user_id = 317540761,
                    pt_value = 0,
                    point_num = 25000,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
                [3] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = -10,
                    score = -150,
                    user_id = 111045477,
                    pt_value = 0,
                    point_num = 25000,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
                [4] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = -374,
                    user_id = 413617111,
                    pt_value = 0,
                    point_num = 22600,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
            },
        }
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        mask = true,
        wait = 2,
        auto = true,
    },
    {
        --单局结算展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 1,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        mask = true,
        auto = true,
    },
    {
        --分数展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 2
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        mask = true,
        auto = true,
    },
    {
        --最终结算展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 3,
        make_point = "guide_welcome_tutorial1_result_display",
        cache_end = { type = 2, stage = 6},
    }
}

--抽卡铺垫
local stage_7 = {
    {
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300107",
        cache_start = { type = 1, stage = 7},
        delay_close = true,
        active_log = 7,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 7},
    },
    
}

--抽卡引导
local stage_8 = {
    {
        ui_type = GuideUIType.Mask,
        --引导抽卡界面1
        guide_mask_type = 2,
        open_view = UIViewDef.Hall,
        guide_target = "guideGachaBtn",
        cache_start = { type = 1, stage = 8},
        active_log = 8,
    },
    {
        ui_type = GuideUIType.Mask,
        --引导抽卡界面2
        guide_mask_type = 2,
        guide_target = "oneDrawBtn",
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 8},
    },
}


--进阶教学铺垫
local stage_9 = {
    {
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300109",
        cache_start = { type = 1, stage = 9},
        delay_close = true,
        active_log = 9,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 9},
    },
}

--进阶教学 1
local stage_10 = {
    
    {
        --进入牌桌
        guide_type = 4,
        ui_type = GuideUIType.Game,
        set_game_start_data = {data = game_start_data_2},
        not_in_table_run = true,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 4,
        auto = true,
        make_point = "guide_welcome_tutorial2_display",
        cache_start = { type = 1, stage = 10},
        active_log = 10,
    },
    {    
        --对哦，好像还没给你好好介绍一下这个麻将桌的基础功能~现在一起来看看吧~
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {
        {
            role = 10001,
            pos = {x = 476,y = 50},
            size = {x = 925,y = 1871}
        }},
        dir = 2, --方向 1 左边，2右边
        role = 10001,
        content = "guide_new_study_10001",
        show_new_tag = false,
        show_exit_btn = true,
        show_progress = true,
    },
    {    
        --东一局表示现在是东风场的第一局，当前的场风牌为东风
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_23",
        target = "MjSceneRoot/InfoBg/RoundTxt",
        focus = 1,
        arrow_pos = {x = 0, y = 20 },
        point_step = 8,
    },
    {    
        --东风局一共有4小局哦！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_24",
        target = "MjSceneRoot/InfoBg/RoundTxt",
        focus = 1,
        arrow_pos = {x = 0, y = 20 }
    },
    {    
        --54表示剩余牌数，当剩余为0时，本局游戏就结束了
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_25",
        target = "MjSceneRoot/InfoBg/LeftNumTxt",
        focus = 2,
        arrow_pos = {x = 0, y = 20 },
        point_step = 9,
    },
    {    
        --35000是我们目前有的筹码数
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_25_1",
        target = "MjSceneRoot/LightTipsRoot/LightTipsOwner/ScoreTxt (1)",
        focus = 3,
        arrow_pos = {x = 0, y = 20 }
    },
    {
        -- -南表示玩家当前的自风牌位南风
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_26",
        target = "table_middle/seat_indicate_root/SetFormer",
        focus = 4,
        arrow_pos = {x = 0, y = 30 },
        point_step = 10,
    },
    {
        --拉进牌山镜头
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "on_guide_show_paishan_camera_anim",
        data = { flag = true},
        wait = 1,
        auto = true,
        show_new_tag = false,
        show_exit_btn = false,
    },
    {
        --场上的牌堆称之为牌山，我们的手牌都是从牌山中摸取的哦！
        --拉镜头，暂时没有处理
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_27",
        focus = 0,
        pai_shan_pos = true,
        point_step = 11,
    },
    {
        --拉进宝牌镜头
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "on_guide_show_baopai_camera_anim",
        data = { flag = true},
        wait = 1,
        auto = true,
        show_new_tag = false,
        show_exit_btn = false,
    },
    {
        --牌山上翻过来的牌我们称之为宝牌指示牌，这张牌的顺序下一张牌为本局的包牌，和牌时包含尽可能多的宝牌会有额外的点数哦！（翻过来的牌为2万，所谓本场宝牌为3万，宝牌在手牌中会有闪烁表示）
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_28",
        focus = 0,
        bao_pai_pos = true,
        point_step = 12
    },
    {
        --恢复正常镜头
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "on_guide_show_baopai_camera_anim",
        data = { flag = false},
        wait = 1,
        auto = true,
        show_new_tag = false,
        show_exit_btn = true,
    },
    {    
        --下家出牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
     
    },
    {
        --对家摸牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 113,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4,
    },
    {    
        --对家出牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 113,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
     
    },
    {
        --上家摸牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 97,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4,
    },
    {    
        --上家出牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
     
    },
    {
        --自己摸牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 113,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4,
    },
    --展示倒计时
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        style = 0,
        event_name = "show_oper_cd_time",
        data = {bool = true,oper_fixed_time = 20 ,oper_var_time = 5},
        auto = true
    },
    {
        --请在倒计时结束前打一张手牌！试一试发出刚摸到的牌吧
        --对局开始
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "guide_new_study_10002",
        card = 113,
        target = "AddCDNode/CDNode/Offset/CDTxt",
        cd = true,
        point_step = 13,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        style = 0,
        event_name = "show_oper_cd_time",
        data = {bool = false,oper_fixed_time = 0 ,oper_var_time = 0},
        auto = true,
    },
    {
        --出牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 113,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4,
    },
    {
        --倒计时结束都没有打牌的话，就会自动打出刚刚摸到的牌，不仅很危险而且还会影响其他玩家的体验哦……
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,
        content = "guide_new_study_10003",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        time_out_run = true,
    },
    {
        --下家摸牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 129,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true
    },
    {
        --下家出牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --碰操作提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {5},oper_fixed_time = 0,out_card = 129,user_id = 413617111},
        auto = true,
        wait = 0.1,
    },
    {
        --有人打出了一张与你手牌中对子相同的牌，可以选择碰将牌碰过来哦！来试试吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_30",
        focus = 0,
        out_pos = {card = 129,index = 1,user_id = 317540761 },
        action = 5,
        point = "OperBtnList/Nodes/Peng/Peng",
        point_step = 14,
        offset = {x = 0,y = 20},
    },
    {
        --碰完
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 114408529,action = 5,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {5,12},group_cards = {129,129}},
        auto = true,
        wait = 0.4,
    },
    {
        --碰牌之后需要打出1张不要的牌！打出这张东或南吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "guide_new_study_10004",
        focus = 0,
        in_pos = {card = 49,index = 1},
        card = 49,--东
        card2 = 65,--南
        error_tips = {
            [35] = "guide_new_study_10005",
            [6] = "guide_new_study_10005",
            [8] = "guide_new_study_10005",
            [18] = "guide_new_study_10005",
            [19] = "guide_new_study_10005",
        },
        mark_flag = true,--记录这次出什么牌
    },
    {
        --选择：出东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        out_flag_run = 49,
        data = {user_id = 114408529,action = 11,card = 49,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --选择：出南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        out_flag_run = 65,
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --下家摸牌 1筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 1,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true
    },
    {
        -- 下家出牌 1筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 1,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --对家摸牌 西
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 81,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true
    },
    {
        -- 对家出牌 西
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 81,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --上家摸牌 四条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 20,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true
    },
    {
        -- 上家出牌 四条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 20,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {

        --吃操作提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {2},oper_fixed_time = 0,out_card = 7,user_id = 114408529},
        auto = true,
        wait = 0.1,

       
    },
    {
        --当你前一个人打出一张与你手中2张牌可以组成顺子的牌，你就可以选择吃，将牌组成顺子吃过来！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_32",
        focus = 0,
        out_pos = {card = 20,index = 1,user_id = 413617111},
        point = "OperBtnList/Nodes/Chi/Chi",
        action = 2,
        point_step = 15,
        offset = {x = 0,y = 20},
    },
    {
        --吃
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 114408529,action = 2,card = 20,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {},group_cards = {18,19}},
        auto = true,
        wait = 0.4,     
        show_progress = true,
    },
    {
         --选择：出东 ,后剩下南，这时候引导出南
        --吃牌之后同样可以打出一张不要的牌
        guide_type = 2,
        ui_type = GuideUIType.Game,
        out_flag_run = 49,
        style = 5,
        content = "guide_new_study_10006_2",
        focus = 0,
        event_name = "",
        card = 65,
        in_pos = {card = 65,index = 1},
        error_tips = {
            [35] = "guide_new_study_10007_2",
            [6] = "guide_new_study_10007_2",
            [8] = "guide_new_study_10007_2",
            [18] = "guide_new_study_10007_2",
            [19] = "guide_new_study_10007_2",
        },
    },
    {
       --选择：出南,后剩下东，这时候引导出东
       --吃牌之后同样可以打出一张不要的牌
        guide_type = 2,
        ui_type = GuideUIType.Game,
        out_flag_run = 65,
        style = 5,
        content = "guide_new_study_10006_1",
        focus = 0,
        event_name = "",
        card = 49,
        in_pos = {card = 49,index = 1},
        error_tips = {
            [35] = "guide_new_study_10007_1",
            [6] = "guide_new_study_10007_1",
            [8] = "guide_new_study_10007_1",
            [18] = "guide_new_study_10007_1",
            [19] = "guide_new_study_10007_1",
        },
    },
    {
        --选择：出东 ,后剩下南，这时候引导出南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        out_flag_run = 49,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --选择：出南,后剩下东，这时候引导出东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        out_flag_run = 65,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 49,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --下家摸牌  中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 145,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        -- 下家出牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 145,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --对家摸牌  6筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 6,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        -- 对家出牌 6筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 6,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --杠提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {6},oper_fixed_time = 0,out_card = 7,user_id = 114408529},
        auto = true,
        wait = 0.1,
    },
    {
        --有人打出了一张与你手牌中刻子相同的牌，可以选择杠将牌杠过来！这种杠称为明杠
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 30,
        content = "GUIDE_PLAY_STEP_34",
        action = 6,
        focus = 0,
        ctpos = {x = 100,y = -169,z = 0},
        out_pos = {card = 6,index = 1,user_id = 111045477},
        point = "OperBtnList/Nodes/Gang/Gang",
        font_size = 28,
        point_step = 16,
        offset = {x = 0,y = 20}
    },
    {
        --杠
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 114408529,action = 6,card = 6,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {},group_cards = {6,6,6}},
        auto = true,
        wait = 1 ,
    },
    --杠宝牌
    {
        guide_type = 3,
        event_name = "cmd_gang_bao_brc",
        ui_type = GuideUIType.Game,
        data = { cards = {1},user_id = 114408529},
        auto = true,
        wait = 0.4,     
    },
    {
        --摸一张白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 113,is_gang_incard = true, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --拉进宝牌镜头
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "on_guide_show_baopai_camera_anim",
        data = { flag = true},
        wait = 1,
        auto = true,
        show_new_tag = false,
        show_exit_btn = false,
    },
    {
        -- 杠牌之后会翻开一张宝牌指示牌、并从牌山的最后摸一张牌（也称岭上牌）。
        --光标指向牌山中的【王牌区域】
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "guide_new_study_10008",
        focus = 0,
        bao_pai_pos = true,
        point_step = 12,
        offset = {x = -130,y = 0}
    },
    {
        --恢复正常镜头
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "on_guide_show_baopai_camera_anim",
        data = { flag = false},
        wait = 1,
        auto = true,
        show_new_tag = false,
        show_exit_btn = true,
    },
    {
        --接下来我们还需要打出一张牌，打出这张白然后听牌吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "guide_new_study_10009",
        focus = 0,
        card = 113,
        in_pos = {card = 113,index = 1},
        error_tips = {
            [35] = "guide_new_study_10010",
            [6] = "guide_new_study_10010",
            [8] = "guide_new_study_10010",
        },
    },
    {
        --出牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 113,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --下家摸牌  9万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 41,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --下家出牌 九万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 41,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --对家摸牌 六条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 22,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --对家出牌 六条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 22,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --上家摸牌 8万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 40,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },   
    {
        --上家出牌 八万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 40,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },
    {
        --轮到自己摸牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 129,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --补杠提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {9},oper_fixed_time = 0,out_card = 129,user_id = 114408529},
        auto = true,
        wait = 0.1,
    },
    {
        --当你摸到1张你碰过的牌后，可以进行加杠，与明杠和暗杠的规则一样，试试加杠吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "GUIDE_PLAY_STEP_36",
        focus = 0,
        action = 9,
        target = "OperBtnList/Nodes/Gang",
        point_step = 17,

    },
    {
        --补杠
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 114408529,action = 9,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {},group_cards = {129,129,129}},
        auto = true,
        wait = 1,
    },
    {
        guide_type = 3,
        event_name = "cmd_gang_bao_brc",
        ui_type = GuideUIType.Game,
        data = { cards = {1,41},user_id = 114408529},
        auto = true,
        wait = 0.4,     
    },
    {
        -- 杠后自己摸牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 8,is_gang_incard = true, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true  
    },
    {
        --自摸操作提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {10},oper_fixed_time = 0,out_card = 7,user_id = 114408529},
        auto = true,
        wait = 0.1,
    },
    {
        --哇！杠后摸到的牌正好可以和牌，这就是传说中的杠上开花了！让我们和牌吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "GUIDE_PLAY_STEP_37",
        focus = 0,
        action = 10,
        target = "OperBtnList/Nodes/ZiMo"
    },
    {
        --自摸胡牌结束
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_end",
        show_new_tag = false,
        show_progress = false,
        mask = true,
        data = {
            user_id = 114408529,
            end_type = 1,
            zhong_liu_info = {},
            gang_bao_cards = { cards = {1,41}},
            win_info = {
                {
                    user_id = 114408529,
                    all_fu = 50,
                    all_point = 3200,
                    user_cards = {35,35,8,8,8},
                    all_fang_num = 2,
                    hu_card = 8,
                    bash_points = 320,
                    fang_info = {
                        {
                            fang_type = 3,
                            fang_num = 1
                        },
                        {
                            fang_type = 8,
                            fang_num = 1
                        }
                    },
                    luck_score = 0
                }
            },
            user_profit = {
                {
                    li_zhi_profit = 0,
                    user_id = 317540761,
                    is_bao_pai = false,
                    point_profit = -1600
                },
                {
                    li_zhi_profit = 0,
                    user_id = 111045477,
                    is_bao_pai = false,
                    point_profit = -800
                },
                {
                    li_zhi_profit = 0,
                    user_id = 413617111,
                    is_bao_pai = false,
                    point_profit = -800
                },
                {
                    li_zhi_profit = 0,
                    user_id = 114408529,
                    is_bao_pai = false,
                    point_profit = 3200
                }
            }
        },
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 3,
        auto = true,
        mask = true,
    },
    {
        --单局结算展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 1,
        cache_end = { type = 2, stage = 10},
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        auto = true,
        mask = true,
    },
    {
        --分数展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 2,
        make_point = "guide_welcome_tutorial2_ranking1_display",
        is_continuous = true,
    },
}

--进阶教学 2
local stage_11 = {
    {
        --进入牌桌
        guide_type = 4,
        ui_type = GuideUIType.Game,
        set_game_start_data = {data = game_start_data_3},
        not_in_table_run = true,
    },
    {
        --新一局开始
        guide_type = 3,
        event_name = "s2c_cmd_game_start",
        ui_type = GuideUIType.Game,
        data = game_start_data_3,
        auto = true,
        wait = 4,
        show_new_tag = false,
        show_exit_btn = false,
        cache_start = { type = 1, stage = 11},
        active_log = 11,
    },
    { 
        --清美，该说是新手的好运还是天赋异禀呢？我也得认真起来才行了！   
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {
            {
                role = 10002,
                size = {x = 1360,y = 1584},
                pos = {x = 39,y = 93},
            }
        },
        role = 10002,
        content = "guide_new_study_10011",
        show_new_tag = false,
        show_exit_btn = true,
        show_progress = true,
    },
    {    
        --嘿嘿，感觉运气不错呢！不过作为立直麻将，最重要的果然还是役和立直吧！这两个术语该怎样去理解呢？
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {{

            role = 10001,
            size =  {x = 925,y = 1871},
            pos = {x = -34,y = 50}
        }},
        role = 10001,
        content = "guide_new_study_10012",
    },
    {    
        --现在这种情况下为什么我们听牌了却无法和牌呢？无役又代表着什么？
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 20,
        ting_card = {{ting_card = 21,card_num = 0},{ting_card = 24,card_num = 0}},
        content = "GUIDE_PLAY_STEP_40",
        point_step = 18,
    },
    {    
        -- 役牌是特定的组合牌，在满足和牌公式后还需要有役才可以和牌。三元牌刻子是固定的役牌，场风牌刻子与自风牌刻子是变化的役牌，这些组合都是比较简单的役牌组合。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 12,
        content = "GUIDE_PLAY_STEP_41",
        in_pos = { card = 65,index = 1},
        point_step = 19,
    },
    {
        --杠
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 111045477,action = 8,card = 113,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {},group_cards = {113,113,113}},
        auto = true,
        wait = 1,
    },
    {
        guide_type = 3,
        event_name = "cmd_gang_bao_brc",
        ui_type = GuideUIType.Game,
        data = { cards = {5},user_id = 111045477},
        auto = true,
        wait = 0.4,
    },
    {
        --她暗杠了白，按照刚刚学到的知识我们就知道她的牌已经有役了！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 30,
        content = "guide_new_study_10013",
        focus = 0,
        public_pos = {card = 113,index = 2,user_id = 111045477},
        ctpos = {x = 335,y = -169,z = 0},
        offset = { x = 100,y = 0}
    },
    {
        --对家摸牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 129,is_gang_incard = true, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --对家出牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --上家摸牌 3条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 19,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },  
    {
        --上家出牌 3条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 19,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        ---开始  摸一条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 17,is_gang_incard = false, is_can_lizhi = true,in_ting_info = {
            {
                ting_list = {
                    [1] = {
                        is_yi_man = false,
                        left_num = 4,
                        ting_card = 21,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [2] = {
                        is_yi_man = false,
                        left_num = 4,
                        ting_card = 24,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    }
                },
                ["discard_card"] = 17
            }
        },gang_cards = {},move_cards_pos = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    }, 
    {    
        --只要在门清状态达到听牌，并且剩余的点数大于1000点，就可以进行立直了，门清状态的意思是不进行吃
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "GUIDE_PLAY_STEP_42",
        action = 200,
        target = "OperBtnList/Nodes/LiZhi"
    },
    {
        --显示一张牌将要出去的
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 0,
        card = 17,
    },
    {
        guide_type = 3,
        ui_type =  GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {
            i_zhi_operate = 0,
            is_li_zhi = true,
            action = 11,
            group_cards = {},
            hand_cards = {},
            move_cards_pos = {},
            card = 17,
            li_zhi_type = 1,
            user_id = 114408529
        },
        auto = true,
        wait = 0.4,
    },
    {
        --下家摸牌 一万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 33,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },  
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_li_zhi_brc",
        data =  {
            user_id = 114408529,
        },
        auto = true,
        wait = 0.4,
    },
    {
        --下家出牌 一万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 33,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --对家摸牌 8条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 24,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },  
    {
        --对家出牌 8条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 24,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {7},oper_fixed_time = 0,out_card = 65,user_id = 114408529},
        auto = true,
    },
    {    
        --又有人放统了！点击和牌吧！
        guide_type = 3,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "GUIDE_PLAY_STEP_43",
        action = 7,
        target = "OperBtnList/Nodes/Hu"
    },
    {
        --荣和胡牌结束
        guide_type = 3,
        show_new_tag = false,
        show_exit_btn = false,
        show_progress = false,
        mask = true,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_end",
        data = {
            user_id = 114408529,
            end_type = 0,
            zhong_liu_info = {},
            gang_bao_cards = { cards = {5}},
            win_info = {
                {
                    user_id = 114408529,
                    all_fu = 50,
                    all_point = 3200,
                    user_cards = {38,38,38,7,8,9,22,23,65,65,97,97,97},
                    all_fang_num = 2,
                    hu_card = 24,
                    bash_points = 320,
                    fang_info = {
                        {
                            fang_type = 0,
                            fang_num = 1
                        },
                        {
                            fang_type = 2,
                            fang_num = 1
                        }
                    },
                    luck_score = 0,
                    li_bao_card = {17,34 }
                }
            },
            user_profit = {
                {
                    li_zhi_profit = 0,
                    user_id = 317540761,
                    is_bao_pai = false,
                    point_profit = 0
                },
                {
                    li_zhi_profit = 0,
                    user_id = 111045477,
                    is_bao_pai = false,
                    point_profit = -3200
                },
                {
                    li_zhi_profit = 0,
                    user_id = 413617111,
                    is_bao_pai = false,
                    point_profit = 0
                },
                {
                    li_zhi_profit = 0,
                    user_id = 114408529,
                    is_bao_pai = false,
                    point_profit = 4200
                }
            }
        },
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        auto = true,
        mask = true,
    },
    {
        --单局结算展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 1
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        auto = true,
        mask = true,
    },
    {
        --分数展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 2,
        make_point = "guide_welcome_tutorial2_ranking2_display",
        is_continuous = true,
        cache_end = { type = 2, stage = 11},
    },
}

--进阶教学 3
local stage_12 = {
    {
        --进入牌桌
        guide_type = 4,
        ui_type = GuideUIType.Game,
        set_game_start_data = {data = game_start_data_4},
        not_in_table_run = true,
        show_new_tag = false,
    },
    {
        --新一局开始
        guide_type = 3,
        event_name = "s2c_cmd_game_start",
        ui_type = GuideUIType.Game,
        data = game_start_data_4,
        auto = true,
        wait = 4,
        cache_start = { type = 1, stage = 12},
        active_log = 12,
    },
    {    
        --第三局刚刚开始，比赛还没有结束，你该不会就想松懈了吧？
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {
            {
                role = 10003,
                size = {x = 952,y = 2032},
                pos = {x = 123,y = -100},
            }
            },
        role = 10003,
        content = "guide_new_study_10014",
        show_new_tag = false,
        show_exit_btn = true,
        show_progress = true,
    },
    {    
        --小凪说的没错，现在必须保持住优势！嗯……这局的手牌适合做什么样的牌型呢？
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {{
            role = 10001,
            size = {x = 925,y = 1871},
            pos = {x = -34,y = 50},
        }},
        role = 10001,
        dir = 2,
        content = "guide_new_study_10015",
    },
    {    
        --疑？看起来是很适合做断幺九的牌型，那我们先来了解一下什么是断幺九。（这里没有倒计时，给玩家学习时间）
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "GUIDE_PLAY_STEP_46",
        in_pos = {card = 129,index = 1}
    },
    {    
        --断九幺是与三元牌刻子，场风/自风刻子一样都是最常见的役牌牌型。只要牌型里没有字牌和代表1与9的数牌就可以组成断九幺了！(风牌与三元牌都是字牌哦！）
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 13,
        content = "GUIDE_PLAY_STEP_47",
        in_pos = {card = 129,index = 1},
        point_step = 20
    },
    {

        --上家出牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4,
    },
    {
        --自己摸牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 65,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true       
    },
    {    
        --那么，按照做断幺九的策略，我们打出不需要的牌吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "guide_new_study_10016",
        card  = 65,   --南
        card2 = 97,  --北
        card3 = 129, --发
        card4 = 25,  --9索
        in_pos = {card = 65,index = 1},
        error_tips = {
            [35] = "guide_new_study_10017",
            [36] = "guide_new_study_10017",
            [37] = "guide_new_study_10017",
            [38] = "guide_new_study_10017",

            [4] = "guide_new_study_10017",
            [6] = "guide_new_study_10017",
            [8] = "guide_new_study_10017",

            [19] = "guide_new_study_10017",
            [20] = "guide_new_study_10017",
        },
        mark_flag = true, --记录当前的出牌
    },
    {
        --选择 ：出南
        guide_type = 3,
        out_flag_run = 65,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --选择 ：出北
        guide_type = 3,
        out_flag_run = 97,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --选择 ：出发
        guide_type = 3,
        out_flag_run = 129,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --选择 ：出9索
        guide_type = 3,
        out_flag_run = 25,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --下家摸牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 145,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },  
    {
        --下家出牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 145,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --对家摸牌 9万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 41,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },  
    {
        --对家出牌 9万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 41,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --上家摸牌 西
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 81,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },  
    {
        --上家出牌 西
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 81,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --自家摸牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 5,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    }, 
    {
        --很好，继续打出幺九牌吧！
        --这里判断剩下的牌
        guide_type = 2,
        ui_type = GuideUIType.Game,
        content = "guide_new_study_10016",
        style = 5,
        card = 25,
        card2 = 97,
        card3 = 129,
        card4 = 65,
        in_pos_range = {65,129,97,25},
        error_tips = {

            [35] = "guide_new_study_10017",
            [36] = "guide_new_study_10017",
            [37] = "guide_new_study_10017",
            [38] = "guide_new_study_10017",

            [4] = "guide_new_study_10017",
            [5] = "guide_new_study_10017",
            [6] = "guide_new_study_10017",
            [8] = "guide_new_study_10017",

            [19] = "guide_new_study_10017",
            [20] = "guide_new_study_10017",
        },
        mark_flag = true,
    },
    {
        --选择：如果出南
        guide_type = 3,
        out_flag_run = 65,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },

    {
        --选择：如果出北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        out_flag_run = 97,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },

    {
        --选择：如果出发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        out_flag_run = 129,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },

    {
        --选择：如果出9索
        guide_type = 3,
        ui_type = GuideUIType.Game,
        out_flag_run = 25,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --下家摸牌 9条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 25,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --下家出牌 9条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --对家摸牌 2筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 2,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --对家出牌 2筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 2,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --上家摸牌 5条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 21,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --上家出牌 5条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 21,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --吃提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {2},oper_fixed_time = 0,out_card = 7,user_id = 114408529},
        auto = true,
    },
    {
        --这个时候吃一下，可以更快实现断幺九噢！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "guide_new_study_10019",
        focus = 0,
        out_pos = {card = 21,index = 1,user_id = 413617111},
        point = "OperBtnList/Nodes/Chi/Chi",
        action = 2,
        point_step = 15,
    },
    {
        --吃操作
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 114408529,action = 2,card = 21,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {},group_cards = {19,20}},
        auto = true,
        wait = 0.4       
    },
    {
        --吃之后，需要打出一张牌，继续打幺九牌吧！
        --这里判断剩下的牌
        guide_type = 2,
        ui_type = GuideUIType.Game,
        content = "guide_new_study_10020",
        style = 5,
        card = 25,
        card2 = 97,
        card3 = 129,
        card4 = 65,
        in_pos_range = {65,129,97,25},
        error_tips = {

            [35] = "guide_new_study_10017",
            [36] = "guide_new_study_10017",
            [37] = "guide_new_study_10017",
            [38] = "guide_new_study_10017",

            [4] = "guide_new_study_10017",
            [5] = "guide_new_study_10017",
            [6] = "guide_new_study_10017",
            [8] = "guide_new_study_10017",

            [19] = "guide_new_study_10017",
            [20] = "guide_new_study_10017",
        },
        mark_flag = true,
    },
    {

        -- 选择：出南
        --出牌
        out_flag_run = 65,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {

        -- 选择：出北
        --出牌
        out_flag_run = 97,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {

        -- 选择：出发
        --出牌
        out_flag_run = 129,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {

        -- 选择：出9索
        --出牌
        out_flag_run = 25,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --下家摸牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 97,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --下家出牌 北
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --对家摸牌 9筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 9,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --对家出牌 9筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 9,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --上家摸牌 7条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 23,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --上家出牌 7条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 23,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
       --自家摸牌
       guide_type = 3,
       ui_type = GuideUIType.Game,
       event_name = "cmd_send_current_action",
       data = {user_id = 114408529,in_card = 8,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
       auto = true,
       wait = 0.4
    },
    {
        --打出最后一张幺九牌，断幺九听牌了！
        --这一步已经全部打完幺九牌
        guide_type = 2,
        ui_type = GuideUIType.Game,
        content = "guide_new_study_10021",
        style = 5,
        card = 25,
        card2 = 97,
        card3 = 129,
        card4 = 65,
        in_pos_range = {65,129,97,25},
        error_tips = {
            [35] = "guide_new_study_10017",
            [36] = "guide_new_study_10017",
            [37] = "guide_new_study_10017",
            [38] = "guide_new_study_10017",

            [4] = "guide_new_study_10017",
            [5] = "guide_new_study_10017",
            [6] = "guide_new_study_10017",
            [8] = "guide_new_study_10017",

            [19] = "guide_new_study_10017",
            [20] = "guide_new_study_10017",
        },
        mark_flag = true,
    },
    {
        --选择：出南
        out_flag_run = 65,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --选择：出北
        out_flag_run = 97,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --选择：出发
        out_flag_run = 129,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --选择：出9索
        out_flag_run = 25,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --下家摸牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 129,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
         --下家摸牌 发
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 129,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --对家摸牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 65,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --对家出牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --上家摸牌 1万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 33,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --上家出牌 1万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 33,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --自己摸牌 7万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 39,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}}, 
        auto = true,
        wait = 0.4
    },
    {
        --自摸
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {10},oper_fixed_time = 0,out_card = 7,user_id = 114408529},
        auto = true
    },
    {
        --漂亮！现在我们达成了断幺九的牌型了！和牌吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "GUIDE_PLAY_STEP_49",
        action = 10,
        target = "OperBtnList/Nodes/ZiMo",
    },
    {
        --自摸胡牌结束
        guide_type = 3,
        show_new_tag = false,
        show_exit_btn = false,
        show_progress = false,
        mask = true,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_end",
        data = {
            user_id = 114408529,
            end_type = 1,
            zhong_liu_info = {},
            win_info = {
                {
                    user_id = 114408529,
                    all_fu = 30,
                    all_point = 2000,
                    hu_card = 39,
                    user_cards = {35,36,37,37,38,4,5,6,8,8},
                    all_fang_num = 2,
                    bash_points = 320,
                    fang_info = {
                        {
                            fang_type = 14,
                            fang_num = 1
                        },
                        {
                            fang_type = 50,
                            fang_num = 1
                        }
                    },
                    luck_score = 0
                }
            },
            user_profit = {
                {
                    li_zhi_profit = 0,
                    user_id = 317540761,
                    is_bao_pai = false,
                    point_profit = -500
                },
                {
                    li_zhi_profit = 0,
                    user_id = 111045477,
                    is_bao_pai = false,
                    point_profit = -500
                },
                {
                    li_zhi_profit = 0,
                    user_id = 413617111,
                    is_bao_pai = false,
                    point_profit = -1000
                },
                {
                    li_zhi_profit = 0,
                    user_id = 114408529,
                    is_bao_pai = false,
                    point_profit = 2000
                }
            }
        },
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        auto = true,
        mask = true,
    },
    {
        --单局结算展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 1
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        auto = true,
        mask = true,
    },
    {
        --分数展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 2,
        is_continuous = true,
        make_point = "guide_welcome_tutorial2_ranking3_display",
        cache_end = { type = 2, stage = 12},
    },
}

--人际关系补充
local stage_13 = {
    {
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300113",
        show_new_tag = false,
        cache_start = { type = 1, stage = 13},
        delay_close = true,
        active_log = 13,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 13},
    },
}

--做个大牌(局内)
local stage_14 = {
     --虽然基本功有所欠缺，但进攻和防守的节奏却掌握得很好，是运气，还是……
     {
        --进入牌桌
        guide_type = 4,
        ui_type = GuideUIType.Game,
        not_in_table_run = true,
        set_game_start_data = {data = nil},
        set_is_wait = true
    },
    { 
        ui_type = GuideUIType.Game,
        guide_type = 3,
        not_in_table_run = true,
        set_game_start_data = {data = game_start_data_5},
    },
     {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        set_game_start_data = {data = game_start_data_5},
        cache_start = { type = 1, stage = 14},
        active_log = 14,
    },
    {
        start_wait_run = true,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 3,
        auto = true,
        mask = true,
    },
    {    
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {{
            role = 10006,
            size = {x = 1320,y = 2048},
            pos = {x = -3.8,y = -20}
        }},
        role = 10006,
        content = "guide_new_study_12001",
        set_is_wait = false
    },
    {    
        --学会基础知识后，牌运变得非常顺了呢！就这样一鼓作气地拿下比赛吧！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {{
            role = 10001,
            size = {x = 925,y = 1871},
            pos = {x = -34,y = 50}
        }},
        role = 10001,
        content = "guide_new_study_12002",
        last = true,
    },
    {
        --新一局开始
        guide_type = 3,
        show_new_tag = false,
        show_exit_btn = true,
        show_progress = true,
        event_name = "s2c_cmd_game_start",
        ui_type = GuideUIType.Game,
        data = game_start_data_5,
        auto = true,
        wait = 4,
    },
    {
        --到牌桌中局
        guide_type = 3,
        ui_type = GuideUIType.Game,
        for_in = true,
        data = table_data_list,
        auto = true,
    },
    {    
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 15,
    },
    {
        --自家摸牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 7,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true        
    },
    {    
        --看来牌局已经进行了一段时间，现在的牌型很漂亮！是一个做大牌的好机会，继续下去的话，可以尝试组成清一色、混一色！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 8,
        content = "guide_new_study_12003",
    },
    { 
        --混一色，也就是手牌全为1种花色+字牌；现在我们打出这张3索，尝试混一色吧！   
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 8,
        content = "guide_new_study_12004",
        card = 19,
        in_pos = {card = 19,index = 1},
        error_tips = {
            [1] = "guide_new_study_12005",
            [2] = "guide_new_study_12005",
            [3] = "guide_new_study_12005",
            [4] = "guide_new_study_12005",
            [5] = "guide_new_study_12005",
            [6] = "guide_new_study_12005",
            [7] = "guide_new_study_12005",
            [9] = "guide_new_study_12005",
            [49] = "guide_new_study_12005",
            [97] = "guide_new_study_12005",
        },
    },
    {
        --自家出3条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 19,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --下家摸牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 145,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4    
    },
    {
        --下家出牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 145,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4 
    },  
    {
        --对家摸牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 65,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --对家出牌 南
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 65,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4 
    },  
    {
        --上家摸牌 二万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 34,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4 
    },
    {
        --上家出牌 二万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 34,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    }, 
    {
        --自家摸牌
        --测试
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 8,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4
    },
    {
        --漂亮的摸牌！这样子我们可以跟进一步去追求清一色的牌型了！把东或北打掉吧！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 8,
        card = 97, 
        card2 = 49,
        content = "guide_new_study_12006",
        in_pos = {card = 97,index = 1},
        error_tips = {
            [1] = "guide_new_study_12007",
            [2] = "guide_new_study_12007",
            [3] = "guide_new_study_12007",
            [4] = "guide_new_study_12007",
            [5] = "guide_new_study_12007",
            [6] = "guide_new_study_12007",
            [7] = "guide_new_study_12007",
            [8] = "guide_new_study_12007",
            [9] = "guide_new_study_12007",
        },
        mark_flag = true,
    },
    {
        --选择：出东
        guide_type = 3,
        out_flag_run = 49,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 49,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --选择：出北
        guide_type = 3,
        out_flag_run = 97,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 97,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --下家摸牌 3条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 19,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4     
    },
    {
        --下家出牌 3条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 19,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4   
    },  
    {
        --对家摸牌 5万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 37,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4  
    },
    {
        --对家出牌  5万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 37,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4 
    },  
    {
        --上家摸牌 东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 49,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4   
    },
    {
        --上家出牌 东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 49,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4,
    }, 
    {
        --选择：出北后
        out_flag_run = 97,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 9,is_gang_incard = false, is_can_lizhi = true,in_ting_info = {
            {
                ting_list = {
                    [1] = {
                        is_yi_man = false,
                        left_num = 1,
                        ting_card = 1,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [2] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 2,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [3] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 3,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [4] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 4,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [5] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 5,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [6] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 6,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [7] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 7,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [8] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 8,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [9] = {
                        is_yi_man = false,
                        left_num = 1,
                        ting_card = 9,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    }
                },
                ["discard_card"] = 49
            }
        },gang_cards = {},move_cards_pos = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {
        --选择：出东后
        out_flag_run = 49,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 9,is_gang_incard = false, is_can_lizhi = true,in_ting_info = {
            {
                ting_list = {
                    [1] = {
                        is_yi_man = false,
                        left_num = 1,
                        ting_card = 1,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [2] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 2,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [3] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 3,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [4] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 4,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [5] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 5,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [6] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 6,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [7] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 7,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [8] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 8,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [9] = {
                        is_yi_man = false,
                        left_num = 1,
                        ting_card = 9,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    }
                },
                ["discard_card"] = 97
            }
        },gang_cards = {},move_cards_pos = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },
    {    
        --棒极了！听牌了！
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "guide_new_study_12008",
        action = 200,
        target = "OperBtnList/Nodes/LiZhi",
    },
    {
        --选择：出北后
        guide_type = 2,
        out_flag_run = 97,
        ui_type = GuideUIType.Game,
        style = 0,
        card = 49,
    },
    {
        --选择：出东后
        guide_type = 2,
        out_flag_run = 49,
        ui_type = GuideUIType.Game,
        style = 0,
        card = 97,
    },
    {
        --选择：出北后
        out_flag_run = 97,
        guide_type = 3,
        ui_type =  GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {
            i_zhi_operate = 0,
            is_li_zhi = true,
            action = 11,
            group_cards = {},
            hand_cards = {},
            move_cards_pos = {},
            card = 49,
            li_zhi_type = 1,
            user_id = 114408529
        },
        auto = true,
        wait = 0.4,
    },
    {
        --选择：出东后
        out_flag_run = 49,
        guide_type = 3,
        ui_type =  GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {
            i_zhi_operate = 0,
            is_li_zhi = true,
            action = 11,
            group_cards = {},
            hand_cards = {},
            move_cards_pos = {},
            card = 97,
            li_zhi_type = 1,
            user_id = 114408529
        },
        auto = true,
        wait = 0.4,
    },
    {
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 10,
        show = {{
            role = 10001,
            size = {x = 925,y = 1871},
            pos = {x = -34,y = 50}
        }},
        role = 10001,
        content = "guide_new_study_12009",
        last = true,
    },
    {
        --下家摸牌 东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 317540761,in_card = 49,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4  
    },
   {
        --放立直棒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_li_zhi_brc",
        data = {user_id = 114408529},
        auto = true,
        wait = 0.4
   },
   {
        --下家出牌 东
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 317540761,action = 11,card = 49,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4,
    },
    {
        --对家摸牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 111045477,in_card = 145,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4 
    },
    {
        --对家出牌 中
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 145,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4
    },  
    {
        --上家摸牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 113,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        auto = true,
        wait = 0.4 
    },
    {
        --上家出牌 白
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 113,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.4 
    }, 
    {
        --自己摸入一张9筒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 9,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true   
    },
    {
        --自摸提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {10},oper_fixed_time = 0,out_card = 7,user_id = 114408529},
        auto = true,
    },
    {
        --
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 14,
        action = 10,
        point = "OperBtnList/Nodes/ZiMo/ZiMo"
    },
    {
        --自摸胡牌结束
        guide_type = 3,
        show_new_tag = false,
        show_exit_btn = false,
        show_progress = false,
        mask = true,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_end",
        auto = true,
        data = {
            user_id = 114408529,
            end_type = 1,
            zhong_liu_info = {},
            win_info = {
                {
                    hu_card = 9,
                    user_id = 114408529,
                    all_fu = 30,
                    all_point = 36000,
                    user_cards = {1,1,1,2,3,4,5,6,7,8,9,9,9,9},
                    all_fang_num = 11,
                    bash_points = 2000,
                    is_big_hu = true,
                    fang_info = {
                        {
                            fang_type = 0,
                            fang_num  = 1
                        },
                        {
                            fang_type = 2,
                            fang_num  = 1
                        },
                        {
                            fang_type = 1,
                            fang_num  = 1
                        },
                        {
                            fang_type = 29,
                            fang_num  = 6
                        },
                        {
                            fang_type = 22,
                            fang_num  = 2
                        }
                    },
                    luck_score = 0,
                    li_bao_card = {81}
                },
            },
            user_profit = {
                {
                    li_zhi_profit = 0,
                    user_id = 317540761,
                    is_bao_pai = false,
                    point_profit = -32000
                },
                {
                    li_zhi_profit = 0,
                    user_id = 111045477,
                    is_bao_pai = false,
                    point_profit = -32000
                },
                {
                    li_zhi_profit = 0,
                    user_id = 413617111,
                    is_bao_pai = false,
                    point_profit = -32000
                },
                {
                    li_zhi_profit = 0,
                    user_id = 114408529,
                    is_bao_pai = false,
                    point_profit = 97000
                }
            }
        },
    },
    {
        show_new_tag = false,
        show_exit_btn = false,
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_room_end",
        mask = true,
        data = {
            user_data = {
                [1] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = 1494,
                    user_id = 114408529,
                    pt_value = 0,
                    point_num = 121000,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
           
                [2] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = -288,
                    user_id = 413617111,
                    pt_value = 0,
                    point_num = -7000,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
                [3] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = -491,
                    user_id = 317540761,
                    pt_value = 0,
                    point_num = -7000,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
                [4] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = -715,
                    user_id = 111045477,
                    pt_value = 0,
                    point_num = -7000,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 0,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
            },
        }
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 7,
        auto = true,
        mask = true,
        truly_win_info = {
            data = {
                hu_card = 9,
                is_guide_data = true,
                user_id = 114408529,
                all_fu = 30,
                all_point = 96000,
                user_cards = {1,1,1,2,3,4,5,6,7,8,9,9,9,9},
                all_fang_num = 26,
                bash_points = 320,
                is_big_hu = true,
                fang_info = {
                    {
                        fang_type = 37,
                        fang_num  = 26
                    }
                },
                luck_score = 0,
                li_bao_card = {81}
            }
        }
    },
    {
        --播放一段剧情
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300114",
        delay_close = false,
    },
     {
         --显示桌面 播放已满动画
         guide_type = 2,
         ui_type = GuideUIType.Game,
         style = 35,
         data = {
             guide_close = true,
         },
         yimanInfo={
             {
                 hu_card = 9,
                 is_guide_data = true,
                 user_id = 114408529,
                 all_fu = 30,
                 all_point = 96000,
                 user_cards = {1,1,1,2,3,4,5,6,7,8,9,9,9,9},
                 all_fang_num = 26,
                 bash_points = 320,
                 is_big_hu = true,
                 fang_info = {
                     {
                         fang_type = 37,
                         fang_num  = 26
                     }
                 },
                 luck_score = 0,
                 li_bao_card = {81}
             }
         },
     },
     {
         guide_type = 3,
         ui_type = GuideUIType.Game,
         auto = true,
         wait = 4,
         truly_win_info = {data = nil}
     },
     {
         --点击继续
         guide_type = 5,
         ui_type = GuideUIType.Game,
         event_name = "trigger_guide_event",
         data = {
             single_click = true,
         },
         style = 17,
         close_type = 1,
     },
    {
        --分数展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 2,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        auto = true,
        mask = true,
        make_point = "guide_welcome_tutorial2_result_display",
    },
     {
         guide_type = 3,
         ui_type = GuideUIType.Game,
         auto = true,
         wait = 2,
     },
    {
        --引导退出
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 3,
        wait = 2,
        auto = true,
        cache_end = { type = 2, stage = 14},
    },
}

--流程结束剧情
local stage_15 = {
    {
        ui_type = GuideUIType.Game,
        guide_type = 6,
        story = "story_300116",
        cache_start = { type = 1, stage = 15},
        delay_close = true,
        active_log = 15,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 0,
        auto = true,
        cache_end = { type = 2, stage = 15},
    },
}

--养成引导
local stage_16 = {
    {
        --等待1s
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 1,
        auto = true,
        mask = true,
        cache_start = { type = 1, stage = 16},
        
        active_log = 16,
    },
    {
        show_new_tag = false,
        --点击玩家头像可以进入个人信息界面
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "roleGo",
        content = "GUIDE_PLAY_STEP_57",
        pos = {x = -891,y = 452},
        size = {x = 809,y = 1638},
        btype = 1,  --气泡类型
        make_point = "guide_second_end",
        target = "ChildView/RCPanel/RC/RCROOT/RoleBtn",
    },
    {
        --右侧菜单可进行角色切换
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "roleSelect",
        content = "GUIDE_CHARACTER_1_1",
        pos = {x = -1294,y = 283.65 },
        size = {x = 809,y = 1638},
        btype = 10,
        target = "RC/Right/RoleList/ScrollView"
    },
    {
        --双击头像可确定使用该名雀士。
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "roleSelect",
        content = "guide_new_study_14001",
        pos = {x = -1294,y = 283.65 },
        size = {x = 809,y = 1638},
        btype = 10,
        target = "RC/Right/RoleList/ScrollView"
    },
    {
        --点击养成按钮进入养成
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "roleCult",
        content = "GUIDE_CHARACTER_2",
        pos = {x = -1294,y = 637 },
        size = {x = 809,y = 1638},
        btype = 4,
        target = "LC/LEFT/RoleGrowBtn"
    },
    {
        --提升好感度可以解锁更多语音、角色的档案，觉醒后还能获得专属造型哦！
        guide_type = 3,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "feelingArea",
        content = "guide_new_study_14002",
        pos = {x = -1294,y = 637 },
        size = {x = 809,y = 1638},
        btype = 4,
        role_show = false,
        event_name = "trigger_guide_event",
        data = {
            scroll = true,
            goods_show = false,
        },
    },
    {
        --礼物可以通过【任务】获得哦!这次的话就用这个吧!
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 19,
        content = "guide_new_tip_gift_get",
        pos = {x = -891,y = 452},
        size = {x = 809,y = 1638},
        btype = 1,  --气泡类型
        show_new_tag = false,
        role_show = false,
    },
    {
        --展示礼物
        guide_type = 2,
        ui_type = GuideUIType.Game,
        rewards = { { 
            itemID = 11017,
            num = 1,
        }},
    },
    {
        --
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "trigger_guide_event",
        data = {
            goods_show = true,
        },
        auto = true,
    },
    {
        --选择拥有的礼物
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        mask_alpha = 0.25,
        guide_target = "selectGoods",
        content = "GUIDE_PLAY_STEP_61",
        pos = {x = -1294,y = 637 },
        size = {x = 809,y = 1638},
        btype = 5,
        target = "CC/ItemList/ScrollView/Viewport/Content/GiftItem",
    },
    {
        --点击赠送按钮即可给喜爱的角色赠送礼物啦！
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        mask_alpha = 0.25,
        guide_target = "sendGift",
        content = "guide_new_study_14003",
        pos = {x = -1294,y = 637 },
        size = {x = 809,y = 1638},
        btype = 7,
        target = "CC/ItemList/OkBtn",
    },
    {
        --根据角色的喜好赠送不同的礼物会有额外的加成哦，可以点击按钮查看角色对礼物的评价哦！
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        mask_alpha = 0.25,
        guide_target = "roleFav",
        content = "GUIDE_CHARACTER_4",
        pos = {x = -1294,y = 637 },
        size = {x = 809,y = 1638},
        btype = 7,
        target = "CC/ItemList/Gift/Desc/GiftHelp",
        cache_end = { type = 2, stage = 16},
    },
    {
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 0,
    }
}

--番型引导
local stage_17 = {
    {
        show_new_tag = false,
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "setEnter",
        content = "guide_new_study_15001",
        pos = {x = -831,y = 452},
        size = {x = 809,y = 1638},
        btype = 8,  --气泡类型
        target = "ChildView/LPanel/LB/BtnRoot/MenuBtn",
        cache_start = { type = 1, stage = 17},
        active_log = 17,
    },
    {
        --欢迎来到麻将一番街，如果想了解更多关于和牌番型的指示可以通过设置按钮查看
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "helpTips",
        content = "",
        wait = 1,
        pos = {x = -831,y = 452},
        size = {x = 809,y = 1638},
    },
    {

        --相关的教程可以在这里查看
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "stuBtn",
        content = "guide_new_study_15002",
        role_show = false,
        btype = 13,
        bpos = {x = 369,y = 30}
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "fanEnter",
        content = "guide_new_study_15003",
        role_show = false,
        btype = 6,
        bpos = {x = -375,y = 290},
     
    },
    {
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 0,
    },
    {
        open_act_run = 19,
        show_new_tag = false,
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "sevenBtn",
        content = "guide_new_study_15004",
        pos = {x = -831,y = 452},
        size = {x = 809,y = 1638},
        btype = 8, 
        target = "ChildView/LPanel/LT/NewCaptainGuideArea",

    },
    {
        --接下来要做的事情，那就是进行实战了！
        show_new_tag = false,
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "matchEnter",
        content = "guide_new_study_15005",
        pos = {x = -972,y = 478},
        size = {x = 809,y = 1638},
        btype = 9,  --气泡类型
        target = "ChildView/RCPanel/RC/RCROOT/RankBtn",
        cache_end = { type = 2, stage = 17},
        mask_alpha = 0,
    },
}

local stage_16_new = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 1,
        view = UIViewDef.Hall,
        target = "ChildView/RCPanel/RC/RCROOT/RankBtn",
        content_offset = {x = -715, y = 0},
        offset = {x = -23, y = 0},
        size = {x = 570, y = 180},
        arrow_dir = 2,
        title = "LOG_VIEW_TAB_NAME_2",
        content = "guide_lobby_rankmatch",
        cache_start = { type = 1, stage = 16},
        active_log = 16,
        flow_log_key = "tutorial_rank",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 1,
        view = UIViewDef.Hall,
        target = "ChildView/RCPanel/RC/RCROOT/RoleBtn",
        content_offset = {x = -520, y = -37},
        offset = {x = 0, y = 0},
        size = {x = 247, y = 157},
        arrow_dir = 2,
        title = "CHARACTER",
        content = "guide_lobby_char",
        flow_log_key = "tutorial_char",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 1,
        view = UIViewDef.Hall,
        target = "ChildView/LPanel/LT/BtnRoot/layout/MahjongStudyBtn",
        content_offset = {x = 487, y = -43},
        offset = {x = 0, y = -12},
        size = {x = 164, y = 164},
        arrow_dir = 1,
        title = "ai_study_academy_name",
        content = "guide_lobby_academy",
        flow_log_key = "tutorial_academy",
    },
    {
        --2026.2.27新增
        --对了队长！，为了让队长能更好的适应......
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        view = UIViewDef.Hall,
        target = "ChildView/LPanel/LT/NewCaptainGuideArea",
        content_offset = {x = 580, y = 0},
        offset = {x = 0, y = 0},
        size = {x = 180, y = 74},
        arrow_dir = 1,
        title = "",
        content = "guide_lobby_welcomeparty",
        ok_btn_callback = "OnClickNewerNextCallBack",
    },

    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        skin_name = "WEIXIAO",
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "guide_lobby_end",
        cache_end = { type = 2, stage = 16},
    },
}

local guide_role_panel = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        wait = 1,
        view = UIViewDef.Role,
        target = "RC/Right/RoleList/ScrollView/Viewport/Content/RoleItem(Clone)",
        content_offset = {x = 0, y = -300},
        offset = {x = 0, y = 10},
        size = {x = 250, y = 310},
        arrow_dir = 3,
        content = "guide_char_use",
        flow_log_key = "guide_char_switch",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        view = UIViewDef.Role,
        target = "LC/LEFT/RoleGrowBtn",
        content_offset = {x = 556, y = 0},
        offset = {x = 0, y = -5},
        size = {x = 155, y = 155},
        arrow_dir = 1,
        content = "guide_char_bond",
    },
}

local guide_charging_open = {
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "trigger_guide_event",
        data = {
            scroll = true,
            goods_show = true,
        },
        auto = true,
        mask = true,
        wait = 3,
        flow_log_key = "guide_char_bond",
    },
}

local guide_charging_gift = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        view = UIViewDef.RoleCharging,
        target = "CC/ItemList/Gift",
        content_offset = {x = 65, y = -230},
        offset = {x = 65, y = 0},
        size = {x = 250, y = 90},
        arrow_dir = 3,
        content = "guide_char_gift_tips",
        flow_log_key = "guide_char_gift_tips",
    },
}

local guide_practice_preparation_help = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        skin_name = "WEIXIAO",
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "guide_first_rankmatch_choice1_guide",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        guide_target = "rankBackHall",
        target = "LT/LETROOT/LT/CloseBtn",
        pos = {x = 0,y = 0},
        size = {x = 0,y = 0},
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        wait = 1,
        guide_target = "mahjongStudy",
        pos = {x = 0,y = 0},
        size = {x = 0,y = 0},
        target = "ChildView/LPanel/LT/BtnRoot/layout/MahjongStudyBtn",
        start_event_name = "clear_red_dot",
        start_event_data = EnumDefine.RedPointEnum.NewbieRank,
    },
}

local guide_practice_preparation_jump = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        skin_name = "WEIXIAO",
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "guide_first_rankmatch_choice2_guide",
        start_event_name = "clear_red_dot",
        start_event_data = EnumDefine.RedPointEnum.NewbieRank,
    },
}

local guide_practice_preparation_not_done = {
    {
        guide_type = 5,
        ui_type = GuideUIType.PracticePreparationAnim,
        flow_log_key = "guide_rank_b1_analysing",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        view = UIViewDef.Matching,
        target = "LT/LETROOT/Btns/PracticePreparationBtn",
        content_offset = {x = 564, y = 0},
        offset = {x = 0, y = -5},
        size = {x = 140, y = 140},
        arrow_dir = 1,
        content = "guide_first_rankmatch_not_qualified",
        start_event_name = "clear_red_dot",
        start_event_data = EnumDefine.RedPointEnum.NewbieRank,
        flow_log_key = "guide_rank_b1_checklist",
    },
}

local guide_practice_preparation_open = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        wait = 1,
        view = UIViewDef.MahjongStudyMain,
        target = "AnimRoot/Center/RT/Btns/PracticePreparationBtn",
        content_offset = {x = -357, y = -264},
        line_pos = {x = 360, y = 94},
        offset = {x = 0, y = -5},
        size = {x = 150, y = 150},
        arrow_dir = 3,
        content = "rank_preparation_guide_1",
        ok_btn_callback = "OnPracticePreparationBtnClick",
    },
}

local guide_practice_preparation_done = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "rank_preparation_guide_2",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "rank_preparation_guide_3",
    },
}

local guide_newbiearea_ranked = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        skin_name = "KAIXIN",
        audio_name = "newbie_guide_great",
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "activity_newcomer_guide_1",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        skin_name = "KAIXIN",
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "activity_newcomer_guide_2",
    },
}

local guide_newbiearea_mahjiong_study = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        skin_name = "Normal",
        audio_name = "newbie_guide_wa",
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "activity_newcomer_guide_3",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        skin_name = "WEIXIAO",
        audio_name = "5006",
        role_audio = true,
        role_scale = 0.65,
        role_offset = {x = -811, y = -1264},
        content_offset = {x = 319, y = 136},
        content = "activity_newcomer_guide_4",
    },
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 1,
        view = UIViewDef.Hall,
        target = "ChildView/LPanel/LT/BtnRoot/layout/MahjongStudyBtn",
        content_offset = {x = 487, y = -43},
        offset = {x = 0, y = -12},
        size = {x = 164, y = 164},
        arrow_dir = 1,
        title = "ai_study_academy_name",
        content = "activity_newcomer_guide_5",
        --flow_log_key = "tutorial_academy_activity_newcomer",
    },
}

--悠悠麻将 新手引导1
local stage_youyou_page = {
    {
        --悠悠麻将的玩法采用2人东风战模式，牌由108张数牌何4张由牌组成，亲家起手14张牌，子家起手13张牌，由亲家先打1张牌！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,
        content = "CHILL_MAHJONG_TUTORIAL_1",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        font_size = 33,
    },
    {
        --右侧菜单可进行角色切换
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "youYouBtn",
        target = "AnimRoot/LeftTop/GuideBtn/Image",

    },
}

local youyou_game_start_data = {

    dealer_pos = 0,
    hand_cards = {33,34,35,36,37,37,37,2,5,5,5,8,9,25},
    quan_feng = 49,
    li_zhi_bang_num = 0,
    ting_list = {},
    ben_chang_num = 0,
    hand_cards_sha_256 = "000",
    bao_pai_card = 4,
    dices = {5,1},
    user_info_list = {
        {
            user_id = 114408529,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 50000,
        },
        {
            user_id = 111045477,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 50000,
        },
        {
            user_id = 413617111,
            is_exist_shao_ji = false,
            luck_score = 0,
            hand_points = 50000,
        },
    },
    chang_ci = 1
}

local stage_youyou_game = {
    {
        --进去牌桌
        guide_type = 4,
        ui_type = GuideUIType.Game,
        set_game_start_data = { data = youyou_game_start_data} ,
        not_in_table_run = true,
        show_new_tag = false,
    },
    {
        guide_type = 3,
        event_name = "on_game_start",
        ui_type = GuideUIType.Game,
        data = youyou_game_start_data,
        auto = true,
        wait = 0.2,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 4,
        auto = true,
    },
    { 
        --所有牌都可以出
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 114408529,Card = -1},
        auto = true,
        wait = 0.2,
    },
    {
        --悠悠麻将的玩法采用2人东风战模式，牌由108张数牌何4张由牌组成，亲家起手14张牌，子家起手13张牌，由亲家先打1张牌！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 1,
        content = "CHILL_MAHJONG_TUTORIAL_2",
        role_src = "guide_img_duola_02",
        name = "GUIDE_STYLE_TITLE_1",
        show_new_tag = false,
        show_exit_btn = true, 
        font_size = 33,
    },
    {    
        --我们是亲家，先将这张9索打出去作为初始【匹配牌】吧
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_3",
        card = 25,
        in_pos = {card = 25,index = 1},
    },
    {
        --自己打出9s
       guide_type = 3,
       ui_type = GuideUIType.Game,
       event_name = "cmd_game_action_brc",
       data = {user_id = 114408529,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
       auto = true,
    },
    { 
        --9s作为标记牌
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 114408529,Card =25},
        auto = true,
        wait = 0,
    },
    {
        --匹配牌：玩家立直或者宣告听牌前，若要直接出牌，只能出与当前【匹配牌】同门或同数的牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_4",
        focus = 0,
        out_pos = {card = 25,index = 1,user_id = 114408529 },
        action = 5,
        offset = {x = 0,y = 20},
    },
    {
        --以当前匹配牌9索为例，其他玩家可以出的牌包含：
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 32,
        content = "CHILL_MAHJONG_TUTORIAL_5",
        focus = 0,
        out_pos = {card = 25,index = 1,user_id = 114408529 },
        action = 5,
        offset = {x = 0,y = 20},
    },
    {
        --下家操作
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 111045477,check_card_status_map = {}},
        wait = 0.2,
        auto = true,
    },
    {
         --下家打出7s
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 23,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
    },
    { 
        --所有牌都可以出
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 111045477,Card = 23},
        auto = true,
        wait = 0.2,
    },
    {
        --上家操作
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {}},
        wait = 0.2,
        auto = true,
    },
    {
        --上家摸牌 1
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 1,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0,
        auto = true    
    },
    {
        --上家pass
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[413617111] = true}},
        wait = 0,
        auto = true,
    },
    {
       --到自己
       guide_type = 3,
       ui_type = GuideUIType.Game,
       event_name = "cmd_action_start",
       data = {user_id = 114408529,check_card_status_map = {[413617111] = true}},
       wait = 0.2,
       auto = true,
    },
    {
        --轮到自己摸牌，摸牌按钮亮起
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 0,is_can_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {    
        --我们没有与【匹配牌】7s同门或者同数的牌，数药补牌
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_8",
        card = 9,
        in_pos = {card = 9,index = 1},
        offset = {x = 120,y = 0}
    },
    {
        --补到1张3p，结束自己的回合，展示pass
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 3,is_can_in_card = false,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        --展示pass
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 114408529,check_card_status_map = {[413617111] = true,[114408529] = true}},
        wait = 0.2,
        auto = true,
    },
    {
        --补充
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_9",
        focus = 0,
        static_pos = {x = 0,y = -153,z = 0},
    },
    {
         --下家打出5p
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 0x105,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        wait = 0.2,
        auto = true,
    },
    {
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_10",
        focus = 0,
        out_pos = {card = 0x105,index = 1,user_id = 111045477 },
        offset = {x = 0,y = 20},
    },
    {
        --杠提示
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {6},oper_fixed_time = 0,out_card = 5,user_id = 114408529},
        auto = true,
        wait = 0.2,
    },
    {
        --对方，打出了我们可以杠的牌，让我们来杠一下吧
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "CHILL_MAHJONG_TUTORIAL_11",
        focus = 0,
        action = 6,
        target = "OperBtnList/Nodes/Gang",
    },
    {
        --杠
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 114408529,action = 6,card = 0x105,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {},group_cards = {5,5,5}},
        auto = true,
        wait = 1 ,
    },
    {
        --
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 114408529,check_card_status_map = {[413617111] = true,[114408529] = false}},
        wait = 0,
        auto = true,
    },
    --杠宝牌
    {
        --check check
        guide_type = 3,
        event_name = "cmd_gang_bao_brc",
        ui_type = GuideUIType.Game,
        data = { cards = {22},user_id = 114408529},
        auto = true,
        wait = 0.4,     
    },
    { 
        --所有牌都可以出
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 114408529,Card = -1},
        auto = true,
        wait = 0 ,
    },
    {

        --摸一张一万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 33,is_can_in_card = false,out_card_list = {
            33,
            34,
            35,
            36,
            37,
            2,
            3,
            8,
            9
        } ,is_gang_incard = true, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.4,
        auto = true    
    },

    {    
        --吃碰杠后，需要任意打出一张牌作为新的【匹配牌】,让我们把这张9筒打出去吧
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_12",
        card = 9,
        in_pos = {card = 9,index = 1},
    },
    {
        --自家出牌 9p
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 9,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2
    },   
    { 
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 114408529,Card = 9},
        auto = true,
        wait = 0.2 ,
    }, 
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 111045477,check_card_status_map = {[413617111] = false,[114408529] = false}},
        wait = 0,
        auto = true,
    },
    {
        --下家打出9s
       guide_type = 3,
       ui_type = GuideUIType.Game,
       event_name = "cmd_game_action_brc",
       data = {user_id = 111045477,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
       auto = true,
       wait = 0.2,
   },
   { 
        --9s 标记【牌
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 111045477,Card = 25},
        auto = true,
        wait = 0.2 ,
    }, 
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[413617111] = false,[114408529] = false}},
        wait = 0.2,
        auto = true,
    },
   {
        --上家摸牌 1
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 1,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards =false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        --上家pass
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[413617111] = true}},
        wait = 0.2,
        auto = true,
    },
    {
        --轮到自己摸牌，补牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 0,is_can_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
    },
    {
        --补上来一张悠牌，开启悠牌讲解
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 0xb1,is_can_in_card = false,is_self_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_you = true,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        --check check
        --运气真好，这是悠悠麻将特殊牌：悠牌，需要通过“拔悠”操作使用，不可以直接用于和牌。
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_13",
        in_pos = {card = 0xb1,index = 1},
    },
    {
        --拔悠：类似三麻玩法的拔北，会从岭上摸一张牌，拔悠之后，需要任意打出一张牌
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "CHILL_MAHJONG_TUTORIAL_14",
        focus = 0,
        action = 18,
        target = "AnimRoot/Center/ActionNode/BaYouBtn",
    },
    {
        --拔悠
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data =  {user_id = 114408529,action = 18,card = 0xb1,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {},group_cards = {}},
        auto = true,
        wait = 1 ,
    },
    { 
        --所有牌都可以出
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_flag",
        data =  {UserID = 114408529,Card = -1},
        auto = true,
        wait = 0 ,
    },
    {
        --补上来一张悠牌，开启悠牌讲解
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 1,is_can_in_card = false,is_self_in_card = false,out_card_list = {
            33,
            34,
            35,
            36,
            37,
            1,
            2,
            3,
            8,
        },is_gang_incard = true, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_you = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        --每张拔u宝牌算作一番，切可能叠加宝牌效果哦！
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_15",
        you_pos = {card = 0xb1,index = 1,user_id = 114408529 },
    },
    {    
        --打出这个张不要的牌吧
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_16",
        card = 8,
        in_pos = {card = 8,index = 1},
    },
    {
        --自己打出8p
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 8,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
    },
    { 
        --所有牌都可以出
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_flag",
        data =  {UserID = 114408529,Card =8},
        auto = true,
        wait = 0.2,
    },
    {
        --悠悠麻将的和牌型更加简单，只需要满足1个雀头+1——4组任意面子句子胡牌，如果以5张牌和牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 31,
        in_pos = {card = 35},
        content = "CHILL_MAHJONG_TUTORIAL_17"
    },
    {
        --虽然我哦们现在牌型符合和牌型，但是悠悠麻将必须以【荣和】或者【自摸的方式和牌】，不能通过，打出一张牌后组成“和牌型”而和牌
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        in_pos = {card = 1},
        content = "CHILL_MAHJONG_TUTORIAL_18",
    },
    {
        --下家pass
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 111045477,check_card_status_map = {[111045477] = true}},
        wait = 0.2,
        auto = true,
    },
    {
        --上家操作
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[111045477] = true}},
        wait = 0.2,
        auto = true,
    },
    {
        --上家补一张牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 1,is_can_in_card = false,is_self_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_you = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        --上家过牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[111045477] = true,[413617111] = true}},
        wait = 0.2,
        auto = true,
    },
    {
        --轮到自己行动
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 114408529,check_card_status_map = {[413617111] = true,[111045477] = true}},
        wait = 0,
        auto = true,
    },
    {
        --可以出任意牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_flag",
        data =  {UserID = 114408529,Card = -1},
        auto = true,
        wait = 0.2,
    },
    {
        --我们现在任意打出一张牌后就可以宣告听牌啦
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 0,out_card_list = {
            33,
            34,
            35,
            36,
            37,
            1,
            2,
            3,
        },is_can_in_card = false,is_uno_can_xuan_gao_ting = true,is_gang_incard = false, is_can_lizhi = false,in_ting_info = {
            {
                ting_list = {
                    [1] = {
                        is_yi_man = false,
                        left_num = 3,
                        ting_card = 1,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    },
                    [2] = {
                        is_yi_man = false,
                        left_num = 4,
                        ting_card = 4,
                        fang_info = {},
                        is_wu_yi = false,
                        is_zhen_ting = false
                    }
                },
                ["discard_card"] = 1
            },
        },gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true 
    },
    {
        --我们现在任意打出一张牌后，就可以听牌啦，
        --宣告听牌：附露后，玩家只能选择宣告听牌1中明牌听方式，和牌不能开...
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 11,
        content = "CHILL_MAHJONG_TUTORIAL_19",
        focus = 0,
        action = 700,
        target = "OperBtnList/Nodes/Ting",
    },
   
    {
        --check check
        --悠悠麻将有同巡振听，但是无舍张振听
        --我们打1筒，宣告听牌吧
        guide_type = 2,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_20",
        card = 1,
        in_pos = {card = 1,index = 1},
    },
    {
        --自家出牌 1 
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,is_uno_xuan_gao_ting = true,action = 11,card = 1,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        wait = 0,
        auto = true,
    },   
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_uno_xuan_gao_ting",
        data = {user_id = 114408529},
        wait = 0,
        auto = true,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_user_zhen_ting",
        data = {},
        wait = 0,
        auto = true,
    },
    {
        --1p为标记牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_flag",
        data =  {UserID = 114408529,Card = 1},
        auto = true,
        wait = 0.2 ,        
    },
    {
        --轮到下家
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 111045477,check_card_status_map = {[413617111] = true,[111045477] = false}},
        wait = 0.2,
        auto = true,
    },
    {
        --下家打出1p
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 1,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_flag",
        data =  {UserID = 111045477,Card = 1},
        auto = true,
        wait = 0.2 ,  
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[413617111] = false,[111045477] = false}},
        wait = 0.2,
        auto = true,
    },
    {
        --上家摸了一张牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 413617111,in_card = 1,is_can_in_card = false,is_self_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_you = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        --上家pass
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[413617111] = true}},
        wait = 0.2,
        auto = true,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 114408529,check_card_status_map = {[413617111] = true}},
        wait = 0.2,
        auto = true,
    },
    {
        --自己摸到9s
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 25,is_can_in_card = false,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_north = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        --打出9s
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 25,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
    },
    {
        --立直或宣告听牌后，进入模切状态，出牌不需要遵循匹配牌的逻辑，也不会成为新的【匹配牌】，但其他玩家仍可以对明听后模切的牌进行吃碰杠
        -- check check 
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 5,
        content = "CHILL_MAHJONG_TUTORIAL_21",
        focus = 0,
        out_pos = {card = 25,index = 2,user_id = 114408529 },
        offset = {x = 0,y = 20},
    },
    {
        --到下家
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 111045477,check_card_status_map = {[413617111] = true,[111045477] = false}},
        wait = 0.2,
        auto = true,
    },
    {
        --下家打2p
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 2,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
    },
    {
        --指示牌
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_flag",
        data =  {UserID = 111045477,Card = 2},
        auto = true,
        wait = 0.2 ,  
    },
    {
        --到上家
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {[413617111] = false,[111045477] = false}},
        auto = true,
        wait = 0.2 , 
    },
    {
       --上家摸了一张牌
       guide_type = 3,
       ui_type = GuideUIType.Game,
       event_name = "cmd_send_current_action",
       data = {user_id = 413617111,in_card = 1,is_can_in_card = false,is_self_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_you = false,is_nine_cards = false,bu_gang_cards = {}},
       wait = 0.2,
       auto = true    
    },
    {
        --上家行牌禁止
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_ban",
        data = {ban_map = {["413617111"] = 2,}},
        wait = 0.2,
        auto = true    
    },
    {
        --禁牌引导
        --手牌达到18张仍选择过牌时，进入2巡的【行牌禁止】状态，期间无法进行任何操作。【行牌禁止】状态结束后，玩家需要任意打出作为新的【匹配牌】
        guide_type = 1,
        ui_type = GuideUIType.Game,
        style = 30,
        content = "CHILL_MAHJONG_TUTORIAL_22",
        focus = 0,
        static_pos = {x = -100,y = 408,z = 0},
        ctpos = {x = 100,y = -169,z = 0},
    },
    {
        --到自己
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 114408529,check_card_status_map = {}},
        auto = true,
        wait = 0.2 , 
    },
    {
        --摸到9万
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 41,is_can_in_card = false,is_self_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_you = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 41,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
    },
    {
        --到下家
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 114408529,check_card_status_map = {}},
        auto = true,
        wait = 0.2 , 
    },
    {
        --下家出一条
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 17,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
    },
    { 
        --
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 111045477,Card = 17},
        auto = true,
        wait = 0.2,
    },
    {
        --上家行牌禁止round - 1
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_ban",
        data = {ban_map = {["413617111"] = 1,}},
        wait = 0.2,
        auto = true           
    },
    {
        --到自己
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 114408529,check_card_status_map = {}},
        auto = true,
        wait = 0.2 , 
    },
    {
        --摸到2s
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_current_action",
        data = {user_id = 114408529,in_card = 18,is_can_in_card = false,is_self_in_card = true,out_card_list = {},is_gang_incard = false, is_can_lizhi = false,in_ting_info = {},gang_cards = {},is_zi_mo = false,oper_var_time = 0,oper_fixed_time = 0,is_kai_li_zhi = false,is_pull_you = false,is_nine_cards = false,bu_gang_cards = {}},
        wait = 0.2,
        auto = true    
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 114408529,action = 11,card = 18,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
    },
    {
        --到下家
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 111045477,check_card_status_map = {}},
        auto = true,
        wait = 0.2 , 
    },
    {
        --下家打出2s立直
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 111045477,action = 11,card = 18,li_zhi_operate = 0,is_li_zhi = true,li_zhi_type = 1,move_cards_pos = {}},
        auto = true,
        wait = 0.5,
    },
    { 
        --
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 111045477,Card = 18},
        auto = true,
        wait = 0.2,
    },
    {
        --放立直棒
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_li_zhi_brc",
        data = {user_id = 111045477},
        auto = true,
        wait = 0.4
   },
   {
        --到上家
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_action_start",
        data = {user_id = 413617111,check_card_status_map = {}},
        auto = true,
        wait = 0.2,
   },
   {
        --上家行牌禁止round - 1
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_out_card_ban",
        data = {ban_map = {["413617111"] = 0,}},
        wait = 0.2,
        auto = true           
   },
   {
        --上家出2p
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_action_brc",
        data = {user_id = 413617111,action = 11,card = 1,li_zhi_operate = 0,is_li_zhi = false,li_zhi_type = 0,move_cards_pos = {}},
        auto = true,
        wait = 0.2,
   },
    { 
        --
        guide_type = 3,
        event_name = "cmd_out_card_flag",
        ui_type = GuideUIType.Game,
        data =  {UserID = 413617111,Card = 1},
        auto = true,
        wait = 0.2,
    },
   {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_send_other_action",
        data = {oper_var_time = 0,action_list = {7},oper_fixed_time = 0,out_card = 1,user_id = 114408529},
        auto = true,
        wait = 0.2
    },
    {   
        -- 有人打出了和牌所需要的牌！现在可以和牌啦！点击按钮即可和牌！
        guide_type = 2, --同时有UI，出发有实际操作触发
        ui_type = GuideUIType.Game,
        style = 11,
        content = "CHILL_MAHJONG_TUTORIAL_23",
        action = 7,
        target = "OperBtnList/Nodes/Hu"
    },
    {
        --荣和胡牌结束
        guide_type = 3,
        show_new_tag = false,
        mask = true,
        ui_type = GuideUIType.Game,
        event_name = "cmd_game_end",
        data = {
            user_id = 114408529,
            end_type = 0,
            zhong_liu_info = {},
            gang_bao_cards = {cards = {22}},
            win_info = {
                {
                    user_id = 114408529,
                    all_fu = 40,
                    all_point = 18000,
                    user_cards = { 33,33,34,35,36,37,37,37,2,3},
                    all_fang_num = 7,
                    hu_card = 1,
                    is_big_hu = true,
                    bash_points = 0,
                    fang_info = {
                        {
                            fang_type = 3001,
                            fang_num = 1
                        },
                        {
                            fang_type = 50,
                            fang_num = 4
                        },
                        {
                            fang_type = 49,
                            fang_num = 1
                        },
                        {
                            fang_type = 3003,
                            fang_num = 1
                        },
                       
                    },
                    luck_score = 0,
                },
            },
            user_profit = {
                {
                    li_zhi_profit = 0,
                    user_id = 111045477,
                    is_bao_pai = false,
                    point_profit = 0
                },
                {
                    li_zhi_profit = 0,
                    user_id = 413617111,
                    is_bao_pai = false,
                    point_profit = -18000
                },
                {
                    li_zhi_profit = 0,
                    user_id = 114408529,
                    is_bao_pai = false,
                    point_profit = 19000
                }
            }
        },
        auto = true,
        wait = 1,
    },
    {
        --房间结束
        guide_type = 3,
        ui_type = GuideUIType.Game,
        event_name = "cmd_room_end",
        mask = true,
        data = {
            user_data = {
                [1] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = 474,
                    user_id = 114408529,
                    pt_value = 0,
                    point_num = 27400,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = 19*200,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
                [2] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = -10,
                    score = -150,
                    user_id = 111045477,
                    pt_value = 0,
                    point_num = 25000,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = -200,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
                [3] = {
                    last_next_pt = 0,
                    shao_ji_score = 0,
                    luck_score = 0,
                    score = -374,
                    user_id = 413617111,
                    pt_value = 0,
                    point_num = 22600,
                    last_user_pt = 0,
                    rate_value = 0,
                    is_shao_ji = false,
                    coin = -18*200,
                    next_pt_value = 0,
                    user_pt_value = 0
                },
            },
        }
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        auto = true,
        mask = true,
    },
    {
        --单局结算展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 1
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        auto = true,
        mask = true,
    },
    {
        --分数展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 2,
    },
    {
        guide_type = 3,
        ui_type = GuideUIType.Game,
        wait = 2,
        mask = true,
        auto = true,
    },
    {
        --最终结算展示
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 17,
        close_type = 3,
    }
}

--段位战引导
local stage_matching_info = {

    {
        --唉，要带领队员们参加段位评定了吗？不愧是队长呢？
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        audio_name = "wawa",
        content = "GUIDE2026_DAN_1",
        skin_name = "KAIXIN",
        role_scale = 0.6,
        role_offset = {x = -773,y = -1145,z = 0},
        content_offset = {x = 348,y = 217,z = 0},
        role_audio = true,
        show_exit_btn = true,
        log = "guide_rank_1",
        log_arg = 1,
    },
    {
        --在段位战，所有队长对依据PT分被划分为不同段位
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 3,
        view = UIViewDef.Matching,
        role_id = 10001,
        skin_id = 0,
        model = 0,
        role_scale = 0.6,
        skin_name = "WEIXIAO",
        content = "GUIDE2026_DAN_2",
        role_offset = {x = -773,y = -1145,z = 0},
        target = "RTPanel/RTROOT/btnLayout/StageBg",
        offset = {x  = 0,y = 0,z = 0},
        size = { x = 256,y = 73 },
        content_offset = { x = 300,y = -440,z = 0},
        log = "guide_rank_1",
        log_arg = 2,
        mask_alpha = 0.8,
    },
    {

        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 19,
        role_show = false,
        guide_target = "promotionEnter",
        target = "RTPanel/RTROOT/btnLayout/StageBg/normalLayout/Bg",
        pos = {x = -1094,y = 283.65 },
        size = {x = 928,y = 1638},
        btype = 0,
        log = "guide_rank_1",
        log_arg = 3,
    },
    {
        --为了创造一个公平和。。。。
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        view = UIViewDef.PromotionInfo,
        target = "AnimRoot/Center/Bg/Scroll View/Viewport/Content/ContentBg/GuideRank",
        offset = { x = 0 ,y = 0,z = 0},
        size = { x = 1554,y = 306 },
        content_offset = { x = -200,y = -300,z = 0},
        content = "GUIDE2026_DAN_3",
        log = "guide_rank_1",
        log_arg = 4,
        disable_guide = true,
    },
    {
        --段位越高，能进入的道场越高，目前队长是初登场，可以参考
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        view = UIViewDef.PromotionInfo,
        target = "AnimRoot/Center/Bg/Scroll View/Viewport/Content/ContentBg/GuideInfo",
        offset = { x = 0 ,y = 10,z = 0},
        size = { x = 1790,y = 294 },
        content_offset = { x = -100,y = 360,z = 0},
        content = "GUIDE2026_DAN_4",
        log = "guide_rank_1",
        log_arg = 5,
        disable_guide = true,
    },

}

local stage_matching_game = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        offset = {x = 0,y = -70,z = 0},
        size = { x = 780,y = 162 },
        content_offset = { x = -900,y = 46,z = 0},    
        content = "GUIDE2026_DAN_5",
        view = UIViewDef.Matching,
        target = "Center/ContentBg/GuideTarget",
        en_font_size = 28,
    },
}

local stage_matching_game_3 = {
    {
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        offset = {x = 0,y = -70,z = 0},
        size = { x = 780,y = 162 },
        content_offset = { x = -900,y = 46,z = 0},    
        content = "GUIDE2026_DAN_5",
        view = UIViewDef.Matching,
        target = "Center/ContentBg/GuideTarget",
        en_font_size = 28,
    },
}


local stage_newer_guide = {
    {
        --在新人队长试炼中，队长能快速熟悉的重要系统。
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        offset = {x = -0,y = 0,z = 0},
        size = { x = 536,y = 219 },
        view = UIViewDef.NewbieAreaMain,
        target = "AnimRoot/LeftBottom/Node/NewCaptain",
        content_offset = { x = 100,y = 300,z = 0},    
        content = "GUIDE2026_NEWBIE_1",    
    },
    {
        --在新人队长试炼中，队长能快速熟悉的重要系统。
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        view = UIViewDef.NewbieAreaMain,
        target = "AnimRoot/LeftBottom/Node/qltsButton",   
        content_type = 2,
        offset = {x = 0,y = 0,z = 0},
        size = { x = 395,y = 150 },
        content_offset = { x = 200,y = 300,z = 0}, 
        content = "GUIDE2026_NEWBIE_2",    
    }
}


local stage_newer_book = {

    {
        --我们为队长规划了清晰的麻将成长路线呢~
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        offset = {x = 0,y = -50,z = 0},
        size = { x = 198,y = 444 },
        view = UIViewDef.NewbieAreaMajhongUpgrageMain,
        target = "AnimRoot/Center/Tabs/upgradebutton",
        content_offset = { x = 600,y = 0,z = 0},    
        content = "GUIDE2026_NEWBIE_3",    
        touch_dir = true,
    }
}


local stage_ab_test = {
    {
        --ABTest弹框
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 34,
        content_type = 3,
        role_id = 10002,
        skin_id = 0,
        model = 0,
        role_scale = 0.6,
        content = "GUIDE2026_GAMEGUIDE",
        audio_name = "alielie",
        role_audio = true,
        skin_name = "KAIXIN",
        role_offset = {x = -400,y = -880,z = 0},
        offset = {x  = -70,y = 0,z = 0},
        size = { x = 256,y = 73 },
        content_offset = { x = 305,y = 255,z = 0},
    },
    {
        ui_type = GuideUIType.GuideDir,
    },
}


local stage_fan_info = {
    {
        --队长可以点击役种查看他们的说明哦
        guide_type = 5,
        ui_type = GuideUIType.Game,
        style = 33,
        content_type = 2,
        offset = {x = -0,y = 0,z = 0},
        size = { x = 502,y = 125 },
        view = UIViewDef.GameResultSingle,
        target = "LeftTop/Root/GuideNode",
        arrow_dir = 3,
        content_offset = { x = 200,y = -220,z = 0},    
        content = "zhique_practice_settle_guide_tip",    
    },
}

local stage_club_info = {
    {
        --队长试炼引导
        guide_type = 1,
        ui_type = GuideUIType.Game,
        role_show = false,
        style = 19,
        guide_target = "clubEnter",
        content = "Club_Unlock_Tips",
        btype = 15,
        target = "ChildView/RBPanel/RB/ClubBtn"
    },
}



------CONFIG END----------------------------------------------------------------------------------------------------------------------------------------------------------------------


--总的新手
local stage_config = {

    --分支ABC？
    [1] = stage_1,
    [2] = stage_2,
    [3] = stage_3,
    [4] = stage_4,

    --其他引导
    [999] = guide_stage999_config,  --新角色界面引导
    [1001] = guide_stage1001_config, --引导点击养成
    [1003] = guide_stage1003_config, --引导取名称
    [1005] = guide_stage1005_config, --新手队长试炼引导
    [1007] = guide_stage1007_config, --友人房CPU
    [1009] = guide_stage1009_config, --好感度
    [2001] = guide_stage2001_config, --福利
    [2062] = guide_stage2062_config,--查看麻将术语馆
    [2063] = guide_stage2063_config,--客服系统
    [2064] = stage_youyou_page,
    [2065] = stage_youyou_game,
    [2070] = guide_newbiearea_ranked,--新手专区段位引导
    [2072] = guide_newbiearea_mahjiong_study,--新手专区智雀学院引导

    [3001] = guide_role_panel, --雀士引导
    [3002] = guide_charging_open, --养成引导
    [3003] = guide_charging_gift, --养成送礼引导
    [3004] = guide_practice_preparation_help, --段位战引导 流程A-1
    [3005] = guide_practice_preparation_jump, --段位战引导 流程A-2
    [3006] = guide_practice_preparation_not_done, --段位战引导 流程B-1
    [3007] = guide_practice_preparation_open, --备战清单打开
    [3008] = guide_practice_preparation_done, --备战清单完成
    [4000] = stage_matching_info,
    [4001] = stage_matching_game,
    [4002] = stage_newer_guide,
    [4003] = stage_newer_book,
    [4004] = stage_ab_test,
    [4005] = stage_16_new,
    [4006] = stage_matching_game_3,
    [4007] = stage_fan_info,
    [4008] = stage_club_info,
}

--分支 ：A
local stage_config_A = {

    [5]  = stage_5,
    [6]  = stage_6,
    [7]  = stage_7,
    [8]  = stage_8,
    [9]  = stage_9,
    [10] = stage_10,
    [11] = stage_11,
    [12] = stage_12,
    [13] = stage_13,
    [14] = stage_14,
    [15] = stage_15,
    [16] = stage_16_new,
}
local stage_config_A_Ex = {
    [6] = stage_6,
    [7] = stage_8,
    [8] = stage_10,
    [9] = stage_11,
    [10] = stage_12,
    [11] = stage_14,
    [12] = stage_16_new,
}

--分支 ：B

local stage_config_B = {

    [5] = stage_5,
    [6] = stage_7,
    [7] = stage_8,
    [8] = stage_9,
    [9] = stage_10,
    [10] = stage_11,
    [11] = stage_12,
    [12] = stage_13,
    [13] = stage_14,
    [14] = stage_15,
    [15] = stage_16_new,
}

local stage_config_B_Ex = {
    [8] = stage_8,
    [9] = stage_10,
    [10] = stage_11,
    [11] = stage_12,
    [12] = stage_14,
    [13] = stage_16_new,
}

--分支 ：C
local stage_config_C = {
    [5] = stage_5,
    [6] = stage_7,
    [7] = stage_8,
    [8] = stage_9,
    [9] = stage_13,
    [10] = stage_15,
    [11] = stage_16_new,
}

local stage_config_C_Ex = {
    [8] = stage_8,
    [9] = stage_16_new,
}

local stage_config_TW = {

    [8] = stage_8,
    [9] = stage_16_new,
}


--分支 ：R 回看
local stage_config_R = {

    [5] = stage_1,
    [6] = stage_3,
    [7] = stage_5,
    [8] = stage_6,
    [9] = stage_7,
    [10] = stage_9,

    [11] = stage_10,
    [12] = stage_11,
    [13] = stage_12,
    [14] = stage_13,
    [15] = stage_14,
    [16] = stage_15,
}

local _instance
--初始化R
function M:Init()
    _instance = self
    self.guide_stage = 2
    self.is_get_reward = false
    self.is_cost_gift = false
    self.is_draw_card = false
    self.is_ccontinue = false
    self.is_hide_role = true
    self.my_user_id = nil
    self.is_re_view = false
    self.is_newbieArea = false
    self.see_re_view = false
    self.point_step = nil
    --各个阶段的步骤
    self.guide_user_id = 114408529
    self.guide_steps = {}
    self.enter_room_data = {}
    self.game_start_data = nil
    self.newer_last_stage = 1000
    self.is_continuous_review = false
    self.truly_win_info = nil
    self.guide_select = 0
    self.sub_select = 0
    self.is_wait = false
    self.enter_match = false  --进入到段位战
    self.select_tw = false
    self.guide_club = false
end

--设置用户id
function M:SetUserId(user_id)
    self.my_user_id = user_id
end

--分支选择2，是否带剧情
function M:SetGuideConfigEx(selectRoot,selectSub,selectTw)
    
    self.guide_select = selectRoot
    self.sub_select = selectSub
    self.select_tw = selectTw 

    local other_config = {}
    if selectTw then
        --台麻
        other_config = stage_config_TW
        self.newer_last_stage = 9

    elseif selectRoot == 1 then
        if selectSub == 1 then
            other_config = stage_config_A
            self.newer_last_stage = 16
        else
            other_config = stage_config_A_Ex
            self.newer_last_stage = 12
        end
    elseif selectRoot == 2 then

        if selectSub == 1 then
            other_config = stage_config_B
            self.newer_last_stage = 15
        else
            other_config = stage_config_B_Ex
            self.newer_last_stage = 13
        end
    elseif selectRoot == 3 then
        if selectSub == 1 then
            other_config = stage_config_C
            self.newer_last_stage = 11
        else
            other_config = stage_config_C_Ex
            self.newer_last_stage = 9
        end
    elseif selectRoot == 4 then
        --回看
        other_config = stage_config_R
        self.newer_last_stage = 16
    end

    --补进去
    for k,v in pairs(other_config or {}) do
        stage_config[k] = v
    end
end

--继续引导
function M:ContinueGuide(select,subSelect,stage,selectTw)
    if select == nil then
        select = 0
    end

    if select == 0 then
        select = 1
    end

    if subSelect == 0 then
        subSelect = 1
    end

    self:SetGuideConfigEx(select,subSelect,selectTw)
    --这里判断一下当前的步骤到了哪
    for k,data in pairs(stage_config or {}) do
        for _,v in pairs(data or {}) do
            if v.cache_start then
                if v.cache_start.stage == stage and k <= 100 then
                    self.guide_stage = k
                    return
                end
            end
        end
    end
end

function M:GetLastNewerStage()
    return self.newer_last_stage
end

function M:StartNewRoleGuide( ... )
    self.guide_stage = 999;
    self:StartGuide();
end

function M:StartSpecialGuide(stage)
    self.guide_stage = stage;
    self.guide_steps[self.guide_stage] = nil;
    self:StartGuide();
end

--判断当前的引导是否在牌桌内
function M:GetIsInTableGuide(select,subSelect,stage)
    if select == 1 then
        local tb_stage = {}
        if subSelect == 1 then
            tb_stage = {
                [6] = true,
                [10] = true,
                [11] = true,
                [12] = true,
                [14] = true,
            }
        else
            tb_stage = {
                [6] = true,
                [8] = true,
                [9] = true,
                [10] = true,
                [11] = true,
            }
        end
        if tb_stage[stage] then
            return true
        end
    end

    if select == 2 then
        local tb_stage = {}
        if subSelect == 1 then
            tb_stage = {
                [9] = true,
                [10] = true,
                [11] = true,
                [13] = true,
            }
        else
            tb_stage = {
                [9] = true,
                [10] = true,
                [11] = true,
                [12] = true,
            }
        end
        if tb_stage[stage] then
            return true
        end
    end
    return false
end

function M:GetGuideSelect()
    return self.guide_select
end

function M:GetGuideSubSelect()
    return self.sub_select
end

function M:SetTrulyWinInfo(data)
    self.truly_win_info = data
end

function M:GetTrulyWinInfo(data)
    return self.truly_win_info
end


function M:GetSelectTw()
    return self.select_tw
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:SetIsGuide(b)
    self.is_in_guide = b
end

function M:GetIsGuide()
    return self.is_in_guide
end

function M:GetHideRole()
    return self.is_hide_role
end

function M:SetHideRole(flag)
    self.is_hide_role = flag
end

function M:GetGuideStage()
    return self.guide_stage
end

function M:GetNodeId()
    local stage_cfg_item = stage_config[self.guide_stage]
    for k,v in pairs(stage_cfg_item or {}) do
        if v.cache_start then
            return v.cache_start.stage
        end
    end
    return nil
end

function M:GetGuideStep()
    local step = self.guide_steps[self.guide_stage]
    if step == nil then
        step = 1
        self.guide_steps[self.guide_stage] = step
    end
    return step
end

function M:AddGuideStep()
    local step = self.guide_steps[self.guide_stage]
    if step == nil then
        step = 1
        self.guide_steps[self.guide_stage] = step
    else
        step = step + 1
        self.guide_steps[self.guide_stage] = step
    end
end

function M:AddGuideStage()
    self.guide_stage = self.guide_stage + 1
end

function M:SetIsGetReward(flag)
    
    self.is_get_reward = flag
end

function M:SetIsCostGift(flag)
    self.is_cost_gift = flag
end

function M:SetIsDrawCard(flag)
    self.is_draw_card = flag
end

function M:GetCurGuideCfg()
    local stage_cfg_item = stage_config[self.guide_stage]
    if stage_cfg_item ~= nil then
        local step = self:GetGuideStep()
        return stage_cfg_item[step]
    else
        logError("GetCurGuideCfg stage_cfg_item is nil %s", self.guide_stage)
    end
end

function M:GetGuideUserId()
    return self.guide_user_id 
end

function M:GetIsSkipStuEnd()

    return self.is_skip_to_stu_end
end

function M:SetSkipToStuEnd(flag)
    self.is_skip_to_stu_end = flag
end

--设置打点步数
function M:SetPointStep(point_step)
    self.point_step = point_step
end

function M:GetPointStep()
    return self.point_step
end

function M:IsLastStep()
    local stage_cfg_item = stage_config[self.guide_stage]
    if stage_cfg_item ~= nil then
        local step = self:GetGuideStep()
        if step == #stage_cfg_item then
            return true
        else
            return false
        end
    else
        logError("IsLastStep stage_cfg_item is nil %s", self.guide_stage)
    end
end

function M:HideAllGuideViewExcept(ui_type)

    if ui_type ~= GuideUIType.Dialog then
        UIHelper.HideView(UIViewDef.GuideDialog)
    end
    if ui_type ~= GuideUIType.Mask then
        UIHelper.HideView(UIViewDef.GuideMask)
    end
    if ui_type ~= GuideUIType.GuideName then
        UIHelper.HideView(UIViewDef.GuideName)
    end
    if ui_type ~= GuideUIType.Confirm then
        UIHelper.HideView(UIViewDef.CommonConfirm)
    end
    if ui_type ~= GuideUIType.Choose then
        UIHelper.HideView(UIViewDef.GuideChoose)
    end
    if ui_type ~= GuideUIType.TeachChoose then
        UIHelper.HideView(UIViewDef.TeachChoose)
    end

    if ui_type ~= GuideUIType.Game then
        UIHelper.HideView(UIViewDef.GuideGame)
    end

    if ui_type ~= GuideUIType.GuideDir then
        UIHelper.HideView(UIViewDef.GuideDirection)
    end

end

function M:ExeGuideStep()
    local guide_cfg_item = self:GetCurGuideCfg()
    local ui_type = guide_cfg_item.ui_type
    if self.is_in_guide then
        --缓存(开始)   
        if guide_cfg_item.cache_start then
            self:SetCacheGuide(guide_cfg_item.cache_start.type,guide_cfg_item.cache_start.stage)
        end
        --缓存(结束)
        if guide_cfg_item.cache_end then
            self:SetCacheGuide(guide_cfg_item.cache_end.type,guide_cfg_item.cache_end.stage)
        end

        if guide_cfg_item.active_log then
            CommonHelper.GameFlowLog("tutorial_activation",nil,nil,guide_cfg_item.active_log)
        end
    end

    if guide_cfg_item.flow_log_key then
        CommonHelper.GameFlowLog(guide_cfg_item.flow_log_key, guide_cfg_item.flow_log_param5, guide_cfg_item.flow_log_param4, guide_cfg_item.flow_log_param3, guide_cfg_item.flow_log_param2, guide_cfg_item.flow_log_param1)
    end

    self:HideAllGuideViewExcept(ui_type)

    if ui_type == GuideUIType.Dialog then
        UIHelper.ShowView(UIViewDef.GuideDialog)
    elseif ui_type == GuideUIType.Mask then
        UIHelper.ShowView(UIViewDef.GuideMask)
    elseif ui_type == GuideUIType.Name then
        UIHelper.ShowView(UIViewDef.GuideName)
    elseif ui_type == GuideUIType.Confirm then
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr[guide_cfg_item.content], function()
            --ok
            self:GoToNextStep()
        end, function()
            self.guide_stage = 4
            self:GoToNextStep()
        end, nil, i18NStr[guide_cfg_item.bnt_name_1], i18NStr[guide_cfg_item.bnt_name_2], true)
    elseif ui_type == GuideUIType.Choose then
        UIHelper.ShowView(UIViewDef.GuideChoose)
    elseif ui_type == GuideUIType.Game then
        UIHelper.ShowView(UIViewDef.GuideGame)
    elseif ui_type == GuideUIType.TeachChoose then
        UIHelper.ShowView(UIViewDef.TeachChoose)
    elseif ui_type == GuideUIType.PracticePreparationAnim then
        UIHelper.ShowView(UIViewDef.PracticePreparationAnim)
    elseif ui_type == GuideUIType.GuideDir then
        UIHelper.ShowView(UIViewDef.GuideDirection)
    else
        logError("unhandle ui_type = %s, %s", ui_type, TableUtil.ToString(guide_cfg_item))
    end
end

function M:GoToNextStep()

    if self:IsLastStep() then
        if self.is_in_guide  then
            self:AddGuideStage()
            --終止新手引導
            if self.guide_stage > self.newer_last_stage then
                --结算引导
                self.is_in_guide = false
                self.is_skip_to_stu_end = false
                self:HideAllGuideViewExcept()
                Event.Brocast(InternalEvt.on_guide_end)
                CommonHelper.GameLogEvent(EnumDefine.LogEventID.FinishGuide)
                if not self.enter_match then
                    local archivesModel = GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
                    archivesModel:userRoleCombineInfoAll()
                    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,nil, nil, nil,nil,nil)
                end
                CommonHelper.AdjustTrackEvent("16mt6v");
                return
            end
            self:ExeGuideStep()
        elseif self.is_re_view then
            self:AddGuideStage()
            if self.is_continuous_review then
                if self.guide_stage > self.newer_last_stage then
                    --重置
                    self.is_re_view = false
                    self.is_continuous_review = false
                    self.is_newbieArea = false
                    self:HideAllGuideViewExcept()
                    return
                end
                self:ExeGuideStep()
            else
                --重置
                self.is_re_view = false
                self.is_continuous_review = false
                self.is_newbieArea = false
                self:HideAllGuideViewExcept()
            end
        else
            --非新手引导 则不继续
            self:HideAllGuideViewExcept()
        end
        Event.Brocast(InternalEvt.on_guide_trigger_end,self.guide_stage)
    else
        self:AddGuideStep()
        self:ExeGuideStep()
    end
end

function M:ResetStageStep()
    self.guide_steps = {}
end

function M:StartGuide()

    self:ExeGuideStep()
    Event.Brocast(InternalEvt.on_guide_start)
end


function M:SetEnterMatch(flag)
    self.enter_match = flag
end

function M:SetIsReview(flag,is_continuous_review,isNewbieArea,fromZhique)
    self.is_re_view = flag
    self.see_re_view = flag
    self.is_continuous_review = is_continuous_review
    self.is_newbieArea = isNewbieArea
    self.is_fromZhique = fromZhique
end

function M:GetSeeReview()
    return self.see_re_view
end

function M:GetIsReview()
    return self.is_re_view ,self.is_continuous_review,self.is_newbieArea,self.is_fromZhique
end

function M:SkipToStage(stage)
    self.guide_stage = stage
    self.guide_steps[self.guide_stage] = nil
end

function M:GuideTarget(idx,step,style,content)
    self.guide_steps[idx] = step
    stage_config[idx].style = style
    stage_config[idx].content = content 
    self:ExeGuideStep()
end

--是否跳过宝牌指示动作
function M:GetSkipBaoPaiShowAni()

    return skip_baopai_aim[self.guide_stage]
end

function M:IsCanShowWuYiZhenTingTips()
    local proce = GameModules.ProceMgr:GetCurrProce()
    if proce == nil then
        return false
    end

    local game = proce:GetGame()
    if not game then
        return false
    end

    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)

    if game.game_type == EGameType.Replay or replayModel:GetIsWatching() then
        return false
    end

    local enterRoomData = game:GetEnterRoomData()
    --段位战，自建赛（段位战规则），友人房普通模式，一局战
    local flag1 = enterRoomData.options.stage_type == 1
    local flag2 = enterRoomData.options.self_rule_type == 4
    local flag3 = enterRoomData.options.game_play == EnumDefine.GamePlayType.Friend and enterRoomData.options.game_mode == EnumDefine.GameModeType.Normal
    local flag4 = enterRoomData.options.game_play == EnumDefine.GamePlayType.OneRoundFight or enterRoomData.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby
    local flag5 = enterRoomData.options.game_play == EnumDefine.GamePlayType.MahjongStudy
    return GameParam.WuYiTipFlag and (flag1 or flag2 or flag3 or flag4 or flag5) 
end

---获取对局中所有玩家装备的装饰品 角色 皮肤 角色音效 表情 桌框 桌布 立直音乐 背景音乐
function M:GetAllPlayersEquips()
    local enter_room_data = self:GetEnterRoomData();

    local mustLoads = {};
    local notImportantLoads = {};
    local roleSkill = {};
    if enter_room_data == nil then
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
    local myUserID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    for i,playerData in pairs(enter_room_data.players or {}) do
        local userData = playerData.user
        if notImportantLoads[EResType.Audios] == nil then
            notImportantLoads[EResType.Audios] = {};
        end
        if notImportantLoads[EResType.Audio] == nil  then
            notImportantLoads[EResType.Audio] = {};
        end
        if notImportantLoads[EResType.Icon_Gif] == nil  then
            notImportantLoads[EResType.Icon_Gif] = {};
        end
        if userData.role_id and userData.role_id ~= 0 then
            notImportantLoads[EResType.Audios][userData.role_id] = userData.role_id--角色语音
            notImportantLoads[EResType.Icon_Gif][userData.role_id] = userData.role_id--角色表情
        end
        if userData.riichi_music_id and userData.riichi_music_id ~= 0 then
            notImportantLoads[EResType.Audio][userData.riichi_music_id] = userData.riichi_music_id--立直音乐
        end
    end
    return mustLoads, notImportantLoads,roleSkill;
end

--region-----------------------------------------以下为玩牌引导的模拟数据----------------------------

function M:GetEnterRoomData()
    local enter_room_data = {}
    local players = {}
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserBaseData(4)
    local my_nick_name = user_base_data.nickname


    local enter_data_idx = 0 --第一场
    if self.is_re_view then
        if self.guide_stage == 8 then
            enter_data_idx = 1 
        elseif self.guide_stage == 15 then --最后一场
            enter_data_idx = 3
        else
            enter_data_idx = 2
        end
    else
        if self.guide_stage == 6 then
            enter_data_idx = 1 
        elseif self.guide_stage == 14 then
            enter_data_idx = 3
        else
            enter_data_idx = 2
        end
    end
    
    if self.guide_stage == 2065 then
        --悠悠麻将玩法房间

        players = {
            [1] =  {

                --东
                user = {
                    match_music_id = 0,
                    nickname = my_nick_name,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 114408529,
                    skin_id = 0,
                    riichi_music_id = 20001,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 10001,
                    profile_frame_id = 30000,
                    title_id = 0,
                    stage_level = 1,
                },
                position_at = 0,
                hand_chips = 50000,
            },
            [2] =  {
                --南
                user = {
                    match_music_id = 0,
                    nickname = i18NStr.role_name_10007,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 111045477,
                    skin_id = 0,
                    riichi_music_id = 20001,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 10007,
                    profile_frame_id = 30507,
                    title_id = 10001,
                    stage_level = 1,
                },
                position_at = 1,
                hand_chips = 50000,
            },
            [3] = {

                --西
                user = {
                    match_music_id = 0,
                    nickname = i18NStr.role_name_20001,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 413617111,
                    skin_id = 0,
                    riichi_music_id = 20001,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 20001,
                    profile_frame_id = 30571,
                    title_id = 10108,
                    stage_level = 1,
                },
                position_at = 2,
                hand_chips = 50000,
        },   
    }

        local options = {}
        options = {
            ["is_gang_pay"] = true,
            ["game_play"] = EnumDefine.GamePlayType.YouYou,
            ["round"] = 1,
            ["viewDef"] = {
                  ["viewPath"] = "UIView/Replay",
                  ["viewName"] = "LogView",
                  ["viewLayer"] = 4,
                  ["prefabName"] = "LogPanel",
            },
            ["is_luck"] = false,
            ["is_ge_mu"] = false,
            ["is_kai_li_zhi"] = false,
            ["is_shao_ji"] = false,
            ["is_convenient_tips"] = true,
            ["init_points"] = 25000,
            ["player_count"] = 3,
            ["stage_type"] = 1,
            ["game_mode"] =  EnumDefine.GameModeType.YouYou,
        }
        enter_room_data.players = players
        enter_room_data.options = options
        self.enter_room_data = enter_room_data
        return enter_room_data
    end
    
    --第一场
    if enter_data_idx == 1 then

            players = {
                [1] = {
                    --南
                    user = {
                        match_music_id = 0,
                        nickname = i18NStr.role_name_10014,
                        riichi_stick_id = 13001,
                        head_tag = 0,
                        tablecloth_id = 15001,
                        user_id = 317540761,
                        skin_id = 0,
                        riichi_music_id = 0,
                        game_music_id = 0,
                        card_back_id = 0,
                        special_effect_id = 16001,
                        role_id = 10014,
                        profile_frame_id = 30514,
                        title_id = 15001,
                        stage_level = 1,
                    },
                    position_at = 0,
                    hand_chips = 25000,
                },
                [2] =  {
                    --西
                    user = {
                        match_music_id = 0,
                        nickname = i18NStr.role_name_10009,
                        riichi_stick_id = 13001,
                        head_tag = 0,
                        tablecloth_id = 15001,
                        user_id = 111045477,
                        skin_id = 0,
                        riichi_music_id = 0,
                        game_music_id = 0,
                        card_back_id = 0,
                        special_effect_id = 16001,
                        role_id = 10009,
                        profile_frame_id = 30509,
                        title_id = 10001,
                        stage_level = 1,
                    },
                    position_at = 1,
                    hand_chips = 25000,
                },
                [3] = {
                    --北
                    user = {
                        match_music_id = 0,
                        nickname = i18NStr.role_name_10010,
                        riichi_stick_id = 13001,
                        head_tag = 0,
                        tablecloth_id = 15001,
                        user_id = 413617111,
                        skin_id = 0,
                        riichi_music_id = 0,
                        game_music_id = 0,
                        card_back_id = 0,
                        special_effect_id = 16001,
                        role_id = 10010,
                        profile_frame_id = 30510,
                        title_id = 15004,
                        stage_level = 1,
                    },
                    position_at = 2,
                    hand_chips = 25000,
                },
                [4] =  {
                    user = {
                        match_music_id = 0,
                        nickname = my_nick_name,
                        riichi_stick_id = 13001,
                        head_tag = 0,
                        tablecloth_id = 15001,
                        user_id = 114408529,
                        skin_id = 0,
                        riichi_music_id = 0,
                        game_music_id = 0,
                        card_back_id = 0,
                        special_effect_id = 16001,
                        role_id = 10001,
                        profile_frame_id = 30000,
                        title_id = 0,
                        stage_level = 1,
                    },
                    position_at = 3,
                    hand_chips = 25000,
                }
        }
    elseif enter_data_idx == 3 then
        --做个大牌更新
        players = {
            [1] = {
                --南
                user = {
                    match_music_id = 0,
                    nickname = i18NStr.role_name_10006,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 317540761,
                    skin_id = 0,
                    riichi_music_id = 0,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 10006,
                    profile_frame_id = 30506,
                    title_id = 15002,
                    stage_level = 1,
                },
                position_at = 0,
                hand_chips = 25000,
            },
            [2] =  {
                --西
                user = {
                    match_music_id = 0,
                    nickname = i18NStr.story_role_name_300109,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 111045477,
                    skin_id = 0,
                    riichi_music_id = 0,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 20002,
                    profile_frame_id = 30572,
                    title_id = 10301,
                    stage_level = 1,
                },
                position_at = 1,
                hand_chips = 25000,
            },
            [3] = {
                --北
                user = {
                    match_music_id = 0,
                    nickname = i18NStr.role_name_10005,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 413617111,
                    skin_id = 0,
                    riichi_music_id = 0,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 10005,
                    profile_frame_id = 30505,
                    title_id = 12003,
                    stage_level = 1,
                },
                position_at = 2,
                hand_chips = 25000,
            },
            [4] =  {
                user = {
                    match_music_id = 0,
                    nickname = my_nick_name,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 114408529,
                    skin_id = 0,
                    riichi_music_id = 0,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 10001,
                    profile_frame_id = 30000,
                    title_id = 0,
                    stage_level = 1,
                },
                position_at = 3,
                hand_chips = 25000,
            }
        }
    else

          players = {
                [1] = {
                    --东
                    user = {
                        match_music_id = 0,
                        nickname = i18NStr.role_name_10003,
                        riichi_stick_id = 13001,
                        head_tag = 0,
                        tablecloth_id = 15001,
                        user_id = 317540761,
                        skin_id = 0,
                        riichi_music_id = 0,
                        game_music_id = 0,
                        card_back_id = 0,
                        special_effect_id = 16001,
                        role_id = 10003,
                        profile_frame_id = 30503,
                        title_id = 10303,
                        stage_level = 1,
                    },
                    position_at = 0,
                    hand_chips = 25000,
                },
                [2] =  {
                    --南
                    user = {
                        match_music_id = 0,
                        nickname = i18NStr.role_name_10007,
                        riichi_stick_id = 13001,
                        head_tag = 0,
                        tablecloth_id = 15001,
                        user_id = 111045477,
                        skin_id = 0,
                        riichi_music_id = 0,
                        game_music_id = 0,
                        card_back_id = 0,
                        special_effect_id = 16001,
                        role_id = 10007,
                        profile_frame_id = 30507,
                        title_id = 10001,
                        stage_level = 1,
                    },
                    position_at = 1,
                    hand_chips = 25000,
                },
                [3] = {
    
                    --西
                    user = {
                        match_music_id = 0,
                        nickname = i18NStr.role_name_20001,
                        riichi_stick_id = 13001,
                        head_tag = 0,
                        tablecloth_id = 15001,
                        user_id = 413617111,
                        skin_id = 0,
                        riichi_music_id = 0,
                        game_music_id = 0,
                        card_back_id = 0,
                        special_effect_id = 16001,
                        role_id = 20001,
                        profile_frame_id = 30571,
                        title_id = 10108,
                        stage_level = 1,
                    },
                    position_at = 2,
                    hand_chips = 25000,
            },
            [4] =  {
    
                --北
                user = {
                    match_music_id = 0,
                    nickname = my_nick_name,
                    riichi_stick_id = 13001,
                    head_tag = 0,
                    tablecloth_id = 15001,
                    user_id = 114408529,
                    skin_id = 0,
                    riichi_music_id = 0,
                    game_music_id = 0,
                    card_back_id = 0,
                    special_effect_id = 16001,
                    role_id = 10001,
                    profile_frame_id = 30000,
                    title_id = 0,
                    stage_level = 1,
                },
                position_at = 3,
                hand_chips = 25000,
            }    
        }
    end

    local options = {}
    options = {
        ["is_gang_pay"] = true,
        ["game_play"] = 1002,
        ["round"] = 1,
        ["viewDef"] = {
              ["viewPath"] = "UIView/Replay",
              ["viewName"] = "LogView",
              ["viewLayer"] = 4,
              ["prefabName"] = "LogPanel",
        },
        ["is_luck"] = false,
        ["is_ge_mu"] = false,
        ["is_kai_li_zhi"] = false,
        ["is_shao_ji"] = false,
        ["is_convenient_tips"] = true,
        ["init_points"] = 25000,
        ["player_count"] = 4,
        ["stage_type"] = 1,
    }
    enter_room_data.players = players
    enter_room_data.options = options
    self.enter_room_data = enter_room_data
    return enter_room_data
end

function M:SetGameStartData(data)

    self.game_start_data = TableUtil.CloneTable(data)
end

function M:GetGameStartData()
    return self.game_start_data 
end

function M:GetPlayerData(user_id)
    if self.enter_room_data == nil then
        logError("enter_room_data is nil")
        return
    end
    for k,player in pairs(self.enter_room_data.players or {}) do
        if player.user.user_id == user_id then 
            return player
        end
    end
end

function M:SetIsWait(flag)
    self.is_wait = flag
end

function M:GetIsWait()
    return self.is_wait
end

function M:SetCacheGuide(event_type,stage)
    self:newGuidanceCourse(stage,event_type,self.guide_select,self.sub_select)
end

function M:SetGuideClub(flag)
    self.guide_club = flag
end

function M:GetGuideClub()
    return self.guide_club
end



--请求记录状态
function M:newGuidanceCourse(nodeID,eventType,userType,storyType)
    local data = {nodeID = nodeID,eventType = eventType,userType = userType,storyType = storyType}
    HttpUtil.MjGamePost("users/newGuidanceCourse", data, RSP.newGuidanceCourse, data)
end

function M:userGuide(options)
    local data = {options = options}
    HttpUtil.MjGamePost("activity/userGuide", data, RSP.userGuide, data)
end

function M:selectGameFavor(option,scene)
    local data = {option = option,scene}
    HttpUtil.MjGamePost("users/selectGameFavor", data, RSP.selectGameFavor, data)
end

function RSP.newGuidanceCourse(ret_data,req_data)
    --选项ABC
end

function RSP.userGuide(ret_date,req_data)
    
end

function RSP.selectGameFavor(ret_data,req_data)
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    sdkModel:SetTaiwanStageSelect(false)
    Event.Brocast(InternalEvt.selectGameFavor,ret_data.data,req_data)
end

return M
