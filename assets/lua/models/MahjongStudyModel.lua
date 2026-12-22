--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/09/29 14:26:42
    Comment: 
]]

local M = class()
local CalculateFuType = EnumDefine.CalculateFuType
local CardShowType = EnumDefine.CardShowType
local TimerTable = require "Common/TimerTable"
--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.mahjong_study_tosign      = "mahjong_study_tosign"
InternalEvt.mahjong_study_endkeep     = "mahjong_study_endkeep"
InternalEvt.mahjong_qa_end_inprocess  = "mahjong_qa_end_inprocess"
InternalEvt.check_dora_jump           = "check_dora_jump"
InternalEvt.mahjong_check_end         = "mahjong_check_end"
InternalEvt.mahjong_tryagain          = "mahjong_tryagain"
InternalEvt.mahjong_pk_end_inprocess  = "mahjong_pk_end_inprocess"
InternalEvt.mahjong_pk_next_qa        = "mahjong_pk_next_qa"
InternalEvt.mahjong_pk_data_sync      = "mahjong_pk_data_sync"
InternalEvt.mahjong_pk_answer_timeout = "mahjong_pk_answer_timeout" --答题超时
InternalEvt.mahjong_pk_ctrl           = "mahjong_pk_ctrl"
InternalEvt.mahjong_pk_preview_done   = "mahjong_pk_preview_done"
InternalEvt.mahjong_pk_close_start    = "mahjong_pk_close_start"
InternalEvt.mahjong_pk_review         = "mahjong_pk_review"
InternalEvt.mahjong_px_select         = "mahjong_px_select"
InternalEvt.mahjong_px_clean          = "mahjong_px_clean"
InternalEvt.mahjong_px_anlying        = "mahjong_px_anlying"
InternalEvt.mahjong_px_qa_end         = "mahjong_px_qa_end"

NetEvt.GetMjLearnQuestion             = "GetMjLearnQuestion"
NetEvt.answerMjLearnQuestion          = "answerMjLearnQuestion"
NetEvt.mjPracticeHome                 = "mjPracticeHome"
NetEvt.mjPracticePreparation          = "mjPracticePreparation"
NetEvt.getMjPracticeUser              = "getMjPracticeUser"
NetEvt.mjPracticeGuideStart           = "mjPracticeGuideStart"
NetEvt.mjPracticeGuideAnswer          = "mjPracticeGuideAnswer"
NetEvt.mjPracticeGuideNext            = "mjPracticeGuideNext"
NetEvt.getMjPracticeGuideUndo         = "getMjPracticeGuideUndo"
NetEvt.mjPracticeGuideEnd             = "mjPracticeGuideEnd"
NetEvt.mjPracticeStart                = "mjPracticeStart"
NetEvt.mjPracticeAnswer               = "mjPracticeAnswer"
NetEvt.getMjPracticeUndo              = "getMjPracticeUndo"
NetEvt.mjPracticeNext                 = "mjPracticeNext"
NetEvt.getMjPracticeResult            = "getMjPracticeResult"
NetEvt.mjPracticeEnd                  = "mjPracticeEnd"
NetEvt.mjPracticeSignReceive          = "mjPracticeSignReceive"
NetEvt.readPracticeGame               = "readPracticeGame"
NetEvt.startPracticeGame              = "startPracticeGame"
NetEvt.userMjPracticeAIStats          = "userMjPracticeAIStats"
NetEvt.mjPracticeBattleInfo           = "mjPracticeBattleInfo"
NetEvt.mjPracticeBattleUserStats      = "mjPracticeBattleUserStats"
NetEvt.mjPracticeBattleWeeklyAward    = "mjPracticeBattleWeeklyAward"
NetEvt.mjPracticeBattleMatch          = "mjPracticeBattleMatch"
NetEvt.mjPracticeBattleConfirmMatch   = "mjPracticeBattleConfirmMatch"
NetEvt.mjPracticeBattleCancelMatch    = "mjPracticeBattleCancelMatch"
NetEvt.mjPracticeBattleQuit           = "mjPracticeBattleQuit"
NetEvt.mjPracticeBattleAnswer         = "mjPracticeBattleAnswer"
NetEvt.mjPracticeBattleResult         = "mjPracticeBattleResult"
NetEvt.mjPracticeBattleReconnect      = "mjPracticeBattleReconnect"
NetEvt.mjPracticeBatttleRank          = "mjPracticeBatttleRank"
NetEvt.mjPracticeBattleReview         = "mjPracticeBattleReview"
NetEvt.mjPracticeBattleReconnectCheck = "mjPracticeBattleReconnectCheck"
NetEvt.mjPracticeBattleInterrupt      = "mjPracticeBattleInterrupt"
NetEvt.createPracticeRoom             = "createPracticeRoom"
NetEvt.practiceRoomAction             = "practiceRoomAction"
NetEvt.practiceCpuUpdate              = "practiceCpuUpdate"
NetEvt.cpuInfoCommon                  = "cpuInfoCommon"
NetEvt.getPracticeRule                = "getPracticeRule"
NetEvt.mjCheatingGetQuestion          = "mjCheatingGetQuestion"
NetEvt.mjCheatingAnswerQuestion       = "mjCheatingAnswerQuestion"

NetEvt.mjEffectAnalyse                = "mjEffectAnalyse"
NetEvt.mjEffectHome                   = "mjEffectHome"
NetEvt.mjEffectDailyRank              = "mjEffectDailyRank"
NetEvt.mjEffectPracticeStart          = "mjEffectPracticeStart"
NetEvt.mjEffectPracticeAnswer         = "mjEffectPracticeAnswer"
NetEvt.mjEffectPracticeNext           = "mjEffectPracticeNext"
NetEvt.mjEffectPracticeUndo           = "mjEffectPracticeUndo"
NetEvt.mjEffectPracticeEnd            = "mjEffectPracticeEnd"

NetEvt.mjEffectDailyStart             = "mjEffectDailyStart"
NetEvt.mjEffectDailyAnswer            = "mjEffectDailyAnswer"
NetEvt.mjEffectDailyNext              = "mjEffectDailyNext"
NetEvt.mjEffectDailyEnd               = "mjEffectDailyEnd"
NetEvt.mjEffectDailyReview            = "mjEffectDailyReview"


--未签到配置
local un_sign_cfg = {
    [1] = {
        icon = "lefttop_statebutton_state_02_doraicon_03",
        bigicon = "center_item02_dora_04",
        spine_name = "UnDora2",
        enter = "quedaoxiuxing_item03_dora_03",
        pos = {x = -322,y = -195,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_no_1_1",
            [2] = "ai_study_academy_clockin_no_1_2",
        },
    },
    [2] = {
        icon = "lefttop_statebutton_state_02_doraicon_04",
        enter = "quedaoxiuxing_item03_dora_04",
        bigicon = "center_item02_dora_01",
        spine_name = "UnDora3",
        pos = {x = -314.5,y = -165.59,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_no_2_1",
            [2] = "ai_study_academy_clockin_no_2_2",
        }
    },
    [3] = {
        icon = "lefttop_statebutton_state_02_doraicon_05",
        bigicon = "center_item02_dora_05",
        enter = "quedaoxiuxing_item03_dora_05",
        spine_name = "UnDora5",
        pos = {x = -314.5,y = -165.59,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_no_3_1",
            [2] = "ai_study_academy_clockin_no_3_2",
        }
    },
    [4] = {
        icon = "lefttop_statebutton_state_02_doraicon_01",
        bigicon = "center_item02_dora_03",
        enter = "quedaoxiuxing_item03_dora_01",
        spine_name = "UnDora4",
        pos = {x = -294.75,y = -251.04,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_no_4_1",
            [2] = "ai_study_academy_clockin_no_4_2",
        }
    },
    [5] = {
        icon = "lefttop_statebutton_stage_03_doraicon",
        bigicon = "center_item01_dora",
        enter = "quedaoxiuxing_item02_dora_01",
        spine_name = "UnDora6",
        pos = {x = -332,y = -122,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_no_5_1",
            [2] = "ai_study_academy_clockin_no_5_2",
        }
    },
    [6] = {
        icon = "lefttop_statebutton_state_02_doraicon_02",
        bigicon = "center_item02_dora_02",
        enter = "quedaoxiuxing_item03_dora_02",
        spine_name = "UnDora1",
        pos = {x = -300.3,y = -167.02,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_no_6_1",
            [2] = "ai_study_academy_clockin_no_6_2",
        }
    },
}
local eligible_un_sign_cfg_ids = {1,2,3,4,6}

--签到配置
local signed_cfg = {
    [1] = {
        icon = "lefttop_statebutton_state_01_doraicon_01",
        bigicon = "center_item03_dora_04",
        enter = "quedaoxiuxing_item01_dora_05",
        spine_name = "SgDora3",
        pos =  {x = -350,y = -255,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_yes_4_1",
            [2] = "ai_study_academy_clockin_yes_4_2",
        }
    },
    [2] = {
        icon = "lefttop_statebutton_state_01_doraicon_02",
        bigicon = "center_item03_dora_02",
        enter = "quedaoxiuxing_item01_dora_01",
        spine_name = "SgDora6",
        pos =  {x = -317.34,y = -176.61,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_yes_2_1",
            [2] = "ai_study_academy_clockin_yes_2_2",
        }
    },
    [3] = {
        icon = "lefttop_statebutton_state_01_doraicon_03",
        bigicon = "center_item03_dora_03",
        enter = "quedaoxiuxing_item01_dora_04",
        spine_name = "SgDora2",
        pos =  {x = -320.63,y = -217.83,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_yes_1_1",
            [2] = "ai_study_academy_clockin_yes_1_2",
        }
    },
    [4] = {
        icon = "lefttop_statebutton_state_01_doraicon_04",
        bigicon = "center_item03_dora_01",
        enter = "quedaoxiuxing_item01_dora_02",
        spine_name = "SgDora5",
        pos =  {x = -372.79,y =-201.14,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_yes_3_1",
            [2] = "ai_study_academy_clockin_yes_3_2",
        }
    },
    [5] = {
        icon = "lefttop_statebutton_state_01_doraicon_05",
        bigicon = "center_item03_dora_05",
        enter = "quedaoxiuxing_item01_dora_06",
        spine_name = "SgDora4",
        pos =  {x = -333.67,y =-178.7,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_yes_6_1",
            [2] = "ai_study_academy_clockin_yes_6_2",
        }
    },
    [6] = {
        icon = "lefttop_statebutton_state_01_doraicon_06",
        bigicon = "center_item03_dora_06",
        enter = "quedaoxiuxing_item01_dora_03",
        spine_name = "SgDora1",
        pos = {x = -353.4,y = -154.35,z = 0},
        contents = {
            [1] = "ai_study_academy_clockin_yes_5_1",
            [2] = "ai_study_academy_clockin_yes_5_2",
        }
    },
}

local PKSignal = {
    Starting  = 1,
    Continue  = 2,
    Ended     = 3,
    Reconnect = 4,
}


local _instance
--初始化
function M:Init()
    _instance = self
    self.main_page_data                = nil
    self.guide_qa_start_data           = nil
    self.guide_qa_undo_data            = nil
    self.simulation_page_data          = nil
    self.data_filter_cfg               = nil
    self.qa_start_data                 = nil
    self.analyze_data                  = nil
    self.last_answer_data              = nil
    self.last_gudie_answer_data        = nil
    self.last_enter_icon               = ""
    self.unlocks                       = nil
    self.jumplockds                    = {}
    self.rewards                       = nil
    self.old_unsigned_data             = nil
    self.can_send_net                  = true
    self.my_user_id                    = nil
    self.bef_req_time                  = 0
    self.pk_data                       = nil
    self.cache_rank_data               = nil
    self.cur_matchingId                = nil
    self.pk_qa_data                    = nil
    self.sync_pk_data                  = nil
    self.rank_data                     = nil
    self.reconnectMatchId              = nil
    self.pk_preview_data               = nil               --这是pk预览数据（玩家的选择）
    self.pk_preview_cache              = nil
    self.is_pk_end                     = false
    self.cache_rule_data               = nil
    self.mapLevel                      = 0
    self.timerTable                    = TimerTable.new()
    self.paixiao_page_data             = nil
    self.yesterday_rank_data           = nil
    self.px_study_data                 = nil
    self.last_px_study_answer_data     = nil
    self.px_study_rule                 = nil
    self.last_px_challenge_answer_data = nil
    self.px_challenge_data             = nil
    self.px_challenge_pv_data          = nil
    self.px_cache_pv_list              = {}
    self.px_study_cache_rule           = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:ResetSendNet()
    self.can_send_net = true
end


--公用方法
--%@modle_public_fun
function M:GetFuFlags(fu_type,flag)
    local cards = {}
    if fu_type == CalculateFuType.YaoJiuMingKe then
        for i = 1,3 do
            local item = {flag = flag, card_show_type = CardShowType.Normal }
            if i == 3 then
                item.card_show_type = CardShowType.Horizontal
            end
            table.insert(cards,item)
        end
    end

    if fu_type == CalculateFuType.ZhongZhangMingKe then
        for i = 1,3 do
            local item = {flag = flag, card_show_type = CardShowType.Normal }
            if i == 2 then
                item.card_show_type = CardShowType.Horizontal
            end
            table.insert(cards,item)
        end
    end

    if fu_type == CalculateFuType.YaoJiuAnKe or fu_type == CalculateFuType.ZhongZhangAnKe  then
        for i = 1,3 do
            local item = {flag = flag, card_show_type = CardShowType.Normal }
            table.insert(cards,item)
        end
    end

    if fu_type == CalculateFuType.YaoJiuMingGang then
        for i = 1,4 do
            local item = {flag = flag, card_show_type = CardShowType.Normal }
            if i == 2 then
                item.card_show_type = CardShowType.Horizontal
            end
            table.insert(cards,item)
        end
    end

    if fu_type == CalculateFuType.ZhongZhangMingGang then
        for i = 1,4 do
            local item = {flag = flag, card_show_type = CardShowType.Normal }
            if i == 1 then
                item.card_show_type = CardShowType.Horizontal
            end
            table.insert(cards,item)
        end
    end

    if fu_type == CalculateFuType.YaoJiuAnGang or fu_type == CalculateFuType.ZhongZhangAnGang then
        for i = 1,4 do
            local item = {flag = flag, card_show_type = CardShowType.Normal }
            if i == 1 or i == 4 then
                item.card_show_type = CardShowType.Back
            end
            table.insert(cards,item)
        end
    end

    if fu_type == CalculateFuType.LiangMian then
        local item1 = {flag = flag - 1, card_show_type = CardShowType.Normal }
        local item2 = {flag = flag + 2, card_show_type = CardShowType.Normal }
        table.insert(cards,item1)
        table.insert(cards,item2)
    end

    if fu_type == CalculateFuType.ShuangPeng then
        for i = 1, 2 do
            local item1 = {flag = flag, card_show_type = CardShowType.Normal }
            table.insert(cards,item1)
        end
    end

    if fu_type == CalculateFuType.BianZhang then
        local item1 = {flag = flag, card_show_type = CardShowType.Normal }
        local item2 = {flag = flag + 2, card_show_type = CardShowType.Normal }
        table.insert(cards,item1)
        table.insert(cards,item2)
    end

    if fu_type == CalculateFuType.kanZhang then
        local item1 = {flag = flag, card_show_type = CardShowType.Normal }
        local item2 = {flag = flag + 1, card_show_type = CardShowType.Normal }
        table.insert(cards,item1)
        table.insert(cards,item2)
    end

    if fu_type == CalculateFuType.Danqi then
        local item1 = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item1)
    end
    return cards
end

function M:SetMyUserId(id)
    self.my_user_id = id
end

function M:GetFuFlagsSingle(fu_type,flag,hu_flag)
    local cards = {}
    if fu_type == CalculateFuType.YaoJiuMingKe then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.ZhongZhangMingKe then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.YaoJiuAnKe or fu_type == CalculateFuType.ZhongZhangAnKe  then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.YaoJiuMingGang then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.ZhongZhangMingGang then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.YaoJiuAnGang or fu_type == CalculateFuType.ZhongZhangAnGang then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.LiangMian then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.ShuangPeng then
        local item = {flag = flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.BianZhang then
        local item = {flag = hu_flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.kanZhang then
        local item = {flag = hu_flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end

    if fu_type == CalculateFuType.Danqi then
        local item = {flag = hu_flag, card_show_type = CardShowType.Normal }
        table.insert(cards,item)
    end
    return cards
end


function M:HasKeepStudy()
    local flag = false
    return flag
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetLastUnLockModuleId()
    if self.main_page_data == nil then
        return 1
    end
    local user_data = self.main_page_data.user
    local module_prgs = user_data.moduleProgressList
    local module_id = 1
    for k,v in pairs(module_prgs or {}) do
        if v.unlock then
            module_id = v.moduleID     
        end
    end
    return module_id
end

function M:GetGuideQAStartData()
    return self.guide_qa_start_data
end

function M:GetQAStartData()
    return self.qa_start_data
end

function M:GetGuideQAUnDoData()
    return self.guide_qa_undo_data
end

function M:SetCacheIndependentChapterIdx(user_id,idx)
    local key = PrefsKey.mahjong_study_independent_chapter..user_id
    csharp.PlayerPrefs.SetInt(key,idx)
end

function M:GetCacheIndependentChapterIdx(user_id)
    local key = PrefsKey.mahjong_study_independent_chapter..user_id
    local idx = csharp.PlayerPrefs.GetInt(key,0)
    return idx
end

function M:SetCacheSimulationTabIdx(user_id,idx)
    local key = PrefsKey.mahjong_study_simulation_tab..user_id
    csharp.PlayerPrefs.SetInt(key,idx)
end

function M:GetCacheSimulationTabIdx(user_id)
    local key = PrefsKey.mahjong_study_simulation_tab..user_id
    local idx = csharp.PlayerPrefs.GetInt(key,1)
    return idx
end

function M:SetCacheDataFilterCfg(cfg)
    self.data_filter_cfg = cfg
    local str = Json.encode(cfg)
    csharp.PlayerPrefs.SetString(PrefsKey.mahjong_study_data_filter,str)
end

function M:GetMahjongIconCfg(user_id,signed)
    local key = PrefsKey.mahjong_study_icon_idx..user_id.."_0"
    if signed then
        key = PrefsKey.mahjong_study_icon_idx..user_id.."_1"
    end

    local str = csharp.PlayerPrefs.GetString(key,"")
    LuaUtil.UpdateRandomSeed()
    local gen_new_cfg = function(is_signed,cache_content)
        local checks = {}
        local rd_idx
        if is_signed then
            checks = signed_cfg
            rd_idx = math.random(1,#checks)
        else
            checks = un_sign_cfg
            rd_idx = eligible_un_sign_cfg_ids[math.random(1,#eligible_un_sign_cfg_ids)]
        end

        if is_signed == false and cache_content == "" then
            rd_idx = 2
        end

        local cfg = checks[rd_idx]
        local content_idx = math.random(1,#cfg.contents)
        local show_content = cfg.contents[content_idx]
        local show_cfg = {
            icon    = cfg.icon,
            bigicon = cfg.bigicon,
            enter   = cfg.enter,
            content = show_content,
            spine_name = cfg.spine_name,
            pos = cfg.pos,
            idx = rd_idx,
        }
        local now_day  = os.date("%d")
        local cache_cfg = {
            rd_idx      = rd_idx,
            content_idx = content_idx,
            day         = now_day,
        }
        return show_cfg,cache_cfg
    end

    local get_cache_cfg = function(is_signed,rd_idx,content_idx)
        local checks = {}
        if is_signed then
            checks = signed_cfg
        else
            checks = un_sign_cfg
            local is_eligible = false
            for _,cfg_id in ipairs(eligible_un_sign_cfg_ids) do
                if rd_idx == cfg_id then
                    is_eligible = true
                    break
                end
            end
            if not is_eligible then
                return nil
            end
        end
        local cfg = checks[rd_idx]
        if cfg == nil or type(cfg.contents) ~= "table" then
            return nil
        end
        local show_content = cfg.contents[content_idx]
        if show_content == nil then
            return nil
        end
        local show_cfg = {
            icon    = cfg.icon,
            bigicon = cfg.bigicon,
            enter   = cfg.enter,
            content = show_content,
            spine_name = cfg.spine_name,
            pos = cfg.pos,
            idx = rd_idx,
        }
        return show_cfg
    end

    if str == "" then
        local cfg,cache_cfg = gen_new_cfg(signed,str)
        local cache_str = Json.encode(cache_cfg)
        csharp.PlayerPrefs.SetString(key,cache_str)
        return cfg
    end

    local decode_success,save_cfg = pcall(Json.decode,str)
    local today = os.date("%d")

    if decode_success and type(save_cfg) == "table" and save_cfg.day == today then
        local cfg = get_cache_cfg(signed,save_cfg.rd_idx,save_cfg.content_idx)
        if cfg then
            return cfg
        end
    end
    --生成新的
    local cfg,cache_cfg = gen_new_cfg(signed,str)
    local cache_str = Json.encode(cache_cfg)
    csharp.PlayerPrefs.SetString(key,cache_str)
    return cfg
end


function M:SetMahjongStudyGuideStep(user_id,step)
    local key = PrefsKey.mahjong_study_guide_step..user_id
    csharp.PlayerPrefs.SetInt(key,step)
end

function M:GetMahjongStudyGuideStep(user_id)
    local key = PrefsKey.mahjong_study_guide_step..user_id
    local idx = csharp.PlayerPrefs.GetInt(key,1)
    return idx
end

function M:GetCacheDataFilterCfg()

    if self.data_filter_cfg then
        return self.data_filter_cfg
    end

    local df_cfg = {
        player_count = 4,
        dong_feng    = true,
        ban_zhuang   = true,
        jian_dan     = true,
        shi_zhong    = true,
        kun_nan      = true,
        the_last     = true,
        the_all      = true,
    }
    local str =  csharp.PlayerPrefs.GetString(PrefsKey.mahjong_study_data_filter,"")
    if str == "" then
        self.data_filter_cfg = df_cfg
        return df_cfg
    else
        local cfg = Json.decode(str)
        self.data_filter_cfg = cfg
        return cfg
    end
end


function M:GetSimulationPageData()
    return self.simulation_page_data
end

function M:GetAnalyzeData()
    return self.analyze_data
end

function M:GetLastAnswerData()
    return self.last_answer_data
end

function M:CleanLastAnswerData()
    self.last_answer_data = nil
end

function M:CleanLastGuideAnswerData()
    self.last_gudie_answer_data = nil
end

function M:GetLastGuideAnswerData()
    return self.last_gudie_answer_data
end

function M:GetLastPxChallengeAnswerData()
    return self.last_px_challenge_answer_data
end

function M:GetLastPxStudyAnswerData()
    return self.last_px_study_answer_data
end

function M:CleanLastPxStudyAnswerData()
    self.last_px_study_answer_data = nil
end

function M:GetLastPxChallengePvData()
    return self.px_challenge_pv_data
end

function M:CleanLastPxChallengeAnswerData()
    self.last_px_challenge_answer_data = nil
end

function M:GetPxPvQANum()
    if self.px_challenge_pv_data == nil then
        return 0
    end
    return #self.px_challenge_pv_data
end

function M:GetPxPvQADataByIdx(idx)
    if self.px_challenge_pv_data == nil then
        return nil
    end 
    return self.px_challenge_pv_data[idx]
end

function M:GetPxPvChoiceById(id)
    if self.px_challenge_pv_data == nil then
        return
    end

    if self.px_cache_pv_list == nil then
        self.px_cache_pv_list = {}
    end

    if self.px_cache_pv_list[id] then
        return self.px_cache_pv_list[id]
    end
    for k,v in pairs(self.px_challenge_pv_data or {}) do  
        if v.question.id == id then
            local res = {result = v.result,choice = {v.question.userChoice} }
            self.px_cache_pv_list[id] = res
            return res
        end
    end
end

function M:SetReward(rewards)
    if not UIHelper.IsViewShow(UIViewDef.MahjongStudyQA)  then
        CommonHelper.ShowReward(rewards)
        self.rewards = nil
    else
        self.rewards = rewards
    end
end

function M:TryPopReward()
    if self.rewards == nil then
        return
    end
    local show_rw = TableUtil.CloneTable(self.rewards)
    CommonHelper.ShowReward(show_rw)
    self.rewards = nil
end

function M:PopUnLocked(unlocks)
    self.last_unlocked_id = unlocks[#unlocks]
    self.jumplockds = TableUtil.CloneTable(unlocks)
    if not UIHelper.IsViewShow(UIViewDef.MahjongStudyQA)  then
        UIHelper.ShowView(UIViewDef.MahjongStudyUnLocked,unlocks)
        self.unlocks = nil
    else
        self.unlocks = unlocks
    end
end

function M:TryPop()
    if self.unlocks then
        local pop_data  = TableUtil.CloneTable(self.unlocks)
        UIHelper.ShowView(UIViewDef.MahjongStudyUnLocked,pop_data)
        self.unlocks = nil
    end
end

function M:GetJumpUnLockeds()
    return self.jumplockds
end

function M:GetLastUnLockedId()
    return self.last_unlocked_id
end

function M:CleanLastUnLockedId()
    self.last_unlocked_id = nil
end

function M:GetOldUnSignedData(user_id)
    local key = PrefsKey.mahjong_study_cache_unsigned..user_id
    local str =  csharp.PlayerPrefs.GetString(key,"")
    if str == "" then
        return 
    end
    local save_cfg = Json.decode(str)
    return save_cfg
end

function M:CleanOldUnSignedData(user_id)
    local key = PrefsKey.mahjong_study_cache_unsigned..user_id
    csharp.PlayerPrefs.SetString(key,"")
end

function M:GetCacheRankData()
    return self.cache_rank_data
end

function M:SetCacheRankData(data)
    if data.rank < 0 then
        data.rank = 999
    end
    self.cache_rank_data = data
end

function M:GetPkData()
    return self.pk_data
end

function M:GetPaiXiaoPageData()
    return self.paixiao_page_data
end

function M:GetCurMatchId()
    return self.cur_matchingId
end

function M:GetPkQAData()
    return self.pk_qa_data
end

function M:GetPkUserInfo(user_id)

    if self.pk_qa_data == nil then
        return
    end
    for k,v in pairs(self.pk_qa_data.users or {}) do
        if v.info.userID == user_id then
            return v
        end
    end
    return nil
end

--斷線重連
function M:GetReconnectPkAnserInfo()
    if self.pk_qa_data == nil then
        return
    end
    return self.pk_qa_data.question
end

--获取玩家同步数据
function M:GetUserSyncPkData(id)
    if self.sync_pk_data == nil then
        return
    end
    for k,v in pairs(self.sync_pk_data.users or {}) do
        if v.info.userID == id then
            return v
        end
    end
    return nil
end

--获取pk问题数据
function M:GetPkQADataById(id)
    if self.pk_qa_data == nil then
        return
    end

    local match_data = self.pk_qa_data.match
    for k,v in pairs(match_data.questions or {}) do
        if v.question.questionID == id then            
            return v
        end
    end
    return nil
end

function M:GetPKQADataByIdx(idx)

    if self.pk_qa_data == nil then
        return
    end
    local match_data = self.pk_qa_data.match
    local data = match_data.questions[idx]
    return data
end

--获取对局同步数据
function M:GetSyncPkData()
    return self.sync_pk_data
end

function M:GetRankData()
    return self.rank_data
end

function M:GetYesterDataRankData()
    return self.yesterday_rank_data
end

function M:GetPkQANum()
    if self.pk_qa_data == nil then
        return 0
    end
    local match_data = self.pk_qa_data.match
    return #match_data.questions
end

function M:GetPkModuleId()
    if self.pk_qa_data == nil then
        return 0
    end
    local match_data = self.pk_qa_data.match
    return match_data.moduleId
end

function M:GetIsPkEnd()
    return self.is_pk_end
end

function M:CleanPkData()
    self.pk_qa_data = nil
    self.cur_matchingId = nil
    self.reconnectMatchId = nil
    self.pk_preview_data = nil
    self.pk_preview_cache = nil
    self.is_pk_end = false
end

function M:GetPxChallengeData()
    return self.px_challenge_data
end

function M:GetPxStudyData()
    return self.px_study_data
end

function M:GetPxStudyRule()
    return self.px_study_rule
end

function M:GetPkChoiceById(id)
    if self.pk_preview_data == nil then
        return
    end

    if self.pk_preview_cache == nil then
        self.pk_preview_cache = {}
    end

    if self.pk_preview_cache[id] then
        return self.pk_preview_cache[id]
    end
    for k,v in pairs(self.pk_preview_data.questions or {}) do  
        if v.questionId == id then
            self.pk_preview_cache[id] = v
            return v
        end
    end
end

--匹配成功 
--处理  cmd_mj_practice_battle_match_ok
function M:MatchingSuccess(data)


    




    self:CleanPkData()
    local enter_room_data = {
        players = {},
        options = {
            player_count = 2
        }
    }
    --转换成统一格式！！！
    for k,v in pairs(data.users or {}) do
        local info = v.info
        local item = {
            user = {    
                user_id  = info.userID,
                user_tag = info.userTag,
                title_id = info.titleID,
                role_id  = info.roleID,
                skin_id  = info.skinID,
                model    = info.model,
                nickname = info.nickname,
                avatar   = info.avatar,
                head_tag = info.headTag,
                head_id  = info.headID,
                is_medal = info.isMedal                
            },
            position_at = k - 1,
        }
        table.insert(enter_room_data.players,item)
    end

    --处理字段问题 
    local match_data = data.match
    for _,item in pairs(match_data.questions or {}) do
        for _,v in pairs(item.question or {}) do
            if type(v) == "userdata" then
                v = {}
            end
        end
    end
    self.is_pk_end = false
    self.pk_qa_data = data
    local matchId = data.match.id

    --播放對局bgm 
    if not SoundManager.IsPlayBgMusic("bgm_mahjongstudy_contest") then
        SoundManager.PlayBgMusic("bgm_mahjongstudy_contest")
    end

    self.cur_matchingId = matchId
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local args = {}
    Event.Brocast(InternalEvt.cancelAllMatch)
    --匹配成功界面
    UIHelper.HideView(UIViewDef.MatchingStatus)
    UIHelper.ShowView(UIViewDef.MatchingResult,enter_room_data,2.2,function ()
        --确认匹配成功
        UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,nil,nil,nil,true,false)
        self.timerTable:Append(function ()
            self:mjPracticeBattleConfirmMatch(matchId)
        end,6,1)
    end)
end

--Pk状态改变
-- 处理 cmd_mj_practice_battle_change
function M:PkStateChange(data)
    --开始
    if data.signal == PKSignal.Starting then
        self.cur_matchingId = data.matchId
        Event.Brocast(InternalEvt.mahjong_pk_ctrl,data.signal, data.questionId)
        self.reconnectMatchId = nil
        self.is_pk_end = false
    end

    --继续
    if data.signal == PKSignal.Continue then 
        Event.Brocast(InternalEvt.mahjong_pk_ctrl,data.signal, data.questionId)
        self.reconnectMatchId = nil
    end

    --结束
    if data.signal == PKSignal.Ended then
        local moduleId = 2
        local matchId  = data.matchId
        if self.pk_qa_data and self.pk_qa_data.match then
            moduleId = self.pk_qa_data.match.moduleId
        end
        self.is_pk_end = true
        --通知界面更新了
        self:mjPracticeBattleResult(matchId,moduleId)
        Event.Brocast(InternalEvt.mahjong_pk_end_inprocess)
        self.reconnectMatchId = nil
    end

    --断线重连
    if data.signal == PKSignal.Reconnect then
        if UIHelper.IsViewShow(UIViewDef.Hall) then
            self:mjPracticeBattleReconnect(data.matchId)
        else
            self.reconnectMatchId = data.matchId
        end
    end

end

--Pk玩家信息变更
--处理 cmd_mj_practice_battle_user_change
function M:PkUserInfoChange(data)
    local user = self:GetPkUserInfo(data.userId)
    if user == nil then
        return
    end
    user.score = data.newScore 
    user.status = data.status
    user.result = data.result
    user.quesitionId = data.quesitionId
end

function M:ResetAllPkPlayerAnswerStatus(userId)
    if self.pk_qa_data == nil then
        return
    end
    for k,user in pairs(self.pk_qa_data.users or {}) do
        user.result = nil
    end
end

--pk数据同步
--处理 cmd_mj_practice_battle_sync
function M:PkDataSync(data)
    self.sync_pk_data = data
    Event.Brocast(InternalEvt.mahjong_pk_data_sync,data)
end

--pk断线重连
function M:TryReconnect()
    if self.reconnectMatchId then
        self:mjPracticeBattleReconnect(self.reconnectMatchId)
    end
end


function M:PopStudyHelp()
    
    local datas = {
        title = i18NStr.ai_study_academy_name,
        tabs = {
                i18NStr.ai_study_academy_exercise,
                i18NStr.ai_study_academy_training,
                i18NStr.ai_study_academy_pk,
                i18NStr.ai_study_efficiency_rule_tab,
                i18NStr.ai_study_academy_rule_tab3,
                i18NStr.ai_study_credit_tab,
            },
        contents = {
            {
              {
                title = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab1_title1)
              },
              {
                content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab1_text1)
              },
              {
                title = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab1_title2)
              },
              {
                content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab1_text2)
              },
            },
            {
                {
                   title = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab1_title1)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab2_text1)
                },
                {
                    title = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab2_title3)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab2_text3)
                },
                {
                    title = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab2_title2)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab2_text2)
                }
            },
            {
                {
                    title = i18NStr.ai_study_academy_pk_title_1,
                },
                {
                    content = i18NStr.ai_study_academy_pk_text_1
                },
                {
                    title = i18NStr.ai_study_academy_pk_title_2,
                },
                {
                    content = i18NStr.ai_study_academy_pk_text_2
                },
                {
                    title = i18NStr.ai_study_academy_pk_title_3,
                },
                {
                    content = i18NStr.ai_study_academy_pk_text_3
                }
            },
            {
                {
                    title = i18NStr.ai_study_efficiency_rule_title_1,
                },
                {
                    content = i18NStr.ai_study_efficiency_rule_text_1
                },
                {
                    title = i18NStr.ai_study_efficiency_rule_title_2,
                },
                {
                    content = i18NStr.ai_study_efficiency_rule_text_2
                },
                {
                    title = i18NStr.ai_study_efficiency_rule_title_3,
                },
                {
                    content = i18NStr.ai_study_efficiency_rule_text_3
                },
                {
                    title = i18NStr.ai_study_efficiency_rule_title_4,
                },
                {
                    content = i18NStr.ai_study_efficiency_rule_text_4
                },
            },
            {
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_academy_rule_tab3_text1)
                }
            },
            {
                {
                    title = i18NStr.ai_study_credit_title_1,
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_credit_text_1)
                },
                {
                    title = i18NStr.ai_study_credit_title_2,
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_credit_text_2)
                }
            }
        }
    }
    UIHelper.ShowView(UIViewDef.CommonDisplayRule,datas)
end

function M:GetCacheRuleData()
    return self.cache_rule_data
end

function M:GetPxStudyCacheRule()

    if self.px_study_cache_rule == nil then 

        local str = csharp.PlayerPrefs.GetString("px_study_cache_rule","")
        if str == "" then
            self.px_study_cache_rule = {ting_set = true,zi_pai_set = true,qing_yi_se_set = false,card_set = 1}
        else
            local tb = Json.decode(str)
            self.px_study_cache_rule = tb
        end
    end
    return self.px_study_cache_rule
end


function M:SetCacheStudyCacheRule(ting_set,zi_set,qing_yi_se_set,card_set)

    if self.px_study_cache_rule == nil then
        self:GetPxStudyCacheRule()
    end
    self.px_study_cache_rule.ting_set = ting_set
    self.px_study_cache_rule.zi_pai_set = zi_set
    self.px_study_cache_rule.qing_yi_se_set = qing_yi_se_set
    self.px_study_cache_rule.card_set = card_set
    local str = Json.encode(self.px_study_cache_rule)
    csharp.PlayerPrefs.SetString("px_study_cache_rule",str)
end

function M:GetSignedDay()
    
    --获取打卡天数
    if self.main_page_data == nil then
        return nil
    end
    return self.main_page_data.sign.count
end


--region-----------------------------------------REQ----------------------------

function M:mjPracticeHome()
    local data = nil
    HttpUtil.MjGamePost("stats/mjPracticeHome", data, RSP.mjPracticeHome, data)
end

function M:mjPracticePreparation()
    local data = nil
    HttpUtil.MjGamePost("stats/mjPracticePreparation", data, RSP.mjPracticePreparation, data)
end

function M:GetMjLearnQuestion(questionModule)
   local data = {questionModule = questionModule}
   HttpUtil.MjGamePost("stats/getMjLearnQuestion", data, RSP.GetMjLearnQuestion, data)
end

function M:answerMjLearnQuestion(questionID,userChoice,userChoice1)
    local data = {questionID = questionID,userChoice = userChoice,userChoice1 = userChoice1}
    HttpUtil.MjGamePost("stats/answerMjLearnQuestion", data, RSP.answerMjLearnQuestion, data)
end

function M:getMjPracticeUser()
    local data = nil
    HttpUtil.MjGamePost("stats/getMjPracticeUser", data, RSP.getMjPracticeUser, data)
end

function M:mjPracticeGuideStart(ctype,stage)
    local data = {stage = stage,type = ctype}
    HttpUtil.MjGamePost("stats/mjPracticeGuideStart", data, RSP.mjPracticeGuideStart, data)
end

function M:mjPracticeGuideAnswer(guideID,moduleID,questionID,choice,time)
    local data = {guideID = guideID,moduleID = moduleID,questionID = questionID,choice = choice,time = time}
    HttpUtil.MjGamePost("stats/mjPracticeGuideAnswer", data, RSP.mjPracticeGuideAnswer, data)
end

function M:mjPracticeGuideNext(guideID,moduleID,questionID)
    local data = {guideID = guideID,moduleID = moduleID,questionID = questionID}
    HttpUtil.MjGamePost("stats/mjPracticeGuideNext", data, RSP.mjPracticeGuideNext, data,true,true,true)
end

function M:getMjPracticeGuideUndo(guideID)
    local data = {guideID = guideID}
    HttpUtil.MjGamePost("stats/getMjPracticeGuideUndo", data, RSP.getMjPracticeGuideUndo, data)
end

function M:mjPracticeGuideEnd(guideID,moduleID,stinger)
    local data = {guideID = guideID,moduleID = moduleID}
    local data2 = {guideID = guideID,moduleID = moduleID,stinger = stinger}
    HttpUtil.MjGamePost("stats/mjPracticeGuideEnd", data, RSP.mjPracticeGuideEnd, data2)
end

function M:mjPracticeStart(moduleID,show_args)
    local data = {moduleID = moduleID}
    local data2 = {moduleID = moduleID,show_args = show_args}
    HttpUtil.MjGamePost("stats/mjPracticeStart", data, RSP.mjPracticeStart, data2,true)
end

function M:mjPracticeAnswer(practiceID,questionID,choice,time)
    local data = {practiceID = practiceID,questionID = questionID,choice = choice,time = time}
    HttpUtil.MjGamePost("stats/mjPracticeAnswer", data, RSP.mjPracticeAnswer, data,true,true,true)
end

function M:mjPracticeNext(practiceID,questionID)
    local data = {practiceID = practiceID,questionID = questionID}
    HttpUtil.MjGamePost("stats/mjPracticeNext", data, RSP.mjPracticeNext, data,true,true,true)
end

function M:getMjPracticeUndo(practiceID,show_args)
    local data = {practiceID = practiceID}
    local data2 = {practiceID = practiceID,show_args = show_args}
    HttpUtil.MjGamePost("stats/getMjPracticeUndo", data, RSP.getMjPracticeUndo, data2,true)
end

function M:getMjPracticeResult(practiceID)
    local data = {practiceID = practiceID}
    HttpUtil.MjGamePost("stats/getMjPracticeResult", data, RSP.getMjPracticeResult, data,true,true,true)
end

function M:mjPracticeEnd(practiceID,open_new_chapter)
    local data = {practiceID = practiceID,open_new_chapter = open_new_chapter}
    HttpUtil.MjGamePost("stats/mjPracticeEnd", data, RSP.mjPracticeEnd, data)
end

function M:mjPracticeSignReceive(moduleID)
    local data = {moduleID = moduleID}
    HttpUtil.MjGamePost("stats/mjPracticeSignReceive", data, RSP.mjPracticeSignReceive, data)
end

function M:readPracticeGame()
    local data = nil
    HttpUtil.MjGamePost("lobbys/readPracticeGame", data, RSP.readPracticeGame, data)
end

function M:startPracticeGame(id)
    local data = {id = id}
    HttpUtil.MjGamePost("lobbys/startPracticeGame", data, RSP.startPracticeGame, data)
end

function M:userMjPracticeAIStats(round,count,stage,dataType)
    local data = {round = round ,count = count,stage = stage,dataType = dataType}
    HttpUtil.MjGamePost("stats/userMjPracticeAIStats",data,RSP.userMjPracticeAIStats,data)
end

function M:mjPracticeBattleInfo()
    HttpUtil.MjGamePost("stats/mjPracticeBattleInfo",nil,RSP.mjPracticeBattleInfo,nil)
end

function M:mjPracticeBattleUserStats(moduleIds)
    local data = {moduleIds = moduleIds}
    HttpUtil.MjGamePost("stats/mjPracticeBattleUserStats",data,RSP.mjPracticeBattleUserStats,data)
end

function M:mjPracticeBattleWeeklyAward()
    HttpUtil.MjGamePost("stats/mjPracticeBattleWeeklyAward",nil,RSP.mjPracticeBattleWeeklyAward,nil)
end

function M:mjPracticeBattleMatch(classifyId,moduleId)
    local data = {classifyId = classifyId,moduleId = moduleId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleMatch",data,RSP.mjPracticeBattleMatch,data,true)
end

function M:mjPracticeBattleConfirmMatch(matchId)
    local data = {matchId = matchId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleConfirmMatch",data,RSP.mjPracticeBattleConfirmMatch,data,true,true,true)
end

function M:mjPracticeBattleCancelMatch(classifyIds)
    local data = {classifyIds = classifyIds}
    HttpUtil.MjGamePost("stats/mjPracticeBattleCancelMatch",data,RSP.mjPracticeBattleCancelMatch,data)
end

function M:mjPracticeBattleQuit(matchId)

    local data = {matchId = matchId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleQuit",data,RSP.mjPracticeBattleQuit,data,true,true,true)
end

function M:mjPracticeBattleAnswer(matchId,questionId,choice,time)
    local data = {matchId = matchId,questionId = questionId,choice = choice,time = time}
     HttpUtil.MjGamePost("stats/mjPracticeBattleAnswer",data,RSP.mjPracticeBattleAnswer,data)
end

function M:mjPracticeBattleResult(matchId,moduleId)
    local data = {matchId = matchId,moduleId = moduleId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleResult",data,RSP.mjPracticeBattleResult,data,true,true,true)   
end

function M:mjPracticeBattleReconnect(matchId)
    local data = {matchId = matchId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleReconnect",data,RSP.mjPracticeBattleReconnect,data,true,false,true)   
end

function M:mjPracticeBatttleRank(kind,scope,index,skip,limit,play_rank_anim)
    local data = {kind = kind,scope=scope,index=index,skip=skip,limit=limit,play_rank_anim = play_rank_anim}
    HttpUtil.MjGamePost("activity/readRanks", data, RSP.mjPracticeBatttleRank, data);
end

function M:mjPracticeBattleReview(matchId)
    local data = {matchId = matchId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleReview",data,RSP.mjPracticeBattleReview,data)
end

function M:mjPracticeBattleReconnectCheck(matchId,moduleId)
    local data = {matchId = matchId,moduleId = moduleId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleReconnectCheck",data,RSP.mjPracticeBattleReconnectCheck,data)
end

function M:mjPracticeBattleInterrupt(matchId)
    local data = {matchId = matchId}
    HttpUtil.MjGamePost("stats/mjPracticeBattleInterrupt",data,RSP.mjPracticeBattleInterrupt,data,true,true,true)
end

function M:createPracticeRoom(id,rule)
    local data = {id = id,rule = rule}
    HttpUtil.MjGamePost("lobbys/createPracticeRoom",data,RSP.createPracticeRoom,data)
end

function M:practiceRoomAction(action,rule)
    local data = {action = action,rule = rule}
    HttpUtil.MjGamePost("lobbys/practiceRoomAction",data,RSP.practiceRoomAction,data)
end

function M:practiceCpuUpdate(robotUid,roleId,skinId,modelId)
    local data = {robotUid = robotUid,roleId = roleId,skinId = skinId,modelId = modelId}
    HttpUtil.MjGamePost("lobbys/practiceCpuUpdate",data,RSP.practiceCpuUpdate,data)

end

function M:cpuInfoCommon()
    local data = nil
    HttpUtil.MjGamePost("lobbys/cpuInfoCommon",data,RSP.cpuInfoCommon,data)
end

function M:getPracticeRule()
    local data = nil
    HttpUtil.MjGamePost("lobbys/getPracticeRule",data,RSP.getPracticeRule,data)
end

function M:mjCheatingGetQuestion(objId,type)
    local data = {objId = objId,type = type}
    HttpUtil.MjGamePost("stats/mjCheatingGetQuestion",data,RSP.mjCheatingGetQuestion,data)
end

function M:mjCheatingAnswerQuestion(objId,questionId,choice)
    local data = {objId = objId,questionId = questionId,choice = choice}
    HttpUtil.MjGamePost("stats/mjCheatingAnswerQuestion",data,RSP.mjCheatingAnswerQuestion,data)
end

function M:mjEffectAnalyse(cards,fuLouList)
    local data = {cards = cards,fuLouList = fuLouList}
    Event.Brocast(InternalEvt.mahjong_px_anlying)
    HttpUtil.MjGamePost("stats/mjEffectAnalyse",data,RSP.mjEffectAnalyse,data)
end

function M:mjEffectHome()
    local data = nil
    HttpUtil.MjGamePost("stats/mjEffectHome",data,RSP.mjEffectHome,data)
end

function M:mjEffectDailyRank(tab)
    local data = {tab = tab}
    HttpUtil.MjGamePost("stats/mjEffectDailyRank",data,RSP.mjEffectDailyRank,data) 
end

function M:mjEffectPracticeStart(tingTip,ziCard,cardType)
    local data = {tingTip = tingTip,ziCard = ziCard,cardType = cardType}
    HttpUtil.MjGamePost("stats/mjEffectPracticeStart",data,RSP.mjEffectPracticeStart,data,true,true,true) 
end

function M:mjEffectPracticeAnswer(practiceID,questionID,choice,time)
    local data = {practiceID = practiceID,questionID = questionID,choice = choice,time = time}
    HttpUtil.MjGamePost("stats/mjEffectPracticeAnswer",data,RSP.mjEffectPracticeAnswer,data,true,true,true) 
end

function M:mjEffectPracticeNext(practiceID,questionID)
    local data = {practiceID = practiceID,questionID = questionID}
    HttpUtil.MjGamePost("stats/mjEffectPracticeNext",data,RSP.mjEffectPracticeNext,data,true,true,true) 
end

function M:mjEffectPracticeEnd(discard)
    local data = {discard = discard}
    HttpUtil.MjGamePost("stats/mjEffectPracticeEnd",data,RSP.mjEffectPracticeEnd,data) 
end

function M:mjEffectDailyStart()
    local data = nil
    HttpUtil.MjGamePost("stats/mjEffectDailyStart",data,RSP.mjEffectDailyStart,data,true,true,true) 
end

function M:mjEffectPracticeUndo()
    local data = nil
    HttpUtil.MjGamePost("stats/mjEffectPracticeUndo",data,RSP.mjEffectPracticeUndo,data,true) 
end

function M:mjEffectDailyAnswer(practiceID,questionID,choice,time)
    local data = {practiceID = practiceID,questionID = questionID,choice = choice,time = time}
    HttpUtil.MjGamePost("stats/mjEffectDailyAnswer",data,RSP.mjEffectDailyAnswer,data,true,true,true) 
end

function M:mjEffectDailyNext(practiceID,questionID)
    local data = {practiceID = practiceID,questionID = questionID}
    HttpUtil.MjGamePost("stats/mjEffectDailyNext",data,RSP.mjEffectDailyNext,data,true,true,true) 
end

function M:mjEffectDailyEnd(discard)
    local data = {discard = discard}
    HttpUtil.MjGamePost("stats/mjEffectDailyEnd",data,RSP.mjEffectDailyEnd,data) 
end

function M:mjEffectDailyReview()
    local data = nil
    HttpUtil.MjGamePost("stats/mjEffectDailyReview",data,RSP.mjEffectDailyReview,data,true,true,true)
end

--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.GetMjLearnQuestion(ret_data,req_data)
    local data = ret_data.data
    Event.Brocast(NetEvt.GetMjLearnQuestion, data)
end

function RSP.answerMjLearnQuestion(ret_data,req_data)
    local data = ret_data.data
    Event.Brocast(NetEvt.answerMjLearnQuestion, data)
end

function RSP.mjPracticeHome(ret_data,req_data)
    local data = ret_data.data
    _instance.main_page_data = data
    local sign_data = data.sign
    --打卡
    if sign_data and sign_data.isSigned == false then
        local cache_data = {signed = false,count = sign_data.count}
        local str = Json.encode(cache_data)
        local key = PrefsKey.mahjong_study_cache_unsigned..(_instance.my_user_id or "")
        csharp.PlayerPrefs.SetString(key,str)
    end
    Event.Brocast(NetEvt.mjPracticeHome,data,req_data)
end

function RSP.mjPracticePreparation(ret_data,req_data)
    local data = ret_data.data
    Event.Brocast(NetEvt.mjPracticePreparation,data)
end

function RSP.getMjPracticeUser(ret_data,req_data)
    local data = ret_data.data
    local main_page_data = _instance.main_page_data
    if main_page_data then
        main_page_data.user = data
    end
    Event.Brocast(NetEvt.getMjPracticeUser,data,req_data)
end

function RSP.mjPracticeGuideStart(ret_data,req_data)
    local data = ret_data.data
    _instance.guide_qa_start_data = data
    --刷新数据
    if _instance.main_page_data then
        local user_data = _instance.main_page_data.user
        if user_data then
            user_data.guideType = req_data.type
        end
    end

    if req_data and req_data.stage == 2 then
        --开启了隐藏题目
        if _instance.last_gudie_answer_data then
            --开启隐藏题目，设置false
            _instance.last_gudie_answer_data.isComplete = false
        end
    end
    Event.Brocast(NetEvt.mjPracticeGuideStart,data,req_data)
end

function RSP.mjPracticeGuideAnswer(ret_data,req_data)
    local data = ret_data.data
    _instance.last_gudie_answer_data = data
    Event.Brocast(NetEvt.mjPracticeGuideAnswer,data,req_data)
end

function RSP.mjPracticeGuideNext(ret_data,req_data,is_time_out)
    if is_time_out then
        Event.Brocast(InternalEvt.mahjong_tryagain,true)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local data = ret_data.data
    Event.Brocast(NetEvt.mjPracticeGuideNext,data,req_data)
end

function RSP.getMjPracticeGuideUndo(ret_data,req_data)
    local data = ret_data.data
    _instance.guide_qa_undo_data = data
    Event.Brocast(NetEvt.getMjPracticeGuideUndo,data,req_data)
end

function RSP.mjPracticeGuideEnd(ret_data,req_data)
    local data = ret_data.data
    Event.Brocast(NetEvt.mjPracticeGuideEnd,data,req_data)
end

function RSP.mjPracticeStart(ret_data,req_data)
    local data = ret_data.data
    if ret_data.code == 1313 then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        UIHelper.ShowView(UIViewDef.MahjongStudyVerify,function ()
            local show_args = req_data.show_args
            UIHelper.ShowView(UIViewDef.MahjongStudyQA,show_args.is_test,show_args.is_continue,show_args.chapter_id,show_args.practiceID,show_args.guideID,show_args.is_pk,show_args.is_review,show_args.is_reconnect)
        end)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        return
    end
    _instance.qa_start_data = data
    Event.Brocast(NetEvt.mjPracticeStart,data,req_data)
end

function RSP.mjPracticeAnswer(ret_data,req_data,is_time_out)
    if is_time_out then
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local data = ret_data.data
    _instance.last_answer_data = data
    Event.Brocast(NetEvt.mjPracticeAnswer,data,req_data)
end

function RSP.mjPracticeNext(ret_data,req_data,is_time_out)

    if is_time_out then
        Event.Brocast(InternalEvt.mahjong_tryagain) 
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local data = ret_data.data
    Event.Brocast(NetEvt.mjPracticeNext,data,req_data)
end

function RSP.getMjPracticeResult(ret_data,req_data,is_time_out)

    if is_time_out then
        Event.Brocast(InternalEvt.mahjong_tryagain) 
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local data = ret_data.data
    Event.Brocast(NetEvt.getMjPracticeResult,data,req_data)
end

function RSP.mjPracticeEnd(ret_data,req_data)
    local data = ret_data.data
    Event.Brocast(NetEvt.mjPracticeEnd,data,req_data)
end

function RSP.mjPracticeSignReceive(ret_data,req_data)
    local data = ret_data.data

    local main_page_data = _instance.main_page_data
    if main_page_data then
        local signed_data = main_page_data.sign
        signed_data.awardStatus = 2
    end
    Event.Brocast(NetEvt.mjPracticeSignReceive,data,req_data)
end

function RSP.readPracticeGame(ret_data,req_data)
    local data = ret_data.data
    _instance.simulation_page_data = data
    Event.Brocast(NetEvt.readPracticeGame,data,req_data)
end

function RSP.startPracticeGame(ret_data,req_data)
    Event.Brocast(NetEvt.startPracticeGame,ret_data.data,req_data)
end

function RSP.userMjPracticeAIStats(ret_data,req_data)
    _instance.analyze_data = ret_data.data
    Event.Brocast(NetEvt.userMjPracticeAIStats,ret_data.data,req_data)
end

function RSP.getMjPracticeUndo(ret_data,req_data)

    if ret_data.code == 1313 then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        UIHelper.ShowView(UIViewDef.MahjongStudyVerify,function ()
            local show_args = req_data.show_args
            UIHelper.ShowView(UIViewDef.MahjongStudyQA,show_args.is_test,show_args.is_continue,show_args.chapter_id,show_args.practiceID,show_args.guideID,show_args.is_pk,show_args.is_review,show_args.is_reconnect)
        end)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        return
    end
    Event.Brocast(NetEvt.getMjPracticeUndo,ret_data.data,req_data)
end

function RSP.mjPracticeBattleInfo(ret_data,req_data)
    _instance.pk_data = ret_data.data
    if _instance.main_page_data then
        if _instance.main_page_data.isRedPoint then
            _instance:mjPracticeHome()
        end
    end
    Event.Brocast(NetEvt.mjPracticeBattleInfo,ret_data.data,req_data)
end

function RSP.mjPracticeBattleUserStats(ret_data,req_data)
    Event.Brocast(NetEvt.mjPracticeBattleUserStats,ret_data.data,req_data)
end

function RSP.mjPracticeBattleWeeklyAward(ret_data,req_data)

    local show_rewards = {}
    for k,item in pairs(ret_data.data or {}) do
        local item = { itemId = item.itemId,num = item.count,category = item.category }
        table.insert(show_rewards,item)
    end

    --修改状态
    if _instance.pk_data then
        if _instance.pk_data.TaskProgressWithAwards[1] then
            _instance.pk_data.TaskProgressWithAwards[1].taskProgress.status = EnumDefine.TaskStatus.Received
            _instance:mjPracticeHome()
        end
    end

    Event.Brocast(NetEvt.mjPracticeBattleWeeklyAward,ret_data.data,req_data,show_rewards) 
end

function RSP.mjPracticeBattleMatch(ret_data,req_data)

    if ret_data.code == 1313 then
        UIHelper.ShowView(UIViewDef.MahjongStudyVerify,function ()
            _instance:mjPracticeBattleMatch(req_data.classifyId,req_data.moduleId)
        end)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        return
    end

    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddMahjongStudyPkMatch(nil, req_data.classifyId,req_data.moduleId)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus, true)
    end
    Event.Brocast(NetEvt.mjPracticeBattleMatch,ret_data.data,req_data) 
end

function RSP.mjPracticeBattleConfirmMatch(ret_data,req_data,is_time_out)
    if is_time_out then
        --超时重试！！！！
        _instance:mjPracticeBattleConfirmMatch(req_data.matchId)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.mjPracticeBattleConfirmMatch,ret_data.data,req_data) 
end

function RSP.mjPracticeBattleCancelMatch(ret_data,req_data)
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancelMahjongStudyMatch(req_data)
    Event.Brocast(NetEvt.mjPracticeBattleCancelMatch,ret_data.data,req_data) 
end

function RSP.mjPracticeBattleQuit(ret_data,req_data,is_time_out)
    if is_time_out then
        --超时重试！！！！
        _instance:mjPracticeBattleQuit(req_data.matchId)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance:CleanPkData()
    Event.Brocast(NetEvt.mjPracticeBattleQuit,ret_data.data,req_data)  
end

function RSP.mjPracticeBattleAnswer(ret_data,req_data)
    Event.Brocast(NetEvt.mjPracticeBattleAnswer,ret_data.data,req_data)  
end

function RSP.mjPracticeBattleResult(ret_data,req_data,is_time_out)

    if is_time_out then
        --超时重试！！！！
        _instance:mjPracticeBattleResult(req_data.matchId,req_data.moduleId)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    UIHelper.ShowView(UIViewDef.MahjongStudyContestResult,req_data.moduleId,req_data.matchId,ret_data.data)
    Event.Brocast(NetEvt.mjPracticeBattleResult,ret_data.data,req_data)  
end

function RSP.mjPracticeBattleReconnect(ret_data,req_data,is_time_out)
    
    if is_time_out then
        --超时重试！！！！
        _instance:mjPracticeBattleReconnect(req_data.matchId)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance.pk_qa_data = ret_data.data
    _instance.cur_matchingId = req_data.matchId
    _instance.reconnectMatchId = nil
     --播放對局bgm 
    if not SoundManager.IsPlayBgMusic("bgm_mahjongstudy_contest") then
        SoundManager.PlayBgMusic("bgm_mahjongstudy_contest")
    end
    UIHelper.HideView(UIViewDef.MahjongStudyQA)
    UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,nil,nil,nil,true,false,true)
    Event.Brocast(NetEvt.mjPracticeBattleReconnect,ret_data.data,req_data)  
end

function RSP.mjPracticeBatttleRank(ret_data,req_data)
    _instance.rank_data = ret_data.data
    Event.Brocast(NetEvt.mjPracticeBatttleRank,ret_data.data,req_data)
end

function RSP.mjPracticeBattleReview(ret_data,req_data)
    _instance.pk_preview_data = ret_data.data
    Event.Brocast(NetEvt.mjPracticeBattleReview,ret_data.data,req_data)  
end

function RSP.mjPracticeBattleReconnectCheck(ret_data,req_data)

    local flag = ret_data.data
    if flag == false then
        --没办法断线重连回去了，请求结算
        _instance:mjPracticeBattleResult(req_data.matchId,req_data.moduleId)
    end
    Event.Brocast(NetEvt.mjPracticeBattleReconnectCheck,ret_data.data,req_data)  
end

function RSP.mjPracticeBattleInterrupt(ret_data,req_data,is_time_out)
    if is_time_out then
        --超时重试！！！！
        _instance:mjPracticeBattleInterrupt(req_data.matchId)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.mjPracticeBattleInterrupt,ret_data.data,req_data)  
end

function RSP.createPracticeRoom(ret_data,req_data)
    if _instance.cache_rule_data  and req_data.rule then    
        _instance.cache_rule_data.operVarTime = req_data.rule.operVarTime
        _instance.cache_rule_data.robotOperTime = req_data.rule.robotOperTime
        _instance.cache_rule_data.operFixedTime = req_data.rule.operFixedTime
        _instance.cache_rule_data.isDiscardRecommend = req_data.rule.isDiscardRecommend
    end
    Event.Brocast(NetEvt.createPracticeRoom,ret_data.data,req_data)  
end

function RSP.practiceRoomAction(ret_data,req_data)
    
    if req_data.action == 3 then
        if _instance.cache_rule_data and req_data.rule then
            _instance.cache_rule_data.operVarTime = req_data.rule.operVarTime
            _instance.cache_rule_data.robotOperTime = req_data.rule.robotOperTime
            _instance.cache_rule_data.operFixedTime = req_data.rule.operFixedTime
            _instance.cache_rule_data.isDiscardRecommend = req_data.rule.isDiscardRecommend
        end
    end
    Event.Brocast(NetEvt.practiceRoomAction,ret_data.data,req_data)  
end

function RSP.practiceCpuUpdate(ret_data,req_data)
    
    Event.Brocast(NetEvt.practiceCpuUpdate,ret_data.data,req_data)  
end

function RSP.cpuInfoCommon(ret_data,req_data)

    Event.Brocast(NetEvt.cpuInfoCommon,ret_data.data,req_data)  
end

function RSP.getPracticeRule(ret_data,req_data)
    _instance.cache_rule_data = ret_data.data
    Event.Brocast(NetEvt.getPracticeRule,ret_data.data,req_data)  
end

function RSP.mjCheatingGetQuestion(ret_data,req_data)

    Event.Brocast(NetEvt.mjCheatingGetQuestion,ret_data.data,req_data)  
end

function RSP.mjCheatingAnswerQuestion(ret_data,req_data)
    
    Event.Brocast(NetEvt.mjCheatingAnswerQuestion,ret_data.data,req_data)  
end

function RSP.mjEffectAnalyse(ret_data,req_data)
    
    Event.Brocast(NetEvt.mjEffectAnalyse,ret_data.data,req_data)  
end

function RSP.mjEffectHome(ret_data,req_data)

    _instance.paixiao_page_data = ret_data.data
    Event.Brocast(NetEvt.mjEffectHome,ret_data.data,req_data)  
end

function RSP.mjEffectDailyRank(ret_data,req_data)

    if req_data.tab == 1 then
        _instance.yesterday_rank_data = ret_data.data  
    end
   
    Event.Brocast(NetEvt.mjEffectDailyRank,ret_data.data,req_data)  
end

function RSP.mjEffectPracticeStart(ret_data,req_data,is_time_out)

    if is_time_out then
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        return
    end
    _instance.px_study_data = ret_data.data
    _instance.px_study_rule = req_data
    Event.Brocast(NetEvt.mjEffectPracticeStart,ret_data.data,req_data)  
end

function RSP.mjEffectPracticeAnswer(ret_data,req_data,is_time_out)
    if is_time_out then
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance.last_px_study_answer_data = ret_data.data
    Event.Brocast(NetEvt.mjEffectPracticeAnswer,ret_data.data,req_data)  
end

function RSP.mjEffectPracticeNext(ret_data,req_data,is_time_out)
    if is_time_out then
        Event.Brocast(InternalEvt.mahjong_tryagain) 
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.mjEffectPracticeNext,ret_data.data,req_data)  
end

function RSP.mjEffectPracticeEnd(ret_data,req_data)
    Event.Brocast(NetEvt.mjEffectPracticeEnd,ret_data.data,req_data) 
end

function RSP.mjEffectPracticeUndo(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        return
    end
    _instance.px_study_data = ret_data.data
    Event.Brocast(NetEvt.mjEffectPracticeUndo,ret_data.data,req_data) 
end

function RSP.mjEffectDailyStart(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        UIHelper.HideView(UIViewDef.MahjongStudyQA)
        return
    end

    --播放對局bgm 
    if not SoundManager.IsPlayBgMusic("bgm_mahjongstudy_contest") then
        SoundManager.PlayBgMusic("bgm_mahjongstudy_contest")
    end

    _instance.px_challenge_data = ret_data.data
    Event.Brocast(NetEvt.mjEffectDailyStart,ret_data.data,req_data) 
end

function RSP.mjEffectDailyAnswer(ret_data,req_data,is_time_out)
    if is_time_out then
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance.last_px_challenge_answer_data = ret_data.data
    Event.Brocast(NetEvt.mjEffectDailyAnswer,ret_data.data,req_data) 
end

function RSP.mjEffectDailyNext(ret_data,req_data,is_time_out)
    if is_time_out then
        Event.Brocast(InternalEvt.mahjong_tryagain,true)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.mjEffectDailyNext,ret_data.data,req_data) 
end

function RSP.mjEffectDailyEnd(ret_data,req_data)
    Event.Brocast(NetEvt.mjEffectDailyEnd,ret_data.data,req_data) 
end

function RSP.mjEffectDailyReview(ret_data,req_data,is_time_out)

    if is_time_out then
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance.px_challenge_pv_data = ret_data.list
    _instance.px_cache_pv_list = {}
    Event.Brocast(NetEvt.mjEffectDailyReview,ret_data.list,req_data) 
end

--endregion--------------------------------------RSP----------------------------
return M
