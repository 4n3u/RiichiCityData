local M = class()
local ActivityType = EnumDefine.ActivityType

--配置放这里
---@type table
local banner_config = {
    --------------特殊Banner(没有活动ID或常驻类型)----------------
    [90000] = { --清美新手礼包
        img = "shop_qingmeihuanghun_banner",
        click = "OnClickBannerQMgift",
        sort = 90000,
        title = "SHOP_BANNER_TITLE_PACK_QINGMEI",
        subhead = "SHOP_BANNER_SUBHEAD_PACK_QINGMEI",
    },
    [90001] = { --环奈新手礼包
        img = "shop_sanzhaiqingxingmeng_banner",
        click = "OnClickBannerHNgift",
        sort = 90001,
        title = "SHOP_BANNER_TITLE_PACK_SANZHAI",
        subhead = "SHOP_BANNER_SUBHEAD_PACK_SANZHAI",
    },

    [100000] = {
        img = "shop_banner_100%bonus",  --首充双倍
        click = "OnClickRechargeDouble",
        log = "shop2_feature_banner_firsttopup",
        sort = 100000,
        title = "SHOP_BANNER_TITLE_100000",
        subhead = "SHOP_BANNER_SUBHEAD_100000",
    },
    [200000] = {
        img = "shop_banner_monthcard", --月卡
        click = "OnClickMonthCard",
        log = "shop2_feature_banner_monthcard",
        sort = 200000,
        title = "SHOP_BANNER_TITLE_200000",
        subhead = "SHOP_BANNER_SUBHEAD_200000",
    },
    [300000] = {
        img = "shop_banner_firsttopuppack", --储值
        click = "OnClickRecharge",
        log = "shop2_feature_banner_firsttopuppack",
        -- custom_log = "",--自定义打点
        sort = 300000,
        title = "SHOP_BANNER_TITLE_300000",
        subhead = "SHOP_BANNER_SUBHEAD_300000",
    },
    [400000] = {
        img = "shop_banner_bonuspoint", --福利
        click = "OnClickWefare",
        log = "shop2_feature_banner_bonuspoint",
        sort = 400000,
        title = "SHOP_BANNER_TITLE_400000",
        subhead = "SHOP_BANNER_SUBHEAD_400000",
    },
    --------------特殊Banner(没有活动ID或常驻类型)----------------

    [ActivityType.FirstChargeReset] = {
        img = "shop_banner_recharge_reset", --首充重置
        click = "OnClickRechargeReset",
        sort = 99999,
        title = "SHOP_BANNER_TITLE_ChargeReset",
        subhead = "SHOP_BANNER_SUBHEAD_ChargeReset",
    },

    --7.14版本
    [ActivityType.AnniversaryCopy] = {
        img = "shop_banner_15pifufuke", --盛典之邀系列造型复刻
        click = "OnClickAnniversaryCopy",
        sort = 4
    },
    [ActivityType.OneRoundPackets] = {
        img = "shop_banner_golden", --黄金券banner
        click = "OnClickOneRoundFight",
        sort = 5
    },
    [ActivityType.DrawCardPack] = {
        img = "shop_banner_Anniv", --抽卡卷礼包
        click = "OnClickBannerAnniv",
        sort = 6
    },

    [ActivityType.SpecialPackBanner4] = {
        img = "shop_banner_seaside_gift_back01", --复刻造型礼包（原道雪）
        click = "OnClickSpecialPackBanner4",
        sort = 11
    },
    [ActivityType.SpecialPackBanner5] = {
        img = "shop_banner_sakura23_gift_back01", --复刻造型礼包（天海）
        click = "OnClickSpecialPackBanner5",
        sort = 12
    },
    ----New
    [ActivityType.LycoriQianShu] = { --联动-千束礼包
        img = "shop_banner_qianshu",
        click = "OnClickBannerQianShu",
        sort = 1
    },
    [ActivityType.LycoriLongNai] = { --联动-泷奈礼包
        img = "shop_banner_nongnai",
        click = "OnClickBannerLongNai",
        sort = 2
    },
    [ActivityType.LycoriHuTao] = { --联动-胡桃礼包
        img = "shop_banner_hutao",
        click = "OnClickBannerHuTao",
        sort = 3
    },
    [ActivityType.LycoriRuiXi] = { --联动-瑞希礼包
        img = "shop_banner_ruixing",
        click = "OnClickBannerRuiXi",
        sort = 4
    },

    [ActivityType.SaleHWCrystalClear] = { --澄澈之境
        img = "shop_banner_crystalclear",
        click = "OnClickCrystalClear",
        sort = 10
    },
    [ActivityType.SaleHWBliss] = { --花火映流年
        img = "shop_banner_bliss",
        click = "OnClickBliss",
        sort = 11
    },
    [ActivityType.SaleWeddingDress] = {
        img = "shop_banner_SeibisVows",
        click = "OnClickWeddingDress",
        sort = 12
    },
    --2023圣诞
    [ActivityType.PackMagicGril] = { --魔女的怜爱
        img = "shop_queenofspeed_banner",
        click = "OnClickMagicGril",
        sort = 14
    },
    [ActivityType.PackSoldier] = {
        img = "shop_lihuaxunshibing_banner",
        click = "OnClickSoldier",
        sort = 15
    },
    [ActivityType.PackChristmasEve] = {
        img = "shop_banner_bgm_christmas",
        click = "OnClickPackChristmasEve",
        sort  = 16
    },
    [ActivityType.SaleHWFestive] = { --正月巡礼
        img = "shop_banner_festive",
        click = "OnClickFestive",
        sort = 17
    },
    [ActivityType.CopyChristmasSkin] = {
        img = "shop_xuezhixiafuke_banner",
        click = "OnClickCopyChristmastSkin",
        sort = 18
    },
    [ActivityType.BagChristmasDraw] = {
        img = "shop_banner_christmaspack",
        click = "OnClickBagChristmakDraw",
        sort = 19
    },
    [ActivityType.SaleHWCharm] = {
        img = "shop_banner_huannai",
        click = "OnClickCharm",
        sort = 21,
    },
    [ActivityType.AnniversaryLucky] = {
        img = "shop_zhounianfudai_banner",
        click = "OnClickCustomGift",
        sort = 28,
        title = "SHOP_BANNER_TITLE_36002",
        subhead = "SHOP_BANNER_SUBHEAD_36002",
    },

    --联动抽卡礼包 暂时屏蔽

    [ActivityType.Anniversary2Gift] = {
        img = "shop_fudai_2th_banner",
        click = "OnClickAnniversary2Gift",
        sort = 30,
        title = "SHOP_BANNER_TITLE_214001",
        subhead = "SHOP_BANNER_SUBHEAD_214001",
    },
    [ActivityType.YearRoundBuPo] = {--绮恋之歌
        img = "shop_banner_DescendingLove",
        click = "OnClickYearRoundBuPo",
        sort = 25,
        title = "SHOP_BANNER_TITLE_216001",
        subhead = "SHOP_BANNER_SUBHEAD_216001",
    },
    [ActivityType.YearRoundAlice] = { --完美节拍
        img = "shop_xiaocangzou_banner",
        click = "OnClickYearRoundAlice",
        sort = 26,
        title = "SHOP_BANNER_TITLE_217001",
        subhead = "SHOP_BANNER_SUBHEAD_217001",
    },
    [ActivityType.YearRoundXiaoCangZou] = {--绝妙舞台计划
        img = "jmwtjh",
        click = "OnClickYearRoundXiaoCangZou",
        sort = 27,
        title = "SHOP_BANNER_TITLE_218001",
        subhead = "SHOP_BANNER_SUBHEAD_218001",
    },
    [ActivityType.YearRoundOutfits] = {--周年全皮肤复刻
        img = "shop_niandujingxuan_banner",
        click = "OnClickYearRoundOutfits",
        sort = 29,
        title = "SHOP_BANNER_TITLE_500000",
        subhead = "SHOP_BANNER_SUBHEAD_500000",
    },
   [ActivityType.ActPackBaiHe] = {--白河莹专属造型礼包
        img = "shop_baiheying_banner",
        click = "OnClickPackBaihe",
        sort = 99,
        title = "SHOP_BANNER_TITLE_117001",
        subhead = "SHOP_BANNER_SUBHEAD_117001",
    },
    [ActivityType.ActPackLinQi] = {--陵祈专属造型礼包
        img = "shop_lingqi_banner",
        click = "OnClickPackLinQi",
        sort = 99,
        title = "SHOP_BANNER_TITLE_132001",
        subhead = "SHOP_BANNER_SUBHEAD_132001",
    },
    [ActivityType.ActPackKeLuoAi] = {--陵祈专属造型礼包
        img = "shop_keluoai_banner",
        click = "OnClickPackKeLuoAi",
        sort = 99,
        title = "SHOP_BANNER_TITLE_133001",
        subhead = "SHOP_BANNER_SUBHEAD_133001",
    },
    [ActivityType.ActPackNuoAiEr] = {--陵祈专属造型礼包
        img = "shop_nuoaier_banner",
        click = "OnClickPackNuoAiEr",
        sort = 99,
        title = "SHOP_BANNER_TITLE_134001",
        subhead = "SHOP_BANNER_SUBHEAD_134001",
   },
  

    [ActivityType.SpringBgmGift] = {
        img = "shop_banner_bgm_spring", --欢春BGM+场景礼包
        click = "OnClickHappySpring",
        sort = 90,
        title = "SHOP_BANNER_TITLE_228001",
        subhead = "SHOP_BANNER_SUBHEAD_228001",
    },

    [ActivityType.SeasidePractice] = {
        img = "shop_yuandaoxuehaibian_banner",
        click = "OnClickSeasidePractice",
        sort = 90,
        title = "SHOP_BANNER_TITLE_230001",
        subhead = "SHOP_BANNER_SUBHEAD_230001",
    },
    [ActivityType.PackCherryNight] = { --夜樱
        img = "shop_meiniyayeying_banner",
        click = "OnClickCherryNight",
        sort = 90,
        title = "SHOP_BANNER_TITLE_58001",
        subhead = "SHOP_BANNER_SUBHEAD_58001",
    },
    [ActivityType.GifBagLovely] = { --纯白恋歌
        img = "shop_alicechunbai_banner",
        click = "OnClickLovelySong",
        sort = 99,
        title = "SHOP_BANNER_TITLE_48001",
        subhead = "SHOP_BANNER_SUBHEAD_48001",
    },

    [ActivityType.AlxGift] = {
        img = "shop_aierxi_banner",
        click = "OnClickAlxGift",
        sort = 91,
        title = "SHOP_BANNER_TITLE_137001",
        subhead = "SHOP_BANNER_SUBHEAD_137001",
    },
    [ActivityType.ByfnGift] = {
        img = "shop_baiyufeiniao_banner",
        click = "OnClickByfnGift",
        sort = 92,
        title = "SHOP_BANNER_TITLE_138001",
        subhead = "SHOP_BANNER_SUBHEAD_138001",
    },
    [ActivityType.ThxyGift] = {
        img = "shop_wangzhe_banner",
        click = "OnClickThxyGift",
        sort = 93,
        title = "SHOP_BANNER_TITLE_141001",
        subhead = "SHOP_BANNER_SUBHEAD_141001",
    },


    [ActivityType.GiftBagFox] = {
        img = "shop_banner_yuanjiezhihu", --结缘之狐
        click = "OnClickGiftBagFox",
        sort = 96,
        title = "SHOP_BANNER_TITLE_47001",
        subhead = "SHOP_BANNER_SUBHEAD_47001",
    },
    [ActivityType.PackCherryTime] = {
        img = "shop_tianhaiyouran_banner",
        click = "OnClickPackCherryTime",
        sort = 97,
        title = "SHOP_BANNER_TITLE_57001",
        subhead = "SHOP_BANNER_SUBHEAD_57001",
    },
    [ActivityType.SaleHWPurity] = { --万圣节小仓奏礼包
        img = "chunjieweizhuang_img_banner822",
        click = "OnClickPurity",
        sort = 98,
        title = "SHOP_BANNER_TITLE_202001",
        subhead = "SHOP_BANNER_SUBHEAD_202001",
    },

    
    [ActivityType.DrGiftMiaoMu] = {
        img = "shop_miaomu_banner", --苗木诚-海底世界礼包
        click = "OnClickDrGiftMiaoMu",
        sort = 7,
        title = "SHOP_BANNER_TITLE_175001",
        subhead = "SHOP_BANNER_SUBHEAD_175001",
    },
    [ActivityType.DrGiftWuQie] = {
        img = "shop_wuqie_banner", --雾切响子-宁静的浅滩礼包
        click = "OnClickDrGiftWuQie",
        sort = 8,
        title = "SHOP_BANNER_TITLE_172001",
        subhead = "SHOP_BANNER_SUBHEAD_172001",
    },
    [ActivityType.DrGiftSailei] = {
        img = "shop_saileisi_banner", --瑟蕾丝-沙之城的女王礼包
        click = "OnClickDrGiftSailei",
        sort = 9,
        title = "SHOP_BANNER_TITLE_173001",
        subhead = "SHOP_BANNER_SUBHEAD_173001",
    },
    [ActivityType.DrGiftJiangDao] = {
        img = "shop_jiangdao_banner", --江之岛盾子-派对时光礼包
        click = "OnClickDrGiftJiangDao",
        sort = 10,
        title = "SHOP_BANNER_TITLE_174001",
        subhead = "SHOP_BANNER_SUBHEAD_174001",
    },
    --盛夏礼包


    [ActivityType.KoKuraWed] = { --小仓奏婚礼礼包
        img = "shop_xiaocangzou2_banner",
        click = "OnClickKokuraWed",
        sort = 13,
        title = "SHOP_BANNER_TITLE_235001",
        subhead = "SHOP_BANNER_SUBHEAD_235001",
    },
    --[[[ActivityType.BunnyGirlSkin] = {
        img = "shop_banner_enomiya", --兔女郎皮肤售卖
        click = "OnClickBunnyGirlSkin",
        sort = 9
    },]]

    [ActivityType.MengMuGift] = {
        img = "shop_mengmuyuan_banner", --萌木原葵造型礼包
        click = "OnClickMengMu",
        sort = 16,
        title = "SHOP_BANNER_TITLE_225001",
        subhead = "SHOP_BANNER_SUBHEAD_225001",
    },
    [ActivityType.FengjianGift] = {
        img = "shop_fengjian_banner", --风间造型礼包
        click = "OnClickFengjian",
        sort = 17,
        title = "SHOP_BANNER_TITLE_226001",
        subhead = "SHOP_BANNER_SUBHEAD_226001",
    },
 

 
    --[[[ActivityType.ThoughtsBgmSale] = { --BGM包售卖
        img = "shop_banner_bgm",
        click = "OnClickThoughtBgm",
        sort = 24
    },]]

    --最新商店banner
  
    [ActivityType.RuYueLishaSea] = {
        img = "shop_ruyue_banner",
        click = "OnClickSpecialRuYueLishaSea",
        sort = 999,
        title = "SHOP_BANNER_TITLE_178001",
        subhead = "SHOP_BANNER_SUBHEAD_178001",
    },
    [ActivityType.XczSea] = {
        img = "shop_xiaocangzou_banner",
        click = "OnClickSpecialXczSea",
        sort = 999,
        title = "SHOP_BANNER_TITLE_180001",
        subhead = "SHOP_BANNER_SUBHEAD_180001",
    },
    [ActivityType.BuPoSea] = {
        img = "shop_buposea_banner",
        click = "OnClickSpecialBuPoSea",
        sort = 999,
        title = "SHOP_BANNER_TITLE_181001",
        subhead = "SHOP_BANNER_SUBHEAD_181001",
    },
    [ActivityType.SpecialPackSummer] = {
        img = "shop_banner_bgm_summer",
        click = "OnClickPackSummer",
        sort = 999,
        title = "SHOP_BANNER_TITLE_176001",
        subhead = "SHOP_BANNER_SUBHEAD_176001",
    },
    [ActivityType.SummerFuke] = {   --原道雪海边修行
        img = "shop_yuandaoxuehaibian_banner",
        click = "OnClickSeasidePractice",
        sort = 999,
        title = "SHOP_BANNER_TITLE_230001",
        subhead = "SHOP_BANNER_SUBHEAD_230001",
    },
    [ActivityType.OldTimes] = {--旧时代金属
        img = "shop_yuzhulibao_banner",
        click = "OnClickOldTimes",
        sort = 999,
        title = "SHOP_BANNER_TITLE_215001",
        subhead = "SHOP_BANNER_SUBHEAD_215001",
    },
    [ActivityType.ChasingWavesAndSeasidePractice] = { --逐浪
        img = "shop_zhulang_banner",
        click = "OnClickChasingWaves",
        sort = 999,
        title = "SHOP_BANNER_TITLE_142001",
        subhead = "SHOP_BANNER_SUBHEAD_142001",
    },
    [ActivityType.SpecialLive] = { --特别直播
        img = "shop_streamingstar_banner",
        click = "OnClickSpecialLive",
        sort = 999,
        title = "SHOP_BANNER_TITLE_143001",
        subhead = "SHOP_BANNER_SUBHEAD_143001",
    },
    [ActivityType.DrinkAndBullet] = {
        img = "shop_banner_enomiya",  --礼包
        click = "OnClickBagPackEmo",
        sort = 999,
        title = "SHOP_BANNER_TITLE_76001",
        subhead = "SHOP_BANNER_SUBHEAD_76001",
    },

    --9.05最新商店banner

    [ActivityType.SpecialPackBanner1] = {
        img = "shop_banner_xiaocang", --心跳三百迈
        click = "OnClickHeartJump",
        sort = 899
    },

    --9.30banner排序
    [ActivityType.YaZiGift] = {
        img = "shop_banner_bgm_xiamoyinan", --芽子礼包
        click = "OnClickYaZiGift",
        sort = 15,
        title = "SHOP_BANNER_TITLE_259001",
        subhead = "SHOP_BANNER_SUBHEAD_259001",
    },
    [ActivityType.LakeBgm] = {
        img = "shop_banner_bgm_autumn", --夏日湖畔BGM礼包
        click = "OnClickLakeBgm",
        sort = 16,
        title = "SHOP_BANNER_TITLE_260001",
        subhead = "SHOP_BANNER_SUBHEAD_260001",
    },
    [ActivityType.PassReward] = {
        img = "shop_banner_passreward", --通行证
        click = "OnClickPassReward",
        sort = 17,
        title = "SHOP_BANNER_TITLE_310001",
        subhead = "SHOP_BANNER_SUBHEAD_310001",
    },
    [ActivityType.HeartJump] = {
        img = "shop_banner_xiaocang", --心跳三百迈
        click = "OnClickHeartJump",
        sort = 18,
        title = "SHOP_BANNER_TITLE_93001",
        subhead = "SHOP_BANNER_SUBHEAD_93001",
    },

    [ActivityType.HeartHot] = {
        img = "shop_banner_saiche1", --心如花火
        click = "OnClickHeartHot",
        sort = 19,
        title = "SHOP_BANNER_TITLE_94001",
        subhead = "SHOP_BANNER_SUBHEAD_94001",
    },
    [ActivityType.SprintFlowers] = {
        img = "shop_banner_saiche2", --飚驰绯花
        click = "OnClickSprintFlowers",
        sort = 20,
        title = "SHOP_BANNER_TITLE_95001",
        subhead = "SHOP_BANNER_SUBHEAD_95001",
    },
    [ActivityType.ZhaoMuFuke2] = {
        img = "shop_banner_universal", --抽卡券礼包
        click = "OnClickAleFSDrawGift",
        sort = 21,
        title = "SHOP_BANNER_TITLE_229001",
        subhead = "SHOP_BANNER_SUBHEAD_229001",
    },

    --10.15 
    [ActivityType.SgXZGift] = {
        img = "shop_banner_xiongzhen", --礼包-冈部伦太郎-砂与浪的操控者
        click = "OnClickSgXZGift",
        sort = 1,
        title = "SHOP_BANNER_TITLE_182001",
        subhead = "SHOP_BANNER_SUBHEAD_182001",
    },
    [ActivityType.SgHLXGift] = {
        img = "shop_banner_honglixi", --礼包-牧濑红莉栖-海边的顷刻宁静
        click = "OnClickSgHLXGift",
        sort = 2,
        title = "SHOP_BANNER_TITLE_183001",
        subhead = "SHOP_BANNER_SUBHEAD_183001",
    },
    [ActivityType.SgZYLGift] = {
        img = "shop_banner_zhenyouli", --礼包-椎名真由理-璀璨夏日的嬉戏
        click = "OnClickSgZYLGift",
        sort = 3,
        title = "SHOP_BANNER_TITLE_184001",
        subhead = "SHOP_BANNER_SUBHEAD_184001",
    },
    [ActivityType.SgLYGift] = {
        img = "shop_banner_lingyu", --礼包-阿万音铃羽-夏日战士，出击！
        click = "OnClickSgLYGift",
        sort = 4,
        title = "SHOP_BANNER_TITLE_185001",
        subhead = "SHOP_BANNER_SUBHEAD_185001",
    },
    [ActivityType.ArxSea] = {
        img = "shop_aierxi_banner2",
        click = "OnClickSpecialArxSea",
        sort = 5,
        title = "SHOP_BANNER_TITLE_179001",
        subhead = "SHOP_BANNER_SUBHEAD_179001",
    },
    [ActivityType.SaleHWDreamLand] = {
        img = "shop_frozen_banner",
        click = "OnClickDreamLand",
        sort = 6,
        title = "SHOP_BANNER_TITLE_201001",
        subhead = "SHOP_BANNER_SUBHEAD_201001",
    },
    [ActivityType.WuYueGift] = {
        img = "shop_wuyuenv_banner", --五月女百合香造型礼包
        click = "OnClickWuYueNv",
        sort = 7,
        title = "SHOP_BANNER_TITLE_227001",
        subhead = "SHOP_BANNER_SUBHEAD_227001",
    },
  
    [ActivityType.YangCaiGift] = { --阳菜礼包
        img = "shop_yangcai_banner",
        click = "OnClickYangCaiGift",
        sort = 8,
        title = "SHOP_BANNER_TITLE_236001",
        subhead = "SHOP_BANNER_SUBHEAD_236001",
    },

    [ActivityType.SpaToho] = { --东方温泉礼包
        img = "shop_dongfang_banner",
        click = "OnClickSpaToho",
        sort = 9,
        title = "SHOP_BANNER_TITLE_237001",
        subhead = "SHOP_BANNER_SUBHEAD_237001",
    },
    

    [ActivityType.LycorisDrawCardBag] = {
        img = "shop_banner_xlink_gift",
        click = "OnClickMoLinkGift",
        sort = 10,
        title = "SHOP_BANNER_TITLE_106001",
        subhead = "SHOP_BANNER_SUBHEAD_106001",
    },
    [ActivityType.WarmthSpring] = {
        img = "shop_banner_nmxc", --春日梅花活动
        click = "OnClickWarmthSpring",
        sort = 11,
        title = "SHOP_BANNER_TITLE_222001",
        subhead = "SHOP_BANNER_SUBHEAD_222001",
    },
    [ActivityType.ActAwStamp] = {
        img = "shop_banner_aw", --集章卡
        click = "OnClickActAwStamp",
        sort = 12,
        title = "SHOP_BANNER_TITLE_264001",
        subhead = "SHOP_BANNER_SUBHEAD_264001",
    },
    [ActivityType.BigGift] = {
        img = "shop_banner_biggift", --商店大额礼包
        click = "OnClickBigGift",
        sort = 13,
        title = "SHOP_BANNER_TITLE_148001",
        subhead = "SHOP_BANNER_SUBHEAD_148001",
    },
}

--DrawCardPack
--HeartJump
--HeartHot
--SprintFlowers
--aleFSDrawGift
--联动
local ActivityTypeToSpecialPackMap = {

    
    
    
    
    
    
    
    
    [ActivityType.KaijiGift] = EnumDefine.SpecialPackType.KaijiGift,
[ActivityType.HyzSpS5] = EnumDefine.SpecialPackType.HyzSpS5,
    [ActivityType.Casino] = EnumDefine.SpecialPackType.Casino,
    [ActivityType.DkshEff] = EnumDefine.SpecialPackType.DkshEff,
    [ActivityType.KDGiftLlx] = EnumDefine.SpecialPackType.KDGiftLlx,
[ActivityType.KDGiftQll] = EnumDefine.SpecialPackType.KDGiftQll,
[ActivityType.KDGiftYn] = EnumDefine.SpecialPackType.KDGiftYn,
[ActivityType.KDGiftMz] = EnumDefine.SpecialPackType.KDGiftMz,

[ActivityType.NurseBjly] = EnumDefine.SpecialPackType.NurseBjly,
[ActivityType.NurseCxl] = EnumDefine.SpecialPackType.NurseCxl,
[ActivityType.NurseYxn] = EnumDefine.SpecialPackType.NurseYxn,
[ActivityType.AnniXwn] = EnumDefine.SpecialPackType.AnniXwn,
    [ActivityType.AnniLll] = EnumDefine.SpecialPackType.AnniLll,
    [ActivityType.AnniLqy] = EnumDefine.SpecialPackType.AnniLqy,
    [ActivityType.SlfnSpGift] = EnumDefine.SpecialPackType.SlfnSpGift,
	[ActivityType.YhzGift] = EnumDefine.SpecialPackType.YhzGift,
    [ActivityType.QxSpGift] = EnumDefine.SpecialPackType.QxSpGift,
    [ActivityType.CxlShining] = EnumDefine.SpecialPackType.CxlShining,
    [ActivityType.PrisonBgm] = EnumDefine.SpecialPackType.PrisonBgm,
    [ActivityType.PrisonMly] = EnumDefine.SpecialPackType.PrisonMly,
    [ActivityType.PrisonXwn] = EnumDefine.SpecialPackType.PrisonXwn,
    [ActivityType.PrisonMny] = EnumDefine.SpecialPackType.PrisonMny,

    [ActivityType.RylsSpGift] = EnumDefine.SpecialPackType.RylsSpGift,

    [ActivityType.DalKs] = EnumDefine.SpecialPackType.DalKs,
    [ActivityType.DalSsx] = EnumDefine.SpecialPackType.DalSsx,
    [ActivityType.DalZz] = EnumDefine.SpecialPackType.DalZz,
    [ActivityType.DalQl] = EnumDefine.SpecialPackType.DalQl,

    [ActivityType.AiLaSpGift] = EnumDefine.SpecialPackType.AiLaSpGift,
    [ActivityType.HyzSpGift] = EnumDefine.SpecialPackType.HyzSpGift,
    [ActivityType.BpmxGift] = EnumDefine.SpecialPackType.BpmxGift,
    [ActivityType.KhycGift] = EnumDefine.SpecialPackType.KhycGift,

    [ActivityType.SpaBgm] = EnumDefine.SpecialPackType.SpaBgm,
    [ActivityType.FyNewYear] = EnumDefine.SpecialPackType.FyNewYear,
    [ActivityType.JgNewYear] = EnumDefine.SpecialPackType.JgNewYear,

    [ActivityType.YuZhuSp] = EnumDefine.SpecialPackType.YuZhuSp,
    [ActivityType.LoveBgm] = EnumDefine.SpecialPackType.LoveBgm,
    [ActivityType.YinWuSp] = EnumDefine.SpecialPackType.YinWuSp,

    [ActivityType.SpecialPackYH] = EnumDefine.SpecialPackType.SpecialPackYH,
    [ActivityType.SpecialPackEN] = EnumDefine.SpecialPackType.SpecialPackEN,
    [ActivityType.SpecialPackSJ] = EnumDefine.SpecialPackType.SpecialPackSJ,
    [ActivityType.SpecialPackSY] = EnumDefine.SpecialPackType.SpecialPackSY,
    [ActivityType.SpecialPackWY] = EnumDefine.SpecialPackType.SpecialPackWY,


    [ActivityType.HalloweenSlfn] = EnumDefine.SpecialPackType.HalloweenSlfn,
    [ActivityType.HalloweenLll] = EnumDefine.SpecialPackType.HalloweenLll,

    [ActivityType.BunnyBgm] = EnumDefine.SpecialPackType.BunnyBgm,
    [ActivityType.BunnyCxl] = EnumDefine.SpecialPackType.BunnyCxl,
    [ActivityType.BunnyArx] = EnumDefine.SpecialPackType.BunnyArx,

    [ActivityType.ExoticBYFN] = EnumDefine.SpecialPackType.ExoticBYFN,
    [ActivityType.ExoticXGL] = EnumDefine.SpecialPackType.ExoticXGL,
    [ActivityType.ExoticAL] = EnumDefine.SpecialPackType.ExoticAL,

    [ActivityType.SummerBeach] = EnumDefine.SpecialPackType.SummerBeach,
    [ActivityType.YinSwimGift] = EnumDefine.SpecialPackType.YinSwimGift,
    [ActivityType.YangCaiSwimGift] = EnumDefine.SpecialPackType.YangCaiSwimGift,
    [ActivityType.WeiLeSwimGift] = EnumDefine.SpecialPackType.WeiLeSwimGift,

    [ActivityType.OvYaber] = EnumDefine.SpecialPackType.OvYaber,
    [ActivityType.OvNablaer] = EnumDefine.SpecialPackType.OvNablaer,
    [ActivityType.OvXatier] = EnumDefine.SpecialPackType.OvXatier,
    [ActivityType.OvAnzi] = EnumDefine.SpecialPackType.OvAnzi,
    [ActivityType.OvBgm] = EnumDefine.SpecialPackType.OvBgm,


    [ActivityType.OLLuoleilai] = EnumDefine.SpecialPackType.OLLuoleilai,
    [ActivityType.OLSenliuge] = EnumDefine.SpecialPackType.OLSenliuge,
    [ActivityType.OLFengjian] = EnumDefine.SpecialPackType.OLFengjian,

    [ActivityType.ChiMuGift] = EnumDefine.SpecialPackType.ChiMuGift,
    [ActivityType.JiuSiGift] = EnumDefine.SpecialPackType.JiuSiGift,
    [ActivityType.TianGuiGift] = EnumDefine.SpecialPackType.TianGuiGift,
    [ActivityType.YuanTianGift] = EnumDefine.SpecialPackType.YuanTianGift,

    [ActivityType.LotusGift] = EnumDefine.SpecialPackType.LotusGift,

    [ActivityType.NewYearBattle] = EnumDefine.SpecialPackType.NewYearBattle,
    [ActivityType.SnakeMeiny] = EnumDefine.SpecialPackType.SnakeMeiny,

    [ActivityType.SaiBoBgm] = EnumDefine.SpecialPackType.SaiBoBgm,
    [ActivityType.SenLiuGeGift] = EnumDefine.SpecialPackType.SenLiuGeGift,
    [ActivityType.LengQuanGift] = EnumDefine.SpecialPackType.LengQuanGift,
    [ActivityType.YinWuGift] = EnumDefine.SpecialPackType.YinWuGift,

    [ActivityType.SgXZGift] = EnumDefine.SpecialPackType.SgXZGift,
    [ActivityType.SgHLXGift] = EnumDefine.SpecialPackType.SgHLXGift,
    [ActivityType.SgZYLGift] = EnumDefine.SpecialPackType.SgZYLGift,
    [ActivityType.SgLYGift] = EnumDefine.SpecialPackType.SgLYGift,

    [ActivityType.ActPackNuoAiEr] = EnumDefine.SpecialPackType.MoPackNuoAiEr,
    [ActivityType.ActPackKeLuoAi] = EnumDefine.SpecialPackType.MoPackKeLuoAi,
    [ActivityType.ActPackLinQi] = EnumDefine.SpecialPackType.MoPackLinQi,
    [ActivityType.ActPackBaiHe] = EnumDefine.SpecialPackType.MoPackBaiHe,

    [ActivityType.ThoughtsBgmSale] = EnumDefine.SpecialPackType.ThoughtsBgm,
    [ActivityType.LycoriHuTao] = EnumDefine.SpecialPackType.LycoriHuTao,
    [ActivityType.LycoriLongNai] = EnumDefine.SpecialPackType.LycoriLongNai,
    [ActivityType.LycoriQianShu] = EnumDefine.SpecialPackType.LycoriQianShu,
    [ActivityType.LycoriRuiXi] = EnumDefine.SpecialPackType.LycoriRuiXi,
    [ActivityType.ChasingWavesAndSeasidePractice] = EnumDefine.SpecialPackType.ChasingWaves,
    [ActivityType.SpecialLive] = EnumDefine.SpecialPackType.SpecialLive,
    [ActivityType.SummerFuke] = EnumDefine.SpecialPackType.SeasidePractice,
    [ActivityType.PackCherryNight] = EnumDefine.SpecialPackType.CherryNight,
    [ActivityType.GifBagLovely] = EnumDefine.SpecialPackType.LovelySong,
    [ActivityType.SaleHWPurity] = EnumDefine.SpecialPackType.Purity,
    [ActivityType.SaleHWDreamLand] = EnumDefine.SpecialPackType.DreamLand,
    [ActivityType.SaleHWCharm] = EnumDefine.SpecialPackType.Charm,
    [ActivityType.PackChristmasEve] = EnumDefine.SpecialPackType.ChristmasEve,
    [ActivityType.PackMagicGril] = EnumDefine.SpecialPackType.MagicGril,
    [ActivityType.PackSoldier] = EnumDefine.SpecialPackType.WinSoldier,
    [ActivityType.SaleHWCrystalClear] = EnumDefine.SpecialPackType.CrystalClear,
    [ActivityType.SaleHWBliss] = EnumDefine.SpecialPackType.Bliss,
    [ActivityType.SaleWeddingDress] = EnumDefine.SpecialPackType.WeddingDress,
    [ActivityType.HeartJump] = EnumDefine.SpecialPackType.HeartJump,
    [ActivityType.HeartHot] = EnumDefine.SpecialPackType.HeartHot,
    [ActivityType.SprintFlowers] = EnumDefine.SpecialPackType.SprintFlowers,
    [ActivityType.WarmthSpring] = EnumDefine.SpecialPackType.WarmthSpring,
    [ActivityType.GiftBagFox] = EnumDefine.SpecialPackType.LovelyFox,
    [ActivityType.PackCherryTime] = EnumDefine.SpecialPackType.CherryTime,
    [ActivityType.SeasidePractice] = EnumDefine.SpecialPackType.SeasidePractice,
    [ActivityType.KoKuraWed] = EnumDefine.SpecialPackType.KoKuraWed,
    [ActivityType.SpaToho] = EnumDefine.SpecialPackType.SpaToho,
    [ActivityType.YangCaiGift] = EnumDefine.SpecialPackType.YangCai,
    [ActivityType.ByfnGift] = EnumDefine.SpecialPackType.ByfnGift,
    [ActivityType.ThxyGift] = EnumDefine.SpecialPackType.ThxyGift,
    [ActivityType.AlxGift] = EnumDefine.SpecialPackType.AlxGift,

    [ActivityType.DrGiftMiaoMu] = EnumDefine.SpecialPackType.DrGiftMiaoMu,
    [ActivityType.DrGiftJiangDao] = EnumDefine.SpecialPackType.DrGiftJiangDao,
    [ActivityType.DrGiftSailei] = EnumDefine.SpecialPackType.DrGiftSailei,
    [ActivityType.DrGiftWuQie] = EnumDefine.SpecialPackType.DrGiftWuQie,

    [ActivityType.WuYueGift] = EnumDefine.SpecialPackType.WuYueNew,
    [ActivityType.FengjianGift] = EnumDefine.SpecialPackType.FengJian,
    [ActivityType.MengMuGift] = EnumDefine.SpecialPackType.RainStorehouse,
    [ActivityType.SpringBgmGift] = EnumDefine.SpecialPackType.HappySpring,

    [ActivityType.OldTimes] = EnumDefine.SpecialPackType.OldTimes,
    [ActivityType.YearRoundBuPo] = EnumDefine.SpecialPackType.YearRoundBuPo,
    [ActivityType.YearRoundAlice] = EnumDefine.SpecialPackType.YearRoundAlice,
    [ActivityType.YearRoundXiaoCangZou] = EnumDefine.SpecialPackType.YearRoundXiaoCangZou,
    [ActivityType.SpecialPackSummer] = EnumDefine.SpecialPackType.SummerBgm,

    [ActivityType.DrinkAndBullet] = EnumDefine.SpecialPackType.DrinkAndBullet,

    [ActivityType.RuYueLishaSea] = EnumDefine.SpecialPackType.RuYueLishaSea,
    [ActivityType.ArxSea] = EnumDefine.SpecialPackType.ArxSea,
    [ActivityType.XczSea] = EnumDefine.SpecialPackType.XczSea,
    [ActivityType.BuPoSea] = EnumDefine.SpecialPackType.BuPoSea,

    [ActivityType.LakeBgm] = EnumDefine.SpecialPackType.SummerLakeBgm,
    [ActivityType.YaZiGift] = EnumDefine.SpecialPackType.YaZiGift,
    [ActivityType.AiErQian] = EnumDefine.SpecialPackType.AiErQian,
    [ActivityType.MengMuXiuJingHuaGift] = EnumDefine.SpecialPackType.MengMuXiuJingHuaGift,
    [ActivityType.RuYueXiaYingGift] = EnumDefine.SpecialPackType.RuYueXiaYingGift,
    [ActivityType.ShuangZiYePangGift] = EnumDefine.SpecialPackType.ShuangZiYePangGift,
    [ActivityType.HuWuYuBgmGift] = EnumDefine.SpecialPackType.HuWuYuBgmGift,
    [ActivityType.BuPoSpGift] = EnumDefine.SpecialPackType.BuPoSpGift,
    [ActivityType.AKScence] = EnumDefine.SpecialPackType.AKScence,
    [ActivityType.AuroSp] = EnumDefine.SpecialPackType.AuroSp,
}

local ZhengheActivityTypeToSpecialPackMap = {
    [ActivityType.SpecialPackBanner1] = EnumDefine.SpecialPackType.SpeedFastIntegrate,
    [ActivityType.SpecialPackBanner2] = EnumDefine.SpecialPackType.SpeedFastIntegrate,
    [ActivityType.SpecialPackBanner3] = EnumDefine.SpecialPackType.SpeedFastIntegrate,
    [ActivityType.SpecialPackBanner4] = EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate,
    [ActivityType.SpecialPackBanner5] = EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate,
}

function M:ctor(parent)
    self.parent = parent
    self.show_banner_list = {}
end

function M:GetBannerConfig()
    return banner_config
end

--生成banner数据
function M:GenShowBanner(is_show_double,data)

    -----------------------------------------由活动产生------------------------------
    local list = {}
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_list_data = activityModel:GetActivityList()
    local srvTime = CommonHelper.GetCurrSrvTime()
    if activity_list_data ~= nil then
        for _, activity_data in ipairs(activity_list_data) do
            local target_data = banner_config[activity_data.activityType]
            if target_data then
                if ActivityTypeToSpecialPackMap[activity_data.activityType] then
                    local giftData = activityModel:GetSpecialPackByType(ActivityTypeToSpecialPackMap[activity_data.activityType])
                    if giftData then
                        if giftData.expiredAt == 0 or srvTime < giftData.expiredAt then
                            target_data.startTime = activity_data.startTime
                            target_data.endTime = activity_data.endTime
                            target_data.activityId = activity_data.activityId
                            table.insert(list,target_data)
                        end
                    end
                else
                    target_data.startTime = activity_data.startTime
                    if activity_data.activityType == EnumDefine.ActivityType.ActAwStamp then
                        target_data.endTime = 1728503999
                    else
                        target_data.endTime = activity_data.endTime
                    end
                    target_data.activityId = activity_data.activityId
                    table.insert(list,target_data)
                end
            end
        end
    end
    -----------------------------------------常规------------------------------
    -- 新手礼包
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local giftDataQM = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewGiftQM)
    local giftDataHN = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewGiftHN)
    if giftDataQM then
        if giftDataQM.expiredAt == 0 or srvTime < giftDataQM.expiredAt then
            table.insert(list, banner_config[90000])
        end
    end

    if giftDataHN then
        if giftDataHN.expiredAt == 0 or srvTime < giftDataHN.expiredAt then
            table.insert(list, banner_config[90001])
        end
    end
    --整合礼包
    for type,specialPackType in pairs(ZhengheActivityTypeToSpecialPackMap) do
        local giftData = activityModel:GetSpecialPackByType(specialPackType)
        if giftData then
            if giftData.expiredAt == 0 or srvTime < giftData.expiredAt then
                local target_data = banner_config[type]
                local product_info = giftData.nestedGifts[1].discountGiftBagInfo[1]
                target_data.startTime = product_info.startTime
                target_data.endTime = product_info.endTime
                table.insert(list, target_data)
            end
        end
    end
    --双倍
    if is_show_double then
        table.insert(list, banner_config[100000])
    end
    --月卡：固定展示
    table.insert(list,banner_config[200000])
    --首充
    if data.isFirstBag then
        table.insert(list,banner_config[300000])
    end
    -- 福利点数
    if #list < 5 then
        table.insert(list,banner_config[400000])
    end
    self.show_banner_list = list

    table.sort(list,function(a,b)
        return a.sort < b.sort
    end)
    return list
end

function M:OnClickPageItem(banner_idx)
    local data = self.show_banner_list[banner_idx]
    if data and data.click then
        self[data.click](self,data)
        if data.log then
            CommonHelper.GameFlowLog(data.log)
        end
    end
end

function M:Reset()
    self.parent = nil
    self.show_banner_list = {}
end

-------------------------------------------------------------
--首充双倍
function M:OnClickRechargeDouble(data)
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
end

--储值
function M:OnClickRecharge(data)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.FirstPay)
end

--月卡
function M:OnClickMonthCard(data)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.VipPay);
    CommonHelper.GameFlowLog("monthlycard_feature_click")
end

--福利
function M:OnClickWefare(data)
    UIHelper.ShowView(UIViewDef.WelfareTip)
end

--首充重置
function M:OnClickRechargeReset(data)
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickBunnyGirlSkin(data)
    self.parent.jump_skin_id = 1000402
    self.parent:SetSelectMenu(EnumDefine.storeFirst.skin)
end

function M:OnClickAnniversaryCopy()

    self.parent.jump_skin_id = 1000204
    self.parent:SetSelectMenu(EnumDefine.storeFirst.skin)
end

function M:OnClickOneRoundFight( ... )
    self.parent:SetSelectMenu(EnumDefine.storeFirst.giftBag)
end

function M:OnClickBannerAnniv()
    self.parent:SetSelectMenu(EnumDefine.storeFirst.giftBag)
end

function M:OnClickAleFSDrawGift()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

function M:OnClickBigGift()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

function M:OnClickActAwStamp()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local act_data = activityModel:GetAimActivityByType(EnumDefine.ActivityType.ActAwStamp)
    if act_data then
        UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.AnotherWorldStamp)  
    end   
    CommonHelper.GameFlowLog("shop2_stamp_card_banner_click")     
end

function M:OnClickPassReward()
    ---@type PassRewardModel
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    if PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    UIHelper.ShowView(UIViewDef.PassRewardMain)
end


function M:OnClickDrGiftWuQie()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.DrGiftWuQie)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.DrGiftWuQie)
end

function M:OnClickDrGiftSailei()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.DrGiftSailei)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.DrGiftSailei)
end


function M:OnClickPackSummer()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.SummerBgm)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.SummerBgm)
end


function M:OnClickDrGiftJiangDao()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.DrGiftJiangDao)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.DrGiftJiangDao)
end

function M:OnClickDrGiftMiaoMu()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.DrGiftMiaoMu)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.DrGiftMiaoMu)
end


function M:OnClickHeartJump()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.HeartJump)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
   --[[ CommonHelper.GameFlowLog("feature_specialpack2_shop2_banner_click",nil,nil,1002102)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.SpeedFastIntegrate,1002102)]]
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.HeartJump)
end

function M:OnClickHeartHot()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.HeartHot)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    --CommonHelper.GameFlowLog("feature_specialpack2_shop2_banner_click",nil,nil,1000403)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.HeartHot)
end

function M:OnClickSprintFlowers()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.SprintFlowers)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    --CommonHelper.GameFlowLog("feature_specialpack2_shop2_banner_click",nil,nil,1000503)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.SprintFlowers)
end

function M:OnClickWarmthSpring()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.WarmthSpring)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.WarmthSpring)
end

function M:OnClickWuYueNv()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.WuYueNew)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.WuYueNew)
end

function M:OnClickMengMu()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.RainStorehouse)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.RainStorehouse)
end

function M:OnClickFengjian()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.FengJian)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.FengJian)
end

function M:OnClickHappySpring()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.HappySpring)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.HappySpring)
end

function M:OnClickPackCherryTime()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.CherryTime)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.CherryTime)
end

function M:OnClickSeasidePractice()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.SeasidePractice)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.SeasidePractice)
end

function M:OnClickGiftBagFox()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.LovelyFox)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.LovelyFox)
end


function M:OnClickSpecialPackBanner4()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    CommonHelper.GameFlowLog("feature_specialpack2_shop2_banner_click",nil,nil,1001402)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate,1001402)
end

function M:OnClickSpecialPackBanner5()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    CommonHelper.GameFlowLog("feature_specialpack2_shop2_banner_click",nil,nil,1000603)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate,1000603)
end

function M:OnClickBagPackEmo()
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.DrinkAndBullet)
end

function M:OnClickBannerQianShu()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.LycoriQianShu)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.LycoriQianShu)
end

function M:OnClickBannerLongNai()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.LycoriLongNai)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.LycoriLongNai)
end

function M:OnClickBannerRuiXi()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.LycoriRuiXi)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.LycoriRuiXi)
end

function M:OnClickBannerHuTao()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.LycoriHuTao)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.LycoriHuTao)
end

function M:OnClickBannerQMgift()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.NewGiftQM)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.NewGiftQM)
end

function M:OnClickBannerHNgift()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.NewGiftHN)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.NewGiftHN)
end

function  M:OnClickThoughtBgm()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.ThoughtsBgm)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    CommonHelper.GameFlowLog("feature_BGMpack_shop_banner_click",nil,nil,25003)
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.ThoughtsBgm)
end

function M:OnClickLyDrawBag()
    self.parent:SetSelectMenu(EnumDefine.storeFirst.giftBag)
end

function M:OnClickLovelySong()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.LovelySong)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.LovelySong)
end

function M:OnClickKokuraWed()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.KoKuraWed)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.KoKuraWed)
end

function M:OnClickSpaToho()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.SpaToho)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.SpaToho)
end

function M:OnClickYangCaiGift()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.YangCai)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.YangCai)
end


function M:OnClickYearRoundXiaoCangZou()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.YearRoundXiaoCangZou)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.YearRoundXiaoCangZou)
end

function M:OnClickYearRoundAlice()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.YearRoundAlice)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.YearRoundAlice)
end

function M:OnClickYearRoundBuPo()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.YearRoundBuPo)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.YearRoundBuPo)
end

function M:OnClickOldTimes()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.OldTimes)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.OldTimes)
end

function M:OnClickYaZiGift()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.YaZiGift)
end

function M:OnClickLakeBgm()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.SummerLakeBgm)
end

function M:OnClickAnniversary2Gift()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

function M:OnClickYearRoundOutfits()
    UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skin)
end

function M:OnClickCrystalClear()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.CrystalClear)
end

function M:OnClickBliss()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.Bliss)
end

function M:OnClickCherryNight()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.CherryNight)
end

function M:OnClickChasingWaves()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.ChasingWaves)
end

function M:OnClickSpecialBuPoSea()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.BuPoSea)
end

function M:OnClickSpecialArxSea()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.ArxSea)
end

function M:OnClickSpecialRuYueLishaSea()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.RuYueLishaSea)
end

function M:OnClickSpecialXczSea()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.XczSea)
end

function M:OnClickSummerFuke()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.SeasidePractice)
end

function M:OnClickSpecialPackBanner(specialPackType)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(specialPackType)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,specialPackType)
end

function M:OnClickSpecialLive()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.SpecialLive)
end

function M:OnClickCharm()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.Charm)
end

function M:OnClickPurity()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.Purity)
end

function M:OnClickAlxGift()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.AlxGift)
end

function M:OnClickThxyGift()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.ThxyGift)
end

function M:OnClickByfnGift()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.ByfnGift)
end

function M:OnClickDreamLand()
    self:OnClickSpecialPackBanner(EnumDefine.SpecialPackType.DreamLand)
end

function M:OnClickCustomGift()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

function M:OnClickHWCopy()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local data = activityModel:GetActivityData(EnumDefine.ActivityType.SaleSkinHWCopy)
    if data then
        self.parent.jump_skin_id = 1000703
        self.parent:SetSelectMenu(EnumDefine.storeFirst.skin)
    end
end

function M:OnClickMagicGril()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.MagicGril)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.MagicGril)
end

function M:OnClickSoldier()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.WinSoldier)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.WinSoldier)
end

function M:OnClickCopyChristmastSkin()
    self.parent.jump_skin_id = 1001002
    self.parent:SetSelectMenu(EnumDefine.storeFirst.skin)
end

function M:OnClickFestive()
    self.parent.jump_skin_id = 1000303
    self.parent:SetSelectMenu(EnumDefine.storeFirst.skin)
end

function M:OnClickPackChristmasEve()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.ChristmasEve)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.ChristmasEve)
end

function M:OnClickBagChristmakDraw()
    self.parent:SetSelectMenu(EnumDefine.storeFirst.giftBag)
end

function M:OnClickWeddingDress()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.WeddingDress)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.WeddingDress)
end


function M:OnClickPackBaihe()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.MoPackBaiHe)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.MoPackBaiHe)
end

function M:OnClickPackLinQi()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.MoPackLinQi)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.MoPackLinQi)
end

function M:OnClickPackKeLuoAi()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.MoPackKeLuoAi)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.MoPackKeLuoAi)
end

function M:OnClickPackNuoAiEr()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isPassed = activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.MoPackNuoAiEr)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.MoPackNuoAiEr)
end

function M:OnClickMoLinkGift()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

function M:OnClickSgXZGift()
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.SgXZGift)
end

function M:OnClickSgHLXGift()
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.SgHLXGift)
end

function M:OnClickSgZYLGift()
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.SgZYLGift)
end

function M:OnClickSgLYGift()
    UIHelper.ShowView(UIViewDef.SpecialPack,true,EnumDefine.SpecialPackType.SgLYGift)
end

return M