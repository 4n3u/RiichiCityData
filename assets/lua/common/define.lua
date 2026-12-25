--[[
--  Description: 全局对象定义
--]]

---@class Award
---@field itemId number
---@field category Category
---@field count number

-- 流程状态类型
EProceStateType = {
    Login = "ProceStates/ProceLogin",
    Hall = "ProceStates/ProceHall",
    NormalRoom = "ProceStates/ProceNormalRoom",
    ReplayRoom = "ProceStates/ProceReplayRoom",
    Lottery = "ProceStates/ProceLottery",
    Guide = "ProceStates/ProceGuide",
    GuideGame = "ProceStates/ProceGameGuide",
}

SceneType = {
    Main                     = "Main",
    Hall                     = "Hall",
    Room                     = "Room",
    Loading                  = "Loading",
    NormalGame               = "NormalGame",
    LotteryScene             = "paomian",
    TablePreview             = "TablePreview",
    TournamentMatchingResult = "TournamentMatchingResult",   --官方赛匹配完成后的3D场景
    MusicGame                = "MusicGame",
    DiscussGame              = "DiscussGame",
    DropMjGame               = "DropMjGame",
    PacManGame               = "PacManGame",
    RogueLikeGame            = "RogueLikeGame",
    FlappyBirdGame           = "FlappyBirdGame",
    StoryCity                = "StoryCity",
    SkillMahjong             = "SkillMahjong",
    SkillMahjongMap          = "SkillMahjongMap",
    MemoryMahjong            = "MemoryMahjong",
    RhythmGame               = "RhythmGame"
}

SoundType = {
    back = 0,-- 背景
    GameAct = 3,-- 游戏操作()
    UI = 4, -- ui
    FanType = 5, --番型
    RoleAct = 6, --牌局操作（具体的角色音效）
    Voice = 7, --人声说话
    Guide = 8, --新手配音
    RoleAuto = 9, --自动触发的音效
    Chat = 10,
    UIBg = 11, --一些UI界面背景
    BackLiZhi = 12, --立直时候背景音乐
    Extension = 13,--扩展一音效，音量跟随GameAct
    AnnualReport = 14, --年度报告背景音乐单独控制 
    AnnualReportUI = 15,--
    BackZhanDou = 16, --战斗时候背景音乐
    PreVoice = 17, --预览声音
    StoryBGM = 18, --背景bgm
    Extension2 = 19, --扩展一音效，音量跟随GameAct
    BgmFadeOut = 20, --bgm淡出的as
}

--音效控制的分类
SoundCtrlType = {
    BgMusic = "BgMusic_New", --背景音乐
    BgLiZhiMusic = "BgLiZhiMusic_New", --立直
    Audio = "Audio_New", -- 音效
    Voice = "Voice_New", -- 人声（局内）
    VoiceOut = "VoiceOut_New", -- 人声（局外）
    AllSound = "AllSound_New", --总音量
    OperAudio = "OperAudio_New",--战斗Bg 音乐
    AnnualReport = "AnnualReport_New",
    PreVoice = "PreVoice_New",--预览声音
}

SoudTypeToCtrlType = {
    [SoundType.back]           = SoundCtrlType.BgMusic,
    [SoundType.GameAct]        = SoundCtrlType.Audio,
    [SoundType.Extension]      = SoundCtrlType.Audio,
    [SoundType.Extension2]     = SoundCtrlType.Audio,
    [SoundType.UI]             = SoundCtrlType.Audio,
    [SoundType.FanType]        = SoundCtrlType.Voice,
    [SoundType.RoleAct]        = SoundCtrlType.Voice,
    [SoundType.Voice]          = SoundCtrlType.VoiceOut,
    [SoundType.Guide]          = SoundCtrlType.Voice,
    [SoundType.RoleAuto]       = SoundCtrlType.Voice,
    [SoundType.Chat]           = SoundCtrlType.Voice,
    [SoundType.UIBg]           = SoundCtrlType.Audio,
    [SoundType.BackLiZhi]      = SoundCtrlType.BgLiZhiMusic,
    [SoundType.BackZhanDou]    = SoundCtrlType.OperAudio,
    [SoundType.AnnualReport]   = SoundCtrlType.AnnualReport,
    [SoundType.AnnualReportUI] = SoundCtrlType.AnnualReport,
}

EnumDefine = {
    --音游选择模式
    MusicGameMode = {
        Easy=1,
        Hard=2,
    },

    -- 提示框类型
    PromptType = {
        Tips = 1, --提示
        Reward_Tips = 2, --单个奖励和提示
        Rewards_Tips = 3, -- 奖励列表和提示
        Address = 4, --地址
        Exchange = 5 -- 兑换
    },

    ButtonState = {
        Normal = 0,
        Gray = 1,
        Active = 2,
    },

    ServerConnectState = {
        START = 1,
        CONNECTED = 2,
        CONNECTE_FAILED = 3,
        NOTReachable = 4,
    },

    -- 图集名
    AtlasName = {
        Common = "Common",
        CommonWidget = "CommonWidget",
        CommonWidget2 = "CommonWidget2",
        CommonPopup = "CommonPopup",
        Mail = "Mails",
        RoomList = "RoomList",
        Skill = "Skill",
        Vip = "Vip",
        Room = "Room",
        LotteryDraw = "LotteryDraw",
        Desk = "Desk",
        Cards = "Cards",
        CardsBg = "CardsBg",
        RoomAnim = "RoomAnim",
        RoomOperTips = "RoomOperTips",

        RoomResultSingle = "RoomResultSingle",
        RoomResultLiuJu = "RoomResultLiuJu",
        PersonalInfo = "PersonalInfo",
        PersonalNewInfo = "PersonalNewInfo",

        ShopItems = "ShopItems",
        Shop = "Shop",
        ShopSkins = "ShopSkins",
        SpecialPack = "SpecialPack",
        ShopSkinShowBanner = "ShopSkinShowBanner",

        Tournament = "Tournament",
        TournamentResult = "TournamentResult",
        TournamentBuildHall = "TournamentBuildHall",
        Title = "Title",

        Hall = "Hall",
        HallBg = "HallBg",
        Item = "Item",
        Guide = "Guide",
        ActivitySign = "ActivitySign",
        Role = "Role",
        Champion = "Champion",
        PcPay = "PcPay",
        Log = "Log",
        Set = "Set",
        ActivityHedge = "ActivityHedge",
        ActivityCupGuess = "ActivityCupGuess",
        Draw = "Draw",
        LeaderBoard = "LeaderBoard",
        Login = "Login",
        ActivityNewerSevenDays = "ActivityNewerSevenDays",
        SummerLive = "ActivitySummer",
        TournamentRoleMgr = "TournamentRoleMgrNew",
        TournamentBuild = "TournamentBuild",
        Task = "TaskNew",
        ActivityHall = "ActivityHall",
        ActivityObon = "ActivityObon",
        ActivitySurvey = "ActivitySurvey",

        ActivityChallengeBattle = "ActivityChallengeBattle",
        ActivityChallengeRivalHead = "ActivityChallengeRivalHead",
        ActivityChallengeHouse = "ActivityChallengeHouse",
        ActivityChallengeRole = "ActivityChallengeRole",

        Reward = "Reward",

        ActivitySocialGroup = "ActivitySocialGroup",

        TournamentOffice = "TournamentOffice",

        ActivityHallNew = "ActivityHallNew",

        ActivityChristmas = "ActivityChristmas",
        ActivityChristmasBattle = "ActivityChristmasBattle",

        AnnualReportBigNews = "AnnualReportBigNews",
        AnnualReportRole = "AnnualReportRole",
        ShopNewBackGround = "ShopNewBackGround",
        ShopNewGallery = "ShopNewGallery",

        ActivityAiChallenge="ActivityAIChallengeMain",
        ArchivesTeamSolderPop="ArchivesTeamSolderPop"
    },
    --角色立绘显示界面名称
    ShowRolePanel = {
        ShowRole = "ShowRole", --显示立绘界面
        Role = "Role", --显示角色信息界面
        GameResultSingle = "GameResultSingle",
        GameResultFinal = "GameResultFinal",
        Matching = "Matching",
        MatchingResultLeft = "MatchingResultLeft",
        MatchingResultRight = "MatchingResultRight",
        MatchingResultTop = "MatchingResultTop",
        MatchingResultBottom = "MatchingResultBottom",
        RoomAnimLeft = "RoomAnimLeft",
        RoomAnimRight = "RoomAnimRight",
        RoomAnimTop = "RoomAnimTop",
        RoomAnimBottom = "RoomAnimBottom",
        ResultScoreLeft = "ResultScoreLeft",
        ResultScoreRight = "ResultScoreRight",
        ResultScoreTop = "ResultScoreTop",
        ResultScoreBottom = "ResultScoreBottom",
        PersonalPopup = "PersonalPopup",
        SkillSpine = "SkillSpine",
        DrawResult = "DrawResult",
        FriendRoomReady = "FriendRoomReady",
        SummerSettleMent = "SummerSettleMent",
        SummerSettleChampion = "SummerSettleChampion",
        UpStage = "UpStage",--升段
        Shop = "Shop",--商城
        AnnualReportHead = "AnnualReportHead", --年度报告头像
        AnnualReportRole = "AnnualReportRole", --年度报告角色
        PersonalCarte = "PersonalCarte", --名片
        Hall = "Hall",
        MatchingLoading = "MatchingLoading",
        PersonalCenterNormal = "PersonalCenterNormal", --生涯
    },

    --网络状态
    NetQuality = {
        Good = 3, --良好
        Fair = 2,
        Bad = 1,
        Invalide = 0,
    },

    GameQuality={
        Low=1,
        Medium=2,
        High =3,
    },

    GamePlayType = {
        All                  = 0,
        Rank                 = 1001, --段位场Game
        Match                = 1002, --比赛
        Friend               = 1003, --友人房
        OneRoundFight        = 1004, --一局战
        OneRoundFightLobby   = 1005, --一局战大厅
        DirectiveWar         = 1007, --指令战
        TwoPlay              = 1006, --二人麻将玩法(已经放到友人房里面了)
        LeisureDirectiveWar  = 1008, --休闲场指令战
        LeisureQingYiSeTrial = 1009, --休闲场清一色试炼
        LeisureTaiWan        = 1010, --台麻     
        AK2P                 = 1011, --AK联动二人麻将
        AIChallenge          = 1012, --AI突围挑战赛
        YouYou               = 1013, --悠悠麻将
        Seventeen            = 1014, --十七步
        MahjongStudy         = 1015, --练习场
        BleedMahjong         = 1016, --流血麻将
        CombineMahjong       = 1,    --合成麻将
        TaiWanRank           = 1021, --台麻段位战
        HiddenWar            = 1022, --隐牌战
        MemoryMahjong        = 1023, --记忆麻将
        MemoryMahjongFriend  = 1024, --记忆麻将
        Purgatory            = 1025, --炼狱逃杀
    },

    GameModeType = {
        Normal        = 0, --正常游戲段位战
        QingYiSeTrial = 1, --清一色试炼
        DirectiveWar  = 2, --指令战
        TaiWan        = 3, --台麻
        AK2P          = 4, --AK联动二人麻将
        YouYou        = 5, --悠悠麻将
        Seventeen     = 6, --十七步
        Bleed         = 7, --流血麻将
        Hidden        = 8, --隐牌战
        MemoryMahjong = 9, --记忆麻将
        Purgatory     = 10, --炼狱逃杀
    },
    
    LeisureGameModeType = { --有gameplay的就用对应gameplay类型
        All           = 0, --休闲场总段位特殊类型
        DropMjGame    = 1019, --合成麻将
        LeisureQingYiSeTrial = 1009, --清一色试炼
        Bleed         = 1016, --流血麻将
        Seventeen     = 1014, --十七步
        TaiWan        = 1010, --16张
        OneRoundFight = 1005, --一局战
        SelfBuild     = 1002, --自建赛
        DirectiveWar  = 1008, --指令战
        MemoryMahjong = 1023, --记忆麻将
    },

    LeisureModelType = { --个人资料类型
        CasualTotal = 0, -- 休闲场总段位
        Bleeding 	= 1, -- 怒涛战段位
        Seventeen 	= 2, -- 十七步段位
        Taiwan 		= 3, -- 16张段位
        OneGame 	= 4, -- 一局战段位
        Match 		= 5, -- 大会战段位
        Command 	= 6, -- 指令战段位
        MatchWin 	= 7, -- 大会战胜场
    },
    ---@class OneRoundFightRankType
    OneRoundFightRankType = {
        FangCoupon=1,--一番券
        OwlCoin=2,--貓頭鷹
    },

    PlayerCount = {
        Three = 3,
        Four = 4,
        Two = 2,
    },

    --段位类型
    --[[
        1：新星 2：辉月 3：炎阳 4：银河
    ]]
    StateType = {
        NewStar = 1,
        BrightMoon = 2,
        HotSun = 3,
        MilkyWay = 4,
    },
    RoundType = {
        East = 1, --东方战
        South = 2, --东南战
        One = 3, --一局
        Total = 4,
    },

    --比赛进入规则
    MatchEnterRulesType = {
        None = 1, --无限制
        Password = 2, --密码进入
        Review = 3, --审核进入
    },
    --匹配规则类型
    MatchRulesType = {
        Random = 1, --随机匹配
        Assign = 2, --指定匹配 
        Advance = 3,  --高级匹配
    },

    MatchTagType = {
        SelfBuild = 1, --自建赛
        My = 2, --我的
        Find = 3, --查找
        Recommend = 4, --推荐
    },

    MatchType = {
        None = 0, --  
        SelfBuild = 1, -- 是自建赛  
        Full = 2, --是人满即开赛
        GrandPrix = 3, --大奖赛
        FLHSRace = 4, --风林火山比赛
    },

    MatchStatus = {
        Prepare = 1, --未开始
        Playing = 2, --进行中
        End = 3, --已结束
    },

    MatchUserStatus = {
        Online = 1,
        Ready = 2,
        Playing = 3,
    },
    SelfBuildStatus = {
        Enter	    = 1,-- 进入自建赛
        Ready	    = 2,-- 准备
        Playing     = 3,-- 在玩
        NotEnter    = 4,-- 未进入自建赛
    },

    UserTokenType = {
        Unknown = 0,
        Guest = 1, -- Anonymous
        FaceBook = 2, --facebook
        Google = 3, -- Google
        Apple = 4, -- Apple
        Twitter = 5, -- Twitter
        Email = 6, --
        Line = 7,
        Steam = 8,
        Stove = 9,
        DMM   = 10,
        GuestGuid = 100, -- Anonymousguid
    },

    -- 物品的状态
    ItemStatus = {
        NotOnline   = 1,-- 没有在线
        NotUnlock   = 2,-- 没有解锁
        Own         = 3,-- 已经拥有
    },
    -- 物品的来源
    ItemSource = {
        System      = 1,-- 系统赠送
        Draw        = 2,-- 抽卡获得
        Activity    = 3,-- 活动获得
        Official    = 4,-- 官方赠送
        Exchange    = 5,-- 兑换获得
        Awaken      = 6,-- 完成觉醒
        Buy         = 7,--商城购买
    },
    SkinSource = {
        Awaken      = 1,  --完成觉醒，
        System      = 2,  --系统赠送，
        Draw        = 3,  --抽卡获得
        Buy         = 4,  --商城购买，
        Exchange    = 5,  --兑换获得，
        Activity    = 6,  --活动获得，
        Task        = 7,  --任务获得
        Office      = 8,  --官网获得
        SpecialPack = 9,  --特别礼包获得
        NewPoolGift = 10, --专项引荐
        -- Pass        = 11, --通行证
        ClothDraw   = 12, --抽皮肤
        --Pass        = 13, --通行证
        --Pass        = 14, --通行证
        Login       = 15, --登录赠送
        Pass        = 16, --通行证
        ShopGrocery  = 14, --商店杂货铺
    },
    RoleSource = {
        System      = 1, -- 系统赠送
        Draw        = 2,--抽卡获得
        Activity    = 3,-- 活动获得
        Official    = 4,--官方赠送
        Exchange    = 5,--兑换获得
        Buy         = 6, --商城购买
        LimitDraw   = 7,--限时招募
    },

    --养成状态
    CultivateStatus = {
        UnableCultivate = 1,-- 不可养成
        AbleCultivate = 2,-- 可以养成
        AbleAwaken = 3,-- 可以觉醒
        FinishedAwaken = 4, -- 完成觉醒/誓约养成状态
        FinishedOath = 5, -- 誓约养成上限状态
    },
    --背包显示类型
    BagShowType = {
        None    = 0, --无限制
        henHave = 1, --拥有才显示
        Never   = 2  --永远不显示
    },
    -- 背包物品类型
    ---@class ItemType
    ItemType ={
        Currency    = 10,--货币
        Gift        = 11,--礼物
        Awaken      = 12, --觉醒
        RiichiStick  = 13,--立直棒
        CardBack        = 14,--牌背
        Tablecloth      = 15,--桌布
        SpecialEffect   = 16,--特效
        LiZhiEffect     = 17,--立直特效
        HallBGM         = 18, --大厅BGM
        RankBGM         = 19,--段位战BGM
        LZBGM           = 20,--段位战BGM
        ChangeName      = 21,--改名卡
        MatchBGM        = 22,--大会战BGM
        SceneEffect     = 24,--場景特效
        HallBg          = 25, --大廳背景
        CardFace        = 26,--牌面（add in 万圣节）
        ClickEff        = 27, --点击特效
        AvatarFrame     = 30, --頭像框
        GiftBag         = 31, --禮包
        OptionalGift    = 32, --自選禮包
        ProbGiftBag     = 34, --概率礼包
        SpecialBag      = 35, --特别礼包（礼包-缘结之狐，礼包-纯白恋歌）
        TableEdge       = 36, --牌桌边框
        PersonalHead    = 37, --个人头像
        Gallery         = 38, --画廊背景
        TableHand       = 39, --牌桌手
        TableButtonStyle       = 40, --牌桌按钮样式
        ExchangeGift    = 41, --储值祈愿活动自选礼包
        Emoji           = 42, --Emoji
        MingpaiEff      = 28, --鸣牌特效
    },
    OfficialSign = {
        Pre		= 1,--预报名,下一轮准备中
        NotDeal = 2,-- 报名未处理
        Deal	= 3,	-- 报名已处理
        InDeal  = 4, -- 报名处理中-在匹配中
        Eliminated  = 5, -- 被淘汰
        Win  = 666, -- 晋级
    },
    TitleState = {
        Acquired = 1,--已经获取
        using = 2,--正在使用
        lock = 3,--正在上锁
    },
    VirtualItemID = {
        Ticket          = 10001, --一番券
        Coin            = 10002, --猫头鹰币
        SkinGold        = 10003, --角色皮肤回收币
        GiftGold        = 10004, --礼物粉碎回收币
        ItemGold        = 10005, --道具回收币
        TournamentScore = 10025, --大会战积分
        OutfitTokens    = 10026, --服饰券
        NewerPoolCoupon = 10035, --新手池券
        GoldenTicket    = 10037, --黄金券
    },
    ItemID = {
        FangCoupon              = 10001, --番券
        OwlCoin                 = 10002, -- 猫头鹰币ID
        RecycleRole             = 10003, --角色皮肤回收币
        RecycleGift             = 10004, --礼物粉碎回收币
        RecycleProp             = 10005, --道具回收币
        DrawExchange            = 10006, --抽卡兑换币
        DrawCoupon              = 10007, --抽卡券
        XueHua                  = 10008, -- 雪花
        YingHua                 = 10009, --樱花
        --RenameCard            = 21001, --改名卡
        ChangeNameCard          = 21001, --改名卡
        Stamp                   = 10011, --印章
        TournamentScore         = 10025, --大会战积分
        OutfitTokens            = 10026, --服饰券
        GoldenTicket            = 10037, --黄金券
        DailyGift               = 34017, --每日礼包，现改为盲盒
        ChristmasLife           = 10027, --圣诞活动体力
        FukaseCoin              = 10028, --深濑币
        AnniversaryOptionalGift = 32002, --周年庆自选礼包
        GiftOptionalGift        = 32003, --养成自选礼包（能开出特殊礼物）
        AwkenOptionalGift       = 32001, --觉醒自选礼包
        SkinGiftBagCoupon       = 10039, --造型礼包8折折扣券
        FLHSHelp                = 10502, -- 应援币
        LoveValue               = 10052, -- MO联动-LLP
        MatrialValue            = 10053, -- MO联动-工艺材料
        AfterSchoolCoin         = 10057, -- 放课后活动硬币
        HeiBaiXiongCoin         = 10059, --黑白熊金币
        AnnualSummerCoin        = 10072, --夏日活动货币
        AiLogCoin               = 10501, --AI分析币
        MelodyNote              = 10051, --节奏音符，二周年活动-音律华章货币
        TransCard               = 10503, --意识图谱 = 同步点数
        AIChallengeExchangeCoin = 10078, --AI突围挑战塞兑换代币
        DreamFoxFire            = 10079, --梦狐灵火
        DossierStoryCoin        = 10080, --档案室  剧情解锁代币
        AKStakes                = 10082, -- AK联动 赌资
        AKFragment              = 10083, -- AK联动 记忆碎片
        SpringSport             = 10086, --春季运动会
        OVCoin                  = 10087, -- OV联动代币
        WorkPlace               = 10088, -- 职场蜜录代币
        YouYouCoin              = 10089, -- U币
        SkinGiftBagCoupon2      = 10506, -- 造型礼包8折折扣券
        Anni35rdAct             = 10090, --3.5周年货币
        FantasyNigntCoin        = 10092, --奇想夜谈货币
        GHLycorisCoin           = 10093, --GH货币
        BartendCoin             = 10094, --兔女郎活动货币
        RhymesCoin              = 10095, --诡异童谣活动货币
        MahjongStudyCoin        = 10096, --智雀学院货币
        DALLycorisCoin          = 10098, --DAL货币
        Anniversary4Coin        = 10097, --四周年货币
        RoleGiveAwayGM            = 10099, --角色赠送共鸣
        RoleGiveAwayJJ            = 10100,--角色赠送结晶
        SpSkinUpgrade           = 10509, --SP皮肤升级券
        PrisonCoin              = 10102, --监狱月货币
        ShiningLadderS5Coin     = 10103, --S5闪耀天梯 货币
        WenDaoCoin              = 10104, --问道活动货币
        TianShenCoin            = 10105, -- 天神兑换道具
        FarewelGardenCoin        = 10106, --悼别花庭货币5
        MemoryMahjongCoin        = 10107, --记忆麻将货币
        LoveCareCoin            = 10108, --护士月活动货币
        KDActCoin              = 10109,--Kd活动代币
        KJActCoin               = 10110,--KJ货币
        ClubCoin               = 10511,--社团货币
        ClubCreate             = 10514,--社团创建卡
    },
    UnknowID = {
        SkinID = -1,
        RoleID = -1,
    },
    --音效的名称
    SoundName = {
        --BGLogin                  = "bg_login",
        BGVielle                   = "bgm_login_vielle",
        BGLobby                    = "bgm_hall_default_renew",
        BGGame                     = "bgm_rank_default_renew",
        BGGameLiZhi                = "bgm_lizhi_default",
        BGMatch                    = "bg_match_win",
        BGHallSummer               = "bgm_hall_summerStreet",
        NewThemeSong               = "bgm_login_default",
        BGMTwoYear                 = "bgm_login_bang",
        MOBGM                      = "bgm_mo_With_memories_LP",
        BGMDR                      = "HS_BGM_000_DANGANRONPA",
        VoiceLobbyStart            = "voice_lobby_gamestart",
        GameZiMoHe                 = "game_zimo_he",                   --自摸 和
        GameStartDice              = "game_dice",                      --游戏开始打骰子
        --GameShowDora             = "game_show_dora",                 --展示宝牌
        GameStartFlipCard          = "hands_flip",                     --开局发牌后翻牌效果
        GameClickCard              = "se_click_pai",                      --游戏中点击牌
        GameOutCard                = "discard_tile",                   --出牌
        GameChiPengGang            = "oper_chi_peng_gang",             --游戏中触发吃、碰、杠操特效时播放(手将牌移过去时)
        GameResultSingle           = "game_result_single",
        GameResultSingleSpecialFan = "game_result_single_special_fan", --单局界面 顶部出现特殊番型
        GameResultFinal            = "game_result_final",
        GameResultScore            = "game_result_score",
        GameResultScoreBao         = "game_result_score_bao",          --支付点棒包字音效
        HuEffLightning             = "se_he_16001",               --胡牌时播放闪电特效
        GameOperCountDown          = "countdown5",                     --操作倒计时
        GamePushHands              = "game_push_hands",                --摊开麻将子
        GamePushNoHands            = "game_push_tiles",                --摊开麻将子（无手）
        HuZiMo                     = "hu_zimo",
        CardMoPai                  = "card_mopai",
        RotateBaoPai               = "game_rotate_baopai",
        MoPoolBgm                  = "bgm_mo_With_memories_LP",
        DRBgm                      = "bgm_dwlp_DR",
        DylinkageBgm               = "HS_BGM_000_DANGANRONPA", --"dylinkageBgm",
        BtnClick = "btn_click", --UI点击

        Tips         = "tips",         --toast tips
        TabSwitch    = "tab_switch",
        YiManKeNeng  = "yimankeneng",
        YiManQueDing = "yimanqueding",
        LiuJu        = "liuju",

        MatchSuccess   = "match_success",   --匹配成功
        SkillEff       = "se_skin_skill_default",       --必杀技
        MatchPromotion = "match_promotion", --比赛晋级

        DrawDropDown             = "draw_drop_down",             --抽卡
        DrawOne                  = "draw_one",
        DrawTen                  = "draw_ten",
        DrawGetRole              = "draw_get_role",
        TournamentResultChampion = "tournament_result_champion",
        ActionTips               = "action_tips",
        Hu_EffectCat             = "se_he_16005",
        Hu_EffectHole            = "se_he_16007",
        Hu_EffectDragon          = "se_he_16008",
        Hu_EffectTurrent         = "se_he_16006",
        Hu_EffectStar            = "se_he_16009",
        Hu_EFfectMelody          = "se_he_16010",
        Hu_EffectHalloween       = "se_he_16011",
        Hu_EffectWind            = "se_he_16002",
        Hu_EffectSword           = "se_he_16003",
        Hu_EffectStage           = "se_he_16004",
        Hu_EffectCube            = "se_he_16012",
        Hu_EffectCm              = "se_he_16013",
        Hu_EffectLovely          = "se_he_16014",
        Reward                   = "reward",
        FeelBubble               = "feelbubble",
        RankShow                 = "rankshow",
        NumRoll                  = "numroll",
        StageUp                  = "stageup",
        StageDown                = "stagedown",
        Hu_Dragon                = "se_he_16015",
        AchPop                   = "ach_pop_up",
        JinJiChengGong           = "jinjichenggong",

        YiMan_Shot       = "yiman_shot",
        Yiman_Transition = "yiman_transition",
        BgmSummer2024    = "bgm_hall_summer",

        DropMjGame_BGM      = "bgm_hall_summer",
        DropMjGame_Game_BGM = "bgm_rank_summer",
        DropMjGame_Shoot    = "drop_mj_game_shoot",
        DropMjGame_Drop     = "drop_mj_game_drop",
        DropMjGame_BeiPai   = "drop_mj_game_beipai",
        DropMjGame_Tips     = "se_summer_fiesta_tips",
        DropMjGame_Water    = "se_summer_fiesta_water",
        DropMjGame_Error    = "se_summer_fiesta_error",
        DropMjGame_Combine  = "se_summer_fiesta_get",
        SGBGM               = "BGM_SG_GateOfSteiner",
        SGPoolBGM           = "BGM_SG_POOL_GateOfSteiner",
        DaHuoJiOpen           = "se_item_13049",
        ShousiSound           = "se_item_13054",

        CyberpunkBgm        = "bgm_hall_enc0de",

        PacManGame_Bgm          = "bgm_event_pixel",
        PacManGame_AddCruel     = "pac_man_add_cruel",
        PacManGame_CreateAward  = "pac_man_create_award",
        PacManGame_EnemyDeath   = "pac_man_enemy_death",
        PacManGame_PlayerCruel  = "pac_man_player_cruel",
        PacManGame_PlayerDeath  = "pac_man_player_death",
        PacManGame_LoseCruel    = "pac_man_player_lose_cruel",
        PacManGame_SwitchMap    = "pac_man_switch_map",

        BgmHall3anniv        = "bgm_hall_3anniv2",

        BgmHallAK               = "bgm_hall_showa",

        AK2P_GuessResult = "ak2p_guess_result",
        AK2P_GuessSuccess = "ak2p_guess_success",
        AK2P_StageChange = "ak2p_stage_change",
        AK2P_Right = "ak2p_right",
        AK2P_Wrong = "ak2p_wrong",
        AK2P_Time0 = "ak2p_time0",
        AK2P_Time60 = "ak2p_time60",

        BgmHallOV = "bgm_hall_ov",
        BgmRankOV = "bgm_rank_ov",
        BgmLiZhiOV = "bgm_lizhi_ov",
        OV_Attack = "se_ov_atk",

        OV_AddScore = "ai_start_show_1",
        OV_Death = "se_ov_hit",
        OV_Jump = "se_ov_fly",
        OV_Sprint = "se_ov_rush",
        OV_Start = "se_ov_start",
    },

    -- --立直的BGM(去掉這個坑)!!
    -- LiziBgmNameList = {
    --     "bg_lizhi",
    --     "bg_lz_chan",
    --     "bg_lz_win",
    -- },

    -- --商城一级标签
    -- storeFirst = {
    --     recharge = 1,--充值
    --     exchange = 2,--兑换
    --     giftBag = 3,-- 礼包
    --     sundry = 4,-- 杂货
    --     wefare = 5, --福利(前端用)
    --     draw = 5, --抽卡
    --     skin = 6, --皮肤
    --     stamp = 7,--印章
    --     scoreGift = 8, --大会战积分商店(礼物)
    --     scoreEquip = 9, --大会战积分商店(装扮)

    -- },
    --商城二级标签
    -- storeSecond = {
    --     fangCoupon = 1,-- 一番券
    --     prop = 2,-- 道具
    --     owlCoin = 3,-- 猫头鹰币
    --     gift = 4,-- 礼物
    --     awaken = 5,-- 觉醒
    --     role = 6,--角色
    --     skin = 7, --皮肤
    --     equip = 8, --装扮
    --     giftBag = 9,--礼包
    --     weekGift = 10, --周礼包
    --     monthGift = 11,--月礼包
    --     activityGift = 12, --活动礼包
    --     giftNormal = 13, --普通
    --     giftSenior = 14, --高级
    --     giftPrecious = 15, --珍贵
    --     giftRare = 16, --稀有
    --     equipNormal = 17, --普通
    --     clothCoin = 18, --服饰券
    -- },

    -- 商城一级标签
    storeFirst = {
        fangCouponRecharge    = 1,  --一番券充值
        costumeCouponRecharge = 2,  --服饰券充值
        giftBag               = 3,  --礼包
        owlCoin               = 4,  --猫头鹰币
        draw                  = 5,  --招募商店e
        skin                  = 6,  --造型-当期限定(原皮肤)
        fangCouponExchange    = 7,  --一番券兑换
        owlCoinExchange       = 8,  --猫头鹰币兑换
        stampExchange         = 9,  --印章兑换
        pointsShopExchange    = 10, --积分兑换
        sundryExchange        = 11, --杂货
        lobbyBackGround       = 12, --大厅背景
        skinFeatured          = 13, --造型-时尚精选
        bgmExchange           = 14, --BGM
        galleryBackGround     = 15, --画廊
        clickEff              = 16, --点击特效
        mingPaiEff            = 17, --鸣牌特效
        shiningLadder         = 35, --造型-闪耀天梯(这个页签文本可能会变)
        mahjongStudyExchange  = 36, --智雀学院商店兑换
        passRewardSkin        = 37, --通行证皮肤购买
        ExchangeGift          = 38, --储值心愿礼包

        --客户端使用
        recommend             = 100, --特别推荐
        exchangeShop          = 200, --兑换商城
        welfare               = 300, --福利
        modelingShop          = 400, --造型
        BGAndBgm              = 500, --场景和BGM
        tianShenShop          = 600, --天神秘藏
    },

    --商城二级标签
    storeSecond = {
        giftBag = 1,--礼物，
        equip = 2,--装扮
        role = 3,--角色
        skin = 4, --皮肤
        title = 5,--称号
        allSkin = 6 --所有皮肤
    },

    --皮肤主题
    skinTheme = {
        WhiteSweet=1,--純白誓約
        HotSpring=2,--悠閒假日
        BlueMind=3,--一色海岸
        Halloween=4,--與兔共舞
        SnowWish=5,--賽道天使
        MoonVisit=6,--永夜幻境
        GrandCeremony=7,--冰晶童話
        NewYear=8,--臨新歲
        KillerPrincess=9,--Killer Princess
        OneSkin=10,--一周年皮肤复刻
        MOSkin=11,--理想中的自己（MO）
        LRSKin=12,--莉可莉丝之夏（LR）
        YingJiDefeng=13,--樱季的风
        QianZhaishiyu=14,--浅濯私浴
        Fuluoyehui=15,--浮罗夜绘（通行证系列）
        ShanYaoTianTi=16,--闪耀天梯
        ShiJieKuangXiangQu=17,--终末世界狂想曲
        DRSkin=18,--南国之夏（DR）
        JiaoZhiDeJiXia=19,--交织的季夏
        WeiLanTianJiXian=20,--蔚蓝天际线（SG）
        DianWanJiaNianHua=21,--电玩嘉年华
        FanHuaChunRiJi=22,--繁花春日祭(三周年)
        ZhiChangXieXou = 25,--职场协奏曲
        AThousandMeet=28,--(一千零一次相遇)
        FourthYearSkin=31,--(四周年)
    },

    --产品标签
    productLabel = {
        empty       = 0, -- 无
        firstDouble = 1, -- 首充双倍
        hot         = 2, -- 热销
        timeLimit   = 3, --時間限制
        activity    = 4, --活动
        weekly      = 5, --周限
        sellpack    = 6, --礼包在售中
    },
    VerifyCode = {
        Register = 0,
        ResetPassword = 1,
        BindEmail = 2
    },
    -- UserTokenType = {
    --     Unknown = 0,  -- unknown
    --     Anonymous = 1,-- guest
    --     FB = 2, -- facebook
    --     Google = 3, -- google
    --     Apple = 4, -- apple id
    --     Twitter = 5, -- twitter
    --     Email = 6, -- email
    -- },

    MailStatus =  {
        Unknown = 0,--unknown
        Unread = 1,--未读
        Read = 2,-- 已读
        Received = 3,-- 已领取
        Deleted = 4,-- 已删除
    },

    NoticeType  = {
        Common = 0,-- 普通公告
        StopServing = 1, -- 停服公告
        System = 2,--系统公告
        Activity = 3, --活动公告
    },
    MailType = {
        Common = 0,-- 普通邮件
        Collection = 1,--珍藏邮件
    },

    NoticeStatus = {
        Unkonwn = 0,
        NoPublished = 1,-- 不发布
        ToPublished = 2,-- 待发布
        Published = 3,-- 已发布
        Expired = 4,-- 已过期
        Delete = 5,-- 已删除
    },

    DrawType = {
        oneDraw = 1, --单抽
        tenDraw = 2, --10连
    },

    DrawItemType = {
    	role = 1,-- 角色
    	prop = 2,-- 道具
    	equip = 3,-- 装扮
    },
    ChatType = {
        Img = 1,
        Txt = 2,
        CustomerEmoji = 3,
    },
    ---@class TaskStatus
    TaskStatus =
    {
        Lock = 0, --锁定
        Todo = 1,--未完成
        Finish = 2,-- 已完成，未领取
        Received = 3,--已领取
        Doing = 4,--进行中
    },
    RoleTaskStatus = {
        None = 0, --不存在
        Lock = 1, --锁定
        Todo = 2, --未完成
        Finish = 3, --已完成
        Received = 4, --已领取
    },
    ActivityStatus =
    {
        NotStart = 0,--未开启
        Starting = 1,--进行中
        End = 2,-- 结束
        Drop = 3,--下架
    },
    AwardType =
    {
        Daily = 0,--每日奖励
        Persistent = 1,--持续奖励
        Accumulate = 2,--累计奖励
        All = 3, --所有奖励
    },
    ActivityType =
    {
        Sing                             = 0,     -- 签到
        Game                             = 1,     --玩牌
        SummerLive                       = 3,     --夏日Live
        ClubGuess                        = 4,     --竞猜
        ClubGuess_1                      = 4001,  --竞猜1
        ClubGuess_2                      = 4002,  --竞猜2
        Obon                             = 5,     -- 盂兰盆节
        Steam                            = 6,     -- steam发布活动
        Challenge                        = 7,     --擂台
        NewerSevenDays                   = 8,     --新手7日
        DrawPool                         = 9,     --限时抽卡
        Sale                             = 10,    --返场
        JoinCommunity                    = 11,    --社群
        Halloween                        = 12,    --万圣节
        Outfit                           = 13,    --服饰券
        Xmas                             = 14,    --圣夜特别行动 activityId: 25001
        Vip                              = 15,    --月卡
        XmasSkin                         = 16,    --圣诞皮肤
        XmasPacket                       = 17,    --圣诞礼包
        FirstRechargeDouble              = 18,    --首充双倍
        NewerChallenge                   = 19,    -- 新手挑战队长试炼
        NewYear                          = 30,    -- 元旦签到活动
        NewYearSkin                      = 31,    --
        Anniversary                      = 32,    -- 周年庆
        AnniversarySign                  = 33,    --周年签到
        AnnualReport                     = 34,    --年终数据报告 activityId:34002
        AnniversaryGift                  = 35,    --周年庆礼包
        AnniversaryLucky                 = 36,    --周年庆福袋
        AnniversaryCardPool              = 37,    --周年庆限定卡池
        AnniversaryAllRoleSkins          = 38,    --全角色皮肤复刻
        AnniversaryNewSkin               = 39,    --周年庆皮肤活动
        NatsuumiMarinCardPool            = 41,    --10009限定卡池
        KukiCardPool                     = 42,    --10004限定卡池
        WhiteLover                       = 43,    --白色情人节
        WhiteLoverGift                   = 45,    -- 情人节礼包
        StageSurvey                      = 46,    -- 问卷--段位限制霞月
        GiftBagFox                       = 47,    --结缘之狐
        GifBagLovely                     = 48,    --纯白恋歌
        WhiteLoverSaleSkin               = 49,    --情人节皮肤售卖
        AliceCardPool                    = 50,    --爱丽丝up池
        ShirahaCardPool                  = 51,    --飞鸟up池
        HujiCardPool                     = 52,    --不二up池
        BindMail                         = 53,    --绑定邮箱活动
        SaekoCardPool                    = 54,    --五十岚纱子卡池act
        CherryFestival                   = 55,    --樱花祭
        CherrySkin                       = 56,    --樱花皮肤
        PackCherryTime                   = 57,    --特别礼包 时光
        PackCherryNight                  = 58,    --特别礼包 夜
        AmamiAndKukiPool                 = 59,    --卡池活动
        CherrySkinCopy                   = 60,    --温泉之旅皮肤复刻
        TohoPool                         = 61,    --东方凪up池
        SummerLive2023                   = 62,    --2023夏日活动
        ChasingWavesAndSeasidePractice   = 142,    --逐浪and海边修行
        SpecialLive                      = 143,    --特别直播and盛夏海风
        SummerFuke                       = 231,    --原道雪-海边修行造型礼包
        SummerLiveDrawCardBag            = 65,    --夏日礼包
        MichiyukiAndIkukoPool            = 66,    --原道雪&音无郁子卡池
        YurikaAndAthenaPool              = 67,    --赤羽雅典娜&五月女百合香卡池Banner
        SummerSkinYesterDay              = 68,    --蔚蓝色回忆系列复刻
        NewbePool                        = 69,    --新手卡池
        SummerNewSkin                    = 70,    --夏日新皮肤
        GrandPrixTournament              = 71,    --大奖赛活动引导
        NaoYaPool                        = 72,    --五月女直哉卡池活动
        Survey                           = 200,   -- 问卷
        NewbieSurvey                     = 334,   -- 新手常驻问卷
        CruiseShip                       = 74,    --1.5周年活動
        BunnyGirlSkin                    = 75,    --兔女郎皮肤售卖
        DrinkAndBullet                   = 76,    --配套礼包
        AnniversaryCopy                  = 77,    --周年皮肤复刻
        OneRoundFight                    = 78,    --一局战活动
        DrawCardPack                     = 80,    -- 抽卡卷礼包
        NatsuumiAndSaotomePool           = 81,    --五月女and 夏海卡池
        MahjongStrongest                 = 83,    --最强战活动
        OneRoundPackets                  = 84,    --一局战礼包
        ComeBack                         = 85,    --回归
      
        ShirahaCardNewPool               = 88,    --飞鸟新卡池
        JanMaruPool                      = 89,    --雀丸新卡池
        StarActivity                     = 253,    --风林火山
        FuriousSprint                    = 90,    --极速狂飙
        KokuraPool                       = 91,    --小仓奏卡池
         -- SaleFS                       = 92,    --赛车女郎造型
        SaekoAndRenshinPool              = 97,    --酒鬼+东方 卡池 -九鬼&五十岚限时up卡池
        HeartJump                        = 93,    --小仓奏造型礼包
        HeartHot                         = 94,    --九鬼造型礼包
        SprintFlowers                    = 95,    --五十岚造型礼包
        aleFSDrawGift                    = 96,    --抽卡券礼包
        --Role1000410005Up                 = 97,    --九鬼&五十岚限时up卡池
        LycoriQianShu                    = 98,    --千束专属礼包
        LycoriLongNai                    = 99,    --泷奈专属礼包
        LycoriRuiXi                      = 100,   --瑞希专属礼包
        LycoriHuTao                      = 101,   --胡桃专属礼包
        LycoriCardPool                   = 102,   --联动卡池4个角色
        MichiyukiShiotsukiPool           = 103,   --联动古风卡池
        LycoriPreview                    = 104,   --莉可丽丝联动活动预览
        ThoughtsBgmSale                  = 105,   --BGM礼包售卖
        LycorisDrawCardBag               = 106,   --联动抽卡礼包banner--
        LycorisSkinSale                  = 107,   --联动皮肤售卖--
        AliceAndMeniaUp                  = 108,   --深濑爱丽丝&梅妮亚卡池up卡池
        Halloween2023                    = 109,   --万圣节活动2023
        InviteUser                       = 110,   --邀请活动 110001
        CopyNaoYaPool                    = 111,   --五月女zhizai 卡池复刻
        MagicRealm                       = 112,   --魔女的美梦（2023圣诞节活动）
        YurikaNewPool                    = 113,   --赤羽雅典娜卡池
        HujiNewPool                      = 114,   --不二一気卡池
        YangCaiPool                      = 115,   --犬饲阳菜卡池
        TachPool                         = 116,   --立花薰卡池
        ActPackBaiHe                     = 117,   --白河莹专属造型礼包 117001
        PackMagicGril                    = 118,   --犬饲阳菜造型礼包
        PackSoldier                      = 119,   --立花薰造型礼包
        PackChristmasEve                 = 120,   --圣夜视听礼包
        BagChristmasDraw                 = 121,   --圣诞抽卡礼包
        NewSkinChristmas                 = 122,   --大饲阳菜&立花薰圣诞皮肤上架
        CopyChristmasSkin                = 123,   --2022圣诞节爱丽丝梅尼亚皮肤返场
        EnomiyaMioPool                   = 124,   --新角色卡池
        AuRoRaPool                       = 125,   --AURARO 卡池
        Yuzhu                            = 126,   --钰烛 卡池
        TransPool1                       = 127,   --轮替卡池1
        TransPool2                       = 128,   --轮替卡池2
        TransPool3                       = 129,   --轮替卡池3
        TransPool4                       = 130,   --轮替卡池4
        TransPool5                       = 131,   --轮替卡池5
        ActPackLinQi                     = 132,   --陵祈专属造型礼包 132001
        ActPackKeLuoAi                   = 133,   --嘉神川克洛艾专属造型礼包 133001
        ActPackNuoAiEr                   = 134,   --嘉神川克洛艾专属造型礼包 133001
        MoShopSkin                       = 135,   --MO联动皮肤banner
        MoCardPool                       = 136,   --mo联动卡池banner
        ActRuyueLiShaPool                = 144,   --如月璃纱周年限定卡池banner
        ActXczAndYwPool                  = 145,   --小仓奏&音无郁子双up卡池banner
        ActArxAndYdxPool                 = 146,   --艾尔茜&原道雪双up卡池banner
        ActBpAndFnPool                   = 147,   --不破真昼&白羽飞鸟双up卡池banner
        SaleHWFestive                    = 150,   --正月巡礼
        Festivecountdown                 = 151,   --临新岁
        SaleWeddingDress                 = 152,   --誓约花嫁
        SZPool                           = 159,   --双子卡池
        KillerPrincess                   = 160,   --周年 killerPrincess
        YearRoundOutfits                 = 161,   --周年全皮肤复刻
        FirstChargeReset                 = 162,   --首充重置
        SaleHWDreamLand                  = 201,   --不破真昼专属造型礼包
        SaleHWPurity                     = 202,   --小仓奏专属造型礼包
        SaleHWCharm                      = 203,   --三宅环奈专属造型礼包
        SaleSkinHWCopy                   = 204,   --夏海真凛&百合香万圣节造型复刻
        FuwaMahiru                       = 205,   --不破真昼卡池
        NatsuumiAndSaotome2              = 206,   --夏海+五月女复刻卡池
        SaleSkinHWNew                    = 207,   --2023万圣节皮肤
        --ShiningLadder                    = 243,   --闪耀天梯
        ShiningLadder                    = 456,   --闪耀天梯(S1:208、S2:243、S3:293,S4:379)
        ResplendentLadder                = 504, --璀璨天梯
        SaleHWCrystalClear               = 209,   --澄澈之境
        SaleHWBliss                      = 210,   --花火映流年
        CampMelee                        = 211,   --战斗大乱斗
        Anniversary2Melody               = 212,   --二周年-音律华章活动
        RainMem                          = 213,   --MO联动-雨之回忆
        Anniversary2Gift                 = 214,   --二周年礼包
        OldTimes                         = 215,   --旧时代金属
        YearRoundBuPo                    = 216,   --绮恋之歌
        YearRoundAlice                   = 217,   --完美节拍
        YearRoundXiaoCangZou             = 218,   --绝妙舞台计划
        AILogShare                       = 219,   --AI牌谱分享活动
        MoSign                           = 220,   --联动签到
        AfterSchool                      = 221,   --放课后活动
        WarmthSpring                     = 222,   --春日梅花活动
        MoegiharaAndKazama               = 223,   --萌木风间卡池
        WuYueNew                         = 224,   --五月女新卡池
        MengMuGift                       = 225,   --萌木原葵造型礼包
        FengjianGift                     = 226,   --风间造型礼包
        SpringBgmGift                    = 228,   --欢春BGM+场景礼包
        WuYueGift                        = 227,   --五月女百合香造型礼包
        ZhaoMuFuke                       = 229,   --招募券复刻礼包
        -- PassReward                       = 230,   --通行证
        -- PassReward                       = 389,   --通行证S3
        -- PassReward                       = 447,   --通行证S3
        PassReward                       = 514,   --通行证
        SeasidePractice                  = 231,   --原道雪海边休息礼包
        HedgeSecret                       = 232,   --秘密旅行
        ClothDraw                        = 234,   --服饰券抽奖活动
        DongFangAndYangCai               = 238,   --东方凪&犬饲阳菜卡池
        XiaHaiAndXiaoCangZou             = 239,   --夏海真凜&小仓奏卡池
        YuanDaoXue                       = 240,   --元道雪卡池
        DRCampusDiagnosis                 = 241,   --超高中级
        FantasyAdv2                       = 244,   --西方幻想活动
        AlxGift                           = 137,   --礼包-艾尔茜-救赎象征banner
        ByfnGift                          = 138,   --礼包-白羽飞鸟-名为生命之物banner
        AlxPool                           = 139,   --艾尔茜卡池banner
        ByfnPool                          = 140,   --白羽飞鸟&天海汐月卡池banner
        ThxyGift                          = 141,   --白羽飞鸟&礼包-天海汐月-亡者的礼仪banner
        DrSign                            = 242,   --DR签到
        DrSignEnd                         = 163,   --DR签到结束
        AnnualSummer                      = 248,   --2.5周年活动
        SgSign                            = 249,   --sg签到
        SgActivity                        = 250,   --sg活动
        FuriousSprintReprint              = 252,   --赛车季复刻
        SgSignEnd                         = 164,   --sg签到结束

        YaZiGift                          = 259,   --芽子礼包
        LakeBgm                           = 260,   --夏日湖畔BGM礼包
        ZhaoMuFuke2                       = 261,   --招募券复刻礼包
        SGLabMem                          = 262,   --LabMen测试
        KoKuraWed                        = 235,   --小仓奏婚礼礼包
        SpaToho                          = 237,   --东方温泉礼包
        YangCaiGift                      = 236,   --阳菜礼包
        XczYdxPool                       = 266,   --小仓奏原道雪卡池

        DrFemale                          = 170,   --DR女池
        DrMale                            = 171,   --DR男池
        DrGiftWuQie                       = 172,   --雾切响子-宁静的浅滩礼包
        DrGiftSailei                      = 173,   --瑟蕾丝-沙之城的女王礼包
        DrGiftJiangDao                    = 174,   --江之岛盾子-派对时光礼包
        DrGiftMiaoMu                      = 175,   --苗木诚-海底世界礼包
        SpecialPackSummer                 = 176,   --盛夏礼包
        XczAndWynPool                     = 177,   --小仓奏和五月女卡池
        TransformerAct                    = 263,   --意识图谱活动
        SgFemale                          = 186,   --Sg女池
        SgMale                            = 187,   --Sg男池
        BigGift                           = 148,   --大额礼包-特别限定礼包 · 招募造型养成三合一banner
        ActAwStamp                        = 264,   --异世界集章卡
        LqHyzPool                         = 255,  --冷泉绘芽子卡池
        ActSg                          = 250, --屏蔽
        RuYueLishaSea                  = 178,   --礼包-如月璃纱-在日落海边
        ArxSea                         = 179,   --礼包-艾尔茜-边缘境界之海
        XczSea                         = 180,   --礼包-小仓奏-砂糖味阳光
        BuPoSea                        = 181,   --礼包-不破真昼-碧波浮梦

        SgXZGift                       = 182, --礼包-冈部伦太郎-砂与浪的操控者
        SgHLXGift                      = 183, --礼包-牧濑红莉栖-海边的顷刻宁静
        SgZYLGift                      = 184, --礼包-椎名真由理-璀璨夏日的嬉戏
        SgLYGift                       = 185, --礼包-阿万音铃羽-夏日战士，出击！

        SaiBoBgm                         = 269, --赛博BGM礼包
        SenLiuGeGift                     = 270, --森流歌礼包
        LengQuanGift                     = 271, --冷泉绘芽子礼包
        YinWuGift                        = 272, --音无郁子礼包

        SenLiuGePool                     = 273, --卡池-森流歌卡池
        YinWuAndLengQuanPool             = 274, --卡池-音无郁子&冷泉绘芽子卡池
        XmasBattle                       = 277, -- 圣诞大乱斗活动

        NewYearBattle                    = 280, --年货大作战
        SnakeMeiny                       = 281, --蛇影梅尼亚

        RuYueXiaYingGift                 = 153, --礼包-如月璃纱-霞樱春雨后
        ShuangZiYePangGift               = 154, --礼包-双子-夜伴河灯上
        AiErQian                         = 155, --礼包-艾尔茜--幕间私语时
        MengMuXiuJingHuaGift             = 156, --礼包-萌木原葵-阳春绣繁华
        HuWuYuBgmGift                    = 157,--「狐物语」视听专辑礼包
        LotusGift                        = 158, --荷花礼包
        SpecialPackBanner1               = 50001, --整合特殊礼包
        SpecialPackBanner2               = 50002, --整合特殊礼包
        SpecialPackBanner3               = 50003, --整合特殊礼包
        SpecialPackBanner4               = 50004, --整合特殊礼包
        SpecialPackBanner5               = 50005, --整合特殊礼包

        BpAndAxPool     = 149, --不破真昼&艾尔茜卡池
        Cyberpunk       = 267, --赛博月活动
        NormalSign      = 268, --常规签到
        YdxClothDraw    = 275, --原道雪
        AIChallenge     = 276, --AI突围挑战赛
        DreamFox        = 282, --周年梦狐
        AK              = 283, --AK联动
        AKSign          = 285, --DR签到
        AKSignEnd       = 192, --DR签到结束
        AKBattle        = 284, --AK东西大战
        ChiMuGift       = 289, --礼包-逆鳞绝境专属造型礼包
        JiuSiGift       = 290, --礼包-血月鹫影专属造型礼包
        TianGuiGift     = 291, --礼包-荒墟浪子专属造型礼包
        YuanTianGift    = 292, --礼包-鸿门一宴专属造型礼包
        AK2PGame        = 288, -- AK二麻入口
        AKFemalePool    = 286, --AK女卡池
        AKMalePool      = 287, --AK男卡池
        AKScence        = 297, --AK场景礼包
        AuroSp          = 300, --吸血鬼SP
        BuPoSpGift      = 295, -- 向那青空许誓（不破真昼）
        ActivityLantern = 299, -- 四季灯会
        VamAvatar       = 298, --吸血鬼头像框活动
        SpringSport     = 301, -- 春季运动会
        AlsSpGift       = 302, -- 深濑爱丽丝SP礼包
        YinGift         = 303, -- 赛前的目光(银)
        FeiYueGift      = 304, -- 盛绽娇娥(翡月)
        MmuByfnPool     = 305, -- 萌木原葵、白羽飞鸟卡池
        FeiyueyinPool   = 306, -- 翡月、银卡池
        AlsAndWynPool   = 307, -- 深濑爱丽丝、五月女百合香卡池
        MahjongStudy    = 308,
        OV              = 309, -- OV联动
        OVH5            = 310, -- OV联动H5
        XczDraw         = 311, --小倉奏奇珍潮流赏
        WorkPlace       = 312, --职场蜜录
        FLLPool         = 321, -- 洛蕾莱卡池
        SldAndFjPool    = 325, --森流歌&风间雫卡池
        OLLuoleilai     = 322, -- OL洛蕾莱
        OLSenliuge      = 323, -- OL森流
        OLFengjian      = 324, -- OL风间
        OvYaber         = 314, -- 礼包-海沫幽欲（雅儿贝德）
        OvNablaer       = 316, -- 礼包-碧砂涤尘（娜贝拉尔）
        OvXatier        = 315, -- 礼包-粉潮星叙（夏提雅）
        OvAnzi          = 317, -- 礼包-赤红谒见（安兹）
        OvBgm           = 318, -- 礼包-ovBGM
        OvSign          = 327, --OV签到
        OvSignEnd       = 329, --OV签到结束
        OVLoginAward    = 328, -- OV登录奖励
        OvFemalePool    = 319, -- 礼包-ovBGM
        OvMalePool      = 320, -- 礼包-ovBGM
        YouYouMahjong   = 326, -- 悠悠麻将
        BupoAndmeiniya  = 330, --不破梅尼亚卡池
        ClothDrawNew    = 332, --服饰券抽奖活动
        YdxAndHx        = 333, --
        YinSwimGift     = 338, -- 3.5周年薇乐礼包
        YangCaiSwimGift = 339, -- 3.5周年阳菜礼包
        WeiLeSwimGift   = 340, -- 3.5周年银礼包
        SummerBeach     = 342, --夏日沙滩桌布礼包
        Anniversary35rd = 335, --3周年活动
        FantasyNight    = 343, --奇幻夜
        MahjongStudyPK  = 344, --智雀学院pk
        StarFjAndByfn          = 345,    --联盟星风间白羽飞鸟
        StarLqAndJg          = 346,    --联盟星冷泉酒鬼
        AiLaPool          = 347,    --艾拉卡池
        ExoticBYFN                          = 348, -- 异域白羽飞鸟
        ExoticXGL                           = 349, -- 异域夏宫
        ExoticAL                            = 350, -- 异域艾拉
        GHLycoris    = 351, --GH
        Bartending    = 352, --兔女郎活动
        AIAnalyze = 353,--Ai牌谱分析
        StarFyAndMm          = 354,    --联盟翡月萌木

        BunnyArx                            = 352, -- 兔娘埃尔希
        BunnyCxl                            = 356, -- 兔娘崔孝琳
        BunnyBgm                            = 357, -- 酒杯BGM

        DrawCxl                            = 358, -- 崔孝琳卡池
        MnyAndTH                          = 359, -- 梅尼亚天海卡池

        BuPoDraw         = 361, --不破奇珍潮流赏

        SlgAndWsl                          = 364, -- 森流哥和五十岚卡池

        RhymesNight    = 363, --诡异童谣活动

        BleedMahjong    = 369,--血流麻将活动
        JDSign                              = 365, --jd sign
        HalloweenSlfn                       = 366, -- 万圣节塞拉菲娜礼包
        HalloweenLll                        = 367, -- 万圣节落蕾莱礼包
        SlfnPool                = 375, --卡池-塞拉菲娜
        StarLllAndXh                = 376, --卡池-洛蕾莱&夏海真凜
        StarBupoAndYdx                = 377, --卡池-不破原道雪

        GHSurvey                              = 374, --GH问卷

        GHLycorisH5 = 368,--GHH5

        GHSign = 362,--GH签到
        GHSignEnd = 360,--GH签到
        GHGameMatch = 386, --GH 报名
        GHDrawAward = 378,--GH周边抽奖
        JdPack = 373, --JD礼包banner

        SpecialPackYH                       = 381, -- GH 一花
        SpecialPackEN                       = 382, -- GH 二
        SpecialPackSJ                       = 383, -- GH 三
        SpecialPackSY                       = 384, -- GH 四
        SpecialPackWY                       = 385, -- GH 五

        ActYangCaiAndBaiHe = 393,    -- 犬饲阳菜&五月女百合香
        ActMengMuAndYinWu  = 394,   --萌木原葵&音无郁子

        StarYinAndAls                = 388, --卡池-银和爱丽丝

        YinWuSp                       = 391, --礼包-恋的蒸汽波·音无
        LoveBgm                       = 395, --礼包-「教堂」视听专辑礼包
        YuZhuSp                       = 392, --礼包-云池影·钰烛

        NewbieArea = 396,--新手专区
        NewbieAreaActivity = 398,--新手专区活动
        DALLycoris    = 372, --DALLycoris

        Anniversary4 = 401,

        NewbieRoleGiveAway = 399,--空蝉月海赠送活动
        NewbieRoleGiveAwaySign = 407,--空蝉月海签到

        JgNewYear = 403,    --
        FyNewYear = 404,

        SpaBgm = 406, --礼包-温泉之旅bgm礼包

        AiLaSpGift                       = 408, --礼包-艾拉sp礼包
        HyzSpGift                        = 409, --礼包-绘芽子sp礼包
        BpmxGift                         = 410, --礼包-不破弥宵礼包
        KhycGift                         = 411, --礼包-4周年_空蝉月海礼包

        DALLycorisH5 = 397,--DALH5

        DalKs                         = 425, --礼包-夜之禁果（时崎狂三）
        DalSsx                        = 426, --礼包-裁决威仪（夜刀神十香）
        DalZz                         = 427, --礼包-琉璃幽囚（鸢一折纸）
        DalQl                         = 428, -- 礼包-绯影樱溪（五河琴里）

        DalFemale                     = 430, --卡池-DAL女池
        DalMale                       = 429, --卡池-DAL男池
        DalSign                       = 431, -- DAL倒计时

        RylsSpGift                    = 432, --如月丽莎SP
        Prison                        = 433, --刑期活动
        PPPack                        = 436, --pp礼包
        PPSign                        = 437, --pp签到

        PrisonBgm                    = 438, -- 礼包-[深狱风云]视听专辑礼包
        PrisonMny                    = 440, -- 礼包-反转猎场（梅妮亚）
        PrisonXwn                    = 441, -- 礼包-失败的越狱教学（希瓦尼）
        PrisonMly                    = 442, -- 礼包-失败的（？）逃脱魔术（米雷耶）
        ShiningLadderActS5           = 445, -- 闪耀天梯S5活动中心
        DiscordBind                  = 446, -- Discord绑定活动
        LycorisRecoil                = 450, --莉可丽丝活动

        PPXcz      = 451,   --pp配套小仓奏
        PPHyz      = 452,   --pp配套冷泉绘芽子
        CxlShining = 455,   --崔孝琳闪耀天梯礼包
        ArxDraw    = 448,   --艾尔茜奇珍潮流赏
        WenDaoAct  = 457,   --问道活动
        QxSpGift   = 461,
        YhzGift    = 463,
        SlfnSpGift = 462,
        LySign     = 464,  --
        QsSpBanner = 465,
        LnSpBanner = 466,
        TwRank     = 469, --台麻段位战常驻活动
        PackStar   = 470, --星空礼包act
        DRSignNew  = 474, --DR 复刻签到
        DRH5Poster = 475, --DR H5
        DRLinkage  = 477,   --DR联动 
        FarewelGarden = 472, --悼别花庭

        AnniLqy = 478,
        AnniLll = 479,
        AnniXwn             = 480, --礼包-海盗的泳池试炼 希瓦尼
        ActQiangWei     = 481, --礼包-蔷薇
        ActXuanXueOrKeXue = 482,--玄学or科学活动
        MemoryMahjong = 485,
        LoveCare                     = 488,
        NurseYxn = 489,
        NurseCxl = 491,
        NurseBjly = 490,
        KDSign = 494,--KD签到
        KJ = 495,--麻雀破戒录
        GiftSzSp = 496,
        MpWishGift = 497, --Wish & Gift 心愿单关注活动
        KDGiftMz = 498,
        KDGiftYn = 499,
        KDGiftQll = 500,
        KDGiftLlx = 501,
        DkshEff = 505, --礼包-特效礼包
        Casino = 503, --礼包-赌场bgm礼包
        ClubAct = 506,--社团活跃度活动
        KJSignAct = 510,--KJ联动签到
        KJLycorisH5 = 507,--KJH5
        KJFemale = 512,--卡池-KJ女池
        KJMale = 513,--卡池-KJ男池
        HyzSpS5 = 516,
        CxlUrDraw = 517, -- cxl 奇珍 
        KaijiGift = 515,
        LiveClGift = 518, --173礼包活动
    },
    
    --主播模式场景
    LiveType = {
        LiveTag      = 1, --主播模式标识
        PersonalInfo = 2, --个人资料
        Game         = 3, --匹配和对局昵称
        Friend       = 4, --友人房&好友
        Watch        = 5, --观战
        Log          = 6, --牌谱
        Rank         = 7, --排行
        Skill        = 8, --必杀技
    },
    ---@class Category
    Category = {
        Item = 0, --
        Skin = 1, --
        Role = 2, --
        Emotion = 3,
        Title = 4,
        PersonalHead = 5,
    },
    PopUpType = {
        Passive = 0,--被动弹出
        Active = 1,--主动弹出
        Jump = 2, --跳转弹出
    },
    PopUpLocation = {
        Outline = 0,-- 活动外框
        Single = 1,-- 单独弹窗
    },
    Gender = {
        WoMan = 1,
        Man = 2,
        Unknow = 3,
    },
    --手的类型，熊猫手，一般手，特殊皮肤手
    HandType = {
        Panda=1,--熊猫手
        NormalHand=2,--通用手
        SkinHand=3,--特殊皮肤手
    },
    HandID = {
        WoMan = 1,
        Man = 2,
        Panda = 3,
        BlackWoman = 4,
        WoManNew = 5,
        BlackWomanNew = 6,
        ManNew = 7,
        WoManNewFinger = 8,
        WoManNewGlove = 9,
        WoManNewRing = 10,
        JiXie = 11,
        YuanDaoXue = 12,
        TengYuanPurple=13,
        ManBlackGlove = 14,
        WhiteCat = 15,
        StarSkyCat = 16,
        OV_YAER = 17,
        OV_NaBei = 18,
        OV_ANZI = 19,
        UR_XIAOCANGZOU = 20,
        UR_XIAHAI = 21,
        WeiLe = 22,
        OV_XiaTiYa = 23,
        DIY_Hand_mgh = 24,--玫瑰红
        DIY_Hand_qll = 25,--青琉璃
        DIY_Hand_ptz = 26,--葡萄紫
        DIY_Hand_ysh = 27,--曜石黑
        DIY_Hand_jbd = 28,--渐变靛
        DIY_Hand_jbf = 29,--渐变粉
        DIY_Hand_jbz = 30,--渐变紫
        DIY_Hand_xbj = 31,--香槟金
        DIY_Hand_ygh = 32,--月光灰
        WhiteMilkCat = 33,--奶牛猫手
        BuPo_UR = 34,--不破UR
        GH_2NAI = 35,--GH 2NAI
        JiXie_MiXiao = 36,--不破mixiao
        UR_AiErXi = 37,
        LuoQiYa = 38,   --洛琪亚
        KDmengzi = 39,   --蛇喰梦子
        KDyinvLilixiang = 40,   --早乙女&莉莉香
        KDqiluoli = 41,   --桃喰绮罗莉
        KJkaisi = 42, --KD 开司
        UR_CUIXIAOLIN = 43, --UR 崔晓琳
    },
    RoleSoundUnlockType = {
        Default = 0, --默认拥有
        Awake = 1, --觉醒拥有
        Ancient = 2, --古役
    },
    RoleSubViewType = {
        RoleDes = 1,
        RoleSound = 2,
        RoleSkin = 3,
        RoleCharging = 4,
        RoleAwake = 5,
    },
    EmailJump = {
        EmailBind = 1,
    },
    --pc支付方式
    PcPayWay = {
        VISA = 1,
        MASTER = 2,
        AMEX = 3,
        UNIONPAY = 4,
        LINEPAAY = 5,
        PAYME = 6,
        KAKAAOPAY = 7,
        XSOLLA = 8,
        UNIONPAY2 = 9,
        PAYPAL = 10,
        MAYCARD = 11,
        JCB = 12,
        KONBINI = 13,
        TOSS = 14,
        ALIPAY = 15,
        BtiCash = 16,
        PayEasy = 17,
        GrabPay = 18,
        TNG = 19,
        Boost = 20,
        FPX = 21,
        Dana = 22,
        DOKUWallet = 23,
        GCash = 24,
        DragonPay = 25,
        ALIPAY2 = 26,
        WeChat = 27,
        KAKAAOPAY_PC = 28,
        Braintree = 29,
    },
    CountryCode = {
        JP = "JP", --	Japan
        KR = "KR", --Korea, Republic of
        TW = "TW", --Taiwan, Province of China
        HK = "HK", --Hong Kong
        US = "US", --United States of America
        SG = "SG", --"Singapore"
        MY = "MY", --	Malaysia
        ID = "ID", --Indonesia
        PH = "PH", --Philippines
        OTHER = "OTHER",
        CN = "CN", --大陆地区
        AU = "AU",
        DE = "DE",
        ES = "ES",
        GB = "GB",
        IT = "IT",
        FR = "FR",

    },
    FriendMatchPlayerAction = {
        Enter          = 0,
        Start          = 1,
        Ready          = 2,
        Cancel         = 3,
        Kick           = 4,
        Leave          = 5,
        ChangeRule     = 6,
        ChangeRoleSkin = 7,
        AddRobot       = 8,  --添加机器人
        DelRobot       = 9,  --删除机器人
        Move           = 10, --移動
        StartOverTime  = 11, --长时间未开始
    },

    HedgeShopType = {
        TopSecretExchange = 1, --绝密兑换
        ConfidentialExchange = 2, --机密兑换
        HedgeExchange = 3,--秘密兑换
    },

    --头像框tab类型
    AvatarTabType = {
        All         = 0,        --全部
        Activity    = 1,        --活动
        Draw        = 2,        --抽卡
        Shop        = 3,        --商店
        --Achievement = 2,      --成就
        --Recharge    = 3,      --充值
        Official    = 4,        --官方
        Nurturancered    = 5,   --养成
        Defaule = 30000,        --默认 ，很特殊
    },
    --战队大乱斗战队类型
    CampMeleeTabType = {
        All         = 0,        --全部
        Camp1       = 1,        --帝皇
        Camp2       = 2,        --佐贺World
        Camp3       = 3,        --Dawn命运骑士
        Camp4       = 4,        --星辰
        Camp5       = 5,        --三途Industry
        Camp6       = 6,        --雀丘
        Camp7       = 7,        --樱满茶社
        Camp8       = 8,        --RiichiCreators
    },
    --称号tab类型
    TitleTabType = {
        All = -1,        --全部
        Battle = 1,      --对战
        Recharge = 2,    --充值
        Activity = 3,    --活动
        Nurturance = 4,  --养成
        Achievement = 5, --成就
    },

    ItemGetWayType = {
        Welfare = 5,--储值福利
    },
    LeaderBoardMainType={--排行榜主类型
        RankPlayers =1,--四人
        --ThreePlayers=2,--三人
        OneFan=2,--一番
        YiManWeek=3,--役满周榜
        Activity=4,--活动榜
    },
    LeaderBoardSubType={--排行榜子类型
        RankType1 =1,   --四麻段位 / 三麻一番周榜
        RankType2 =2,   --三麻段位  / 四麻一番周榜
    },

    LeaderBoardServerType={--服务器排行榜类型
        FourPlayers_SegmentRank=1,--: 四麻段位排行榜
        FourPlayers_RValueRank=2,--: 四麻R值排行榜
        ThreePlayers_SegmentRank=3,--: 三麻段位排行榜
        ThreePlayers_RValueRank=4,--: 三麻R值排行
        OneFan=5,--: 一番榜单 [DEPRECATE]
        OneFan_Four=6,--: 四麻一番周榜
        OneFan_Three=7--: 三麻一番周榜
    },
    LeaderBoardActivitySortType = {--活动排行榜排序类型
        PT_Total=1,--总PT
        First_TIMES=2,--第一名次数
        PT_Max = 3,--PT最大值
        AttackDefensePoint=4,--攻守分
        HighestPoint=5,--最高打点
    },
    SelfIdentity = { --自建赛角色类型
        Invite = 1,--邀请名单
        Blacklist = 2,--黑名单
        Administrator = 3,--管理员
    },
    SpecialPackType = {
        FirstPay                       = 1,  --首充
        VipPay                         = 2,  --vip充值
        LovelyFox                      = 3,  --结缘之狐
        LovelySong                     = 4,  --纯白恋歌
        CherryTime                     = 5,  --悠然时光礼包
        CherryNight                    = 6,  --夜樱礼包
        ChasingWaves                   = 7,  --逐浪
        SeasidePractice                = 8,  --海边修行
        SpecialLive                    = 9,  --特别直播
        MidsummerSeaBreeze             = 10, --盛夏海风
        DrinkAndBullet                 = 11, --酒杯和子弹
        NewPoolGift                    = 12, --十连券礼包
        HeartJump                      = 13, --心跳礼包
        HeartHot                       = 14, --心花如火
        SprintFlowers                  = 15, --飚驰绯花
        LycoriQianShu                  = 16, --千束礼包
        LycoriLongNai                  = 17, --泷奈礼包
        LycoriRuiXi                    = 18, --瑞希礼包
        LycoriHuTao                    = 19, --胡桃礼包
        NewGiftQM                      = 20, --新手礼包--清美
        NewGiftHN                      = 21, --新手礼包--环奈
        ThoughtsBgm                    = 22, --BGM礼包
        SpeedFastIntegrate             = 23, --极速狂飙三合一礼包
        MichiyukiAndShiotsukiIntegrate = 24, --天海汐月和原道雪
        DreamLand                      = 25, --不破2023万圣节皮肤礼包
        Purity                         = 26, --小仓奏2023万圣节皮肤礼包
        Charm                          = 27, --三宅2023万圣节皮肤礼包
        MagicGril                      = 28, --雪魔女的怜爱
        WinSoldier                     = 29, --橱窗中的士兵
        ChristmasEve                   = 30, --「圣夜」视听专辑礼包
        CrystalClear                   = 31, --澄澈之境
        Bliss                          = 32, --花火映流年
        WeddingDress                   = 33, --誓约花嫁
        OldTimes                       = 34, --旧时代金属
        YearRoundBuPo                  = 35, --绮恋之歌
        YearRoundAlice                 = 36, --完美节拍
        YearRoundXiaoCangZou           = 37, --绝妙舞台计划
        MoPackBaiHe                    = 38, --MO月下独奏
        MoPackLinQi                    = 39, --MO天使的花园
        MoPackKeLuoAi                  = 40, --MO温暖冬日
        MoPackNuoAiEr                  = 41, --MO学园祭的舞台
        WarmthSpring                   = 42, --暖春梅花礼包
        RainStorehouse                 = 43, --避雨的教室礼包
        FengJian                       = 44, --风间礼包
        WuYueNew                       = 45, --两人教师礼包/五月女新礼包
        HappySpring                    = 46, --欢春礼包
        KoKuraWed                      = 47, --小仓奏婚礼礼包
        SpaToho                        = 49, --东方温泉礼包
        YangCai                        = 48, --阳菜礼包

        AlxGift                        = 50, --礼包-艾尔茜-救赎象征
        ByfnGift                       = 51, --礼包-白羽飞鸟-名为生命之物
        ThxyGift                       = 52, --礼包-天海汐月-亡者的礼仪

        DrGiftWuQie                    = 53,   --雾切响子-宁静的浅滩礼包
        DrGiftSailei                   = 54,   --瑟蕾丝-沙之城的女王礼包
        DrGiftJiangDao                 = 55,   --江之岛盾子-派对时光礼包
        DrGiftMiaoMu                   = 56,   --苗木诚-海底世界礼包
        SummerBgm                      = 57,   --盛夏礼包
        RuYueLishaSea                  = 58,   --礼包-如月璃纱-在日落海边
        ArxSea                         = 59,   --礼包-艾尔茜-边缘境界之海
        XczSea                         = 60,   --礼包-小仓奏-砂糖味阳光
        BuPoSea                        = 61,   --礼包-不破真昼-碧波浮梦
        SummerLakeBgm                  = 62,   --礼包-秋枫视听专辑礼包
        YaZiGift                       = 63,   --礼包-夏末以南 芽子礼包

        SgXZGift                       = 65, --礼包-冈部伦太郎-砂与浪的操控者
        SgHLXGift                      = 66, --礼包-牧濑红莉栖-海边的顷刻宁静
        SgZYLGift                      = 67, --礼包-椎名真由理-璀璨夏日的嬉戏
        SgLYGift                       = 68, --礼包-阿万音铃羽-夏日战士，出击！

        SaiBoBgm                       = 69, --赛博BGM礼包
        SenLiuGeGift                   = 70, --森流歌礼包
        LengQuanGift                   = 71, --冷泉绘芽子礼包
        YinWuGift                      = 72, --音无郁子礼包

        NewYearBattle                  = 73, --年货大作战
        SnakeMeiny                     = 74, --蛇影梅尼亚
        RuYueXiaYingGift               = 75, --礼包-如月璃纱-霞樱春雨后
        ShuangZiYePangGift             = 76, --礼包-双子-夜伴河灯上
        AiErQian                       = 77, --礼包-艾尔茜-幕间私语时
        MengMuXiuJingHuaGift           = 78, --礼包-萌木原葵-阳春绣繁华
        HuWuYuBgmGift                  = 79, --「狐物语」视听专辑礼包

        LotusGift                      = 80, --礼包-荷花

        ChiMuGift                           = 81, --礼包-逆鳞绝境专属造型礼包
        JiuSiGift                           = 82, --礼包-血月鹫影专属造型礼包
        TianGuiGift                         = 83, --礼包-荒墟浪子专属造型礼包
        YuanTianGift                        = 84, --礼包-鸿门一宴专属造型礼包

        BuPoSpGift                        = 85, --礼包-向那青空许誓（不破真昼）
        AKScence                    = 86,--AK场景礼包
        AuroSp                    = 87,--吸血鬼SP

        AlsSpGift                           = 88, -- 深濑爱丽丝SP礼包
        YinGift                             = 89, -- 赛前的目光(银)
        FeiYueGift                          = 90, -- 盛绽娇娥(翡月)

        OLLuoleilai                         = 91, -- OL洛蕾莱
        OLSenliuge                          = 98, -- OL森流
        OLFengjian                          = 99, -- OL风间

        OvYaber                          = 92, -- 礼包-海沫幽欲（雅儿贝德）
        OvNablaer                        = 93, -- 礼包-碧砂涤尘（娜贝拉尔）
        OvXatier                         = 94, -- 礼包-粉潮星叙（夏提雅）
        OvAnzi                           = 95, -- 礼包-赤红谒见（安兹）

        OvBgm                           = 96, -- 礼包-ovBGM

        YinSwimGift                           = 100, -- 3.5周年薇乐礼包
        YangCaiSwimGift                       = 101, -- 3.5周年阳菜礼包
        WeiLeSwimGift                         = 102, -- 3.5周年银礼包
        SummerBeach                           = 103, --夏日沙滩桌布礼包

        ExoticBYFN                          = 104, -- 异域白羽飞鸟
        ExoticXGL                           = 105, -- 异域夏宫
        ExoticAL                            = 106, -- 异域艾拉

        BunnyArx                            = 107, -- 兔娘埃尔希
        BunnyCxl                            = 108, -- 兔娘夏提雅
        BunnyBgm                            = 109, -- 酒杯BGM

        OptionalRole                        = 110, ---自选角色
        OptionalSkin                        = 111, ---自选皮肤

        HalloweenSlfn                       = 112, -- 万圣节塞拉菲娜礼包
        HalloweenLll                        = 113, -- 万圣节落蕾莱礼包
        JdPack                              = 114, --jd礼包

        SpecialPackYH                       = 115, -- GH 一花
        SpecialPackEN                       = 116, -- GH 二
        SpecialPackSJ                       = 117, -- GH 三
        SpecialPackSY                       = 118, -- GH 四
        SpecialPackWY                       = 119, -- GH 五

        YinWuSp                       = 123, --礼包-恋的蒸汽波·音无
        LoveBgm                       = 125, --礼包-「教堂」视听专辑礼包
        YuZhuSp                       = 124, --礼包-云池影·钰烛
        JgNewYear                     = 126, --九鬼元旦礼包
        FyNewYear                     = 127, --翡月元旦礼包
        SpaBgm                        = 132, --礼包-温泉之旅bgm礼包

        AiLaSpGift                       = 128, --礼包-艾拉sp礼包
        HyzSpGift                        = 129, --礼包-绘芽子sp礼包
        BpmxGift                         = 130, --礼包-不破弥宵礼包
        KhycGift                         = 131, --礼包-4周年_空蝉月海礼包

        DalKs                         = 133, --礼包-夜之禁果（时崎狂三）
        DalSsx                        = 134, --礼包-裁决威仪（夜刀神十香）
        DalZz                         = 135, --礼包-琉璃幽囚（鸢一折纸）
        DalQl                         = 136, -- 礼包-绯影樱溪（五河琴里）

        RylsSpGift                    = 137, -- 礼包-多重人格（如月丽莎SP）

        XczSpGift                    = 138, -- 礼包-心跳三百迈（小仓奏SP）

        PrisonBgm                    = 140, -- 礼包-[深狱风云]视听专辑礼包
        PrisonMny                    = 141, -- 礼包-反转猎场（梅妮亚）
        PrisonXwn                    = 142, -- 礼包-失败的越狱教学（希瓦尼）
        PrisonMly                    = 143, -- 礼包-失败的（？）逃脱魔术（米雷耶）

        AnotherWorldStamp            = 10000,---*特殊 虚构的礼包（异世界集章卡）* 携带签到活动的礼包
        PPGift                       = 139, --PP礼包
        PPGXcz                       = 145, --PP 配套 小仓奏
        PPGHyz                       = 146, -- PP 配套 冷泉绘芽子

        CxlShining                   = 147, -- 崔孝琳闪耀天梯礼包
        QxSpGift                     = 148,
        YhzGift = 150,
        SlfnSpGift = 149,
        QsSp                     = 151,
        LnSp                     = 152,
        PackStar                 = 153,--星空礼包
        FourFiveSelectedCardPool = 154, --4.5周年定向
        FourFiveSelectedSkin     = 155, --4.5周年自选造型

        AnniLqy = 156,
        AnniLll = 157,
        AnniXwn             = 158, --礼包-海盗的泳池试炼 希瓦尼
        QiangWei            = 159, --礼包-蔷薇-bgm
        NurseYxn = 160,
        NurseCxl = 162,
        NurseBjly = 161,
        GiftSzSp = 163,
        KDGiftMz = 165,
        KDGiftYn = 166,
        KDGiftQll = 167,
        KDGiftLlx = 168,
        DkshEff = 164, --礼包-特效礼包
        Casino = 169, --礼包-赌场bgm礼包
        HyzSpS5 = 171,
        KaijiGift = 172,
        LiveCl    = 173,
    },
    PayCurrency = {
        USD = "USD",
        JPY = "JPY",
        KRW = "KRW",
        TWD = "TWD",
    },
    TaskType =
    {
        Daily  = 1,--每日任务
        Growth = 2,--成长任务
        Weekly = 3,--周任务
        Special = 4,--特殊任务
    },
    TaskAction =
    {
        RoleClick = 2002, --角色互动
        RoleIntroduce = 2005,-- 查看角色
        WatchGame = 2006,-- 观战
        BookMark = 2007,-- 收藏牌谱
        WatchRank = 2008,-- 查看排行榜
        ReviewPaiPu = 3006,-- 查看牌谱

        ViewDrawContent = 2010,--查看招募一览
        ViewDrawStore = 2011,--查看招募商店
        ViewRoleArchive = 2012,--查看雀士资料
        ViewRoleVertical = 2013,--查看雀士立绘
        ViewFeatured = 2014,--查看特别推荐
        ViewFeaturedStore = 2015,--查看精选商店
        ViewShopWafare = 2016,--查看商城福利
        ViewCoinStore = 2017,--查看猫币商店
        ViewStampStore = 2018,--查看印章商店
        ViewTPStore = 2019,--查看积分商店
        ViewotherStore = 2020,--查看杂货铺
        ViewMission = 2021,--查看任务
        ViewMissionAward = 2022,--查看任务奖励
        ViewCareerPage = 2061,--查看生涯数据
        ViewCareerPage2023 = 2023,--回归查看生涯数据
        ViewStatsPage = 2024,--查看个人数据
        ViewAchievement = 2027,--查看成就展厅
        SaveAchievement = 2028,--保存印章编辑
        ViewBadge = 2029,--查看印章收集
        ViewCultivate = 2040,--查看养成界面
        ShopGuide = 2056,--货币银行-福利引导
        ViewCreditSystemMain = 2058,--查看公民信誉
        ViewActivity = 2059,--查看活动大厅
        ViewLog = 2060,--查看牌谱页面
        ViewLexicon = 2062,--查看日麻术语馆
        ViewScoring = 2063,--查看点数计算表
        ViewKDMain = 2097,--查看kd活动
        ViewKDGame = 2098, --查看Kd game
    },
    PlayGameState = {
        Leisure = 1,  --空闲
        Playing = 2,  --游戏中
        OffLine = 3   --离线
    },
    RedPointEnum = {
        StageThree = 1,--段位场3人麻将
        FriendLableShow = 2,--好友入口
        FriendApplyShow = 3,--申请页签红点
        DrawCardShopRed = 4, --抽卡商店跳转红点
        SlienceSet      = 5, --禁言设置
        PersonalCarte   = 6, --名片查看红点
        BackpackGuide   = 7, --背包引导红点
        SeniorAssistant = 8, --高级队长组手
        --AchiveReward   = 9, --成就奖励红点
        PayRefundHint = 9, --充值退款红点
        CustomerChatActive = 10,--福利点达到门槛
        CustomerChatNewer  = 11,--福利点引导
        WuYiHintSwitch  = 12, --段位战无役提示开关弹窗
        NewbieRole = 13, --新手角色引导
        NewbieCharging = 14, --新手养成引导
        NewbieChargingGift = 15, --新手养成送礼引导
        NewbieMahjongStudyTask = 16, --是否有智雀学院备战清单
        NewbieRank = 17, --新手段位引导
        PracticePreparationDone = 18, --是否完成雀学院备战清单
        PracticePreparationOpenGuide = 19, --雀学院备战清单打开引导
        PracticePreparationDoneGuide = 20, --雀学院备战清单完成引导
        PracticePreparation = 21, --雀学院备战清单红点
        RankGuideEnter = 23, --新手引导段位
        NewerStagePoint = 24,              --新用户段位红点
        NewerStageSelectPoint = 25,        --新用户段位选择红点
        MjBattleGuidePoint  = 26,          --智雀学院--引导红点
        NewerPlayGuidePoint = 27,          --新手专区引导
        NewerBookGuidePoint = 28,          -- 雀力提升秘籍引导
        AbtestGuidePoint    = 29,          --Abtest
        ClubGuide           = 30,          --社团引导
        ClubLevelUp         = 31,          --社区等级提升

    },

    GuideEvent = {
        SelectGoods = 1, --选择礼物
        SendGift = 2,--赠送礼物
        EnterMatch = 3,--进入段位场
        OpenCalt = 4, --打开养成
        OpenFanType = 5, --打开番型
        CloseSingle = 6,
        CloseScore = 7,
        CloseFinal = 8,
        ShowRole = 9,
        ClickNewRole=10,
        OpenRoleNameEditor = 11, --打开角色改名
        AddCpu = 12,
        OpenHelpTips = 13, --打开帮助
    },
    NoticeGuideEvent = {
        SettingClose = 1, --设置界面关闭了
        RoleCenterClose = 2,--个人信息关闭了
        SingleOpen = 3,--单局结算打开
        ScoreOpen = 4,--分数界面开启
        FinalOpen = 5, --终局结算开启
        ScoreClose = 6,
        GameMenuClose = 7, --游戏菜单关闭了
    },
    AdjustEventToken = {
        D3_Rank = "uzrc4u",
        C1_Rank = "g6knbi",
        B1_Rank = "xh6y7i",
        A1_Rank = "bjt2xf",
        Dan_Rank_1st = "lb4dws",
        Dan_Rank_2nd = "gaimb7",
        Starter_Pack = "w2zvra",
        MonthlyPass = "dew7iw",
        firstBuy_skin = "5jbtod",
        buy_OutfitTokens = "ee3vvh",
        FirstDayFinishOneRank = "8fcrs0", --新用户在首日完成任意一场段位场比赛
        FirstDayRankUpgrade = "symflc", --新用户在首日完成第一个段位升级的用户数量
        ChargeTryFirstDay = "7bqj43", --点击商品、点击月卡购买按钮、点击首充礼包【前往充值】按钮
    },
    arenaPhase = {
        C  = 0,
        B  = 1,
        A  = 2,
        S  = 3,
        SS = 4,
    },

    TargetFrameType = {
        None = 0, --未初始化
        Frame30 = 1,
        Frame60 = 2,
    },

    ItemQualitySample = {
        ["common_frame_red"] = 5,
        ["common_frame_yellow"] = 4,
        ["common_frame_purple"] = 3,
        ["common_frame_blue"] = 2,
        ["common_frame_green"] = 1
    },
    UserStatus =
    {
        Normarl = 0,
        Frozen = 1,
        Deleted = 2,
        ApplyPass = 3,
        ApplyReject = 4,
    },

    --角色形态
    RoleModel = {
       Normal = 0, --正常
       Black  = 1, --黑夜
       Father = 2, --
       Mother = 3, --
       White  = 4, -- 白子
    },

    --卡池类型
    CardPoolType = {
        -- CommonPool         = 0,     --常驻卡池
        Anniversary           = 1,      --周年庆卡池
        NatsuumiMarin         = 2,      --虎娘卡池        
        KukiRenshin           = 3,      --九鬼莲心池  
        CommonMale            = 4,      --Boy常驻卡池
        CommonGril            = 5,      --Gril常驻卡池
        FukaseAlice           = 6,      --爱丽丝
        ShirahaAsuka          = 7,      --飞鸟
        HujiIkki              = 8,      --不二
        Saeko                 = 9,      --五十岚纱子
        AmamiAndKuki          = 10,
        TohoNagi              = 11,     --东方凪
        MichiyukiAndIkuko     = 12,     --原道雪&音无郁子
        YurikaAndAthena       = 13,     -- 五月女百合香&赤羽雅典娜
        NewbePool             = 1000,   --新手卡池,
        NaoYaPool             = 14,     --五月女直哉
        NatsuumiAndSaotome    = 15,     --夏海+五月女
        Enomiya               = 16,     --榎宫澪卡池
        AuRoRa                = 17,     --吸血鬼
        ShirahaAsukaNew       = 18,     --飞鸟
        JanMaru               = 19,     --雀丸
        KokuraKanade          = 20,     --小仓奏
        SaekoAndRenshin       = 21,     --沙子和莲心
        LycorisRecoil         = 22,     --联动角色卡池
        MichiyukiAndShiotsuki = 23,     --原道雪&天海汐月
        AliceAndMenia         = 24,     --爱丽丝&梅尼亚
        FuwaMahiru            = 25,     --不破真昼
        NatsuumiAndSaotome2   = 26,     --夏海+五月女复刻
        HujiNew               = 27,     --不二一気卡池
        YurikaNew             = 28,     --赤羽雅典娜卡池
        YangCai               = 29,     --犬饲阳菜卡池
        Tach                  = 30,     --立花薰卡池
        YuZhu                 = 31,     --钰烛卡池 126001
        TransPool1            = 32,     --小仓奏&不破真昼&深濑爱丽丝卡池 127001
        TransPool2            = 33,     --白羽飞鸟&九鬼莲心卡池 127001
        TransPool3            = 34,     --夏海真凜&五十岚纱子卡池 127001
        TransPool4            = 35,     --原道雪&梅妮亚卡池 127001
        TransPool5            = 36,     --音无郁子&天海汐月卡池 127001
        MoPool                = 37,     --Mo卡池
        MoegiharaAndKazama    = 38,     --萌木风间卡池
        WuYueNew              = 39,     --五月女新卡池
        DongFangAndYangCai    = 40,     --东方凪&犬饲阳菜
        XiaHaiAndXiaoCangZou  = 41,     --夏海真凜&小仓奏
        YuanDaoXue            = 42,     --原道雪卡池
        AlxPool               = 43,     --艾尔茜卡池
        ByfnPool              = 44,     --白羽飞鸟&天海汐月卡池
        DrFemalePool          = 45,     --DR女卡池
        DrMalePool            = 46,     --DR男卡池
        XczAndWynPool         = 47,     --小仓奏&五月女百合香卡池
        RuyueLiShaPool        = 48,     --如月璃纱周年限定卡池
        XczAndYwPool          = 49,     --小仓奏&音无郁子双up卡池
        ArxAndYdxPool         = 50,     --艾尔茜&原道雪双up卡池
        BpAndFnPool           = 51,     --不破真昼&白羽飞鸟双up卡池
        LqHyzPool             = 52,     -- 绘芽子卡池
        SgFemale              = 53,     --Sg女池
        SgMale                = 54,     --Sg男池
        BpAndAxPool           = 55,     --不破真昼&艾尔茜双up卡池
        SenLiuGePool          = 57,     --卡池-森流歌卡池
        YinWuAndLengQuanPool  = 58,     --卡池-音无郁子&冷泉绘芽子卡池
        SZPool                = 61,     --双子卡池
        AKFemalePool          = 71,     --AK女卡池
        AKMalePool            = 72,     --AK男卡池

        MmuByfnPool     = 74,    --萌木原葵、白羽飞鸟卡池
        FeiyueyinPool   = 75,    --翡月、银卡池
        AlsAndWynPool   = 76,    --深濑爱丽丝、五月女百合香卡池
        FLLPool         = 78,    --洛蕾莱卡池
        SlgAndFj        = 79,    -- 森流歌、风间雫 卡池
        OVFemalePool    = 80,    --OV女卡池
        OVMalePool      = 81,    --OV男卡池
        BupoAndmeiniya  = 82,    --不破梅尼亚卡池
        YdxAndHx        = 83,    --原道雪夏海卡池
        WeiLePool       = 84,    --薇乐卡池
        YinAndYcPool    = 85,    --周年雀士银&犬饲阳菜卡池
        StarFjAndByfn   = 86,    --联盟星风间白羽飞鸟
        StarLqAndJg     = 87,    --联盟星冷泉酒鬼
        AiLaPool        = 88,    --艾拉卡池
        StarFyAndMm     = 89,    --联盟星翡月萌木
        DrawCxl         = 90,    -- 崔孝琳卡池
        MnyAndTH        = 91,    -- 梅尼亚天海卡池
        SlgAndWsl       = 92,    -- 森流哥和五十岚卡池
        GHFemalePool    = 93,    -- gh卡池
        GHMalePool      = 94,    -- gh卡池
        SlfnPool        = 95,    --卡池-塞拉菲娜
        StarLllAndXh    = 96,    --卡池-洛蕾莱&夏海真凜
        StarBupoAndYdx  = 97,    --卡池-不破原道雪
        StarYinAndAls   = 98,    --卡池-银和爱丽丝
        YangCaiAndBaiHe = 99,    -- 犬饲阳菜&五月女百合香
        MengMuAndYinWu  = 100,   --萌木原葵&音无郁子
        DalFemale                     = 116, --卡池-DAL女池
        DalMale                       = 117, --卡池-DAL男池
        KJFemale                      = 141, --卡池-KJ女池
        KJMale                        = 142, --卡池-KJ男池
     
        LycorisRecoilBoy =  127,--LR联动男卡池
       
        optionPool     = 2000,   --新手自选卡池
        FourFivethDoubleUP = 3000, --4.5周年自选双UP卡池
    },

    MultipleFormsMap = {
        [84] = 3,
        [131] = 3,
    },

    GrandPrix = {
        PlayerCountPerTeam = 32,--每队人数
        GroupCount = {8,8,8,8,4,2,1};--阶段分组数量
    },
    -- 
    RoleCampDesc = {
        [1]="EM",
        [2]="DK",
        [3]="IN",
        [4]="SW",
        [5]="SA",
        [6]="TS",
        [7]="CH",
    },

    --帮助列表类型
    ---@class GameHelpType
    GameHelpType = {
        FanType = 1,
        PointCalculate = 2,
        Segment = 3,
        Meeting = 4,
        Friend = 5,
        RoleCharging = 6,
        LeaderBoard = 7,
        OneRoundFight = 8,
        Meeting_selfbuild = 9,
        DropMjGameFanType = 10,
        SelfBuldMgr = 11,
        LeisureRankRule = 12,
        DiscordBindRule = 13,
    },

    --排行榜特殊规则类型
    ---@class LeaderBoardRuleType
    LeaderBoardRuleType = {
        Segment = 1,
        OnefanWeek = 2,
        YimanWeek = 3,
        Activity = 4,
    },

    GameOfficeType = {
		OfficeSelf   = 1, -- 自建赛
		OfficePerson = 2, -- 人满赛 每日赛
		OfficeTiming = 3  -- 定时赛 大奖赛
    },

    RollAimType = {
        None = 0,
        ToIn = 1,
        ToOut = 2,
        ToInQuick = 3 --快速进入，直到最后一帧
    },

    NurturanceRedStatus =
    {
        HeadFarme       = 1, --ID->头像框ID
        Title           = 2, --ID->称号ID
        Record          = 3, --ID->角色ID*100+档案序号
        Achievement     = 4, --ID->成就ID
        RoleSpecialTask = 5, --ID->角色ID
        ATSystem        = 6, --ID-> 1, 头像框，2，称号 3,自定义头像
        CustonHead      = 8, --ID->自定义头像ID
        AchieveSplAward      = 9, --ID->成就特殊奖励
        AdjustPos      = 10, --ID->大厅雀士老玩家调整提示
    },

    AchievementType = {
        RankingRiser = 1,      --雀道修行
        MatchConqueror = 2,    --牌海纪行
        YakuCollector = 3,     --圣天半子 
        BusinessMogul = 4,     --一番大亨
        TalesOfTheCity = 5,    --都市物语
        TeamMemories = 6,      --心跳回忆
    },

    --一些特殊角色，引入了一些特殊机制
    SpecialRole = {
        AURORA     = 10012,
        EnomiyaMio = 10016,
        LongGirl   = 10024,
        RuYueLiSha = 10035,
        Gemini     = 10041,
        WeiLe      = 10048,
        CuiXiaoLin = 10050,
        LuoLeiLai  = 10044,
        BuPo       = 10022,
        MiXiao     = 10057,
        QiongXian  = 10065,
        LuoQiYa    = 10066,
        YuXiuEn    = 10067,
        Kaisi      = 20014,
    },

    RoleDisplayType = {
        None = 0,--啥都没有
        OpenEye = 1,--开眼
    },
    HuSizeType = {
        Not=0,        -- 无
        One=1,        -- 1番
        Two=2,        -- 2番
        Three=3,      -- 3番
        Four=4,       -- 4番
        ManGuan=5,    -- 满贯
        TiaoMan=6,    -- 跳满
        BeiMan=7,     -- 倍满
        ThreeBeiMan=8,-- 三倍满
        YiMan=9,      -- 役满
        TwoYiMan=10,   -- 两倍役满
    },
    ---@class EXTeamRankKind
    EXTeamRankKind = {
        Unknown       = 0,
        NewerPlayerPT = 1, --强豪榜
        OldPlayerPT   = 2, --精锐榜
        MaxPoint      = 3, --气势榜
        IncrExp       = 4, --应援榜 （月榜）
        MaxExp        = 5, --应援榜 （总榜）
        Reward        = 6, --纯奖励展示
    },
    ---@class EXTeamRankItemKind
    EXTeamRankItemKind = {
        Unknown       = 0,
        NewerPlayerPT = 5, --强豪榜
        OldPlayerPT   = 4, --精锐榜
        MaxPoint      = 3, --气势榜
        IncrExp       = 4, --应援榜 （月榜）
        MaxExp        = 5, --应援榜 （总榜）
        Reward        = 3, --纯奖励展示
    },
    FLHSRankTaskType =
    {
        Weekly  = 4,--每周任务
        Mounth = 5,--每月任务
    },
    FLHSPopType =
    {
        PreRaceGet  = 1,--预赛资格获得
        MatchGet = 2,--正赛资格获得
        MatchRace1 = 3,--恭喜获得冠军
        MatchRace2 = 4,--恭喜获得亚军
        MatchRace3 = 5,--恭喜获得季军
        NotMatchGet = 6,--未晋级正赛
        MatchRaceXX = 7,--最终排名：第XX位！
    },
    --用户埋点枚举
    ---@class UserClickFromType
    UserClickFromType= {
        Other = 1,
        RoleSendGift = 2,
        RoleAwake = 3,
        Draw = 4,
        Sign = 5,
    },
    --二麻牌类型
    TwoPlayerCardType = {
        WanZi = 1,
        TiaoZi = 2,
        TongZi = 3,
    },
    ---@class ActivityAction
    ActivityAction = {
        HuiYiSe                 = 10,   -- 胡混一色一次
        QingYiSe                = 11,   -- 清一色
        DuiDuiHe                = 12,   -- 对对和
        LiBaoPai                = 13,   -- 里宝牌
        LiZhi                   = 14,   -- 立直
        FuLou                   = 15,   -- 副露
        He                      = 30,   -- 任意场次胡牌
        ZiMO                    = 31,   -- 任意场次自摸
        Chi                     = 32,   -- 任意场次荣和
        NotChong                = 33,   -- 任意场不放統
        HePoints                = 34,   -- 累计和牌点数
        TongHuiYiSe             = 40,   -- 和牌筒子混一色
        TongQingYiSe            = 41,   -- 和牌筒子清一色
        HeHongWuTong            = 42,   -- 和牌包含红5筒
        HeBaoPai                = 43,   -- 和牌包含宝牌
        HeYaoJiu                = 44,   -- 和牌包含役：断幺九
        HeHuiYiSeOrQingYiSe     = 45,   -- 和牌包含役：混一色或役：清一色
        HeOneFan                = 46,   -- 和牌包含一番的役，不包含无役的宝牌番型
        HeGteTwoFan             = 47,   -- 和牌包含两番或以上的役
        HeGteManGuan            = 48,   -- 和牌达到满贯
        TopOne                  = 90,   -- 获得1次一位
        TopTwo                  = 91,   -- 获得1次一位或二位
        StageDongFeng           = 100,  -- 段位场任意东风场对局
        StageDongFengHe         = 101,  -- 段位场任意东风场胡牌
        StageDongFengMan        = 102,  -- 段位场任意东风场满贯以上胡牌
        StageDongNan            = 200,  -- 段位场任意半庄场对局
        StageDongNanHe          = 201,  -- 段位场任意半庄场胡牌
        StageDongNanMan         = 202,  -- 段位场任意半庄场满贯以上胡牌
        StageGame               = 203,  -- 段位场任意对局
        StageGameChi            = 204,  -- 段位场任意对局有荣和
        StageGameZiMo           = 205,  -- 段位场任意对局有自摸
        StageGameNo1            = 206,  -- 段位场任意对局并获得1位
        StageNotChong           = 207,  -- 段位场不放統
        Game                    = 208,  -- 游戏对局
        OfficialMatch           = 300,  -- 参加官方赛对局
        OfficialMatchTopTwo     = 301,  -- 参加官方赛对局并获取前二名
        SendEmotion             = 401,  -- 对局中发送表情
        SendVoice               = 402,  -- 对局中发送语音
        TianHaiPlayer           = 500,  -- 使用天海汐月对局
        Point50000              = 600,  -- 50000点以上1位
        FriendMatchGame         = 700,  -- 有友人战对局
        FriendMatchVoice        = 701,  -- 友人战发送语音
        FriendMatchEmotion      = 702,  -- 友人战发送表情
        FriendMatchOpenShaoJi   = 703,  -- 友人战开启烧鸡对战
        FriendMatchOpenLuck     = 704,  -- 友人战开启祝仪对战
        FriendMatchKaiLiZhi     = 705,  -- 友人战开立直并和牌
        RoleFeelLevel           = 800,  -- 九鬼莲心或五十嵐紗子的好感度达到3级
        RecycleItem             = 801,  -- 粉碎回收礼物
        RoleFeed                = 802,  -- 角色喂养/赠送雀士礼物
        StoreCoinBuy            = 803,  -- 购买猫头鹰币商店商品1次
        UseSecretCoins          = 1000, -- 使用秘密币
        ExchangeSecret          = 1001, -- 秘密商店中累计
        DailyLogin              = 2000, -- 每日登录
        FourStageGame           = 2001, -- 四人段位对局
        ThreeStageGame          = 2002, -- 三人段位对局
        StageSendEmotion        = 2003, -- 段位战发送表情
        StageSendVoice          = 2004, -- 段位赛发送语音
        StageHe                 = 2005, -- 段位赛胡牌
        GiveLiveGift            = 2006, -- 打赏主播
        MakeIceCream            = 2007, -- 甜品站制作冰淇淋蛋糕
        ArenaFight              = 2008, -- 燃魂擂台参与战斗
        JoinCommunityDiscord    = 2009, -- 加入社群 - Discord
        JoinCommunityOther      = 2010, -- 加入社群 - Other
        ActivityRoleClick       = 2011, -- 活动界面与角色互动
        ActivityRollDice        = 2012, -- 活动投掷筛子
        ActivityVisit           = 2013, -- 活动页面访问
        ActivityDailyTaskDone   = 2014, -- 活动每日任务完成
        AnniverisaryCard        = 2020, -- 我的圈子打卡
        AnniverisaryNewsLike    = 2021, -- 头条点赞
        AnniverisaryNewsCommend = 2022, -- 头条评论
        DailyGainMagicCrystal   = 2023, -- 奇幻物语获得魔素
        TotalGainMagicCrystal   = 2024, -- 奇幻物语累计获得魔素
        UserCherryFlower        = 2025, -- 消耗樱花
        VisitCherryActivity     = 2026, -- 打开樱花活动界面
        StageObtainCherry       = 2027, -- 段位战获取樱花
        CherryDaily             = 2028, -- 樱花每日活动
        PlayLiveGame            = 2029, -- 海边试炼
        WheelGame               = 2030, -- 周年转盘
        OpenOneGame             = 2031, -- 打开一局战活动
        JoinOneGame             = 2032, -- 参加一局战
        ExDailyAward            = 2033, -- 领取每日奖励
        ExContinueDailyAward    = 2034, -- 连续领取每日奖励
        ExWeekTask              = 2035, -- 应援任务
        TotalGainItem10042      = 2040, -- 天和莉可莉可-累计获得非杀伤性子弹
        ShniningLadderSendGift      = 2081, -- 天和莉可莉可-累计获得非杀伤性子弹
    },

    ---@class TaskAction
    TaskActionServer= {
        LiZhi                    = 0,    -- 立直
        MenQingZiMO              = 1,    -- 门清自摸
        YiFa                     = 2,    -- 一发
        LingShangKaihua          = 3,    -- 岭上开花
        HaiDiLaoYue              = 4,    -- 海底捞月
        HeDiLaoYu                = 5,    -- 河底捞鱼
        QiangGang                = 6,    -- 抢杠
        YiPaiZhong               = 7,    -- 役牌 中
        YiPaiFa                  = 8,    -- 役牌 发
        YiPaiBai                 = 9,    -- 役牌 白
        YiPaiQuan                = 10,   -- 役牌 圈风牌
        YiPaiMen                 = 11,   -- 役牌 门风牌
        YiBeiKou                 = 12,   -- 一杯口
        PingHe                   = 13,   -- 平和
        DuanYaoJiu               = 14,   -- 断幺九
        ShuangLiZhi              = 15,   -- 双立直
        DuiDuiHe                 = 16,   -- 对对和
        QiDuiZi                  = 17,   -- 七对子
        SanAnKe                  = 18,   -- 三暗刻
        SanGangZi                = 19,   -- 三杠子
        HuiYaoJiu                = 20,   -- 混幺九
        HuiQuanDaiYaoJiu         = 21,   -- 混全带幺九
        YiQiTongGuan             = 22,   -- 一气通贯
        SanSeTongShui            = 23,   -- 三色同顺
        XiaoSanYuan              = 24,   -- 小三元
        SanSeTongKe              = 25,   -- 三色同刻
        ChunQuanDaiYaoJiu        = 26,   -- 纯全带幺九
        HuiYiSe                  = 27,   -- 混一色
        ErBeiKou                 = 28,   -- 二杯口
        QingYiSe                 = 29,   -- 清一色
        LiuJuManGuan             = 30,   -- 流局满贯
        TianHe                   = 31,   -- 天和
        DiHe                     = 32,   -- 地和
        RenHe                    = 33,   -- 人和
        GuoShiWuShuang           = 34,   -- 国士无双
        GuoShiWuShuang13         = 35,   -- 国士无双13面
        JiuLianBaoDeng           = 36,   -- 九莲宝灯
        ChunaJiuLianBaoDeng      = 37,   -- 纯正九莲宝灯
        SiAnKe                   = 38,   -- 四暗刻
        SiAnKeDan                = 39,   -- 四暗刻单骑
        SiGangZi                 = 40,   -- 四杠子
        QingLaoTou               = 41,   -- 清老头
        ZiYiSe                   = 42,   -- 字一色
        DaSiXi                   = 43,   -- 大四喜
        XiaoSiXi                 = 44,   -- 小四喜
        DaSanYuan                = 45,   -- 大三元
        LvYiSe                   = 46,   -- 绿一色
        ChunLvYiSe               = 47,   -- 纯绿一色
        BaLianZhuang             = 48,   -- 八连
        QiBaoPai                 = 49,   -- 赤宝牌
        BaoPai                   = 50,   -- 宝牌
        LiBaoPai                 = 51,   -- 里宝牌
        Kailizhi                 = 52,   -- 开立直
        Kaishuanglizhi           = 53,   -- 开双立直
        Kaiyiman                 = 54,   -- 开立直役满
        PullNorth                = 55,   -- 拔北
        MenQingHe                = 98,   -- 门清自摸
        LiZHiHe                  = 99,   -- 立直和牌
        StageLiZhi               = 100,  -- 立直
        StageMenQingZiMO         = 101,  -- 门清自摸
        StageYiFa                = 102,  -- 一发
        StageLingShangKaihua     = 103,  -- 岭上开花
        StageHaiDiLaoYue         = 104,  -- 海底捞月
        StageHeDiLaoYu           = 105,  -- 河底捞鱼
        StageQiangGang           = 106,  -- 抢杠
        StageYiPaiZhong          = 107,  -- 役牌 中
        StageYiPaiFa             = 108,  -- 役牌 发
        StageYiPaiBai            = 109,  -- 役牌 白
        StageYiPaiQuan           = 110,  -- 役牌 圈风牌
        StageYiPaiMen            = 111,  -- 役牌 门风牌
        StageYiBeiKou            = 112,  -- 一杯口
        StagePingHe              = 113,  -- 平和
        StageDuanYaoJiu          = 114,  -- 断幺九
        StageShuangLiZhi         = 115,  -- 双立直
        StageDuiDuiHe            = 116,  -- 对对和
        StageQiDuiZi             = 117,  -- 七对子
        StageSanAnKe             = 118,  -- 三暗刻
        StageSanGangZi           = 119,  -- 三杠子
        StageHuiYaoJiu           = 120,  -- 混幺九
        StageHuiQuanDaiYaoJiu    = 121,  -- 混全带幺九
        StageYiQiTongGuan        = 122,  -- 一气通贯
        StageSanSeTongShui       = 123,  -- 三色同顺
        StageXiaoSanYuan         = 124,  -- 小三元
        StageSanSeTongKe         = 125,  -- 三色同刻
        StageChunQuanDaiYaoJiu   = 126,  -- 纯全带幺九
        StageHuiYiSe             = 127,  -- 混一色
        StageErBeiKou            = 128,  -- 二杯口
        StageQingYiSe            = 129,  -- 清一色
        StageLiuJuManGuan        = 130,  -- 流局满贯
        StageTianHe              = 131,  -- 天和
        StageDiHe                = 132,  -- 地和
        StageRenHe               = 133,  -- 人和
        StageGuoShiWuShuang      = 134,  -- 国士无双
        StageGuoShiWuShuang13    = 135,  -- 国士无双13面
        StageJiuLianBaoDeng      = 136,  -- 九莲宝灯
        StageChunaJiuLianBaoDeng = 137,  -- 纯正九莲宝灯
        StageSiAnKe              = 138,  -- 四暗刻
        StageSiAnKeDan           = 139,  -- 四暗刻单骑
        StageSiGangZi            = 140,  -- 四杠子
        StageQingLaoTou          = 141,  -- 清老头
        StageZiYiSe              = 142,  -- 字一色
        StageDaSiXi              = 143,  -- 大四喜
        StageXiaoSiXi            = 144,  -- 小四喜
        StageDaSanYuan           = 145,  -- 大三元
        StageLvYiSe              = 146,  -- 绿一色
        StageChunLvYiSe          = 147,  -- 纯绿一色
        StageBaLianZhuang        = 148,  -- 八连
        StageQiBaoPai            = 149,  -- 赤宝牌
        StageBaoPai              = 150,  -- 宝牌
        StageLiBaoPai            = 151,  -- 里宝牌
        StageKailizhi            = 152,  -- 开立直
        StageKaishuanglizhi      = 153,  -- 开双立直
        StageKaiyiman            = 154,  -- 开立直役满
        StagePullNorth           = 155,  -- 拔北
        He                       = 981,  -- 和牌
        ActionLizhi              = 982,  -- 立直
        ActionFuLouOrLizhi       = 983,  -- 立直或副露
        StageHuPoint             = 984,  -- 段位场累计胡牌点数
        StageFuLou               = 985,  -- 副露
        StagePoint5200           = 986,  -- 单次和牌5200点以上
        StageHe                  = 987,  -- 和牌
        StageContinueNotChong    = 988,  -- 连续不放統
        StageAllYiMan            = 989,  -- 段位场-所有役满
        StageUpYiMan             = 990,  -- 段位场-累计役满
        StageYiMan               = 991,  -- 段位场-役满
        StageZiMO                = 992,  -- 段位场-自摸
        StageChi                 = 993,  -- 段位场-荣和
        ZiMO                     = 994,  -- 自摸
        Chi                      = 995,  -- 荣和
        NotChong                 = 996,  -- 不放統
        HeMan                    = 997,  -- 满贯以上胡牌
        MenOrQuan                = 998,  -- 包含自风牌或者场风牌和牌
        SanYuan                  = 999,  -- 包含三元牌的和牌
        FourStageDongFeng        = 1000, -- 段位战四人玩法任意东风场对局
        FourStageDongNan         = 1001, -- 段位战四人玩法任意半庄场对局
        ThreeStageDongFeng       = 1002, -- 段位战三人玩法任意东风场对局
        ThreeStageDongNan        = 1003, -- 段位战三人玩法任意半庄场对局
        FourStageDongFengTop2    = 1004, -- 段位战四人玩法任意东风场取得顺位2或1的成绩
        FourStageDongNanTop2     = 1005, -- 段位战四人玩法任意半庄场取得顺位2或1的成绩
        ThreeStageDongFengTop2   = 1006, -- 段位战三人玩法任意东风场取得顺位2或1的成绩
        ThreeStageDongNanTop2    = 1007, -- 段位战三人玩法任意半庄场取得顺位2或1的成绩
        OfficialMatch            = 1008, -- 参加官方赛对局
        OfficialMatchTop1        = 1009, -- 大会战官方赛任意玩法取得冠军
        FourStageNo1             = 1010, -- 段位场中，四人麻将获得第1名
        FourStageNo2             = 1011, -- 段位场中，四人麻将获得第2名
        FourStageNo3             = 1012, -- 段位场中，四人麻将获得第3名
        FourStageNo4             = 1013, -- 段位场中，四人麻将获得第4名
        ThreeStageNo1            = 1014, -- 段位场中，三人麻将获得第1名
        ThreeStageNo2            = 1015, -- 段位场中，三人麻将获得第2名
        ThreeStageNo3            = 1016, -- 段位场中，三人麻将获得第3名
        DongStageNo1             = 1017, -- 段位场中，起家东方位获得第1名
        NanStageNo1              = 1018, -- 段位场中，起家南方位获得第1名
        XiStageNo1               = 1019, -- 段位场中，起家西方位获得第1名
        BeiStageNo1              = 1020, -- 段位场中，起家北方位获得第1名
        StageManGuan             = 1021, -- 段位场中，和出满贯
        StageTiaoMan             = 1022, -- 段位场中，和出跳满
        StageBeiMan              = 1023, -- 段位场中，和出倍满
        StageThreeBeiMan         = 1024, -- 段位场中，和出3倍满
        FourStage25000           = 1025, -- 段位场中，四人麻将终局点数25000点以上
        FourStage50000           = 1026, -- 段位场中，四人麻将终局点数50000点以上
        FourStage75000           = 1027, -- 段位场中，四人麻将终局点数75000点以上
        FourStage100000          = 1028, -- 段位场中，四人麻将终局点数100000点以上
        FriendMatch              = 1040, -- 完成友人场对局
        ThreeStage35000          = 1041, -- 段位场中，三人麻将终局点数35000点以上
        ThreeStage70000          = 1042, -- 段位场中，三人麻将终局点数70000点以上
        ThreeStage105000         = 1043, -- 段位场中，三人麻将终局点数105000点以上
        StageGame                = 1044, -- 段位场对局
        StageTop2                = 1045, -- 段位战任意场次取得顺位2或者1的成绩1次
        MatchGame                = 1046, -- 大会战对局
        Game                     = 1047, -- 任意对局
        ThreeGame                = 1048, -- 三麻玩法对局
        RoundChallenge           = 1049, -- 一局战
        StageToD3                = 1050, -- 段位(三麻或者四麻)达到D3
        StageToD2                = 1051, -- 段位(三麻或者四麻)达到D2
        StageToD1                = 1052, -- 段位(三麻或者四麻)达到D1
        StageToC2                = 1053, -- 段位(三麻或者四麻)达到C2
        StageToC1                = 1054, -- 段位(三麻或者四麻)达到C1
        StageToB2                = 1055, -- 段位(三麻或者四麻)达到B2
        StageToB1                = 1056, -- 段位(三麻或者四麻)达到B1
        StageToA2                = 1057, -- 段位(三麻或者四麻)达到A2
        StageToA1                = 1058, -- 段位(三麻或者四麻)达到A1
        LeisureGames1            = 1060, --休闲场-热门玩法对局
        LeisureGames2            = 1061, --休闲场-热门玩法对局

        FourStageTo1             = 1300, -- 段位四麻达到初段
        FourStageTo4             = 1301, -- 段位四麻达到四段
        FourStageTo7             = 1302, -- 段位四麻达到七段
        FourStageToLegend        = 1303, -- 段位四麻达到天下一番
        ThreeStageTo1            = 1304, -- 段位三麻达到初段
        ThreeStageTo4            = 1305, -- 段位三麻达到四段
        ThreeStageTo7            = 1306, -- 段位三麻达到七段
        ThreeStageToLegend       = 1307, -- 段位三麻达到天下一番
        FourStageContTop1        = 1308, -- 段位场中，四人麻将连续获得第1名
        FourStageContTop2        = 1309, -- 段位场中，四人麻将连续获得前2名
        ThreeStageContTop1       = 1310, -- 段位场中，三人麻将连续获得第1名
        ThreeStageContTop2       = 1311, -- 段位场中，三人麻将连续获得前2名
        FourStageTop2            = 1312, -- 段位场中，四人麻将获得前2名
        ThreeStageTop2           = 1313, -- 段位场中，三人麻将获得前2名

        StageHeOnceAllBaoPai4    = 1330, -- 段位场中,单次和牌时使用4个以上宝牌(含表里红拔北宝牌)
        StageHeOnceAllBaoPai8    = 1331, -- 段位场中,单次和牌时使用8个以上宝牌(含表里红拔北宝牌)
        StageHeOnceAllBaoPai12   = 1332, -- 段位场中,单次和牌时使用12个以上宝牌(含表里红拔北宝牌)
        StageHeOnceAllBaoPai13   = 1333, -- 段位场中,单次和牌时使用13个以上宝牌(含表里红拔北宝牌)
        StageHeAllBaoPai         = 1334, -- 段位场中,和牌时累计使用宝牌个数(含表里红拔北宝牌)
        StageKnockOut            = 1335, -- 段位场中，累计击飞人
        StageOnceKnockOut2       = 1336, -- 段位场中，一局同时击飞2名玩家
        StageShuangLiZhiChong    = 1337, -- 段位场中，双立直没有和牌且放铳
        StageTiedNo1             = 1338, -- 段位场中，终局点数并列第一，获得第一名
        StageAllFang1            = 1339, -- 段位场中，达到所有1番役种
        StageAllFang2            = 1340, -- 段位场中，达成所有2番役种
        StageAllFang3To6         = 1341, -- 段位场中，达成所有3-6番役种
        FourStageTurnTide        = 1342, -- 段位场中，四人麻将4位逆转为1位，且立刻终局

        OfficialDaily8Top1       = 1400, -- 大会战中，取得四麻8人比赛第1名1次
        OfficialDaily32Top1      = 1401, -- 大会战中，取得四麻32人比赛第1名1次
        OfficialDaily9Top1       = 1402, -- 大会战中，取得三麻9人比赛第1名1次
        OfficialDaily27Top1      = 1403, -- 大会战中，取得三麻27人比赛第1名1次
        OfficialDailyGame        = 1404, -- 参加 大会战·每日赛

        RoleFeed                 = 2001, -- 角色喂养
        RoleClick                = 2002, -- 角色互动
        RecycleItem              = 2003, -- 粉碎礼物
        ChangeRole               = 2004, -- 更换使用角色
        RoleIntroduce            = 2005, -- 点击角色介绍
        WatchGame                = 2006, -- 观战
        BookMark                 = 2007, -- 收藏牌谱
        WatchRank                = 2008, -- 查看排行榜
        FirstRoleFeed            = 2009, -- 角色喂养,首次向雀士赠送礼物
        ViewDrawContent          = 2010, -- 查看招募内容一览
        ViewDrawStore            = 2011, -- 查看招募商店
        ViewRoleArchive          = 2012, -- 查看雀士资料
        ViewRoleVertical         = 2013, -- 查看雀士立绘
        ViewFeatured             = 2014, -- 查看特别推荐
        ViewFeaturedStore        = 2015, -- 查看精选商店
        ViewShopWalfare          = 2016, -- 查看商城福利
        ViewCoinStore            = 2017, -- 查看猫币商店
        ViewStampStore           = 2018, -- 查看印章商店
        ViewTPStore              = 2019, -- 查看积分商店
        ViewOtherStore           = 2020, -- 查看杂货铺商店
        ViewMission              = 2021, -- 查看任务
        ViewMissionAward         = 2022, -- 任务奖励
        ViewCareerPage           = 2023, -- 查看生涯数据
        ViewStatsPage            = 2024, -- 查看个人数据
        ChangeFrame              = 2025, -- 更换头像框
        ChangeTitle              = 2026, -- 更换称号
        ViewAchievement          = 2027, -- 查看成就展厅
        SaveAchievement          = 2028, -- 保存印章编辑
        ViewBadge                = 2029, -- 查看印章收集
        ViewShopRoleFeed         = 2040, -- 查看角色喂养
        ViewFangPage             = 2041, -- 查看「番型役种」
        ViewCharsList            = 2042, -- 查看雀士列表
        ViewCharsOutfit          = 2043, -- 查看雀士造型
        ViewExchange             = 2044, -- 查看商城-兑换商店
        ChangeRoleName           = 2045, -- 雀士改名
        SteamActivityAward       = 2046, -- 领取Steam奖励
        ChangeTilesOrTableTop    = 2047, -- 更换「麻将桌布」或「牌背」
        ViewRoundChallenge       = 2048, -- 查看一局战
        ViewPlayrtInfo           = 2049, -- 查看其他玩家资料
        ViewMatchRule            = 2050, -- 查看大会战规则
        NewerGiftCode            = 2051, -- 新手兑换码
        FriendMatchCPUGame       = 2052, -- 与「友人房」CPU对局1
        AddFriend                = 2053, -- 添加好友1次
        AdjustHallRole           = 2054, --调整大厅角色
        CheckSelfProfile         = 2055, --查看自己资料
        ViewLexicon              = 2062,--查看日麻术语馆
        DangAnShiView            = 2064,--查看档案室
        ZhiQueView               = 2065,--进入一次智雀学院
        CheckRoleDangAn            = 2066,--查看任意一次雀士档案


        FeelValue100             = 2100, -- 任一角色好感达到100(等级1)
        FeelValue500             = 2101, -- 任一角色好感达到500(等级2)
        FeelValue1000            = 2102, -- 任一角色好感达到1000(等级3)
        FeelValue2000            = 2103, -- 任一角色好感达到2000(等级4)
        FeelValue5000            = 2104, -- 任一角色好感达到5000(等级5)
        DailyActiveNum50         = 2110, -- 每日任务活跃宝箱值(今日里程)达到50
        DailyActiveNum100        = 2111, -- 每日任务活跃宝箱值(今日里程)达到100
        DailyActiveNum150        = 2112, -- 每日任务活跃宝箱值(今日里程)达到150
        DailyActiveNum210        = 2113, -- 每日任务活跃宝箱值(今日里程)达到210
        ZhiQueSchoolLearn        = 2202, -- 智雀学校练习
        ZhiQueSchoolXiuXing      = 2203, --智雀学校修行
        ZhiQueSchoolDuizhanXiuXingJoin      = 2204, --参与任意一场智雀学校对战修行
        ViewNewAreaChapter1 = 2301, -- 观看新人专区-新手宝典第一章
        ViewNewAreaChapter2 = 2302, -- 观看新人专区-新手宝典第二章
        ViewNewAreaChapter3 = 2303, -- 观看新人专区-新手宝典第三章
        ViewNewAreaChapter4 = 2304, -- 观看新人专区-新手宝典第四章
        ViewNewAreaChapter5 = 2305, -- 观看新人专区-新手宝典第五章
        ViewNewAreaChapter6 = 2306, -- 观看新人专区-新手宝典第六章

        AIPaipuAnalys            = 2401, -- AI牌谱分析
        Login                    = 3000, -- 登录
        Recharge                 = 3001, -- 充值
        Share                    = 3002, -- 分享
        Draw                     = 3003, -- 抽卡
        ObtainRole               = 3004, -- 获取角色
        RoleAwaken               = 3005, -- 角色觉醒
        ReviewPaiPu              = 3006, -- 查看牌谱
        SendEmotion              = 3007, -- 使用表情包
        SendVoice                = 3008, -- 发送语音
        NewFriend                = 3009, -- 添加好友


        FirstLogin               = 3100, -- 首次登录游戏
        Sign                     = 3101, -- 累计签到
        ContSign                 = 3102, -- 连续签到
        FirstObtainSkin          = 3103, -- 首次获得造型(含觉醒造型)
        ObtainSkin               = 3104, -- 获得不同造型(含觉醒造型)
        FirstRoleAwaken          = 3105, -- 首次角色觉醒
        FirstObtainRole          = 3106, -- 首次招募雀士
        ChapterAnswer            = 3017, -- 章节问答
        BindEmail                = 3018, -- 绑定邮箱

        StoreCoinCost            = 4000, -- 金币消耗累计
        StoreOrderComplete       = 4001, -- 商城订单购买完成
        StoreDailyBonus          = 4002, -- 商城领取每日福利


        StoreBuyVip              = 4003, -- 激活月吉祥物1次
        StoreCoinBuy             = 4004, -- 在兑换商城-猫头鹰币商店购买1次
        StoreCoinRefresh         = 4005, -- 在兑换商城-猫头鹰币商店刷新1次
        StoreStampBuy            = 4006, -- 在兑换商城-印章商店购买1次
        StorePointsBuy           = 4007, -- 在兑换商城-比赛积分商店购买1次
        StoreSundryBuy           = 4008, -- 在兑换商城-杂货铺商店购买1次
        ObtainItem10002          = 4100, -- 累计获得猫币
        ObtainTitle              = 4600, -- 累计获得称号
        ObtainAchieve            = 4601, -- 累计获得成就/印章

        ObtainRole10003          = 5000, -- 获得雀士-東方凪
        ObtainRole10004          = 5001, -- 获得雀士-九鬼莲心
        ObtainRole10005          = 5002, -- 获得雀士-五十嵐紗子
        ObtainRole10006          = 5003, -- 获得雀士-天海汐月
        ObtainRole10007          = 5004, -- 获得雀士-五月女百合香
        ObtainRole10008          = 5005, -- 获得雀士-雅典娜
        ObtainRole10009          = 5006, -- 获得雀士-夏海真凛
        ObtainRole10010          = 5007, -- 获得雀士-深瀨愛麗絲
        ObtainRole10011          = 5008, -- 获得雀士-梅妮亞
        ObtainRole10012          = 5009, -- 获得雀士-AU.RO.RA
        ObtainRole10013          = 5010, -- 获得雀士-白羽飞鸟
        ObtainRole10014          = 5011, -- 获得雀士-原道雪
        ObtainRole10015          = 5012, -- 获得雀士-音无郁子
        ObtainRole10016          = 5013, -- 获得雀士-榎宫澪
        ObtainRole20001          = 5500, -- 获得雀士-雀丸
        ObtainRole20002          = 5501, -- 获得雀士-天宮健一
        ObtainRole20003          = 5502, -- 获得雀士-五月女直哉
        ObtainRole20004          = 5503, -- 获得雀士-不二一气

        RoleAwaken10001          = 6000, -- 觉醒雀士-一色清美
        RoleAwaken10002          = 6001, -- 觉醒雀士-三宅环奈
        RoleAwaken10003          = 6002, -- 觉醒雀士-東方凪
        RoleAwaken10004          = 6003, -- 觉醒雀士-九鬼莲心
        RoleAwaken10005          = 6004, -- 觉醒雀士-五十嵐紗子
        RoleAwaken10006          = 6005, -- 觉醒雀士-天海汐月
        RoleAwaken10007          = 6006, -- 觉醒雀士-五月女百合香
        RoleAwaken10008          = 6007, -- 觉醒雀士-雅典娜
        RoleAwaken10009          = 6008, -- 觉醒雀士-夏海真凛
        RoleAwaken10010          = 6009, -- 觉醒雀士-深瀨愛麗絲
        RoleAwaken10011          = 6010, -- 觉醒雀士-梅妮亞
        RoleAwaken10012          = 6011, -- 觉醒雀士-AU.RO.RA
        RoleAwaken10013          = 6012, -- 觉醒雀士-白羽飞鸟
        RoleAwaken10014          = 6013, -- 觉醒雀士-原道雪
        RoleAwaken10015          = 6014, -- 觉醒雀士-音无郁子
        RoleAwaken10016          = 6015, -- 觉醒雀士-榎宫澪
        RoleAwaken20001          = 6500, -- 觉醒雀士-雀丸
        RoleAwaken20002          = 6501, -- 觉醒雀士-天宮健一
        RoleAwaken20003          = 6502, -- 觉醒雀士-五月女直哉
        RoleAwaken20004          = 6503, -- 觉醒雀士-不二一气
    },


    BodyPartType = {
        Other      = 1,    --其他位置
        Head       = 2,    --頭部
        Chest      = 3,    --胸部
        Foot       = 4,    --腿
        Butterfly  = 5,    --蝴蝶
        Buttocks   = 6,    --臀部
        Mechanism  = 7,    --机制
        Mechanism2 = 8,    --机制2
        Skateboard = 9,    --冲浪板
        Motorcycle = 10,   --摩托
        Expand     = 11,   --其他区域
        Ext1       = 12,   --扩展1
        Ext2       = 13,   --扩展2
        Expand2    = 14,   --其他区域2
        Expand3    = 15,   --其他区域2
        Expand4    = 16,   --其他区域2
        
    },

    --交互等级
    InterLevel = {
        Expression = 1, --表情
        Action     = 2, --动作
        Mechanism  = 3, --机制
    },

    TipWhereType = {
        RoomSet = 1,
    },

    CarteComponentType = {
        Component1 = 100, --头像与头像框
        Component2 = 101,--昵称
        Component3 = 102,--UID
        Component4 = 201, --段位信息
        Component5 = 202, --展示雀士
        Component6 = 300,--活动时间
        Component7 = 301,--偏好模式
        Component8 = 302,--偏好役种
        Component9 = 303,--雀风
        Component10 = 304,--一言
    },

    ViolationAction = { --作弊行为
        Cheat        = 1,   -- 作弊
        PartnerCheat = 2,   -- 通牌
        OffendName   = 3,   -- 违规姓名
        OnHookOrQuit = 4,   -- 挂机/中途弃赛
        ViolationInfo = 5,   -- 违规信息
        TableInfo = 6,   -- 违规牌桌礼仪信息
        Other        = 100, -- 其他
    },

    --牌局结束，卡对对局的影响类型
    DirectiveEffectType = {
        None            = 0, --无影响
        NormalFan       = 1, --影响正常番
        NormalScore     = 2, --影响正常分
        LiuJuFan        = 3, --影响流局番
        LiuJuCloseFang  = 4, --流局关闭
        LiuJuCloseScore = 5, --流局关闭
    },

    --卡对卡的效果
    Card2CardEffectType = {
        Effect         = 1, --正常
        ToEffect       = 2, --立马生效
        ToEffectUnknow = 3, --未知（相当于陷阱）
    },

    --指令log类型
    DirectiveLogType = {
        Start   = 1,  --牌局开始
        OutCard = 2,  --出指令牌
        GEnd    = 3,  --游戏结束
    },

    --指令牌动画
    DirCardAnimType = {
        CardOut        = "Go_Base_Out",
        CardStart      = "Go_Start",
        CardReplace    = "Go_Replace",
        PreCardEnter   = "Go_PlayExpand",
        PreCardOut     = "Go_PlayExpand_ go_back",
        CardInfo       = "Go_Base_In",
        CardBackGroup  = "Go_PlayPutAway",
        CardGroupOpen  = "Go_ArcOpen",
        CardGroupClose = "Go_ArcClose",
        CardReplenish  = "Go_Replenish",
        CardBeBroken   = "Go_DisappearEffect"
    },

    DirBrokenType = {
        Normal = 1, --普通卡被破坏
        Trap   = 2, --陷阱卡被破坏
    },
    HeadState = {
        Acquired = 1, -- 已经获取
        using    = 2, -- 正在使用
        lock     = 3, -- 正在上锁
    },
    HeadType = {
        All      = 0, --全部
        Role     = 1, -- 雀士
        Cute     = 2, -- 萌版
    },
    ---@type BattlePassLevelAwardStatus
    BattlePassLevelAwardStatus = {
        Lock        = 0, --锁定，不可领取
        NotReceive  = 1, -- 未领取
        Receive     = 2, -- 已领取
    },
    ---@type BattlePassTaskType
    BattlePassTaskType = {
        Daily      = 1, --每日任务
        Weekly     = 2, --每周任务
        Common     = 3, --活动周期任务
    },
    ---@type BattlePassProductType
    BattlePassProductType = {
        Advanced    = 1, --进修
        Collection  = 2, --典藏
        Upgrade     = 3, --进修升级典藏
        Levelup     = 4, --等级提升
        CollectionwithGift     = 5, --购买典藏并加购礼包
        UpgradewithGift     = 6, --进修升级典藏并加购礼包
        ExtraGift     = 7, --单独购买加购礼包
    },
    ---@type CommonStory
    CommonStory = {
        Start    = 1,   --开始剧情
        End      = 2,   --通关剧情
    },

    --使用的皮肤连带绑定的角色
    Skin2HallBg = {
        [1000905] = {
            cover_bg = "homepage_1000905",
            cover_bg_list={"homepage_1000905"},
            inner_spine = nil,
        },
        [1001405] = {
            cover_bg = "homepage_1001405",
            cover_bg_list={"homepage_1001405"},
            inner_spine = "flower_1001405",
            binder_trigger = "mechanism",
        },
        [1002107] = {
            cover_bg = "homepage_1002107",
            cover_bg_list={"homepage_1002107"},
            inner_ui = "KoKuraURTvUI",
            binder_trigger = "mechanism",
        },
        [1002206] = {
            cover_bg = "homepage_1002206",
            cover_bg_list={"homepage_1002206","homepage_1002206_2"},
            inner_spine = "behindBg_1002206",
            inner_bg_front_spine = "frontBg_1002206",
            --binder_trigger = "mechanism",
        },
        [1003406] = {
            cover_bg = "homepage_1003406",
            cover_bg_list={"homepage_1003406"},
            inner_spine = nil,
        },
        [1005005] = {
            cover_bg = "homepage_1005005",
            cover_bg_list={"homepage_1005005","homepage_1005005_2"},
            inner_spine = "back_1005005",
            -- inner_bg_front_spine = "font_1005005",
        },
    },

    --特殊使用的皮肤在跳转进入匹配的情况下使用的点击效果
    --[[MatchingSkinHallBg = {
        [1003004] = {
            inner_ui = "FjSpbBgClickUI",
            binder_trigger = "mechanism",
        },
    },]]

    DRModType = {
        SuddenDeath = 1,--一旦玩家发生MISS，当场进入GAME OVER流程
        EarlyBird  = 2,--在麻将子出现后2拍内未击碎，系数会x0.5
        Hidden  = 3,--节奏点被隐藏起来
    },

    TransformerGameEndType = {
        GameOver = 1, -- 被动结束（血量为0或牌组数量小于5）
        GameClose = 2, -- 主动结束（玩家不想玩了）
        NextLevel = 3, -- 开启无尽模式（进入下一层）
    },

    --TransformerCard -----
    ---@class TransformerGameMode
    TransformerGameMode =
    {
        Normal 		= 0,	-- 有尽模式
        Endless 	= 1,	-- 无尽模式
    },

    -- Transformer麻将-地图节点类型
    ---@class TransformerMapNodeType
    TransformerMapNodeType=
    {
        Empty 		= 0,	-- 空白，起始点
        StartSkill 	= 1,	-- 开局技能卡事件
        Buff 		= 2,	-- 星球池事件
        Effect 		= 3,	-- 塔罗牌
        Rest 		= 4,	-- 休息事件
        NormalGame 	= 5,	-- 普通关卡
        EliteGame 	= 6,	-- 精英关卡
        BossGame 	= 7,	-- Boss关卡
    },

    -- Transformer麻将-地图节点状态
    ---@class TransformerMapNodeStatus
    TransformerMapNodeStatus=
    {
        NotArrive 		= 0,	-- 未到达
        Arrive 			= 1,	-- 已到达
        FinishBattle    = 2,	-- 已完成战斗
        FinishEvent 	= 3,	-- 已完成事件
        Leave 			= 4,	-- 已离开
    },

    -- Transformer麻将-地图行为类型
    ---@class TransformerMapActionType
    TransformerMapActionType=
    {
        Recover 		= 0,	-- 休息，恢复能量
        SkillUpgrade 	= 1,	-- 锻造，升级技能
    },

    -- Transformer麻将-地图行为类型
    ---@class TransformerGameTaskAction
    TransformerGameTaskAction=
    {
        Empty 					= 0,
        WangQingYiSe 			= 1,	-- 万子清一色和牌
        HeHasChiBao 			= 2,	-- 和牌包含x张以上的赤宝牌
        TuiBuDaoHe 				= 3,	-- 手牌全是推不倒和牌
        HeOnly456 				= 4,	-- 只包含456的数牌和牌
        HeTongHuaShun 			= 5,	-- 和出同花顺
        HeZhongMaMTE 			= 6,	-- 一次和牌中马≥x
        HeFeiHePai 				= 7,	-- 累计和出x种非和牌型
        WinBossWith2SameSkill 	= 8,	-- 持有两张相同的技能卡，击败任意boss
        HeYiFa 					= 9,	-- 和出一发
        LiZhiHe 				= 10,	-- 立直和牌x次
        HeContainYiZhong 		= 11,	-- 1次和牌包含x种役
    },

    -- Transformer麻将-玩家存档状态
    ---@class TransformerUserSaveStatus
    TransformerUserSaveStatus =
    {
        Normal 			= 0,	-- 正常
        BattleFailed 	= 1,	-- 战斗失败
    },

    -- Transformer麻将-玩家事件类型
    ---@class TransformerUserEventType
    TransformerUserEventType=
    {
        Empty 			= 0,
        Move 			= 1,	-- 前进
        GetBuff 		= 2,	-- 获得星球牌
        GetSkill		= 3, 	-- 获取技能卡
        UpgradeSkill	= 4, 	-- 升级技能卡
        DiscardSkill	= 5, 	-- 丢弃技能卡
        UseEffect   	= 6,	-- 使用塔罗牌
        Recover     	= 7,	-- 恢复能量
        Battle    		= 8,	-- 战斗
    },

    -- Transformer麻将-雀士技能种类
    ---@class TransformerRoleTalentType
    TransformerRoleTalentType =
    {
        Empty 					= 0,
        AddActionTimes 			= 1,	-- 一色清美-出牌次数+1
        RemoveZi				= 2, 	-- 三宅环奈-初始战斗牌组中，去除字牌
        RemoveSuo 				= 3, 	-- 夏海真凛-初始战斗牌组中，去除索子
        PushCardChangeType  	= 4, 	-- 五十岚纱子-打出的数牌会临时变成<某种花色>，每次出牌后花色会变化，某种花色包括：万、筒、索
        OneMoreRandTimes		= 5,	-- 九鬼莲心-增加1张摸牌（默认是10张摸牌）
        AddDiscardTimes 		= 6,	-- 东方凪-增加1次换牌机会
        Remove456				= 7, 	-- 白羽飞鸟-初始牌组没有456
        YiAndYiManCompound 		= 8, 	-- 天海汐月-役和役满可以复合计算
        PromoteMa 				= 9,	-- 不破真昼-提高摸牌中马的概率
        EffectUseAdd1			= 10, 	-- 小仓奏-每次使用麻将牌改造牌组时，可修改的麻将牌数量+1
        Add8Chi5Wang			= 11,	-- 五月女百合香-初始牌组增加8张红5万
        SkillPro				= 12, 	-- 萌木原葵-出现的技能卡均为加强卡
        BossFailRollback 		= 13, 	-- 冈部伦太郎-BOSS战时，如果摸牌没有和牌，或和牌但结算分数小于boss血量，可以选择回溯时间，重新摸牌（限1次）
        Push5RandEffect 		= 14, 	-- 牧濑红莉栖-直接出5张牌时，每张牌会临时变成以下随机1种特殊牌（红色蜡封、金色蜡封、连击牌）进行结算
        ResetEvent  			= 15, 	-- 椎名真由理-所有事件可重置1次
        Add4Wanshu 				= 16, 	-- 阿万音铃羽-初始牌组增加4张万能牌（万筒索字各1,1mps+东）
    },

    -- Transformer麻将-星球牌种类
    ---@class TransformerBuffType
    TransformerBuffType=
    {
        Empty 					= 0,
        LiZhiPointAdd			= 1,	-- 立直的点数增加x
        ShuangLiZhiPointAdd 	= 2, 	-- 双立直的点数增加x
        YiFaPointAdd 			= 3,	-- 一发的点数增加x
        HaiDiPointAdd			= 4, 	-- 河底捞鱼的点数增加x
        DuanYaoJiuPointAdd 		= 5,	-- 断幺九的点数增加x
        YiPaiPointAdd 			= 6, 	-- 役牌的点数增加x
        PingHePointAdd 			= 7, 	-- 平和的点数增加x
        RedCardAdd 				= 8, 	-- 红宝牌的点数增加x
        DuiDuiHePointAdd 		= 9, 	-- 对对和的点数增加x
        HunLaotouPointAdd 		= 10, 	-- 混老头的点数增加x
        HunQuanPointAdd 		= 11, 	-- 混全带幺九的点数增加x
        ChunQuanPointAdd 		= 12, 	-- 纯全带幺九的点数增加x
        HunYiSePointAdd 		= 13, 	-- 混一色的点数增加x
        QingYiSePointAdd 		= 14, 	-- 清一色的点数增加x
        YiManPointAdd 			= 15, 	-- 役满的点数增加x
        WuFanHePointAdd 		= 16,	-- 无番和的点数增加x
        LiangDuiPointAdd 		= 17,	-- 两对的点数增加x
        KeZiPointAdd 			= 18,	-- 刻子的点数增加x
        TongHuaShunPointAdd 	= 19,	-- 同花顺的点数增加x
        QuanZiPointAdd			= 20, 	-- 全字的点数增加x
        GangZiPointAdd			= 21, 	-- 杠子的点数增加x
        HePaiLevelAdd			= 22, 	-- 给所有本局和过的牌型提升x级
    },

    ---@class TransformerAwardEventType
    TransformerAwardEventType =
    {
        Empty 			= 0,	-- 空白
        Skill 			= 1,	-- 编程芯片事件
        Buff 			= 2,	-- 强化纳米事件
        EffectA 		= 3,	-- 序列软盘A
        EffectB 		= 4,	-- 序列软盘B
        Upgrade 		= 5,	-- 锻造
        Draw 			= 6,	-- 抽卡
    };

    -- Transformer麻将-塔罗牌种类
    ---@class TransformerEffectCardType
    TransformerEffectCardType=
    {
        Empty 					= 0,
        -- 序列软盘a
        ChangeWangSameNum		= 1,	-- 最多可以选择3张数牌，替换为相同数字的万子
        ChangeTongSameNum		= 2,	-- 最多可以选择3张数牌，替换为相同数字的筒子
        ChangeSuoSameNum		= 3,	-- 最多可以选择3张数牌，替换为相同数字的索子
        ChangeShuPaiRandType	= 4,	-- 最多可以选择5张数牌，替换为随机同一花色
        ChangeShuPaiRandNum		= 5,	-- 最多可以选择5张数牌，替换为随机同一大小
        SubCardsNum 			= 6,	-- 最多可以选择3张数牌，数字-1（原本数字为1，减1变为9）
        PlusCardsNum 			= 7,	-- 最多可以选择3张数牌，数字+1（原本数字为9，加1变为1）
        RandZiPai				= 8, 	-- 最多可以选择2张数牌，替换为随机字牌
        RandFengPai				= 9, 	-- 最可可以选择2张数牌，替换为随机风牌
        RandSanYuanPai			= 10, 	-- 最可可以选择2张数牌，替换为随机三元牌
        RemoveCardsFive			= 11, 	-- 最可可以选择5张牌，从牌组中移除
        RemoveCardsThree		= 12, 	-- 最可可以选择3张牌，从牌组中移除
        RemoveCardsTwo			= 13, 	-- 最可可以选择2张牌，从牌组中移除
        RemoveCardsOne			= 14, 	-- 最可可以选择1张牌，从牌组中移除
        CopyCard				= 15,	-- 最可可以选择1张牌，复制2份加入牌组中
        DestoryAndNewNumCards	= 16,	-- 最可可以选择1张牌，移除并生成3张随机强化效果数牌加入牌组中
        DestoryAndNewZiCards	= 17,	-- 最可可以选择1张牌，移除并生成3张随机强化效果字牌加入牌组中

        -- 序列软盘b
        AddRedFengLa			= 101,	-- 最多可以选择4张牌，强化为强化牌1
        AddGoldFengLa			= 102,	-- 最多可以选择2张牌，强化为强化牌2
        AddZhaDan				= 103,	-- 最多可以选择1张牌，强化为炸弹牌
        AddLianJi				= 104,	-- 最多可以选择1张牌，强化为连击牌
        AddWanShu				= 105,	-- 最多可以选择1张牌，强化为万数牌
        AddBiZhong				= 106,	-- 最多可以选择1张牌，强化为必中牌
        AddLucky				= 107,	-- 最多可以选择1张牌，强化为幸运牌
    },

    -- Transformer麻将-序列软盘动效
    ---@class TransformerEffectCardTweenType
    TransformerEffectCardTweenType =
    {
        Empty 			= 0,	-- 无动画
        Replace 		= 1,	-- 替换动画
        Sub 			= 2,	-- 数字-1动画
        Add   		    = 3,	-- 数字+1动画
        Remove 		    = 4,	-- 移除动画
        Copy 		    = 5,	-- 复制动画
        Random 			= 6,	-- 随机生成新牌动画
        Upgrade 		= 7,	-- 强化动画
    };

    -- Transformer麻将-战斗麻将牌不可重叠特效种类
    ---@class TransformerCardSingleEffectType
    TransformerCardSingleEffectType=
    {
        Empty 		= 0,
        RedFengLa	= 1,	-- 红色封蜡
        GoldFengLa	= 2,	-- 金色封蜡
        ZhaDan		= 3,	-- 炸弹
        WanShu		= 4,	-- 万能
        LianJi		= 5,	-- 连击
    },

    -- Transformer麻将-战斗麻将牌可重叠特效种类
    ---@class TransformerCardMultiEffectType
    TransformerCardMultiEffectType=
    {
        All	= 0,	-- 超级必中
        BiZhong	= 101,	-- 必中
        Lucky	= 102,	-- 幸运
    },

    -- Transformer麻将-技能种类
    ---@class TransformerSkillType
    TransformerSkillType=
    {
        Empty 						= 0,
        PaiChi2Suo					= 1,	-- 战斗开始时，配牌区域的x张数牌会永久变成索子
        PaiChi2Tong					= 2,	-- 战斗开始时，配牌区域的x张数牌会永久变成筒子
        PaiChi2Wang					= 3,	-- 战斗开始时，配牌区域的x张数牌会永久变成万子
        PaiChiMTEWangGroup			= 4,	-- 战斗开始时，配牌区域至少有x组万子组合
        PaiChiMTETongGroup			= 5,	-- 战斗开始时，配牌区域至少有x组筒子组合
        PaiChiMTESuoGroup			= 6,	-- 战斗开始时，配牌区域至少有x组索子组合
        WangPointMultiply			= 7,	-- 结算牌每有1张万子，每张分数乘x
        HunYiSe2QingYise			= 8,	-- 计分时混一色视为清一色
        PaiChiTransChi5				= 9,	-- 战斗开始时，配牌区域的x张普通5永久变成红5
        FirstChangeLteRemove19		= 10,	-- 第1次换牌时，如果不超过x张，永久移除其中的19牌
        CardNumBeiShu				= 11,	-- 当结算牌数字之和是x的倍数时，分数×2（东东东东东也算）
        PaiChiAllDuanYao			= 12,	-- 战斗开始时，配牌区域只会出现断幺牌
        PaiChiMust4Lian				= 13,	-- 战斗开始时，配牌区域一定出现4连形
        PaiChiGt6Group				= 14,	-- 战斗开始时，配牌区域至少有x组大于6的搭子
        PaiChiLt4Group				= 15,	-- 战斗开始时，配牌区域至少有x组小于4的搭子
        PaiChiRange46Group			= 16,	-- 战斗开始时，配牌区域至少有x组4~6的搭子
        TuiBuDaoMultiply			= 17,	-- 当结算牌均为推不倒牌时，每张分数乘x
        AllJiOrOuPointMultiply 		= 18,	-- 当结算牌全部都是奇数牌或全部都是偶数牌时，每张分数乘x
        All123Or789PointMultiply	= 19,	-- 当结算牌全部都是123或全部都是789的数牌时，每张分数乘x
        All456PointMultiply			= 20,	-- 当结算牌均为456的数牌时，每张分数乘x
        Ting3MaPromote				= 21,	-- 如果听牌有3种，一定会触发幸运环节
        ShunZiPingHe 				= 22,	-- 只要结算牌中包含顺子，都视为平和；每次获得平和星球牌时，额外获得张数+1
        ChangCard2RandZi 			= 23,	-- 战斗开始时，首次被换掉的牌，最多x张会变成随机字牌
        PaiChiZiPaiGroup			= 24,	-- 战斗开始时，配牌区域至少有x组字牌搭子
        ZiPointMultiply 			= 25,	-- 结算牌每有1张字牌，每张分数乘x
        FirstChangeRemoveDuanYao 	= 26,	-- 第1次换牌时，如果不超过x张，永久移除其中的断幺牌
        ZhongMaPlus 				= 27,	-- 中马加x倍
        Ting1IsMaAndMaPlus 			= 28,	-- 听牌只有1种时，一定会触发幸运环节, 增加x%幸运环节的倍率
        PromoteZhongMa 				= 29,	-- 提高中马的概率
        MoreMa 						= 30,	-- 额外翻x张马
        MaCalcRepeat 				= 31,	-- 特殊牌和星球牌失去效果(debuff)，但是中马会额外计算x次(buff)
        EffectRepeat 				= 32, 	-- 不会中马(直接不算中马或跳过中马阶段），但是每张特殊牌会额外计算x次
        FirstChangeAddEffect 		= 33, 	-- 第1次换牌时，随机1张换牌中的普通牌会变成强化牌
        EffectCardPointMultiply 	= 34, 	-- 最终分数×N（初始为100%，需实时变化），每打出1张强化牌分数+x%, 并移除其强化效果
        EffectBMoreOption			= 35,	-- 遇到序列软盘B事件，可以多选择x张选列软盘
        CopyEffectCard 				= 36, 	-- 计分的牌组如果包含（多张）强化牌，（每张）强化牌有x%概率被复制进牌组
        RandWangCardSingleEffect	= 37, 	-- 随机把配牌区域的<?万>变成强化牌x，每次技能生效后会变化
        RollTouZi 					= 38,	-- 投掷1个6面骰子，决定换牌次数（只会出现456）
        TriggerRightSkill 			= 39,	-- 触发右侧相邻技能卡的效果
        DestoryRandCopy 			= 40,	-- 丢弃这张技能卡，可以随机复制一张正在持有的技能卡（此时不会增加原有该张技能卡的层数和级数，而是共存）
        YiManPointMultiply			= 41,	-- 最终分数×N（初始为100%，需实时变化），每次和出役满时，分数永久+x%
        SettleAddPoint 				= 42, 	-- 持有技能卡期间，每次结算的牌型（役种、役满、非和牌型），永久加算x点（含本局关卡）
        YiFaIn5Round 				= 43,	-- 前5巡抽到的和牌都视为一发
        LiZhi2ShuangLiZhi 			= 44,	-- 立直变为双立直，初始分数为2000点，星球牌由+100改为+x，追溯已使用的立直星球牌次数
        YiZhongMulipty 				= 45,	-- 每种役只算1000分，每有一种役分数乘x（役不包括役满）
        BuffCardMoreOption 			= 46,	-- 遇到强化纳米事件，可以多选择x张强化纳米
        RandGteRandCardType			= 47,	-- 至少有x张抽牌为<%s花色>，每次出牌后会变化 <%s花色：包含万子/筒子/索子/字牌>
        AddActionTimes 				= 48,	-- 出牌次数+x
        RecoverActionTimes			= 49,	-- 出牌次数为0时如果未达到目标分数，出牌次数会回到x，只发动1次
        LessActionTimesMultipy 		= 50, 	-- 每损失1出牌次数，分数×x%

        -- 加强技能（部分加强技能只是基础技能改数值）
        Hun2ChunPro					= 108,	-- 混一色视为清一色，计分时混全视为纯全，混老头视为清老头
        PaiChiTransChi5Pro			= 109,	-- 战斗开始时，配牌区域的所有普通5永久变成红5
        FirstChangeLteRemove19Pro	= 110,	-- 第1次换牌时，如果不超过3张，永久移除其中的幺九牌
        PaiChiAllDuanYaoPro			= 112,	-- 战斗开始时，配牌区域只会出现断幺牌,每次换牌时，至少会出现1组断幺牌搭子
        PaiChiMustDuanYao4LianPro	= 113,	-- 战斗开始时，配牌区域一定出现断幺4连形
        PaiChiGt6GroupPro			= 114,	-- 战斗开始时，配牌区域至少有x组大于6的搭子,每次换牌时，至少会出现1组大于6的搭子
        PaiChiLt4GroupPro			= 115,	-- 战斗开始时，配牌区域至少有x组小于4的搭子, 每次换牌时，至少会出现1组小于4的搭子
        PaiChiRange46GroupPro		= 116,	-- 战斗开始时，配牌区域至少有x组4~6的搭子, 每次换牌时，至少会出现1组4~6的搭子
        Ting3MaPromotePro			= 121,	-- 如果听牌有3种，一定会触发幸运环节，触发的幸运牌容易更多
        ShunZiPingHePro 			= 122,	-- 只要结算牌中包含顺子，都视为平和；每次获得任意星球牌时，都可以额外获得1张平和星球牌
        Ting1IsMaAndMaPlusPro 		= 128,	-- 听牌只有1种时，一定会触发幸运环节, 增加x%幸运环节的倍率
        PromoteZhongMaPro 			= 129,	-- 更多地提高中马的概率
        ChangeAddEffectPro 			= 133, 	-- 每次换牌时，随机1张换牌中的普通牌会变成强化牌
        EffectBMoreOptionPro		= 135,	-- 遇到序列软盘B事件，可以多选择x张序列软盘，有50%概率再额外选择1张
        RollTouZiPro 				= 138,	-- 投掷1个6面骰子，决定换牌次数（只会出现456，更容易出现6）
        TriggerRightSkillPro 		= 139,	-- 触发右侧相邻技能卡的效果，有50%概率额外触发1次
        DestoryCopyPro 				= 140,	-- 丢弃这张技能卡，可以复制一张正在持有的指定技能卡（此时不会增加原有该张技能卡的层数和级数，而是共存）
        YiFaInAllRoundPro 			= 143,	-- 只要是和牌都视为一发
        AddActionChangeTimesPro		= 148,	-- 出牌次数+x，换牌次数+x
        RecoverActionTimesPro		= 149,	-- 出牌次数为0时如果未达到目标分数，出牌次数会回满，只发动1次
    },

    -- Transformer麻将-场地效果种类
    ---@class TransformerModeEffectType
    TransformerModeEffectType=
    {
        Empty 					    = 0,
        Most2HuCardTypeMul 			= 1,
        ContainWangMul 				= 2,
        ContainTongMul 				= 3,
        ContainSuoMul 				= 4,
        ContainZiMul 				= 5,
        ZhongMaMul 					= 6,
        MostNotLiZhiHuCardTypeMul 	= 7,
        TargetPointMul 				= 8,
        PaiChiProbInvisible 		= 9,
        PaiChiNumSub 				= 10,
        ChangeTimesSub 				= 11,
        SkillInvisible 				= 12,
        OneSkillInvalid 			= 13,
        FailCostAdd 				= 14,
        LuckyNumSub 				= 15,
        RandHuTypeSubLevel 			= 16,
        NotContainWangMul 			= 17,
        NotContainTongMul 			= 18,
        NotContainSuoMul 			= 19,
        NotContainZiMul 			= 20,
        NotContainShunZiMul 		= 21,
        NotContainKeZiMul 			= 22,
        EveryEffectCardMul 			= 23,
        EffectTriggerMul 			= 24,
        EffectCardInvalid 			= 25,
        CardTypeInvisible 			= 26,
        PaiChiAllInvisible 			= 27,
        EnergyLt50OnlyChangeTimes 	= 28,
        HuMostCardTypeSubEnergy 	= 29,
        FailCostDouble 				= 30,
        LuckyProbSub 				= 31,
        Most1HuCardTypeMul 			= 32,
        FeiHeCardTypePoint 			= 33,
        PaiChiNoChiBao 				= 34,
        LuckyProbMoreSub 			= 35,
        OnlyPush4Cards 				= 36,
    },

    -- Transformer麻将-结算牌型
    ---@class TransformerGameCardType
    TransformerGameCardType=
    {
        -- 普通役种
        LiZhi 					= 101,
        YiFa 					= 102,
        HeDiLaoYu 				= 103,
        DuanYaoJiu 				= 104,
        YiPai 					= 105,
        PingHe 					= 106,
        ChiBaoPai 				= 107,
        ShuangLiZhi 			= 108,
        DuiDuiHe 				= 109,
        HunLaoTou 				= 110,
        HunQuanDai 				= 111,
        ChunQuanDai 			= 112,
        HunYiSe 				= 113,
        QingYiSe 				= 114,

        -- 役满类型
        ZiYiSe 					= 201,
        LvYiSe 					= 202,
        HongYiDian 				= 203,
        QingLaoTou 				= 204,
        HongKongQue 			= 205,
        HeiYiSe 				= 206,

        -- 非和牌型
        WuFan 					= 301,
        LiangDui 				= 302,
        KeZi 					= 303,
        TongHuaShun 			= 304,
        QuanZi 					= 305,
        GangZi 					= 306,
        QuanZiLiangDui 			= 307,
        QuanZiKeZi 				= 308,
        QuanZiGangZi 			= 309,
    },

    -- Transformer麻将-战斗麻将牌种类
    ---@class TransformerBattleCardType
    TransformerBattleCardType=
    {
        Empty 	= 0,
        Tong	= 1,	-- 筒
        Suo		= 2,	-- 索
        Wang	= 3,	-- 万
        Zi		= 4,  	-- 字
    };


    -- Transformer麻将-战斗麻将牌字牌种类
    ---@class TransformerBattleZiCardType
    TransformerBattleZiCardType=
    {
        Dong	= 1,	-- 东
        Nan		= 2,	-- 南
        Xi		= 3,	-- 西
        Bei		= 4,  	-- 北
        Bai		= 5,  	-- 白
        Fa		= 6,  	-- 发
        Zhong	= 7,  	-- 中
    };

    -- Transformer麻将-战斗事件类型
    ---@class TransformerRoomEventType
    TransformerRoomEventType=
    {
        Empty 			= 0,
    };

    -- Transformer麻将-房间状态
    ---@class TransformerRoomStatus
    TransformerRoomStatus=
    {
        Empty 			= 0,
        GlobalInit 		= 1,	-- 全局初始化
        InitMatch 		= 2,	-- 初始化配牌
        ChooseOrDiscard = 3,	-- 选弃牌
        BaseSettle 		= 4,	-- 基础结算
        CardSettle 		= 5,	-- 麻将牌结算
        LuckySettle 	= 6,	-- 中马结算
        GlobalSettle 	= 7,	-- 全局结算
    };

    ---@class TransformerRoomUserAction
    TransformerRoomUserAction =
    {
        chooseCard          = 1,  -- 选牌
        diacardCard         = 2,  -- 弃牌
        revert              = 3,  -- 回溯
    };

    -- PopUpNotifyType
    ---@class PopUpNotifyType
    PopUpNotifyType=
    {
        StudyHeartBuyRec          = 1,  -- 求学之心购买推荐
    };

    ---意识图谱 log阶段
    ---@class TransformerRoomMatchStatus
    TransformerCardLogStage =
    {
        Start 			= 1,    --游戏开始
        MatchCards 		= 2,	-- 配牌
        DisCardCards 	= 3,	-- 换牌
        ChuPai          = 4,	-- 出牌
        ChouPai 		= 5,	-- 抽牌
        BaseSettle 		= 6,	-- 基础结算
        CardSettle 		= 7,	-- 麻将牌结算
        LuckySettle 	= 8,	-- 中马结算
        GlobalSettle 	= 9,	-- 全局结算
    };

    -- Transformer麻将-战斗事件类型
    ---@class TransformerCardEventType
    TransformerCardEventType =
    {
        RoleSkill = 0,
        OtherSkill = 1,
        SpecialCardEffect = 2,-- 特殊麻将牌
        LuckyCardList = 3,-- 所有中马麻将牌
        LuckyCardEffect = 4,-- 击中马麻将牌
        GlobalSettlemet = 5,-- 最终结算
    };
    --------------

    TransformerCardTipsType = {
        Event = 1,
        Card = 2,
        Yi = 3,
    },

    TransformerCardSkillStateType = {
        Active = 0, -- 正常状态
        Invalid = 1, -- 失效状态
        Disable = 2, -- 禁用状态
        Incompatible = 4, -- 不兼容状态
        Invisible = 8, -- 不可见状态
    };

    TransformerEventTriggerType = {
        BeforeSettle = 1, -- 阶段结算之前
        AfterSettle = 2, -- 结算结算之后
    };

    SgGameBuffType = {
        Type100 = 100, -- 电压不稳:机械爪左右移动的速度会在随机一段时间后，变为随机的一个值
        Type101 = 101, -- 急需润滑液:机械爪下抓速度减慢
        Type102 = 102, -- 重力不存在了:机械爪下抓速度严重减慢
        Type103 = 103, -- 引体向上:机械爪基础回缩速度减慢、各扭蛋重量加重。
        Type104 = 104, -- 重力又存在了:机械爪基础回缩速度严重减慢、各扭蛋重量加重。
        Type200 = 200, -- 1分钟:游戏初始时间、时间上限变为1分钟
        Type201 = 201, -- "质地精良":扭蛋的重量加重
        Type202 = 202, -- 黑心娃娃机:各扭蛋的稀有度进行调整（高稀有度的扭蛋更稀有）
        Type203 = 203, -- 时间紧迫:各扭蛋的时间奖励变小
        Type300 = 300, -- 情绪低落:各扭蛋的Fever奖励降低
        Type301 = 301, -- 阴晴不定:Fever持续时间降低
        Type302 = 302, -- 贤者时间:Fever结束后，5秒内无法重新累计Fever条
        Type900 = 900, -- 瞄准器:机械爪中线会有一个红线进行引导
        Type901 = 901, -- 易燃易爆炸:Fever条上限降低
        Type902 = 902, -- +1s:各扭蛋的时间奖励加成+1s
        Type903 = 903, -- 实诚:不会出现空扭蛋
    };

    TransformerUserLayerRecordStatusType = {
        Lock = 0, -- 未到达
        Currency = 1, -- 当前
        Finish = 2, -- 已通关
    };

    TransformerHandbookType = {
        Skill       = 1, -- 编程芯片
        Buff        = 2, -- 强化纳米
        Effect      = 3, -- 序列软盘
        ModeEffect  = 4, -- 场地效果
    };

    NameTagLayoutType = {
        Left       = 1,
        Mid        = 2,
        Right      = 3,
    };

    --登录相关背景，bgm
    LoginSrcDefine = {
        --LoginBgm    = "bgm_event_KJ_actmain",
        LoginBgm    = "bgm_login_default",
    },

    --觉醒自选礼包道具
    AwkenOptionalGiftItem = {
        12001, 12002, 12003, 12004, 12005, 12006,
    },

    --高级队长助手福利点数限制
    CustomerCondition = {
        MinRecharge = 3000,--最小福利点数
    },

    --1-全部、2-新手常见、3-麻将牌、4-对局相关、5-成绩计算、6-其他
    GlossaryType = {
        All = 1,    -- 全部
        NewComm = 2, -- 新手常见
        Mahjong = 3, --麻将牌
        GameAbout = 4, -- 对局相关
        Score = 5, -- 成绩计算
        Other = 6, -- 其他
    },

    DropMjGameType = {
        Normal  = 1, -- 普通模式
        Endless = 2, -- 无尽模式
    },

    LeisureGameType = {
        Collect = 1,
        Recommend = 2,
        Hot = 3,
        Casual = 4,
    },

    HallDiyDesignType = {
        Main = 1,
        Skin = 2,
        Role = 3,
        HallBgm = 4,
        HallBg = 5,
        HallEff = 6,
        ClickEff = 7,
    },

    PacManCellType = {
        None = 0, -- 空白区域
        Obstruct = 1, -- 障碍
        SmallPoint = 2, -- 小能量
        BigPoint = 3, -- 大能量
        StartPoint = 4, -- 玩家起始点
        Spawn = 5, -- 怪物出生点
        SpawnExit = 6, -- 怪物出生点出口
        Portal = 7, -- 传送门
    },

    PacManDirectionType = {
        None = 0,
        Left = 1,
        Up = 2,
        Right = 3,
        Down = 4,
    },

    PacManEnemyStateType = {
        Idle = 0, -- 待机（在出生点乱串的时候）
        Chase = 1, -- 追逐（追着玩家移动的时候）
        Fear = 2, -- 恐惧
        Cruel = 3, -- 激怒
        Death = 4, -- 死亡
    },

    PacManPlayerStateType = {
        Default = 0, -- 默认
        Cruel = 1, -- 激怒
        Death = 2, -- 死亡
        Invincibility = 3, -- 无敌
    },

    PacManEnemyType = {
        Red = 1,
        Pink = 2,
        Blue = 3,
        Orange = 4,
    },

    PacManScoreType = {
        SmallPoint = 1, -- 小豆子
        BigPoint = 2, -- 大豆子
        Enemy1 = 3, -- 第一只怪
        Enemy2 = 4, -- 第二只怪
        Enemy3 = 5, -- 第三只怪
        Enemy4 = 6, -- 第四只怪
        EnemyAll = 7, -- 吃完全部怪
        EnemyAward = 8, -- 奖励关卡的怪
        Award = 9, -- 通关奖励
    },

    SettingFromType = {
        Hall = 0,
        Matching = 1,
        Room = 2,
        Other = 3,
    },

    HelpFromType = {
        Hall = 0,
        Room = 1,
        Other = 2,
    },

    AwardStatus =
    {
        NotReceive = 0, --不可领取
        CanReceive = 1, --可以领取
        DoneReceive = 2,--已经领取
    },

    AK2PGameStage = {
        A = 1,
        B = 2,
    },

    AK2PPlayerStatus = {
        Attack = 1,
        Guard = 2,
    },

    DreamFoxPlotType =
    {
        End = -1, --大结局
        Normal = 1, --普通剧情
        Battle = 2,--战斗关卡
        Fire = 3,--灵火
    },

    DreamFoxPlotStatu =  --状态 -1 全黑 0 锁定 1 进行中，已解锁 2 已完成未领奖 3 已完成已领奖
    {
        Black = -1, --全黑
        Lock = 0, --锁定
        Doing = 1,--进行中，已解锁
        Done = 2,--已完成未领奖
        Rewarded = 3,--已完成已领奖 战斗关卡专用
    },

    GreatEvaluateType =
    {
        UpLevel = 1, --升段界面进来
        Draw = 2, --抽卡界面进来
        BigReward = 3,--大奖赛结算进来
        RankResult = 4,--段位赛结算进来
        FriendResult = 5,--友人房结算进来
        URDraw=6,--UR造型界面进来
        OneRoundFight =7,--一局战结算界面进来
        Awaken=8,--觉醒后回到养成界面
        ComeBack=9,--回归系统界面进来
        BleedMahjongYiman = 10, --怒涛战役满
        SeventeenYiman = 11, --十七步战役满
        StudyFullProficiency = 12, --自主修行满熟练度
        NewbiePromote = 13, --新手任务完成全部领奖后
        NewSkinRankWin = 14,    --使用新皮肤获得第一后
        BigFirst = 15,  --256人大奖赛冠军
        RankYimanFirst = 16,  --役满且第一
    },

    AKStoryStatusType = {
        Lock = 0,
        Unlock = 1,
        Done = 2,
    },

    AKStoryUnlockType = {
        Time = 1,
        Last = 2,
        Side = 3,
    },

    EastWestBattleTeam = {
        None = 0, -- 无
        East = 1, -- 东方 (红)
        West = 2, -- 西方 (蓝)
    },

    LanternQuizState = {
        NotStart = 0, -- 未开启
        Processing = 1, -- 进行中未答题
        Quizing = 2, -- 进行中答题中
        QuizEnd = 3, -- 答题完成
        End = 4, -- 已结束
    },
    LanternGroupUserState = {
        NotJoin = 0, -- 不可参加
        --ToApply = 1, -- 待邀请
        JoinGroup = 1, -- 已拼团
        GroupSuccess = 2, -- 已成团
        --HasAward = 4, -- 已领奖
    },

    QuestionType = {
        All = 0,
        RenShi = 1,
        HePai = 2,
        YiZhong = 3,
        FanShu = 4,
        FuShu = 5,
        DianShu = 6
    },

   CalculateFuType = {
        DiFu 				= 1,	--// 底符
        ZiMo 				= 2,	--// 自摸
        MenQingZong 		= 3,	--// 门清荣和
        ShunZi 				= 4,	--// 顺子
        YaoJiuMingKe 		= 5,	--// 幺九明刻
        YaoJiuAnKe 			= 6,	--// 幺九暗刻
        YaoJiuMingGang 		= 7,	--// 幺九明杠
        YaoJiuAnGang 		= 8,	--// 幺九暗杠
        ZhongZhangMingKe 	= 9,	--// 中张明刻
        ZhongZhangAnKe 		= 10,	--// 中张暗刻
        ZhongZhangMingGang 	= 11,	--// 中张明杠
        ZhongZhangAnGang 	= 12,	--// 中张暗杠
        ChangFengQueTou 	= 13,	--// 场风雀头
        ZiFengQueTou 		= 14,	--// 自风雀头
        LianFengQueTou 		= 15,	--// 连风雀头
        SanYuanPaiQueTou 	= 16,	--// 三元牌雀头
        Danqi 				= 17,	--// 单骑待牌
        kanZhang 			= 18,	--// 坎张待牌
        BianZhang 			= 19,	--// 边张待牌
        LiangMian 			= 20,	--// 两面待牌
        ShuangPeng 			= 21,	--// 双碰待牌
        NotQingPingRong     = 22,   --//非门清的平和型荣和
    },
    CardShowType = {

        Normal = 1,
        Back = 2,
        Horizontal = 3,
    },
    MatchBanType = {
        CreditSystemWarning = 1,   --信誉系统网络异常弹窗
    },

    FlappyBirdItemType = {
        None = 0,
        Score = 1,
        Sprint = 2,
        ObstacleUp = 3,
        ObstacleDown = 4,
        ObstacleUp2 = 5,
        ObstacleDown2 = 6,
    },
    --绑定了bgm的画廊
    BgmBindGallery = {
        Anni3 = 38014,
        Anni4 = 38018,
        Anni45 = 38022,
        KD = 38023,
    },
    --主界面返回特殊弹窗
    HallReturnPopType = {
        Sign = 1,
        CustomerWin = 2,
        NewUserGift = 3,
    },

    StarChatPageType = {
        AdPage      = 1,
        GroupPage   = 2,
        SpacePage   = 3,
        ChatMsgPage = 4,
        DynamicPage = 5,
        InfoPage    = 6,
        PrivatePage = 7,
        CollectPage = 8,
    },

    ResourceLoadType = {
        roleSpine = 1,
        roleAudio = 2,
        bagOutfit = 3,
        story = 4,
    },

    --Spine表情包使用场景类型
    EmoticonType = {
        RoleInfo = 1,
        Room = 2,
    },
}
