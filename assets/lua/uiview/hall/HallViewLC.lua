
--[[
    大厅左边部分
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

--[[
    banner排序 
    固定的3个
    3.月卡
    2.社群
    1.签到
    后续活动从10开始
]]

local activity_config = {
    [EnumDefine.ActivityType.NewbieArea] = {
        --banner = "sevendays_img_homerbanner",
        --banner = "main_btn_banner",
        banner_sort = 10,
        btnName = "newCaptain",
        click = "OnClickNewCaptain",
        isNormal = true,
        redNodeName=RedEnumDefine.RedName.NewbieArea,
    },
    [EnumDefine.ActivityType.Sing] = {
        --banner = "homepage_img_qiridenglu",
        banner = "main_banner_7ri",
        --btnName = "signIn",
        --click = "OnClickSignIn"
        banner_sort = 1, --banner的排序， 值越大排越前
        can_remove = true, --超过5个后可以被移除的活动
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.JoinCommunity] = {
        --banner = "invitation_img_homebanner",
        banner = "main_banner_shequn",
        banner_sort = 2,
        can_remove = true, --超过5个后可以被移除的活动
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Vip] = {
        banner = "main_banner_yueka",
        banner_sort = 3,
        can_remove = true, --超过5个后可以被移除的活动
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.NewerSevenDays] = {
        --banner = "sevendays_img_homerbanner",
        --banner = "main_btn_banner",
        banner_sort = 10,
        btnName = "sevenDay",
        click = "OnClickSevenDay",
    },
    [EnumDefine.ActivityType.Game] = {
        --banner = "event_secrettrip_img_homebanner",
        --banner = "main_btn_banner",
        banner_sort = 11,
    },
    [EnumDefine.ActivityType.Obon] = {
        --banner = "ObonLantern_img_homebanner",
        --banner = "main_btn_banner",
        banner_sort = 14,
        btnName = "obon",
        click = "OnClickObon",
        logEntryKey = "event_2022bon_entry_click",
        logBannerKey = "event_2022bon_banner_click",
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Survey] = {
        btnName = "survey",
        redNodeName = RedEnumDefine.RedName.ActivitySurvey,
        banner_sort = 15,
        click = "OnClickSurvey",
        activity_id = Configuration.const_config.ActivitySurveyId.int_value,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.NewbieSurvey] = {
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Steam] = {
        --banner = "steam_img_homebanner",
        --banner = "main_btn_banner",
        banner_sort = 16,
        --btnName = "steamBtn",
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Challenge] = {
        --banner = "blazingsoul_img_homebanner",
        --banner = "main_btn_banner",
        banner_sort = 17,
        btnName = "challenge",
        click = "OnClickChallenge",
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Sale] = {
        banner = "homepage_skin_back_banner",
        --banner = "main_btn_banner",
        banner_sort = 26,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.DrawPool] = {
        --banner = "limitedtimegacha_img_homebanner",
        --banner = "main_btn_banner",
        banner_sort = 20,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Outfit] = {
        --banner = "outfit",
        --banner = "main_btn_banner",
        banner_sort = 22,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Anniversary2Melody] = {
        banner = "main_banner_ylhz",
        btnName = "anniversary2Melody",
        click = "OnClickAnniversary2Melody",
        banner_sort = 140,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.Xmas] = {
        banner = "main_banner_christmas22",
        btnName = "christmas",
        click = "OnClickChristmas",
        banner_sort = 30,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.XmasSkin] = {
        banner = "main_banner_xmas_skin",
       -- btnName = "christmas",
        --click = "OnClickChristmas",
        banner_sort = 29,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.XmasPacket] = {
        banner = "main_banner_christmaspack",
        banner_sort = 28,
    },
    [EnumDefine.ActivityType.FirstChargeReset] = {
        banner = "homepage_firsttop-up_banner",
        banner_sort = 22,
    },
    [EnumDefine.ActivityType.NewYear] = {
        --banner = "homepage_firsttop-up_banner",
        banner_sort = 40,
        is_center_reddot = true, --是否影响活动中心得按钮红点
    },
     [EnumDefine.ActivityType.AnniversarySign] = {
        --banner = "homepage_firsttop-up_banner",
        banner_sort = 42,
        is_center_reddot = true, --是否影响活动中心得按钮红点
    },
    [EnumDefine.ActivityType.NewYearSkin] = {
        banner = "main_banner_festive",
        banner_sort = 41,
        is_center_reddot = true,
    },
    
    [EnumDefine.ActivityType.AnniversaryAllRoleSkins] = { --全皮肤复刻
        banner_sort = 43,
        banner = "main_banner_allskin",
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Anniversary] = {
        banner_sort = 44,
        banner = "main_banner_star",
        btnName = "anniversary",
        click = "OnClickAnniversary",
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.AnniversaryGift] = { --周年庆礼包
        banner_sort = 45,
        banner = "main_banner_Anniv",
    },
    [EnumDefine.ActivityType.AnniversaryLucky] = { --周年庆自选福袋
        banner_sort = 139,
        banner = "main_banner_zhounianfudai",
        click = "OnClickCustomGift",
    },
    [EnumDefine.ActivityType.AnnualReport] = { --年度报告
        banner_sort = 47,
        click = "OnClickAnnualReport",
        btnName = "annualReport",
        activity_id = 34004,
        is_center_reddot = true, --是否影响活动中心得按钮红点
    },
    [EnumDefine.ActivityType.AnniversaryNewSkin] = { --周年庆皮肤
        banner_sort = 48,
        banner = "main_banner_1anniversary",
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.AnniversaryCardPool] = { --周年限定卡池
        banner_sort = 49,
        banner = "main_banner_Haematosis",
    },
    [EnumDefine.ActivityType.KukiCardPool] = {
        banner_sort = 51,
        banner = "main_banner_Kuki",
    },
    [EnumDefine.ActivityType.StageSurvey] = {
        banner_sort = 52,
        is_center_reddot = true, --是否影响活动中心得按钮红点
    },

    [EnumDefine.ActivityType.AliceCardPool] = {--爱丽丝卡池
        banner_sort = 53,
        banner = "main_banner_alice",
    },
    [EnumDefine.ActivityType.ClubGuess] = { --一番街cup
       -- banner = "main_banner_yifanjiecup",
        banner_sort = 54,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.ClubGuess_1] = { --一番街cup1
       -- banner = "main_banner_yifanjiecup",
        banner_sort = 54,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.ClubGuess_2] = { --一番街cup2
       -- banner = "main_banner_yifanjiecup",
        banner_sort = 54,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.WhiteLoverGift] = { --抽卡券礼包
        banner_sort = 55,
        banner = "main_banner_Valentine",
    },
    [EnumDefine.ActivityType.WhiteLoverSaleSkin] = {
        banner_sort = 56,
        banner = "main_banner_valentine_vol",
    },
    [EnumDefine.ActivityType.HujiCardPool] = {
        banner_sort = 58,
        banner = "main_banner_huji",
    },
    [EnumDefine.ActivityType.ShirahaCardPool] = {
        banner_sort = 59,
        banner = "main_banner_asuka",
    },
    [EnumDefine.ActivityType.BindMail] = {
        banner_sort = 60,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.SaekoCardPool] = {
        banner_sort = 61,
        banner = "main_banner_saeko",
    },

    [EnumDefine.ActivityType.CherrySkinCopy] = {
        banner_sort = 62, 
        banner = "main_banner_spring",
    },
    [EnumDefine.ActivityType.CherryFestival] = {
        banner_sort = 63,
        banner = "main_banner_sakuramatsuri",
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.AmamiAndKukiPool] = {
        banner_sort = 64, 
        banner = "main_banner_sakura23",
    },
    [EnumDefine.ActivityType.CherrySkin] = { --樱花皮肤
        banner_sort = 65,
        banner = "sakuramatsuri_img_banner400",
    },

    [EnumDefine.ActivityType.YurikaAndAthenaPool] = {
        banner_sort = 67,
        banner = "main_banner_oursummer",
    },

    [EnumDefine.ActivityType.SummerSkinYesterDay] = {
        banner_sort = 68,
        banner = "main_banner_seamemories", 
    },

    [EnumDefine.ActivityType.NewbePool] = {
        banner_sort = 69,
        banner = "main_banner_xinshoukachi",
    },
    [EnumDefine.ActivityType.SummerLiveDrawCardBag] = {
        banner_sort = 70,
        banner = "main_banner_summerpack",
    },

    [EnumDefine.ActivityType.SummerNewSkin] = {
        banner_sort = 71,
        banner = "main_banner_banner2023", 
    },
    [EnumDefine.ActivityType.SummerLive2023] = {
        banner_sort = 72,
        btnName = "sumberLive",
        banner = "main_summer_img_400banner",
        click = "OnClickSumberLive",
    },
    [EnumDefine.ActivityType.GrandPrixTournament] = {
        banner_sort = 20,
        is_center_reddot = true,
    },

    --7月14号
    [EnumDefine.ActivityType.NatsuumiAndSaotomePool] = { --非新角色卡池
        banner_sort = 76,
        banner = "main_banner_15fuke",
    },
    [EnumDefine.ActivityType.AnniversaryCopy] = { --复刻造型
        banner_sort = 77,
        banner = "main_banner_15pifufuke",
    }, 
    [EnumDefine.ActivityType.OneRoundPackets] = {
        banner_sort = 78,
        banner = "main_banner_golden",
    },
    [EnumDefine.ActivityType.DrawCardPack] = { --抽卡卷礼包
        banner_sort = 79,
        banner = "main_banner_Anniv_15",
    },
    [EnumDefine.ActivityType.BunnyGirlSkin] = { --兔女郎造型
        banner_sort = 80,
        banner = "main_banner_enomiya",
    },
    [EnumDefine.ActivityType.OneRoundFight] = {
        banner_sort = 81,
        btnName = "oneRoundFight",
        click = "OnClickOneRoundFight",
        banner = "main_banner_yijuzhan",
    },
    
    [EnumDefine.ActivityType.CruiseShip] = { --游轮活动
        banner_sort = 82,
        btnName = "cruiseShip",
        click = "OnClickCruiseShip",
        banner = "main_banner_1_5zhounian",
    },

    [EnumDefine.ActivityType.MahjongStrongest] = { --麻雀最强战
        banner_sort = 85,
        btnName = "mahjongStrongest",
        activity_id = 83001,
        click = "OnClickMahjongStrongest",
    },
    [EnumDefine.ActivityType.ComeBack] = { --回归（常驻的）
        btnName = "comeBack",
        click = "OnClickComeBack",
        isNormal = true,
    },
    [EnumDefine.ActivityType.JanMaruPool] = {
        banner_sort = 86,
        banner = "main_banner_quewan",
    },
    [EnumDefine.ActivityType.StarActivity] = { --风林火山
        banner_sort = 86,
        btnName = "starActivityBtn",
        --banner = "main_banner_flhs", --策划要求banner隐藏
        activity_id = 253001,
        click = "OnClickStarActivityBtn",
    },
    --雨声回忆联动 礼包屏蔽
    [EnumDefine.ActivityType.MichiyukiShiotsukiPool] = {
        banner_sort = 92,
        banner = "main_banner_taxyydx",
    },
    [EnumDefine.ActivityType.HeartJump] = {
        banner_sort = 93,
        banner = "main_banner_racingangel",
    },

    [EnumDefine.ActivityType.LycorisSkinSale] = {
        banner_sort = 97,
        banner = "main_banner_lycoris"
    },
    -- [EnumDefine.ActivityType.LycorisRecoil] = {
    --     banner_sort = 98,
    --     banner = "main_banner_lkls",
    --     btnName = "lycorisRecoil",
    --     click = "OnClickLycorisRecoil",
    -- },
    [EnumDefine.ActivityType.LycoriCardPool] = {
        banner_sort = 99,
        banner = "main_banner_likelisi",
    },
  
    ---------------------------
    [EnumDefine.ActivityType.CopyNaoYaPool] = {
        banner_sort = 101,
        banner = "main_banner_glorious",
    },
    [EnumDefine.ActivityType.NatsuumiAndSaotome2] = {
        banner_sort = 102,
        banner = "announcement_img_586banner_halloween",
    },
    [EnumDefine.ActivityType.SaleSkinHWCopy] = {
        banner_sort = 104,
        banner = "main_mvzy_banner",
    },
    [EnumDefine.ActivityType.SaleSkinHWNew] = {
        banner_sort = 105,
        banner = "main_yyhj_banner",
    },
    [EnumDefine.ActivityType.Halloween2023] = {
        banner = "main_banner_halloween2023",
        banner_sort = 106,
        btnName = "halloween",
        click = "OnClickHalloween",
        is_center_reddot = false,
    },

    [EnumDefine.ActivityType.InviteUser] = {
        --banner = "outfit",
        --banner = "main_btn_banner",
        banner_sort = 108,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.ShiningLadder] = {
        banner_sort = 108,
        banner = "main_banner_radiant",
        btnName = "shiningLadder",
        click = "OnClickShiningLadder",
        is_center_reddot = false,
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.ResplendentLadder] = {
        banner_sort = 108,
        banner = "main_banner_radiant",
        btnName = "resplendentLadder",
        click = "OnClickResplendentLadder",
        is_center_reddot = false,
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.HujiNewPool] = {
        banner_sort = 109,
        banner = "main_banner_buerzhentan",
    },
    [EnumDefine.ActivityType.YurikaNewPool] = {
        banner_sort = 110,
        banner = "main_banner_yadiannafuke",
    },

    --2023圣诞
    [EnumDefine.ActivityType.BagChristmasDraw] = {
        banner_sort = 121,
        banner = "main_banner_christmaspack"
    },
    [EnumDefine.ActivityType.CopyChristmasSkin] = {
        banner_sort = 123,
        banner = "main_banner_xuezhixiafuke"
    },
    [EnumDefine.ActivityType.AliceAndMeniaUp] = {
        banner_sort = 124,
        banner = "main_banner_meiai",
    },
    [EnumDefine.ActivityType.NewSkinChristmas] = {
        banner_sort = 125,
        banner = "main_banner_bingjingtonghua"
    },
    [EnumDefine.ActivityType.MagicRealm] = {
        banner_sort = 126,
        btnName = "magicRealm",
        banner = "main_sdhd_banner",
        click = "OnClickMagicRealm",
    },    
    [EnumDefine.ActivityType.TachPool] = {
        banner_sort = 127,
        banner = "main_banner_Tachibana",
    },
    [EnumDefine.ActivityType.YangCaiPool] = {
        banner_sort = 128,
        banner = "main_yangcai_banner",
    },
    [EnumDefine.ActivityType.SaleHWFestive] = {
        banner = "main_banner_festive",
        banner_sort = 129,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.TohoPool] = {
        banner_sort = 130,
        banner = "main_banner_Toho",
    },
    [EnumDefine.ActivityType.MichiyukiAndIkukoPool] = {
        banner_sort = 131,
        banner = "main_banner_HaraMichiyuki",
    },
    [EnumDefine.ActivityType.Festivecountdown] = {
        banner = "main_banner_festivecountdown",
        banner_sort = 132,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.AuRoRaPool] = {
        banner_sort = 136,
        banner = "main_banner_Haematosis",
    },
    [EnumDefine.ActivityType.TransPool1] = {
        banner = "main_banner_2th",
        banner_sort = 135,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.TransPool2] = {
        banner = "main_banner_2th",
        banner_sort = 135,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.TransPool3] = {
        banner = "main_banner_2th",
        banner_sort = 135,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.TransPool4] = {
        banner = "main_banner_2th",
        banner_sort = 135,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.TransPool5] = {
        banner = "main_banner_2th",
        banner_sort = 135,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.KillerPrincess] = {
        banner = "main_banner_killerprincess",
        banner_sort = 141,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.YearRoundOutfits] = {
        banner = "main_banner_niandujingxuan",
        banner_sort = 138,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.RainMem] = { --雨声回忆
        banner = "main_banner_rainMem",
        banner_sort = 133,
        btnName = "rainMemBtn",
        activity_id = 213001,
        click = "OnClickRainMemBtn",
    },
    [EnumDefine.ActivityType.MoSign] = { --联动活动
        --banner = "main_banner_rainMem",
        --banner_sort = 133,
        btnName = "linkageSignBtn",
        activity_id = 220001,
        click = "OnClickMoSignBtn",
    },
    [EnumDefine.ActivityType.MoShopSkin] = {
        banner = "mo_skin_banner",
        banner_sort = 142,
    },
    [EnumDefine.ActivityType.MoCardPool] = {
        banner = "mo_banner",
        banner_sort = 143, 
    },
    [EnumDefine.ActivityType.AfterSchool] = {
        banner_sort = 144,
        btnName = "afterSchoolSignBtn",
        banner = "main_banner_fangkehou",
        click = "OnClickAfterSchool",
    },
    [EnumDefine.ActivityType.YuanDaoXue] = {
        banner = "main_banner_yuandaoxue",
        banner_sort = 149, 
    },

    [EnumDefine.ActivityType.HedgeSecret] = {
        banner_sort = 151,
        btnName = "hedgeSecretBtn",
        banner = "main_banner_secrettrip",
        click = "OnClickSecretActivity",
        show_countdown_time = true,
    },
    
    --[[[EnumDefine.ActivityType.ClothDraw] = {
        banner_sort = 152,
        btnName = "clothDrawBtn",
        --banner = "main_banner_fangkehou",
        click = "OnClickClothDraw",
    },]]


    ---5.30号排序
    [EnumDefine.ActivityType.FantasyAdv2] = {
        banner_sort = 200,
        banner = "main_banner_qiouzhilv",
        click = "OnClickWhiteLover",
        btnName = "whitelover",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.AlxPool] = {
        banner_sort = 199,
        banner = "main_banner_alx",
    },
    [EnumDefine.ActivityType.ByfnPool] = {
        banner_sort = 197,
        banner = "main_banner_byth",
    },
    [EnumDefine.ActivityType.XiaHaiAndXiaoCangZou] = {
        banner = "main_banner_Beacon",
        banner_sort = 196,
    },
    [EnumDefine.ActivityType.AKSign] = { --DR
        --banner = "main_banner_rainMem",
        --banner_sort = 133,
        btnName = "akLinkageSignBtn",
        activity_id = 285001,
        click = "OnClickAKSignBtn",
    },
    [EnumDefine.ActivityType.DRLinkage] = {
        banner_sort = 250,
        btnName = "dRLinkageBtn",
        banner = "drbanner",
        click = "OnClickDRLinkageBtn",
    },
    [EnumDefine.ActivityType.DrFemale] = {
        banner_sort = 249,
        banner = "dr_main_banner",
    },

    [EnumDefine.ActivityType.MoegiharaAndKazama] = {
        banner = "main_banner_mengmu",
        banner_sort = 246,
    },
    [EnumDefine.ActivityType.XczAndWynPool] = {
        banner_sort = 245,
        banner = "xczandwyn_banner",
    },
    [EnumDefine.ActivityType.FuwaMahiru] = {
        banner_sort = 244,
        banner = "main_banner_bupo",
    },


    --8.01版本排序
 
    [EnumDefine.ActivityType.AnnualSummer] = { --AnnualSummer
        banner = "main_banner_feiseshengxia",
        banner_sort = 501,
        btnName = "annualSummerBtn",
        activity_id = 248001,
        click = "OnClickAnnualSummerBtn",
    },
    [EnumDefine.ActivityType.ActRuyueLiShaPool] = {
        banner_sort = 500,
        banner = "left_main_ruyue_banner",
    },
    [EnumDefine.ActivityType.Yuzhu] = {
        banner = "main_banner_yz",
        banner_sort = 499,
        is_center_reddot = false,
    },
    [EnumDefine.ActivityType.EnomiyaMioPool] = { --新角色卡池
        banner_sort = 498,
        banner = "main_banner_mio",
    },
    [EnumDefine.ActivityType.ActArxAndYdxPool] = {
        banner_sort = 496,
        banner = "left_main_axydx_banner",
    },
    [EnumDefine.ActivityType.ActBpAndFnPool] = {
        banner_sort = 495,
        banner = "main_banner_weishizhiju",
    },
    [EnumDefine.ActivityType.ActXczAndYwPool] = {
        banner_sort = 494,
        banner = "main_banner_shanyaoruni",
    },
    [EnumDefine.ActivityType.SgSign] = { --DR
        --banner = "main_banner_rainMem",
        --banner_sort = 133,
        btnName = "sgSignBtn",
        activity_id = 249001,
        click = "OnClickSgSignBtn",
    },

    --9.05
    [EnumDefine.ActivityType.NatsuumiMarinCardPool] = { --10009卡池
        banner_sort = 515,
        banner = "draw_xh_banner",
    },
    [EnumDefine.ActivityType.SGLabMem] = { --SG测试
        banner_sort = 513,
        btnName = "sgLabmemBtn",
        click = "OnClickSgLabMem",
    },
   -- [EnumDefine.ActivityType.ActSg] = { --SG主活动
   --     banner_sort = 511,
   --     banner = "main_banner_SG",
   --     btnName = "actSgBtn",
   --     click = "OnClickActSg",
   --},
    [EnumDefine.ActivityType.TransformerAct] = {
        banner_sort = 512,
        btnName = "transformerActBtn",
        activity_id = 263001,
        click = "OnClickTransformerActBtn",
    },
    --[EnumDefine.ActivityType.SgFemale] = {
    --    banner_sort = 511,
    --    banner = "sg_pool_main_banner",
    --},
    [EnumDefine.ActivityType.BigGift] = {
        banner_sort = 510,
        banner = "biggift_main_banner",
    },
    --9.30
    [EnumDefine.ActivityType.FuriousSprintReprint] = {
        banner_sort = 530,
        banner = "main_banner_jisukuangbiao",
        btnName = "furiousSprintReprintBtn",
        activity_id = 252001,
        click = "OnClickFuriousSprintReprint",
    },
    [EnumDefine.ActivityType.LqHyzPool] = {
        --冷泉绘芽子
        banner_sort = 529,
        banner = "left_main_lqhyz_banner",
    },
    [EnumDefine.ActivityType.PassReward] = {
        banner_sort = 528,
        btnName = "passRewardBtn",
        banner = "passreward_banner",
        click = "OnClickPassRewardBtn",
    },
    [EnumDefine.ActivityType.ShirahaCardNewPool] = {
        --白羽飞鸟
        banner_sort = 527,
        banner = "left_main_fn_banner",
    },
    --[EnumDefine.ActivityType.WuYueNew] = {
    --    banner = "main_banner_baihe",
    --    banner_sort = 526,
    --},
    --[EnumDefine.ActivityType.DongFangAndYangCai] = {
    --    banner = "main_banner_sishuichanliu",
    --    banner_sort = 525,
    --},
    [EnumDefine.ActivityType.KokuraPool] = {
        --小仓奏
        banner_sort = 524,
        banner = "left_main_xcz_banner",
    },
    [EnumDefine.ActivityType.SaekoAndRenshinPool] = {
        --酒鬼连心&五十岚纱子卡池
        banner_sort = 523,
        banner = "main_banner_kuangbiao",
    },
    [EnumDefine.ActivityType.ZhaoMuFuke2] = {
        banner_sort = 522,
        banner = "main_banner_universal",
    },

    --10.15
    [EnumDefine.ActivityType.ActSg] = {
        --SG主活动
        banner_sort = 540,
        banner = "main_banner_SG",
        btnName = "actSgBtn",
        click = "OnClickActSg",
    },
    [EnumDefine.ActivityType.SgFemale] = {
        --Sg女池
        banner_sort = 539,
        banner = "sg_pool_main_banner",
    },
    [EnumDefine.ActivityType.BpAndAxPool] = {
        --不破真昼&艾尔茜卡池
        banner_sort = 538,
        banner = "bp_ax_pool_main_banner",
    },
    [EnumDefine.ActivityType.WuYueNew] = {
        --五月女新卡池
        banner = "main_banner_baihe",
        banner_sort = 537,
    },
    [EnumDefine.ActivityType.DongFangAndYangCai] = {
        --东方凪&犬饲阳菜卡池
        banner = "main_banner_sishuichanliu",
        banner_sort = 536,
    },
    [EnumDefine.ActivityType.LycorisDrawCardBag] = {
        banner_sort = 535,
        banner = "main_banner_xlink"
    },
    [EnumDefine.ActivityType.XczYdxPool] = {
        banner_sort = 535,
        banner = "main_banner_shishanghegudian"
    },

    --11.15
    [EnumDefine.ActivityType.Cyberpunk] = {
        banner = "main_banner_SG",
        btnName = "cyberpunkBtn",
        click = "OnClickCyberpunk",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.NormalSign] = {
        banner = "",
        btnName = "normalSignBtn",
        click = "OnClickNormalSign",
    },
    --[[[EnumDefine.ActivityType.YdxClothDraw] = {
        banner = "",
        btnName = "ydxDrawBtn",
        click = "OnClickYdxDraw",
    },]]
    [EnumDefine.ActivityType.AIChallenge] = {
        banner = "",
        btnName = "aIChallengeBtn",
        click="OnClickAIChallenge",
        show_countdown_time = true,
        show_notice=true,--是否需要显示公示期
        --is_center_reddot=true,
    },
    [EnumDefine.ActivityType.DreamFox] = {
        btnName = "dreamFoxBtn",
        banner = "",
        click = "OnClickDreamFoxBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.AK] = {
        btnName = "aK2PBtn",
        banner = "",
        click = "OnClickAK2PBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.AKBattle] = {
        btnName = "aKBattleBtn",
        banner = "",
        click = "OnClickAKBattleBtn",
        show_countdown_time = true,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.ActivityLantern] = {
        btnName = "lanternBtn",
        banner = "",
        click = "OnClickLanternBtn",
        show_countdown_time = true,
        --is_center_reddot = true,
    },
    [EnumDefine.ActivityType.VamAvatar] = {
        is_center_reddot = true, --头像框活动
    },
    [EnumDefine.ActivityType.SpringSport] = {
        btnName = "springSportBtn",
        banner = "",
        click = "OnClickSpringSportBtn",
        show_countdown_time = true,
    },
    --[[[EnumDefine.ActivityType.XczDraw] = {
        btnName = "xczDrawBtn",
        banner = "",
        click = "OnClickXczDrawBtn",
        show_countdown_time = true,
    },]]
    [EnumDefine.ActivityType.OV] = {
        btnName = "ovBtn",
        banner = "",
        click = "OnClickOVBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.OVH5] = {
        btnName = "ovH5Btn",
        banner = "",
        click = "OnClickOVH5Btn",
        show_countdown_time = true,
        is_center_reddot = true,
    },
--[[    [EnumDefine.ActivityType.XczDraw] = {
        btnName = "xczDrawBtn",
        banner = "",
        click = "OnClickXczDrawBtn",
        show_countdown_time = true,
    },]]
    [EnumDefine.ActivityType.WorkPlace] = {
        btnName = "workPlaceBtn",
        banner = "",
        click = "OnClickWorkPlaceBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.OvSign] = { --OV
        btnName = "ovLinkageSignBtn",
        activity_id = 327001,
        click = "OnClickOvSignBtn",
    },
    [EnumDefine.ActivityType.OVLoginAward] = {
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.YouYouMahjong] = {
        btnName = "youyouBtn",
        banner = "",
        click = "OnClickYouYouBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.ClothDrawNew] = {
        btnName = "clothDrawNewBtn",
        banner = "",
        click = "OnClickClothDrawNewBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.Anniversary35rd] = {
        btnName = "bleedBtn",
        banner = "",
        click = "OnClickBleed",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.FantasyNight] = {
        btnName = "fantasyNightBtn",
        banner = "",
        click = "OnClickFantasyNightBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.GHLycoris] = {
        btnName = "ghLycorisBtn",
        banner = "",
        click = "OnClickGHLycorisBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.MahjongStudyPK] = {
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.Bartending] = {
        btnName = "bartendBtn",
        banner = "",
        click = "OnClickBartendBtn",
        show_countdown_time = true,
    },
    --[[[EnumDefine.ActivityType.BuPoDraw] = {
        btnName = "buPoDrawBtn",
        banner = "",
        click = "OnClickBuPoDrawBtn",
        show_countdown_time = true,
    },]]
    [EnumDefine.ActivityType.AIAnalyze] = {
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.RhymesNight] = {
        btnName = "rhymesNightBtn",
        banner = "",
        click = "OnClickRhymesNightBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.JDSign] = {
        btnName = "JdSignBtn",
        activity_id = 365001,
        click = "OnClickJDSign",
    },
    [EnumDefine.ActivityType.GHLycorisH5] = {
        btnName = "ghH5Btn",
        banner = "",
        click = "OnClickGHH5Btn",
        show_countdown_time = true,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.GHSign] = { --OV
        btnName = "ghLinkageSignBtn",
        activity_id = 362001,
        click = "OnClickGHSignBtn",
    },
    [EnumDefine.ActivityType.KDSign] = {
        btnName = "kdLinkageSignBtn",
        activity_id = 494001,
        click = "OnClickKDSignBtn",
    },
    [EnumDefine.ActivityType.DALLycoris] = {
        btnName = "dalLinkageBtn",
        click = "OnClickDalLinkageBtn",
    },

    [EnumDefine.ActivityType.NewbieRoleGiveAway] = {
        btnName = "newbieRoleGiveAwayBtn",
        click = "OnClickNewbieRoleGiveAwayBtn",
        alwaysShowTime = true,
    },
    [EnumDefine.ActivityType.Anniversary4] = {
        btnName = "anniversary4LinkageBtn",
        activity_id = 401001,
        click = "OnClickAnniversary4LinkageBtn",
    },
    [EnumDefine.ActivityType.DALLycorisH5] = {
        btnName = "dalH5Btn",
        banner = "",
        click = "OnClickDALH5Btn",
        show_countdown_time = true,
        is_center_reddot = true,
    },
    [EnumDefine.ActivityType.DalSign] = {
        btnName = "DalSignBtn",
        activity_id = 431001,
        click = "OnClickDalSign",
    },
    [EnumDefine.ActivityType.Prison] = {
        btnName = "prisonBtn",
        banner = "",
        click = "OnClickPrisonBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.ShiningLadderActS5] = {
        btnName = "shiningLadderActS5Btn",
        click = "OnShiningLadderActS5Btn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.PPSign] = {
        btnName = "PPSignBtn",
        click = "OnClickPPSign",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.WenDaoAct] = {
        btnName = "wendaoBtn",
        banner = "",
        click = "OnClickWenDaoActBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.DRSignNew] = {
        btnName = "DRSignBtn",
        click = "OnClickDrSign",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.FarewelGarden] = {
        btnName = "farewelGardenBtn",
        activity_id = 472001,
        click = "OnClickFarewelGardenBtn",
    },
    [EnumDefine.ActivityType.LoveCare] = {
        btnName = "loveCareBtn",
        banner = "",
        click = "OnClickLoveCareBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.MemoryMahjong] = {
        btnName = "KDActBtn",
        banner = "",
        click = "OnClickKDAct",
        show_countdown_time = true,
    },
     [EnumDefine.ActivityType.KJ] = {
        btnName = "KJBtn",
        banner = "",
        click = "OnClickKJBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.KJSignAct] = {
        btnName = "KJSignBtn",
        banner = "",
        click = "OnClickKJSignBtn",
        show_countdown_time = true,
    },
    [EnumDefine.ActivityType.KJLycorisH5] = {
        btnName = "kjH5Btn",
        banner = "",
        click = "OnClickKJH5Btn",
        show_notice = true,--公示期显示公示中
        redNodeName = RedEnumDefine.RedName.KJLycorisH5Check,--点击前往挑战/前往揭晓后消失
    },
    [EnumDefine.ActivityType.LySign] = {
        btnName = "LRSignBtn",
        banner = "",
        click = "OnClickLRSign",
        show_countdown_time = true,
    },
}

--配置存在这里
Configuration.hall_activity_config = activity_config

function M:OnInit(go)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.layout_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.layout)
    local btn_binders = {}
    local btn_list = {}
    self.btn_binders = btn_binders
    self.btn_list = btn_list
    self.loadBtnsGo = {}
    self.achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.comeBackModel = GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    ---@type ResourceLoadModel
    self.resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel);
   --[[ for key, go in pairs(self.layout_binder) do
        btn_binders[key] = CommonHelper.GetUIElemBinder(go)
        btn_list[key] = go
    end]]
    --self.layout_other_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.layout_other)
    --[[for key, go in pairs(self.layout_other_binder) do
        if type(go) == "userdata" then
            btn_binders[key] = CommonHelper.GetUIElemBinder(go)
            btn_list[key] = go
        end
    end]]
    self:InitActivityBtns()
    self.activityCountDowns = {};
    self.cloth_draw_time = 0
    self.clothDrawTimer = nil
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    GameModules.ResLoadInBackstageMgr:CheckResourceLoad();

    self:InitRedInfo()
end


function M:OnInitChildView()
end

function M:OnInitEvent()
    local uiElemBinder = self.uiElemsBinder
    local btn_list = self.btn_list
    --固定的按钮
    UITools.AddSelfClickHandle(self, btn_list.activity, self.OnClickActivity)
    UITools.AddSelfClickHandle(self, btn_list.rank, self.OnClickRank)
    UITools.AddSelfClickHandle(self, btn_list.specialPack, self.OnClickSpecialPack)
    UITools.AddSelfClickHandle(self, self.layout_binder.mahjongStudyBtn, self.OnClickMahjongStudy)
   --[[ --活动按钮(需要根据服务器下发配置显示)
    for _, cfg_item in pairs(activity_config) do
        if cfg_item.btnName ~= nil and btn_list[cfg_item.btnName] then
            UITools.AddSelfClickHandle(self, btn_list[cfg_item.btnName], self[cfg_item.click])
        end
    end]]

    UITools.AddSelfClickHandle(self, uiElemBinder.achievementBtn, self.OnClickAchBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.friendBtn, self.OnClickFriendBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.adjustPosBtn, self.OnClickAdjustPosBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.hideMainViewBtn, self.OnClickHideMainViewBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.resLoadBtn, self.OnClickResLoadBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.resLoadStart, self.OnClickResLoadStartBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.resLoadPause, self.OnClickResLoadPauseBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.loadDialogues, self.OnClickLoadDialoguesBtn)
    --UITools.AddSelfClickHandle(self, uiElemBinder.eventMask, self.OnClickEventMask)
    UITools.AddSelfClickHandle(self, uiElemBinder.closePreClick, self.OnClickEventMask)
    UITools.AddSelfClickHandle(self, uiElemBinder.creditBtnObj, self.OnClickCredit)
    UITools.AddSelfClickHandle(self, uiElemBinder.menuBtn, self.OnClickMenuBtn)

    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot, self.OnCmdUserRedDot)
    Event.AddSelfListener(self, NetEvt.userObonProgress, self.OnUserObonProgress)
    Event.AddSelfListener(self, InternalEvt.specialBagRedpoint, self.OnSpecialBag)
    Event.AddSelfListener(self, NetEvt.xmasMainPageInfo, self.OnxmasMainPageInfo)
    Event.AddSelfListener(self, NetEvt.cmd_return_task_finish, self.OnCmdReturnTaskFinish)

    Event.AddSelfListener(self, InternalEvt.on_activity_reddot_click_go, self.OnActivityReddotClickGo)
    Event.AddSelfListener(self, InternalEvt.popup_finish, self.OnPopUpFinish)
    Event.AddSelfListener(self, InternalEvt.open_activity, self.OnOpenActivity)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnUpdateRedPoint)
    Event.AddSelfListener(self, InternalEvt.PLAY_HALL_ROLE_INTO, self.OnPlayHallRoleInto)
    Event.AddSelfListener(self, NetEvt.eXTeamPage, self.OnRefershStarActivityRed)
    Event.AddSelfListener(self, NetEvt.rainMemInfo, self.OnRefershMemoryRainRed)
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger, self.OnSkinGameTrigger)
    Event.AddSelfListener(self, InternalEvt.skin_change_state, self.OnSkinChangeState)
    Event.AddSelfListener(self, InternalEvt.force_cancle_red, self.OnForceCancleRed)
    Event.AddSelfListener(self, NetEvt.userRoleCombineInfo, self.OnUpdateRedPoint)
    Event.AddSelfListener(self, NetEvt.msg_unread_update, self.OnUpdateRedPoint)
    Event.AddSelfListener(self, NetEvt.mjPracticeHome, self.OnMjPracticeHome)
    Event.AddSelfListener(self, NetEvt.mjPracticeSignReceive, self.OnMjPracticeHome)

    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_CHANG_TYPE, self.OnChangeChangType)
    Event.AddSelfListener(self, InternalEvt.activity_disappear, self.OnActivityDisappear)
end

function M:OnPlayHallRoleInto( ... )
    self.ParentView.uiElemsBinder.hallAnimator:Play("HP_Adjust_Dimension_into",0,0)
end

function M:OnOpenActivity( type )
    if activity_config[type] ~= nil then
        if activity_config[type].click ~= nil then
            self[activity_config[type].click]();
        else
            local activityData = self.activityModel:GetAimActivityByType(type)
            if activityData ~= nil then--存在这个活动时
                UIHelper.ShowView(UIViewDef.Activity,activityData)
            end
        end
    end
end

function M:OnUpdateRedPoint()
    self:RefreshAchRedPoint()
    self:CheckMenuRedPoint();
    self:CheckAdjustPosRedPoint()
end


function M:OnCmdReturnTaskFinish()
    local go = self.btn_list["comeBack"]
    if go then
        local ele = CommonHelper.GetUIElemBinder(go)
        local activity = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ComeBack)
        if ele and activity then
            local show_enter_red = self.comeBackModel:GetAnyRedPoint()
            ele.reddot:SetActive(activity.redPoint or show_enter_red)
        end
    end
end

function M:OnForceCancleRed()
    self.uiElemsBinder.adjustPosBtnReddot:SetActive(false)
    local isShow = self.playerModel:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.AdjustPos)
    if isShow then
        self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.AdjustPos,0)
    end
end

function M:OnClickAdjustPosBtn( ... )
    --self.ParentView.uiElemsBinder.hallAnimator:Play("HP_Adjust_Dimension_into",0,0)
    --UIHelper.ShowView(UIViewDef.HallDiy,self.ParentView);
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_click")
    UIHelper.ShowView(UIViewDef.HallDiyDesignMain)
    --[[if isShow then
        self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.AdjustPos,0)
    end]]
end

function M:OnClickHideMainViewBtn( ... )
    self.playerModel:SetRoleNotShowMsgFlag(true)
    self.isHideView = true
    -- if aim_type == EnumDefine.RollAimType.ToOut then
    --     self.ParentView.uiElemsBinder.hallAnimator:Play("Bg2_Scroll_In")
    --     self.ParentView..uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_Right")
    -- elseif aim_type == EnumDefine.RollAimType.ToInQuick then
    --self.uiElemsBinder.eventMask:SetActive(true);
    self.uiElemsBinder.closePreClick:SetActive(true)
    if self.hideTimer then
        self.hideTimer:Stop()
        self.hideTimer = nil
    end
    self.hideTimer = self.timerTable:Append(function()
        self.uiElemsBinder.preHideGo:SetActive(false)
    end,0.5,1)
    self.ParentView.uiElemsBinder.designArrowLayout.gameObject:SetActive(false)
    self.ParentView.uiElemsBinder.msgBg:SetActive(false)
    self.ParentView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalOut",0,0)
    --Event.Brocast(InternalEvt.OnDisableInterAccordingLevel)
       -- self.ParentView.uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_Left",0,0)
    -- end
end

function M:OnClickResLoadPauseBtn()
    print("OnClickResLoadPauseBtn");
    self.resourceLoadModel:StopCurDownload()
    local curSize,totalSize = self.resourceLoadModel:GetDowmloadSize()
    curSize = csharp.Util.ToByteUnitFormat(math.floor(curSize))
    totalSize = csharp.Util.ToByteUnitFormat(math.floor(totalSize))
    local progress = curSize/totalSize;
    self.uiElemsBinder.loadDialogues:SetActive(true)
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.loadDialoguesHorizon)
    self.uiElemsBinder.loadProgress.text = i18NStr.Resource_download_state_2..string.format("(%.2fM/%sM)", totalSize * progress, totalSize)
    self:RefreshDownLoadState();
end

function M:OnClickResLoadStartBtn()
    self.resourceLoadModel:StartOneDownload()
    self.uiElemsBinder.loadDialogues:SetActive(true)
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.loadDialoguesHorizon)
    local curSize,totalSize = self.resourceLoadModel:GetDowmloadSize()
    curSize = csharp.Util.ToByteUnitFormat(math.floor(curSize))
    totalSize = csharp.Util.ToByteUnitFormat(math.floor(totalSize))
    local progress = curSize/totalSize;
    self.uiElemsBinder.loadProgress.text = i18NStr.Resource_download_state_1..string.format("(%.2fM/%sM)", totalSize * progress, totalSize)
    self:RefreshDownLoadState();
end

function M:RefreshDownLoadProgress(isLoading,isPause)
    local curSize,totalSize = self.resourceLoadModel:GetDowmloadSize()
    if totalSize == 0 then
        return
    end
    curSize = csharp.Util.ToByteUnitFormat(math.floor(curSize))
    totalSize = csharp.Util.ToByteUnitFormat(math.floor(totalSize))
    local progress = curSize/totalSize;
    if isLoading and isPause == false then
        self.uiElemsBinder.loadProgress.text = i18NStr.Resource_download_state_1..string.format("(%.2fM/%sM)", curSize, totalSize)
    end
    if self.uiElemsBinder.loadSimpleProgress then
        self.uiElemsBinder.loadSimpleProgress.text = math.ceil(progress*100).."%";
    end
end

function M:OnClickResLoadBtn()
    if self.uiElemsBinder.loadDialogues.activeSelf == false then
        self.uiElemsBinder.loadDialogues:SetActive(true)
        csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.loadDialoguesHorizon)
        local isLoading,isPause = self.resourceLoadModel:GetCurDownloadState()
        local curSize,totalSize = self.resourceLoadModel:GetDowmloadSize()
        curSize = csharp.Util.ToByteUnitFormat(math.floor(curSize))
        totalSize = csharp.Util.ToByteUnitFormat(math.floor(totalSize))
        local progress = curSize/totalSize;
        if isLoading then
            self.uiElemsBinder.loadProgress.text = i18NStr.Resource_download_state_1..string.format("(%.2fM/%sM)", totalSize * progress, totalSize)
        else
            self.uiElemsBinder.loadProgress.text = i18NStr.Resource_download_state_2..string.format("(%.2fM/%sM)", totalSize * progress, totalSize)
        end
    else
        self.uiElemsBinder.loadDialogues:SetActive(false)
    end
    self:RefreshDownLoadState();
end

function M:OnClickLoadDialoguesBtn()
    self.uiElemsBinder.loadDialogues:SetActive(false)
end

function M:OnClickEventMask( ... )
    if self.hideTimer then
        self.hideTimer:Stop()
        self.hideTimer = nil
    end
    self.playerModel:SetRoleNotShowMsgFlag(false)
    self.isHideView = false
    self.uiElemsBinder.eventMask:SetActive(false);
    self.uiElemsBinder.preHideGo:SetActive(true)
    self.uiElemsBinder.closePreClick:SetActive(false)
    self.ParentView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalIn",0,0)
    --self.ParentView.uiElemsBinder.roleAnimator:Play("RoleNode_Scroll_Right",0,0)
end

function M:OnClickCredit( ... )
    UIHelper.ShowView(UIViewDef.CreditSystemMain)
end

function M:OnClickMenuBtn()
    CommonHelper.GameFlowLog("homepage3_fold_click")
    UIHelper.ShowView(UIViewDef.GameMenu)
end

function M:OnPopUpFinish( ... )
    if self.activityModel == nil then
        ---@type ActivityModel
       self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    end
    local state = self.activityModel:CheckVIPPayAlert();
    if state == 1 or state == 2 then
        UIHelper.ShowView(UIViewDef.VIPExpireReminder,state)
    end
end

function M:RefreshDownLoadState()
    local isLoading,isPause = self.resourceLoadModel:GetCurDownloadState()
    if isLoading == false then--没有需要下载的资源
        self.uiElemsBinder.resLoadBtn:SetActive(false)
    else
        self.uiElemsBinder.resLoadBtn:SetActive(true)
        if isLoading then
            if isPause then
                self.uiElemsBinder.resLoadStart:SetActive(true)
                self.uiElemsBinder.resLoadPause:SetActive(false)
            else
                self.uiElemsBinder.resLoadStart:SetActive(false)
                self.uiElemsBinder.resLoadPause:SetActive(true)
            end
        else
            self.uiElemsBinder.resLoadStart:SetActive(false)
            self.uiElemsBinder.resLoadPause:SetActive(true)
        end
        self:RefreshDownLoadProgress(isLoading,isPause);
    end

end

function M:OnShow(is_from_login)
    --GameModules.ResLoadInBackstageMgr:CheckResourceLoad();
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    self.newPoolTimerTable = TimerTable.new()
    self.mahjongStrongestTimeTable = TimerTable.new()
    self.timerTable = TimerTable.new()
    self.countDownTable =  TimerTable.new()
    if self.redCheckTimer ~= nil then
        self.redCheckTimer:Stop()
        self.redCheckTimer = nil
    end

    self.is_afterSchool_start = false
    self.banner_count = 0
    self:UpdateActivityInfo()
    self.redCheckTimer = self.timerTable:Append(self.OnRedCheckTimer, 2, -1, self, true)
    --判断是否要显示信誉系统图标
    local my_user_base_data = self.playerModel:GetMyUserBaseData()
    if my_user_base_data then
        --self.uiElemsBinder.creditBtnObj:SetActive(my_user_base_data.honorOpen)
    end
     --刷一次红点
     self:OnCmdUserRedDot()
     self:RefreshAchRedPoint()
     self:RefreshDownLoadState()
     self:OnMjPracticeHome()
     self.timerTable:Append(function ()
        Event.Brocast(InternalEvt.ON_RED_CHANGE)
     end,1,1)


end

function M:OnCountDownTimer()
    if self.activityCountDowns ~= nil then
        for i, v in pairs(self.activityCountDowns) do
            local cfg = activity_config[v.activityType]
            local binder = self.btn_binders[cfg.btnName];
            local remainTime
            if v.activityType == EnumDefine.ActivityType.ShiningLadderActS5 then
                remainTime = CommonHelper.GetRemainTime(v.receiveEndTime);
            else
                remainTime = CommonHelper.GetRemainTime(v.endTime);
            end
            if binder ~= nil and binder.remainTime then
                if remainTime <= 0 then
                    if binder.timeBg then
                        binder.timeBg:SetActive(false)
                    end
                    --只有闪耀天梯需要在倒计时结束时切换图标。
                    if v.activityType == EnumDefine.ActivityType.ShiningLadder then
                        binder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityHallNew", "shiningLadder_icon"..LocalizationUtil.GetLanPrefix())
                        binder.icon:SetNativeSize();
                    end
                    binder.iconType=nil
                    table.remove(self.activityCountDowns,i);
                else
                    if binder.timeBg and binder.timeBg.activeSelf == false then
                        binder.timeBg:SetActive(true)
                    end
                    local d,h,m,s = DateUtil.GetTimeStep(remainTime)
                    local isResplendentLadder = v.activityType == EnumDefine.ActivityType.ResplendentLadder
                    if v.activityType == EnumDefine.ActivityType.ShiningLadder or isResplendentLadder then
                        local showSmallIcon=false
                        if d >= 3 then
                            binder.remainTime.text = i18NStr.SHINING_LADDER_activity_doing
                            showSmallIcon=true
                        elseif d>=1 and d<3 then
                            binder.remainTime.text = string.format(i18NStr.SHINING_LADDER_day_hour,d,h);
                            showSmallIcon=true
                        elseif d<1 and h >= 1 then
                            binder.remainTime.text = string.format(i18NStr.SHINING_LADDER_hour_minute,h,m);
                            showSmallIcon=true
                        else
                            binder.remainTime.text = string.format(i18NStr.SHINING_LADDER_minute_second,m,s);
                            showSmallIcon=true
                        end
                        if  showSmallIcon  and binder.iconType ~= LocalizationUtil.GetLanPrefix() and not isResplendentLadder then
                            binder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityHallNew", "shiningLadder_icon_2"..LocalizationUtil.GetLanPrefix())
                            binder.icon:SetNativeSize();
                            binder.iconType=LocalizationUtil.GetLanPrefix()
                        end

                    elseif v.activityType == EnumDefine.ActivityType.HedgeSecret then
                        if d > 3 then
                            if binder.timeBg.activeSelf == true then
                                binder.timeBg:SetActive(false)
                            end
                        else
                            if binder.timeBg.activeSelf == false then
                                binder.timeBg:SetActive(true)
                            end
                            binder.remainTime.text = DateUtil.FormatTime2HMS2(remainTime)
                        end
                    elseif v.activityType == EnumDefine.ActivityType.ShiningLadderActS5 then
                        local curTime = CommonHelper.GetCurrSrvTime()
                        if curTime >= v.endTime and curTime <= v.receiveEndTime then
                            binder.remainTime.text = i18NStr.ai_study_challenge_settled
                        else
                            if d > 3 then
                                binder.remainTime.text = i18NStr.LANTERN_RIDDLES_STATE_1
                            else
                                binder.remainTime.text = DateUtil.FormateLeftTime3(remainTime)
                            end
                        end

                    end
                end

            end
        end
    end
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.newPoolTimerTable ~= nil then
        self.newPoolTimerTable:Clear()
        self.newPoolTimerTable = nil
    end
    if self.mahjongStrongestTimeTable ~= nil then
        self.mahjongStrongestTimeTable:Clear()
        self.mahjongStrongestTimeTable = nil
    end

    for i,v in pairs(self.timerTimerTablesMap or {}) do
        if self[v] ~= nil then
            self[v]:Clear()
            self[v] = nil
        end
    end

    if self.countDownTable ~= nil then
        self.countDownTable:Clear()
        self.countDownTable = nil
    end

    self:CleanAddTimer()
    self:CleanClothDrawTimer()
    self.banner_idx = nil
    self.pre_bannder_pos_idx = nil
    self.activity_banners = nil

    for i,btnName in pairs(self.loadBtnsGo or {}) do
        GameModules.ResMgr:UnLoadPrefab(EResType.HallBtnPrefabs, btnName)
    end
    self.loadBtnsGo = nil
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
end

--在这里初始化和注册主界面左侧红点信息
function M:InitRedInfo()
    local uiElemBinder = self.uiElemsBinder
    --常驻item红点
    local specialPackBinder = self.btn_binders["specialPack"]
    local activityBinder = self.btn_binders["activity"]
    local mahjongStudyBtnBinder = self.btn_binders["mahjongStudyBtn"]

    --self:RegisterRed(RedEnumDefine.RedName.HallSpecialPack,specialPackBinder.reddot)
end

function M:OnClickActivity()
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.ActivityCenter)
    UIHelper.ShowView(UIViewDef.Activity)
    CommonHelper.GameFlowLog("homepage3_left_system_activity_click")
end

function M:OnClickRank()
    CommonHelper.GameFlowLog("homepage3_left_system_ranking_click")
    UIHelper.ShowView(UIViewDef.LeaderBoard)
end

function M:OnClickSpecialPack()
    self.activityModel:SetClickSpecialPack()
    self:UpdateSpecialPack()
    UIHelper.ShowView(UIViewDef.SpecialPack)
    CommonHelper.GameFlowLog("homepage2_left_system_recommend_click")
end

function M:OnClickMahjongStudy()
    CommonHelper.GameFlowLog("study_academy_entry")
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.MahjongStudy)
    UIHelper.ShowView(UIViewDef.MahjongStudyMain)
    local mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    local home_page_data = mahjongStudyModel:GetMainPageData()
    if home_page_data == nil then
        return
    end
    local sign_data = home_page_data.sign
    if sign_data == nil then
        return
    end
    local cfg = mahjongStudyModel:GetMahjongIconCfg(self.my_user_id,sign_data.isSigned)
    if sign_data.isSigned then
        CommonHelper.GameFlowLog("study_academy_entry2",cfg.idx)
    else
        CommonHelper.GameFlowLog("study_academy_entry1",cfg.idx)
    end
end

function M:OnMjPracticeHome()
    local mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    local btn_list = self.btn_list
    local binder = CommonHelper.GetUIElemBinder(btn_list.mahjongStudyBtn)
    LocalizationUtil.UpdateUILanguage(binder, self.uiResLoaderCmptCache)
    local home_page_data = mahjongStudyModel:GetMainPageData()
    if home_page_data == nil then
        return
    end
    local sign_data = home_page_data.sign
    if sign_data == nil then
        return
    end

    local color = Color.New(1,1,1)
    local cfg = mahjongStudyModel:GetMahjongIconCfg(self.my_user_id,sign_data.isSigned)
    local frame_icon  = "quedaoxiuxing_frame_y"
    local fire_icon = "quedaoxiuxing_fireicon_02"
    local fm_str = i18NStr.ai_study_academy_entry_text1
    if sign_data.isSigned then
        frame_icon  = "quedaoxiuxing_frame_b"
        fire_icon = "quedaoxiuxing_fireicon_01"
        fm_str = i18NStr.ai_study_academy_entry_text2
        color = Color.New(255 / 255,215/ 255,93 / 255)
    end
 
    local icon_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyEnter",cfg.enter)
    local frame_spr =  self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyEnter",frame_icon)
    local fire_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyEnter",fire_icon)
    binder.icon.sprite = icon_spr
    binder.frameBg.sprite = frame_spr
    binder.signedDay.text = string.format(fm_str,sign_data.count)
    binder.signedDay.color = color
    binder.fireIcon.sprite = fire_spr 
    -- binder.reddot:SetActive(sign_data.awardStatus == 1 or home_page_data.isRedPoint)
end

function M:OnChangeChangType()
    --目前有个只有日语环境打开的活动，切换语言时需要刷新红点
    local activityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.GHDrawAward)
    if activityData then
        self.redTreeModel:RegisterClientRedNode()
    end
end

function M:OnActivityDisappear(activityType)
    if activityType == EnumDefine.ActivityType.NewbieArea then--新手专区消失
        ---@type GuideModel
        local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
        guideModel:StartSpecialGuide(2072)
    end
end

---- activity begin
function M:OnClickSevenDay()
    UIHelper.ShowView(UIViewDef.NewerTenDaysTask,nil)
    CommonHelper.GameFlowLog("homepage3_left_7daystrip_click")
end

function M:OnClickNewCaptain()
    self:RefreshNewCaptainRedPoint()
    if csharp.CryptoPrefs.GetInt("checkcaptainactivity", 0) == 0 then
        csharp.CryptoPrefs.SetInt("checkcaptainactivity", 1)
        Event.Brocast(InternalEvt.ON_RED_CHANGE)
    end
    --UIHelper.ShowView(UIViewDef.NewCaptainTask)
    UIHelper.ShowView(UIViewDef.NewbieAreaMain)
    CommonHelper.GameFlowLog("newby_entry")
end

function M:OnClickSurvey()
    self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.ActivitySurvey)
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Survey)
    UIHelper.ShowView(UIViewDef.Activity, activity_data)
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.Survey)
end

function M:OnClickSecretActivity()
    --打开秘密活动界面
    local aimActivty =  self.activityModel:GetHedgeActivity()
    if aimActivty then
        UIHelper.ShowView(UIViewDef.ActivityHedgeMain,aimActivty)
    end
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.HedgeSecret);
end

function M:OnClickSumberLive()

    local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.SummerLive2023)
    if aimActivty then
        UIHelper.ShowView(UIViewDef.ActivitySummerLiveMain,aimActivty)
    end
    CommonHelper.GameFlowLog("activity_live_icon_click")
end

function M:OnClickCruiseShip()
    local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.CruiseShip)
    if aimActivty then
        UIHelper.ShowView(UIViewDef.ActivityCruiseShipMain,aimActivty)
    end
    CommonHelper.GameFlowLog("activity_goldship_icon_click")
end

function M:OnClickMahjongStrongest()
    local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.MahjongStrongest)
    if aimActivty then
        UIHelper.ShowView(UIViewDef.MahjongStrongest,aimActivty)
    end
    --CommonHelper.GameFlowLog("activity_goldship_icon_click")
end

function M:OnClickStarActivityBtn()
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.StarActivity);
    local starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    local isAimActivtyEnd = starActivityModel:CheckIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        CommonHelper.GameFlowLog("activity_furinkazan_icon_click")
        UIHelper.ShowView(UIViewDef.StarActivity)
    end
end

function M:OnClickComeBack()
    local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ComeBack)
    if aimActivty then
        self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.ComeBack)
        UIHelper.ShowView(UIViewDef.ComeBackMain,aimActivty)
        CommonHelper.GameFlowLog("back_icon_click")
    end
end

function M:OnClickLycorisRecoil()
    local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.LycorisRecoil)
    if aimActivty then
        if  self.activityModel:CheckActIsStart(aimActivty) then
            UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilMain,aimActivty)
            CommonHelper.GameFlowLog("activity_lycoris_icon_click")
        end
    end
end

function M:OnClickRainMemBtn()
    local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.RainMem)
    if aimActivty then
        if  self.activityModel:CheckRainMemActIsStart(aimActivty) then

            CommonHelper.GameFlowLog("activity_mo_icon_click")
            UIHelper.ShowView(UIViewDef.MemoryRainMain,aimActivty)
        end
    end
end

function M:OnClickAfterSchool()
    ---@type AfterSchoolModel
    local AfterSchoolModel = GameModules.ModelMgr:GetModel(EModelType.AfterSchoolModel)
    local isAimActivtyEnd = AfterSchoolModel:CheckAfterSchoolIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AfterSchool)
        if self.activityModel:CheckActIsStart(aimActivty) then
            CommonHelper.GameFlowLog("activity_school_display")
            UIHelper.ShowView(UIViewDef.ActivityAfterSchoolMain,aimActivty)
        end
    end
end

function M:OnClickClothDraw()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ClothDraw)
    if activity_data then
        CommonHelper.GameFlowLog("activity_URlottery01_display")
        UIHelper.ShowView(UIViewDef.ActivityClothDrawMain,activity_data)
    end
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.ClothDraw);
end

function M:OnClickFuriousSprintReprint()

    local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.FuriousSprintReprint)
    if activity_data then
        CommonHelper.GameFlowLog("activity_speed_icon_click")
        UIHelper.ShowView(UIViewDef.ActivityFuriousSprint, activity_data)
    end
    --CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.ClothDraw);
end

function M:OnClickPassRewardBtn()
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.PassReward);
    ---@type PassRewardModel
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    local isAimActivtyEnd = PassRewardModel:CheckIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.PassReward)
        if self.activityModel:CheckActIsStart(aimActivty) then
            CommonHelper.GameFlowLog("activity_school_display")
            UIHelper.ShowView(UIViewDef.PassRewardMain)
        end
    end
end

function M:OnClickTransformerActBtn()
    local isAimActivtyEnd = self.activityModel:CheckIsActivityEnd(EnumDefine.ActivityType.TransformerAct,2,true,true)
    if not isAimActivtyEnd then
        UIHelper.ShowView(UIViewDef.ActivityTransformerMain)
        --[[local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.TransformerAct)
        if self.activityModel:CheckActIsStart(aimActivty) then
            --CommonHelper.GameFlowLog("activity_school_display")
            UIHelper.ShowView(UIViewDef.ActivityTransformerMain)
        end]]
    end
end

function M:OnClickActSg()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ActSg)
    if activity_data then
        CommonHelper.GameFlowLog("activity_sg_icon_click")
        UIHelper.ShowView(UIViewDef.ActivitySgMain,activity_data)
    end
end

function M:OnClickSgLabMem()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.SGLabMem)
    if activity_data then
        CommonHelper.GameFlowLog("activity_sg_test_icon_click")
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M:OnClickDRLinkageBtn()
    ---@type DRLinkageModel
    local DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    local isAimActivtyEnd = DRLinkageModel:CheckIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DRLinkage)
        if self.activityModel:CheckActIsStart(aimActivty) then
            --CommonHelper.GameFlowLog("activity_school_display")
            UIHelper.ShowView(UIViewDef.DRLinkageMain)
        end
    end
end

function M:OnClickMoSignBtn()
    local isAimActivtyEnd = self.activityModel:CheckMoSignIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.MoSign)
        if self.activityModel:CheckActIsStart(aimActivty) then
            UIHelper.ShowView(UIViewDef.MoLinkageSign,aimActivty)
        end
    end
end

function M:OnClickAKSignBtn()
    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.AKSign)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AKSign)
        if self.activityModel:CheckActIsStart(aimActivty) then
            CommonHelper.GameFlowLog("activity_ak_sign_in_entry_click")
            UIHelper.ShowView(UIViewDef.AKLinkageSign,aimActivty)
        end
    end
end

function M:OnClickOvSignBtn()
    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.OvSign)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.OvSign)
        if self.activityModel:CheckActIsStart(aimActivty) then
            CommonHelper.GameFlowLog("activity_ov_sign_in_entry_click")
            UIHelper.ShowView(UIViewDef.OVLinkageSign,aimActivty)
        end
    end
end

function M:OnClickGHSignBtn()
    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.GHSign)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.GHSign)
        if self.activityModel:CheckActIsStart(aimActivty) then
            CommonHelper.GameFlowLog("activity_gh_sign_in_entry_click")
            UIHelper.ShowView(UIViewDef.GHLinkageSign,aimActivty)
        end
    end
end

function M:OnClickKDSignBtn()
    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.KDSign)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.KDSign)
        if self.activityModel:CheckActIsStart(aimActivty) then
            CommonHelper.GameFlowLog("activity_kd_sign_in_entry_click")
            UIHelper.ShowView(UIViewDef.KDLinkageSign,aimActivty)
        end
    end
end

function M:OnClickSgSignBtn()
    ---@type SgActivityModel
    local sgActivityModel = GameModules.ModelMgr:GetModel(EModelType.SgActivityModel)
    local isAimActivtyEnd = sgActivityModel:CheckSgSignIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.SgSign)
        if self.activityModel:CheckActIsStart(aimActivty) then
            CommonHelper.GameFlowLog("activity_sg_sign_in_entry_click")
            UIHelper.ShowView(UIViewDef.SgSign,aimActivty)
        end
    end
end

function M:OnClickYouYouBtn()
    UIHelper.ShowView(UIViewDef.YouYouMahjongMain)
    CommonHelper.GameFlowLog("activity_chill_mahjong_icon_click")
end

function M:OnClickRhymesNightBtn(go,isClickBanner)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_Creepy_banner_click")
    else
        CommonHelper.GameFlowLog("activity_Creepy_display")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.RhymesNight)
    if activity_data then
        UIHelper.ShowView(UIViewDef.RhymesNightMain,activity_data)
    end
end

function M:OnClickFantasyNightBtn(go,isClickBanner)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_exotic_banner_click")
    else
        CommonHelper.GameFlowLog("activity_exotic_display")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.FantasyNight)
    if activity_data then
        UIHelper.ShowView(UIViewDef.FantasyNightMain,activity_data)
    end
end

function M:OnClickPrisonBtn(go,isClickBanner)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_exotic_banner_click")
    else
        CommonHelper.GameFlowLog("activity_exotic_display")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Prison)
    if activity_data then
        UIHelper.ShowView(UIViewDef.PrisonMain,activity_data)
    end
end

function M:OnShiningLadderActS5Btn()
    CommonHelper.GameFlowLog("radiant_vote_entry")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ShiningLadderActS5)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ShiningLadderS5ActMain,activity_data)
    end
end
function M:OnClickWenDaoActBtn(go,isClickBanner)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_MortalTrek_banner_click")
    else
        CommonHelper.GameFlowLog("activity_MortalTrek_display")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.WenDaoAct)
    if activity_data then
        UIHelper.ShowView(UIViewDef.WendaoActMain,activity_data)
    end
end

function M:OnClickDrSign()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DRSignNew)
    if activity_data then
        UIHelper.ShowView(UIViewDef.DRLinkageSign,activity_data)
    end
end

function M:OnClickPPSign()
    CommonHelper.GameFlowLog("activity_PP_sign_in_entry_click")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.PPSign)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityPPSign,activity_data)
    end
end


function M:OnClickGHLycorisBtn(go,isClickBanner)
    CommonHelper.GameFlowLog("activity_gh_icon_click")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.GHLycoris)
    if activity_data then
        UIHelper.ShowView(UIViewDef.GHLycorisMain,activity_data)
    end
end

function M:OnClickAnniversary4LinkageBtn(go,isClickBanner)
    CommonHelper.GameFlowLog("activity_4rd_display")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Anniversary4)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Anniversary4Main,activity_data)
    end
end

function M:OnClickNewbieRoleGiveAwayBtn()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.NewbieRoleGiveAway)
    if activity_data then
        UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayMain,activity_data)
    end
    CommonHelper.GameFlowLog("kongchan_entry")
end


function M:OnClickFarewelGardenBtn(go,isClickBanner)
    CommonHelper.GameFlowLog("activity_4_5rd_display")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.FarewelGarden)
    if activity_data then
        UIHelper.ShowView(UIViewDef.FarewelGardenMain,activity_data)
    end
end

function M:OnClickDalLinkageBtn(go,isClickBanner)
    --[[if isClickBanner then
        CommonHelper.GameFlowLog("activity_exotic_banner_click")
    else
        CommonHelper.GameFlowLog("activity_exotic_display")
    end]]
    CommonHelper.GameFlowLog("activity_dal_icon_click")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DALLycoris)
    if activity_data then
        UIHelper.ShowView(UIViewDef.DALLinkageMain,activity_data)
    end
end

function M:OnClickBuPoDrawBtn(go,isClickBanner)
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.BuPoDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityBuPoDrawMain,activity_data)
    end
end

function M:OnClickBartendBtn(go,isClickBanner)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_bunny_banner_click")
    else
        CommonHelper.GameFlowLog("activity_bunny_display")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Bartending)
    if activity_data then
        UIHelper.ShowView(UIViewDef.BartendingMain,activity_data)
    end
end

function M:OnClickClothDrawNewBtn()
    UIHelper.ShowView(UIViewDef.ActivityURDrawMain)
end

function M:OnClickBleed()
    ItemHelper.router_335001()
    CommonHelper.GameFlowLog("activity_35rd_display")
end

function M:OnClickAnnualSummerBtn()
    ---@type AnnualSummerModel
    local annualSummerModel = GameModules.ModelMgr:GetModel(EModelType.AnnualSummer)
    local isAimActivtyEnd = annualSummerModel:CheckIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        CommonHelper.GameFlowLog("activity_25anniv_icon_click")
        UIHelper.ShowView(UIViewDef.AnnualSummerMain)
    end
end

function M:OnClickOneRoundFight( ... )
    local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.OneRoundFight)
    if aimActivty then
        UIHelper.ShowView(UIViewDef.ActivityOneRoundFight,aimActivty)
    end
end

function M:OnClickObon()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Obon)
    UIHelper.ShowView(UIViewDef.ActivityObon, activity_data)
    --self:ActivityFlowLog(activity_config[EnumDefine.ActivityType.Obon], "logEntryKey")
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.Obon)
end

function M:OnClickChallenge()
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Challenge)
    UIHelper.ShowView(UIViewDef.ActivityChallengeMain,activity_data)
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.Challenge)
end

function M:OnClickHalloween()
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Halloween2023)
    UIHelper.ShowView(UIViewDef.ActivityHalloweenMain,activity_data)
    CommonHelper.GameFlowLog("activity_sweet_icon_click")
end

function M:OnClickYurikaNewPool(go)

end

function M:OnClickHujiNewPool(go)

end

function M:OnClickChristmas()
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Xmas)
    UIHelper.ShowView(UIViewDef.ActivityChristmasMain,activity_data)
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.Xmas)
end

function M:OnClickAnniversary2Melody(go, isClickBanner)
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Anniversary2Melody)
    GameHelper.OpenMelodyMainView(activity_data)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_2anniv_banner_click")
    else
        CommonHelper.GameFlowLog("activity_2anniv_icon_click")
    end
end

function M:OnClickAnniversary()
    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Anniversary)
    UIHelper.ShowView(UIViewDef.ActivityAnniversaryMain,activity_data)
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.Anniversary)
end

function M:OnClickCustomGift()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
    --CommonHelper.GameFlowLog("homepage2_left_activitybutton_click", EnumDefine.ActivityType.Anniversary)
end

function M:OnClickAnnualReport()
    UIHelper.ShowView(UIViewDef.AnnualReport)
end

function M:OnClickWhiteLover()

    local activity_data =  self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.FantasyAdv2)
    UIHelper.ShowView(UIViewDef.ActivityWhiteLoverMain,activity_data)
    CommonHelper.GameFlowLog("activity_FA_icon_click")
    csharp.PlayerPrefs.SetInt("act_white_lover_new_skin",1)
end

function M:OnClickShiningLadder()
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.ShiningLadder)
    ---@type ShiningLadderModel
    local shiningModel = GameModules.ModelMgr:GetModel(EModelType.ShiningLadderModel)
    if shiningModel:HasEnd() then
        self.activityModel:activityList();
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return;
    end
    local lastShowTime = shiningModel:GetLastShowTime();
    if lastShowTime == "0" then
        UIHelper.ShowView(UIViewDef.ShiningLadderWelcome)
    else
        lastShowTime = tonumber(lastShowTime);
        if lastShowTime + 86400 < os.time() then
            UIHelper.ShowView(UIViewDef.ShiningLadderWelcome)
        else
            UIHelper.ShowView(UIViewDef.ShiningLadderMain,true)
        end
    end
end

function M:OnClickResplendentLadder()
    CommonHelper.GameFlowLog("homepage3_left_activitybutton_click", EnumDefine.ActivityType.ResplendentLadder)
    ---@type ResplendentLadderModel
    local resplendentModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    if resplendentModel:HasEnd() then
        self.activityModel:activityList();
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return;
    end
    local lastShowTime = resplendentModel:GetLastShowTime();
    if lastShowTime == "0" then
        UIHelper.ShowView(UIViewDef.ResplendentLadderWelcome)
    else
        lastShowTime = tonumber(lastShowTime);
        if lastShowTime + 86400 < os.time() then
            UIHelper.ShowView(UIViewDef.ResplendentLadderWelcome)
        else
            UIHelper.ShowView(UIViewDef.ResplendentLadderMain,true)
        end
    end
end

function M:OnClickMagicRealm()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.MagicRealm)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityMagicRealmMain,activity_data)
        CommonHelper.GameFlowLog("activity_Xmas2023_icon_click")
    end
end

function M:OnClickAchBtn()
    UIHelper.ShowView(UIViewDef.AchievementMain)
    self.achievementModel:SetEnterRedPointOff()
    self:RefreshAchRedPoint()
end

function M:OnClickFriendBtn()
    CommonHelper.GameFlowLog("homepage3_bottom_friend_click")
    UIHelper.ShowView(UIViewDef.Friend)
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.HallFriendEnter)
end

function M:OnClickCyberpunk()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.Cyberpunk)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityCyberpunkMain,activity_data)
        CommonHelper.GameFlowLog("activity_pixel_icon_click")
    end
end

function M:OnClickNormalSign()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.NormalSign)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityNormalSign,activity_data)
    end
end

function M:OnClickYdxDraw()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.YdxClothDraw)
    if activity_data then

        UIHelper.ShowView(UIViewDef.ActivityYdxDrawMain,activity_data)
    end
end

function M:OnClickDreamFoxBtn()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DreamFox)
    if activity_data then
        CommonHelper.GameFlowLog("activity_3rd_icon_click")
        UIHelper.ShowView(UIViewDef.DreamFoxMain,activity_data)
    end
end

function M:OnClickAIChallenge()
    local activity_data=self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AIChallenge)
    if activity_data then
        --CommonHelper.GameFlowLog("activity_sg_test_icon_click")
        --UIHelper.ShowView(UIViewDef.Activity,activity_data)
        local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AIChallenge)
        UIHelper.ShowView(UIViewDef.ActivityAIChallengeMain, activity_data)
    end
    CommonHelper.GameFlowLog("activity_aichallenge_icon_click")
end

function M:OnClickAK2PBtn()
    UIHelper.ShowView(UIViewDef.AK2PActivityMain)
    CommonHelper.GameFlowLog("activity_ak_icon_click")
end

function M:OnClickAKBattleBtn()
    UIHelper.ShowView(UIViewDef.AKBattleMain)
end

function M:OnClickLanternBtn()
    UIHelper.ShowView(UIViewDef.ActivityLantern)
    CommonHelper.GameFlowLog("lantern_fair_icon_click")
end

function M:OnClickSpringSportBtn()
    UIHelper.ShowView(UIViewDef.SpringSportMain)
    CommonHelper.GameFlowLog("activity_sports_icon_click")
end

function M:OnClickOVBtn()
    UIHelper.ShowView(UIViewDef.OVActivityMain)
    CommonHelper.GameFlowLog("activity_ov_icon_click")
end


function M:OnClickDALH5Btn()
    CommonHelper.GameFlowLog("activity_dal_test_icon_click")
    UIHelper.ShowView(UIViewDef.Activity, {activityType = EnumDefine.ActivityType.DALLycorisH5})
end

function M:OnClickKJH5Btn()
    --CommonHelper.GameFlowLog("activity_kj_h5_icon_click")
    UIHelper.ShowView(UIViewDef.Activity, {activityType = EnumDefine.ActivityType.KJLycorisH5})
end

function M:OnClickLRSign()
    CommonHelper.GameFlowLog("activity_lr_sign_in_entry_click")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.LySign)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityLRSign,activity_data)
    end
end

function M:OnClickGHH5Btn(go,isClickBanner)
    CommonHelper.GameFlowLog("activity_gh_test_icon_click")
    UIHelper.ShowView(UIViewDef.Activity, {activityType = EnumDefine.ActivityType.GHLycorisH5})
end

function M:OnClickJDSign(go,isClickBanner)
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.JDSign)
    if activity_data then
        CommonHelper.GameFlowLog("activity_JD_sign_in_entry_click")
        UIHelper.ShowView(UIViewDef.ActivityJDSign,activity_data)
    end
end

function M:OnClickGHH5Btn(go,isClickBanner)
    CommonHelper.GameFlowLog("activity_gh_test_icon_click")
    UIHelper.ShowView(UIViewDef.Activity, {activityType = EnumDefine.ActivityType.GHLycorisH5})
end

function M:OnClickXczDrawBtn()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.XczDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityXczDrawMain,activity_data)
    end
end

function M:OnClickOVH5Btn()
    UIHelper.ShowView(UIViewDef.Activity, {activityType = EnumDefine.ActivityType.OVH5})
end

function M:OnClickWorkPlaceBtn(go,isClickBanner)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_ol_banner_click")
    else
        CommonHelper.GameFlowLog("activity_ol_display")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.WorkPlace)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityWorkPlaceMain,activity_data)
    end
end

function M:OnClickDalSign()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DalSign)
    if activity_data then
        CommonHelper.GameFlowLog("activity_dal_sign_in_entry_click")
        UIHelper.ShowView(UIViewDef.ActivityDalSign,activity_data)
    end
end


function M:ActivityFlowLog(cfg_item, key)
    if cfg_item ~= nil and cfg_item[key] ~= nil then
        CommonHelper.GameFlowLog(cfg_item[key])
    end
end

function M:UpdateActivityInfo()
    self:UpdateActivityBtns()
end

function M:InitActivityBtns()
    local activity_list_data = self.activityModel:GetActivityList()
    local activity_type_2_data = {}
    if activity_list_data ~= nil then
        for _, activity_data in ipairs(activity_list_data) do
            activity_type_2_data[activity_data.activityType] = activity_data
        end
    end
    for key, go in pairs(self.layout_binder) do
        self.btn_binders[key] = CommonHelper.GetUIElemBinder(go)
        self.btn_list[key] = go
    end
    local sortBtnList = {}
    self.loadBtnsGo = self.loadBtnsGo or {}
    for activity_type, cfg_item in pairs(activity_config) do
        local activity_data = activity_type_2_data[activity_type]
        local isShow = self:CheckSpecialShow(activity_type,cfg_item)
        if activity_data ~= nil and cfg_item.btnName and self.btn_binders[cfg_item.btnName] == nil and isShow then
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.HallBtnPrefabs, cfg_item.btnName)
            local btnGoLayout = cfg_item.isNormal and self.uiElemsBinder.normalLayout or self.uiElemsBinder.layoutTrans
            local btnGo = FunctionUtil.newObject(prefab, btnGoLayout)
            local btnBinder = CommonHelper.GetUIElemBinder(btnGo)
            self.btn_binders[cfg_item.btnName] = btnBinder
            self.btn_list[cfg_item.btnName] = btnGo
            table.insert(self.loadBtnsGo,cfg_item.btnName)
            UITools.RemoveSelfClickHandle(self, self.btn_list[cfg_item.btnName], self[cfg_item.click])
            UITools.AddSelfClickHandle(self, self.btn_list[cfg_item.btnName], self[cfg_item.click])
            LocalizationUtil.UpdateFont(btnGo, btnBinder)
            LocalizationUtil.UpdateUILanguage(btnBinder, self.uiResLoaderCmptCache)
            if cfg_item.btnsLayout_sort then
                sortBtnList[cfg_item.btnName] = cfg_item.btnsLayout_sort
            end
            self:RegisterLimitActivityRed(activity_type,btnBinder.reddot)
        end
        if self.btn_list[cfg_item.btnName] and (activity_data == nil or isShow == false)  then
            self.btn_list[cfg_item.btnName]:SetActive(false)  --先不销毁，可能有其他逻辑
            self.btn_list[cfg_item.btnName] = nil
            self.btn_binders[cfg_item.btnName] = nil
        end
    end
    if #sortBtnList > 1 then
        table.sort(sortBtnList,function(a, b)
            return a > b
        end)
    end
    --此处排序仅针对排在最初的第几个，其他的活动排序都是根据activityType数值排序
    for btnName,v in pairs(sortBtnList) do
        self.btn_list[btnName].transform:SetSiblingIndex(0)
    end

    --注册下左侧常驻活动红点 活动中心，智雀学院
    local activityCenterbinder = CommonHelper.GetUIElemBinder(self.layout_binder.activity)
    local mahjongStudyBtnbinder = CommonHelper.GetUIElemBinder(self.layout_binder.mahjongStudyBtn)
    self:RegisterRed(RedEnumDefine.RedName.ActivityCenter,activityCenterbinder.reddot)
    self:RegisterRed(RedEnumDefine.RedName.MahjongStudy,mahjongStudyBtnbinder.reddot)

end

--一些奇葩活动有特殊逻辑
function M:CheckSpecialShow(activity_type)
    if activity_type == EnumDefine.ActivityType.DALLycorisH5 then
        ---@type BagpackModel
        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
        local ownNum = bagpackModel:GetItemNum(14318)
        if ownNum > 0 then
            return false
        end
    end
    return true
end

--这里注册一些非常驻性活动红点
function M:RegisterLimitActivityRed(activity_type,reddot)
    local redNodeName
    if activity_type == EnumDefine.ActivityType.ComeBack then
        redNodeName = RedEnumDefine.RedName.ComeBack
    end
    if activity_config[activity_type] and activity_config[activity_type].redNodeName then
        redNodeName = activity_config[activity_type].redNodeName
    end
    if redNodeName then
        self.ignoredReds = self.ignoredReds or {}
        self.ignoredReds[activity_type] = true
        self:RegisterRed(redNodeName,reddot)
    end
end

--[[
    这里是统一的按钮和红点处理(根据返回的活动列表信息)
    如果需要特殊的处理红点和按钮显示/隐藏， 可以从这里排除
]]
function M:UpdateActivityBtns()
    local activityModel = self.activityModel
    local activity_list_data = activityModel:GetActivityList()
   --[[ --TODO 测试专用强制塞入数据
    if activity_list_data and activity_list_data[1] then
        local data = TableUtil.DeepCopy(activity_list_data[1])
        data.activityId = 83001
        data.activityType = 83
        table.insert(activity_list_data,data)
    end]]

    local activity_type_2_data = {}
    if activity_list_data ~= nil then
        for _, activity_data in ipairs(activity_list_data) do
            activity_type_2_data[activity_data.activityType] = activity_data
        end
    end
    local btn_binders = self.btn_binders
    local btn_list = self.btn_list
    --是否显示活动中心红点
    local is_activity_center_reddot = false
    self.activityCountDowns = {};
    self.countDownTable:Clear();
    local countDown = false;
    for activity_type, cfg_item in pairs(activity_config) do
        local activity_data = activity_type_2_data[activity_type]
        if activity_data ~= nil and cfg_item.show_countdown_time then

            table.insert(self.activityCountDowns, activity_data);
            if countDown == false then
                self.countDownTable:Append(self.OnCountDownTimer,1,-1,self);
                countDown = true;
            end

        end
        --兼容活动id
        local same_act_id = true
        if cfg_item and cfg_item.activity_id and activity_data then
            if cfg_item.activity_id ~= activity_data.activityId then
                same_act_id = false
            end
        end

        self.ignoredReds = self.ignoredReds or {}
        if not self.ignoredReds[activity_type] then  -- 这里只是临时这样处理，兼容之前的红点逻辑，但是被新红点系统注册过的活动，无需在此处理红点数据了
            if activity_data ~= nil and same_act_id then
                if cfg_item.btnName ~= nil and btn_list[cfg_item.btnName] then
                    if activityModel:CheckActIsStart(activity_data) and activity_data.showType ~= 1  then
                        btn_list[cfg_item.btnName]:SetActive(true)
                        local binder = btn_binders[cfg_item.btnName]
                        if activity_type == EnumDefine.ActivityType.NewerSevenDays then
                            --todo：七日之旅红点处理
                            local taskModelData = GameModules.ModelMgr:GetModel(EModelType.NewerTenDaysTask)
                            if taskModelData then
                                taskModelData:getNewerTask()
                            end
                        elseif activity_type == EnumDefine.ActivityType.SummerLive2023 then
                            local summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
                            local menu_redpoint = summerLiveModel:GetIsViewLiveMenu() == false
                            binder.reddot:SetActive(activity_data.redPoint or menu_redpoint)
                        elseif activity_type == EnumDefine.ActivityType.Xmas then
                            binder.reddot:SetActive(activity_data.redPoint)
                            local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
                            --请求下圣诞活动主界面信息
                            christmasModel:xmasMainPageInfo(activity_data.activityId)
                        elseif activity_type == EnumDefine.ActivityType.FantasyAdv2 then
                            local state = csharp.PlayerPrefs.GetInt("act_white_lover_new_skin",0)
                            local redpoint = false
                            if state == 0 then
                                redpoint = true
                            end
                            binder.reddot:SetActive(activity_data.redPoint or redpoint)
                        elseif activity_type == EnumDefine.ActivityType.Anniversary2Melody then
                            local showRedPoint = csharp.PlayerPrefs.GetInt(PrefsKey.is_first_enter_melody, 1) == 1
                            binder.reddot:SetActive(activity_data.redPoint or showRedPoint)
                        elseif activity_type == EnumDefine.ActivityType.MahjongStrongest then
                            self:RefreshMahjongStrongest(cfg_item.btnName)
                        elseif activity_type == EnumDefine.ActivityType.StarActivity then
                            ---@type StarActivityModel
                            local starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
                            local isHaveRed = starActivityModel:GetStarActivityRedState()
                            binder.reddot:SetActive(activity_data.redPoint or isHaveRed)
                        elseif activity_type == EnumDefine.ActivityType.AIChallenge then
                            local s_date=os.date("*t",  os.time())
                            local todayYMD={year = s_date.year,month = s_date.month,day = s_date.day}
                            local todayLocalKey=PrefsKey.aiChallenge_is_first_enter_melody.."_"..DateUtil.FormatDate(todayYMD)
                            local showRedPoint =CommonHelper.GetLocalNewTagShow(todayLocalKey,1)
                            binder.reddot:SetActive(activity_data.redPoint or showRedPoint)
                        elseif activity_type == EnumDefine.ActivityType.AKBattle then
                            local showRedPoint = csharp.PlayerPrefs.GetInt(PrefsKey.is_first_enter_akbattle, 1) == 1
                            binder.reddot:SetActive(activity_data.redPoint or showRedPoint)
                        else
                            binder.reddot:SetActive(activity_data.redPoint)
                        end
                    else
                        btn_list[cfg_item.btnName]:SetActive(false)
                    end
                end
                if cfg_item.is_center_reddot then
                    --红点存在本地,跟活动Tab页一直
                    if not is_activity_center_reddot then
                        is_activity_center_reddot = activityModel:GetActivityTabRedPoint(activity_type)

                        if activity_type == EnumDefine.ActivityType.NewbieSurvey then
                            if self.activityModel.newbie_survey_red_point then
                                local cfg = Configuration.activity_tab_config[activity_type]
                                if cfg ~= nil and csharp.PlayerPrefs.HasKey(cfg.local_key) then
                                    is_activity_center_reddot = is_activity_center_reddot or activity_data.redPoint
                                else
                                    is_activity_center_reddot = activity_data.redPoint
                                end
                            else
                                is_activity_center_reddot = false
                            end
                        elseif activity_type == EnumDefine.ActivityType.StageSurvey then
                        elseif activity_type == EnumDefine.ActivityType.GrandPrixTournament then
                        elseif activity_type == EnumDefine.ActivityType.OVH5 then
                        else
                            is_activity_center_reddot = is_activity_center_reddot or activity_data.redPoint
                        end
                    end
                end
            else
                if cfg_item.btnName ~= nil and btn_list[cfg_item.btnName] then
                    btn_list[cfg_item.btnName]:SetActive(false)
                end
            end
        end
    end
    --活动中心显示的红点,  --现在活动中心的红点不受外面开的限时活动红点影响
    --self.btn_binders.activity.reddot:SetActive(is_activity_center_reddot)
end

function M:OnRefershMemoryRainRed()
    if self.btn_list then
        local binder = self.btn_binders["rainMemBtn"]
        if binder then
            ---@type MemoryRainModel
            local memoryRainModel = GameModules.ModelMgr:GetModel(EModelType.MemoryRainModel)
            local isHaveRed = memoryRainModel:GetStarMemoryRainRed()
            binder.reddot:SetActive(isHaveRed)
        end
    end
end

function M:OnSkinGameTrigger(is_start,skin_id)
    if is_start then
        self:OnClickHideMainViewBtn()
        self.uiElemsBinder.closePreClick:SetActive(false)
    else
        self:OnClickEventMask()
    end
end

function M:OnSkinChangeState(is_start)
    if is_start then
        self:OnClickHideMainViewBtn()
        self.uiElemsBinder.closePreClick:SetActive(false)
    else
        self:OnClickEventMask()
    end
end

function M:OnRefershStarActivityRed()
    if self.btn_list then
        local binder = self.btn_binders["starActivityBtn"]
        if binder then
            ---@type StarActivityModel
            local starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
            local isHaveRed = starActivityModel:GetStarActivityRedState()
            binder.reddot:SetActive(isHaveRed)
        end
    end
end

function M:RefreshMahjongStrongest(btnName)
    if self.btn_list then
        local binder = self.btn_binders[btnName]
        if binder == nil then
            return
        end
        binder.reddot:SetActive(false)
        if nil == self.mahjongStrongestTimeTable then
            return
        end
        --麻雀最强战 时间显示
        if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
            self.activityModel:RefershMahjongStrongestState(true)
            local state = self.activityModel:GetMahjongStrongestState()
            --刷新麻雀最强战状态 state:1 不显示 2 显示倒计时 3 显示正在进行
            if state == 1 then
                self.btn_list[btnName]:SetActive(false)
                if self.mahjongStrongestTimeTable then
                    self.mahjongStrongestTimeTable:Clear()
                end
            else
                self.btn_list[btnName]:SetActive(true)
                if self.mahjongStrongestTimeTable then
                    self.mahjongStrongestTimeTable:Clear()
                end
                self.mahjongStrongestTimeTable:Append(function()
                    local state,time = self.activityModel:GetMahjongStrongestState()
                    if state == 1 then
                        self.btn_list[btnName]:SetActive(false)
                        if self.mahjongStrongestTimeTable then
                            self.mahjongStrongestTimeTable:Clear()
                        end
                    elseif state == 2 then
                        local date = DateUtil.Sec2DHMS(time)
                        binder.timeText.text = string.format("%s日 %02d:%02d:%02d",date.day,date.hour,date.min,date.sec)
                    elseif state == 3 then
                        binder.timeText.text = i18NStr.ACT_SAIKYOUSEN_ENTRY_TEXT
                    end
                end,1,-1,nil,nil,true)
            end
        else
            self.btn_list[btnName]:SetActive(false)
            if self.mahjongStrongestTimeTable then
                self.mahjongStrongestTimeTable:Clear()
            end
        end
    end
end

function M:CheckNewPoolClose(activity_data)
    if self.newPoolTimerTable ~= nil then
        self.newPoolTimerTable:Clear()
    end
    local duration = activity_data.endTime - activity_data.currentTime
    if activity_data.endTime > 0 and activity_data.currentTime < activity_data.endTime then
        self.newPoolTimerTable:Append(function()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
            activityModel:activityList()
        end,duration,1)
    end
end

function M:UpdateSpecialPack()
    local activityModel = self.activityModel
    local is_show_enter, is_reddot = activityModel:GetSpecialPackInfo()
    self.btn_list.specialPack:SetActive(is_show_enter)
    self.btn_binders.specialPack.reddot:SetActive(is_reddot)
end

function M:RefreshNewerTenDayTaskRedPoint( ... )
    if self.btn_binders == nil or self.btn_binders.sevenDay == nil then
        return
    end
    local taskModel = GameModules.ModelMgr:GetModel(EModelType.NewerTenDaysTask)
    self.btn_binders.sevenDay.reddot:SetActive(false)
    if taskModel ~= nil then
        if taskModel:checkNewerTaskRedPoint() then
            self.btn_binders.sevenDay.reddot:SetActive(true)
        end
        if taskModel.taskData ~= nil and #taskModel.taskData.days <= 0 then
            self.btn_binders.sevenDay.reddot:SetActive(false)
        end
    end
    local activityModel = self.activityModel
    if activityModel ~= nil then
         local aimActivty = activityModel:GetAimActivityByType(EnumDefine.ActivityType.NewerSevenDays)
         if aimActivty ~= nil then
            local curTime = aimActivty.currentTime + (os.time()-activityModel.clientStartTime)
            if curTime > aimActivty.endTime then
                self.btn_list.sevenDay:SetActive(false)
                activityModel:RemoveActivity(EnumDefine.ActivityType.NewerSevenDays)
            else
                self.btn_list.sevenDay:SetActive(true)
            end
         else
            self.btn_list.sevenDay:SetActive(false)
         end
    end
end

function M:RefreshNewCaptainRedPoint( ... )
    if self.btn_binders == nil or self.btn_binders.newCaptain == nil then
        return
    end
    self:RegisterRed(RedEnumDefine.RedName.NewbieArea, self.btn_binders.newCaptain.reddot)
    --[[---@type NewCaptainTaskModel
    local taskModel = GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel)
    if taskModel.CaptainChapterData ~= nil then
        local isRed = taskModel:CheckTaskRedPoint()
        self.btn_binders.newCaptain.reddot:SetActive(isRed)
    else
        local activityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.NewerChallenge)
        if activityData then
            if activityData.redPoint then
                self.btn_binders.newCaptain.reddot:SetActive(activityData.redPoint)
                return;
            end
        end
        local checkCaptain = csharp.CryptoPrefs.GetInt("checkcaptainactivity", 0)
        self.btn_binders.newCaptain.reddot:SetActive(checkCaptain==0);
    end]]
end

function M:OnRedCheckTimer( ... )
    self:RefreshNewerTenDayTaskRedPoint()
    self:RefreshNewCaptainRedPoint()
    self:RefreshDownLoadState()
end

function M:CleanAddTimer()
    if self.afterSchoolCountDownTimer ~= nil then
        self.afterSchoolCountDownTimer:Stop()
        self.afterSchoolCountDownTimer = nil
    end
end

function M:CleanActivityAddTimer(timeTimerStr)
    if self[timeTimerStr] ~= nil then
        self[timeTimerStr]:Stop()
        self[timeTimerStr] = nil
    end
end

function M:CleanClothDrawTimer()
    if self.clothDrawTimer then
        self.clothDrawTimer:Stop()
        self.clothDrawTimer = nil
    end
end

function M:RefreshAchRedPoint()
    local uiElemsBinder = self.uiElemsBinder
    --local show_enter_red = self.achievementModel:GetEnterRedPoint()
    --local other_red = self.playerModel:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.AchieveSplAward)
    -- uiElemsBinder.achievementRedPoint:SetActive(show_enter_red or other_red)
    uiElemsBinder.achievementRedPoint:SetActive(false)

end

--region-----------------------------------------Net----------------------------

function M:OnSpecialBag(data, req_data)
    self:UpdateSpecialPack()
end

function M:OnUserObonProgress()
    --刷新下红点
    self:UpdateActivityInfo()
end

--添加活动倒计时
function M:AddActivityTimer(activityType)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData = activityModel:GetActivityData(activityType)
    if activityData then
        if activityData.currentTime < activityData.endTime then
            local cfg_item = activity_config[activityType]
            local binder = self.btn_binders[cfg_item.btnName]

            if binder then
                if binder.loudou ~=nil and not binder.loudou.activeSelf  then
                    binder.loudou:SetActive(true)
                end
                local timeNameStr = "countDownCount"..activityType
                local timeTimerStr = "countDownTimer"..activityType
                self.timerTimerTablesMap = self.timerTimerTablesMap or {}

                self[timeNameStr] = activityData.currentTime
                local remainTime = activityData.endTime - self[timeNameStr]
                local isShowTime = remainTime <= 259200 or cfg_item.alwaysShowTime
                binder.activityCountdown:SetActive(isShowTime)
                if isShowTime then
                    self[timeTimerStr] = self.countDownTable:Append(function()
                        self[timeNameStr] = self[timeNameStr] + 1
                        local remainTime = activityData.endTime - self[timeNameStr]
                        if remainTime >= 0 then
                            if activityType == EnumDefine.ActivityType.NewbieRoleGiveAway then
                                binder.activityTimeText.text = DateUtil.FormateLeftTime2(remainTime)
                            else
                                binder.activityTimeText.text = DateUtil.FormatTime2HMS2(remainTime)
                            end

                        else
                            self:CleanActivityAddTimer(timeTimerStr)
                            activityModel:activityList()
                        end
                    end,1,-1)
                    self.timerTimerTablesMap[activityType] = self[timeTimerStr]
                end
            end
        elseif activityData.currentTime < activityData.receiveEndTime then
            local cfg_item = activity_config[activityType]
            --展示公示期信息
            if  cfg_item.show_notice ==nil or  not cfg_item.show_notice then
                return
            end
            local binder = self.btn_binders[cfg_item.btnName]
            if binder then
                if binder.loudou ~=nil  then
                    binder.loudou:SetActive(false)
                end
                self.timerTimerTablesMap = self.timerTimerTablesMap or {}
                local timeNameStr = "countDownCount"..activityType
                local timeTimerStr = "countDownTimer"..activityType
                self[timeNameStr] = activityData.currentTime
                binder.activityCountdown:SetActive(true)
                self[timeTimerStr] = self.countDownTable:Append(function()
                    self[timeNameStr] = self[timeNameStr] + 1
                    local remainTime = activityData.receiveEndTime - self[timeNameStr]
                    if activityType == EnumDefine.ActivityType.KJLycorisH5 then
                        binder.activityTimeText.text=i18NStr["act_kj_h5_gsz"]
                        binder.timeGo:SetActive(false)
                    else
                        binder.activityTimeText.text=i18NStr["ai_study_challenge_settled"]
                    end
                    if remainTime >= 0 then
                        --binder.activityTimeText.text = DateUtil.FormatTime2HMS2(remainTime)
                    else
                        self:CleanActivityAddTimer(timeTimerStr)
                        activityModel:activityList()
                    end
                end,1,-1)
                self.timerTimerTablesMap[activityType] = self[timeTimerStr]

            end
        end
    end
end

function M:OnActivityList(data)
    self:InitActivityBtns()
    self:UpdateActivityInfo()
    self:CleanAddTimer()
    self:CleanClothDrawTimer()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)

    self:AddActivityTimer(EnumDefine.ActivityType.DRLinkage)
    self:AddActivityTimer(EnumDefine.ActivityType.StarActivity)
    self:AddActivityTimer(EnumDefine.ActivityType.FantasyAdv2)
    self:AddActivityTimer(EnumDefine.ActivityType.DRSignNew)
    self:AddActivityTimer(EnumDefine.ActivityType.PassReward)
    self:AddActivityTimer(EnumDefine.ActivityType.AnnualSummer)
    self:AddActivityTimer(EnumDefine.ActivityType.FuriousSprintReprint)
    self:AddActivityTimer(EnumDefine.ActivityType.ActSg)
    self:AddActivityTimer(EnumDefine.ActivityType.SGLabMem)
    self:AddActivityTimer(EnumDefine.ActivityType.Cyberpunk)
    --self:AddActivityTimer(EnumDefine.ActivityType.YdxClothDraw)
    self:AddActivityTimer(EnumDefine.ActivityType.AIChallenge)
    self:AddActivityTimer(EnumDefine.ActivityType.DreamFox)
    self:AddActivityTimer(EnumDefine.ActivityType.AKSign)
    self:AddActivityTimer(EnumDefine.ActivityType.ActivityLantern)
    self:AddActivityTimer(EnumDefine.ActivityType.SpringSport)
    self:AddActivityTimer(EnumDefine.ActivityType.AK)
    self:AddActivityTimer(EnumDefine.ActivityType.AKBattle)
    --self:AddActivityTimer(EnumDefine.ActivityType.XczDraw)
    self:AddActivityTimer(EnumDefine.ActivityType.WorkPlace)
    self:AddActivityTimer(EnumDefine.ActivityType.OvSign)
    self:AddActivityTimer(EnumDefine.ActivityType.YouYouMahjong)
    self:AddActivityTimer(EnumDefine.ActivityType.OV)
	self:AddActivityTimer(EnumDefine.ActivityType.OVH5)
    self:AddActivityTimer(EnumDefine.ActivityType.ClothDrawNew)
    self:AddActivityTimer(EnumDefine.ActivityType.Anniversary35rd)
    self:AddActivityTimer(EnumDefine.ActivityType.FantasyNight)
    self:AddActivityTimer(EnumDefine.ActivityType.Bartending)
    --self:AddActivityTimer(EnumDefine.ActivityType.BuPoDraw)
    self:AddActivityTimer(EnumDefine.ActivityType.RhymesNight)
    self:AddActivityTimer(EnumDefine.ActivityType.JDSign)
    self:AddActivityTimer(EnumDefine.ActivityType.GHLycorisH5)
    self:AddActivityTimer(EnumDefine.ActivityType.GHSign)
    self:AddActivityTimer(EnumDefine.ActivityType.KDSign)
    self:AddActivityTimer(EnumDefine.ActivityType.DALLycoris)
    self:AddActivityTimer(EnumDefine.ActivityType.GHLycoris)
    self:AddActivityTimer(EnumDefine.ActivityType.NewbieRoleGiveAway)
    self:AddActivityTimer(EnumDefine.ActivityType.AnnualReport)
    self:AddActivityTimer(EnumDefine.ActivityType.Anniversary4)
    self:AddActivityTimer(EnumDefine.ActivityType.FarewelGarden)
    self:AddActivityTimer(EnumDefine.ActivityType.DalSign)
    self:AddActivityTimer(EnumDefine.ActivityType.DALLycorisH5)
    self:AddActivityTimer(EnumDefine.ActivityType.Prison)
    self:AddActivityTimer(EnumDefine.ActivityType.PPSign)
    self:AddActivityTimer(EnumDefine.ActivityType.WenDaoAct)
    self:AddActivityTimer(EnumDefine.ActivityType.LoveCare)
    self:AddActivityTimer(EnumDefine.ActivityType.MemoryMahjong)
    self:AddActivityTimer(EnumDefine.ActivityType.KJLycorisH5)
    self:AddActivityTimer(EnumDefine.ActivityType.KJSignAct)
    self:AddActivityTimer(EnumDefine.ActivityType.KJ)
    self:AddActivityTimer(EnumDefine.ActivityType.LySign)
    --self:AddActivityTimer(EnumDefine.ActivityType.ShiningLadderActS5)

    local afterSchool_act = activityModel:GetActivityData(EnumDefine.ActivityType.AfterSchool)
    if afterSchool_act then
        if afterSchool_act.currentTime < afterSchool_act.endTime then
            self.curAfterSchoolTime = afterSchool_act.currentTime
            local remainTime = afterSchool_act.endTime - self.curAfterSchoolTime
            local isShowTime = remainTime <= 259200
            self.uiElemsBinder.afterSchoolCountdown:SetActive(isShowTime)

            self.afterSchoolCountDownTimer = self.countDownTable:Append(function()
                self.curAfterSchoolTime = self.curAfterSchoolTime + 1
                local remainTime = afterSchool_act.endTime - self.curAfterSchoolTime
                if isShowTime then
                    self.uiElemsBinder.afterSchoolTimeText.text = DateUtil.FormatTime2HMS2(remainTime)
                end
                if self.curAfterSchoolTime >= afterSchool_act.endTime and self.is_afterSchool_start == false  then
                    self.is_afterSchool_start = true
                    self:CleanAddTimer()
                    activityModel:activityList()
                end
            end,1,-1)
        end
    end
    
end

function M:CheckAdjustPosRedPoint()
    self.uiElemsBinder.adjustPosBtnReddot:SetActive(false)
    --2025/6/10 此版本后暂时屏蔽该红点
    --[[
    self.uiElemsBinder.adjustPosBtnReddot:SetActive(false)
    local isShow = self.playerModel:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.AdjustPos)
    local isNewGuide = false
    if self.playerModel:GetGuideState() == 0 then
        isNewGuide = true
    end
    if isShow and not isNewGuide then
        self.uiElemsBinder.adjustPosBtnReddot:SetActive(isShow)
        return
    end]]
end

function M:CheckMenuRedPoint()
    self:RegisterRed(RedEnumDefine.RedName.HallFoldingEnter, self.uiElemsBinder.menuBtnReddot)
    --[[self.uiElemsBinder.menuBtnReddot:SetActive(false)
    local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    local isShow = creditSystemModel:HasRedDot();
    if isShow then
        self.uiElemsBinder.menuBtnReddot:SetActive(isShow)
        return;
    end
    isShow = self.playerModel:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.AchieveSplAward)
    if isShow then
        self.uiElemsBinder.menuBtnReddot:SetActive(isShow)
        return;
    end

    local archivesModel = GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
    isShow=archivesModel:checkCombineRedDot()
    if isShow then
        self.uiElemsBinder.menuBtnReddot:SetActive(isShow)
        return;
    end

    --客服系统
    local customerSystemModel = GameModules.ModelMgr:GetModel(EModelType.CustomerSystemModel)
    local unread_count = customerSystemModel:GetUnReadMsgCount()
    isShow = unread_count > 0
    if isShow then
        self.uiElemsBinder.menuBtnReddot:SetActive(isShow)
        return
    end

    local value = csharp.PlayerPrefs.GetInt("MahjongGlossary_Red", 1)
    isShow = value == 0
    self.uiElemsBinder.menuBtnReddot:SetActive(isShow)]]
end

function M:OnCmdUserRedDot()
    --local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    --local is_show = redDotModel:GetRedDotState(EnumDefine.RedPointEnum.FriendApplyShow)
    --self.uiElemsBinder.friendRedPoint:SetActive(is_show)
    self:CheckMenuRedPoint();
    self:CheckAdjustPosRedPoint()
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnxmasMainPageInfo()
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    local cfg_item = activity_config[EnumDefine.ActivityType.Xmas]
    local binder = self.btn_binders[cfg_item.btnName]
     --圣诞活动的商店部分的红点有记录在客户端的，所以也要检查差客户端的记录
     local is_show_reddot = christmasModel:GetHallEntryReddot()
     if is_show_reddot ~= nil then
         binder.reddot:SetActive(is_show_reddot)
     end
end

function M:OnActivityReddotClickGo(activity_type)
    local cfg_item = activity_config[activity_type]
    if cfg_item ~= nil and cfg_item.is_center_reddot then
        self:UpdateActivityBtns()
    end
end

--endregion--------------------------------------NET----------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    --LocalizationUtil.UpdateUILanguage(self.layout_other_binder, self.uiResLoaderCmptCache)
    for i,binder in pairs(self.btn_binders or {}) do
        LocalizationUtil.UpdateUILanguage(binder, self.uiResLoaderCmptCache)
    end
    --麻雀最强战 时间显示
    self:RefreshMahjongStrongest("mahjongStrongest")
    --闪耀天梯icon特殊逻辑
    local cfg = activity_config[EnumDefine.ActivityType.ShiningLadder]
    local binder = self.btn_binders[cfg.btnName];
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local shiningLadderData=activityModel:GetActivityData(EnumDefine.ActivityType.ShiningLadder)

    if binder ~= nil and shiningLadderData  then
        local remainTime = CommonHelper.GetRemainTime(shiningLadderData.endTime);
        if remainTime <= 0 then
            binder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityHallNew", "shiningLadder_icon"..LocalizationUtil.GetLanPrefix())
            binder.icon:SetNativeSize()
        else
            local d,h,m,s = DateUtil.GetTimeStep(remainTime)
            local showSmallIcon=false
            if d >= 3 then
                showSmallIcon=true
            elseif d>=1 and d<3 then
                showSmallIcon=true
            elseif d<1 and h >= 1 then
                showSmallIcon=true
            else
                showSmallIcon=true
            end
            if  showSmallIcon  then
                binder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityHallNew", "shiningLadder_icon_2"..LocalizationUtil.GetLanPrefix())
                binder.icon:SetNativeSize()
            end
        end

    end

    --闪耀天梯S5特殊逻辑
    local cfg = activity_config[EnumDefine.ActivityType.ShiningLadderActS5]
    local binder = self.btn_binders[cfg.btnName];
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local shiningLadderData=activityModel:GetActivityData(EnumDefine.ActivityType.ShiningLadderActS5)
    if binder ~= nil and shiningLadderData  then
        local remainTime = CommonHelper.GetRemainTime(shiningLadderData.endTime)
        local d,h,m,s = DateUtil.GetTimeStep(remainTime)
        local curTime = CommonHelper.GetCurrSrvTime()
        if curTime >= shiningLadderData.endTime and curTime <= shiningLadderData.receiveEndTime then
            binder.remainTime.text = i18NStr.ai_study_challenge_settled
        else
            if d > 3 then
                binder.remainTime.text = i18NStr.LANTERN_RIDDLES_STATE_1
            else
                binder.remainTime.text = DateUtil.FormateLeftTime3(remainTime)
            end
        end
    end

    self:OnMjPracticeHome()
end

function M:GetGuideTarget(name)
    return self.uiElemsBinder[name]
end


function M:OnClickLoveCareBtn(go,isClickBanner)
    if isClickBanner then
        CommonHelper.GameFlowLog("activity_Nurse_banner_click")
    else
        CommonHelper.GameFlowLog("activity_Nurse_display")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.LoveCare)
    if activity_data then
        UIHelper.ShowView(UIViewDef.LoveCareMain,activity_data)
    end
end

function M:OnClickKDAct(_,isClickBanner)

    if isClickBanner then
        CommonHelper.GameFlowLog("activity_kakegurui_banner_click")
    else
        CommonHelper.GameFlowLog("activity_kakegurui_icon_click")
    end
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.MemoryMahjong)
    if activity_data then
      
        UIHelper.ShowView(UIViewDef.KdActMain,activity_data)
    end
end

function M:OnClickKJBtn(_)
    --banner点击的埋点由hall_banner_config(495001)的log字段上报，这里只处理大厅图标
    CommonHelper.GameFlowLog("activity_kj_icon_click")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.KJ)
    if activity_data then
        UIHelper.ShowView(UIViewDef.KJActMain,activity_data)
    end
end

function M:OnClickKJSignBtn()
    CommonHelper.GameFlowLog("activity_kj_sign_in_entry_click")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.KJSignAct)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityKJSign,activity_data)
    end 
end

return M
