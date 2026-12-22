local PageBase = require "UIView/Tournament/PageBase"
local SetItem = require "UIView/Tournament/SetItem"
local M = class(PageBase)

-- 罚符信息
local default_penaltyInfo = {[1] = {num = 1, pointsCount = 1000 * 3}, [2] = {num = 2, pointsCount = 1500}, [3] = {num = 3, pointsCount = 1000}}
local default_penaltyInfo_3 = {[1] = {num = 1, pointsCount = 1000 * 2}, [2] = {num = 2, pointsCount = 1000}}

local ting_max_val = {
    [1] = 10000,
    [2] = 10000,
    [3] = 10000
}

--- 无赤4人设置
local more_wrc_setting = {

    initialPoints     = 30000,               -- 初始点数
    fristReqPoints    = 30000,               -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu         = false,                -- 是否能南入或者西入
    isKnock           = false,                -- 是否击飞
    penaltyInfo       = default_penaltyInfo, -- 罚符信息
    orderPoints       = {15, 5, -5, -15},    -- 顺位马
    isTopReward       = false,               -- 是否有头名赏
    isYiFa            = true,                -- 是否有一发规则
    numRedCard        = 0,                   -- 赤宝牌数量
    isGangLiDora      = true,                -- 是否有杠里宝
    isGangDora        = true,                -- 是否有杠宝
    isLiDora          = true,                -- 是否允许翻里宝
    isGangOpen        = true,                -- 是否有杠完即开规则
    isNineCards       = false,               -- 九种九牌流局是否开启
    isFourWinds       = false,               -- 四风连打流局是否开启
    isFourGang        = false,               -- 四杠散了流局是否开启
    isFourRiichi      = false,               -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe         = false,               -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd       = false,               -- 是否和牌终局
    isLastTingEnd     = false,               -- 是否听牌终局
    isQieShang        = true,                -- 是否有切上满贯玩法
    isCutOff          = true,                -- 是否允许头跳
    isAddUpYakuman    = false,               -- 是否累计役满
    isMultipleYakuman = true,                -- 是否计算多倍役满
    isGangPay         = false,               -- 是否有大明杠包牌规则
    isPayYakuman      = true,                -- 是否有役满包牌规则
    isQiangGang       = false,                -- 国士是否允许抢杠
    --isRenHe           = true,                -- 是否能人和
    isOfficial        = false,               -- 是否官方赛事
    type              = 1,                   -- 赛事类型
    minimumPoints     = 30000,               -- 返点
    isChiDuan         = true,
    isChiTi           = false,
    isJinChiTi        = false,
    ChangBang         = 300,
    isMinusRiichi     = true,
    IsAutoLi          = true,
    isSameOrder       = true,
    IsOpenGuFang      = false,               -- 是否开启古役
    IsNotLuJvManGuan  = true,--是否不能流局满贯
    EndGongTuoType    = 0,
    IsTailLiZhi       = false,  
    lianFeng          = 4,
    IsNotKeepDealer   = false,
}

--无一发里宝设置
local more_a_setting = {
    initialPoints     = 30000,               -- 初始点数
    fristReqPoints    = 30000,               -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu         = false,                -- 是否能南入或者西入
    isKnock           = false,                -- 是否击飞
    penaltyInfo       = default_penaltyInfo, -- 罚符信息
    orderPoints       = {8, 4, -4, -8},      -- 顺位马
    isTopReward       = false,               -- 是否有头名赏
    isYiFa            = false,               -- 是否有一发规则
    numRedCard        = 0,                   -- 赤宝牌数量
    isGangLiDora      = false,               -- 是否有杠里宝
    isGangDora        = false,               -- 是否有杠宝
    isLiDora          = false,               -- 是否允许翻里宝
    isGangOpen        = false,                -- 是否有杠完即开规则
    isNineCards       = false,                -- 九种九牌流局是否开启
    isFourWinds       = false,                -- 四风连打流局是否开启
    isFourGang        = false,                -- 四杠散了流局是否开启
    isFourRiichi      = false,                -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe         = false,               -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd       = false,               -- 是否和牌终局
    isLastTingEnd     = false,               -- 是否听牌终局
    isQieShang        = false,               -- 是否有切上满贯玩法
    isCutOff          = true,                -- 是否允许头跳
    isAddUpYakuman    = false,               -- 是否累计役满
    isMultipleYakuman = true,                -- 是否计算多倍役满
    isGangPay         = false,                -- 是否有大明杠包牌规则
    isPayYakuman      = true,                -- 是否有役满包牌规则
    isQiangGang       = false,                -- 国士是否允许抢杠
    --isRenHe           = true,                -- 是否能人和
    isOfficial        = false,               -- 是否官方赛事
    type              = 2,                   -- 赛事类型
    minimumPoints     = 30000,               -- 返点
    isChiDuan         = true,
    isChiTi           = false,
    isJinChiTi        = false,
    ChangBang         = 300,
    isMinusRiichi     = true,
    isSameOrder       = true,
    IsAutoLi          = true,
    IsOpenGuFang      = false,               -- 是否开启古役
    IsNotLuJvManGuan  = true,--是否不能流局满贯
    EndGongTuoType    = 0,
    IsTailLiZhi       = false,  
    lianFeng          = 4,
    IsNotKeepDealer   = false,
}


--M联赛规则
local more_league_setting = {

    initialPoints     = 25000,               -- 初始点数
    fristReqPoints    = 25000,               -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu         = false,               -- 是否能南入或者西入
    isKnock           = false,               -- 是否击飞
    penaltyInfo       = default_penaltyInfo, -- 罚符信息
    orderPoints       = {30, 10, -10, -30},  -- 顺位马
    isTopReward       = true,                -- 是否有头名赏
    isYiFa            = true,                -- 是否有一发规则
    numRedCard        = 3,                   -- 赤宝牌数量
    isGangLiDora      = true,                -- 是否有杠里宝
    isGangDora        = true,                -- 是否有杠宝
    isLiDora          = true,                -- 是否允许翻里宝
    isGangOpen        = true,                -- 是否有杠完即开规则
    isNineCards       = false,               -- 九种九牌流局是否开启
    isFourWinds       = false,               -- 四风连打流局是否开启
    isFourGang        = false,               -- 四杠散了流局是否开启
    isFourRiichi      = false,               -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe         = false,               -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd       = false,               -- 是否和牌终局
    isLastTingEnd     = false,               -- 是否听牌终局
    isQieShang        = true,                -- 是否有切上满贯玩法
    isCutOff          = true,                -- 是否允许头跳
    isAddUpYakuman    = false,               -- 是否累计役满
    isMultipleYakuman = false,                -- 是否计算多倍役满
    isGangPay         = false,               -- 是否有大明杠包牌规则
    isPayYakuman      = true,                -- 是否有役满包牌规则
    isQiangGang       = false,               -- 国士是否允许抢杠
    --isRenHe           = false,               -- 是否能人和
    isOfficial        = false,               -- 是否官方赛事
    type              = 3,                   -- 赛事类型
    minimumPoints     = 30000,               -- 返点
    isChiDuan         = true,
    isChiTi           = false,
    isJinChiTi        = false,
    isTailContinue    = true,
    isMinusRiichi     = true,
    isSameOrder       = true,
    ChangBang         = 300,
    IsAutoLi          = true,
    IsOpenGuFang      = false,               -- 是否开启古役
    IsNotLuJvManGuan  = true,--是否不能流局满贯
    EndGongTuoType    = 0,
    IsTailLiZhi       = true,  
    lianFeng          = 2,
    IsNotKeepDealer   = false,
}

-- 段位战设置  4人
local more_tianfeng_setting_4 = {

    initialPoints     = 25000,               -- 初始点数
    fristReqPoints    = 30000,               -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu         = true,                -- 是否能南入或者西入
    isKnock           = true,                -- 是否击飞
    penaltyInfo       = default_penaltyInfo, -- 罚符信息
    orderPoints       = {30, 10, -10, -30},  -- 顺位马
    isTopReward       = true,                -- 是否有头名赏
    isYiFa            = true,                -- 是否有一发规则
    numRedCard        = 3,                   -- 赤宝牌数量
    isGangLiDora      = true,                -- 是否有杠里宝
    isGangDora        = true,                -- 是否有杠宝
    isLiDora          = true,                -- 是否允许翻里宝
    isGangOpen        = true,                -- 是否有杠完即开规则
    isNineCards       = true,                -- 九种九牌流局是否开启
    isFourWinds       = true,                -- 四风连打流局是否开启
    isFourGang        = true,                -- 四杠散了流局是否开启
    isFourRiichi      = true,                -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe         = true,                -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd       = true,                -- 是否和牌终局
    isLastTingEnd     = true,                -- 是否听牌终局
    isQieShang        = false,               -- 是否有切上满贯玩法
    isCutOff          = false,               -- 是否允许头跳
    isAddUpYakuman    = true,                -- 是否累计役满
    isMultipleYakuman = true,                -- 是否计算多倍役满
    isGangPay         = true,                -- 是否有大明杠包牌规则
    isPayYakuman      = true,                -- 是否有役满包牌规则
    isQiangGang       = true,                -- 国士是否允许抢杠
    --isRenHe           = false,               -- 是否能人和
    isOfficial        = false,               -- 是否官方赛事
    type              = 4,                   -- 赛事类型
    minimumPoints     = 30000,               -- 返点
    isChiDuan         = true,
    isChiTi           = false,
    isJinChiTi        = false,
    ChangBang         = 300,
    isMinusRiichi     = false,
    IsAutoLi          = true,
    IsOpenGuFang      = false,               -- 是否开启古役
    IsNotLuJvManGuan  = false,--是否不能流局满贯
    EndGongTuoType    = 0,
    IsTailLiZhi       = false,  
    lianFeng          = 4,
    IsNotKeepDealer   = false
}

-- 段位战设置  3人设置
local more_tianfeng_setting_3 = {
    initialPoints     = 35000,                 -- 初始点数
    fristReqPoints    = 40000,                 -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    isNanXiRu         = true,                  -- 是否能南入或者西入
    isKnock           = true,                  -- 是否击飞
    penaltyInfo       = default_penaltyInfo_3, -- 罚符信息
    orderPoints       = {20, 0, -20},          -- 顺位马
    isTopReward       = true,                  -- 是否有头名赏
    isYiFa            = true,                  -- 是否有一发规则
    numRedCard        = 2,                     -- 赤宝牌数量
    isGangLiDora      = true,                  -- 是否有杠里宝
    isGangDora        = true,                  -- 是否有杠宝
    isLiDora          = true,                  -- 是否允许翻里宝
    isGangOpen        = true,                  -- 是否有杠完即开规则
    isNineCards       = true,                  -- 九种九牌流局是否开启
    isFourWinds       = false,                 -- 四风连打流局是否开启
    isFourGang        = true,                  -- 四杠散了流局是否开启
    isFourRiichi      = false,                 -- 四家立直流局（对应三人玩法，为三家立直）是否开启
    isThreeHe         = false,                 -- 三家和了流局（对应三人玩法，一炮双响）是否开启
    isLastHeEnd       = true,                  -- 是否和牌终局
    isLastTingEnd     = true,                  -- 是否听牌终局
    isQieShang        = false,                 -- 是否有切上满贯玩法
    isCutOff          = false,                 -- 是否允许头跳
    isAddUpYakuman    = true,                  -- 是否累计役满
    isMultipleYakuman = true,                  -- 是否计算多倍役满
    isGangPay         = false,                 -- 是否有大明杠包牌规则
    isPayYakuman      = true,                  -- 是否有役满包牌规则
    isQiangGang       = true,                  -- 国士是否允许抢杠
    --isRenHe           = false,                 -- 是否能人和
    isOfficial        = false,                 -- 是否官方赛事
    type              = 4,                     -- 赛事类型
    minimumPoints     = 40000,                 -- 返点
    isChiDuan         = true,
    isChiTi           = false,
    isJinChiTi        = false,
    IsGeMu            = false,                 --割目
    threeZiMoType     = 0,                     --计算规则（0：自摸损 1：折半）
    ChangBang         = 200,
    isMinusRiichi     = false,
    IsAutoLi          = true,
    IsOpenGuFang      = false,               -- 是否开启古役
    IsNotLuJvManGuan  = false,--是否不能流局满贯
    EndGongTuoType    = 0,
    IsTailLiZhi       = false, 
    lianFeng          = 4,
    IsNotKeepDealer   = false
}

function M:Init()
    --玩法
    self.play_set                = nil
    self.start_point_set         = nil
    self.back_point_set          = nil
    self.fa_fu_set               = nil
    self.cal_set                 = nil
    self.house_set               = nil
    self.shang_set               = nil
    self.xirunaru_set            = nil
    self.one_point_set           = nil
    self.beng_change_set         = nil
    self.yifa_set                = nil
    self.chi_bao_set             = nil
    self.li_bao_set              = nil
    self.has_libao_set           = nil
    self.has_gang_libao_set      = nil
    self.has_gang_bao_set        = nil
    self.gang_after_open_bao_set = nil

    self.liuju_set             = nil
    self.si_gang_sanle_set     = nil
    self.si_feng_lianda_set    = nil
    self.sang_jia_hele_set     = nil
    self.si_jia_lizhi_set      = nil
    self.sang_jia_hele_set     = nil
    self.jiu_zhong_jiu_pai_set = nil
    
    self.jifei_set                     = nil
    self.fu_fen_lizhi_set              = nil
    self.end_rule_set                  = nil
    self.ting_rule_set                 = nil
    self.tou_tiao_set                  = nil
    self.tongfen_gongxiang_shunwei_set = nil
    self.shi_ti_set                    = nil
    self.jing_shi_ti_set               = nil
    self.qie_shang_man_guan_set        = nil
    self.lei_ji_yiman_set              = nil
    self.duo_bei_yiman_set             = nil
    --self.renhe_set                   = nil
    self.guoshi_qiang_angang_set       = nil
    self.daminggang_bao_set            = nil
    self.yiman_bao_set                 = nil
    self.fan_fu_set                    = nil
    self.zhuyi_set                     = nil
    self.kai_lizhi_set                 = nil
    self.shao_ji_set                   = nil
    self.ge_mu_set                     = nil
    self.li_pai_set                    = nil
    self.pull_north_set                = nil
    self.shiduan_set                   = nil
    self.gu_yi_set                     = nil
    self.lian_zhuang_set2              = nil
    self.qiyi_zimo_shun_set            = nil
    self.for_custody_set               = nil
    self.end_lizhi_set                 = nil
    --连风雀头
    self.lian_feng_que_tou_set         = nil
    --连庄4
    self.lian_zhuang_set4              = nil
    --流局满贯
    self.liu_ju_man_guan_set           = nil
    --底分
    self.di_point_set                  = nil
    --台 
    self.tai_point_set                 = nil

    --model
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
end

function M:RefreshDisplayByPlayerCount(count)

    local primaryPageMode = self.parent.primaryPage:GetCurMode()
    self:SetPlayerCount(count)
    --只考虑设置是否显示，补考虑其他
    local elemsBinder = self.elemsBinder
    if count == 2 then
        self.play_set:SetActive(false)
        self.back_point_set:SetActive(false)
        self.fa_fu_set:SetActive(false)
        self.house_set:SetActive(false)
        self.shang_set:SetActive(false)
        self.xirunaru_set:SetActive(false)
        self.beng_change_set:SetActive(false)
        self.yifa_set:SetActive(false)
        self.yifa_set:SetActive(false)
        self.chi_bao_set:SetActive(false)
        self.end_rule_set:SetActive(false)
        self.ting_rule_set:SetActive(false)
        self.fan_fu_set:SetActive(false)
        self.one_point_set:SetActive(false)
        self.li_bao_set:SetActive(false)
        self.liuju_set:SetActive(false)
        self.yiman_bao_set:SetActive(false)
        self.pull_north_set:SetActive(false)
        self.cal_set:SetActive(false)
        self.li_pai_set:SetActive(true)
        self.qiyi_zimo_shun_set:SetActive(true)
        self.lian_zhuang_set2:SetActive(true)
        self.for_custody_set:SetActive(false)
        self.end_lizhi_set:SetActive(false)
        self.lian_feng_que_tou_set:SetActive(false)
        self.lian_zhuang_set4:SetActive(false)
        self.liu_ju_man_guan_set:SetActive(false)
        self.gu_yi_set:SetActive(true)
        self.di_point_set:SetActive(false)
        self.tai_point_set:SetActive(false)
        elemsBinder.setLayout1:SetActive(false)
        elemsBinder.setLayout2:SetActive(false)
        elemsBinder.setLayout3:SetActive(false)
        self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    else
        
        if primaryPageMode == EnumDefine.GameModeType.TaiWan then
            self.play_set:SetActive(false)
            self.back_point_set:SetActive(false)
            self.fa_fu_set:SetActive(false)
            self.house_set:SetActive(false)
            self.shang_set:SetActive(false)
            self.xirunaru_set:SetActive(false)
            self.beng_change_set:SetActive(false)
            self.yifa_set:SetActive(false)
            self.yifa_set:SetActive(false)
            self.chi_bao_set:SetActive(false)
            self.end_rule_set:SetActive(false)
            self.ting_rule_set:SetActive(false)
            self.fan_fu_set:SetActive(false)
            self.one_point_set:SetActive(false)
            self.li_bao_set:SetActive(false)
            self.liuju_set:SetActive(false)
            self.yiman_bao_set:SetActive(false)
            self.pull_north_set:SetActive(false)
            self.cal_set:SetActive(false)
            self.li_pai_set:SetActive(false)
            self.qiyi_zimo_shun_set:SetActive(false)
            self.lian_zhuang_set2:SetActive(false)
            self.for_custody_set:SetActive(false)
            self.end_lizhi_set:SetActive(false)
            self.lian_feng_que_tou_set:SetActive(false)
            self.lian_zhuang_set4:SetActive(false)
            self.liu_ju_man_guan_set:SetActive(false)
            self.gu_yi_set:SetActive(false)

            self.di_point_set:SetActive(true)
            self.tai_point_set:SetActive(true)

            elemsBinder.setLayout1:SetActive(false)
            elemsBinder.setLayout2:SetActive(false)
            elemsBinder.setLayout3:SetActive(false) 
            self.start_point_set:SetInputTip(i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS)

        else
            self.play_set:SetActive(true)
            self.back_point_set:SetActive(true)
            self.fa_fu_set:SetActive(true)
            self.house_set:SetActive(true)
            self.shang_set:SetActive(true)
            self.xirunaru_set:SetActive(true)
            self.beng_change_set:SetActive(true)
            self.yifa_set:SetActive(true)
            self.yifa_set:SetActive(true)
            self.chi_bao_set:SetActive(true)
            self.end_rule_set:SetActive(true)
            self.ting_rule_set:SetActive(true)
            self.fan_fu_set:SetActive(true)
            self.one_point_set:SetActive(true)
            self.li_bao_set:SetActive(true)
            self.liuju_set:SetActive(true)
            self.yiman_bao_set:SetActive(true)
            elemsBinder.setLayout1:SetActive(true)
            elemsBinder.setLayout2:SetActive(true)
            elemsBinder.setLayout3:SetActive(true)
            self.li_pai_set:SetActive(false)
            self.qiyi_zimo_shun_set:SetActive(false)
            self.lian_zhuang_set2:SetActive(false)
            self.lian_zhuang_set4:SetActive(true)
            self.for_custody_set:SetActive(true)
            self.end_lizhi_set:SetActive(true)
            self.lian_feng_que_tou_set:SetActive(true)
            self.liu_ju_man_guan_set:SetActive(true)
            self.di_point_set:SetActive(false)
            self.gu_yi_set:SetActive(true)
            self.tai_point_set:SetActive(false)
            self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
        end
    end

    if count == 2 then


    elseif count == 3 then
        --赤宝牌区分
        self.chi_bao_set:SetTabValDef({0,2,4})
        self.chi_bao_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CHI_0,i18NStr.TOURNAMENT_CREATE_CHI_2,i18NStr.TOURNAMENT_CREATE_CHI_4})
        --玩法設置
        self.play_set:SetTabActive(2,false)
        self.play_set:SetTabActive(3,false)
        self.play_set:SetTabActive(4,false)
        self.play_set:SetTabValDef({4,1,2,3,5})
        --玩法设置更新设置
        local select_type = self.play_set:GetSelectTabVal()
        if select_type == 5 then
            self.play_set:SelectTab(5,true)
        else
            self.play_set:SelectTab(1,true)
        end 

        self.sang_jia_hele_set:SetActive(false)
        self.si_jia_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_SANLIZHI)
        self.si_feng_lianda_set:SetName(i18NStr.TOURNAMENT_CREATE_SANFENG)
        --拔北
        self.pull_north_set:SetActive(false)
        --计算
        self.cal_set:SetActive(true)

        --听牌罚符
        self.fa_fu_set:SetInputDisplayByIdx(3,false)

        --场棒
        local show_str = CommonHelper.SplitNumberByChar(10000,3,",")
        local chang_tip_3 = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,200,0,show_str)
        self.beng_change_set:SetInputTip(chang_tip_3)


    elseif count == 4 and primaryPageMode ~= EnumDefine.GameModeType.TaiWan  then
        --赤宝牌区分
        self.chi_bao_set:SetTabValDef({0,3,4})
        self.chi_bao_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CHI_0,i18NStr.TOURNAMENT_CREATE_CHI_3,i18NStr.TOURNAMENT_CREATE_CHI_4})
        --玩法設置
        self.play_set:SetTabActive(2,true)
        self.play_set:SetTabActive(3,true)
        self.play_set:SetTabActive(4,true)
        --玩法设置更新设置
        self.play_set:SetTabValDef({4,1,2,3,5})

        local select_type = self.play_set:GetSelectTabVal()
        if select_type == 5 then
            self.play_set:SelectTab(5,true)
        else
            self.play_set:SelectTab(1,true)
        end

        --拔北
        self.pull_north_set:SetActive(false)
        --计算
        self.cal_set:SetActive(false)
        self.sang_jia_hele_set:SetActive(true)
        self.si_jia_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_SILIZHI)
        self.si_feng_lianda_set:SetName(i18NStr.TOURNAMENT_CREATE_SIFENG)
       --听牌罚符
        self.fa_fu_set:SetInputDisplayByIdx(3,true)

        --场棒
        local show_str = CommonHelper.SplitNumberByChar(15000,3,",")
        local chang_tip_4 = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,300,0,show_str)
        self.beng_change_set:SetInputTip(chang_tip_4)
    end

    if count == 4 and primaryPageMode == EnumDefine.GameModeType.TaiWan then
        local tip = i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS_2
        self.start_point_set:SetInputTip(tip)
    else
        self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    local lantype = LocalizationUtil.GetLanguage() 
    --玩法设置
    self.play_set = SetItem.new(elemsBinder.playSet,self)
    self.play_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME10)
    self.play_set:SetTabValDef({4,1,2,3,5})
    self.play_set:SetTip(i18NStr.PLAY_RULE_TIP)
    self.play_set:SetTabNames({
        i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_4,
        i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_1,
        i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_2,
        i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_3,
        i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6
    })
    --不同的玩法会设置不同的默认值
    self.play_set:BindTabChangeCall(function(idx,elemsBinder)

        if idx == 1 then
            --段位战规则
            local rule = more_tianfeng_setting_4
            if self.cur_player_count == 3 then
               rule = more_tianfeng_setting_3
            end
            self:SetSettings(rule)
            self:SetDisable(true,true)
        elseif idx == 2  then
            --无赤
            local rule = more_wrc_setting
            self:SetSettings(rule)
            self:SetDisable(true,true)
        elseif idx == 3 then
            --无一发里宝
            local rule = more_a_setting
            self:SetSettings(rule)
            self:SetDisable(true,true)
        elseif idx == 4 then
            --M联赛规则
            local rule = more_league_setting
            self:SetSettings(rule)
            self:SetDisable(true,true)
        else
            --自定义
             local rule = self.matchModel:GetCatchRule(self.cur_player_count,self.cur_mode)
             if rule == nil then
                rule = TableUtil.CloneTable(more_tianfeng_setting_4)
                if self.cur_player_count == 3 then
                   rule = TableUtil.CloneTable(more_tianfeng_setting_3)
                end
             end
             rule.type = 5
            self:SetSettings(rule)
            self:SetDisable(false,true)
        end
    end)

    --起始点设置
    self.start_point_set = SetItem.new(elemsBinder.startPointSet,self)
    self.start_point_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_5)
    self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)

    self.start_point_set:BindUnFouceChangeCall(function (val)
        local cur_model = self.parent.primaryPage:GetCurMode()
        if cur_model == EnumDefine.GameModeType.TaiWan then
            local res = self:AutoCorrection(val,-500000,500000,1)
            self.start_point_set:SetInputVal(res)
 
        else
            local res = self:AutoCorrection(val,-500000,1000000,100)
            self.start_point_set:SetInputVal(res)
            self:RefreshShangVal()
        end
    end)

    --返点设置
    self.back_point_set = SetItem.new(elemsBinder.backPointSet,self)
    self.back_point_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_28)
    self.back_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    self.back_point_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            elemsBinder.input.gameObject:SetActive(true)
        else
            elemsBinder.input.gameObject:SetActive(false)
            self.shang_set:SetToggle(false)
        end
        self:RefreshShangVal()
        self:RefreshLayout()
    end)

    self.back_point_set:BindUnFouceChangeCall(function (val)
        local res = self:AutoCorrection(val,-500000,1000000,100)
        self.back_point_set:SetInputVal(res)
        self:RefreshShangVal()
      

    end)

    --听牌罚符
    self.fa_fu_set = SetItem.new(elemsBinder.tingPointSet,self)
    self.fa_fu_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_8)
    self.fa_fu_set:SetItemNames({i18NStr.TOURNAMENT_CREATE_MORE_TING_1,i18NStr.TOURNAMENT_CREATE_MORE_TING_2,i18NStr.TOURNAMENT_CREATE_MORE_TING_3})
    self.fa_fu_set:BindUnFouceIdxChangeCall(function (idx,val)
        local res = self:AutoCorrection(val,0,1000000,100)
        self.fa_fu_set:SetInputValByIdx(idx,res)
    end)

    --顺位马
    self.house_set = SetItem.new(elemsBinder.housePointSet,self)
    self.house_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_10)
    self.house_set:SetItemNames({i18NStr.ORDER_POS_1,i18NStr.ORDER_POS_2,i18NStr.ORDER_POS_3,i18NStr.ORDER_POS_4})
    self.house_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            elemsBinder.inputNode:SetActive(true)
        else
            elemsBinder.inputNode:SetActive(false)
        end
        self:RefreshLayout()
    end)

    self.house_set:BindUnFouceIdxChangeCall(function (idx,val)
        local res = self:AutoCorrection(val,-10000,10000 ,1)
        self.house_set:SetInputValByIdx(idx,res)

        local val1 = self.house_set:GetInputNumByIdx(1)
        local val2 = self.house_set:GetInputNumByIdx(2)
        local val3 = self.house_set:GetInputNumByIdx(3)
        local val4 = self.house_set:GetInputNumByIdx(4)
        if val1 >= val2 and val2 >= val3 and val3 >= val4 then
            self.house_set:SetInputTip("")
        else

            if self.cur_player_count == 4 then
                self.house_set:SetInputTip(i18NStr.ORDER_RANK_ERROR)
            else
                self.house_set:SetInputTip(i18NStr.ORDER_RANK_ERROR_3)
            end
        end
    end)
    self.house_set:SetInputTip("")

    --拔北
    self.pull_north_set = SetItem.new(elemsBinder.pullNorthSet,self)
    self.pull_north_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_30)
    self.pull_north_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_NORTH_1})
    self.pull_north_set:SelectTab(1)
    
    --計算
    self.cal_set = SetItem.new(elemsBinder.calSet,self)
    self.cal_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_31)
    self.cal_set:SetTabValDef({0,1})
    self.cal_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CAL_SCORE_1,i18NStr.TOURNAMENT_CREATE_CAL_SCORE_2})
    self.cal_set:SetTip(i18NStr.TOURNAMENT_CREATE_3P_COUNT_TIPS)

    --头名赏
    self.shang_set = SetItem.new(elemsBinder.shangSet,self)
    self.shang_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_11)
    self.shang_set:BindToggleChangeCall(function(is_select)
        self:RefreshShangVal()
        if is_select then
            self.back_point_set:SetToggle(true,true)
        end
    end)

    --西入南入
    self.xirunaru_set = SetItem.new(elemsBinder.xiRuNanRuSet,self)
    self.xirunaru_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_9)
    self.xirunaru_set:BindToggleChangeCall(function (is_select)
        if is_select then
            self.one_point_set:SetActive(true)
        else
            self.one_point_set:SetActive(false)
        end
    end)

    --1位必要点数
    self.one_point_set = SetItem.new(elemsBinder.onePointSet,self)
    self.one_point_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_6)
    self.one_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    self.one_point_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_6)
    self.one_point_set:BindUnFouceChangeCall(function (val)
        local start_point = self.start_point_set:GetInputNumVal()
        local res = self:AutoCorrection(val,start_point,1000000,100)
        self.one_point_set:SetInputVal(res)
    end)

    if lantype == LanguageType.English then
        self.one_point_set:SetNameFontSize(32)
    end

    if lantype == LanguageType.ChineseSimplified or lantype == LanguageType.ChineseTraditional then
        self.one_point_set:SetNameFontSize(34)
    end


    --本场棒
    self.beng_change_set = SetItem.new(elemsBinder.benChangBangSet,self)
    self.beng_change_set:SetName(i18NStr.FRIEND_ROOM_CREATE_21)
    --区分3人2人
    local chang_tip_4 = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,300,0,15000)
    self.beng_change_set:SetInputTip(chang_tip_4)
    self.beng_change_set:BindUnFouceChangeCall(function (val)
        local res = 0 
        if self.cur_player_count == 4 then
            res = self:AutoCorrection(val,0,15000,300)
        else
            res = self:AutoCorrection(val,0,10000,200)
        end
        self.beng_change_set:SetInputVal(res)
    end)

    --一发
    self.yifa_set = SetItem.new(elemsBinder.yiFaSet,self)
    self.yifa_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_14)

    --赤宝牌
    self.chi_bao_set = SetItem.new(elemsBinder.chiBaoPaiSet,self)
    self.chi_bao_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_16)
    self.chi_bao_set:SetTabValDef({0,3,4}) --区分三人4人
    self.chi_bao_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CHI_0,i18NStr.TOURNAMENT_CREATE_CHI_3,i18NStr.TOURNAMENT_CREATE_CHI_4})

    --里宝牌
    self.li_bao_set = SetItem.new(elemsBinder.liBaoSet,self)
    self.li_bao_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_39)

    self.has_libao_set = SetItem.new(elemsBinder.hasLiBaoToggle,self)
    self.has_libao_set:SetName(i18NStr.TOURNAMENT_CREATE_LI_BAO)

    self.has_gang_libao_set = SetItem.new(elemsBinder.hasGangLiBaoToggle,self)
    self.has_gang_libao_set:SetName(i18NStr.TOURNAMENT_CREATE_GANG_LI_BAO)
    self.has_gang_libao_set:BindToggleChangeCall(function (is_select,elemsBinder)
        --有杠宝牌的开关绑定有杠里宝牌，必须同时开关
        local has_gang_bao_open = self.has_gang_bao_set:GetToggleOn()
        if not has_gang_bao_open then
            self.has_gang_libao_set:SetToggle(false)
        end
    end)

    self.has_gang_bao_set = SetItem.new(elemsBinder.hasGangBaoToggle,self)
    self.has_gang_bao_set:SetName(i18NStr.TOURNAMENT_CREATE_GANG_BAO)
    self.has_gang_bao_set:BindToggleChangeCall(function(is_select,elemsBinder)
        --有杠宝牌的开关绑定有杠里宝牌，必须同时开关
        if is_select then

        else
            --关闭杠宝牌
            self.has_gang_libao_set:SetToggle(false)
        end
    end)

    self.gang_after_open_bao_set = SetItem.new(elemsBinder.gangAfterOpenBaoToggle,self)
    self.gang_after_open_bao_set:SetName(i18NStr.TOURNAMENT_CREATE_GANG_KAI)

    --中途流局
    self.liuju_set = SetItem.new(elemsBinder.liuJuSet,self)
    self.liuju_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_18)

    self.si_gang_sanle_set = SetItem.new(elemsBinder.siGangSanLeToggle,self)
    self.si_gang_sanle_set:SetName(i18NStr.TOURNAMENT_CREATE_SIGANG)

    self.si_feng_lianda_set = SetItem.new(elemsBinder.siFengLianDaToggle,self)
    self.si_feng_lianda_set:SetName(i18NStr.TOURNAMENT_CREATE_SIFENG)
    
    self.sang_jia_hele_set = SetItem.new(elemsBinder.sanJiaHeLeToggle,self)
    self.sang_jia_hele_set:SetName(i18NStr.TOURNAMENT_CREATE_SANJIAHE)

    self.si_jia_lizhi_set = SetItem.new(elemsBinder.siJiaLiZiToggle,self)
    self.si_jia_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_SILIZHI)

    self.jiu_zhong_jiu_pai_set = SetItem.new(elemsBinder.jiuZhongJiuPaiToggle,self)
    self.jiu_zhong_jiu_pai_set:SetName(i18NStr.TOURNAMENT_CREATE_JIUZHONGPAI)

    --击飞
    self.jifei_set = SetItem.new(elemsBinder.jiFeiSet,self)
    self.jifei_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_7)
    self.jifei_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            self.fu_fen_lizhi_set:SetActive(false)
        else
            self.fu_fen_lizhi_set:SetActive(true)
        end
    end)

    --负分立直
    self.fu_fen_lizhi_set = SetItem.new(elemsBinder.fuFenLiZhiSet,self)
    self.fu_fen_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_33)

    --终局规则
    self.end_rule_set = SetItem.new(elemsBinder.endRuleSet,self)
    self.end_rule_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_19)
    self.end_rule_set:SetTabValDef({false,true})
    self.end_rule_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_ENDGAME_1,i18NStr.TOURNAMENT_CREATE_ENDGAME_2})

    self.ting_rule_set = SetItem.new(elemsBinder.tingRuleSet,self)
    self.ting_rule_set:SetName("")
    self.ting_rule_set:SetTabValDef({false,true})
    self.ting_rule_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_TING_ENDGAME_1,i18NStr.TOURNAMENT_CREATE_TING_ENDGAME_2})

    --头跳
    self.tou_tiao_set = SetItem.new(elemsBinder.touTiaoSet,self)
    self.tou_tiao_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_21)

    --同分共享顺位
    self.tongfen_gongxiang_shunwei_set = SetItem.new(elemsBinder.tongFenGongXiangSunWeiSet,self)
    self.tongfen_gongxiang_shunwei_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_32)
    
    --食替
    self.shi_ti_set = SetItem.new(elemsBinder.shiTiSet,self)
    self.shi_ti_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_13)

    --筋食替
    self.jing_shi_ti_set = SetItem.new(elemsBinder.jingShiTiSet,self)
    self.jing_shi_ti_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_37)

    --切上满贯
    self.qie_shang_man_guan_set = SetItem.new(elemsBinder.qieShangManGuanSet,self)
    self.qie_shang_man_guan_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_20)

    --累计役满
    self.lei_ji_yiman_set = SetItem.new(elemsBinder.leiJiYiManSet,self)
    self.lei_ji_yiman_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_22)

    --多倍役满
    self.duo_bei_yiman_set = SetItem.new(elemsBinder.duoBeiYiManSet,self)
    self.duo_bei_yiman_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_23)

    --人和
    --self.renhe_set = SetItem.new(elemsBinder.renHeSet,self)
    --self.renhe_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_26)

    --国士抢暗杠
    self.guoshi_qiang_angang_set = SetItem.new(elemsBinder.guoShiQiangGangSet,self)
    self.guoshi_qiang_angang_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_27)

    --大明杠包牌
    self.daminggang_bao_set = SetItem.new(elemsBinder.daMingGangBaoSet,self)
    self.daminggang_bao_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_24)

    --役满包牌
    self.yiman_bao_set = SetItem.new(elemsBinder.yiManBaoPaiSet,self)
    self.yiman_bao_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_25)

    --番缚
    self.fan_fu_set = SetItem.new(elemsBinder.fanFuSet,self)
    self.fan_fu_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_9)
    self.fan_fu_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_38)
    self.fan_fu_set:SetTabValDef({1,2,3,4,5})
    self.fan_fu_set:SetTabNames({i18NStr.FRIEND_ROOM_FAN_1,i18NStr.FRIEND_ROOM_FAN_2,i18NStr.FRIEND_ROOM_FAN_4,i18NStr.FRIEND_ROOM_FAN_FULL,i18NStr.FRIEND_ROOM_FAN_CLEAR})
    if lantype == LanguageType.English then
        self.fan_fu_set:SetNameFontSize(30)
    end
    --祝仪
    self.zhuyi_set = SetItem.new(elemsBinder.zhuYiSet,self)
    self.zhuyi_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_5)
    self.zhuyi_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_34)
    self.zhuyi_set:BindToggleChangeCall(function (is_select,elemsBinder)
        --刷新祝仪的排行显示
        self.parent.primaryPage:RefreshRankDisplay(is_select)
    end)

    --开立直
    self.kai_lizhi_set = SetItem.new(elemsBinder.kaiLiZhiSet,self)
    self.kai_lizhi_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_4)
    self.kai_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_35)

    --烧鸡
    self.shao_ji_set = SetItem.new(elemsBinder.shaoJiSet,self)
    self.shao_ji_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_3)
    self.shao_ji_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_36)

    --割目
    self.ge_mu_set = SetItem.new(elemsBinder.geMuSet,self)
    self.ge_mu_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_10)
    self.ge_mu_set:SetName(i18NStr.FRIEND_ROOM_CREATE_19)

    --自动理牌
    self.li_pai_set = SetItem.new(elemsBinder.liPaiSet,self) 
    self.li_pai_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_11)
    self.li_pai_set:SetName(i18NStr.FRIEND_ROOM_CREATE_CHINITSU_2)
    if lantype == LanguageType.English then
        self.li_pai_set:SetNameFontSize(35)
    end

    --食断
    self.shiduan_set = SetItem.new(elemsBinder.shiDuanSet,self) 
    self.shiduan_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_12)

    --古役
    self.gu_yi_set = SetItem.new(elemsBinder.guYiSet, self)
    self.gu_yi_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_14)
    self.gu_yi_set:SetName(i18NStr.FRIEND_ROOM_CREATE_25)


    --连庄 2人
    self.lian_zhuang_set2 = SetItem.new(elemsBinder.lianZhuangSet,self)
    self.lian_zhuang_set2:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_15)
    self.lian_zhuang_set2:SetName(i18NStr.FRIEND_ROOM_CREATE_RENCHAN)

    self.qiyi_zimo_shun_set = SetItem.new(elemsBinder.qingYiZiMoShunSet,self)
    self.qiyi_zimo_shun_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_16)
    self.qiyi_zimo_shun_set:SetName(i18NStr.FRIEND_ROOM_CREATE_20) 

    --终局供托
    self.for_custody_set = SetItem.new(elemsBinder.forCustodySet,self)
    self.for_custody_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_40)
    self.for_custody_set:SetTabValDef({0,1})
    self.for_custody_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_HANDLING_1,i18NStr.TOURNAMENT_CREATE_HANDLING_2})
    self.for_custody_set:SetTip(i18NStr.TOURNAMENT_CREATE_HANDLING_TIPS)

    --尾巡立直
    self.end_lizhi_set = SetItem.new(elemsBinder.endLizhiSet,self)
    self.end_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_41)
    self.end_lizhi_set:SetTip(i18NStr.TOURNAMENT_CREATE_LATE_RIICHI_TIPS)
    if lantype == LanguageType.Japanese then
        self.end_lizhi_set:SetNameFontSize(28)
    elseif lantype == LanguageType.Korean then
        self.end_lizhi_set:SetNameFontSize(26)
    else
        self.end_lizhi_set:SetNameFontSize(40)
    end

    --连风雀头
    self.lian_feng_que_tou_set = SetItem.new(elemsBinder.lianFengQueTouSet,self)
    self.lian_feng_que_tou_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_42)
    self.lian_feng_que_tou_set:SetTabValDef({2,4})
    self.lian_feng_que_tou_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_FU_1,i18NStr.TOURNAMENT_CREATE_FU_2})

    --连庄 4人
    self.lian_zhuang_set4 = SetItem.new(elemsBinder.lianZhuangSet4,self)
    self.lian_zhuang_set4:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_15)
    self.lian_zhuang_set4:SetName(i18NStr.FRIEND_ROOM_CREATE_RENCHAN)

    --流局满贯
    self.liu_ju_man_guan_set = SetItem.new(elemsBinder.liuManSet,self)
    self.liu_ju_man_guan_set:SetName(i18NStr.SET_YI_NAME_7_11)

    --底
    self.di_point_set = SetItem.new(elemsBinder.diPointSet,self)
    self.di_point_set:SetName(i18NStr.TAI_MAHJONG_CREATE_TAILIST_TITLE)
    self.di_point_set:SetInputTip(i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS_3)
    self.di_point_set:BindUnFouceChangeCall(function (val)
        local res = self:AutoCorrection(val,1,50000,1)
        self.di_point_set:SetInputVal(res)
    end)

    --台麻 台 
    self.tai_point_set = SetItem.new(elemsBinder.taiPointSet,self)
    self.tai_point_set:SetName(i18NStr.TAI_MAHJONG_CREATE_DILIST_TITLE)
    self.tai_point_set:SetInputTip(i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS_3)
    self.tai_point_set:BindUnFouceChangeCall(function (val)
        local res = self:AutoCorrection(val,1,50000,1)
        self.tai_point_set:SetInputVal(res)
    end)
end

function M:RefreshShangVal()
    local on_top = self.shang_set:GetToggleOn()
    local on_back = self.back_point_set:GetToggleOn()
    if on_top == false or on_back == false then
        self.shang_set:SetInputTip("")
        return
    end
    local start_point = self.start_point_set:GetInputNumVal()
    local back_point = self.back_point_set:GetInputNumVal()
    local player_count = self.cur_player_count
    local shang_val = (back_point - start_point) * player_count / 1000
    self.shang_set:SetInputTip(shang_val)
end

function M:SetSelectPlay(data)
   self.play_set:SetSelectTabByVal(data.type,true)
end

function M:SetSettings(data)

    local cur_model = self.parent.primaryPage:GetCurMode()
    if data.playerCount then
        self:SetPlayerCount(data.playerCount)
    end

    if self.cur_player_count == 2 then
        self.start_point_set:SetInputVal(data.initialPoints)
        self.li_pai_set:SetToggle(data.IsAutoLi,true)
        self.gu_yi_set:SetToggle(data.IsOpenGuFang,true)

        self.qiyi_zimo_shun_set:SetToggle(data.threeZiMoType == 0)
        self.lian_zhuang_set2:SetToggle(not data.IsNotKeepDealer)

        if self.parent.is_disable then
            self.start_point_set:SetDisable(false)
            self.li_pai_set:SetDisable(false)
            self.gu_yi_set:SetDisable(false)
            self.qiyi_zimo_shun_set:SetDisable(false)
            self.lian_zhuang_set2:SetDisable(false)
        else
            self.start_point_set:SetDisable(false)
            self.li_pai_set:SetDisable(false)
            self.gu_yi_set:SetDisable(false)
            self.qiyi_zimo_shun_set:SetDisable(false)
            self.lian_zhuang_set2:SetDisable(false)
        end
        return
    end

    --16张
    if cur_model == EnumDefine.GameModeType.TaiWan then
        self.start_point_set:SetInputVal(data.initialPoints)
        self.di_point_set:SetInputVal(data.BottomScore)
        self.tai_point_set:SetInputVal(data.TaiScore)
        if self.parent.is_disable then
            self.start_point_set:SetDisable(false)
            self.di_point_set:SetDisable(false)
            self.tai_point_set:SetDisable(false)
        else
            self.start_point_set:SetDisable(false)
            self.di_point_set:SetDisable(false)
            self.tai_point_set:SetDisable(false)
        end
        return
    end

    if data.fromClient then
        return
    end
    self.play_set:SetSelectTabByVal(data.type,false)
    self.start_point_set:SetInputVal(data.initialPoints)
    self.back_point_set:SetInputVal(data.minimumPoints)
    self.shang_set:SetToggle(data.isTopReward,true)
    self.xirunaru_set:SetToggle(data.isNanXiRu,true)
    self.one_point_set:SetInputVal(data.fristReqPoints)
    self.beng_change_set:SetInputVal(data.ChangBang)
    self.yifa_set:SetToggle(data.isYiFa,true)
    self.chi_bao_set:SetSelectTabByVal(data.numRedCard,true)

    self.has_libao_set:SetToggle(data.isLiDora,true)
    self.has_gang_libao_set:SetToggle(data.isGangLiDora,true)
    self.has_gang_bao_set:SetToggle(data.isGangDora,true)
    self.gang_after_open_bao_set:SetToggle(data.isGangOpen,true)
    self.si_gang_sanle_set:SetToggle(data.isFourGang,true)
    self.si_feng_lianda_set:SetToggle(data.isFourWinds,true)
    self.sang_jia_hele_set:SetToggle(data.isThreeHe,true)
    self.si_jia_lizhi_set:SetToggle(data.isFourRiichi,true)
    self.jiu_zhong_jiu_pai_set:SetToggle(data.isNineCards,true)
    self.jifei_set:SetToggle(data.isKnock,true)
    self.fu_fen_lizhi_set:SetToggle(data.isMinusRiichi,true)
    self.end_rule_set:SetSelectTabByVal(data.isLastHeEnd,true)
    self.ting_rule_set:SetSelectTabByVal(data.isLastTingEnd,true)
    self.tou_tiao_set:SetToggle(data.isCutOff,true)
    self.tongfen_gongxiang_shunwei_set:SetToggle(data.isSameOrder,true)
    self.shi_ti_set:SetToggle(data.isChiTi,true)
    self.jing_shi_ti_set:SetToggle(data.isJinChiTi,true)
    self.qie_shang_man_guan_set:SetToggle(data.isQieShang,true)
    self.lei_ji_yiman_set:SetToggle(data.isAddUpYakuman,true)
    self.duo_bei_yiman_set:SetToggle(data.isMultipleYakuman,true)
    --self.renhe_set:SetToggle(data.isRenHe,true)
    self.guoshi_qiang_angang_set:SetToggle(data.isQiangGang,true)
    self.daminggang_bao_set:SetToggle(data.isGangPay,true)
    self.yiman_bao_set:SetToggle(data.isPayYakuman,true)
    self.fan_fu_set:SetSelectTabByVal(data.FangFu,true)
    self.zhuyi_set:SetToggle(data.isLuck,true)
    self.kai_lizhi_set:SetToggle(data.isKaiLiZhi,true)
    self.shao_ji_set:SetToggle(data.isShaoJi,true)
    self.ge_mu_set:SetToggle(data.IsGeMu,true)
    self.li_pai_set:SetToggle(data.IsAutoLi,true)
    self.cal_set:SetSelectTabByVal(data.threeZiMoType,true)
    self.shiduan_set:SetToggle(data.isChiDuan,true)
    self.gu_yi_set:SetToggle(data.IsOpenGuFang, true)
    self.end_lizhi_set:SetToggle(data.IsTailLiZhi,true)
    self.for_custody_set:SetSelectTabByVal(data.EndGongTuoType,true)
    self.lian_feng_que_tou_set:SetSelectTabByVal(data.lianFeng,true)
    self.lian_zhuang_set4:SetToggle(not data.IsNotKeepDealer)
    self.liu_ju_man_guan_set:SetToggle(not data.IsNotLuJvManGuan)


    --顺位马
    for idx = 1, 4 do 
        --如果没值，找出默认值设置 
        if #data.orderPoints <= 0 then
            local house_set = {}
            if data.playerCount == 3 then
                house_set = more_tianfeng_setting_3.orderPoints
            else
                house_set = more_tianfeng_setting_4.orderPoints
            end

            local val = house_set[idx]
            if val then
                self.house_set:SetInputValByIdx(idx,val)
                self.house_set:SetInputDisplayByIdx(idx,true)
            else
                self.house_set:SetInputDisplayByIdx(idx,false)
            end
           
        else
            local val = data.orderPoints[idx]
            if val then
                self.house_set:SetInputValByIdx(idx,val)
                self.house_set:SetInputDisplayByIdx(idx,true)
            else
                self.house_set:SetInputDisplayByIdx(idx,false)
            end
        end
    end
    self.house_set:SetToggle(#data.orderPoints > 0,true)

    --罚符
    if data.penaltyInfo[1] then
        if self.cur_player_count == 3 then
            local val = math.floor(data.penaltyInfo[1].pointsCount)
            self.fa_fu_set:SetInputValByIdx(1,val)
        else
            local val = math.floor(data.penaltyInfo[1].pointsCount)
            self.fa_fu_set:SetInputValByIdx(1,val)
        end
    end

    if data.penaltyInfo[2] then
        self.fa_fu_set:SetInputValByIdx(2,data.penaltyInfo[2].pointsCount)
    end

    if data.penaltyInfo[3] then
        self.fa_fu_set:SetInputValByIdx(3,data.penaltyInfo[3].pointsCount)
        self.fa_fu_set:SetInputDisplayByIdx(3,true)
    else
        self.fa_fu_set:SetInputDisplayByIdx(3,false)
    end
    --自定义
    if data.type == 5 and self.parent.is_disable == false then
        self:SetDisable(false,true)
    end
end

function M:GetSettings(data)

    local cur_model = self.parent.primaryPage:GetCurMode()
    local start_point = self.start_point_set:GetInputNumVal()
    local auto_li_pai = self.li_pai_set:GetToggleOn()
    local gu_yi_set = self.gu_yi_set:GetToggleOn()
    local lianzhuang_set = self.lian_zhuang_set2:GetToggleOn()
    local zimo_shun_set = self.qiyi_zimo_shun_set:GetToggleOn()
    local di_point = self.di_point_set:GetInputNumVal()
    local tai_point = self.tai_point_set:GetInputNumVal()

    if self.cur_player_count == 2 then
        --二人玩法只有部分数据
        data.initialPoints = start_point
        data.IsAutoLi = auto_li_pai 
        data.isKnock = true
        data.isGangOpen = true
        data.isYiFa = true
        data.isMultipleYakuman = true

        data.isAddUpYakuman = true
        data.isLastHeEnd = true
        data.isLastTingEnd = true
        data.isChiDuan = true
        data.IsOpenGuFang = gu_yi_set
        data.threeZiMoType = zimo_shun_set and 0 or  1
        data.IsNotKeepDealer = not lianzhuang_set
        return true
    end

    if cur_model == EnumDefine.GameModeType.TaiWan then
        data.initialPoints = start_point
        data.BottomScore   = di_point
        data.TaiScore      = tai_point
        return true
    end

    local back_point = 0
    
    if self.back_point_set:GetToggleOn() then
        back_point = self.back_point_set:GetInputNumVal()
    end
    local fa_fu = {}

    local penalty_num = 3
    if self.cur_player_count == 3 then
        penalty_num = 2
    end
    for i = 1,penalty_num do
        local pcount = self.fa_fu_set:GetInputNumByIdx(i)
        if pcount < 0  or  pcount > ting_max_val[i] then
            CommonHelper.ShowTips(i18NStr.FAPAI_NUM_LIMIT_TIP)
            return false
        end

        if i == 1  then
            if self.cur_player_count == 3 then
                pcount = pcount 
            else
                pcount = pcount
            end                
        end
        fa_fu[i] = {num = i, pointsCount = pcount}
    end

    local house = {}
    for i = 1,self.cur_player_count do
        local val = self.house_set:GetInputNumByIdx(i)
        table.insert(house,val)
    end
    
    local open_house = self.house_set:GetToggleOn()
    local select_type = self.play_set:GetSelectTabVal()
    local shang = self.shang_set:GetToggleOn()
    local xirunaru = self.xirunaru_set:GetToggleOn()
    local one_point = self.one_point_set:GetInputNumVal()
    local chang_bang = self.beng_change_set:GetInputNumVal()
    local yi_fa = self.yifa_set:GetToggleOn()
    local chi_bao = self.chi_bao_set:GetSelectTabVal()
    local has_libao = self.has_libao_set:GetToggleOn()
    local has_gang_libao_set = self.has_gang_libao_set:GetToggleOn()
    local has_gang_bao_set = self.has_gang_bao_set:GetToggleOn()
    local gang_after_open_bao_set = self.gang_after_open_bao_set:GetToggleOn()
    local si_gang_sanle_set = self.si_gang_sanle_set:GetToggleOn()
    local si_feng_lianda_set = self.si_feng_lianda_set:GetToggleOn()
    local sang_jia_hele_set = self.sang_jia_hele_set:GetToggleOn()
    local si_jia_lizhi_set = self.si_jia_lizhi_set:GetToggleOn()
    local jiu_zhong_jiu_pai_set = self.jiu_zhong_jiu_pai_set:GetToggleOn()
    local ji_fi = self.jifei_set:GetToggleOn()
    local fu_fen_lizhi_set = self.fu_fen_lizhi_set:GetToggleOn()
    local last_he_end = self.end_rule_set:GetSelectTabVal()
    local ting_he_end =  self.ting_rule_set:GetSelectTabVal()
    local tou_tiao = self.tou_tiao_set:GetToggleOn()
    local tongfen_gongxiang_shunwei_set = self.tongfen_gongxiang_shunwei_set:GetToggleOn()
    local shi_ti_set = self.shi_ti_set:GetToggleOn()
    local jing_shi_ti_set = self.jing_shi_ti_set:GetToggleOn()
    local qie_shang_man_guan = self.qie_shang_man_guan_set:GetToggleOn()
    local lei_ji_yiman_set = self.lei_ji_yiman_set:GetToggleOn()
    local duo_bei_yiman_set = self.duo_bei_yiman_set:GetToggleOn()
    --local renhe_set = self.renhe_set:GetToggleOn()
    local guoshi_qiang_angang_set = self.guoshi_qiang_angang_set:GetToggleOn()
    local daminggang_bao_set = self.daminggang_bao_set:GetToggleOn()
    local yiman_bao_set = self.yiman_bao_set:GetToggleOn()
    local fanfu = self.fan_fu_set:GetSelectTabVal()
    local zhuyi = self.zhuyi_set:GetToggleOn()
    local kai_lizhi_set = self.kai_lizhi_set:GetToggleOn()
    local shao_ji_set = self.shao_ji_set:GetToggleOn()
    local ge_mu_set = self.ge_mu_set:GetToggleOn()
    local cal_set = self.cal_set:GetSelectTabVal()
    local shiduan_set = self.shiduan_set:GetToggleOn()
    local end_lizhi_set = self.end_lizhi_set:GetToggleOn()
    local for_custody_set = self.for_custody_set:GetSelectTabVal()
    local lian_feng_set = self.lian_feng_que_tou_set:GetSelectTabVal()
    local lianzhuang_set4 = self.lian_zhuang_set4:GetToggleOn()
    local liu_ju_man_guan_set = self.liu_ju_man_guan_set:GetToggleOn()


    --数据初步验证
    if open_house then
        if self.cur_player_count == 3 then
            if house[1] >= house[2] and house[2] >= house[3] then
            else
                CommonHelper.ShowTips(i18NStr.ORDER_RANK_ERROR)
                return false
            end
        elseif self.cur_player_count == 4 then
            if house[1] >= house[2] and house[2] >= house[3] and house[3] >= house[4] then
            else
                CommonHelper.ShowTips(i18NStr.ORDER_RANK_ERROR)
                return false
            end
        end
    else
        house = nil
    end

    --玩法选择
    data.type = select_type
    
    --初始点数
    data.initialPoints = start_point

    --返点
    data.minimumPoints = back_point

    -- 听牌罚符
    data.penaltyInfo = fa_fu

    --顺位马
    data.orderPoints = house


    --头名赏
    data.isTopReward = shang

    --西入南入
    data.isNanXiRu = xirunaru

    --一位必要点数
    data.fristReqPoints = one_point

    --本场棒
    data.ChangBang = chang_bang

    --一发
    data.isYiFa = yi_fa

    --赤宝牌
    data.numRedCard = chi_bao

    --有里宝牌
    data.isLiDora = has_libao

    --有杠里宝牌
    data.isGangLiDora = has_gang_libao_set

    --有杠宝牌
    data.isGangDora = has_gang_bao_set

    --杠后即开宝牌
    data.isGangOpen = gang_after_open_bao_set

    --四杠散了
    data.isFourGang = si_gang_sanle_set

    --四风连打
    data.isFourWinds = si_feng_lianda_set

    --三家和了
    data.isThreeHe = sang_jia_hele_set

    --四家立直
    data.isFourRiichi = si_jia_lizhi_set

    --九种九牌
    data.isNineCards = jiu_zhong_jiu_pai_set

    --击飞
    data.isKnock = ji_fi

    --负分可立直
    data.isMinusRiichi = fu_fen_lizhi_set

    --终局规则
    data.isLastHeEnd = last_he_end
    data.isLastTingEnd = ting_he_end

    --终局供托
    data.EndGongTuoType = for_custody_set

    --头跳
    data.isCutOff = tou_tiao

    --同分共享顺位
    data.isSameOrder = tongfen_gongxiang_shunwei_set

    --食替
    data.isChiTi = shi_ti_set

    --筋食替
    data.isJinChiTi = jing_shi_ti_set

    --切上满贯
    data.isQieShang = qie_shang_man_guan

    --累计役满
    data.isAddUpYakuman = lei_ji_yiman_set

    --多倍役满
    data.isMultipleYakuman = duo_bei_yiman_set

    --人和
    --data.isRenHe = renhe_set

    --国士抢暗杠
    data.isQiangGang = guoshi_qiang_angang_set

    --大明杠包牌
    data.isGangPay = daminggang_bao_set

    --役满包牌
    data.isPayYakuman = yiman_bao_set

    -- 番缚
    data.FangFu = fanfu

    --祝仪
    data.isLuck = zhuyi

    -- 开立直
    data.isKaiLiZhi = kai_lizhi_set

    --烧鸡
    data.isShaoJi = shao_ji_set

    --割目
    data.IsGeMu = ge_mu_set

    --自动理牌
    data.IsAutoLi = auto_li_pai

    --食断
    data.isChiDuan = shiduan_set

    --计算（3人独有）
    if self.cur_player_count == 3 then
        data.threeZiMoType = cal_set
    end

    --连风雀头
    data.lianFeng = lian_feng_set
  
    --去掉
    -- data.IsNotLuJvManGuan = self:IsLiuJuManGuan(select_type) == false;

    --古役
    data.IsOpenGuFang = gu_yi_set

    --尾巡立直
    data.IsTailLiZhi = end_lizhi_set

    --34人连庄
    data.IsNotKeepDealer = not lianzhuang_set4

    --流局满贯
    data.IsNotLuJvManGuan = not liu_ju_man_guan_set

    --西入南入，1位必要点数必须要大于等于起始点数
    if xirunaru then
        if data.fristReqPoints and data.initialPoints then
            if data.initialPoints > data.fristReqPoints then
                CommonHelper.ShowTips(i18NStr.TOURNAMENT_INIT_SCORE_ERR_TIPS_1)
                return false
            end
        end
    end

    return true
end

function M:IsLiuJuManGuan(select_type)
    if select_type == 1 or select_type == 2 or select_type == 3 then
        return false
    end
    return true
end

function M:SetDisable(flag,player_set_ctrl)

    --玩法设置可以单独被开启
    if flag then
        if not player_set_ctrl == true then
            self.play_set:SetDisable(flag)
        end
    else
        self.play_set:SetDisable(flag)
    end

    self.start_point_set:SetDisable(flag)
    self.back_point_set:SetDisable(flag)
    self.fa_fu_set:SetDisable(flag)
    self.cal_set:SetDisable(flag)
    self.house_set:SetDisable(flag)
    self.shang_set:SetDisable(flag)
    self.xirunaru_set:SetDisable(flag)
    self.one_point_set:SetDisable(flag)
    self.beng_change_set:SetDisable(flag)
    self.yifa_set:SetDisable(flag)
    self.chi_bao_set:SetDisable(flag)
    self.li_bao_set:SetDisable(flag)
    self.has_libao_set:SetDisable(flag)
    self.has_gang_libao_set:SetDisable(flag)
    self.has_gang_bao_set:SetDisable(flag)
    self.gang_after_open_bao_set:SetDisable(flag)

    self.liuju_set:SetDisable(flag)
    self.si_gang_sanle_set:SetDisable(flag)
    self.si_feng_lianda_set:SetDisable(flag)

    self.sang_jia_hele_set:SetDisable(flag)
    self.si_jia_lizhi_set:SetDisable(flag)
    self.jiu_zhong_jiu_pai_set:SetDisable(flag)

    self.jifei_set:SetDisable(flag)
    self.fu_fen_lizhi_set:SetDisable(flag)
    self.end_rule_set:SetDisable(flag)
    self.ting_rule_set:SetDisable(flag)
    self.tou_tiao_set:SetDisable(flag)
    self.tongfen_gongxiang_shunwei_set:SetDisable(flag)
    self.shi_ti_set:SetDisable(flag)
    self.jing_shi_ti_set:SetDisable(flag)
    self.qie_shang_man_guan_set:SetDisable(flag)
    self.lei_ji_yiman_set:SetDisable(flag)
    self.duo_bei_yiman_set:SetDisable(flag)
    --self.renhe_set:SetDisable(flag)
    self.guoshi_qiang_angang_set:SetDisable(flag)
    self.daminggang_bao_set:SetDisable(flag)
    self.yiman_bao_set:SetDisable(flag)
    self.fan_fu_set:SetDisable(flag)
    self.zhuyi_set:SetDisable(flag)
    self.kai_lizhi_set:SetDisable(flag)
    self.shao_ji_set:SetDisable(flag)
    self.ge_mu_set:SetDisable(flag)
    self.pull_north_set:SetDisable(flag)
    self.li_pai_set:SetDisable(flag)
    self.shiduan_set:SetDisable(flag)
    self.gu_yi_set:SetDisable(flag)

    self.qiyi_zimo_shun_set:SetDisable(flag)
    self.lian_zhuang_set2:SetDisable(flag)
    self.for_custody_set:SetDisable(flag)
    self.end_lizhi_set:SetDisable(flag)
    self.lian_feng_que_tou_set:SetDisable(flag)
    self.lian_zhuang_set4:SetDisable(flag)
    self.liu_ju_man_guan_set:SetDisable(flag)
    self.tai_point_set:SetDisable(flag)
    self.di_point_set:SetDisable(flag)
end

function M:GetOpenZhuYi()
    local flag = self.zhuyi_set:GetToggleOn()
    return flag
end

return M


