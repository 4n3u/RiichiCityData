--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/8/17 16:38:49
    Comment: 特殊禮包
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local json = Json;
local forceShowSpackIDs = {
    [EnumDefine.SpecialPackType.FirstPay]=true,
    [EnumDefine.SpecialPackType.VipPay]=true,
    [EnumDefine.SpecialPackType.NewPoolGift]=true,
    [EnumDefine.SpecialPackType.OptionalSkin]=true,
    [EnumDefine.SpecialPackType.OptionalRole]=true,
}
local viewConfig = {
    [2] = {--vip充值
        viewName = "SpecialPackVIP",
        viewPath = "UIView/GiftPack",
        outLineColor = Color.New(202 / 255,87 / 255,0,1)
    },
    [3] = {--结缘之狐
        viewName = "WhiteLoverSpeicalPackFoxView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.lovely_fox_redpoint,
        outLineColor = Color.New(66 / 255,96 / 255,164 / 255,1)
    },
    [4] = {--纯白恋歌
        viewName = "WhiteLoverSpeicalPackSongView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.lovely_song_redpoint,
        skin_id = 1001003,
        outLineColor = Color.New(93 / 255,116 / 255,217 / 255,1)
    },
    [5] = {--悠然时光礼包
        viewName = "CherrySpeicalPackTimeView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.cherry_time_redpoint,
        skin_id = 1000603,
        outLineColor = Color.New(125 / 255,93 / 255,217 / 255,1)
    },
    [6] = {--夜樱礼包
        viewName = "CherrySpeicalPackNightView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.cherry_night_redpoint,
        skin_id = 1001103,
        outLineColor = Color.New(217 / 255,96 / 255,183 / 255,1)
    },
    [7] = {--逐浪
        viewName = "SummerSpeicalPackChasingWavesView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_chasing_waves,
        skin_id = 1001303,
        outLineColor = Color.New(72 / 255,132 / 255,232 / 255,1)
    }, 
    [8] = {--海边修行
        viewName = "SummerSpeicalPackSeasidePracticeView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_seaside_practice,
        skin_id = 1001402,
        outLineColor = Color.New(10 / 255,116 / 255,132 / 255,1)
    }, 
    [9] = {--特别直播
        viewName = "SummerSpeicalPackSpecialLiveView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_special_live,
        skin_id = 1001502,
        outLineColor = Color.New(122 / 255,28 / 255,177 / 255,1)
    }, 
    [10] = {--盛夏海风
        viewName = "SummerSpeicalPackMidsummerSeaBreezeView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_midsummer_seabreeze,
        skin_id = 1000904,
        outLineColor = Color.New(9 / 255,139 / 255,137 / 255,1)
    }, 
    [11] = {--酒杯和子弹
        viewName = "SpecialPackDrinkAndBulletView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_drink_and_bullet,
        skin_id = 1001603,
        outLineColor = Color.New(213 / 255,54 / 255,17 / 255,1)
    },
    [12] = {--十连券礼包
        viewName = "NewPoolGiftView",
        viewPath = "UIView/GiftPack",
        outLineColor = Color.New(234 / 255,67 / 255,94 / 255,1)
    },
    [13] = {--小仓奏 心跳三百迈
        viewName = "SpecialPackHeartJumpView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_heartjump_pop,
        skin_id = 1002102,
        outLineColor = Color.New(166 / 255,31 / 255,59 / 255,1)
    },
    [14] = {--九鬼 心如花火
        viewName = "SpecialPackHeartHotView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_hearthot_pop,
        skin_id = 1000403,
        outLineColor = Color.New(181 / 255,60 / 255,109 / 255,1)
    },
    [15] = {--五十岚 飚驰绯花
        viewName = "SpecialPackSprintFlowersView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_sprintflowers_pop,
        skin_id = 1000503,
        outLineColor = Color.New(64 / 255,107 / 255,29 / 255,1)
    },
    [16] = {--联动--千束
        viewName = "SpecialPackLyQianShuView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_qianshu,
        skin_id = 1001702,
        outLineColor = Color.New(193 / 255,50 / 255,44 / 255,1)
    },
    [17] = {--联动--泷奈
        viewName = "SpecialPackLyLongNaiView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_longnai,
        skin_id = 1001802,
        outLineColor = Color.New(14 / 255,95 / 255,146 / 255,1)
    },
    [18] = {--联动--瑞希
        viewName = "SpecialPackLyRuiXiView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_ruixi,
        skin_id = 1001902,
        outLineColor = Color.New(37 / 255,103 / 255,87 / 255,1)
    },
    [19] = {--联动--胡桃
        viewName = "SpecialPackLyHuTaoView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_hutao,
        skin_id = 1002002,
        outLineColor = Color.New(164 / 255,66 / 255,0 / 255,1)
    },
    [20] = {--清美礼包
        viewName = "SpecialPackNewGiftQMView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_qingmeiskin,
        skin_id = 1001002,
        outLineColor = Color.New(183 / 255,79 / 255,53 / 255,1)
    },
    [21] = {--环奈礼包
        viewName = "SpecialPackNewGiftHNView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_huannnaiskin,
        skin_id = 1002002,
        outLineColor = Color.New(182 / 255,57 / 255,83 / 255,1)
    },
    [22] = {--视听BGM
        viewName = "SpecialPackLyBgmView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_bgm,
        skin_id = nil,
        outLineColor = Color.New(22 / 255,113 / 255,171 / 255,1)
    },
    [23] = {--极速狂飙三合一礼包
        viewName = "SpecialPackSpeedFastView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_speedfast,
        outLineColor = Color.New(166 / 255,31 / 255,59 / 255,1)
    },
    [24] = {--天海汐月和原道雪
        viewName = "SpecialPackMichiyukiAndShiotsukiView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_michiyukiandshiotsuki,
        outLineColor = Color.New(10 / 255,116 / 255,132 / 255,1)
    },
    [25] = {--不破万圣节
        viewName = "SpecialPackLyDreamLandView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbg_dreamland,
        outLineColor = Color.New(53 / 255,66 / 255,131 / 255,1)
    },
    [26] = {--小仓奏万圣节
        viewName = "SpecialPackLyPurityView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_purity,
        outLineColor = Color.New(137 / 255,78 / 255,138 / 255,1)
    },
    [27] = {--三宅万圣节
        viewName = "SpecialPackLyCharmView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_charm,
        outLineColor = Color.New(153 / 255,25 / 255,26 / 255,1)
    },
    [28] = { --犬饲阳菜皮肤礼包
        viewName = "SpecialPackMagicGrilView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_magic_gril,
        outLineColor = Color.New(30 / 255,68 / 255,176 / 255,1)
    },
    [29] = { --橱窗中的士兵
        viewName = "SpecialPackMagicSoliderView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_win_solider,
        outLineColor = Color.New(97 / 255,45 / 255,26 / 255,1)
    },
    [30] = { --橱窗中的士兵
        viewName = "SpecialPackChristmasEveView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_christmaseve,
        outLineColor = Color.New(22 / 255,113 / 255,171 / 255,1)
    },
    [31] = { --澄澈之境
        viewName = "SpecialPackCrystalClearView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_crystalclear,
        outLineColor = Color.New(30 / 255,68 / 255,176 / 255,1)
    },
    [32] = { --花火映流年
        viewName = "SpecialPackBlissView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_bliss,
        outLineColor = Color.New(139 / 255,31 / 255,166 / 255,1)
    },
    [33] = {
        viewName = "SpecialPackWeddingDressView",
        viewPath = "UIView/GiftPack",
        local_red = PrefsKey.special_giftbag_weddingdress,
        outLineColor = Color.New(62 / 255,113 / 255,186 / 255,1)
    },
    [34] = {
        viewName = "SpecialPackYearRoundOldTimesView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYearRoundOldTimes",
        needCanvas = false,
        local_red = PrefsKey.special_old_times,
        outLineColor = Color.New(30 / 255,68 / 255,176 / 255,1)
    },
    [35] = {
        viewName = "SpecialPackYearRoundBuPoView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYearRoundBuPo",
        needCanvas = false,
        local_red = PrefsKey.special_year_round_BuPo,
        outLineColor = Color.New(65 / 255,79 / 255,141 / 255,1)
    },
    [36] = {
        viewName = "SpecialPackYearRoundXiaoCangZouView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYearRoundXiaoCangZou",
        needCanvas = false,
        local_red = PrefsKey.special_year_round_xiaocangzou,
        outLineColor = Color.New(92 / 255,61 / 255,153 / 255,1)
    },
    [37] = {
        viewName = "SpecialPackYearRoundAliceView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYearRoundAlice",
        needCanvas = false,
        local_red = PrefsKey.special_year_round_alice,
        outLineColor = Color.New(53 / 255,53 / 255,188 / 255,1)
    },
    --Mo聯動
    [38] = {
        viewName = "SpecialPackMoBaiHeView",
        viewPath = "UIView/GiftPack",
        prefabName = "PackStyleMoBaiHe",
        needCanvas = false,
        local_red = PrefsKey.mo_special_bag_baihe,
        outLineColor = Color.New(107 / 255,106 / 255,179 / 255,1)
    },
    [39] = {
        viewName = "SpecialPackMoLinQiView",
        viewPath = "UIView/GiftPack",
        prefabName = "PackStyleMoLinQi",
        needCanvas = false,
        local_red = PrefsKey.mo_special_bag_linqi,
        outLineColor = Color.New(91 / 255,122 / 255,133 / 255,1)
    },
    [40] = {
        viewName = "SpecialPackMoKeLuoAiView",
        viewPath = "UIView/GiftPack",
        prefabName = "PackStyleMoKeLuoAi",
        needCanvas = false,
        local_red = PrefsKey.mo_special_bag_keluoai,
        outLineColor = Color.New(220 / 255,84 / 255,110 / 255,1)
    },
    [41] = {
        viewName = "SpecialPackMoNuoAiErView",
        viewPath = "UIView/GiftPack",
        prefabName = "PackStyleMoNuoAiEr",
        needCanvas = false,
        local_red = PrefsKey.mo_special_bag_nuoaier,
        outLineColor = Color.New(89 / 255,100 / 255,179 / 255,1)
    },
    [42] = {
        viewName = "SpecialPackSpringGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSpringGiftPanel",
        needCanvas = false,
        local_red = PrefsKey.special_spring_gift_alice,
        outLineColor = Color.New(56 / 255,56 / 255,56 / 255,1)
    },
    [43] = {
        viewName = "SpecialPackMengMuView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackMengMu",
        needCanvas = false,
        local_red = PrefsKey.special_mengmu_alice,
        outLineColor = Color.New(124 / 255,58 / 255,32 / 255,1)
    },
    [44] = {
        viewName = "SpecialPackFengJianView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackFengJian",
        needCanvas = false,
        local_red = PrefsKey.special_fengjian_alice,
        outLineColor = Color.New(41 / 255,124 / 255,166 / 255,1)
    },
    [45] = {
        viewName = "SpecialPackWuYueView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackWuYue",
        needCanvas = false,
        local_red = PrefsKey.special_wuyue_alice,
        outLineColor = Color.New(179 / 255,71 / 255,89 / 255,1)
    },
    [46] = { --欢春BGM礼包
        viewName = "SpecialPackSpringBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSpringBgm",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_happyspring,
        outLineColor = Color.New(209 / 255,84 / 255,140 / 255,1)
    },
    [47] = { --小仓奏婚礼
        viewName = "SpecialPackKokuraWedView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackKokuraWedPanel",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_kokurawed,
        outLineColor = Color.New(208 / 255,71 / 255,82 / 255,1)
    },
    [49] = { --东方温泉
        viewName = "SpecialPackSpaTohoView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSpaTohoPanel",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_spatoho,
        outLineColor = Color.New(27 / 255,119 / 255,141 / 255,1)
    },
    [48] = { --阳菜新礼包
        viewName = "SpecialPackYangCaiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYangCaiPanel",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_yangcainew,
        outLineColor = Color.New(115 / 255,56 / 255,171 / 255,1)
    },

    [50] = { --礼包-艾尔茜-救赎象征
        viewName = "SpecialPackWestALXView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackWestALX",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_alx,
        outLineColor = Color.New(165 / 255,89 / 255,41 / 255,1)
    },
    [51] = { --礼包-白羽飞鸟-名为生命之物
        viewName = "SpecialPackWestBYView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackWestBY",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_by,
        outLineColor = Color.New(66 / 255,28 / 255,132 / 255,1)
    },
    [52] = { --礼包-天海汐月-亡者的礼仪
        viewName = "SpecialPackWestTHView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackWestTH",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_th,
        outLineColor = Color.New(99 / 255,44 / 255,115 / 255,1)
    },

    [53] = { --雾切响子-宁静的浅滩礼包
        viewName = "SpecialPackDrGiftWuQieView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDrGiftWuQie",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_wuqie,
        atlas_name = "atlas_specialpackdrgift",
        outLineColor = Color.New(64 / 255,99 / 255,168 / 255,1)
    },
    [54] = { --瑟蕾丝-沙之城的女王礼包
        viewName = "SpecialPackDrGiftSaileiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDrGiftSailei",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_sailei,
        atlas_name = "atlas_specialpackdrgift",
        outLineColor = Color.New(166 / 255,31 / 255,59 / 255,1)
    },
    [55] = { --江之岛盾子-派对时光礼包
        viewName = "SpecialPackDrGiftJiangDaoView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDrGiftJiangDao",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_jiangdao,
        atlas_name = "atlas_specialpackdrgift",
        outLineColor = Color.New(165 / 255,36 / 255,91 / 255,1)
    },
    [56] = { --苗木诚-海底世界礼包
        viewName = "SpecialPackDrGiftMiaoMuView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDrGiftMiaoMu",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_miaomu,
        atlas_name = "atlas_specialpackdrgift",
        outLineColor = Color.New(28 / 255,120 / 255,148 / 255,1)
    },
    [57] = { --盛夏视听礼包
        viewName = "SpecialPackSummerBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSummerBgm",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_summerbgm,
        outLineColor = Color.New(15 / 255,109 / 255,169 / 255,1)
    },

    [58] = { --礼包-如月璃纱-在日落海边
        viewName = "SpecialPackRuYueLishaSeaView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackRuYueLishaSea",
        needCanvas = false,
        local_red = PrefsKey.ruyuelisha_gift,
        outLineColor = Color.New(189 / 255,68 / 255,112 / 255,1)
    },
    [59] = { --礼包-艾尔茜-边缘境界之海
        viewName = "SpecialPackArxSeaView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackArxSea",
        needCanvas = false,
        local_red = PrefsKey.rrxsea_gift,
        outLineColor = Color.New(42 / 255,119 / 255,140 / 255,1)
    },
    [60] = { --礼包-小仓奏-砂糖味阳光
        viewName = "SpecialPackXczSeaView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackXczSea",
        needCanvas = false,
        local_red = PrefsKey.xczsea_gift,
        outLineColor = Color.New(179 / 255,71 / 255,89 / 255,1)
    },
    [61] = { --礼包-不破真昼-碧波浮梦
        viewName = "SpecialPackBuPoSeaView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackBuPoSea",
        needCanvas = false,
        local_red = PrefsKey.buposea_gift,
        outLineColor = Color.New(179 / 255,71 / 255,89 / 255,1)
    },
    [62] = { --礼包-秋枫视听专辑礼包
        viewName = "SpecialPackLakeBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackLakeBgm",
        needCanvas = false,
        local_red = PrefsKey.specialpack_lake,
        outLineColor = Color.New(166 / 255,52 / 255,18 / 255,1)
    },
    [63] = { --礼包-夏末以南 芽子礼包
        viewName = "SpecialPackYaZiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYaZi",
        needCanvas = false,
        local_red = PrefsKey.specialpack_yazi,
        outLineColor = Color.New(16 / 255,94 / 255,175 / 255,1)
    },
    [65] = { --礼包-冈部伦太郎-砂与浪的操控者
        viewName = "SgXZGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSgXZGift",
        needCanvas = false,
        local_red = PrefsKey.sg_xz_gift,
        outLineColor = Color.New(161 / 255,109 / 255,8 / 255,1)
    },
    [66] = { --礼包-牧濑红莉栖-海边的顷刻宁静
        viewName = "SgHLXGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSgHLXGift",
        needCanvas = false,
        local_red = PrefsKey.sg_hlx_gift,
        outLineColor = Color.New(168 / 255,40 / 255,61 / 255,1)
    },
    [67] = { --礼包-椎名真由理-璀璨夏日的嬉戏
        viewName = "SgZYLGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSgZYLGift",
        needCanvas = false,
        local_red = PrefsKey.sg_zyl_gift,
        outLineColor = Color.New(19 / 255,124 / 255,184 / 255,1)
    },
    [68] = { --礼包-阿万音铃羽-夏日战士，出击！
        viewName = "SgLYGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSgLYGift",
        needCanvas = false,
        local_red = PrefsKey.sg_ly_gift,
        outLineColor = Color.New(51 / 255,98 / 255,23 / 255,1)
    },
    [69] = { --赛博BGM礼包
        viewName = "SpecialPackSaiBoBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSaiBoBgm",
        needCanvas = false,
        local_red = PrefsKey.specialpack_saibobgm,
        outLineColor = Color.New(74 / 255,8 / 255,173 / 255,1)
    },
    [70] = { --森流歌礼包
        viewName = "SpecialPackSlgGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSlgGift",
        needCanvas = false,
        local_red = PrefsKey.specialpack_slggift,
        outLineColor = Color.New(73 / 255,62 / 255,77 / 255,1)
    },
    [71] = { --冷泉绘芽子礼包
        viewName = "SpecialPackLqGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackLqGift",
        needCanvas = false,
        local_red = PrefsKey.specialpack_lqggift,
        outLineColor = Color.New(69 / 255,110 / 255,174 / 255,1)
    },
    [72] = { --音无郁子礼包
        viewName = "SpecialPackYinWuView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYinWu",
        needCanvas = false,
        local_red = PrefsKey.specialpack_yinwu_gift,
        outLineColor = Color.New(115 / 255,28 / 255,148 / 255,1)
    },
    [73] = { --年货大作战
        viewName = "SpecialPackNewYearBattleView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackNewYearBattle",
        needCanvas = false,
        local_red = PrefsKey.specialpack_newyear_battle,
        outLineColor = Color.New(101 / 255,53 / 255,162 / 255,1)
    },
    [74] = { --蛇影梅尼亚
        viewName = "SpecialPackSnakeMeinyView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSnakeMeiny",
        needCanvas = false,
        local_red = PrefsKey.specialpack_snake_meiny,
        outLineColor = Color.New(33 / 255,43 / 255,41 / 255,1)
    },

    [75] = { --礼包-如月璃纱-霞樱春雨后
        viewName = "SpecialPackRuYueXiaYingView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackRuYueXiaYing",
        needCanvas = false,
        local_red = PrefsKey.specialpack_ruyue_xiaying,
        outLineColor = Color.New(190 / 255,55 / 255,143 / 255,1)
    },
    [76] = { --礼包-双子-夜伴河灯上
        viewName = "SpecialPackShuangZiYePangView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackShuangZiYePang",
        needCanvas = false,
        local_red = PrefsKey.specialpack_shuangzi_yepang,
        outLineColor = Color.New(176 / 255,66 / 255,137 / 255,1)
    },
    [77] = { --礼包-艾尔茜-幕间私语时
        viewName = "SpecialPackAiErQianView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAiErQian",
        needCanvas = false,
        local_red = PrefsKey.specialpack_AiErQian,
        outLineColor = Color.New(131 / 255,69 / 255,43 / 255,1)
    },
    [78] = { --礼包-萌木原葵-阳春绣繁华
        viewName = "SpecialPackMengMuXiuJingHuaView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackMengMuXiuJingHua",
        needCanvas = false,
        local_red = PrefsKey.specialpack_mengmu_xiujinghua,
        outLineColor = Color.New(217 / 255,122 / 255,72 / 255,1)
    },
    [79] = { --「狐物语」视听专辑礼包
        viewName = "SpecialPackHuWuYuBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackHuWuYu",
        needCanvas = false,
        local_red = PrefsKey.specialpack_hwy_bgm,
        outLineColor = Color.New(2 / 255,103 / 255,97 / 255,1)
    },
    [80] = { --礼包-荷花
        viewName = "SpecialPackLotusView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackLotusPanel",
        needCanvas = false,
        local_red = PrefsKey.special_spring_gift_alice,
        outLineColor = Color.New(39 / 255,106 / 255,131 / 255,1)
    },
    [81] = { --礼包-AK 1
        viewName = "SpecialPackChiMuView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackChiMu",
        needCanvas = false,
        local_red = PrefsKey.specialpack_chimu,
        outLineColor = Color.New(40 / 255,63 / 255,72 / 255,1)
    },
    [82] = { --礼包-AK 1
        viewName = "SpecialPackJiuSiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackJiuSi",
        needCanvas = false,
        local_red = PrefsKey.specialpack_jiusi,
        outLineColor = Color.New(115 / 255,13 / 255,21 / 255,1)
    },
    [83] = { --礼包-AK 1
        viewName = "SpecialPackTianGuiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackTianGui",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tiangui,
        outLineColor = Color.New(43 / 255,65 / 255,91 / 255,1)
    },
    [84] = { --礼包-AK 1
        viewName = "SpecialPackYuanTianView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYuanTian",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tiangui,
        outLineColor = Color.New(90 / 255,62 / 255,23 / 255,1)
    },
    [85] = { --礼包-不破真昼-向那青空许誓
        viewName = "SpecialPackBuPoSPView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackBuPoSP",
        needCanvas = false,
        local_red = PrefsKey.specialpack_BuPoSp,
        outLineColor = Color.New(29 / 255,126 / 255,205 / 255,1)
    },
    [86] = { --AK场景
        viewName = "SpecialPackAKSceneView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAKScene",
        needCanvas = false,
        local_red = PrefsKey.specialpack_akgift_bgm,
        outLineColor = Color.New(166 / 255,52 / 255,18 / 255,1)
    },
    [87] = { --吸血鬼SP
        viewName = "SpecialPackAurospView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAurosp",
        needCanvas = false,
        local_red = PrefsKey.specialpack_aurosp,
        outLineColor = Color.New(33 / 255,43 / 255,41 / 255,1)
    },
    [88] = { --深濑爱丽丝SP礼包
        viewName = "SpecialPackAlsSpGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAlsSpGift",
        needCanvas = false,
        local_red = PrefsKey.specialpack_alsspgift,
        outLineColor = Color.New(61 / 255,105 / 255,168 / 255,1)
    },
    [89] = { --赛前的目光(银)
        viewName = "SpecialPackYinView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYin",
        needCanvas = false,
        local_red = PrefsKey.specialpack_yin_gift,
        outLineColor = Color.New(77 / 255,115 / 255,191 / 255,1)
    },
    [90] = { --盛绽娇娥(翡月)
        viewName = "SpecialPackFeiYueView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackFeiYue",
        needCanvas = false,
        local_red = PrefsKey.specialpack_feiyue_gift,
        outLineColor = Color.New(83 / 255,115 / 255,20 / 255,1)
    },

    [91] = { --OL洛蕾莱
        viewName = "SpecialPackOLLuoleilaiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOLLuoleilai",
        needCanvas = false,
        local_red = PrefsKey.specialPack_OL_luoleilai,
        outLineColor = Color.New(67 / 255,71 / 255,134 / 255,1)
    },
    [98] = { --OL森流
        viewName = "SpecialPackOLSenliugeView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOLSenliuge",
        needCanvas = false,
        local_red = PrefsKey.specialPack_OL_senliuge,
        outLineColor = Color.New(59 / 255,71 / 255,109 / 255,1)
    },
    [99] = { --OL风间
        viewName = "SpecialPackOLFengjianView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOLFengjian",
        needCanvas = false,
        local_red = PrefsKey.specialPack_OL_fengjian,
        outLineColor = Color.New(86 / 255,82 / 255,138 / 255,1)
    },

    [92] = { --OV--雅儿贝德
        viewName = "SpecialPackOvYaberView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOvYaber",
        needCanvas = false,
        local_red = PrefsKey.special_pack_ov_yaber,
        outLineColor = Color.New(19 / 255,63 / 255,140 / 255,1)
    },
    [93] = { --OV--娜贝
        viewName = "SpecialPackOvNablaerView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOvNablaer",
        needCanvas = false,
        local_red = PrefsKey.special_pack_ov_nablaer,
        outLineColor = Color.New(5 / 255,52 / 255,161 / 255,1)
    },
    [94] = { --OV--夏提雅
        viewName = "SpecialPackOvXatierView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOvXatier",
        needCanvas = false,
        local_red = PrefsKey.special_pack_ov_xatier,
        outLineColor = Color.New(113 / 255,15 / 255,22 / 255,1)
    },
    [95] = { --OV--老骨
        viewName = "SpecialPackOvAnziView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOvAnzi",
        needCanvas = false,
        local_red = PrefsKey.special_pack_ov_anzi,
        outLineColor = Color.New(112 / 255,15 / 255,22 / 255,1)
    },

    [96] = { --OV--BGM
        viewName = "SpecialPackOvBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackOvBgm",
        needCanvas = false,
        local_red = PrefsKey.specialpack_ovbgm,
        outLineColor = Color.New(44 / 255,0 / 255,117 / 255,1)
    },

    [100] = { --3.5周年银泳装礼包
        viewName = "SpecialPackYinSwimView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYinSwim",
        needCanvas = false,
        local_red = PrefsKey.specialpack_yin_swim,
        outLineColor = Color.New(211 / 255,86 / 255,142 / 255,1)
    },
    [101] = { --3.5周年阳菜泳装礼包
        viewName = "SpecialPackYangCaiSwimView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYangCaiSwim",
        needCanvas = false,
        local_red = PrefsKey.specialpack_yangcai_swim,
        outLineColor = Color.New(35 / 255,148 / 255,202 / 255,1)
    },
    [102] = { --3.5周年薇乐泳装礼包
        viewName = "SpecialPackWeiLeSwimView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackWeiLeSwim",
        needCanvas = false,
        local_red = PrefsKey.specialpack_weile_swim,
        outLineColor = Color.New(31 / 255,179 / 255,176 / 255,1)
    },
    [103] = {
        viewName = "SpecialPackSummerBeachView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSummerBeachPanel",
        needCanvas = false,
        local_red = PrefsKey.special_summer_beach,
        outLineColor = Color.New(38 / 255,113 / 255,128 / 255,1)
    },
    [104] = {
        viewName = "SpecialPackExoticBYFNView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackExoticBYFN",
        needCanvas = false,
        local_red = PrefsKey.special_exotic_byfn,
        outLineColor = Color.New(45 / 255,100 / 255,179 / 255,1)
    },
    [105] = {
        viewName = "SpecialPackExoticXGLView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackExoticXGL",
        needCanvas = false,
        local_red = PrefsKey.special_exotic_xgl,
        outLineColor = Color.New(45 / 255,100 / 255,179 / 255,1)
    },
    [106] = {
        viewName = "SpecialPackExoticALView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackExoticAL",
        needCanvas = false,
        local_red = PrefsKey.special_exotic_al,
        outLineColor = Color.New(37 / 255,98 / 255,107 / 255,1)
    },

    [107] = {
        viewName = "SpecialPackBunnyArxView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackBunnyArx",
        needCanvas = false,
        local_red = PrefsKey.specialpack_bunny_arx,
        outLineColor = Color.New(121 / 255,55 / 255,86 / 255,1)
    },
    [108] = {
        viewName = "SpecialPackBunnyCxlView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackBunnyCxl",
        needCanvas = false,
        local_red = PrefsKey.specialpack_bunny_cxl,
        outLineColor = Color.New(70 / 255,41 / 255,94 / 255,1)
    },
    [109] = {
        viewName = "SpecialPackBunnyBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackBunnyBgm",
        needCanvas = false,
        local_red = PrefsKey.specialpack_bunny_bgm,
        outLineColor = Color.New(44 / 255,0 / 255,117 / 255,1)
    },
    [110] = {
        viewName = "SpecialPackSelfSelecedCardPoolView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSelfSelecedCardPool",
        needCanvas = false,
        local_red = PrefsKey.specialpack_selfselected_cardpool,
        outLineColor = Color.New(45 / 255,100 / 255,179 / 255,1)
    },
    [111] = {
        viewName = "SpecialPackSelfSelecedSkinView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSelfSelecedSkinPanel",
        needCanvas = false,
        local_red = PrefsKey.specialpack_selfselected_skin,
        outLineColor = Color.New(167 / 255,74 / 255,167 / 255,1)
    },
    [112] = {
        viewName = "SpecialPackHalloweenSlfnView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackHalloweenSlfn",
        needCanvas = false,
        local_red = PrefsKey.SpecialPack_Halloween_Slfn,
        outLineColor = Color.New(56 / 255,53 / 255,106 / 255,1)
    },
    [113] = {
        viewName = "SpecialPackHalloweenLllView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackHalloweenLll",
        needCanvas = false,
        local_red = PrefsKey.SpecialPack_Halloween_Lll,
        outLineColor = Color.New(49 / 255,66 / 255,98 / 255,1)
    },
    [114] = {
        viewName = "SpecialPackJdView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackJd",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_jd,
        outLineColor = Color.New(159 / 255,206 / 255,74 / 255,1)
    },

    [115] = {
        viewName = "SpecialPackYHView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYH",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_gh_yh,
        outLineColor = Color.New(128 / 255,77 / 255,60 / 255,1)
    },
    [116] = {
        viewName = "SpecialPackENView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackEN",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_gh_en,
        outLineColor = Color.New(155 / 255,78 / 255,196 / 255,1)
    },
    [117] = {
        viewName = "SpecialPackSJView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSJ",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_gh_sj,
        outLineColor = Color.New(41 / 255,133 / 255,204 / 255,1)
    },
    [118] = {
        viewName = "SpecialPackSYView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSY",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_gh_sy,
        outLineColor = Color.New(105 / 255,144 / 255,33 / 255,1)
    },
    [119] = {
        viewName = "SpecialPackWYView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackWY",
        needCanvas = false,
        local_red = PrefsKey.special_giftbag_gh_wy,
        outLineColor = Color.New(230 / 255,115 / 255,130 / 255,1)
    },
    [123] = {
        viewName = "SpecialPackYWSPView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYWSP",
        needCanvas = false,
        local_red = PrefsKey.specialpack_ywsp,
        outLineColor = Color.New(181 / 255,77 / 255,189 / 255,1)
    },
    [125] = {
        viewName = "SpecialPackLoveBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackLoveBgm",
        needCanvas = false,
        local_red = PrefsKey.specialpack_lovebgm,
        outLineColor = Color.New(126 / 255,126 / 255,255 / 255,1)
    },
    [124] = {
        viewName = "SpecialPackYZSPView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYZSP",
        needCanvas = false,
        local_red = PrefsKey.specialpack_yzsp,
        outLineColor = Color.New(29 / 255,85 / 255,115 / 255,1)
    },
    [126] = {
        viewName = "SpecialPackJgNewYearView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackJgNewYear",
        needCanvas = false,
        local_red = PrefsKey.specialpack_jgnewyear,
        outLineColor = Color.New(210 / 255,59 / 255,39 / 255,1)
    },
    [127] = {
        viewName = "SpecialPackFyNewYearView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackFyNewYear",
        needCanvas = false,
        local_red = PrefsKey.specialpack_fynewyear,
        outLineColor = Color.New(64 / 255,128 / 255,96 / 255,1)
    },

    [128] = {
        viewName = "SpecialPackAiLaSpGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAiLaSpGift",
        needCanvas = false,
        local_red = PrefsKey.specialpack_ailaspgift,
        outLineColor = Color.New(47 / 255,53 / 255,98 / 255,1)
    },
    [129] = {
        viewName = "SpecialPackHyzSpGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackHyzSpGift",
        needCanvas = false,
        local_red = PrefsKey.specialpack_hyzspgift,
        outLineColor = Color.New(39 / 255,106 / 255,174 / 255,1)
    },
    [130] = {
        viewName = "SpecialPackBpmxGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackBpmxGift",
        needCanvas = false,
        local_red = PrefsKey.specialpack_bpmxspgift,
        outLineColor = Color.New(29 / 255,126 / 255,203 / 255,1)
    },
    [131] = {
        viewName = "SpecialPackKcyhGiftView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackKcyhGift",
        needCanvas = false,
        local_red = PrefsKey.specialpack_kcyhgift,
        outLineColor = Color.New(113 / 255,83 / 255,180 / 255,1)
    },

    [132] = {
        viewName = "SpecialPackSpaBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSpaBgm",
        needCanvas = false,
        local_red = PrefsKey.specialpack_spabgm,
        outLineColor = Color.New(56 / 255,160 / 255,161 / 255,1)
    },

    [133] = {
        viewName = "SpecialPackDalKsView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDalKs",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_133,
        outLineColor = Color.New(112 / 255,50 / 255,66 / 255,1)
    },
    [134] = {
        viewName = "SpecialPackDalSsxView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDalSsx",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_134,
        outLineColor = Color.New(76 / 255,40 / 255,110 / 255,1)
    },
    [135] = {
        viewName = "SpecialPackDalZzView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDalZz",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_135,
        outLineColor = Color.New(43 / 255,68 / 255,105 / 255,1)
    },
    [136] = {
        viewName = "SpecialPackDalQlView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDalQl",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_136,
        outLineColor = Color.New(166 / 255,64 / 255,83 / 255,1)
    },
    [137] = {
        viewName = "SpecialPackRylsSpView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackRylsSp",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_137,
        outLineColor = Color.New(15 / 255,90 / 255,114 / 255,1)
    },
    [138] = {--小仓奏 心跳三百迈
        viewName = "SpecialPackHeartJumpView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackHeartJump",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_138,
        outLineColor = Color.New(166 / 255,31 / 255,59 / 255,1)
    },
    [139] = {--PP
        viewName = "SpecialPackPPView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackPP",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_139,
        outLineColor = Color.New(232 / 255,75 / 255,38 / 255,1)
    },
    [140] = { --监狱BGM礼包
        viewName = "SpecialPackPrisonBgmView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackPrisonBgm",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_140,
        outLineColor = Color.New(41 / 255,48 / 255,104 / 255,1)
    },
    [141] = {
        viewName = "SpecialPackPrisonMnyView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackPrisonMny",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_141,
        outLineColor = Color.New(188 / 255,59 / 255,107 / 255,1)
    },
    [142] = {
        viewName = "SpecialPackPrisonXwnView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackPrisonXwn",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_142,
        outLineColor = Color.New(24 / 255,75 / 255,72 / 255,1)
    },
    [143] = {
        viewName = "SpecialPackPrisonMlyView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackPrisonMly",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_143,
        outLineColor = Color.New(33 / 255,59 / 255,138 / 255,1)
    },

    [145] = {
        viewName = "SpecialPackPPXcz",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackPPXcz",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_145,
        outLineColor = Color.New(165 / 255,82 / 255,21 / 255,1)
    },
    [146] = {
        viewName = "SpecialPackPPHyz",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackPPHyz",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_146,
        outLineColor = Color.New(49 / 255,95 / 255,140 / 255,1)
    },
    [147] = {
        viewName = "SpecialPackCxlShiningView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackCxlShining",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_147,
        outLineColor = Color.New(161 / 255,74 / 255,189 / 255,1)
    },
    [148] = {
        viewName = "SpecialPackQxSpView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackQxSp",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_148,
        outLineColor = Color.New(103 / 255,155 / 255,129 / 255,255 / 255)
    },
    [150] = {
        viewName = "SpecialPackYhzView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackYhz",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_150,
        outLineColor = Color.New(78 / 255,62 / 255,158 / 255,255 / 255)
    },
    [149] = {
        viewName = "SpecialPackSlfnSpView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSlfnSp",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_149,
        outLineColor = Color.New(205 / 255,99 / 255,85 / 255,255 / 255)
    },
    [153] = {
        viewName = "SpecialPackStarView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackStarPanel",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_153,
        outLineColor = Color.New(67 / 255,73 / 255,98 / 255,1)
    },
    [154] = {
        viewName = "SpecialFourFiveSelecedCardPoolView",
        viewPath = "UIView/DrawFourFiveSelect",
        prefabName = "SpecialFourFiveSelecedCardPool",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_154,
        outLineColor = Color.New(45 / 255,100 / 255,179 / 255,1)
    },
    [155] = {
        viewName = "SpecialFourFiveSelecedSkinView",
        viewPath = "UIView/DrawFourFiveSelect",
        prefabName = "SpecialFourFiveSelecedSkinPanel",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_155,
        outLineColor = Color.New(118 / 255,99 / 255,217 / 255,1)
    },
    [156] = {
        viewName = "SpecialPackAnniLqyView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAnniLqy",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_156,
        outLineColor = Color.New(38 / 255,122 / 255,153 / 255,255 / 255)
    },
    [157] = {
        viewName = "SpecialPackAnniLllView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAnniLll",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_157,
        outLineColor = Color.New(60 / 255,6 / 255,96 / 255,255 / 255)
    },
    [158] = {
        viewName = "SpecialPackAnniXwnView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackAnniXwn",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_158,
        outLineColor = Color.New(128 / 255,74 / 255,182 / 255,255 / 255)
    },
    [159] = {
        viewName = "SpecialPackQiangWeiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackQiangWeiPanel",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_159,
        outLineColor = Color.New(35 / 255,46 / 255,125 / 255,255 / 255)
    },
    [160] = {
        viewName = "SpecialPackNurseYxnView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackNurseYxn",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_160,
        outLineColor = Color.New(35 / 255,35 / 255,194 / 255,255 / 255)
    },
    [162] = {
        viewName = "SpecialPackNurseCxlView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackNurseCxl",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_162,
        outLineColor = Color.New(53 / 255,0 / 255,151 / 255,255 / 255)
    },
    [161] = {
        viewName = "SpecialPackNurseBjlyView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackNurseBjly",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_161,
        outLineColor = Color.New(190 / 255,60 / 255,106 / 255,255 / 255)
    },
    [163] = {
        viewName = "SpecialPackSzSpSwimView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackSzSpSwim",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_163,
        outLineColor = Color.New(0 / 255,91 / 255,162 / 255,255 / 255)
    },
    [165] = {
        viewName = "SpecailPackMzView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecailPackMz",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_165,
        outLineColor = Color.New(132 / 255,1 / 255,2 / 255,255 / 255)
    },
    [166] = {
        viewName = "SpecailPackYnView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecailPackYn",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_166,
        outLineColor = Color.New(129 / 255,1 / 255,2 / 255,255 / 255)
    },
    [167] = {
        viewName = "SpecailPackQllView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecailPackQll",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_167,
        outLineColor = Color.New(131 / 255,1 / 255,1 / 255,255 / 255)
    },
    [168] = {
        viewName = "SpecailPackLlxView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecailPackLlx",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_168,
        outLineColor = Color.New(131 / 255,1 / 255,1 / 255,255 / 255)
    },
    [164] = {
        viewName = "SpecialPackDkshEffView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackDkshEff",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_164,
        outLineColor = Color.New(16 / 255,36 / 255,90 / 255,1)
    },
    [169] = {
        viewName = "SpecialPackCasinoView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackCasino",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_169,
        outLineColor = Color.New(143 / 255,13 / 255,0 / 255,1)
    },
    [171] = {
        viewName = "SpecialPackHyzSpS5View",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackHyzSpS5",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_171,
        outLineColor = Color.New(2 / 255,90 / 255,161 / 255,255 / 255)
    },
    [172] = {
        viewName = "SpecialPackKaijiView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackKaiji",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_172,
        outLineColor = Color.New(19 / 255,117 / 255,164 / 255,255 / 255)
    },

    [173] = {
        viewName = "SpecialPackLiveClView",
        viewPath = "UIView/GiftPack",
        prefabName = "SpecialPackLiveCl",
        needCanvas = false,
        local_red = PrefsKey.specialpack_tabkey_173,
        outLineColor = Color.New(14 / 255,88 / 255,119 / 255,255 / 255)
    },

    [10000] = { --异世界集章卡
        viewName = "AnotherWorldStampView",
        viewPath = "UIView/Activity/AnotherWorld",
        prefabName = "AnotherWorldStampPanel",
        needCanvas = false,
        local_red = PrefsKey.another_world_stamp_val,
        outLineColor = Color.New(179 / 255,48 / 255,92 / 255,1)
    },
}

Configuration.special_pack_config  = viewConfig

function M:ctor()
    self.isCreateView = false;
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tab:SetActive(false)
    for _, go in ipairs(uiElemsBinder.style_list) do
        go:SetActive(false)
    end
    self.tab_list_view = SimpleListView.new(uiElemsBinder.gridList, uiElemsBinder.tab, self.OnInitTab, self.OnUpdateTab, self)
    ---@type PayModel
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    ---@type ResourceLoadModel
    self.resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
end

function M:OnShow(is_from_shop,showType,detailSkinId,isForceShowConfig)
    self.timerTable = TimerTable.new()
    self.is_from_shop = is_from_shop
    self.showType = showType
    self.detailSkinId = detailSkinId
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    activityModel:specialBag()
    self.payModel:getExchangeRate()
    --默认选择第一个
    self.select_tab_idx = 1
    self.curSelectBagType = 1
    self.scroll_to = showType
    self.isForceShowConfig = isForceShowConfig
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewFeatured)
    self:OnSpecialBag();
    CommonHelper.GameFlowLog("aciton_featured_display")
end

function M:CheckDefaultOpenTag()
    self.select_tab_idx = 1; 
    if self.special_pack_datas ~= nil then
        for k,v in pairs(self.special_pack_datas) do
            if self.showType == nil then
                if v.bagType == EnumDefine.SpecialPackType.NewPoolGift then
                    self.curSelectBagType = v.bagType
                    break
                elseif v.bagType == EnumDefine.SpecialPackType.FirstPay then
                    if v.state ~= 3 then
                        self.curSelectBagType = v.bagType
                        break
                    end
                elseif v.bagType == EnumDefine.SpecialPackType.VipPay then
                    self.curSelectBagType = v.bagType
                end
            elseif self.showType == v.bagType then
                self.curSelectBagType = v.bagType
            end
        end
    end
    self:SetCurSelectIdx()
end

function M:SetCurSelectIdx()
    for i,v in pairs(self.special_pack_datas) do
        if v.bagType == self.curSelectBagType then
            self.select_tab_idx = i
        end
    end
    self.uiElemsBinder.koreanRuleNode:SetActive(false)
    if CommonHelper.IsShowKoreanBuyRule() then
        if self.curSelectBagType == EnumDefine.SpecialPackType.NewGiftQM or self.curSelectBagType == EnumDefine.SpecialPackType.NewGiftHN then
            self.uiElemsBinder.koreanRuleNode:SetActive(true)
        end
    end
end

function M:FilterForceShowSpecialPack(datas)
    local list = {};
    for i, v in pairs(datas) do
        if  forceShowSpackIDs[v.bagType] == true then
            table.insert(list, v)
        end
    end
    return list
end

function M:CreatViews( ... )
    if self.isCreateView == false then
        self.isCreateView = true;
        local datas = self.activityModel:GetSpecialPacksClient(viewConfig)
        if self.isForceShowConfig == true then
            datas = self:FilterForceShowSpecialPack(datas)
        end
        if datas == nil then
            return
        end

        self.child_views = {};
        self.special_pack_datas = datas;
        local containsVIP = false;
        for k,v in pairs(self.special_pack_datas) do

            if v.bagType ~= EnumDefine.SpecialPackType.FirstPay and viewConfig[v.bagType] ~= nil then
               self:InitChildView(v);
            end
            if v.bagType == EnumDefine.SpecialPackType.VipPay then
                containsVIP = true;
            end
            if self.showType == v.bagType and self.detailSkinId ~= nil then
                self.child_views[v.bagType]:SetDefaultIndex(self.detailSkinId)
                self.detailSkinId = nil
            end
        end
        if containsVIP then
            self:CheckDefaultOpenTag();
        end
    else
        local datas = self.activityModel:GetSpecialPacksClient(viewConfig)
        if self.isForceShowConfig == true then
            datas = self:FilterForceShowSpecialPack(datas)
        end
        if datas == nil then
            return
        end
        self.special_pack_datas = datas;
        local data = self:GetSpecialPackDataBtBagType(self.curSelectBagType)
        if data == nil then--活动已消失 重新选择
            self.showType = nil
            if self.child_views[self.curSelectBagType] then
                self.child_views[self.curSelectBagType]:Close();
            end
            self:CheckDefaultOpenTag();
            self.scroll_to = self.curSelectBagType
        else
            self:OnClickTab(nil,{data=data});
        end
    end
end

function M:InitChildView(data)
    local parent = self.ViewGo.transform;
    if viewConfig[data.bagType].prefabName ~= nil then
        parent = self.uiElemsBinder.Content;
    end

    self.child_views[data.bagType] = self:CreateChildView(parent,
            viewConfig[data.bagType],
            self.uiElemsBinder.style_list[data.bagType]
    );
    self.child_views[data.bagType]:SetPackData(data);
end

--刷新的时候改页签负责的功能可能沉底或者消失了，这时候默认选择第一个就好了
function M:CheckCurSelectState()
    local newDatas = self.activityModel:GetSpecialPacksClient(viewConfig)
    if self.isForceShowConfig == true then
        newDatas = self:FilterForceShowSpecialPack(newDatas)
    end
    if newDatas == nil then
        return
    end
    local isNeedSelectFirst = false
    for i,v in pairs(newDatas) do
        if v.bagType == self.curSelectBagType and v.expiredAt > 0 then
            isNeedSelectFirst = true
        end
    end
    if isNeedSelectFirst then
        self.select_tab_idx = 1
        self.special_pack_datas = newDatas
        self:SetCurSelectIdx()
        self.tab_list_view:ScrollTo(self.select_tab_idx)
        for _, go in ipairs(self.uiElemsBinder.style_list) do
            go:SetActive(false)
        end
        self:UpdateSpecialPack()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.mask, self.OnClickClose)

    self.type12Binder = CommonHelper.GetUIElemBinder(uiElemsBinder.style_list[12])
    local packStyleGo = uiElemsBinder.style_list[1]
    local packStyleBinder = CommonHelper.GetUIElemBinder(packStyleGo)
    UITools.AddSelfButtonClick(self, packStyleBinder.btnGet, self.OnClickBtnGet)
    UITools.AddSelfButtonClick(self, packStyleBinder.btnGo, self.OnClickBtnGo)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnCheckSpecialBag)
    Event.AddSelfListener(self, NetEvt.receiveSpecial, self.OnReceiveSpecial)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPaySuccess)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
    Event.AddSelfListener(self, InternalEvt.refresh_newpoolgift, self.OnRefershNewPoolGift)
    Event.AddSelfListener(self, InternalEvt.refresh_local_special_redpoint, self.OnRedPointRefresh)

    uiElemsBinder.koreanRuleText.fnOnHrefClick = function(funName,paramStr)
        CommonHelper.ShowStoveRuleAlert();
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.isCreateView = false;
    self.showType = nil;
    Event.Brocast(InternalEvt.specialBagRedpoint);
    Event.Brocast(InternalEvt.newbieAreaAnimationPlay)
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickBtnGet()
    local data = self.special_pack_datas[self.select_tab_idx]
    if data == nil then
        return
    end
    self.activityModel:receiveSpecial(data.bagType)
end

function M:OnClickBtnGo()
    CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
    if self.is_from_shop then
        self:Close()
    end
end

function M:ClearVipRedPoint( data )
    local state = csharp.CryptoPrefs.GetInt("vip_redpoint", 0);
    if state == 1 then
        csharp.CryptoPrefs.SetInt("vip_redpoint", 0);
        csharp.CryptoPrefs.SetString("vip_expert",tostring(data.expiredAt));
        self.tab_list_view:UpdateListData(self.special_pack_datas)
    end
end

function M:GetSpecialPackDataBtBagType(bagType)
    local data
    for i,v in pairs(self.special_pack_datas or {}) do
        if v.bagType == bagType then
            data = v
            break
        end
    end
    return data
end

function M:OnRefresh(is_from_shop,showType,detailSkinId)
    self.is_from_shop = is_from_shop
    self.showType = showType
    self.detailSkinId = detailSkinId
    self.scroll_to = showType
    self:CheckDefaultOpenTag()
    self.activityModel:specialBag()
end

function M:OnClickTab(go, item_info)
    self.curSelectBagType = item_info.data.bagType
    self:SetCurSelectIdx()
    local data = self:GetSpecialPackDataBtBagType(self.curSelectBagType)
    if data ~= nil then
        self.type12Binder.animator:Update(9)
        self.tab_list_view:ReloadDatas()
        for k,v in pairs(self.special_pack_datas) do
            if v.bagType ~= self.curSelectBagType then
                if v.bagType == EnumDefine.SpecialPackType.FirstPay then
                    self.uiElemsBinder.style_list[1]:SetActive(false);
                    self.uiElemsBinder.bg:SetActive(false);
                else
                    if self.child_views[v.bagType] then
                        self.child_views[v.bagType]:Close();
                    end
                end
            end
        end
        self:UpdateSelectPack()
        if data.bagType == EnumDefine.SpecialPackType.VipPay then
            self:ClearVipRedPoint(data);
        end
        --埋点
        local cfg = viewConfig[data.bagType]
        if cfg and cfg.skin_id then
            CommonHelper.GameFlowLog("feature_specialpack2_tab_click",nil,nil,cfg.skin_id)
        elseif data.bagType == EnumDefine.SpecialPackType.NewPoolGift then
            CommonHelper.GameFlowLog("tendrawtoken_banner_click")
        elseif data.bagType == EnumDefine.SpecialPackType.HuWuYuBgmGift then
            CommonHelper.GameFlowLog("feature_BGMpack_tab_click",nil,nil,25010)
        end
    end
end

function M:OnInitTab(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTab, item_info)
end

function M:OnUpdateTab(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if self.curSelectBagType == data.bagType then
        elemsBinder.normal:SetActive(false)
    else
        elemsBinder.normal:SetActive(true)
    end

    local cfg = viewConfig[data.bagType]
    if cfg and cfg.outLineColor then
        FunctionUtil.SetOutLineColor(elemsBinder.outline,cfg.outLineColor)
    else
        FunctionUtil.SetOutLineColor(elemsBinder.outline,Color.New(9/255 ,113/255,186/255,1))
    end
    elemsBinder.name_txt.text = i18NStr["SPECIAL_PACK_NAME_"..data.bagType]
    local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.SpecialPack, "specialpack_tab_"..data.bagType);
    elemsBinder.bg.sprite = sprite;
    elemsBinder.normalBg.sprite = sprite;
    if data.bagType == EnumDefine.SpecialPackType.DreamLand
            or data.bagType == EnumDefine.SpecialPackType.WuYueNew
            or data.bagType == EnumDefine.SpecialPackType.SeasidePractice
            or data.bagType == EnumDefine.SpecialPackType.KoKuraWed
            or data.bagType == EnumDefine.SpecialPackType.OldTimes
            or data.bagType == EnumDefine.SpecialPackType.ArxSea
            or data.bagType == EnumDefine.SpecialPackType.ChiMuGift
            or data.bagType == EnumDefine.SpecialPackType.AuroSp
            or data.bagType == EnumDefine.SpecialPackType.OLFengjian
            or data.bagType == EnumDefine.SpecialPackType.YinSwimGift
            or data.bagType == EnumDefine.SpecialPackType.YangCaiSwimGift
            or data.bagType == EnumDefine.SpecialPackType.YinWuSp
    then

        elemsBinder.skinLevelFlag.gameObject:SetActive(true)
    else
        elemsBinder.skinLevelFlag.gameObject:SetActive(false)
    end
    if data.bagType ==EnumDefine.SpecialPackType.HuWuYuBgmGift then
        elemsBinder.limitFlag.gameObject:SetActive(true)
    else
        elemsBinder.limitFlag.gameObject:SetActive(false)
    end


    if data.bagType == EnumDefine.SpecialPackType.VipPay then
        local red = csharp.CryptoPrefs.GetInt("vip_redpoint", 0);
        if red == 1 and self.activityModel:IsVip()==false then
            elemsBinder.newTag:SetActive(true);
        else
            elemsBinder.newTag:SetActive(false);
        end
    elseif data.bagType == EnumDefine.SpecialPackType.NewPoolGift then
        local playerModel=GameModules.ModelMgr:GetModel(EModelType.Player);
        local state = csharp.PlayerPrefs.GetInt(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_red_point, 0)
        elemsBinder.newTag:SetActive(state==1)
    elseif data.bagType ==  EnumDefine.SpecialPackType.FirstPay then
        elemsBinder.newTag:SetActive(data.state == 2)
    else
        local cfg = viewConfig[data.bagType]
        if cfg and cfg.local_red then
            local has_new = csharp.CryptoPrefs.GetInt(cfg.local_red, 0) == 0
            if data.bagType == EnumDefine.SpecialPackType.OptionalRole then
                has_new = has_new and data.optionalPool and data.optionalPool.isStart == false;
            elseif data.bagType == EnumDefine.SpecialPackType.OptionalSkin
                or data.bagType == EnumDefine.SpecialPackType.FourFiveSelectedSkin then
                has_new = has_new and data.optionalSkin and data.optionalSkin.isStart == false;
            end
            elemsBinder.newTag:SetActive(has_new)
        else
            elemsBinder.newTag:SetActive(false)
        end
    end
end

function M:OnClickAwardIcon(go, item_data)
    UIHelper.ShowView(UIViewDef.ItemTips, item_data, go.transform.position)
end

function M:UpdateSelectPack()
    --local data = self.special_pack_datas[self.select_tab_idx]
    local data = self:GetSpecialPackDataBtBagType(self.curSelectBagType)
    if data == nil then--活动已消失 重新选择
        if self.child_views[self.curSelectBagType] then
            self.child_views[self.curSelectBagType]:Close();
        end
        self.showType = nil;
        self:CheckDefaultOpenTag();
        data = self:GetSpecialPackDataBtBagType(self.curSelectBagType)
    end
    if data and data.bagType == EnumDefine.SpecialPackType.FirstPay then
        self.uiElemsBinder.style_list[1]:SetActive(true);
        self.uiElemsBinder.bg:SetActive(true);
        local uiElemsBinder = self.uiElemsBinder
        local packStyleGo = uiElemsBinder.style_list[1]
        packStyleGo:SetActive(true)
        local packStyleBinder = CommonHelper.GetUIElemBinder(packStyleGo)
        local award_list = packStyleBinder.award_list
        for _, item_data in ipairs(data.itemList) do
            local awardGo = award_list[_]
            local awardBinder = CommonHelper.GetUIElemBinder(awardGo)
            local cfg_item = Configuration.item_config[item_data.itemID]
            awardBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
            UITools.RemoveSelfClickHandle(self, awardBinder.icon.gameObject)
            UITools.AddSelfClickHandle(self, awardBinder.icon.gameObject, self.OnClickAwardIcon, item_data)
            awardBinder.nameTxt.text =  cfg_item.name
            if awardBinder.numTxt ~= nil then
                awardBinder.numTxt.text = item_data.num
            end
        end
        for idx = #data.itemList + 1, 3 do
            award_list[idx]:SetActive(false)
        end
        --1：不可领取 2：可领取
        packStyleBinder.btnGet.gameObject:SetActive(data.state == 2)
        packStyleBinder.btnGo.gameObject:SetActive(data.state == 1)
        packStyleBinder.btnGot.gameObject:SetActive(data.state ~= 1 and data.state ~= 2)
        packStyleBinder.desTxt.text = i18NStr["SPECIAL_PACK_DES_" .. data.bagType]
        packStyleBinder.tipsTxt.text = i18NStr["SPECIAL_PACK_TIPS_" .. data.bagType]
    else
        if data.bagType == EnumDefine.SpecialPackType.VipPay then
            self:ClearVipRedPoint(data);
        end
        if self.child_views[self.curSelectBagType] == nil then
            self:InitChildView(data)
        end
        if self.child_views[self.curSelectBagType].ViewGo then
            self.child_views[self.curSelectBagType].ViewGo:SetActive(true)
        end
        self.child_views[self.curSelectBagType]:Show(data);
    end
end

function M:UpdateSpecialPack()
    local datas = self.activityModel:GetSpecialPacksClient(viewConfig)
    if self.isForceShowConfig == true then
        datas = self:FilterForceShowSpecialPack(datas)
    end
    if datas == nil then
        return
    end
    self.special_pack_datas = datas
    self.tab_list_view:UpdateListData(datas)
    self:UpdateSelectPack()
end

function M:OnCheckSpecialBag()
    self.resourceLoadModel:CheckNewSpecialPackLoad(function(isSuccess)
        if isSuccess then
            self.activityModel:SetPreSpecialPacks();
            self:OnSpecialBag();
        else

        end
    end)
end

function M:OnSpecialBag()
    self.timerTable:Append(function()
        self:CreatViews();
        self:UpdateSpecialPack()
        self:CheckCurSelectState()
    end,0,1)
    if self.scroll_to then
        self.timerTable:Append(function()
            self.tab_list_view:ScrollTo(self.select_tab_idx)
        end,0.1,2)
        self.scroll_to = nil
    end
end

function M:OnReceiveSpecial(data, req_data)
    for k, v in ipairs(self.special_pack_datas) do
        if req_data.bagType == v.bagType then
            CommonHelper.ShowReward(v.itemList)
            break
        end
    end
    self.activityModel:specialBag()
end

function M:OnPaySuccess()
    self.activityModel:specialBag()
end

function M:OnPayCallback()
    self.activityModel:specialBag()
end

function M:OnRefershNewPoolGift()
    self.activityModel:specialBag()
end

function M:OnRedPointRefresh()
    self.tab_list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    for _, go in ipairs(uiElemsBinder.style_list) do
        if go ~= nil then
            LocalizationUtil.UpdateUILanguage(CommonHelper.GetUIElemBinder(go), self.uiResLoaderCmptCache)
        end
    end
    uiElemsBinder.koreanRuleText.text = i18NStr.STOVE_REFUND_STATEMENT_BUTTON
    uiElemsBinder.title.text = i18NStr.SPECIAL_PACK_TITLE2
    uiElemsBinder.closeTxt.text = i18NStr.SPECIAL_PACK_CLOSE_TIPS
    local packStyleBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.style_list[1])
    packStyleBinder.btnGotTxt.text = i18NStr.SPECIAL_PACK_BNT_GOT
    local packvipStyleBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.style_list[2])
    packvipStyleBinder.koreanRuleText.text = i18NStr.STOVE_REFUND_STATEMENT_BUTTON
    packvipStyleBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.style_list[12])
    packvipStyleBinder.koreanRuleText.text = i18NStr.STOVE_REFUND_STATEMENT_BUTTON

    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
