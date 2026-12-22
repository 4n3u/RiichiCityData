--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/24 16:53:32
    Comment: 创建自建赛界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local multi_toggle_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(71 / 255, 94 / 255, 152 / 255)
}
local single_toggle_colors = {
    [1] = Color.New(45 / 255, 163 / 255, 254 / 255),
    [2] = Color.New(154 / 255, 163 / 255, 193 / 255),
}

local ContentSettingType = {
    Common = 1,
    More = 2
}
--更多玩法
local tab_enter_password_idx = 3
local tab_more_setting_idx = 6
local stage_unlimit_idx = 1

local enter_tab_idx_trans = {
    [1] = EnumDefine.MatchEnterRulesType.None,
    [2] = EnumDefine.MatchEnterRulesType.Review,
    [3] = EnumDefine.MatchEnterRulesType.Password
}
local match_rule_idx_trans = {
    [1] = EnumDefine.MatchRulesType.Assign,
    [2] = EnumDefine.MatchRulesType.Random,
    [3] = EnumDefine.MatchRulesType.Advance,
}
local round_idx_trans = {
    [1] = EnumDefine.RoundType.South,
    [2] = EnumDefine.RoundType.East,
    [3] = EnumDefine.RoundType.One,
}

local player_count_trans = {
    [1] = EnumDefine.PlayerCount.Four,
    [2] = EnumDefine.PlayerCount.Three,
}

local cd_time_trans = {
    [1] = {operFixedTime = 3, operVarTime = 5},
    [2] = {operFixedTime = 5, operVarTime = 10},
    [3] = {operFixedTime = 5, operVarTime = 20},
    [4] = {operFixedTime = 30, operVarTime = 0},
}

local init_score_trans
local init_score_trans_4 = {
    [1] = 25000,
    [2] = 30000,
    [3] = 100000,
}
local init_score_trans_3 = {
    [1] = 35000,
}

local first_score_trans
local first_score_trans_4 = {
    [1] = 25000,
    [2] = 30000
}
local first_score_trans_3 = {
    [1] = 40000,
    [2] = 50000
}


local ting_max_val = {
    [1] = 10000,
    [2] = 10000,
    [3] = 10000
}

local order_points_trans = {
    [1] = 20,
    [2] = 10,
    [3] = -10,
    [4] = -20
}

local chi_bao_trans
local chi_bao_trans_4 = {
    [1] = 0,
    [2] = 3,
    [3] = 4,
}
local chi_bao_trans_3 = {
    [1] = 0,
    [2] = 2,
}

local ret_points_trans
local ret_points_trans_4 = {
    [1] = 25000,
    [2] = 30000,
}
local ret_points_trans_3 = {
    [1] = 40000,
    [2] = 50000,
}

local calculate_score_trans = {
    [1] = 0,
    [2] = 1,
}

local timelimit_type_trans = {
    [1] = 1, --当局结束
    [2] = 2, --次局结束
}

local join_type_trans = {
    [1] = 0, --无限制
    [2] = 1, --邀请制
}

-- 罚符信息
local default_penaltyInfo = {[1] = {num = 1, pointsCount = 1000 * 3}, [2] = {num = 2, pointsCount = 1500}, [3] = {num = 3, pointsCount = 1000}}
local default_penaltyInfo_3 = {[1] = {num = 1, pointsCount = 1000 * 2}, [2] = {num = 2, pointsCount = 1000}}
local default_fristReqPoints = 30000
local default_fristRePoqints_3 = 40000
--赤なし設置 （无赤）
local more_wrc_setting = {
    --playerCount = 4,         -- 玩家数量    
    --round = EnumDefine.RoundType.East,               -- 回合类型 1：东风战 2：东南战 3：一局
    initialPoints = 30000,     -- 初始点数 
    fristReqPoints = default_fristReqPoints,    -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu = true,         -- 是否能南入或者西入
    isKnock = true,          -- 是否击飞
    penaltyInfo = default_penaltyInfo, -- 罚符信息
    orderPoints = {15, 5, -5, -15} ,-- 顺位马
    isTopReward = false,       -- 是否有头名赏
    isYiFa = true,            -- 是否有一发规则 
    numRedCard = 0,         -- 赤宝牌数量
    isGangLiDora = true,      -- 是否有杠里宝
    isGangDora = true,        -- 是否有杠宝
    isLiDora = true,          -- 是否允许翻里宝
    isGangOpen = true,        -- 是否有杠完即开规则
    isNineCards = false,       -- 九种九牌流局是否开启
    isFourWinds = false,       -- 四风连打流局是否开启
    isFourGang = false,        -- 四杠散了流局是否开启
    isFourRiichi = false,      -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe = false,         -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd = false,       -- 是否和牌终局
    isLastTingEnd = false,     -- 是否听牌终局
    isQieShang = true,        -- 是否有切上满贯玩法
    isCutOff = true,          -- 是否允许头跳
    isAddUpYakuman = false,    -- 是否累计役满
    isMultipleYakuman = true, -- 是否计算多倍役满
    isGangPay = true,         -- 是否有大明杠包牌规则
    isPayYakuman = true,      -- 是否有役满包牌规则
    isQiangGang = true,       -- 国士是否允许抢杠 
    isRenHe = true,           -- 是否能人和
    isOfficial = false,        -- 是否官方赛事
    type = 1,              -- 赛事类型
    minimumPoints = 30000,     -- 返点
    isChiDuan = true,
    isChiTi = false,
    isJinChiTi = false,
}
--一発裏なし 连盟公式/A规则 （无一发宝牌）
local more_a_setting = {
    --playerCount = 4,         -- 玩家数量    
    --round = EnumDefine.RoundType.East,               -- 回合类型 1：东风战 2：东南战 3：一局
    initialPoints = 30000,     -- 初始点数 
    fristReqPoints = default_fristReqPoints,    -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu = true,         -- 是否能南入或者西入
    isKnock = true,          -- 是否击飞
    penaltyInfo = default_penaltyInfo, -- 罚符信息
    orderPoints = {8, 4, -4, -8} ,-- 顺位马
    isTopReward = false,       -- 是否有头名赏
    isYiFa = false,            -- 是否有一发规则 
    numRedCard = 0,         -- 赤宝牌数量
    isGangLiDora = false,      -- 是否有杠里宝
    isGangDora = false,        -- 是否有杠宝
    isLiDora = false,          -- 是否允许翻里宝
    isGangOpen = true,        -- 是否有杠完即开规则
    isNineCards = true,       -- 九种九牌流局是否开启
    isFourWinds = true,       -- 四风连打流局是否开启
    isFourGang = true,        -- 四杠散了流局是否开启
    isFourRiichi = true,      -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe = false,         -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd = false,       -- 是否和牌终局
    isLastTingEnd = false,     -- 是否听牌终局
    isQieShang = false,        -- 是否有切上满贯玩法
    isCutOff = true,          -- 是否允许头跳
    isAddUpYakuman = false,    -- 是否累计役满
    isMultipleYakuman = true, -- 是否计算多倍役满
    isGangPay = true,         -- 是否有大明杠包牌规则
    isPayYakuman = true,      -- 是否有役满包牌规则
    isQiangGang = true,       -- 国士是否允许抢杠 
    isRenHe = true,           -- 是否能人和
    isOfficial = false,        -- 是否官方赛事
    type = 2,              -- 赛事类型
    minimumPoints = 30000,     -- 返点
    isChiDuan = true,
    isChiTi = false,
    isJinChiTi = false,
}
--Mリーグルール(M联赛规则)
local more_league_setting = {
    --playerCount = 4,         -- 玩家数量    
    --round = EnumDefine.RoundType.East,               -- 回合类型 1：东风战 2：东南战 3：一局
    initialPoints = 25000,     -- 初始点数 
    fristReqPoints = 25000,    -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu = false,         -- 是否能南入或者西入
    isKnock = false,          -- 是否击飞
    penaltyInfo = default_penaltyInfo, -- 罚符信息
    orderPoints = {30, 10, -10, -30} ,-- 顺位马
    isTopReward = true,       -- 是否有头名赏
    isYiFa = true,            -- 是否有一发规则 
    numRedCard = 3,         -- 赤宝牌数量
    isGangLiDora = true,      -- 是否有杠里宝
    isGangDora = true,        -- 是否有杠宝
    isLiDora = true,          -- 是否允许翻里宝
    isGangOpen = true,        -- 是否有杠完即开规则
    isNineCards = false,       -- 九种九牌流局是否开启
    isFourWinds = false,       -- 四风连打流局是否开启
    isFourGang = false,        -- 四杠散了流局是否开启
    isFourRiichi = false,      -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe = false,         -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd = false,       -- 是否和牌终局
    isLastTingEnd = false,     -- 是否听牌终局
    isQieShang = true,        -- 是否有切上满贯玩法
    isCutOff = true,          -- 是否允许头跳
    isAddUpYakuman = false,    -- 是否累计役满
    isMultipleYakuman = true, -- 是否计算多倍役满
    isGangPay = false,         -- 是否有大明杠包牌规则
    isPayYakuman = true,      -- 是否有役满包牌规则
    isQiangGang = false,       -- 国士是否允许抢杠 
    isRenHe = false,           -- 是否能人和
    isOfficial = false,        -- 是否官方赛事
    type = 3,              -- 赛事类型
    minimumPoints = 30000,     -- 返点
    isChiDuan = true,
    isChiTi = false,
    isJinChiTi = false,
    isTailContinue = true,
    isMinusRiichi = true,
    isSameOrder = true,
}
--人気ルールＩ(人气规则1)(段位战规则)
local more_tianfeng_setting_4 = {
    --playerCount = 4,         -- 玩家数量    
    --round = EnumDefine.RoundType.East,               -- 回合类型 1：东风战 2：东南战 3：一局
    initialPoints = 25000,     -- 初始点数 
    fristReqPoints = default_fristReqPoints,    -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu = true,         -- 是否能南入或者西入
    isKnock = true,          -- 是否击飞
    penaltyInfo = default_penaltyInfo, -- 罚符信息
    orderPoints = {30, 10, -10, -30} ,-- 顺位马
    isTopReward = true,       -- 是否有头名赏
    isYiFa = true,            -- 是否有一发规则 
    numRedCard = 3,         -- 赤宝牌数量
    isGangLiDora = true,      -- 是否有杠里宝
    isGangDora = true,        -- 是否有杠宝
    isLiDora = true,          -- 是否允许翻里宝
    isGangOpen = true,        -- 是否有杠完即开规则
    isNineCards = true,       -- 九种九牌流局是否开启
    isFourWinds = true,       -- 四风连打流局是否开启
    isFourGang = true,        -- 四杠散了流局是否开启
    isFourRiichi = true,      -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe = true,         -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd = true,       -- 是否和牌终局
    isLastTingEnd = true,     -- 是否听牌终局
    isQieShang = false,        -- 是否有切上满贯玩法
    isCutOff = false,          -- 是否允许头跳
    isAddUpYakuman = true,    -- 是否累计役满
    isMultipleYakuman = true, -- 是否计算多倍役满
    isGangPay = true,         -- 是否有大明杠包牌规则
    isPayYakuman = true,      -- 是否有役满包牌规则
    isQiangGang = true,       -- 国士是否允许抢杠 
    isRenHe = false,           -- 是否能人和
    isOfficial = false,        -- 是否官方赛事
    type = 4,              -- 赛事类型
    minimumPoints = 30000,     -- 返点
    isChiDuan = true,
    isChiTi = false,
    isJinChiTi = false,
}

local more_tianfeng_setting_3 = {
    initialPoints = 35000,     -- 初始点数 
    fristReqPoints = default_fristRePoqints_3,    -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu = true,         -- 是否能南入或者西入
    isKnock = true,          -- 是否击飞
    penaltyInfo = default_penaltyInfo_3, -- 罚符信息
    orderPoints = {20, 0, -20} ,-- 顺位马
    isTopReward = true,       -- 是否有头名赏
    isYiFa = true,            -- 是否有一发规则 
    numRedCard = 2,         -- 赤宝牌数量
    isGangLiDora = true,      -- 是否有杠里宝
    isGangDora = true,        -- 是否有杠宝
    isLiDora = true,          -- 是否允许翻里宝
    isGangOpen = true,        -- 是否有杠完即开规则
    isNineCards = true,       -- 九种九牌流局是否开启
    isFourWinds = false,       -- 四风连打流局是否开启
    isFourGang = true,        -- 四杠散了流局是否开启
    isFourRiichi = false,      -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe = false,         -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd = true,       -- 是否和牌终局
    isLastTingEnd = true,     -- 是否听牌终局
    isQieShang = false,        -- 是否有切上满贯玩法
    isCutOff = false,          -- 是否允许头跳
    isAddUpYakuman = true,    -- 是否累计役满
    isMultipleYakuman = true, -- 是否计算多倍役满
    isGangPay = false,         -- 是否有大明杠包牌规则
    isPayYakuman = true,      -- 是否有役满包牌规则
    isQiangGang = true,       -- 国士是否允许抢杠 
    isRenHe = false,           -- 是否能人和
    isOfficial = false,        -- 是否官方赛事
    type = 4,              -- 赛事类型
    minimumPoints = 40000,     -- 返点
    isChiDuan = true,
    isChiTi = false,
    isJinChiTi = false,
    IsGeMu = false,          --割目
    threeZiMoType = 0, --计算规则（0：自摸损 1：折半）
}
local more_tianfeng_setting = more_tianfeng_setting_4
--人気ルールⅡ
local more_soul_setting = {
    --playerCount = 4,         -- 玩家数量    
    --round = EnumDefine.RoundType.East,               -- 回合类型 1：东风战 2：东南战 3：一局
    initialPoints = 25000,     -- 初始点数 
    fristReqPoints = default_fristReqPoints,    -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu = true,         -- 是否能南入或者西入
    isKnock = true,          -- 是否击飞
    penaltyInfo = default_penaltyInfo, -- 罚符信息
    orderPoints = {15, 5, -5, -15} ,-- 顺位马
    isTopReward = false,       -- 是否有头名赏
    isYiFa = true,            -- 是否有一发规则 
    numRedCard = 3,         -- 赤宝牌数量
    isGangLiDora = true,      -- 是否有杠里宝
    isGangDora = true,        -- 是否有杠宝
    isLiDora = true,          -- 是否允许翻里宝
    isGangOpen = true,        -- 是否有杠完即开规则
    isNineCards = true,       -- 九种九牌流局是否开启
    isFourWinds = true,       -- 四风连打流局是否开启
    isFourGang = true,        -- 四杠散了流局是否开启
    isFourRiichi = true,      -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe = false,         -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd = false,       -- 是否和牌终局
    isLastTingEnd = false,     -- 是否听牌终局
    isQieShang = false,        -- 是否有切上满贯玩法
    isCutOff = false,          -- 是否允许头跳
    isAddUpYakuman = true,    -- 是否累计役满
    isMultipleYakuman = true, -- 是否计算多倍役满
    isGangPay = true,         -- 是否有大明杠包牌规则
    isPayYakuman = true,      -- 是否有役满包牌规则
    isQiangGang = true,       -- 国士是否允许抢杠 
    isRenHe = false,           -- 是否能人和
    isOfficial = false,        -- 是否官方赛事
    type = 5,              -- 赛事类型
    minimumPoints = 30000,     -- 返点
    isChiDuan = true,
    isChiTi = false,
    IsGeMu   = false,
    isJinChiTi = false,
}
local play_type_idx_trans = {
    [1] = more_wrc_setting,
    [2] = more_a_setting,
    [3] = more_league_setting,
    [4] = more_tianfeng_setting,
    [5] = more_soul_setting,
}

local function trans_value_to_idx(tab_trans, v)
    for idx, __ in pairs(tab_trans) do
        if TableUtil.IsSameValue(__, v) then
            return idx
        end
    end

    logError("trans_value_to_idx not find v %s, %s", TableUtil.ToString(tab_trans), TableUtil.ToString(v))
    return 1
end

local function get_play_type_idx(match_info)
    return match_info.type
    -- for idx, setting in ipairs(play_type_idx_trans) do
    --     local is_same = false
    --     for k, v in pairs(setting) do
    --         if not TableUtil.IsSameValue(v, match_info[k]) then
    --             is_same = false
    --             break
    --         else
    --             is_same = true
    --         end
    --     end
    --     if is_same then
    --         return idx
    --     end
    -- end
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.contentElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.contentList)
    self.moreContentElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.moreContentList)
    
    local contentElemsBinder = self.contentElemsBinder
    self.startTimeElemsBinder = CommonHelper.GetUIElemBinder(contentElemsBinder.startTimeInput)
    self.endTimeElemsBinder = CommonHelper.GetUIElemBinder(contentElemsBinder.endTimeInput)
    self.open_toggle = UIToggleComp.new(contentElemsBinder.openToggle, true, single_toggle_colors)
    self.chat_open_toggle = UIToggleComp.new(contentElemsBinder.chatOpenToogle, true, single_toggle_colors)
    self.enter_rules = MultiToggleComp.new(contentElemsBinder.enter_rule_tabs, 1, multi_toggle_colors, function(params, idx, pre_idx)
        if idx == tab_enter_password_idx then
            UIHelper.ShowView(UIViewDef.PasswordInput, 
            function(password_str)
                self.enterPassWord = password_str
            end,
            function()
                self.enterPassWord = nil
                self.enter_rules:ForwardSelect()
            end)
        end
    end)
    self.join_type_comp = MultiToggleComp.new(contentElemsBinder.join_type_tabs, 1, multi_toggle_colors)
    self.match_rules = MultiToggleComp.new(contentElemsBinder.match_rule_tabs, 2, multi_toggle_colors)
    self.play_types = MultiToggleComp.new(contentElemsBinder.play_type_tabs, 4, multi_toggle_colors, function(params, idx, pre_idx)
        if idx == tab_more_setting_idx then
            --更多玩法
            self:ChangeToContent(ContentSettingType.More)
        end
    end)
    self.play_types.on_click_same_cb = function (params, idx)
        if idx == tab_more_setting_idx then
            --更多玩法
            self:ChangeToContent(ContentSettingType.More)
        end
    end
    self.player_num_comp = MultiToggleComp.new(contentElemsBinder.player_num_tabs, 1, multi_toggle_colors, function(params, idx)
        local player_count = player_count_trans[idx]
        self:OnUpdatePlayerCount(player_count)
        self:UpdateDefault()
    end)
    self.round_comp = MultiToggleComp.new(contentElemsBinder.round_tabs, 1, multi_toggle_colors)
    self.cd_comp = MultiToggleComp.new(contentElemsBinder.cd_tabs, 2, multi_toggle_colors)
    self.tips_toggle = UIToggleComp.new(contentElemsBinder.tipsToggle, true, single_toggle_colors)
    self.moqie_toggle = UIToggleComp.new(contentElemsBinder.moQieToggle, true, single_toggle_colors)

    --more
    local moreContentElemsBinder = self.moreContentElemsBinder
   
    --self.init_score_comp = MultiToggleComp.new(moreContentElemsBinder.init_score_tabs, 1, multi_toggle_colors)
    --self.ret_points_comp = MultiToggleComp.new(moreContentElemsBinder.ret_points_tabs, 2, multi_toggle_colors)
    --self.first_core_comp = MultiToggleComp.new(moreContentElemsBinder.first_score_tabs, 2, multi_toggle_colors)
    self.knock_toggle = UIToggleComp.new(moreContentElemsBinder.knockToggle, true, single_toggle_colors)
    self.enter_toggle = UIToggleComp.new(moreContentElemsBinder.enterToggle, true, single_toggle_colors)
    -- self.one_ting_comp = MultiToggleComp.new(moreContentElemsBinder.one_ting_tabs, 1, multi_toggle_colors)
    -- self.two_ting_comp = MultiToggleComp.new(moreContentElemsBinder.two_ting_tabs, 1, multi_toggle_colors)
    -- self.three_ting_comp = MultiToggleComp.new(moreContentElemsBinder.three_ting_tabs, 1, multi_toggle_colors)
    self.top_reward_toggle = UIToggleComp.new(moreContentElemsBinder.topRewardToggle, false, single_toggle_colors, function()
        self:UpdateTopResult()
    end)
    self.chi_duan_toggle = UIToggleComp.new(moreContentElemsBinder.chiDuanToggle, true, single_toggle_colors)
    self.chi_ti_toggle = UIToggleComp.new(moreContentElemsBinder.chiTiToggle, false, single_toggle_colors,function ( is_select )
        local chiti = self.chi_ti_toggle:IsSelect();
        local jinChiti = self.nochi_ti_toggle:IsSelect();
        if chiti == true and jinChiti == true then
            self.nochi_ti_toggle:SetSelect(false);
        end
    end)
    self.nochi_ti_toggle = UIToggleComp.new(moreContentElemsBinder.noChiTiToggle, false, single_toggle_colors,function ( is_select )
        local chiti = self.chi_ti_toggle:IsSelect();
        local jinChiti = self.nochi_ti_toggle:IsSelect();
        if chiti == true and jinChiti == true then
            self.chi_ti_toggle:SetSelect(false);
        end
    end)
    self.yi_fa_toggle = UIToggleComp.new(moreContentElemsBinder.yiFaToggle, true, single_toggle_colors)
    self.chi_bao_comp = MultiToggleComp.new(moreContentElemsBinder.chi_bao_tabs, 2, multi_toggle_colors)
    self.bao_pai_toggle = UIToggleComp.new(moreContentElemsBinder.baoPaiToggle, true, single_toggle_colors)
    self.li_bao_toggle = UIToggleComp.new(moreContentElemsBinder.liBaoToggle, true, single_toggle_colors, function(is_select)
        --关闭杠宝牌时同时需要关闭杠里宝牌
        if not self.gang_bao_toggle:IsSelect() and is_select then
            self.li_bao_toggle:SetSelect(false)
        end
    end)
    self.gang_bao_toggle = UIToggleComp.new(moreContentElemsBinder.gangBaoToggle, true, single_toggle_colors, function(is_select)
        --关闭杠宝牌时同时需要关闭杠里宝牌
        if not is_select then
            self.li_bao_toggle:SetSelect(false)
        end
    end)
    self.gang_kai_toggle = UIToggleComp.new(moreContentElemsBinder.gangKaiToggle, true, single_toggle_colors)
    self.si_gang_toggle = UIToggleComp.new(moreContentElemsBinder.siGangToggle, true, single_toggle_colors)
    self.si_feng_toggle = UIToggleComp.new(moreContentElemsBinder.siFengToggle, true, single_toggle_colors)
    self.si_lizhi_toggle = UIToggleComp.new(moreContentElemsBinder.siLiZhiToggle, true, single_toggle_colors)
    self.jiu_zhong_toggle = UIToggleComp.new(moreContentElemsBinder.jiuZhongToggle, true, single_toggle_colors)
    self.san_hu_toggle = UIToggleComp.new(moreContentElemsBinder.sanHuToggle, true, single_toggle_colors)
    self.hu_end_comp = MultiToggleComp.new(moreContentElemsBinder.hu_end_tabs, 1, multi_toggle_colors)
    self.ting_end_comp = MultiToggleComp.new(moreContentElemsBinder.ting_end_tabs, 1, multi_toggle_colors)
    self.qie_shang_toggle = UIToggleComp.new(moreContentElemsBinder.qieShangToggle, false, single_toggle_colors)
    self.cut_off_toggle = UIToggleComp.new(moreContentElemsBinder.cutOffToggle, false, single_toggle_colors)
    self.lei_ji_toggle = UIToggleComp.new(moreContentElemsBinder.leiJiToggle, true, single_toggle_colors)
    self.duo_bei_toggle = UIToggleComp.new(moreContentElemsBinder.duoBeiToggle, true, single_toggle_colors)
    self.da_ming_bao_toggle = UIToggleComp.new(moreContentElemsBinder.daMingBaoPaiToggle, true, single_toggle_colors)
    self.yi_man_bao_toggle = UIToggleComp.new(moreContentElemsBinder.yiManBaoPaiToggle, true, single_toggle_colors)
    self.re_hu_toggle = UIToggleComp.new(moreContentElemsBinder.reHuToggle, false, single_toggle_colors)
    self.qiang_gang_toggle = UIToggleComp.new(moreContentElemsBinder.qiangGangToggle, true, single_toggle_colors)
    self.same_order_toggle = UIToggleComp.new(moreContentElemsBinder.sameOrderToggle, false, single_toggle_colors)
    self.minus_riichi_toggle = UIToggleComp.new(moreContentElemsBinder.minusRiichiToggle, false, single_toggle_colors)
    self.luck_toggle = UIToggleComp.new(moreContentElemsBinder.luckToggle, false, single_toggle_colors)
    self.kai_lizhi_toggle = UIToggleComp.new(moreContentElemsBinder.kaiLiZhiToggle, false, single_toggle_colors)
    self.shao_ji_toggle = UIToggleComp.new(moreContentElemsBinder.shaoJiToggle, false, single_toggle_colors)
    self.ge_mu_toggle  = UIToggleComp.new(moreContentElemsBinder.geMuToggle, false, single_toggle_colors)
    self.order_points_toggle = UIToggleComp.new(moreContentElemsBinder.orderPointsToggle, true, single_toggle_colors, function(is_select)
       self:OnOrderPointsSelect()
    end)
    -- moreContentElemsBinder.orderPointsTab:SetActive(true)

    self.north_comp = MultiToggleComp.new(moreContentElemsBinder.north_tabs, 1, multi_toggle_colors)
    self.calculate_score_comp = MultiToggleComp.new(moreContentElemsBinder.calculate_score_tabs, 1, multi_toggle_colors)

    self.timelimit_toggle = UIToggleComp.new(contentElemsBinder.timeLimitToogle, false, single_toggle_colors, function(is_select)
        self:OnSelectTimeLimit(is_select) 
    end)
    self:OnSelectTimeLimit(false) 
    self.timeLimitOpenBinder = CommonHelper.GetUIElemBinder(contentElemsBinder.timeLimitOpen)
    self.time_limit_end_type_comp = MultiToggleComp.new(self.timeLimitOpenBinder.end_type, 1, multi_toggle_colors)
    
    self.line_binders = {}
    for i = 1, 3 do
        self.line_binders[i] = CommonHelper.GetUIElemBinder(moreContentElemsBinder["line" .. i])
    end

    self.roomsizelimit_toggle = UIToggleComp.new(contentElemsBinder.roomSizeLimitToogle, false, single_toggle_colors, function(is_select)
        self:OnSelectRoomSizeLimit(is_select) 
    end)
    self:OnSelectRoomSizeLimit(false) 
    self.roomSizeOpenBinder = CommonHelper.GetUIElemBinder(contentElemsBinder.roomSizeLimitOpen)
end

--[[
    有傳match_info說明是在管理界面
    disable_editor 禁止編輯，僅供展示
]]
function M:OnShow(ok_cb, match_info, disable_editor)
    self.ok_cb = ok_cb
    self.is_disable_editor = disable_editor
    self.contentElemsBinder.contentScroll.verticalNormalizedPosition = 1
    self.match_info = match_info
    self:ChangeToContent(ContentSettingType.Common)
    --self.timerTable = TimerTable.new()
    self.is_modify = false
    if match_info ~= nil then
        self:RefreshByMatchInfo(match_info)
        self:UpdateTopResult()
        self.enterPassWord = match_info.enterPassWord
        self.is_modify = true
    else
        self:OnUpdatePlayerCount(EnumDefine.PlayerCount.Four)
        self:UpdateTimeLimit(nil, 60)
        self:UpdateTopResult()
    end
    local contentElemsBinder = self.contentElemsBinder
    if disable_editor then
        self:DisableEditor(true)
        
        local more_setting_go = contentElemsBinder.play_type_tabs[tab_more_setting_idx]
        more_setting_go:GetComponent("UnityEngine.UI.Graphic").raycastTarget = true
        UITools.AddSelfClickHandle(self, more_setting_go, self.OnClickMoreSetting)
    end
    self:UpdateDefault(match_info)

    if self.is_modify then
        contentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
    else
        contentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
    end
    local moreContentElemsBinder = self.moreContentElemsBinder
    if self.is_modify then
        moreContentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
    else
        moreContentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
    end
end

local function CheckInput(input, min, max, error_cb, multiple_num)
    local str = input.text
    if str == "" then
        if error_cb ~= nil then
            error_cb()
        end
        input.text = "0"
        return
    end

    local num = tonumber(str)
    if num == nil then
        if error_cb ~= nil then
            error_cb()
        end
        return
    end
    if num < min then
        if error_cb ~= nil then
            error_cb()
        end
        input.text = tostring(min)
        return
    end

    if num > max then
        if error_cb ~= nil then
            error_cb()
        end
        input.text = tostring(max)
        return
    end
    --转换成整数
    local num2 = math.floor(num / 100) * 100
    if multiple_num ~= nil then
        if num2 % multiple_num ~= 0 then
            if error_cb ~= nil then
                error_cb()
            end
        end
    end

    input.text = num2
    return true
end

local function ShowInputTips(binder, is_error)
    binder.error_tips.gameObject:SetActive(is_error)
    binder.tips.gameObject:SetActive(not is_error)
    binder.error_img:SetActive(is_error)
end

local function CheckInputWithErr(input, min, max, error_cb, multiple_num)
    local str = input.text
    if str == "" then
        if error_cb ~= nil then
            error_cb()
        end
        return false
    end

    local num = tonumber(str)
    if num == nil then
        if error_cb ~= nil then
            error_cb()
        end
        return false
    end
    if num < min then
        if error_cb ~= nil then
            error_cb()
        end
        return false
    end

    if num > max then
        if error_cb ~= nil then
            error_cb()
        end
        return false
    end
    if multiple_num ~= nil then
        if num % multiple_num ~= 0 then
            if error_cb ~= nil then
                error_cb()
            end
            return false
        end
    end

    return true, num
end

function M:OnToggleChiti( ... )
    local chiti = self.chi_ti_toggle:IsSelect();
    local jinChiti = self.nochi_ti_toggle:IsSelect();
    if chiti == true and jinChiti == true then
        self.nochi_ti_toggle:SetSelect(false);
    end
end

function M:OnToggleJinChiti( ... )
    local chiti = self.chi_ti_toggle:IsSelect();
    local jinChiti = self.nochi_ti_toggle:IsSelect();
    if chiti == true and jinChiti == true then
        self.chi_ti_toggle:SetSelect(false);
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local contentElemsBinder = self.contentElemsBinder
    local moreContentElemsBinder = self.moreContentElemsBinder

    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    --content
    UITools.AddSelfClickHandle(self, contentElemsBinder.dayTipsBtn, self.OnClickDayTips)
    UITools.AddSelfClickHandle(self, contentElemsBinder.playTipsBtn, self.OnClickPlayTips)
    UITools.AddSelfClickHandle(self, contentElemsBinder.startTimeInput, self.OnClickStartTime)
    UITools.AddSelfClickHandle(self, contentElemsBinder.endTimeInput, self.OnClickEndTime)
    UITools.AddSelfClickHandle(self, contentElemsBinder.okBtn, self.OnClickOk)

    UITools.AddSelfClickHandle(self,contentElemsBinder.hotTipBtn1,self.OnClickHotTip1)
    UITools.AddSelfClickHandle(self,contentElemsBinder.hotTipBtn2,self.OnClickHotTip2)
    UITools.AddSelfButtonClick(self, contentElemsBinder.joinTipsBtn, self.OnClickJoinTips)
    UITools.AddSelfButtonClick(self, contentElemsBinder.matchOpenTipBtn, self.OnClickMatchOpenTip)

    --more content
    UITools.AddSelfClickHandle(self, moreContentElemsBinder.retBtn, self.OnClickRet)
    UITools.AddSelfClickHandle(self, moreContentElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.changeSelfCfg,self.changeSelfCfg)
    Event.AddSelfListener(self,NetEvt.createSelfBuild,self.createSelfBuild)


    moreContentElemsBinder.oneTingInputEvent.luaFunc = function()
        CheckInput(moreContentElemsBinder.oneTingInput, 0, 10000)
    end

    moreContentElemsBinder.twoTingInputEvent.luaFunc = function()
        CheckInput(moreContentElemsBinder.twoTingInput, 0, 10000)
    end

    moreContentElemsBinder.thereTingInputEvent.luaFunc = function()
        CheckInput(moreContentElemsBinder.thereTingInput, 0, 10000)
    end

    local roomSizeInput = self.roomSizeOpenBinder.roomSizeInput
    csharp.AnimEventTrigger.GetOrAdd(roomSizeInput.gameObject).luaFunc = function()


        ShowInputTips(self.roomSizeOpenBinder, false)
        local ok, num = CheckInputWithErr(roomSizeInput, 1, 1000, function()
            ShowInputTips(self.roomSizeOpenBinder, true)
        end, 1)
    end

    --返点数必须大于初始点数
    local initScoreInput = moreContentElemsBinder.initScoreInput
    local retPointsInput = moreContentElemsBinder.retPointsInput

    csharp.AnimEventTrigger.GetOrAdd(initScoreInput.gameObject).luaFunc = function()
        ShowInputTips(self.line_binders[1], false)
        local ok, num = CheckInputWithErr(initScoreInput, -500000, 1000000, function()
            self.line_binders[1].error_tips.text = i18NStr.TOURNAMENT_RET_ERR_TIPS
            ShowInputTips(self.line_binders[1], true)
        end, 100)
        if ok and not self.disable_input_tips then
            --返点必须大于等于初始点数
            local is_top_select = self.top_reward_toggle:IsSelect()
            if num > tonumber(moreContentElemsBinder.retPointsInput.text) and is_top_select then


                if is_top_select then
                    self.line_binders[1].error_tips.gameObject:SetActive(true)
                    self.line_binders[1].tips.gameObject:SetActive(false)
                    self.line_binders[1].error_img:SetActive(true)
                    self.line_binders[1].error_tips.text = i18NStr.TOURNAMENT_RET_ERR_TIPS
                    self.top_reward_toggle:DisableEditor(false)
                else 
                    moreContentElemsBinder.top_error_tip.text =  i18NStr.THE_TOP_ERR_TIP
                    moreContentElemsBinder.top_result.text = ""
                    self.top_reward_toggle:DisableEditor(true)
                end

            else
                self.top_reward_toggle:DisableEditor(false)
                moreContentElemsBinder.top_error_tip.text = ""
                self:UpdateTopResult()
            end
        end
    end
    
    csharp.AnimEventTrigger.GetOrAdd(retPointsInput.gameObject).luaFunc = function()
        ShowInputTips(self.line_binders[2], false)
        local ok, num = CheckInputWithErr(retPointsInput, -500000, 1000000, function()
            self.line_binders[2].error_tips.text = i18NStr.TOURNAMENT_RET_ERR_TIPS
            ShowInputTips(self.line_binders[2], true)

        end, 100)
        if ok and not self.disable_input_tips  then
            --返点必须大于等于初始点数
            local is_top_select = self.top_reward_toggle:IsSelect()
            if num < tonumber(moreContentElemsBinder.initScoreInput.text)  then

                if is_top_select then
                    self.line_binders[2].error_tips.gameObject:SetActive(true)
                    self.line_binders[2].tips.gameObject:SetActive(false)
                    self.line_binders[2].error_img:SetActive(true)
                    self.line_binders[2].error_tips.text = i18NStr.TOURNAMENT_RET_ERR_TIPS
                    self.top_reward_toggle:DisableEditor(false)
                else
                    moreContentElemsBinder.top_error_tip.text =  i18NStr.THE_TOP_ERR_TIP
                    moreContentElemsBinder.top_result.text = ""
                    self.top_reward_toggle:DisableEditor(true)
                end
            else
                self.top_reward_toggle:DisableEditor(false)
                moreContentElemsBinder.top_error_tip.text = ""
                self:UpdateTopResult()
            end
        end
    end
    local firstScoreInput = moreContentElemsBinder.firstScoreInput
    csharp.AnimEventTrigger.GetOrAdd(firstScoreInput.gameObject).luaFunc = function()
        ShowInputTips(self.line_binders[3], false)

        local ok, num = CheckInputWithErr(firstScoreInput, -500000, 1000000, function()
            ShowInputTips(self.line_binders[3], true)
        end, 100)
        --1位必要点数必须大于等于初始点数
        if ok and not self.disable_input_tips then
            if num < tonumber(moreContentElemsBinder.initScoreInput.text) then
                ShowInputTips(self.line_binders[3], true)
            end
        end
    end


    ---顺位马
    for k, v in pairs( moreContentElemsBinder.order_input_list or {}) do
        local orderInput = v
        csharp.AnimEventTrigger.GetOrAdd(orderInput.gameObject).luaFunc = function()

            local all_ok = true

            for k,v in pairs(moreContentElemsBinder.order_input_list or {}) do
                
                local ok,num = CheckInputWithErr(v, -10000, 10000, function()
                    moreContentElemsBinder.order_error_tip.text = i18NStr.ORDER_NUMBER_ERROR
                end, 1)
                
                if ok ~= true then
                    all_ok = false
                    break
                end
            end

            if all_ok then

               if self:GetOrderSetOk() then
                   moreContentElemsBinder.order_error_tip.text = ""
               else
                   moreContentElemsBinder.order_error_tip.text = i18NStr.ORDER_RANK_ERROR
               end
            end
        end
    end
   
    local timeLimitOpenBinder = self.timeLimitOpenBinder
    UITools.AddSelfButtonClick(self, timeLimitOpenBinder.subBtn, self.OnClickTimeLimitSub)
    UITools.AddSelfButtonClick(self, timeLimitOpenBinder.addBtn, self.OnClickTimeLimitAdd)
    UITools.AddSelfButtonClick(self, timeLimitOpenBinder.addTenBtn, self.OnClickTimeLimitAddTen)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.enterPassWord = nil
    self.is_disable_editor = nil
    UIHelper.HideView(UIViewDef.SelectDateTime)
end

--界面销毁
function M:OnDestroy()
end

function M:GetOrderSetOk()

    local moreContentElemsBinder = self.moreContentElemsBinder
    local playerCount =  player_count_trans[self.player_num_comp:GetSelectIdx()]
    local vals = {}
    for i = 1,playerCount do
        local val = moreContentElemsBinder.order_input_list[i].text 
        if val ~= "" then
            val = tonumber(val)

            log("the vals is %s",val)
        else
            val = 0
        end
        table.insert(vals,val)
    end

    if playerCount == 4 and vals[1] >= vals[2] and vals[2] >= vals[3] and vals[3] >= vals[4] then
        return true
    elseif playerCount == 3 and vals[1] >= vals[2] and vals[2] >= vals[3] then
        return true
    else
        return false
    end
end

function M:OnSelectTimeLimit(is_select)
    local contentElemsBinder = self.contentElemsBinder
    contentElemsBinder.timeLimitOpen:SetActive(is_select)
    if is_select then
        contentElemsBinder.content_2.sizeDelta = Vector2.New(1660, 280)
    else
        contentElemsBinder.content_2.sizeDelta = Vector2.New(1660, 80)
    end
    contentElemsBinder.content_2.gameObject:SetActive(false)
    contentElemsBinder.content_2.gameObject:SetActive(true)
end

function M:OnSelectRoomSizeLimit(is_select)
    local contentElemsBinder = self.contentElemsBinder
    contentElemsBinder.roomSizeLimitOpen:SetActive(is_select)
    if is_select then
        contentElemsBinder.content_1_2.sizeDelta = Vector2.New(1660, 224)
    else
        contentElemsBinder.content_1_2.sizeDelta = Vector2.New(1660, 120)
    end
    contentElemsBinder.content_1_2.gameObject:SetActive(false)
    contentElemsBinder.content_1_2.gameObject:SetActive(true)
end

function M:ChangeToContent(t)
    self.content_setting_type = t
    if t == ContentSettingType.Common then
        self.uiElemsBinder.contentList:SetActive(true)
        self.uiElemsBinder.moreContentList:SetActive(false)
    else
        self.uiElemsBinder.contentList:SetActive(false)
        self.uiElemsBinder.moreContentList:SetActive(true)
    end
end

function M:OnClickClose()
    self.select_end_date = nil
    self.select_start_date = nil
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickDayTips()
    local contentElemsBinder = self.contentElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.TOURNAMENT_CREATE_DAY_TIPS, contentElemsBinder.day_tips_pos.position)
end

function M:OnClickPlayTips()
    local contentElemsBinder = self.contentElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.TOURNAMENT_CREATE_PLAY_TIPS, contentElemsBinder.play_tips_pos.position)
end

function M:OnClickHotTip1()
    local contentElemsBinder = self.contentElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.TOURNAMENT_CREATE_HOT_TIP_1, contentElemsBinder.hot_tips_pos1.position)
end

function M:OnClickHotTip2()
    local contentElemsBinder = self.contentElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.TOURNAMENT_CREATE_HOT_TIP_2, contentElemsBinder.hot_tips_pos2.position)
end

function M:OnClickJoinTips()
    local contentElemsBinder = self.contentElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.BUILD_CREATE_JOIN_TIPS, contentElemsBinder.join_tips_pos.position)
end

function M:OnClickMatchOpenTip()
local contentElemsBinder = self.contentElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.MATCHOPEN_TIP, contentElemsBinder.open_tips.position)
end

local function StageIdxToStageNum(idx)
    if idx == stage_unlimit_idx - 1 then
        return 0
    end
    return idx + 9
end

local function StageNumToIdx(num)
    if num == 0 then
        return stage_unlimit_idx - 1
    end
    return num - 9
end


function M:OnClickOk()
    local uiElemsBinder = self.uiElemsBinder
    local contentElemsBinder = self.contentElemsBinder
    local moreContentElemsBinder = self.moreContentElemsBinder

    local name = contentElemsBinder.nameInput.text
    if name == nil or name == "" or utf8.len(name) > 20 then
        self.contentElemsBinder.nameTipTxt.gameObject:SetActive(true)
        -- CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_NAME_ERR)
        self.contentElemsBinder.contentScroll.verticalNormalizedPosition = 1
        self.contentElemsBinder.nameTipTxt.text = i18NStr.TOURNAMENT_CREATE_TIPS_NAME_ERR
        return
    end
    self.contentElemsBinder.nameTipTxt.gameObject:SetActive(false)

    if self.select_start_date == nil or self.select_end_date == nil then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_DATE_ERR)
        return
    end
    --if self.select_end_date:ToFileTimeUtc() <= self.select_start_date:ToFileTimeUtc() then
    if DateUtil.CompareDateYMDHM(self.select_end_date, self.select_start_date) ~= 1 then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_DATE_ERR)
        return
    end

    local des = contentElemsBinder.desInput.text
    if des ~= nil and utf8.len(des) > 500 then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_DES_ERR)
        return
    end

    local isPublic = self.open_toggle:IsSelect()
    local is_chat_open = self.chat_open_toggle:IsSelect() --
    local enterRulesType = enter_tab_idx_trans[self.enter_rules:GetSelectIdx()]
    --self.enterPassWord
    local matchRulesType = match_rule_idx_trans[self.match_rules:GetSelectIdx()]
    local lowStageRank = StageIdxToStageNum(contentElemsBinder.stageStartDropdown.value)
    local highStageRank = StageIdxToStageNum(contentElemsBinder.stageEndDropdown.value)
    if lowStageRank ~= 0 and highStageRank ~= 0 then
        if lowStageRank > highStageRank then
            CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_STAGE_ERR)
            return
        end
    end

    if not self:GetOrderSetOk() then
        CommonHelper.ShowTips(i18NStr.ORDER_RANK_ERROR)
        return 
    end


    local match_info = {}
    match_info.name = name
    
    match_info.startTime = os.time(self.select_start_date)
    match_info.endTime = os.time(self.select_end_date)
    match_info.briefIntroduction = des
    match_info.isPublic = isPublic
    match_info.isOpenFace = is_chat_open
    match_info.enterRulesType = enterRulesType
    match_info.matchRulesType = matchRulesType
    match_info.lowStageRank = lowStageRank
    match_info.highStageRank = highStageRank
    if enterRulesType == EnumDefine.MatchEnterRulesType.Password then
        match_info.enterPassWord = self.enterPassWord
    end

    --match_info.playerCount = 4--self.player_num_comp:GetSelectIdx()
    match_info.playerCount = player_count_trans[self.player_num_comp:GetSelectIdx()]
    match_info.round = round_idx_trans[self.round_comp:GetSelectIdx()]
    local oper_cd = cd_time_trans[self.cd_comp:GetSelectIdx()]
    match_info.operFixedTime = oper_cd.operFixedTime
    match_info.operVarTime = oper_cd.operVarTime
    match_info.isConvenientTips = self.tips_toggle:IsSelect()
    match_info.isHandFondle = self.moqie_toggle:IsSelect();
    match_info.fightType = join_type_trans[self.join_type_comp:GetSelectIdx()]
    match_info.isTimeLimit = self.timelimit_toggle:IsSelect()
    match_info.limitTime = math.floor(tonumber(self.timeLimitOpenBinder.limit_time.text))
    match_info.timeLimitType = timelimit_type_trans[self.time_limit_end_type_comp:GetSelectIdx()]

    --roomsize
    if self.roomsizelimit_toggle:IsSelect() then
        local limitRoomSize = math.floor(tonumber(self.roomSizeOpenBinder.roomSizeInput.text))
        if limitRoomSize < 1 or limitRoomSize > 1000 then
            return
        end
        match_info.limitRoomSize = limitRoomSize
    else
        match_info.limitRoomSize = 0
    end

    local play_type_idx = self.play_types:GetSelectIdx()
    local more_setting
    --罚符数据
    local penalty_num = 3
    if match_info.playerCount == 3 then
        penalty_num = 2
    end
    print("play_type_idx ",play_type_idx,tab_more_setting_idx);
    if play_type_idx == tab_more_setting_idx then
        --更多
        more_setting = {}
        more_setting.initialPoints = tonumber(moreContentElemsBinder.initScoreInput.text) --init_score_trans[self.init_score_comp:GetSelectIdx()]
        more_setting.fristReqPoints = tonumber(moreContentElemsBinder.firstScoreInput.text) --first_score_trans[self.first_core_comp:GetSelectIdx()]        
        more_setting.isKnock = self.knock_toggle:IsSelect()
        more_setting.isNanXiRu = self.enter_toggle:IsSelect()
        local penalty_info = {}
        for idx = 1, penalty_num do
            local pcount = self:GetTingInputNumber(idx)
            if pcount < 0  or  pcount > ting_max_val[idx] then
                CommonHelper.ShowTips(i18NStr.FAPAI_NUM_LIMIT_TIP)
                self.moreContentElemsBinder.scrollView.verticalNormalizedPosition = 1
                return
            end
            if idx == 1  then

                if match_info.playerCount == 3 then
                    pcount = pcount * 2
                else
                    pcount = pcount * 3
                end                
            end
            penalty_info[idx] = {num = idx, pointsCount = pcount}
        end
        more_setting.penaltyInfo = penalty_info
        if self.order_points_toggle:IsSelect() then
            local orders = {}
            for  i = 1, match_info.playerCount  do
                local v =  self.moreContentElemsBinder.order_input_list[i]
                local num = 0 
                if v.text ~= "" then
                    num = tonumber(v.text)
                end
                table.insert(orders,num)
            end
            more_setting.orderPoints = orders

        else
            more_setting.orderPoints = nil
        end
        more_setting.isTopReward = self.top_reward_toggle:IsSelect()

        if more_setting.isTopReward then
            local renum = tonumber(moreContentElemsBinder.retPointsInput.text)
            local ininum =  tonumber(moreContentElemsBinder.initScoreInput.text)
            if ininum > renum then
                CommonHelper.ShowTips(i18NStr.THE_TOP_ERR_TIP)
                return 
            end
        end

        more_setting.isChiDuan = self.chi_duan_toggle:IsSelect()
        more_setting.isChiTi = self.chi_ti_toggle:IsSelect()
        more_setting.isJinChiTi = self.nochi_ti_toggle:IsSelect();
        more_setting.isYiFa = self.yi_fa_toggle:IsSelect()
        more_setting.numRedCard = chi_bao_trans[self.chi_bao_comp:GetSelectIdx()]
        more_setting.isLiDora = self.bao_pai_toggle:IsSelect()
        more_setting.isGangDora = self.gang_bao_toggle:IsSelect()
        more_setting.isGangLiDora = self.li_bao_toggle:IsSelect()
        more_setting.isGangOpen = self.gang_kai_toggle:IsSelect()
        more_setting.isFourGang = self.si_gang_toggle:IsSelect()
        more_setting.isFourWinds = self.si_feng_toggle:IsSelect()
        more_setting.isFourRiichi = self.si_lizhi_toggle:IsSelect()
        more_setting.isNineCards = self.jiu_zhong_toggle:IsSelect()
        more_setting.isThreeHe = self.san_hu_toggle:IsSelect()
        more_setting.isLastHeEnd = self.hu_end_comp:GetSelectIdx() == 2
        more_setting.isLastTingEnd = self.ting_end_comp:GetSelectIdx() == 2
        more_setting.isQieShang = self.qie_shang_toggle:IsSelect()
        more_setting.isCutOff = self.cut_off_toggle:IsSelect()
        more_setting.isAddUpYakuman = self.lei_ji_toggle:IsSelect()
        more_setting.isMultipleYakuman = self.duo_bei_toggle:IsSelect()
        more_setting.isGangPay = self.da_ming_bao_toggle:IsSelect()
        more_setting.isPayYakuman = self.yi_man_bao_toggle:IsSelect()
        more_setting.isRenHe = self.re_hu_toggle:IsSelect()
        more_setting.isQiangGang = self.qiang_gang_toggle:IsSelect()
        more_setting.isSameOrder = self.same_order_toggle:IsSelect()
        more_setting.isMinusRiichi = self.minus_riichi_toggle:IsSelect()
        more_setting.isLuck = self.luck_toggle:IsSelect()
        more_setting.isKaiLiZhi = self.kai_lizhi_toggle:IsSelect()
        more_setting.isShaoJi = self.shao_ji_toggle:IsSelect()
        more_setting.IsGeMu  = self.ge_mu_toggle:IsSelect()
        more_setting.isOfficial = false
        more_setting.minimumPoints = tonumber(moreContentElemsBinder.retPointsInput.text)--ret_points_trans[self.ret_points_comp:GetSelectIdx()]
        more_setting.type = 6
    else
        --固定的玩法
        more_setting = play_type_idx_trans[self.play_types:GetSelectIdx()]
    end

    if match_info.playerCount == 3 then
        match_info.threeZiMoType = calculate_score_trans[self.calculate_score_comp:GetSelectIdx()]
    end

    for k, v in pairs(more_setting) do
        match_info[k] = v
    end
    --不进行关闭
    -- self:Close()

    if self.ok_cb ~= nil then
        self.ok_cb(match_info)
    end
end

function M:OnClickTimeLimitSub()
    self:UpdateTimeLimit(-1)
end

function M:OnClickTimeLimitAdd()
    self:UpdateTimeLimit(1)
end

function M:OnClickTimeLimitAddTen()
    self:UpdateTimeLimit(10)
end

function M:UpdateTimeLimit(num, set_num)
    local timeLimitOpenBinder = self.timeLimitOpenBinder
    local cur_num
    if num ~= nil then
        if self.is_disable_editor then
            return
        end
        cur_num = math.floor(tonumber(timeLimitOpenBinder.limit_time.text))
        cur_num = cur_num + num
        if cur_num < 5 then
            cur_num = 5
        elseif cur_num > 100 then
            cur_num = 100
        end
        timeLimitOpenBinder.limit_time.text = cur_num
        
    else
        --默认值
        cur_num = set_num
        timeLimitOpenBinder.limit_time.text = cur_num
    end

    if cur_num <= 5 then
        --
        timeLimitOpenBinder.subBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_frame_add10_uan_9")
        timeLimitOpenBinder.subBtnImg.raycastTarget = false
    else
        timeLimitOpenBinder.subBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_btn_sel_9")
        timeLimitOpenBinder.subBtnImg.raycastTarget = true
    end

    if cur_num >= 100 then
        --
        timeLimitOpenBinder.addBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_frame_add10_uan_9")
        timeLimitOpenBinder.addBtnImg.raycastTarget = false
    else
        timeLimitOpenBinder.addBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_btn_sel_9")
        timeLimitOpenBinder.addBtnImg.raycastTarget = true
    end

    if (cur_num + 10) > 100 then
        --
        timeLimitOpenBinder.addTenBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_frame_add10_uan_9")
        timeLimitOpenBinder.addTenNumImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_text_10_una")
        timeLimitOpenBinder.addTenBtnImg.raycastTarget = false
    else
        timeLimitOpenBinder.addTenBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_frame_add10_9")
        timeLimitOpenBinder.addTenNumImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_text_10")
        timeLimitOpenBinder.addTenBtnImg.raycastTarget = true
    end

end

function M:GetTingInputNumber(idx)
    local inputs = {self.moreContentElemsBinder.oneTingInput,self.moreContentElemsBinder.twoTingInput,self.moreContentElemsBinder.thereTingInput}
    if inputs[idx] then

        local txt = inputs[idx].text
        if txt == "" then
            return 0
        end
        local num = tonumber(txt)
        return num
    end
end


--修改自建赛信息
function M:changeSelfCfg(ret_data)

    if ret_data and ( ret_data.code == ErrorCode.ErrSelfNameReuse or ret_data.code == ErrorCode.ErrBadWord)  then
        self.contentElemsBinder.nameTipTxt.gameObject:SetActive(true)
        self.contentElemsBinder.contentScroll.verticalNormalizedPosition = 1
        self.contentElemsBinder.nameTipTxt.text = i18NStr["error_code_"..ret_data.code]
        return 
    end

    if GameModules.CheckHttpCode(ret_data,true) then
        self:Close()
    end
end

--创建自建赛
function M:createSelfBuild(ret_data)

    if ret_data and (ret_data.code == ErrorCode.ErrSelfNameReuse or ret_data.code == ErrorCode.ErrBadWord)then
        self.contentElemsBinder.nameTipTxt.gameObject:SetActive(true)
        self.contentElemsBinder.contentScroll.verticalNormalizedPosition = 1
        self.contentElemsBinder.nameTipTxt.text = i18NStr["error_code_"..ret_data.code]
        return
    end

    if GameModules.CheckHttpCode(ret_data,true) then
        self:Close()
    end
end


function M:OnClickStartTime()
    UIHelper.HideView(UIViewDef.SelectDateTime)
    --local pos = self.contentElemsBinder.startTimePos.position
    ----local cur_date = csharp.DateTime.Now
    --local time_span = csharp.TimeSpan.New(365, 0, 0, 0)
    --多一s
    --local one_time_span = csharp.TimeSpan.New(0, 0, 0, 1)
    --local min_date = cur_date:Subtract(one_time_span)
    --local min_date = cur_date
    --local max_date = csharp.DateTime.Now:Add(time_span)
    local cur_date = os.date("*t",  os.time())
    if self.select_start_date ~= nil then
        cur_date = self.select_start_date
    end
    local min_date = {year = cur_date.year, month = cur_date.month}
    local max_date = {year = cur_date.year + 1, month = cur_date.month}
    
    local select_date = {year = cur_date.year, month = cur_date.month, day = cur_date.day, hour = cur_date.hour, min = cur_date.min}

    UIHelper.ShowView(UIViewDef.SelectDateTime, min_date, max_date, select_date, function(select_date)
        self.select_start_date = select_date
        self.startTimeElemsBinder.text.text = DateUtil.FormatDate(select_date)
        self:UpdateInputState(self.startTimeElemsBinder, true)
    end)
end

function M:OnClickEndTime()
    UIHelper.HideView(UIViewDef.SelectDateTime)
    --local pos =self.contentElemsBinder.endTimePos.position
    -- local cur_date = csharp.DateTime.Now
    -- local time_span = csharp.TimeSpan.New(365, 0, 0, 0)
    --local one_time_span = csharp.TimeSpan.New(0, 0, 0, 1)
    --todo:在结束的时间上增加
    --local min_date = cur_date:Subtract(one_time_span)
    -- local min_date = cur_date
    -- local max_date = csharp.DateTime.Now:Add(time_span)

    local add_one_month = true
    local cur_date = os.date("*t",  os.time())
    if self.select_end_date ~= nil then
        cur_date = self.select_end_date
        add_one_month = false
    end

    local min_data_df = os.date("*t",  os.time())
    if self.select_start_date ~= nil then
        min_data_df = self.select_start_date
    end


    local min_date = {year = min_data_df.year, month = min_data_df.month}
    local max_date = {year = cur_date.year + 1, month = cur_date.month}
    local select_date = {year = cur_date.year, month = cur_date.month, day = cur_date.day, hour = cur_date.hour, min = cur_date.min}
   
    if add_one_month then
        if select_date.month == 12 then
            select_date.year = select_date.year + 1
            select_date.month = 1
        else
            select_date.month = select_date.month + 1
        end
    end
    
    UIHelper.ShowView(UIViewDef.SelectDateTime, min_date, max_date, select_date, function(select_date)
        self.select_end_date = select_date
        self.endTimeElemsBinder.text.text = DateUtil.FormatDate(select_date)
        self:UpdateInputState(self.endTimeElemsBinder, true)
    end)
end

function M:OnClickRet()
    self:ChangeToContent(ContentSettingType.Common)
end

function M:OnClickMoreSetting()
    self:ChangeToContent(ContentSettingType.More)
end

function M:DisableEditor(is_disable)
    self.is_disable_editor = is_disable
    local contentElemsBinder = self.contentElemsBinder
    contentElemsBinder.nameInput.interactable = not is_disable

    contentElemsBinder.okBtn:SetActive(not is_disable)
    contentElemsBinder.desInput.interactable = not is_disable
    self.open_toggle:DisableEditor(is_disable)
    self.enter_rules:DisableEditor(is_disable)
    self.chat_open_toggle:DisableEditor(is_disable)
    contentElemsBinder.stageStartDropdown.interactable = not is_disable
    contentElemsBinder.stageEndDropdown.interactable = not is_disable

    contentElemsBinder.startTimeInput:GetComponent("UnityEngine.UI.Graphic").raycastTarget = not is_disable
    contentElemsBinder.endTimeInput:GetComponent("UnityEngine.UI.Graphic").raycastTarget = not is_disable
    self.player_num_comp:DisableEditor(is_disable)
    self.round_comp:DisableEditor(is_disable)
    self.cd_comp:DisableEditor(is_disable)
    self.tips_toggle:DisableEditor(is_disable)
    self.moqie_toggle:DisableEditor(is_disable)
    --更多玩法需要單獨事件監聽
    self.play_types:DisableEditor(is_disable, true)

    local moreContentElemsBinder = self.moreContentElemsBinder
    
    --self.tips_toggle:DisableEditor(is_disable)
    --self.init_score_comp:DisableEditor(is_disable)
    --self.ret_points_comp:DisableEditor(is_disable)
    --self.first_core_comp:DisableEditor(is_disable)
    moreContentElemsBinder.initScoreInput.interactable = not is_disable
    moreContentElemsBinder.retPointsInput.interactable = not is_disable
    moreContentElemsBinder.firstScoreInput.interactable = not is_disable
    self.knock_toggle:DisableEditor(is_disable)
    self.enter_toggle:DisableEditor(is_disable)


    -- self.one_ting_comp:DisableEditor(is_disable)
    -- self.two_ting_comp:DisableEditor(is_disable)
    -- self.three_ting_comp:DisableEditor(is_disable)
    moreContentElemsBinder.oneTingInput.interactable = not is_disable
    moreContentElemsBinder.twoTingInput.interactable = not is_disable
    moreContentElemsBinder.thereTingInput.interactable = not is_disable

    ---顺位马
    for k,v in pairs(moreContentElemsBinder.order_input_list or {}) do
        if v then
            v.interactable = not is_disable
        end
    end

    self.roomSizeOpenBinder.roomSizeInput.interactable = not is_disable

    self.top_reward_toggle:DisableEditor(is_disable)
    self.chi_duan_toggle:DisableEditor(is_disable)
    self.chi_ti_toggle:DisableEditor(is_disable)
    self.nochi_ti_toggle:DisableEditor(is_disable)
    self.yi_fa_toggle:DisableEditor(is_disable)
    self.bao_pai_toggle:DisableEditor(is_disable)
    self.li_bao_toggle:DisableEditor(is_disable)
    self.gang_bao_toggle:DisableEditor(is_disable)
    self.si_gang_toggle:DisableEditor(is_disable)
    self.si_feng_toggle:DisableEditor(is_disable)
    self.si_lizhi_toggle:DisableEditor(is_disable)
    self.jiu_zhong_toggle:DisableEditor(is_disable)
    self.san_hu_toggle:DisableEditor(is_disable)
    self.hu_end_comp:DisableEditor(is_disable)
    self.ting_end_comp:DisableEditor(is_disable)
    self.qie_shang_toggle:DisableEditor(is_disable)
    self.cut_off_toggle:DisableEditor(is_disable)
    self.lei_ji_toggle:DisableEditor(is_disable)
    self.duo_bei_toggle:DisableEditor(is_disable)
    self.da_ming_bao_toggle:DisableEditor(is_disable)
    self.yi_man_bao_toggle:DisableEditor(is_disable)
    self.re_hu_toggle:DisableEditor(is_disable)
    self.qiang_gang_toggle:DisableEditor(is_disable)
    self.same_order_toggle:DisableEditor(is_disable)
    self.minus_riichi_toggle:DisableEditor(is_disable)
    self.luck_toggle:DisableEditor(is_disable)
    self.kai_lizhi_toggle:DisableEditor(is_disable)
    self.shao_ji_toggle:DisableEditor(is_disable)
    self.order_points_toggle:DisableEditor(is_disable)
    self.ge_mu_toggle:DisableEditor(is_disable)

    self.calculate_score_comp:DisableEditor(is_disable)
    moreContentElemsBinder.okBtn:SetActive(not is_disable)

    self.join_type_comp:DisableEditor(is_disable)
    self.timelimit_toggle:DisableEditor(is_disable)
    self.time_limit_end_type_comp:DisableEditor(is_disable)
    self.chi_bao_comp:DisableEditor(is_disable)

    self.roomsizelimit_toggle:DisableEditor(is_disable)

    --补充
    self.gang_kai_toggle:DisableEditor(is_disable)
    self.match_rules:DisableEditor(is_disable)
end

function M:RefreshByMatchInfo(match_info)

    self.player_num_comp:SetSelect(trans_value_to_idx(player_count_trans, match_info.playerCount))
    self:OnUpdatePlayerCount(match_info.playerCount)
    local contentElemsBinder = self.contentElemsBinder
    contentElemsBinder.nameInput.text = match_info.name
    self.select_start_date = os.date("*t", match_info.startTime)
    self.select_end_date = os.date("*t", match_info.endTime)
    self.startTimeElemsBinder.text.text = DateUtil.FormatServerTime(match_info.startTime)
    --self.startTimeElemsBinder.placeholder.gameObject:SetActive(false)
    self:UpdateInputState(self.startTimeElemsBinder, true)
    self.endTimeElemsBinder.text.text = DateUtil.FormatServerTime(match_info.endTime)
    --self.endTimeElemsBinder.placeholder.gameObject:SetActive(false)
    self:UpdateInputState(self.endTimeElemsBinder, true)
    contentElemsBinder.desInput.text = match_info.briefIntroduction
    self.open_toggle:SetSelect(match_info.isPublic)
    self.enter_rules:SetSelect(trans_value_to_idx(enter_tab_idx_trans, match_info.enterRulesType))
    if match_info.lowStageRank == nil then
        match_info.lowStageRank = 0
    end
    if match_info.highStageRank == nil then
        match_info.highStageRank = 0
    end
    contentElemsBinder.stageStartDropdown.value = StageNumToIdx(match_info.lowStageRank)
    contentElemsBinder.stageEndDropdown.value =  StageNumToIdx(match_info.highStageRank)
    self.chat_open_toggle:SetSelect(match_info.isOpenFace)
    
    local play_type_idx = get_play_type_idx(match_info)
    if play_type_idx == nil then
        play_type_idx = tab_more_setting_idx
    end
    self.play_types:SetSelect(play_type_idx)
    
    --self.player_num_comp:SetSelect(trans_value_to_idx(player_count_trans, match_info.playerCount))
    self.round_comp:SetSelect(trans_value_to_idx(round_idx_trans, match_info.round))
    self.cd_comp:SetSelect(trans_value_to_idx(cd_time_trans, {operFixedTime = match_info.operFixedTime, operVarTime = match_info.operVarTime}))
    self.tips_toggle:SetSelect(match_info.isConvenientTips)
    if match_info.isHandFondle == nil then
        match_info.isHandFondle = true;
    end
    self.moqie_toggle:SetSelect(match_info.isHandFondle);
    local moreContentElemsBinder = self.moreContentElemsBinder
    --self.init_score_comp:SetSelect(trans_value_to_idx(init_score_trans, match_info.initialPoints))
    --self.ret_points_comp:SetSelect(trans_value_to_idx(ret_points_trans, match_info.minimumPoints))
    --self.first_core_comp:SetSelect(trans_value_to_idx(first_score_trans, match_info.fristReqPoints))
    --因为输入数值直接有关联，所以先禁止
    self.disable_input_tips = true
    moreContentElemsBinder.initScoreInput.text = match_info.initialPoints
    moreContentElemsBinder.retPointsInput.text = match_info.minimumPoints
    moreContentElemsBinder.firstScoreInput.text = match_info.fristReqPoints
    self.disable_input_tips = false
    self.knock_toggle:SetSelect(match_info.isKnock)
    self.enter_toggle:SetSelect(match_info.isNanXiRu)


    -- self.one_ting_comp:SetSelect(trans_value_to_idx(one_ting_trans, match_info.penaltyInfo[1].pointsCount))
    -- self.two_ting_comp:SetSelect(trans_value_to_idx(two_ting_trans, match_info.penaltyInfo[2].pointsCount))
    -- self.three_ting_comp:SetSelect(trans_value_to_idx(three_ting_trans, match_info.penaltyInfo[3].pointsCount))



    --- check

    if match_info.playerCount == 3 then
        moreContentElemsBinder.oneTingInput.text = tostring(math.floor(match_info.penaltyInfo[1].pointsCount / 2))
    else
        moreContentElemsBinder.oneTingInput.text = tostring(math.floor(match_info.penaltyInfo[1].pointsCount / 3))
    end


    moreContentElemsBinder.twoTingInput.text = tostring(match_info.penaltyInfo[2].pointsCount)
    if match_info.penaltyInfo[3] ~= nil then
        moreContentElemsBinder.thereTingInput.text = tostring(match_info.penaltyInfo[3].pointsCount)
    end


    if match_info.orderPoints == nil or #match_info.orderPoints <= 0 then
        self.order_points_toggle:SetSelect(false)
    else

        for k,v in pairs(moreContentElemsBinder.order_input_list or {}) do
            local val = match_info.orderPoints[k]
            if val then
                v.text = val
            else
                v.text = 0
            end
        end
    end
    
    self.top_reward_toggle:SetSelect(match_info.isTopReward)
    self.chi_duan_toggle:SetSelect(match_info.isChiDuan)
    self.chi_ti_toggle:SetSelect(match_info.isChiTi)
    if match_info.isJinChiTi == nil then
        match_info.isJinChiTi = false;
    end
    self.nochi_ti_toggle:SetSelect(match_info.isJinChiTi)
    self.yi_fa_toggle:SetSelect(match_info.isYiFa)
    self.chi_bao_comp:SetSelect(trans_value_to_idx(chi_bao_trans, match_info.numRedCard))
    self.bao_pai_toggle:SetSelect(match_info.isLiDora)
    self.li_bao_toggle:SetSelect(match_info.isGangLiDora)
    self.gang_bao_toggle:SetSelect(match_info.isGangDora)
    self.gang_kai_toggle:SetSelect(match_info.isGangOpen)
    self.si_gang_toggle:SetSelect(match_info.isFourGang)
    self.si_feng_toggle:SetSelect(match_info.isFourWinds)
    self.si_lizhi_toggle:SetSelect(match_info.isFourRiichi)
    self.jiu_zhong_toggle:SetSelect(match_info.isNineCards)
    self.san_hu_toggle:SetSelect(match_info.isThreeHe)
    local hu_end_idx = 1
    if match_info.isLastHeEnd then
        hu_end_idx = 2
    end
    self.hu_end_comp:SetSelect(hu_end_idx)
    local ting_end_idx = 1
    if match_info.isLastTingEnd then
        ting_end_idx = 2
    end
    self.ting_end_comp:SetSelect(ting_end_idx)
    self.qie_shang_toggle:SetSelect(match_info.isQieShang)
    self.cut_off_toggle:SetSelect(match_info.isCutOff)
    self.lei_ji_toggle:SetSelect(match_info.isAddUpYakuman)
    self.duo_bei_toggle:SetSelect(match_info.isMultipleYakuman)
    self.da_ming_bao_toggle:SetSelect(match_info.isGangPay)
    self.yi_man_bao_toggle:SetSelect(match_info.isPayYakuman)
    self.re_hu_toggle:SetSelect(match_info.isRenHe)
    self.qiang_gang_toggle:SetSelect(match_info.isQiangGang)
    self.same_order_toggle:SetSelect(match_info.isSameOrder)
    self.minus_riichi_toggle:SetSelect(match_info.isMinusRiichi)
    self.luck_toggle:SetSelect(match_info.isLuck)
    self.kai_lizhi_toggle:SetSelect(match_info.isKaiLiZhi)
    self.shao_ji_toggle:SetSelect(match_info.isShaoJi)
    self.ge_mu_toggle:SetSelect(match_info.IsGeMu)
    
    match_info.threeZiMoType = match_info.threeZiMoType or 0
    self.calculate_score_comp:SetSelect(trans_value_to_idx(calculate_score_trans, match_info.threeZiMoType))

    --
    match_info.fightType = match_info.fightType or 0
    self.join_type_comp:SetSelect(trans_value_to_idx(join_type_trans, match_info.fightType))

    match_info.timeLimitType = match_info.timeLimitType or 1
    if match_info.timeLimitType == 0 then
        match_info.timeLimitType = 1
    end
    self.time_limit_end_type_comp:SetSelect(trans_value_to_idx(timelimit_type_trans, match_info.timeLimitType))
    self.timelimit_toggle:SetSelect(match_info.isTimeLimit)
    self:OnSelectTimeLimit(match_info.isTimeLimit)
    if match_info.limitTime == nil or match_info.limitTime == 0 then
        match_info.limitTime = 60
    end
    self:UpdateTimeLimit(nil, match_info.limitTime)

    self.match_rules:SetSelect(trans_value_to_idx(match_rule_idx_trans, match_info.matchRulesType))
    self:OnOrderPointsSelect()
    local is_invalid_roomsize = match_info.limitRoomSize == nil or match_info.limitRoomSize == 0
    self.roomsizelimit_toggle:SetSelect(not is_invalid_roomsize)
    if not is_invalid_roomsize then
        self.roomSizeOpenBinder.roomSizeInput.text = match_info.limitRoomSize
        self:OnSelectRoomSizeLimit(true)
    end

      --is top select 
    if not self.top_reward_toggle:IsSelect() and not self.is_disable_editor  then
        local ret_socre = tonumber(moreContentElemsBinder.retPointsInput.text)
        local init_score = tonumber(moreContentElemsBinder.initScoreInput.text)
        if init_score > ret_socre then
            self.top_reward_toggle:DisableEditor(true)
            moreContentElemsBinder.top_error_tip.text =  i18NStr.THE_TOP_ERR_TIP
            moreContentElemsBinder.top_result.text = ""
        end
    end  

end

--[[
    三麻、四麻切换时候 默认值有变化
]]
function M:UpdateDefault(match_info)
    self.disable_input_tips = true
    local player_count = player_count_trans[self.player_num_comp:GetSelectIdx()]
    if player_count == 3 then
        --三人玩法 会去掉一些选项
        local play_type_idx = self.play_types:GetSelectIdx()
        if play_type_idx ~= tab_more_setting_idx and play_type_idx ~= 4 then
            --改成默认选择1
            self.play_types:SetSelect(4)
        end

        if not self.is_disable_editor then
            if match_info == nil then
                self.si_feng_toggle:SetSelect(false)
                self.si_lizhi_toggle:SetSelect(false)
            end
        end
        if self.match_info == nil then
            --非修改, 创建
            self.moreContentElemsBinder.initScoreInput.text = 35000
            self.moreContentElemsBinder.retPointsInput.text = 40000
            self.moreContentElemsBinder.firstScoreInput.text = 40000
        
            for k,v in pairs(self.moreContentElemsBinder.order_input_list) do
                v.text = order_points_trans[k]
            end 
        end
    else
        if not self.is_disable_editor then
            if match_info == nil then
                self.si_feng_toggle:SetSelect(true)
                self.si_lizhi_toggle:SetSelect(true)
            end
        end
        if self.match_info == nil then
            --非修改, 创建
            self.moreContentElemsBinder.initScoreInput.text = 25000
            self.moreContentElemsBinder.retPointsInput.text = 30000
            self.moreContentElemsBinder.firstScoreInput.text = 30000
            for k,v in pairs(self.moreContentElemsBinder.order_input_list) do
                v.text = order_points_trans[k]
            end 
        end
    end

    self.disable_input_tips = false
end

function M:OnUpdatePlayerCount(player_count)
    local contentElemsBinder = self.contentElemsBinder
    local moreContentElemsBinder = self.moreContentElemsBinder
    if player_count == EnumDefine.PlayerCount.Four then
        chi_bao_trans = chi_bao_trans_4
        init_score_trans = init_score_trans_4
        ret_points_trans = ret_points_trans_4
        first_score_trans = first_score_trans_4
        more_tianfeng_setting = more_tianfeng_setting_4
        
        for _, go in ipairs(moreContentElemsBinder.four_show_objs) do
            go:SetActive(true)
        end
        for _, go in ipairs(moreContentElemsBinder.three_show_objs) do
            go:SetActive(false)
        end

        for i = 1, 5 do
            self.play_types.toggle_list[i]:SetActive(i ~= 5)
        end
        moreContentElemsBinder.order_input_list[4].transform.parent.gameObject:SetActive(true)
        moreContentElemsBinder.order_input_list[4].text = more_tianfeng_setting.orderPoints[4] or 0

    else
        chi_bao_trans = chi_bao_trans_3
        init_score_trans = init_score_trans_3
        ret_points_trans = ret_points_trans_3
        first_score_trans = first_score_trans_3
        more_tianfeng_setting = more_tianfeng_setting_3
        for _, go in ipairs(moreContentElemsBinder.four_show_objs) do
            go:SetActive(false)
        end
        for _, go in ipairs(moreContentElemsBinder.three_show_objs) do
            go:SetActive(true)
        end
       
        --只显示人气规则1
        for i = 1, 5 do
            self.play_types.toggle_list[i]:SetActive(i == 4)
        end
        moreContentElemsBinder.order_input_list[4].transform.parent.gameObject:SetActive(false)
    end
    play_type_idx_trans[4] = more_tianfeng_setting

    --self.init_score_comp:UpdateName(init_score_trans, true)
    --self.ret_points_comp:UpdateName(ret_points_trans, true)
    --self.first_core_comp:UpdateName(first_score_trans, true)
    self:UpdateChiBaoName()
end

function M:UpdateChiBaoName()
if self.player_num_comp:GetSelectIdx() == 1 then
        self.chi_bao_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_BAO_NUM_1, i18NStr.TOURNAMENT_CREATE_BAO_NUM_2, i18NStr.TOURNAMENT_CREATE_BAO_NUM_3}, true)
        self.si_feng_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_SIFENG, i18NStr.TOURNAMENT_CREATE_SIFENG})
        self.si_lizhi_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_SILIZHI, i18NStr.TOURNAMENT_CREATE_SILIZHI})
        self.moreContentElemsBinder.sanHuToggle:SetActive(true)
    else
        self.chi_bao_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_BAO_NUM_1, i18NStr.TOURNAMENT_CREATE_BAO_NUM_4}, true)
        self.si_feng_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_SANFENG, i18NStr.TOURNAMENT_CREATE_SANFENG})
        self.si_lizhi_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_SANLIZHI, i18NStr.TOURNAMENT_CREATE_SANLIZHI})
        self.moreContentElemsBinder.sanHuToggle:SetActive(false)
    end
    self.chi_bao_comp:SetSelect(2)

end

function M:UpdateInputState(inputBinder, has_content)
    if has_content then
        inputBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_btn_sel_9")
        inputBinder.placeholder.gameObject:SetActive(false)
    else
        inputBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_btn_nor_9")
        inputBinder.placeholder.gameObject:SetActive(true)
        inputBinder.text.text = ""
    end   
end

function M:UpdateTopResult()
    local moreContentElemsBinder = self.moreContentElemsBinder
    if self.top_reward_toggle:IsSelect() then
        local player_count = player_count_trans[self.player_num_comp:GetSelectIdx()]
        --(返点-起点)x人数，千位逗号分隔
        local ret_socre = tonumber(moreContentElemsBinder.retPointsInput.text)
        local init_score = tonumber(moreContentElemsBinder.initScoreInput.text)
        local result = (ret_socre - init_score) * player_count / 1000
        local res_val = self:NumRound(result)
        moreContentElemsBinder.top_result.text = string.format("%s%s", i18NStr.TOURNAMET_TOP_RESULT, res_val)
    else
        moreContentElemsBinder.top_result.text = ""
    end
end

function M:NumRound(num)
    local strNum = tostring(num)
    local dotIndex = string.find(strNum, "%.")
    if dotIndex then
        return tonumber(string.sub(strNum, 1, dotIndex + 2))
    else
        return num
    end
end
  

function M:OnOrderPointsSelect()
    local is_select = self.order_points_toggle:IsSelect()
    local inputNode = self.moreContentElemsBinder.inputNode
    inputNode:SetActive(is_select)
    local height = 80
    if is_select then
        height = 310
    end
    inputNode.transform.parent.sizeDelta = Vector2.New(100, height)
    inputNode.transform.parent.gameObject:SetActive(false)
    inputNode.transform.parent.gameObject:SetActive(true)
end


function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
   LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local contentElemsBinder = self.contentElemsBinder
    local moreContentElemsBinder = self.moreContentElemsBinder
    LocalizationUtil.UpdateUILanguage(moreContentElemsBinder)
    uiElemsBinder.title_txt.text = i18NStr.TOURNAMENT_CREATE_TITLE

    local toggle_open_close_names = {i18NStr.TOURNAMENT_CREATE_OPEN, i18NStr.TOURNAMENT_CREATE_CLOSE}
    if self.is_modify then
        contentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
    else
        contentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
    end
    for _, txt in ipairs(contentElemsBinder.prefab_names) do
        txt.text = i18NStr["TOURNAMENT_CREATE_PREFAB_NAME" .. _]
    end

    -- for _, txt in ipairs(moreContentElemsBinder.prefab_names) do
    --     if txt ~= nil then
    --         txt.text = i18NStr["TOURNAMENT_CREATE_PREFAB_MORE_NAME_" .. (_ + 4)]
    --     end
    -- end
    contentElemsBinder.detial_name.text = i18NStr.TOURNAMENT_CREATE_DETIAL_SETTING

    self.open_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_PUBLIC, i18NStr.TOURNAMENT_CREATE_PRIVATE})
    self.chat_open_toggle:UpdateName(toggle_open_close_names)
    self.enter_rules:UpdateName({i18NStr.TOURNAMENT_CREATE_ENTER_RULE_1, i18NStr.TOURNAMENT_CREATE_ENTER_RULE_2, i18NStr.TOURNAMENT_CREATE_ENTER_RULE_3})
    self.join_type_comp:UpdateName({i18NStr.TOURNAMENT_JOIN_TYPE_1, i18NStr.TOURNAMENT_JOIN_TYPE_2})
    self.match_rules:UpdateName({i18NStr.TOURNAMENT_CREATE_MATCH_RULE_1, i18NStr.TOURNAMENT_CREATE_MATCH_RULE_2, i18NStr.TOURNAMENT_CREATE_MATCH_RULE_3})
    self.play_types:UpdateName({i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_1, i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_2, i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_3, i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_4, i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_5, i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6})
    contentElemsBinder.nameInput.placeholder.text = i18NStr.TOURNAMENT_CREATE_NAME_PLACEHOLDER
    contentElemsBinder.desInput.placeholder.text = i18NStr.TOURNAMENT_CREATE_DES_PLACEHOLDER
    self.startTimeElemsBinder.placeholder.text = i18NStr.TOURNAMENT_CREATE_START_TIME_PLACEHOLDER
    self.endTimeElemsBinder.placeholder.text = i18NStr.TOURNAMENT_CREATE_END_TIME_PLACEHOLDER
    
    local start_stage_options = contentElemsBinder.stageStartDropdown.options
    local end_stage_options = contentElemsBinder.stageEndDropdown.options
    start_stage_options:Clear()
    end_stage_options:Clear()
    for i = 1, 12 do
        local option_data = UnityEngine.UI.Dropdown.OptionData.New()
        if i == stage_unlimit_idx then
            option_data.text = i18NStr.TOURNAMENT_CREATE_STAGE_NONE
        else
            option_data.text = i18NStr["STAGE_NAME_" .. (i + 9)]
        end

        start_stage_options:Add(option_data)
        end_stage_options:Add(option_data)
    end

    --more
    for _, txt in ipairs(moreContentElemsBinder.ting_names) do
        txt.text = i18NStr["TOURNAMENT_CREATE_MORE_TING_" .. _]
    end
    self.bao_pai_toggle.elemsBinder.name_txt.text = i18NStr.TOURNAMENT_CREATE_LI_BAO
    self.gang_bao_toggle.elemsBinder.name_txt.text = i18NStr.TOURNAMENT_CREATE_GANG_BAO
    self.li_bao_toggle.elemsBinder.name_txt.text = i18NStr.TOURNAMENT_CREATE_GANG_LI_BAO
    self.gang_kai_toggle.elemsBinder.name_txt.text = i18NStr.TOURNAMENT_CREATE_GANG_KAI
    if self.is_modify then
        moreContentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
    else
        moreContentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
    end
    self.player_num_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4, i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3, i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2})
    self.round_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_ROUND_1, i18NStr.TOURNAMENT_CREATE_ROUND_2, i18NStr.TOURNAMENT_CREATE_ROUND_3})
    self.cd_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_CD_1, i18NStr.TOURNAMENT_CREATE_CD_2, i18NStr.TOURNAMENT_CREATE_CD_3, i18NStr.TOURNAMENT_CREATE_CD_4})
    self.tips_toggle:UpdateName(toggle_open_close_names)
    self.moqie_toggle:UpdateName(toggle_open_close_names);
    --self.init_score_comp:UpdateName({})
    self.knock_toggle:UpdateName(toggle_open_close_names)
    self.enter_toggle:UpdateName(toggle_open_close_names)
    self.top_reward_toggle:UpdateName(toggle_open_close_names)
    self.chi_duan_toggle:UpdateName(toggle_open_close_names)
    self.chi_ti_toggle:UpdateName(toggle_open_close_names)
    self.nochi_ti_toggle:UpdateName(toggle_open_close_names)
    self.yi_fa_toggle:UpdateName(toggle_open_close_names)

    self:UpdateChiBaoName()
    self.si_gang_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_SIGANG, i18NStr.TOURNAMENT_CREATE_SIGANG})
   
    self.jiu_zhong_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_JIUZHONGPAI, i18NStr.TOURNAMENT_CREATE_JIUZHONGPAI})
    self.san_hu_toggle:UpdateName({i18NStr.TOURNAMENT_CREATE_SANJIAHE, i18NStr.TOURNAMENT_CREATE_SANJIAHE})
    self.hu_end_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_ENDGAME_1, i18NStr.TOURNAMENT_CREATE_ENDGAME_2})
    self.ting_end_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_TING_ENDGAME_1, i18NStr.TOURNAMENT_CREATE_TING_ENDGAME_2})


    self.qie_shang_toggle:UpdateName(toggle_open_close_names)
    self.cut_off_toggle:UpdateName(toggle_open_close_names)
    self.lei_ji_toggle:UpdateName(toggle_open_close_names)
    self.duo_bei_toggle:UpdateName(toggle_open_close_names)
    self.da_ming_bao_toggle:UpdateName(toggle_open_close_names)
    self.yi_man_bao_toggle:UpdateName(toggle_open_close_names)
    self.re_hu_toggle:UpdateName(toggle_open_close_names)
    self.qiang_gang_toggle:UpdateName(toggle_open_close_names)
    self.same_order_toggle:UpdateName(toggle_open_close_names)
    self.minus_riichi_toggle:UpdateName(toggle_open_close_names)
    self.luck_toggle:UpdateName(toggle_open_close_names)
    self.kai_lizhi_toggle:UpdateName(toggle_open_close_names)
    self.shao_ji_toggle:UpdateName(toggle_open_close_names)
    self.order_points_toggle:UpdateName(toggle_open_close_names)
    self.ge_mu_toggle:UpdateName(toggle_open_close_names)

    self.north_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_NORTH_1})
    self.calculate_score_comp:UpdateName({i18NStr.TOURNAMENT_CREATE_CAL_SCORE_1, i18NStr.TOURNAMENT_CREATE_CAL_SCORE_2})

    local tmpElemsBinder = CommonHelper.GetUIElemBinder(contentElemsBinder.match_type_tabs[1])
    tmpElemsBinder.name_txt.text = i18NStr.TOURNAMENT_CREATE_TYPE_1

    LocalizationUtil.UpdateUILanguage(self.timeLimitOpenBinder)
    self.time_limit_end_type_comp:UpdateName({i18NStr.TOURNAMENT_TIME_LIMIT_END_TYPE_1, i18NStr.TOURNAMENT_TIME_LIMIT_END_TYPE_2})
    self.timelimit_toggle:UpdateName(toggle_open_close_names)
    for _, binder in ipairs(self.line_binders) do
        LocalizationUtil.UpdateUILanguage(binder)
    end
    self.roomsizelimit_toggle:UpdateName(toggle_open_close_names)
    local roomSizeOpenBinder = self.roomSizeOpenBinder
    roomSizeOpenBinder.error_tips.text = i18NStr.TOURNAMENT_CREATE_ROOMSIZE_TIPS
    roomSizeOpenBinder.tips.text = i18NStr.TOURNAMENT_CREATE_ROOMSIZE_TIPS
    contentElemsBinder.room_size_limit_name.text = i18NStr.TOURNAMENT_CREATE_ROOMZIE_NAME

    ---顺位马
    for k,v in pairs(moreContentElemsBinder.order_name_list) do
        if v then
            v.text = i18NStr["ORDER_POS_"..k]
        end
    end
end

return M
