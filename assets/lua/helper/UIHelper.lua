--[[
    UI 入口
]]
UIHelper = {}
local M = UIHelper
local FunctionUtil = FunctionUtil

--UI层级
UILAYER = {
    UI_FISHCOMBAT = 0, --战斗层  鱼、子弹层
    UI_COMBAT = 1, --战斗特效需要在UI层的下面， 但是要在所有鱼特效上面
    OPERATE = 2, --操作层  捕鱼操作层，技能、房间任务、炮台roompanel等
    BOTTOM = 3, --底层   比操作层高，一般也不用
    DEFUALT = 4, --默认 一般用此层  普通功能层
    MIDLE = 5, --中层 弹窗类型    比功能层更高的弹窗层
    FX_MIDLE = 7, --中层 弹窗类型    比功能层更高的弹窗层
    TOP = 8, --顶层 二次弹窗类型  二次弹窗层
    NOTICE = 9, --最高层 通知、提示层 禁止其他UI出现
    FX_NOTICE = 10 --最高层 通知、提示层 禁止其他UI出现
}
UIViewDef = {
    SpecialPackKaiji = {viewName = "SpecialPackKaijiView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackKaijiPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameGuide = {viewName = "KJGameGuideView", viewPath = "UIView/KJGame", prefabName = "KJGameGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameRule = {viewName = "KJGameRuleView", viewPath = "UIView/KJGame", prefabName = "KJGameRulePanel", viewLayer = UILAYER.MIDLE},
    KJGamePop = {viewName = "KJGamePopView", viewPath = "UIView/KJGame", prefabName = "KJGamePopPanel", viewLayer = UILAYER.TOP},
    KJGameEnter = {viewName = "KJGameEnterView", viewPath = "UIView/KJGame", prefabName = "KJGameEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameFinalRank = {viewName = "KJGameFinalRankView", viewPath = "UIView/KJGame", prefabName = "KJGameFinalRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameReward = {viewName = "KJGameRewardView", viewPath = "UIView/KJGame", prefabName = "KJGameRewardPanel", viewLayer = UILAYER.TOP},
    KJGameRank = {viewName = "KJGameRankView", viewPath = "UIView/KJGame", prefabName = "KJGameRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameShop = {viewName = "KJGameShopView", viewPath = "UIView/KJGame", prefabName = "KJGameShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameBag = {viewName = "KJGameBagView", viewPath = "UIView/KJGame", prefabName = "KJGameBagPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameMain = {viewName = "KJGameMainView", viewPath = "UIView/KJGame", prefabName = "KJGameMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJGameTransition = {viewName = "KJGameTransitionView", viewPath = "UIView/KJGame", prefabName = "LoadingPanel", viewLayer = UILAYER.NOTICE, fullScreen = true, banEsc = true},
    KJGameCurrencySettlement = {viewName = "KJGameCurrencySettlementView", viewPath = "UIView/KJGame", prefabName = "KJGameCurrencySettlementPanel", viewLayer = UILAYER.DEFUALT},
    KJGameTableResult = {viewName = "KJGameTableResultView", viewPath = "UIView/KJGame", prefabName = "KJGameTableResultPanel", viewLayer = UILAYER.MIDLE},

    SpecialPackHyzSpS5 = {viewName = "SpecialPackHyzSpS5View", viewPath = "UIView/GiftPack", prefabName = "SpecialPackHyzSpS5Prefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackCasino = {viewName = "SpecialPackCasinoView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackCasinoPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDkshEff = {viewName = "SpecialPackDkshEffView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDkshEffPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecailPackLlx ={viewName = "SpecailPackLlxView", viewPath = "UIView/GiftPack", prefabName = "SpecailPackLlxPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecailPackQll = {viewName = "SpecailPackQllView", viewPath = "UIView/GiftPack", prefabName = "SpecailPackQllPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecailPackYn = {viewName = "SpecailPackYnView", viewPath = "UIView/GiftPack", prefabName = "SpecailPackYnPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecailPackMz = {viewName = "SpecailPackMzView", viewPath = "UIView/GiftPack", prefabName = "SpecailPackMzPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSzSpSwim = {viewName = "SpecialPackSzSpSwimView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSzSpSwimPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackNurseBjly = {viewName = "SpecialPackNurseBjlyView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackNurseBjlyPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackNurseCxl = {viewName = "SpecialPackNurseCxlView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackNurseCxlPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackNurseYxn = {viewName = "SpecialPackNurseYxnView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackNurseYxnPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongRoomSetting = {viewName = "MemoryMahjongRoomSettingView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongRoomSettingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongRoom = {viewName = "MemoryMahjongRoomView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongRoomPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongCreate = {viewName = "MemoryMahjongCreateView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongCreatePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    -- LoveCare
    LoveCareMain = {viewName = "LoveCareMainView", viewPath = "UIView/LoveCare", prefabName = "LoveCareMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LoveCareDiscount = {viewName = "LoveCareDiscountView", viewPath = "UIView/LoveCare", prefabName = "LoveCareDiscountPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LoveCareTask = {viewName = "LoveCareTaskView", viewPath = "UIView/LoveCare", prefabName = "LoveCareTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LoveCareShop = {viewName = "LoveCareShopView", viewPath = "UIView/LoveCare", prefabName = "LoveCareShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LoveCareRule = {viewName = "LoveCareRuleView", viewPath = "UIView/LoveCare", prefabName = "LoveCareRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LoveCareResult = {viewName = "LoveCareResultView", viewPath = "UIView/LoveCare", prefabName = "LoveCareResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongItemUse = {viewName = "MemoryMahjongItemUseView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongItemUsePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongGame = {viewName = "MemoryMahjongGameView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongGamePanel", viewLayer = UILAYER.OPERATE, fullScreen = true},
    MemoryMahjongRoundReady = {viewName = "MemoryMahjongRoundReadyView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongRoundReadyPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongRoundResult = {viewName = "MemoryMahjongRoundResultView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongRoundResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongRule = {viewName = "MemoryMahjongRuleView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongGuide = {viewName = "MemoryMahjongGuideView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongRank = {viewName = "MemoryMahjongRankView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongEnter = {viewName = "MemoryMahjongEnterView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryMahjongItemPop = {viewName = "MemoryMahjongItemPopView", viewPath = "UIView/MemoryMahjong", prefabName = "MemoryMahjongItemPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAnniXwn = {viewName = "SpecialPackAnniXwnView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAnniXwnPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAnniLll = {viewName = "SpecialPackAnniLllView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAnniLllPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAnniLqy = {viewName = "SpecialPackAnniLqyView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAnniLqyPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FarewelGardenPlot = {viewName = "FarewelGardenPlotView", viewPath = "UIView/FarewelGarden", prefabName = "FarewelGardenPlotPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FarewelGardenRule = {viewName = "FarewelGardenRuleView", viewPath = "UIView/FarewelGarden", prefabName = "FarewelGardenRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FarewelGardenTask = {viewName = "FarewelGardenTaskView", viewPath = "UIView/FarewelGarden", prefabName = "FarewelGardenTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FarewelGardenShop = {viewName = "FarewelGardenShopView", viewPath = "UIView/FarewelGarden", prefabName = "FarewelGardenShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FarewelGardenMain = {viewName = "FarewelGardenMainView", viewPath = "UIView/FarewelGarden", prefabName = "FarewelGardenMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawFourFiveChooseSkinOrRole = {viewName = "DrawFourFiveChooseSkinOrRoleView", viewPath = "UIView/DrawFourFiveSelect", prefabName = "DrawFourFiveChooseSkinOrRole", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawFourFiveSelectSkin = {viewName = "DrawFourFiveSelectSkinView", viewPath = "UIView/DrawFourFiveSelect", prefabName = "DrawFourFiveSelectSkinPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawFourFiveSelectedRuler = {viewName = "DrawFourFiveSelectedRulerView", viewPath = "UIView/DrawFourFiveSelect", prefabName = "DrawFourFiveSelectedRulerPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialFourFiveSelecedSkin = {viewName = "SpecialFourFiveSelecedSkinView", viewPath = "UIView/DrawFourFiveSelect", prefabName = "SpecialFourFiveSelecedSkinPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawFourFiveSelectedContent = {viewName = "DrawFourFiveSelectedContentView", viewPath = "UIView/Draw", prefabName = "DrawFourFiveSelectedContentPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialFourFiveSelecedCardPool = {viewName = "SpecialFourFiveSelecedCardPoolView", viewPath = "UIView/DrawFourFiveSelect", prefabName = "SpecialFourFiveSelecedCardPool", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawFourFiveSelect = {viewName = "DrawFourFiveSelectView", viewPath = "UIView/DrawFourFiveSelect", prefabName = "DrawFourFiveSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawFourFivethDoubleUPCardPool = {viewName = "DrawFourFivethDoubleUPCardPoolView", viewPath = "UIView/DrawFourFiveSelect", prefabName = "DrawFourFivethDoubleUPCardPool", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LuoQiYaTask = {viewName = "LuoQiYaTaskView", viewPath = "UIView/Role", prefabName = "LuoQiYaTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KaisiTask = {viewName = "KaisiTaskView", viewPath = "UIView/Role", prefabName = "KaisiTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSlfnSp = {viewName = "SpecialPackSlfnSpView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSlfnSpPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYhz = {viewName = "SpecialPackYhzView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYhzPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackQxSp = {viewName = "SpecialPackQxSpView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackQxSpPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    WendaoActRule = {viewName = "WendaoActRuleView", viewPath = "UIView/WendaoAct", prefabName = "WendaoActRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    WendaoResult = {viewName = "WendaoResultView", viewPath = "UIView/WendaoAct", prefabName = "WendaoResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    WendaoActDiscount = {viewName = "WendaoActDiscountView", viewPath = "UIView/WendaoAct", prefabName = "WendaoActDiscountPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    WendaoActTask = {viewName = "WendaoActTaskView", viewPath = "UIView/WendaoAct", prefabName = "WendaoActTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    WendaoActShop = {viewName = "WendaoActShopView", viewPath = "UIView/WendaoAct", prefabName = "WendaoActShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    WendaoActMain = {viewName = "WendaoActMainView", viewPath = "UIView/WendaoAct", prefabName = "WendaoActMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackCxlShining = {viewName = "SpecialPackCxlShiningView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackCxlShiningPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderS5ActMain = {viewName = "ShiningLadderS5ActMainView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderS5ActMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderS5ActrRule = {viewName = "ShiningLadderS5ActrRuleView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderS5ActrRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ClickEffectPreview = {viewName = "ClickEffectPreviewView", viewPath = "UIView/Preview", prefabName = "ClickEffectPreviewPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackPrisonBgm = {viewName = "SpecialPackPrisonBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackPrisonBgmPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackPrisonXwn = {viewName = "SpecialPackPrisonXwnView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackPrisonXwnPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackPrisonMny = {viewName = "SpecialPackPrisonMnyView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackPrisonMnyPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackPrisonMly = {viewName = "SpecialPackPrisonMlyView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackPrisonMlyPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpUpgradeGiftPop = {viewName = "SpUpgradeGiftPopView", viewPath = "UIView/GiftPack", prefabName = "SpUpgradeGiftPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PrisonResult = {viewName = "PrisonResultView", viewPath = "UIView/Activity/ActivityPrison", prefabName = "PrisonResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PrisonDiscount = {viewName = "PrisonDiscountView", viewPath = "UIView/Activity/ActivityPrison", prefabName = "PrisonDiscountPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PrisonMain = {viewName = "PrisonMainView", viewPath = "UIView/Activity/ActivityPrison", prefabName = "PrisonMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PrisonTask = {viewName = "PrisonTaskView", viewPath = "UIView/Activity/ActivityPrison", prefabName = "PrisonTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PrisonShop = {viewName = "PrisonShopView", viewPath = "UIView/Activity/ActivityPrison", prefabName = "PrisonShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PrisonRule = {viewName = "PrisonRuleView", viewPath = "UIView/Activity/ActivityPrison", prefabName = "PrisonRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackHeartJump = {viewName = "SpecialPackHeartJumpView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackHeartJump", viewLayer = UILAYER.MIDLE},
    SkinSPUpdateSelect = {viewName = "SkinSPUpdateSelectView", viewPath = "UIView/GiftPack", prefabName = "SkinSPUpdateSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkinSPUpdatePop = {viewName = "SkinSPUpdatePopView", viewPath = "UIView/GiftPack", prefabName = "SkinSPUpdatePopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackRylsSp = {viewName = "SpecialPackRylsSpView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackRylsSpPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    CommonStoryResourceLoading = {viewName = "CommonStoryResourceLoadingView", viewPath = "UIView/Common", prefabName = "CommonStoryResourceLoadingPanel", viewLayer = UILAYER.TOP, fullScreen = true},
    CommonResourceLoad = {viewName = "CommomResourceLoadView", viewPath = "UIView/Common", prefabName = "CommomResourceLoadPanel", viewLayer = UILAYER.TOP},	
    RecordChoose = {viewName = "RecordChooseView", viewPath = "UIView/Personal", prefabName = "RecordChoosePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LeisureTask = {viewName = "LeisureTaskView", viewPath = "UIView/LeisureGames", prefabName = "LeisureTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LeisureGamesGuide = {viewName = "LeisureGamesGuideView", viewPath = "UIView/LeisureGames", prefabName = "LeisureGamesGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LeisureStageUpgrade = {viewName = "LeisureStageUpgradeView", viewPath = "UIView/Common", prefabName = "LeisureStageUpgradePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDalKs = {viewName = "SpecialPackDalKsView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDalKsPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDalQl = {viewName = "SpecialPackDalQlView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDalQlPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDalSsx = {viewName = "SpecialPackDalSsxView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDalSsxPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDalZz = {viewName = "SpecialPackDalZzView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDalZzPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackKcyhGift = {viewName = "SpecialPackKcyhGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackKcyhGiftPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackBpmxGift = {viewName = "SpecialPackBpmxGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackBpmxGiftPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackHyzSpGift = {viewName = "SpecialPackHyzSpGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackHyzSpGiftPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAiLaSpGift = {viewName = "SpecialPackAiLaSpGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAiLaSpGiftPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSpaBgm = {viewName = "SpecialPackSpaBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSpaBgmPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackFyNewYear = {viewName = "SpecialPackFyNewYearView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackFyNewYearPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackJgNewYear = {viewName = "SpecialPackJgNewYearView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackJgNewYearPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    Anniversary4EndPic = {viewName = "Anniversary4EndPicView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4EndPicPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    Anniversary4Shop = {viewName = "Anniversary4ShopView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4ShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    Anniversary4Task = {viewName = "Anniversary4TaskView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4TaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    Anniversary4Rule = {viewName = "Anniversary4RuleView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4RulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    Anniversary4PlotList = {viewName = "Anniversary4PlotListView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4PlotListPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    Anniversary4Main = {viewName = "Anniversary4MainView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4MainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    Anniversary4Plot = {viewName = "Anniversary4PlotView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4PlotPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityNewbieRoleGiveAway = {viewName = "ActivityNewbieRoleGiveAwayView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "ActivityNewbieRoleGiveAway", viewLayer = UILAYER.MIDLE, fullScreen = true},
    NewbieRoleGiveAwayRule = {viewName = "NewbieRoleGiveAwayRuleView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "NewbieRoleGiveAwayRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    NewbieRoleGiveAwaySign = {viewName = "NewbieRoleGiveAwaySignView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "NewbieRoleGiveAwaySign", viewLayer = UILAYER.MIDLE, fullScreen = true},
    NewbieRoleGiveAwayExchangeShop = {viewName = "NewbieRoleGiveAwayExchangeShopView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "NewbieRoleGiveAwayExchangeShop", viewLayer = UILAYER.MIDLE, fullScreen = true},
    NewbieRoleGiveAwayEvents = {viewName = "NewbieRoleGiveAwayEventsView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "NewbieRoleGiveAwayEvents", viewLayer = UILAYER.MIDLE, fullScreen = true},
    NewbieRoleGiveAwayDraw = {viewName = "NewbieRoleGiveAwayDrawView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "NewbieRoleGiveAwayDraw", viewLayer = UILAYER.MIDLE, fullScreen = true},
    NewbieRoleGiveAwayMain = {viewName = "NewbieRoleGiveAwayMainView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "NewbieRoleGiveAwayMain", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityRoleExchange = {viewName = "ActivityRoleExchangeView", viewPath = "UIView/NewbieRoleGiveAway", prefabName = "DrawExchangePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BuPoMiXiaoTask = {viewName = "BuPoMiXiaoTaskView", viewPath = "UIView/Role", prefabName = "BuPoMiXiaoTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DALLinkageGuide = {viewName = "DALLinkageGuideView", viewPath = "UIView/DALLinkage", prefabName = "DALLinkageGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DALLinkageRule = {viewName = "DALLinkageRuleView", viewPath = "UIView/DALLinkage", prefabName = "DALLinkageRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DALLinkageShop = {viewName = "DALLinkageShopView", viewPath = "UIView/DALLinkage", prefabName = "DALLinkageShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DALLinkageTask = {viewName = "DALLinkageTaskView", viewPath = "UIView/DALLinkage", prefabName = "DALLinkageTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DALLinkageMain = {viewName = "DALLinkageMainView", viewPath = "UIView/DALLinkage", prefabName = "DALLinkageMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    --新手常驻问卷
    ActivityNewbieSurvey = {viewName = "ActivityNewbieSurveyView", viewPath = "UIView/Activity/Survey", prefabName = "ActivityNewbieSurveyPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    NewbieAreaMajhongUpgradeStarted = {viewName = "NewbieAreaMajhongUpgradeStartedView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaMajhongUpgradeStarted", viewLayer = UILAYER.MIDLE, fullScreen = false},
    NewbieAreaLearning = {viewName = "NewbieAreaLearningView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaLearningPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    NewbieAreaMajhongUpgrageMain = {viewName = "NewbieAreaMajhongUpgrageMainView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaMajhongUpgrageMain", viewLayer = UILAYER.DEFUALT, fullScreen = true},
    NewbieAreaMain = {viewName = "NewbieAreaMainView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaMain", viewLayer = UILAYER.DEFUALT, fullScreen = true},
    SpecialPackYZSP = {viewName = "SpecialPackYZSPView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYZSPPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackLoveBgm = {viewName = "SpecialPackLoveBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackLoveBgmPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYWSP = {viewName = "SpecialPackYWSPView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYWSPPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DesignSelectBox = {viewName = "DesignSelectBoxView", viewPath = "UIView/Bagpack", prefabName = "DesignSelectBoxPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MuseDashRank = {viewName = "MuseDashRankView", viewPath = "UIView/MuseDash", prefabName = "MuseDashRank", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackWY = {viewName = "SpecialPackWYView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackWYPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSY = {viewName = "SpecialPackSYView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSYPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSJ = {viewName = "SpecialPackSJView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSJPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackEN = {viewName = "SpecialPackENView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackENPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYH = {viewName = "SpecialPackYHView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYHPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLinkageEnd = {viewName = "GHLinkageEndView", viewPath = "UIView/GHLinkageSign", prefabName = "GHLinkageEndPanel", viewLayer = UILAYER.MIDLE},
    GHLinkageShare = {viewName = "GHLinkageShareView", viewPath = "UIView/GHLinkageSign", prefabName = "GHLinkageSharePanel", viewLayer = UILAYER.MIDLE},
    GHLinkageSign = {viewName = "GHLinkageSignView", viewPath = "UIView/GHLinkageSign", prefabName = "GHLinkageSignPanel", viewLayer = UILAYER.MIDLE},
    KDLinkageShare = {viewName = "KDLinkageShareView", viewPath = "UIView/KDLinkageSign", prefabName = "KDLinkageSharePanel", viewLayer = UILAYER.MIDLE},
    KDLinkageSign = {viewName = "KDLinkageSignView", viewPath = "UIView/KDLinkageSign", prefabName = "KDLinkageSignPanel", viewLayer = UILAYER.MIDLE},

    ShiningLadderPrompt = {viewName = "ShiningLadderPromptView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderPromptPanel", viewLayer = UILAYER.TOP},
    ResplendentLadderPrompt = {viewName = "ResplendentLadderPromptView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderPromptPanel", viewLayer = UILAYER.TOP},
    GHPoolSelect = {viewName = "GHPoolSelectView", viewPath = "UIView/Draw", prefabName = "GHPoolSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHPoolPop = {viewName = "GHPoolPopView", viewPath = "UIView/Draw", prefabName = "GHPoolPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MuseDashMain = {viewName = "MuseDashMainView", viewPath = "UIView/MuseDash", prefabName = "MuseDashMain", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MuseDashResult = {viewName = "MuseDashResultView", viewPath = "UIView/MuseDash", prefabName = "MuseDashResult", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MuseDashSetting = {viewName = "MuseDashSettingView", viewPath = "UIView/MuseDash", prefabName = "MuseDashSetting", viewLayer = UILAYER.MIDLE},
    MuseDashPause = {viewName = "MuseDashPauseView", viewPath = "UIView/MuseDash", prefabName = "MuseDashPause", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MuseDashHelp = {viewName = "MuseDashHelpView", viewPath = "UIView/MuseDash", prefabName = "MuseDashHelp", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RhymesNightMain = {viewName = "RhymesNightMainView", viewPath = "UIView/Activity/RhymesNight", prefabName = "RhymesNightMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RhymesNightDiscount = {viewName = "RhymesNightDiscountView", viewPath = "UIView/Activity/RhymesNight", prefabName = "RhymesNightDiscountPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RhymesNightResult = {viewName = "RhymesNightResultView", viewPath = "UIView/Activity/RhymesNight", prefabName = "RhymesNightResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RhymesNightRule = {viewName = "RhymesNightRuleView", viewPath = "UIView/Activity/RhymesNight", prefabName = "RhymesNightRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RhymesNightShop = {viewName = "RhymesNightShopView", viewPath = "UIView/Activity/RhymesNight", prefabName = "RhymesNightShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RhymesNightTask = {viewName = "RhymesNightTaskView", viewPath = "UIView/Activity/RhymesNight", prefabName = "RhymesNightTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    SpecialPackHalloweenSlfn = {viewName = "SpecialPackHalloweenSlfnView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackHalloweenSlfnPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackHalloweenLll = {viewName = "SpecialPackHalloweenLllView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackHalloweenLllPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BuPoURGame = {viewName = "BuPoURGameView", viewPath = "UIView/SkinGame/BuPo", prefabName = "BuPoURGamePanel", viewLayer = UILAYER.MIDLE},
    ActivityBuPoDrawTip = {viewName = "ActivityBuPoDrawTipView", viewPath = "UIView/BuPoDraw", prefabName = "ActivityBuPoDrawTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityBuPoDrawProbability = {viewName = "ActivityBuPoDrawProbabilityView", viewPath = "UIView/BuPoDraw", prefabName = "ActivityBuPoDrawProbabilityPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawSelfSelectedContent = {viewName = "DrawSelfSelectedContentView", viewPath = "UIView/Draw", prefabName = "DrawSelfSelectedContentPanel", viewLayer = UILAYER.MIDLE},
    DrawNewbieCompensate = {viewName = "DrawNewbieCompensateView", viewPath = "UIView/Draw", prefabName = "DrawNewbieCompensatePanel", viewLayer = UILAYER.TOP},
    DrawNewbieSelfSelectedRuler = {viewName = "DrawNewbieSelfSelectedRulerView", viewPath = "UIView/Draw", prefabName = "DrawNewbieSelfSelectedRulerPanel", viewLayer = UILAYER.TOP},
    SpecialPackSelfSelecedSkin = {viewName = "SpecialPackSelfSelecedSkinView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSelfSelecedSkinPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSelfSelecedCardPool = {viewName = "SpecialPackSelfSelecedCardPoolView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSelfSelecedCardPool", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawNewbieSkinSelect = {viewName = "DrawNewbieSkinSelectView", viewPath = "UIView/Draw", prefabName = "DrawNewbieSkinSelectPanel", viewLayer = UILAYER.TOP},
    DrawNewbieRoleSelect = {viewName = "DrawNewbieRoleSelectView", viewPath = "UIView/Draw", prefabName = "DrawNewbieRoleSelectPanel", viewLayer = UILAYER.TOP},
    DrawNewbieSelfSelectedCardPool = {viewName = "DrawNewbieSelfSelectedCardPoolView", viewPath = "UIView/Draw", prefabName = "DrawNewbieSelfSelectedCardPool", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawNewbieSelfSelectedRole = {viewName = "DrawNewbieSelfSelectedRoleView", viewPath = "UIView/Draw", prefabName = "DrawNewbieSelfSelectedRole", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DrawNewbieSelfSelectedDraw = {viewName = "DrawNewbieSelfSelectedDrawView", viewPath = "UIView/Draw", prefabName = "DrawNewbieSelfSelectedDraw", viewLayer = UILAYER.MIDLE, fullScreen = true},
    HallDiyTimeSet = {viewName = "HallDiyTimeSetView", viewPath = "UIView/HallDiyDesign", prefabName = "HallDiyTimeSetPanel", viewLayer = UILAYER.TOP, fullScreen = true},
    SpecialPackBunnyBgm = {viewName = "SpecialPackBunnyBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackBunnyBgmPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackBunnyArx = {viewName = "SpecialPackBunnyArxView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackBunnyArxPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackBunnyCxl = {viewName = "SpecialPackBunnyCxlView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackBunnyCxlPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingBack = {viewName = "BartendingBackView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingBackPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingGameBag = {viewName = "BartendingGameBagView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingGameBagPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingGameMain = {viewName = "BartendingGameMainView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingGameMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingGame = {viewName = "BartendingGameView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingGuide = {viewName = "BartendingGuideView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingMain = {viewName = "BartendingMainView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingReward = {viewName = "BartendingRewardView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingRewardPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingRule = {viewName = "BartendingRuleView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingShop = {viewName = "BartendingShopView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BartendingTask = {viewName = "BartendingTaskView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisRewardRule = {viewName = "GHLycorisRewardRuleView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisRewardRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisBlindBox = {viewName = "GHLycorisBlindBoxView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisBlindBoxPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisBlindBoxPop = {viewName = "GHLycorisBlindBoxPopView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisBlindBoxPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisBack = {viewName = "GHLycorisBackView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisBackPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisRule = {viewName = "GHLycorisRuleView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisGuide = {viewName = "GHLycorisGuideView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisTask = {viewName = "GHLycorisTaskView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GHLycorisMain = {viewName = "GHLycorisMainView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackExoticBYFN = {viewName = "SpecialPackExoticBYFNView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackExoticBYFN", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackExoticXGL = {viewName = "SpecialPackExoticXGLView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackExoticXGL", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackExoticAL = {viewName = "SpecialPackExoticALView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackExoticAL", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkinUnLock = {viewName = "SkinUnLockView", viewPath = "UIView/Role", prefabName = "SkinUnLockPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FantasyNightTask = {viewName = "FantasyNightTaskView", viewPath = "UIView/Activity/ActivityFantasyNight", prefabName = "FantasyNightTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FantasyNightShop = {viewName = "FantasyNightShopView", viewPath = "UIView/Activity/ActivityFantasyNight", prefabName = "FantasyNightShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FantasyNightRule = {viewName = "FantasyNightRuleView", viewPath = "UIView/Activity/ActivityFantasyNight", prefabName = "FantasyNightRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FantasyNightResult = {viewName = "FantasyNightResultView", viewPath = "UIView/Activity/ActivityFantasyNight", prefabName = "FantasyNightResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FantasyNightMain = {viewName = "FantasyNightMainView", viewPath = "UIView/Activity/ActivityFantasyNight", prefabName = "FantasyNightMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FantasyNightDiscount = {viewName = "FantasyNightDiscountView", viewPath = "UIView/Activity/ActivityFantasyNight", prefabName = "FantasyNightDiscountPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSummerBeach = {viewName = "SpecialPackSummerBeachView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSummerBeachPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackWeiLeSwim = {viewName = "SpecialPackWeiLeSwimView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackWeiLeSwimPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYangCaiSwim = {viewName = "SpecialPackYangCaiSwimView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYangCaiSwimPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYinSwim = {viewName = "SpecialPackYinSwimView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYinSwimPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    WeiLeTask = {viewName = "WeiLeTaskView", viewPath = "UIView/Role", prefabName = "WeiLeTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    VamFrameSet = {viewName = "VamFrameSetView", viewPath = "UIView/Role", prefabName = "VamFrameSetPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SignPop = {viewName = "SignPopView", viewPath = "UIView/UIView/Activity", prefabName = "SignPopPanel", viewLayer = UILAYER.MIDLE},
    ActivityURDrawMain = {viewName = "ActivityURDrawMainView", viewPath = "UIView/Activity/ClothDrawNew", prefabName = "ActivityURDrawMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RoleSortSearch = {viewName = "RoleSortSearchView", viewPath = "UIView/RoleSort", prefabName = "RoleSortSearchPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    RoleSort = {viewName = "RoleSortView", viewPath = "UIView/RoleSort", prefabName = "RoleSortPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    OVLinkageEnd = {viewName = "OVLinkageEndView", viewPath = "UIView/OVLinkageSign", prefabName = "OVLinkageEndPanel", viewLayer = UILAYER.MIDLE},
    OVLinkageShare = {viewName = "OVLinkageShareView", viewPath = "UIView/OVLinkageSign", prefabName = "OVLinkageSharePanel", viewLayer = UILAYER.MIDLE},
    OVLinkageSign = {viewName = "OVLinkageSignView", viewPath = "UIView/OVLinkageSign", prefabName = "OVLinkageSignPanel", viewLayer = UILAYER.MIDLE},
    SpecialPackOvBgm = {viewName = "SpecialPackOvBgmView", viewPath = "UIView/GiftPack/SpecialPackOvBgm", prefabName = "SpecialPackOvBgm", viewLayer = UILAYER.MIDLE},
    SpecialPackOvAnzi = {viewName = "SpecialPackOvAnziView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackOvAnziPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackOvNablaer = {viewName = "SpecialPackOvNablaerView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackOvNablaerPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackOvXatier = {viewName = "SpecialPackOvXatierView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackOvXatierPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackOvYaber = {viewName = "SpecialPackOvYaberView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackOvYaberPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackOLSenliuge = {viewName = "SpecialPackOLSenliugeView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackOLSenliugePrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackOLLuoleilai = {viewName = "SpecialPackOLLuoleilaiView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackOLLuoleilaiPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackOLFengjian = {viewName = "SpecialPackOLFengjianView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackOLFengjianPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityWorkPlaceResult = {viewName = "ActivityWorkPlaceResultView", viewPath = "UIView/Activity/ActivityWorkPlace", prefabName = "ActivityWorkPlaceResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityWorkPlaceRule = {viewName = "ActivityWorkPlaceRuleView", viewPath = "UIView/Activity/ActivityWorkPlace", prefabName = "ActivityWorkPlaceRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityWorkPlaceMain = {viewName = "ActivityWorkPlaceMainView", viewPath = "UIView/Activity/ActivityWorkPlace", prefabName = "ActivityWorkPlaceMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityWorkPlaceShop = {viewName = "ActivityWorkPlaceShopView", viewPath = "UIView/Activity/ActivityWorkPlace", prefabName = "ActivityWorkPlaceShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityWorkPlaceTask = {viewName = "ActivityWorkPlaceTaskView", viewPath = "UIView/Activity/ActivityWorkPlace", prefabName = "ActivityWorkPlaceTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityWorkPlaceDiscount = {viewName = "ActivityWorkPlaceDiscountView", viewPath = "UIView/Activity/ActivityWorkPlace", prefabName = "ActivityWorkPlaceDiscountPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KoKuraURGame = {viewName = "KoKuraURGameView", viewPath = "UIView/SkinGame/Xcz", prefabName = "KoKuraURGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KoKuraURChange = {viewName = "KoKuraURChangeView", viewPath = "UIView/SkinGame/Xcz", prefabName = "KoKuraURChangePanel", viewLayer = UILAYER.MIDLE},
    SpecialPackFeiYue = {viewName = "SpecialPackFeiYueView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackFeiYuePrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYin = {viewName = "SpecialPackYinView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYinPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAlsSpGift = {viewName = "SpecialPackAlsSpGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAlsSpGiftPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    CreditSystemPop = {viewName = "CreditSystemPopView", viewPath = "UIView/CreditSystem", prefabName = "CreditSystemPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AccountAIban = {viewName = "AccountAIbanView", viewPath = "UIView/CreditSystem", prefabName = "AccountAIbanPanel", viewLayer = UILAYER.MIDLE},
    HallEffectPreview = {viewName = "HallEffectPreviewView", viewPath = "UIView/Preview", prefabName = "HallEffectPreviewPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpringSportRuleRule = {viewName = "SpringSportRuleRuleView", viewPath = "UIView/Activity/ActivitySpringSport", prefabName = "SpringSportRuleRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpringSportMain = {viewName = "SpringSportMainView", viewPath = "UIView/Activity/ActivitySpringSport", prefabName = "SpringSportMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAurosp = {viewName = "SpecialPackAurospView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAurospPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAKScene = {viewName = "SpecialPackAKSceneView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAKScene", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityLanternShare = {viewName = "ActivityLanternShareView", viewPath = "UIView/Activity/ActivityLantern", prefabName = "ActivityLanternSharePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityLanternInvite = {viewName = "ActivityLanternInviteView", viewPath = "UIView/Activity/ActivityLantern", prefabName = "ActivityLanternInvitePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityLanternRule = {viewName = "ActivityLanternRuleView", viewPath = "UIView/Activity/ActivityLantern", prefabName = "ActivityLanternRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityLantern = {viewName = "ActivityLanternView", viewPath = "UIView/Activity/ActivityLantern", prefabName = "ActivityLanternPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityOneRoundFightActivityHelp = {viewName = "ActivityOneRoundFightActivityHelpView", viewPath = "UIView/OneRoundFight", prefabName = "ActivityOneRoundFightActivityHelpPanel", viewLayer = UILAYER.MIDLE},
    SpecialPackBuPoSP = {viewName = "SpecialPackBuPoSPView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackBuPoSPPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYuanTian = {viewName = "SpecialPackYuanTianView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYuanTianPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackTianGui = {viewName = "SpecialPackTianGuiView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackTianGuiPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackJiuSi = {viewName = "SpecialPackJiuSiView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackJiuSiPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackChiMu = {viewName = "SpecialPackChiMuView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackChiMuPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AKSignEnd = {viewName = "AKSignEndView", viewPath = "UIView/AKSign", prefabName = "AKSignEndPanel", viewLayer = UILAYER.MIDLE},
    AKSignShare = {viewName = "AKSignShareView", viewPath = "UIView/AKSign", prefabName = "AKSignSharePanel", viewLayer = UILAYER.MIDLE},
    AKLinkageSign = {viewName = "AKLinkageSignView", viewPath = "UIView/AKSign", prefabName = "AKLinkageSignPanel", viewLayer = UILAYER.MIDLE},
    SpecialPackLotus = {viewName = "SpecialPackLotusView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackLotusPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackHuWuYuBgm = {viewName = "SpecialPackHuWuYuBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackHuWuYu", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackShuangZiYePang = {viewName = "SpecialPackShuangZiYePangView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackShuangZiYePangPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackRuYueXiaYing = {viewName = "SpecialPackRuYueXiaYingView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackRuYueXiaYingPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackMengMuXiuJingHua = {viewName = "SpecialPackMengMuXiuJingHuaView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackMengMuXiuJingHuaPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackAiErQian = {viewName = "SpecialPackAiErQianView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackAiErQianPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    HallDiyDesignGuideGame = {viewName = "HallDiyDesignGuideGameView", viewPath = "UIView/HallDiyDesign", prefabName = "HallDiyDesignGuideGamePanel", viewLayer = UILAYER.NOTICE},
    DreamFoxEndPic = {viewName = "DreamFoxEndPicView", viewPath = "UIView/DreamFox", prefabName = "DreamFoxEndPicPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DreamFoxPlot = {viewName = "DreamFoxPlotView", viewPath = "UIView/DreamFox", prefabName = "DreamFoxPlotPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DreamFoxTips = {viewName = "DreamFoxTipsView", viewPath = "UIView/DreamFox", prefabName = "DreamFoxTipsPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DreamFoxTask = {viewName = "DreamFoxTaskView", viewPath = "UIView/DreamFox", prefabName = "DreamFoxTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DreamFoxShop = {viewName = "DreamFoxShopView", viewPath = "UIView/DreamFox", prefabName = "DreamFoxShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DreamFoxRule = {viewName = "DreamFoxRuleView", viewPath = "UIView/DreamFox", prefabName = "DreamFoxRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DreamFoxMain = {viewName = "DreamFoxMainView", viewPath = "UIView/DreamFox", prefabName = "DreamFoxMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSnakeMeiny = {viewName = "SpecialPackSnakeMeinyView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSnakeMeinyPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackNewYearBattle = {viewName = "SpecialPackNewYearBattleView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackNewYearBattlePrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    --档案室
    ArchivesTeamSolderPop = {viewName = "ArchivesTeamSolderPopView", viewPath = "UIView/Archives", prefabName = "ArchivesTeamSolderPopPanel", viewLayer = UILAYER.MIDLE},
    ArchivesTeamMain = {viewName = "ArchivesTeamMainView", viewPath = "UIView/Archives", prefabName = "ArchivesTeamMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesTeamDetail = {viewName = "ArchivesTeamDetailView", viewPath = "UIView/Archives", prefabName = "ArchivesTeamDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesSingleModellingDisplay = {viewName = "ArchivesSingleModellingDisplayView", viewPath = "UIView/Archives", prefabName = "ArchivesSingleModellingDisplay", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesSingleModellingDetail = {viewName = "ArchivesSingleModellingDetailView", viewPath = "UIView/Archives", prefabName = "ArchivesSingleModellingDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesRoleRelation = {viewName = "ArchivesRoleRelationView", viewPath = "UIView/Archives", prefabName = "ArchivesRoleRelationPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesPlotMain = {viewName = "ArchivesPlotMainView", viewPath = "UIView/Archives", prefabName = "ArchivesPlotMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesPlotChapter = {viewName = "ArchivesPlotChapterView", viewPath = "UIView/Archives", prefabName = "ArchivesPlotChapterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesModelingMain = {viewName = "ArchivesModelingMainView", viewPath = "UIView/Archives", prefabName = "ArchivesModelingMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ArchivesMain = {viewName = "ArchivesMainView", viewPath = "UIView/Archives", prefabName = "ArchivesMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    --Ai突围挑战
    ActivityAIChallengePop = {viewName = "ActivityAIChallengePopView", viewPath = "UIView/Activity/AIChallenge", prefabName = "ActivityAIChallengePopPanel", viewLayer = UILAYER.MIDLE},
    ActivityAIChallengeExchangeShop = {viewName = "ActivityAIChallengeExchangeShopView", viewPath = "UIView/Activity/AIChallenge", prefabName = "ActivityAIChallengeExchangeShopPanel", viewLayer = UILAYER.MIDLE},
    ActivityAIChallengePersonData = {viewName = "ActivityAIChallengePersonDataView", viewPath = "UIView/Activity/AIChallenge", prefabName = "ActivityAIChallengePersonDataPanel", viewLayer = UILAYER.MIDLE},
    CommonConfirmWithTodayNotTips = {viewName = "CommonConfirmWithTodayNotTipsView", viewPath = "UIView/Common", prefabName = "CommonConfirmWithTodayNotTipsPanel", viewLayer = UILAYER.MIDLE},
    ActivityAIChallengeMain = {viewName = "ActivityAIChallengeMainView", viewPath = "UIView/Activity/AIChallenge", prefabName = "ActivityAIChallengeMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    KoreanWarning = {viewName = "KoreanWarningView", viewPath = "UIView/Common", prefabName = "KoreanWarningPanel", viewLayer = UILAYER.FX_NOTICE, ignoreEsc = true},
    SpecialPackSaiBoBgm = {viewName = "SpecialPackSaiBoBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSaiBoBgm", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackLqGift = {viewName = "SpecialPackLqGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackLqGiftPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSlgGift = {viewName = "SpecialPackSlgGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSlgGiftPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYinWu = {viewName = "SpecialPackYinWuView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYinWuPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityNormalSignRule = {viewName = "ActivityNormalSignRuleView", viewPath = "UIView/NormalSign", prefabName = "ActivityNormalSignRulePanel", viewLayer = UILAYER.MIDLE},
    ActivityNormalSign = {viewName = "ActivityNormalSignView", viewPath = "UIView/NormalSign", prefabName = "ActivityNormalSignPanel", viewLayer = UILAYER.MIDLE,},

    HallDiyDesignMain = {viewName = "HallDiyDesignMainView", viewPath = "UIView/HallDiyDesign", prefabName = "HallDiyDesignMainPanel", viewLayer = UILAYER.MIDLE},
    HallDiyDesign = {viewName = "HallDiyDesignView", viewPath = "UIView/HallDiyDesign", prefabName = "HallDiyDesignPanel", viewLayer = UILAYER.FX_MIDLE},
    HallDiyDoubleDesign = {viewName = "HallDiyDoubleDesignView", viewPath = "UIView/HallDiyDesign", prefabName = "HallDiyDoubleDesignPanel", viewLayer = UILAYER.FX_MIDLE},

    --赛博月活动
    ActivityCyberpunkTask = {viewName = "ActivityCyberpunkTaskView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkShop = {viewName = "ActivityCyberpunkShopView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkRule = {viewName = "ActivityCyberpunkRuleView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkMain = {viewName = "ActivityCyberpunkMainView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkGuide = {viewName = "ActivityCyberpunkGuideView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkRank = {viewName = "ActivityCyberpunkRankView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkGameEnd = {viewName = "ActivityCyberpunkGameEndView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkGameEndPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkGameEnter = {viewName = "ActivityCyberpunkGameEnterView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkGameEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    MahjongGlossary = {viewName = "MahjongGlossaryView", viewPath = "UIView/MahjongGlossary", prefabName = "MahjongGlossaryPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GalleryBgPreview = {viewName = "GalleryBgPreviewView", viewPath = "UIView/Preview", prefabName = "GalleryBgPreviewPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShopBuyGalleryBg = {viewName = "ShopBuyGalleryBgView", viewPath = "UIView/Shop", prefabName = "ShopBuyGalleryBgPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    TransformerDiffSelect = {viewName = "TransformerDiffSelectView", viewPath = "UIView/TransformerCard", prefabName = "TransformerDiffSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityTransformerSkillIcon = {viewName = "ActivityTransformerSkillIconView", viewPath = "UIView/Activity/Transformer", prefabName = "ActivityTransformerSkillIconPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityTransformerShop = {viewName = "ActivityTransformerShopView", viewPath = "UIView/Activity/Transformer", prefabName = "ActivityTransformerShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityTransformerProgress = {viewName = "ActivityTransformerProgressView", viewPath = "UIView/Activity/Transformer", prefabName = "ActivityTransformerProgressPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    CommActivityGiftTip = {viewName = "CommActivityGiftTipView", viewPath = "UIView/Common", prefabName = "CommActivityGiftTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardConfirm = {viewName = "CommonConfirmView", viewPath = "UIView/Common", prefabName = "TransformerCardConfirmPanel", viewLayer = UILAYER.FX_MIDLE, fullScreen = true},
    TransformerCardLevels = {viewName = "TransformerCardLevelsView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardLevelsPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityTransformerMain = {viewName = "ActivityTransformerMainView", viewPath = "UIView/Activity/Transformer", prefabName = "ActivityTransformerMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivitySgGameSkill = {viewName = "ActivitySgGameSkillView", viewPath = "UIView/SgGame", prefabName = "ActivitySgGameSkillPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivitySgGameSkillSimple = {viewName = "ActivitySgGameSkillSimpleView", viewPath = "UIView/SgGame", prefabName = "ActivitySgGameSkillSimplePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardEndReport = {viewName = "TransformerCardEndReportView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardEndReportPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SgGameMain = {viewName = "SgGameMainView", viewPath = "UIView/SgGame", prefabName = "SgGameMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SgGamePause = {viewName = "SgGamePauseView", viewPath = "UIView/SgGame", prefabName = "SgGamePausePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SgGameGMTest = {viewName = "SgGameGMTestView", viewPath = "UIView/SgGame", prefabName = "SgGameGMTestPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    SpecialPackLakeBgm = {viewName = "SpecialPackLakeBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackLakeBgmPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYaZi = {viewName = "SpecialPackYaZiView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYaZiPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SgLinkageSignEnd = {viewName = "SgLinkageSignEndView", viewPath = "UIView/SgSign", prefabName = "SgLinkageSignEndPanel", viewLayer = UILAYER.MIDLE},
    SgSignShare = {viewName = "SgSignShareView", viewPath = "UIView/SgSign", prefabName = "SgSignSharePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SgSign = {viewName = "SgSignView", viewPath = "UIView/SgSign", prefabName = "SgSignPanel", viewLayer = UILAYER.MIDLE},
    CommSingleRule = {viewName = "CommSingleRuleView", viewPath = "UIView/Common", prefabName = "CommSingleRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AILogShareScreen = {viewName = "AILogShareScreenView", viewPath = "UIView/AILogSheet", prefabName = "AILogShareScreenPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardLog = {viewName = "TransformerCardLogView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardLogPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardFail = {viewName = "TransformerCardFailView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardFailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardSuccessDetail = {viewName = "TransformerCardSuccessDetailView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardSuccessDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackXczSea = {viewName = "SpecialPackXczSeaView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackXczSea", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackBuPoSea = {viewName = "SpecialPackBuPoSeaView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackBuPoSea", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackRuYueLishaSea = {viewName = "SpecialPackRuYueLishaSeaView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackRuYueLishaSeaPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackArxSea = {viewName = "SpecialPackArxSeaView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackArxSeaPrefab", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AILogPop = {viewName = "AILogPopView", viewPath = "UIView/AILogSheet", prefabName = "AILogPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AILogAnalyze = {viewName = "AILogAnalyzeView", viewPath = "UIView/AILogSheet", prefabName = "AILogAnalyzePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AILogCheck = {viewName = "AILogCheckView", viewPath = "UIView/AILogSheet", prefabName = "AILogCheckPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardGM = {viewName = "TransformerCardGMView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardGMPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMain = {viewName = "TransformerCardMainView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMap = {viewName = "TransformerCardMapView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMapPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMapEventSelect = {viewName = "TransformerCardMapEventSelectView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMapEventSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMapEnd = {viewName = "TransformerCardMapEndView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMapEndPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMapEnum = {viewName = "TransformerCardMapEnumView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMapEnumPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMapSkillPop = {viewName = "TransformerCardMapSkillPopView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMapSkillPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardPreview = {viewName = "TransformerCardPreviewView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardPreviewPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardRoleSelect = {viewName = "TransformerCardRoleSelectView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardRoleSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMapRoleInfo = {viewName = "TransformerCardMapRoleInfoView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMapRoleInfoPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardMapNano = {viewName = "TransformerCardMapNanoView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardMapNanoPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardGameEnd = {viewName = "TransformerCardGameEndView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardGameEndPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardPopTips = {viewName = "TransformerCardPopTipsView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardPopTipsPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardBoss = {viewName = "TransformerCardBossView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardBossPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardSuccess = {viewName = "TransformerCardSuccessView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardSuccessPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardOffline = {viewName = "TransformerCardOfflineView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardOfflinePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TransformerCardContinue = {viewName = "TransformerCardContinueView", viewPath = "UIView/TransformerCard", prefabName = "TransformerCardContinuePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TitleGiftSelect = {viewName = "TitleGiftSelectView", viewPath = "UIView/Bagpack", prefabName = "TitleGiftSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AnnualSummerMain = {viewName = "AnnualSummerMainView", viewPath = "UIView/AnnualSummer", prefabName = "AnnualSummerMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AnnualSummerTask = {viewName = "AnnualSummerTaskView", viewPath = "UIView/AnnualSummer", prefabName = "AnnualSummerTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AnnualSummerShop = {viewName = "AnnualSummerShopView", viewPath = "UIView/AnnualSummer", prefabName = "AnnualSummerShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AnnualSummerRule = {viewName = "AnnualSummerRuleView", viewPath = "UIView/AnnualSummer", prefabName = "AnnualSummerRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AILogSheet = {viewName = "AILogSheetView", viewPath = "UIView/AILogSheet", prefabName = "AILogSheetPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRMiniGameMod = {viewName = "DRMiniGameModView", viewPath = "UIView/DRMiniGame", prefabName = "DRMiniGameModPanel", viewLayer = UILAYER.MIDLE},
    SpecialPackDrGiftSailei = {viewName = "SpecialPackDrGiftSaileiView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDrGiftSailei", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDrGiftJiangDao = {viewName = "SpecialPackDrGiftJiangDaoView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDrGiftJiangDao", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDrGiftWuQie = {viewName = "SpecialPackDrGiftWuQieView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDrGiftWuQie", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackDrGiftMiaoMu = {viewName = "SpecialPackDrGiftMiaoMuView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackDrGiftMiaoMu", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BuildTeamers = {viewName = "BuildTeamersView", viewPath = "UIView/Touranment", prefabName = "BuildTeamersPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageSignEnd = {viewName = "DRLinkageSignEndView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageSignEndPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageSign = {viewName = "DRLinkageSignView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageSignPanel", viewLayer = UILAYER.MIDLE},
    WebView = {viewName = "WebViewView", viewPath = "UIView/WebView", prefabName = "WebView", viewLayer = UILAYER.NOTICE},
    DRMiniGameHelp = {viewName = "DRMiniGameHelpView", viewPath = "UIView/DRMiniGame", prefabName = "DRMiniGameHelp", viewLayer = UILAYER.MIDLE},
    SpecialPackWestALX = {viewName = "SpecialPackWestALXView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackWestALX", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackWestTH = {viewName = "SpecialPackWestTHView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackWestTH", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackWestBY = {viewName = "SpecialPackWestBYView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackWestBY", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderWishList = {viewName = "ShiningLadderWishListView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderWishListPanel", viewLayer = UILAYER.MIDLE},
    ResplendentLadderWishList = {viewName = "ResplendentLadderWishListView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderWishListPanel", viewLayer = UILAYER.MIDLE},
    ShiningLadderBlessing = {viewName = "ShiningLadderBlessingView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderBlessingPanel", viewLayer = UILAYER.MIDLE},
    ResplendentLadderBlessing = {viewName = "ResplendentLadderBlessingView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderBlessingPanel", viewLayer = UILAYER.MIDLE},

    DRMiniGamePause = {viewName = "DRMiniGamePauseView", viewPath = "UIView/DRMiniGame", prefabName = "DRMiniGamePausePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRMiniGameSettlement = {viewName = "DRMiniGameSettlementView", viewPath = "UIView/DRMiniGame", prefabName = "DRMiniGameSettlement", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRMiniGameRanking = {viewName = "DRMiniGameRankingView", viewPath = "UIView/DRMiniGame", prefabName = "DRMiniGameRanking", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRMiniGame = {viewName = "DRMiniGameView", viewPath = "UIView/DRMiniGame", prefabName = "DRMiniGame", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRMiniGameEntrance = {viewName = "DRMiniGameEntranceView", viewPath = "UIView/DRMiniGame", prefabName = "DRMiniGameEntrance", viewLayer = UILAYER.MIDLE, fullScreen = true},

    SpecialPackYangCai = {viewName = "SpecialPackYangCaiView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYangCaiPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackKokuraWed = {viewName = "SpecialPackKokuraWedView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackKokuraWedPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSpaToho = {viewName = "SpecialPackSpaTohoView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSpaTohoPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageDraw = {viewName = "DRLinkageDrawView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageDrawPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageNewButtle = {viewName = "DRLinkageNewButtleView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageNewButtlePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageButtleBag = {viewName = "DRLinkageButtleBagView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageButtleBagPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageGameDiscuss = {viewName = "DRLinkageGameDiscussView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageGameDiscussPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageGift = {viewName = "DRLinkageGiftView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageGiftPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageSecretRoom = {viewName = "DRLinkageSecretRoomView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageSecretRoomPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageGuide = {viewName = "DRLinkageGuideView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageBack = {viewName = "DRLinkageBackView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageBackPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageTask = {viewName = "DRLinkageTaskView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageRule = {viewName = "DRLinkageRuleView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DRLinkageMain = {viewName = "DRLinkageMainView", viewPath = "UIView/DRLinkage", prefabName = "DRLinkageMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PassRewardRule = {viewName = "PassRewardRuleView", viewPath = "UIView/PassReward", prefabName = "PassRewardRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PassRewardUpPop = {viewName = "PassRewardUpPopView", viewPath = "UIView/PassReward", prefabName = "PassRewardUpPopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PassRewardUpLevel = {viewName = "PassRewardUpLevelView", viewPath = "UIView/PassReward", prefabName = "PassRewardUpLevelPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PassRewardUnlock = {viewName = "PassRewardUnlockView", viewPath = "UIView/PassReward", prefabName = "PassRewardUnlockPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PassRewardShow = {viewName = "PassRewardShowView", viewPath = "UIView/PassReward", prefabName = "PassRewardShowPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PassRewardMain = {viewName = "PassRewardMainView", viewPath = "UIView/PassReward", prefabName = "PassRewardMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PassRewardBackSkin = {viewName = "PassRewardBackSkinView", viewPath = "UIView/PassReward", prefabName = "PassRewardBackSkinPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSpringBgm = {viewName = "SpecialPackSpringBgmView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSpringBgm", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GameMenu = {viewName = "GameMenuView", viewPath = "UIView/Hall", prefabName = "GameMenuPanel", viewLayer = UILAYER.DEFUALT, fullScreen = false},
    SelfBuildMain = {viewName = "SelfBuildMainView", viewPath = "UIView/SelfBuildMain", prefabName = "SelfBuildMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    LeisureGames = {viewName = "LeisureGamesView", viewPath = "UIView/LeisureGames", prefabName = "LeisureGamesPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    LeisureDirectiveWar = {viewName = "LeisureDirectiveWarView", viewPath = "UIView/LeisureGames/DirectiveWar", prefabName = "LeisureDirectiveWarPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LeisureDirectiveCardRule = {viewName = "LeisureDirectiveCardRuleView", viewPath = "UIView/LeisureGames/DirectiveWar", prefabName = "LeisureDirectiveCardRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LeisureDirectiveWarAward = {viewName = "LeisureDirectiveWarAwardView", viewPath = "UIView/LeisureGames/DirectiveWar", prefabName = "LeisureDirectiveWarAwardPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    LeisureQingYiSeTrial = {viewName = "LeisureQingYiSeTrialView", viewPath = "UIView/LeisureGames/QingYiSeTrial", prefabName = "LeisureQingYiSeTrialPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LeisureQingYiSeTrialSetting = {viewName = "LeisureQingYiSeTrialSettingView", viewPath = "UIView/LeisureGames/QingYiSeTrial", prefabName = "LeisureQingYiSeTrialSettingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    LeisureSeventeen = {viewName = "LeisureSeventeenView", viewPath = "UIView/LeisureGames/Seventeen", prefabName = "LeisureSeventeenPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    LeisureSeventeenAward = {viewName = "LeisureSeventeenAwardView", viewPath = "UIView/LeisureGames/Seventeen", prefabName = "LeisureSeventeenAwardPanel", viewLayer = UILAYER.MIDLE},

    SpecialPackMengMu = {viewName = "SpecialPackMengMuView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackMengMuPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackFengJian = {viewName = "SpecialPackFengJianView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackFengJianPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackWuYue = {viewName = "SpecialPackWuYueView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackWuYuePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DirectiveCardRuleTips = {viewName = "DirectiveCardRuleTipsView", viewPath = "UIView/ActivityAfterSchool", prefabName = "DirectiveCardRuleTipsPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DirectiveCardRule = {viewName = "DirectiveCardRuleView", viewPath = "UIView/ActivityAfterSchool", prefabName = "DirectiveCardRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GMTest = {viewName = "GMTestView", viewPath = "UIView/FavorabilitySettlement", prefabName = "GMTestPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    FavorabilitySettlement = {viewName = "FavorabilitySettlementView", viewPath = "UIView/FavorabilitySettlement", prefabName = "FavorabilitySettlementPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackSpringGift = {viewName = "SpecialPackSpringGiftView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackSpringGiftPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityAfterSchoolRule = {viewName = "ActivityAfterSchoolRuleView", viewPath = "UIView/ActivityAfterSchool", prefabName = "ActivityAfterSchoolRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityAfterSchoolMain = {viewName = "ActivityAfterSchoolMainView", viewPath = "UIView/ActivityAfterSchool", prefabName = "ActivityAfterSchoolMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryRainMainChange = {viewName = "MemoryRainMainChangeView", viewPath = "UIView/Activity/MemoryRain", prefabName = "MemoryRainMainChangePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PersonalCarteEnter = {viewName = "PersonalCarteEnterView", viewPath = "UIView/Personal", prefabName = "PersonalCarteEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PersonalCarteEditor = {viewName = "PersonalCarteEditorView", viewPath = "UIView/Personal", prefabName = "PersonalCarteEditorPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PersonalCarte = {viewName = "PersonalCarteView", viewPath = "UIView/Personal", prefabName = "PersonalCartePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MoLinkageSign = {viewName = "MoLinkageSignView", viewPath = "UIView/Activity", prefabName = "MoLinkageSignPanel", viewLayer = UILAYER.TOP},
    ShopFuDaiDetail = {viewName = "ShopFuDaiDetailView", viewPath = "UIView/Shop", prefabName = "ShopFuDaiDetailPanel", viewLayer = UILAYER.TOP, fullScreen = true},
    SpecialPackYearRoundOldTimes = {viewName = "SpecialPackYearRoundOldTimesView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYearRoundOldTimes", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYearRoundXiaoCangZou = {viewName = "SpecialPackYearRoundXiaoCangZouView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYearRoundXiaoCangZou", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYearRoundBuPo = {viewName = "SpecialPackYearRoundBuPoView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYearRoundBuPo", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SpecialPackYearRoundAlice = {viewName = "SpecialPackYearRoundAliceView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackYearRoundAlice", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryRainRule = {viewName = "MemoryRainRuleView", viewPath = "UIView/Activity/MemoryRain", prefabName = "MemoryRainRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryRainDiary = {viewName = "MemoryRainDiaryView", viewPath = "UIView/Activity/MemoryRain", prefabName = "MemoryRainDiaryPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryRainTask = {viewName = "MemoryRainTaskView", viewPath = "UIView/Activity/MemoryRain", prefabName = "MemoryRainTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MemoryRainMain = {viewName = "MemoryRainMainView", viewPath = "UIView/Activity/MemoryRain", prefabName = "MemoryRainMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    MuseDash = {viewName = "MuseDashView", viewPath = "UIView/MuseDash", prefabName = "MuseDashPanel", viewLayer = UILAYER.MIDLE, fullScreen = true,ignoreEsc = true},
    MusicGameGM = {viewName = "MusicGameGMView", viewPath = "UIView/MusicGame", prefabName = "MusicGameGMPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MusicGamePause = {viewName = "MusicGamePauseView", viewPath = "UIView/MusicGame", prefabName = "MusicGamePausePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MusicGameHelper = {viewName = "MusicGameHelperView", viewPath = "UIView/MusicGame", prefabName = "MusicGameHelperPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MusicGameRank = {viewName = "MusicGameRankView", viewPath = "UIView/MusicGame", prefabName = "MusicGameRank", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MusicGameFinalResult = {viewName = "MusicGameFinalResultView", viewPath = "UIView/MusicGame", prefabName = "MusicGameFinalResult", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MusicGameChooseMusic = {viewName = "MusicGameChooseMusicView", viewPath = "UIView/MusicGame", prefabName = "MusicGameChooseMusic", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MusicGameRewardProgress = {viewName = "MusicGameRewardProgressView", viewPath = "UIView/MusicGame", prefabName = "MusicGameRewardProgress", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MusicGame = {viewName = "MusicGameView", viewPath = "UIView/MusicGame", prefabName = "MusicGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AnnualReportRule = {viewName = "AnnualReportRuleView", viewPath = "UIView/AnnualReport", prefabName = "AnnualReportRulePanel", viewLayer = UILAYER.TOP},
    ActivityCampMeleeReward = {viewName = "ActivityCampMeleeRewardView", viewPath = "UIView/Activity/ActivityCamp", prefabName = "ActivityCampMeleeRewardPanel", viewLayer = UILAYER.MIDLE},
    ActivityCampMeleeRule = {viewName = "ActivityCampMeleeRuleView", viewPath = "UIView/Activity/ActivityCamp", prefabName = "ActivityCampMeleeRulePanel", viewLayer = UILAYER.MIDLE},
    DecoratDesignChangeName = {viewName = "DecoratDesignChangeNameView", viewPath = "UIView/DecoratDesign", prefabName = "DecoratDesignChangeNamePanel", viewLayer = UILAYER.NOTICE},
    DecoratDesignDetail = {viewName = "DecoratDesignDetailView", viewPath = "UIView/DecoratDesign", prefabName = "DecoratDesignDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DecoratDesign = {viewName = "DecoratDesignView", viewPath = "UIView/DecoratDesign", prefabName = "DecoratDesignPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderFirstPoster = {viewName = "ShiningLadderFirstPosterView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderFirstPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderMain = {viewName = "ShiningLadderMainView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderTask = {viewName = "ShiningLadderTaskView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderRoleRank = {viewName = "ShiningLadderRoleRankView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderRoleRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderRoleCurRankInfo = {viewName = "ShiningLadderRoleCurRankInfoView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderRoleCurRankInfoPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderPlayerListRank = {viewName = "ShiningLadderPlayerListRankView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderPlayerListRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderPlayerRankLog = {viewName = "ShiningLadderPlayerRankLogView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderPlayerRankLogPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderGiveGifts = {viewName = "ShiningLadderGiveGiftsView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderGiveGiftsPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderFinalSettlement = {viewName = "ShiningLadderFinalSettlementView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderFinalSettlementPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderRule = {viewName = "ShiningLadderRuleView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderWelcome = {viewName = "ShiningLadderWelcomeView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderWelcomePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderFansLevelRewardList = {viewName = "ShiningLadderFansLevelRewardListView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderFansLevelRewardListPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ShiningLadderFansLevelReward = {viewName = "ShiningLadderFansLevelRewardView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderFansLevelRewardPanel", viewLayer = UILAYER.NOTICE, fullScreen = true},
    ShiningLadderCelebrity = {viewName = "ShiningLadderCelebrityView", viewPath = "UIView/ShiningLadder", prefabName = "ShiningLadderCelebrityPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    --璀璨天梯
    ResplendentLadderFirstPoster = {viewName = "ResplendentLadderFirstPosterView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderFirstPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderTop1DailyPopup = {viewName = "ResplendentLadderTop1DailyPopupView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderTop1DailyPopupPanel", viewLayer = UILAYER.MIDLE},
    ResplendentLadderMain = {viewName = "ResplendentLadderMainView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},    
    ResplendentLadderTask = {viewName = "ResplendentLadderTaskView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderRoleRank = {viewName = "ResplendentLadderRoleRankView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderRoleRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderRoleCurRankInfo = {viewName = "ResplendentLadderRoleCurRankInfoView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderRoleCurRankInfoPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderPlayerListRank = {viewName = "ResplendentLadderPlayerListRankView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderPlayerListRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderPlayerRankLog = {viewName = "ResplendentLadderPlayerRankLogView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderPlayerRankLogPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderGiveGifts = {viewName = "ResplendentLadderGiveGiftsView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderGiveGiftsPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderFinalSettlement = {viewName = "ResplendentLadderFinalSettlementView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderFinalSettlementPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderRule = {viewName = "ResplendentLadderRuleView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderWelcome = {viewName = "ResplendentLadderWelcomeView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderWelcomePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderFansLevelRewardList = {viewName = "ResplendentLadderFansLevelRewardListView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderFansLevelRewardListPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderFansLevelReward = {viewName = "ResplendentLadderFansLevelRewardView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderFansLevelRewardPanel", viewLayer = UILAYER.NOTICE, fullScreen = true},
    ResplendentLadderCelebrity = {viewName = "ResplendentLadderCelebrityView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderCelebrityPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderMatch = {viewName = "ResplendentLadderMatchView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderMatchPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ResplendentLadderGiveGifts1 = {viewName = "ResplendentLadderGiveGifts1View", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderGiveGifts1Panel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderPersonVote = {viewName = "ResplendentLadderPersonVoteView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderPersonVotePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderMatchSchedule = {viewName = "ResplendentLadderMatchScheduleView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderMatchSchedulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderMatchResult = {viewName = "ResplendentLadderMatchResultView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderMatchResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ResplendentLadderMatchResultDetail = {viewName = "ResplendentLadderMatchResultDetailView", viewPath = "UIView/ResplendentLadder", prefabName = "ResplendentLadderMatchResultDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --周年庆签到
    AnniversarySign = {viewName = "AnniversarySignView", viewPath = "UIView/AnniversarySign", prefabName = "AnniversarySignPanel", viewLayer = UILAYER.MIDLE},
    --NewerTenDaysTask
    NewerTenDaysTask = {viewName = "NewerTenDaysTaskView", viewPath = "UIView/NewerTenDaysTask", prefabName = "NewerTenDaysTaskPanel", viewLayer = UILAYER.MIDLE},
    --LeaderBoard
    LeaderBoard = {viewName = "LeaderBoardView", viewPath = "UIView/LeaderBoard", prefabName = "LeaderBoardPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    LeaderBoardRulel =  {viewName = "LeaderBoardRuleView", viewPath = "UIView/LeaderBoard", prefabName = "LeaderBoardRulePanel", viewLayer = UILAYER.DEFUALT},
    DemoRank = {viewName = "DemoRankView", viewPath = "UIView/DemoRank", prefabName = "DemoRankPanel", viewLayer = UILAYER.DEFUALT, fullScreen = true},
     -- GM
    GM = {viewName = "GMView", viewPath = "UIView/GM", prefabName = "GMPanel", viewLayer = UILAYER.NOTICE, ignoreEsc = true,},
    GMNew = {viewName = "GMNewView", viewPath = "UIView/GM", prefabName = "GMNewPanel", viewLayer = UILAYER.NOTICE, ignoreEsc = true,},
    ServerIp = {viewName = "ServerIpView", viewPath = "UIView/GM", prefabName = "ServerIpPanel", viewLayer = UILAYER.NOTICE, ignoreEsc = true,},
    WebIp = {viewName = "WebIpView", viewPath = "UIView/GM", prefabName = "WebIpPanel", viewLayer = UILAYER.NOTICE, ignoreEsc = true,},
    RegionMockIp = {viewName = "RegionMockIpView", viewPath = "UIView/GM", prefabName = "WebIpPanel", viewLayer = UILAYER.NOTICE, ignoreEsc = true,},

    --common
    Waiting = {viewName = "WaitingView", viewPath = "UIView/Common", prefabName = "WaitingPanel", viewLayer = UILAYER.TOP},
    Prompt = {viewName = "PromptView", viewPath = "UIView/Common", prefabName = "PromptPanel", viewLayer = UILAYER.NOTICE},
    PromptBig = {viewName = "PromptBigView", viewPath = "UIView/Common", prefabName = "PromptBigPanel", viewLayer = UILAYER.NOTICE},
    ShowTips = {viewName = "ShowTipsView", viewPath = "UIView/Common", prefabName = "ShowTipsPanel", viewLayer = UILAYER.NOTICE},
    TxtTips = {viewName = "TxtTipsView", viewPath = "UIView/Common", prefabName = "TxtTipsPanel", viewLayer = UILAYER.FX_NOTICE},
    -- 重连提示
    Reconnect = {viewName = "ReconnectView", viewPath = "UIView/Common", prefabName = "ReconnectPanel", viewLayer = UILAYER.TOP},
    ReconnectConfirm = {viewName = "ReconnectConfirmView", viewPath = "UIView/Common", prefabName = "CommonConfirmPanel", viewLayer = UILAYER.FX_NOTICE},
    NetSelect = {viewName = "NetSelectView", viewPath = "UIView/Login", prefabName = "NetSelectPanel", viewLayer = UILAYER.MIDLE},
    LanSelect = {viewName = "LanguageSelectView", viewPath = "UIView/Login", prefabName = "LanguageSelectPanel", viewLayer = UILAYER.MIDLE},
    PersonalAccountInfo = {viewName = "PersonalAccountInfoView", viewPath = "UIView/Personal", prefabName = "PersonalAccountInfoPanel", viewLayer = UILAYER.MIDLE},
    SelectDate = {viewName = "SelectDateView", viewPath = "UIView/Common", prefabName = "SelectDatePanel", viewLayer = UILAYER.FX_MIDLE},
    ScrollSelectDate = {viewName = "ScrollSelectDateView", viewPath = "UIView/Common", prefabName = "ScrollSelectDatePanel", viewLayer = UILAYER.FX_MIDLE},
    SelectDateTime = {viewName = "SelectDateTimeView", viewPath = "UIView/Common", prefabName = "SelectDateTimePanel", viewLayer = UILAYER.FX_MIDLE},
    PasswordInput = {viewName = "PasswordInputNewView", viewPath = "UIView/Common", prefabName = "PasswordInputNewPanel", viewLayer = UILAYER.FX_MIDLE},
    CommonConfirm = {viewName = "CommonConfirmView", viewPath = "UIView/Common", prefabName = "CommonConfirmPanel", viewLayer = UILAYER.FX_MIDLE},
    CommonWithIconConfirm = {viewName = "CommonWithIconConfirmView", viewPath = "UIView/Common", prefabName = "CommonConfirmWithIconPanel", viewLayer = UILAYER.FX_MIDLE},
    CommomRoleChargingItemAlert = {viewName = "CommomRoleChargingItemAlertView", viewPath = "UIView/Common", prefabName = "CommomRoleChargingItemAlertPanel", viewLayer = UILAYER.FX_MIDLE},
    LoginQueue = {viewName = "LoginQueueView", viewPath = "UIView/Login", prefabName = "LoginQueuePanel", viewLayer = UILAYER.FX_MIDLE},
    SearchInput = {viewName = "SearchInputView", viewPath = "UIView/Common", prefabName = "SearchInputPanel", viewLayer = UILAYER.FX_MIDLE},
    LeftDirectTips = {viewName = "LeftDirectTipsView", viewPath = "UIView/Common", prefabName = "LeftDirectTipsPanel", viewLayer = UILAYER.FX_MIDLE},
    ItemTips = {viewName = "ItemTipsView", viewPath = "UIView/Common", prefabName = "ItemTipsPanel", viewLayer = UILAYER.NOTICE},
    TitleTipsPanel = {viewName = "TitleTipsView", viewPath = "UIView/Common", prefabName = "TitleTipsPanel", viewLayer = UILAYER.NOTICE},
    StageUpgrade = {viewName = "StageUpgradeView", viewPath = "UIView/Common", prefabName = "StageUpgradeNewPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    StageUpgradeAnim = {viewName = "StageUpgradeAnimView", viewPath = "UIView/Common", prefabName = "StageUpgradeAnimPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PlayVideo = {viewName = "PlayVideoView", viewPath = "UIView/Common", prefabName = "PlayVideoPanel", viewLayer = UILAYER.MIDLE},
    UpDirectTips = {viewName = "UpDirectTipsView", viewPath = "UIView/Common", prefabName = "UpDirectTipsPanel", viewLayer = UILAYER.FX_MIDLE},
    CommonDes = {viewName = "CommonDesView", viewPath = "UIView/Common", prefabName = "CommonDesPanel", viewLayer = UILAYER.NOTICE},
    CommonPopupRegular = {viewName = "CommonPopupRegularView", viewPath = "UIView/Common", prefabName = "CommonPopupRegularPanel", viewLayer = UILAYER.FX_MIDLE},
    CommonPopupSmall = {viewName = "CommonPopupSmallView", viewPath = "UIView/Common", prefabName = "CommonPopupSmallPanel", viewLayer = UILAYER.FX_MIDLE},
    CommonPopupConfirm = {viewName = "CommonNewPopupView", viewPath = "UIView/Common", prefabName = "CommonNewPopupPanel", viewLayer = UILAYER.FX_MIDLE},
    CommonCountDownPanel = {viewName = "CommonCountDownView", viewPath = "UIView/Common", prefabName = "CommonCountDownPanel", viewLayer = UILAYER.NOTICE},
    CommonDisplayRule = {viewName = "CommonDisplayRuleView", viewPath = "UIView/Common", prefabName = "CommonDisplayRulePanel", viewLayer = UILAYER.NOTICE},
    RTDirectTips = {viewName = "RTDirectTipsView", viewPath = "UIView/Common", prefabName = "RTDirectTipsPanel", viewLayer = UILAYER.FX_MIDLE},
    CommUPDirectTips = {viewName = "CommUPDirectTipsView", viewPath = "UIView/Common", prefabName = "CommUPDirectTipsPanel", viewLayer = UILAYER.FX_MIDLE},
    NewItemDetail = {viewName = "NewItemDetailView", viewPath = "UIView/Common", prefabName = "NewItemDetailPanel", viewLayer = UILAYER.NOTICE},

    -- 获得奖励
    Reward = {viewName = "RewardView", viewPath = "UIView/Reward", prefabName = "RewardPanel", viewLayer = UILAYER.TOP},

    Loading = {viewName = "LoadingView", viewPath = "UIView/Common", prefabName = "LoadingPanel", viewLayer = UILAYER.NOTICE, fullScreen = true},
    --登录
    Login = {viewName = "LoginView", viewPath ="UIView/Login", prefabName = "LoginPanel2",fullScreen = true},
    EmailRegist = {viewName = "EmailRegistView", viewPath ="UIView/Login", prefabName = "EmailRegistPanel"},
    EmailFindPassword = {viewName = "EmailFindPasswordView", viewPath ="UIView/Login", prefabName = "EmailFindPasswordPanel"},
    AgreementPopup = {viewName = "AgreementPopupView", viewPath ="UIView/Login", prefabName = "AgreementPopupPanel"},
    AccountBanTip = {viewName = "AccountBanTipView", viewPath ="UIView/Login", prefabName = "AccountBanTipPanel"},
    LoginAccountFind = {viewName = "LoginAccountFindView", viewPath ="UIView/Login", prefabName = "LoginAccountFindPanel"},
    CheckRepairResource = {viewName = "CheckRepairResourceView", viewPath ="UIView/Repair", prefabName = "CheckRepairResourcePanel"},

    --大厅
    Hall = {viewName = "HallMainView", viewPath = "UIView/Hall", prefabName = "HallPanel",fullScreen = true},
    HallDiy = {viewName = "HallDiyView", viewPath = "UIView/Hall", prefabName = "HallDiyPanel",viewLayer = UILAYER.FX_MIDLE},

    Customer = {viewName = "CustomerView", viewPath = "UIView/Customer", prefabName = "CustomerPanel"},

    --房间
    Room = {viewName = "RoomView", viewPath = "UIView/Room", prefabName = "RoomPanel", viewLayer = UILAYER.OPERATE},
    OperateSet = {viewName = "OperateSetView", viewPath = "UIView/Room", prefabName = "OperateSetPanel", viewLayer = UILAYER.OPERATE,ignoreEsc = true},
    PlayerOper = {viewName = "PlayerOperView", viewPath = "UIView/Room/Common", prefabName = "PlayerOperPanel", viewLayer = UILAYER.OPERATE,ignoreEsc = true},
    RoomAnim = {viewName = "RoomAnimView", viewPath = "UIView/Room/Common", prefabName = "RoomAnimPanel", viewLayer = UILAYER.OPERATE,ignoreEsc = true},
    YiMan = {viewName = "YiManView", viewPath = "UIView/Room/Common", prefabName = "YiManPanel", viewLayer = UILAYER.FX_MIDLE},
    --必杀技表现界面
    SkillSpine = {viewName = "SkillSpineView", viewPath = "UIView/Room/Common", prefabName = "SkillDisplayPanel", viewLayer = UILAYER.MIDLE},
    SkillEmoSpine = {viewName = "SkillEmoSpineView", viewPath = "UIView/Room/Common", prefabName = "SkillSpineEmoPanel", viewLayer = UILAYER.DEFUALT},
    SkillSnowQueen = {viewName = "SkillSnowQueenView", viewPath = "UIView/Room/Common", prefabName = "SkillSnowQueenPanel", viewLayer = UILAYER.DEFUALT},
    SkillBupoSp = {viewName = "SkillBupoSpView", viewPath = "UIView/Room/Common", prefabName = "SkillBupoSpPanel", viewLayer = UILAYER.DEFUALT},
    SkillDragon = {viewName = "SkillDragonView", viewPath = "UIView/Room/Common", prefabName = "SkillDragonPanel", viewLayer = UILAYER.DEFUALT},
    SkillGuitar = {viewName = "SkillGuitarView", viewPath = "UIView/Room/Common", prefabName = "SkillGuitarPanel", viewLayer = UILAYER.DEFUALT},
    SkillSakura =  {viewName = "SkillSakuraView", viewPath = "UIView/Room/Common", prefabName = "SkillSakuraPanel", viewLayer = UILAYER.DEFUALT},
    SkillMarinUR =  {viewName = "SkillMarinURView", viewPath = "UIView/Room/Common", prefabName = "SkillMarinURPanel", viewLayer = UILAYER.DEFUALT},
    SkillKokura =  {viewName = "SkillKokuraView", viewPath = "UIView/Room/Common", prefabName = "SkillKokuraPanel", viewLayer = UILAYER.DEFUALT},
    SkillAirXi =  {viewName = "SkillAirXiView", viewPath = "UIView/Room/Common", prefabName = "SkillAirXiPanel", viewLayer = UILAYER.DEFUALT},
    SkillRuYue1 =  {viewName = "SkillRuYue1View", viewPath = "UIView/Room/Common", prefabName = "Skill_RuYue1_Panel", viewLayer = UILAYER.DEFUALT},
    SkillRuYue2 =  {viewName = "SkillRuYue2View", viewPath = "UIView/Room/Common", prefabName = "Skill_RuYue2_Panel", viewLayer = UILAYER.DEFUALT},
    SkillYdxUR =  {viewName = "SkillYdxURView", viewPath = "UIView/Room/Common", prefabName = "SkillYdxURPanel", viewLayer = UILAYER.DEFUALT},
    SkillTysz =  {viewName = "SkillTyszView", viewPath = "UIView/Room/Common", prefabName = "SkillTyszPanel", viewLayer = UILAYER.DEFUALT},
    SkillRyls =  {viewName = "SkillRylsView", viewPath = "UIView/Room/Common", prefabName = "SkillRylsPanel", viewLayer = UILAYER.DEFUALT},
    SkillSpineChiMu =  {viewName = "SkillSpineChiMuView", viewPath = "UIView/Room/Common", prefabName = "SkillSpineChiMuPanel", viewLayer = UILAYER.DEFUALT},
    SkillSpineChiMuJueXing =  {viewName = "SkillSpineChiMuJueXingView", viewPath = "UIView/Room/Common", prefabName = "SkillDisplayPanel", viewLayer = UILAYER.DEFUALT},
    SkillVampire =  {viewName = "SkillVampireView", viewPath = "UIView/Room/Common", prefabName = "SkillVampirePanel", viewLayer = UILAYER.DEFUALT},
    SkillXixueSP =  {viewName = "SkillXiXueSPView", viewPath = "UIView/Room/Common", prefabName = "SkillXixueSPPanel", viewLayer = UILAYER.DEFUALT},
    SkillAlsSP =  {viewName = "SkillAlsSPView", viewPath = "UIView/Room/Common", prefabName = "SkillAlsSPPanel", viewLayer = UILAYER.DEFUALT},
    SkillxczUR =  {viewName = "SkillxczURView", viewPath = "UIView/Room/Common", prefabName = "SkillxczURPanel", viewLayer = UILAYER.DEFUALT},
    SkillFjsp =  {viewName = "SkillFjspView", viewPath = "UIView/Room/Common", prefabName = "SkillLllPanel", viewLayer = UILAYER.DEFUALT},
    SkillXczSp =  {viewName = "SkillXczSpView", viewPath = "UIView/Room/Common", prefabName = "SkillXczSpPanel", viewLayer = UILAYER.DEFUALT},
    SkillWeiLeDarkness = {viewName = "SkillWeiLeDarknessView", viewPath = "UIView/Room/Common", prefabName = "SkillWeiLeDarknessPanel", viewLayer = UILAYER.MIDLE},
    SkillWeiLeLight = {viewName = "SkillWeiLeLightView", viewPath = "UIView/Room/Common", prefabName = "SkillWeiLeLightPanel", viewLayer = UILAYER.MIDLE},
    SkillYin = {viewName = "SkillYinView", viewPath = "UIView/Room/Common", prefabName = "SkillYinPanel", viewLayer = UILAYER.MIDLE},
    SkillYangCai  = {viewName = "SkillYangCaiView", viewPath = "UIView/Room/Common", prefabName = "SkillYangCaiPanel", viewLayer = UILAYER.MIDLE},
    SkillByFnSp  = {viewName = "SkillByFnSpView", viewPath = "UIView/Room/Common", prefabName = "SkillBaiYuPanel", viewLayer = UILAYER.MIDLE},
    SkillJglSp  = {viewName = "SkillJglSpView", viewPath = "UIView/Room/Common", prefabName = "SkillJglSpPanel", viewLayer = UILAYER.MIDLE},
    SkillCxlSp  = {viewName = "SkillCxlSpView", viewPath = "UIView/Room/Common", prefabName = "SkillcxlPanel", viewLayer = UILAYER.MIDLE},
    SkillCxlTTSp  = {viewName = "SkillCxlTTSpView", viewPath = "UIView/Room/Common", prefabName = "SkillCxlttPanel", viewLayer = UILAYER.MIDLE},
    SkillCxlUR  = {viewName = "SkillCxlURView", viewPath = "UIView/Room/Common", prefabName = "SkillCxlURPanel", viewLayer = UILAYER.MIDLE},
    
    SkillAirXiUR =  {viewName = "SkillAirXiURView", viewPath = "UIView/Room/Common", prefabName = "SkillArxURPanel", viewLayer = UILAYER.DEFUALT},

    SkillNiXiaoA1  = {viewName = "SkillNiXiaoA1View", viewPath = "UIView/Room/Common", prefabName = "SkillNiXiaoA1Panel", viewLayer = UILAYER.MIDLE},
    SkillNiXiaoA2  = {viewName = "SkillNiXiaoA2View", viewPath = "UIView/Room/Common", prefabName = "SkillNiXiaoA2Panel", viewLayer = UILAYER.MIDLE},
    SkillNiXiaoB1  = {viewName = "SkillNiXiaoB1View", viewPath = "UIView/Room/Common", prefabName = "SkillNiXiaoB1Panel", viewLayer = UILAYER.MIDLE},
    SkillNiXiaoB2  = {viewName = "SkillNiXiaoB2View", viewPath = "UIView/Room/Common", prefabName = "SkillNiXiaoB2Panel", viewLayer = UILAYER.MIDLE},
    SkillBpmxSwim =  {viewName = "SkillBpmxSwimView", viewPath = "UIView/Room/Common", prefabName = "SkillBpmxSwimPanel", viewLayer = UILAYER.MIDLE},
    SkillBpmxSpecial =  {viewName = "SkillBpmxSpecialView", viewPath = "UIView/Room/Common", prefabName = "SkillBpmxSpecialPanel", viewLayer = UILAYER.MIDLE},

    SkillBupoUR1 =  {viewName = "SkillBupoUR1View", viewPath = "UIView/Room/Common", prefabName = "SkillBupoUR1Panel", viewLayer = UILAYER.DEFUALT},
    SkillBupoUR2 =  {viewName = "SkillBupoUR2View", viewPath = "UIView/Room/Common", prefabName = "SkillBupoUR2Panel", viewLayer = UILAYER.DEFUALT},
    SkillYwyzSp = {viewName = "SkillYwyzSpView", viewPath = "UIView/Room/Common", prefabName = "SkillYwyzPanel", viewLayer = UILAYER.DEFUALT},
    SkillYzSp  = {viewName = "SkillYzSpView", viewPath = "UIView/Room/Common", prefabName = "SkillYzSpPanel", viewLayer = UILAYER.MIDLE},
    SkillEllaSp  = {viewName = "SkillEllaSpView", viewPath = "UIView/Room/Common", prefabName = "SkillEllaSpPanel", viewLayer = UILAYER.MIDLE},
    SkillHuiYaZiSp  = {viewName = "SkillHuiYaZiSpView", viewPath = "UIView/Room/Common", prefabName = "SkillHuiYaZiSpPanel", viewLayer = UILAYER.MIDLE},
    SkillRylsSP  = {viewName = "SkillRylsSPView", viewPath = "UIView/Room/Common", prefabName = "SkillRylsSP", viewLayer = UILAYER.MIDLE},
    SkillMnySp =  {viewName = "SkillMnySpView", viewPath = "UIView/Room/Common", prefabName = "SkillMnySp", viewLayer = UILAYER.MIDLE},
    SkillqxSp  = {viewName = "SkillqxSpView", viewPath = "UIView/Room/Common", prefabName = "SkillqxSpPanel", viewLayer = UILAYER.MIDLE},
    SkillSlfnSp  = {viewName = "SkillSlfnSpView", viewPath = "UIView/Room/Common", prefabName = "SkillSlfnSpPanel", viewLayer = UILAYER.MIDLE},
    SkillLuoLeiLai  = {viewName = "SkillLuoLeiLaiView", viewPath = "UIView/Room/Common", prefabName = "SkillLuoLeiLai", viewLayer = UILAYER.MIDLE},
    SkillYxnSp  = {viewName = "SkillYxnSpView", viewPath = "UIView/Room/Common", prefabName = "SkillYxePanel", viewLayer = UILAYER.MIDLE},

    SkillLqy1 =  {viewName = "SkillLqy1View", viewPath = "UIView/Room/Common", prefabName = "SkillLqy1Panel", viewLayer = UILAYER.DEFUALT},
    SkillLqy2 =  {viewName = "SkillLqy2View", viewPath = "UIView/Room/Common", prefabName = "SkillLqy2Panel", viewLayer = UILAYER.DEFUALT},
    SkillLqy3 =  {viewName = "SkillLqy3View", viewPath = "UIView/Room/Common", prefabName = "SkillLqy3Panel", viewLayer = UILAYER.DEFUALT},
    SkillLqy4 =  {viewName = "SkillLqy4View", viewPath = "UIView/Room/Common", prefabName = "SkillLqySpPanel", viewLayer = UILAYER.DEFUALT},

    SkillJsqsSp  = {viewName = "SkillJsqsSpView", viewPath = "UIView/Room/Common", prefabName = "SkillJsqsSpPanel", viewLayer = UILAYER.MIDLE},
    SkillJslnSp  = {viewName = "SkillJslnSpView", viewPath = "UIView/Room/Common", prefabName = "SkillJslnSpPanel", viewLayer = UILAYER.MIDLE},
    SkillszSp  = {viewName = "SkillszSpView", viewPath = "UIView/Room/Common", prefabName = "SkillszSpPanel", viewLayer = UILAYER.MIDLE},

    SkillYtks       = {viewName = "SkillYtksView", viewPath = "UIView/Room/Common", prefabName = "SkillYtksPanel", viewLayer = UILAYER.MIDLE},
    SkillYtksSkin1  = {viewName = "SkillYtksSkin1View", viewPath = "UIView/Room/Common", prefabName = "SkillYtksPanel_skin_1", viewLayer = UILAYER.MIDLE},
    SkillYtksSkin2  = {viewName = "SkillYtksSkin2View", viewPath = "UIView/Room/Common", prefabName = "SkillYtksPanel_skin_2", viewLayer = UILAYER.MIDLE},
    SkillYtksSkin3  = {viewName = "SkillYtksSkin3View", viewPath = "UIView/Room/Common", prefabName = "SkillYtksSpPanel", viewLayer = UILAYER.MIDLE},


    SkillHyzSp = {viewName = "SkillHyzSpView", viewPath = "UIView/Room/Common", prefabName = "SkillHyzSpPanel", viewLayer = UILAYER.MIDLE},


    HangUpNotice = {viewName = "HangUpNoticeView", viewPath = "UIView/Room/Common", prefabName = "HangUpNoticePanel", viewLayer = UILAYER.FX_MIDLE},
    TwoPlayerGameTip = {viewName = "TwoPlayerGameTipView", viewPath = "UIView/Room/Common", prefabName = "TwoPlayerGameTipPanel", viewLayer = UILAYER.MIDLE},
    --结算
    GameResultLiuJu = {viewName = "GameResultLiuJuView", viewPath = "UIView/Room/Result", prefabName = "GameResultLiuJuPanel", viewLayer = UILAYER.DEFUALT},
    GameResultSingle = {viewName = "GameResultSingleView", viewPath = "UIView/Room/Result", prefabName = "GameResultSinglePanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    GameResultScore = {viewName = "GameResultScoreView", viewPath = "UIView/Room/Result", prefabName = "GameResultScorePanel", viewLayer = UILAYER.DEFUALT},
    GameResultFinal = {viewName = "GameResultFinalView", viewPath = "UIView/Room/Result", prefabName = "GameResultFinalPanel", viewLayer = UILAYER.DEFUALT, fullScreen = true},
    GameResultVote = {viewName = "GameResultVoteView", viewPath = "UIView/Room/Result", prefabName = "GameResultVotePanel", viewLayer = UILAYER.DEFUALT},
    GameResultDirectiveEffect = {viewName = "GameResultDirectiveEffectView", viewPath = "UIView/Room/Result", prefabName = "GameResultDirectiveEffectPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    RoomPause = {viewName = "RoomPauseView", viewPath = "UIView/Room", prefabName = "RoomPausePanel", viewLayer = UILAYER.FX_MIDLE},
    GameResultCheat = {viewName = "GameResultCheatView", viewPath = "UIView/Room/Result", prefabName = "GameResultCheatPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},

    --牌谱
    Replay = {viewName = "ReplayView", viewPath = "UIView/Replay", prefabName = "ReplayPanel", viewLayer = UILAYER.OPERATE,ignoreEsc = true},
    ReplaySet = {viewName = "ReplaySetView", viewPath = "UIView/Replay", prefabName = "ReplaySetPanel", viewLayer = UILAYER.OPERATE,ignoreEsc = true},
    GameWatch = {viewName = "GameWatchView", viewPath = "UIView/Replay", prefabName = "GameWatchPanel", viewLayer = UILAYER.OPERATE,ignoreEsc = true},
    AnalyzeInfo = {viewName = "AnalyzeInfoView", viewPath = "UIView/Replay", prefabName = "AnalyzeInfoPanel", viewLayer = UILAYER.OPERATE},


    --聊天
    Chat = {viewName = "ChatView", viewPath = "UIView/Chat", prefabName = "ChatPanel", viewLayer = UILAYER.BOTTOM},
    ChatVoice = {viewName = "ChatVoiceView", viewPath = "UIView/Chat", prefabName = "ChatVoicePanel", viewLayer = UILAYER.DEFUALT},


    --匹配
    Matching = {viewName = "MatchingView", viewPath = "UIView/Matching", prefabName = "MatchingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MatchingTips = {viewName = "MatchingTipsView", viewPath = "UIView/Matching", prefabName = "MatchingTipsPanel", viewLayer = UILAYER.FX_MIDLE},
    MatchingResult = {viewName = "MatchingLoadingView", viewPath = "UIView/Matching", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MatchingResult3P = {viewName = "MatchingLoadingView", viewPath = "UIView/Matching", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MatchingStatus = {viewName = "MatchingStatusView", viewPath = "UIView/Matching", prefabName = "MatchingStatusPanel", viewLayer = UILAYER.FX_MIDLE, ignoreEsc = true},

    --牌谱
    Log = {viewName = "LogView", viewPath = "UIView/Replay", prefabName = "LogPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    CollectLog = {viewName = "CollectLogView", viewPath = "UIView/Replay", prefabName = "CollectLogPanel", viewLayer = UILAYER.TOP},
    CancleCollectLog = {viewName = "CancleCollectLogView", viewPath = "UIView/Replay", prefabName = "CancleCollectLogPanel", viewLayer = UILAYER.TOP},
    InputLog = {viewName = "InputLogView", viewPath = "UIView/Replay", prefabName = "InputLogPanel", viewLayer = UILAYER.MIDLE},
    ShareLog = {viewName = "ShareLogView", viewPath = "UIView/Replay", prefabName = "ShareLogPanel", viewLayer = UILAYER.TOP},
    LogFilterData = {viewName = "LogFilterDataView", viewPath = "UIView/Replay", prefabName = "LogFilterDataPanel", viewLayer = UILAYER.MIDLE},

    --观战
    Watch = {viewName = "WatchView", viewPath = "UIView/Replay", prefabName = "WatchPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    WatchCD = {viewName = "WatchCDView", viewPath = "UIView/Replay", prefabName = "WatchCDPanel", viewLayer = UILAYER.MIDLE},

    --比赛
    --Tournament = {viewName = "TournamentView", viewPath = "UIView/Tournament", prefabName = "TournamentPanel", viewLayer = UILAYER.DEFUALT},
    TournamentCreate = {viewName = "TournamentCreateNewView", viewPath = "UIView/Tournament", prefabName = "TournamentCreatePanel", viewLayer = UILAYER.MIDLE},
    TournamentBuild = {viewName = "TournamentBuildView", viewPath = "UIView/Tournament", prefabName = "TournamentBuildPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    BuildRankDetail = {viewName = "BuildRankDetailView", viewPath = "UIView/Tournament", prefabName = "BuildRankDetailPanel", viewLayer = UILAYER.MIDLE},
    TournamentSearch = {viewName = "TournamentSearchView", viewPath = "UIView/Tournament", prefabName = "TournamentSearchPanel", viewLayer = UILAYER.DEFUALT},
    TournamentInfo = {viewName = "TournamentInfoView", viewPath = "UIView/Tournament", prefabName = "TournamentInfoPanel", viewLayer = UILAYER.DEFUALT},
    TournamentResult = {viewName = "TournamentResultView", viewPath = "UIView/Tournament", prefabName = "TournamentResultPanel", viewLayer = UILAYER.DEFUALT},
    TournamentChampion = {viewName = "TournamentChampionView", viewPath = "UIView/Tournament", prefabName = "TournamentChampionPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    TournamentGrandPrixResult = {viewName = "TournamentGrandPrixResultView", viewPath = "UIView/Tournament", prefabName = "TournamentGrandPrixResultPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    TournamentGrandPrixChampion = {viewName = "TournamentGrandPrixChampionView", viewPath = "UIView/Tournament", prefabName = "TournamentOfficeGrandPrixChampionPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    TournamentGrandPrixTeamRank = {viewName = "TournamentOfficeGrandPrixTeamRankView", viewPath = "UIView/Tournament", prefabName = "TournamentOfficeGrandPrixTeamRankPanel", viewLayer = UILAYER.DEFUALT},
    TournamentTeamNameEditor = {viewName = "TournamentTeamNameEditorView", viewPath = "UIView/Tournament", prefabName = "TeamNameEditorPanel", viewLayer = UILAYER.MIDLE},
    TournamentInput = {viewName = "TournamentInputView", viewPath = "UIView/Tournament", prefabName = "TournamentInputPanel", viewLayer = UILAYER.MIDLE},
    TournamentSort = {viewName = "TournamentSortView", viewPath = "UIView/Tournament", prefabName = "TournamentSortPanel", viewLayer = UILAYER.MIDLE},


    BuildRoleEdit = {viewName = "BuildRoleEditView", viewPath = "UIView/Tournament", prefabName = "BuildRoleEditPanel", viewLayer = UILAYER.MIDLE},
    BuildRankEdit = {viewName = "BuildRankEditView", viewPath = "UIView/Tournament", prefabName = "BuildRankEditPanel", viewLayer = UILAYER.MIDLE},
    BuildScoreSet = {viewName = "BuildScoreSetView", viewPath = "UIView/Tournament", prefabName = "BuildScoreSetPanel", viewLayer = UILAYER.MIDLE},
    BuildAddFriend = {viewName = "BuildAddFriendView", viewPath = "UIView/Tournament", prefabName = "BuildAddFriendPanel", viewLayer = UILAYER.MIDLE},

    --个人信息
    PersonalCenter =  {viewName = "PersonalCenterView", viewPath = "UIView/Personal", prefabName = "PersonalCenterPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    PersonalPopup =  {viewName = "PersonalPopupView", viewPath = "UIView/Personal", prefabName = "PersonalPopupPanel", viewLayer = UILAYER.MIDLE},
    ChangeName = {viewName = "ChangeNameView", viewPath = "UIView/Personal", prefabName = "ChangeNamePanel", viewLayer = UILAYER.MIDLE},
    ChangeSignature = {viewName = "ChangeSignatureView", viewPath = "UIView/Personal", prefabName = "ChangeSignaturePanel", viewLayer = UILAYER.MIDLE},
    --Title = {viewName = "TitleView", viewPath = "UIView/Personal", prefabName = "TitlePanel", viewLayer = UILAYER.MIDLE},
    TitleShow = {viewName = "TitleShowView", viewPath = "UIView/TitleShow", prefabName = "TitleShowPanel", viewLayer = UILAYER.MIDLE},
    TitlePopup = {viewName = "TitlePopupView", viewPath = "UIView/TitleShow", prefabName = "TitlePopupPanel", viewLayer = UILAYER.NOTICE},
    PersonalFilterData =  {viewName = "PersonalFilterDataView", viewPath = "UIView/Personal", prefabName = "PersonalFilterDataPanel", viewLayer = UILAYER.MIDLE},
    AvatarAndTitle =  {viewName = "AvatarAndTitleView", viewPath = "UIView/Role", prefabName = "AvatarAndTitlePanel", viewLayer = UILAYER.MIDLE},

    --角色
    --Role = {viewName = "RoleView", viewPath = "UIView/Role", prefabName = "RolePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    --ShowRole = {viewName = "ShowRoleView", viewPath = "UIView/Role", prefabName = "ShowRolePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleFavorite = {viewName = "RoleFavoriteView",viewPath = "UIView/Role",prefabName ="RoleFavoritePanel",viewLayer = UILAYER.MIDLE},
    GameStageDesc  = {viewName = "GameStageDescView",viewPath = "UIView/Role",prefabName = "GameStageDescPanel",viewLayer = UILAYER.MIDLE},

    --新角色
    Role = {viewName = "RoleNewView", viewPath = "UIView/Role", prefabName = "RoleNewPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ShowRole = {viewName = "RoleNewShowView", viewPath = "UIView/Role", prefabName = "RoleNewShowPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleSkin = {viewName = "RoleNewSkin", viewPath = "UIView/Role", prefabName = "RoleNewSkinPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleDes = {viewName = "RoleNewInfoView", viewPath = "UIView/Role", prefabName = "RoleNewInfoPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleCharging = {viewName = "RoleNewChargingView", viewPath = "UIView/Role", prefabName = "RoleNewChargingPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleAwake = {viewName = "RoleNewAwakeView", viewPath = "UIView/Role", prefabName = "RoleNewAwakePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleRecordCheck =  {viewName = "RoleNewRecordCheckView", viewPath = "UIView/Role", prefabName = "RoleNewRecordCheckPanel", viewLayer = UILAYER.MIDLE},
    RoleNewChangeName =  {viewName = "RoleNewChangeNameView", viewPath = "UIView/Role", prefabName = "RoleNewChangeNamePanel", viewLayer = UILAYER.MIDLE},
    RoleNewChargingGift =  {viewName = "RoleNewChargingGiftView", viewPath = "UIView/Role", prefabName = "RoleNewChargingGiftPanel", viewLayer = UILAYER.MIDLE},
    RoleAwakeAnimator = {viewName = "RoleAwakeAnimatorView", viewPath = "UIView/Role", prefabName = "RoleAwakeAnimatorPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleFriendShipUp = {viewName = "RoleFriendShipUpView", viewPath = "UIView/Role", prefabName = "RoleFriendShipUpPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RoleSendGiftLimit = {viewName = "RoleSendGiftLimitView", viewPath = "UIView/Role", prefabName = "RoleSendGiftLimitPanel", viewLayer = UILAYER.NOTICE},
    EnomiyaSpecialTask = {viewName = "EnomiyaSpecialTaskView", viewPath = "UIView/Role", prefabName = "EnomiyaSpecialTaskPanel", viewLayer = UILAYER.MIDLE},
    --二周年特殊角色機制
    RoleCallConfirm = {viewName = "RoleCallConfirmView", viewPath = "UIView/Role", prefabName = "RoleCallConfirmPanel", viewLayer = UILAYER.MIDLE},
    DragonTask = {viewName = "DragonTaskView", viewPath = "UIView/Role", prefabName = "DragonTaskPanel", viewLayer = UILAYER.MIDLE},
    DragonUnLockTip = {viewName = "DragonUnLockTipView", viewPath = "UIView/Role", prefabName = "DragonUnLockTipPanel", viewLayer = UILAYER.MIDLE},
    RuYueLiShaTask = {viewName = "RuYueLiShaTaskView", viewPath = "UIView/Role", prefabName = "RuYueLiShaTaskPanel", viewLayer = UILAYER.MIDLE},
    GeminiTask = {viewName = "GeminiTaskView", viewPath = "UIView/Role", prefabName = "GeminiTaskPanel", viewLayer = UILAYER.MIDLE},

    --商店
    -- Shop = {viewName = "ShopView", viewPath = "UIView/Shop", prefabName = "ShopPanel", viewLayer = UILAYER.MIDLE},
    Shop = {viewName = "ShopNewView", viewPath = "UIView/Shop", prefabName = "ShopNewPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ShopExchange = {viewName = "ShopExchangeView", viewPath = "UIView/Shop", prefabName = "ShopExchangePanel", viewLayer = UILAYER.MIDLE},
    GiftExchange = {viewName = "GiftExchangeView", viewPath = "UIView/Shop", prefabName = "GiftExchangePanel", viewLayer = UILAYER.MIDLE},
    SkinThemeShow = {viewName = "SkinThemeShowView", viewPath = "UIView/Shop", prefabName = "SkinThemeShowPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MoneyBanking = {viewName = "MoneyBankingView", viewPath = "UIView/Shop", prefabName = "MoneyBankingPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    --背包
    Bagpack = {viewName = "BagpackView", viewPath = "UIView/Bagpack", prefabName = "BagpackPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    RecycleGift = {viewName = "RecycleGiftView", viewPath = "UIView/Bagpack", prefabName = "RecycleGiftPanel", viewLayer = UILAYER.MIDLE},
    GiftSelect = {viewName = "GiftSelectView", viewPath = "UIView/Bagpack", prefabName = "GiftSelectPanel", viewLayer = UILAYER.MIDLE},
    GoodsGetWayInfo =  {viewName = "GoodsGetWayInfoView", viewPath = "UIView/Bagpack", prefabName = "GoodsGetWayInfoPanel", viewLayer = UILAYER.MIDLE},
    GoodsRecycle =  {viewName = "GoodsRecycleView", viewPath = "UIView/Bagpack", prefabName = "GoodsRecyclePanel", viewLayer = UILAYER.MIDLE},
    GoodsBatchConfirm =  {viewName = "GoodsBatchConfirmView", viewPath = "UIView/Bagpack", prefabName = "GoodsBatchConfirmPanel", viewLayer = UILAYER.MIDLE},
    BackPackGuide = {viewName = "BackPackGuideView", viewPath = "UIView/Bagpack", prefabName = "BackPackGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --邮件和公告
    StopServer = {viewName = "StopServerView", viewPath = "UIView/MailAndNotice", prefabName = "StopServerPanel", viewLayer = UILAYER.FX_MIDLE},
    Notice = {viewName = "NoticeNewView", viewPath = "UIView/MailAndNotice", prefabName = "NoticeNewPanel", viewLayer = UILAYER.MIDLE},
    Mail = {viewName = "MailNewView", viewPath = "UIView/MailAndNotice", prefabName = "MailNewPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MailCollectionTip = {viewName = "MailCollectionTipView", viewPath = "UIView/MailAndNotice", prefabName = "MailCollectionTipPanel", viewLayer = UILAYER.MIDLE},

    --Set
    Set = { viewName = "SetView", viewPath = "UIView/Set", prefabName = "SetPanel", viewLayer = UILAYER.MIDLE},
    Contact = {viewName = "ContactView", viewPath = "UIView/Set", prefabName = "ContactPanel", viewLayer = UILAYER.MIDLE},
    DeleteAccount = {viewName = "DeleteAccountView", viewPath = "UIView/Set", prefabName = "DeleteAccountPanel", viewLayer = UILAYER.MIDLE},
    RedeemCode = {viewName = "RedeemCodeView", viewPath = "UIView/Set", prefabName = "RedeemCodePanel", viewLayer = UILAYER.MIDLE},
    AccountDelete = {viewName = "AccountDeleteView", viewPath = "UIView/Set", prefabName = "AccountDeletePanel", viewLayer = UILAYER.MIDLE},
    AccountDeleteLogin = {viewName = "AccountDeleteLoginView", viewPath = "UIView/Set", prefabName = "AccountDeleteLoginPanel", viewLayer = UILAYER.MIDLE},

    --newSet
    GameSet = {viewName = "GameSetView", viewPath = "UIView/GameSet", prefabName = "GameSetPanel", viewLayer = UILAYER.MIDLE},
    PrivacyPop = {viewName = "PrivacyPopView", viewPath = "UIView/GameSet", prefabName = "PrivacyPopPanel", viewLayer = UILAYER.MIDLE},

    --Draw
    Draw = {viewName = "DrawView2", viewPath = "UIView/Draw", prefabName = "DrawPanel2", viewLayer = UILAYER.MIDLE,fullScreen = true},
    DrawContent = {viewName = "DrawContentView", viewPath = "UIView/Draw", prefabName = "DrawContentPanel", viewLayer = UILAYER.MIDLE},
    DrawExchangeList = {viewName = "DrawExchangeListView", viewPath = "UIView/Draw", prefabName = "DrawExchangeListPanel", viewLayer = UILAYER.MIDLE},
    DrawExchange = {viewName = "DrawExchangeView", viewPath = "UIView/Draw", prefabName = "DrawExchangePanel", viewLayer = UILAYER.MIDLE},
    DrawNewPoolSkin = {viewName = "DrawNewPoolSkinView", viewPath = "UIView/Draw", prefabName = "DrawNewPoolSkinPanel", viewLayer = UILAYER.MIDLE},
    DrawConfirm = {viewName = "DrawConfirmView", viewPath = "UIView/Draw", prefabName = "DrawConfirmPanel", viewLayer = UILAYER.MIDLE},
    --以下新版抽卡改动界面
    DrawPaomian = {viewName = "DrawPaomianView", viewPath = "UIView/Draw", prefabName = "DrawPaomianPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    DrawPreview = {viewName = "DrawPreviewView", viewPath = "UIView/Draw", prefabName = "DrawPreviewPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    DrawCard = {viewName = "DrawCardView", viewPath = "UIView/Draw", prefabName = "DrawCardNewPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    DrawResult = {viewName = "DrawResultView", viewPath = "UIView/Draw", prefabName = "DrawResultPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --Guide
    GuideDialog = {viewName = "GuideDialogView", viewPath = "UIView/Guide", prefabName = "GuideDialogPanel", viewLayer = UILAYER.NOTICE,fullScreen = true,banEsc = true},
    GuideMask = {viewName = "GuideMaskView", viewPath = "UIView/Guide", prefabName = "GuideMaskPanel", viewLayer = UILAYER.NOTICE,banEsc = true},
    GuideName = {viewName = "GuideNameView", viewPath = "UIView/Guide", prefabName = "GuideNamePanel", viewLayer = UILAYER.NOTICE,banEsc = true},
    GuideChoose = {viewName = "GuideChooseView", viewPath = "UIView/Guide", prefabName = "GuideChoosePanel", viewLayer = UILAYER.NOTICE,banEsc = true},
    GuideGame = {viewName = "GuideGameView", viewPath = "UIView/Guide", prefabName = "GuideGamePanel", viewLayer = UILAYER.NOTICE,banEsc = true},
    StuGuideExit = {viewName = "StuGuideExitView", viewPath = "UIView/Guide", prefabName = "StuGuideExitPanel", viewLayer = UILAYER.FX_NOTICE},
    GuideReview = {viewName = "GuideReviewView", viewPath = "UIView/Guide", prefabName = "GuideReviewPanel", viewLayer = UILAYER.MIDLE},
    GuideZhenTingWuYi = {viewName = "GuideZhenTingWuYiView", viewPath = "UIView/Guide", prefabName = "GuideZhenTingWuYiPanel", viewLayer = UILAYER.MIDLE},
    GuideWuYiHint  = {viewName = "GuideWuYiHintView", viewPath = "UIView/Guide", prefabName = "GuideWuYiHintPanel", viewLayer = UILAYER.MIDLE},
    PracticePreparation = {viewName = "PracticePreparationView", viewPath = "UIView/Guide", prefabName = "PracticePreparationPanel", viewLayer = UILAYER.MIDLE},
    PracticePreparationQuestion = {viewName = "PracticePreparationQuestionView", viewPath = "UIView/Guide", prefabName = "PracticePreparationQuestionPanel", viewLayer = UILAYER.MIDLE},
    PracticePreparationAnim = {viewName = "PracticePreparationAnimView", viewPath = "UIView/Guide", prefabName = "PracticePreparationAnimPanel", viewLayer = UILAYER.MIDLE},

    --活动
    Activity = {viewName = "ActivityView", viewPath = "UIView/Activity", prefabName = "ActivityPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityPlayGame = {viewName = "ActivityPlayGameView", viewPath = "UIView/Activity", prefabName = "ActivityPlayGamePanel", viewLayer = UILAYER.MIDLE},

    -- 邮箱绑定
    EmailBind = {viewName = "EmailBindView",viewPath = "UIView/Set",prefabName = "EmailBindPanel",viewLayer = UILAYER.TOP},
    BindAccountTips = {viewName = "BindAccountTipView", viewPath = "UIView/Set", prefabName = "BindAccountTipsPanel", viewLayer = UILAYER.FX_MIDLE},

    --Pc支付选择
    PcPay = {viewName = "PcPayView", viewPath = "UIView/Shop", prefabName = "PcPayPanel", viewLayer = UILAYER.TOP},

    --友人房
    FriendRoomMain = {viewName = "FriendRoomMainView", viewPath = "UIView/FriendRoom", prefabName = "FriendRoomMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    FriendRoomReady = {viewName = "FriendRoomReadyView", viewPath = "UIView/FriendRoom", prefabName = "FriendRoomReadyPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    FriendRoomPublic = {viewName = "FriendRoomPublicView", viewPath = "UIView/FriendRoom", prefabName = "FriendRoomPublicPanel", viewLayer = UILAYER.MIDLE},
    FriendRoomCreate = {viewName = "FriendRoomCreateNewView", viewPath = "UIView/FriendRoom", prefabName = "FriendRoomCreateNewPanel", viewLayer = UILAYER.MIDLE},
    FriendRoomChangeRobot = {viewName = "FriendRoomChangeRobotView", viewPath = "UIView/FriendRoom", prefabName = "FriendRoomChangeRobotPanel", viewLayer = UILAYER.MIDLE},

    NormalTip = {viewName = "NormalTipView", viewPath = "UIView/Common", prefabName = "NormalTipPanel", viewLayer = UILAYER.NOTICE},
    --投票
    VoteConfirm = {viewName = "VoteConfirmView", viewPath = "UIView/Vote", prefabName = "VoteConfirmPanel", viewLayer = UILAYER.TOP},
    Vote = {viewName = "VoteView", viewPath = "UIView/Vote", prefabName = "VotePanel", viewLayer = UILAYER.TOP},
    VoteProgress = {viewName = "VoteProgressView", viewPath = "UIView/Vote", prefabName = "VoteProgressPanel", viewLayer = UILAYER.TOP},
    VoteFail = {viewName = "VoteFailView", viewPath = "UIView/Vote", prefabName = "VoteFailPanel", viewLayer = UILAYER.MIDLE},

    --秘密活动
    ActivityHedgeMain = {viewName = "ActivityHedgeMainView", viewPath = "UIView/Activity", prefabName = "ActivityHedgeMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityHedgeTip = {viewName = "ActivityHedgeTipView", viewPath = "UIView/Activity", prefabName = "ActivityHedgeTipPanel", viewLayer = UILAYER.FX_MIDLE},
    ActivityExchange = {viewName = "ActivityExchangeView", viewPath = "UIView/Activity", prefabName = "ActivityExchangePanel", viewLayer = UILAYER.MIDLE},
    ActivityBuySkin = {viewName = "ActivityBuySkinView", viewPath = "UIView/Activity", prefabName = "ActivityBuySkinPanel", viewLayer = UILAYER.MIDLE},
    ActivityLuckResult = {viewName = "ActivityLuckResultView", viewPath = "UIView/Activity", prefabName = "ActivityLuckResultPanel", viewLayer = UILAYER.MIDLE},

    --头像框
    AvatarFrame = {viewName = "AvatarFrameView", viewPath = "UIView/Role", prefabName = "AvatarFramePanel", viewLayer = UILAYER.MIDLE},

    --夏日Live
    ActivitySummerLiveMain =  {viewName = "ActivitySummerLiveMainView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    IceCreamTip = {viewName = "IceCreamTipView", viewPath = "UIView/Activity/SummerLive", prefabName = "IceCreamTipPanel", viewLayer = UILAYER.FX_MIDLE},
    RewardPackagePreview = {viewName = "RewardPackagePreviewView", viewPath = "UIView/Activity/SummerLive", prefabName = "RewardPackagePreviewPanel", viewLayer = UILAYER.NOTICE},
    FasterCreateTip ={viewName = "FasterCreateTipView", viewPath = "UIVUIViewDefiew/Activity/SummerLive", prefabName = "FasterCreateTipPanel", viewLayer = UILAYER.NOTICE},
    SendGift = {viewName = "SendGiftView", viewPath = "UIView/Activity/SummerLive", prefabName = "SendGiftPanel", viewLayer = UILAYER.NOTICE},
    ActivitySummerTip = {viewName = "ActivitySummerTipView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerTipPanel", viewLayer = UILAYER.NOTICE},
    SummerLiveDataDesc = {viewName = "SummerLiveDataDescView", viewPath = "UIView/Activity/SummerLive", prefabName = "SummerLiveDataDescPanel", viewLayer = UILAYER.NOTICE},
    SummerLiveSettlement = {viewName = "ActivitySummerLiveSettlementView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveSettlementPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    SummerLiveChampion = {viewName = "ActivitySummerLiveChampionView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveChampionPanel", viewLayer = UILAYER.MIDLE},
    ActivitySummerLiveStart = {viewName = "ActivitySummerLiveStartView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveStartPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivitySummerLiveGame = {viewName = "ActivitySummerLiveGameView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveGamePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivitySummerLiveGameRank = {viewName = "ActivitySummerLiveGameRankView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveGameRankPanel", viewLayer = UILAYER.MIDLE},
    ActivitySummerLiveGameEnd = {viewName = "ActivitySummerLiveGameEndView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveGameEndPanel", viewLayer = UILAYER.MIDLE},
    ActivitySummerLiveGameStart = {viewName = "ActivitySummerLiveGameStartView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLiveGameStartPanel", viewLayer = UILAYER.MIDLE},

    --任务
    Task =  {viewName = "TaskView", viewPath = "UIView/Task", prefabName = "TaskPanel", viewLayer = UILAYER.DEFUALT,fullScreen = true},
    --一番卷点数
    WelfareTip = {viewName = "WelfareTipView", viewPath = "UIView/Shop", prefabName = "WelfareTipPanel", viewLayer = UILAYER.MIDLE},
    LoginAnim = {viewName = "LoginAnimView", viewPath = "UIView/Login", prefabName = "LoginAnimPanel"},
    --好友
    Friend =  {viewName = "FriendView", viewPath = "UIView/Friend", prefabName = "FriendPanel",fullScreen = true,viewLayer = UILAYER.MIDLE},
    FriendInviteNotice ={viewName = "FriendInviteNoticeView", viewPath = "UIView/Friend", prefabName = "FriendInviteNoticePanel", viewLayer = UILAYER.NOTICE},
    FriendInvite ={viewName = "FriendInviteView", viewPath = "UIView/Friend", prefabName = "FriendInvitePanel", viewLayer = UILAYER.MIDLE},
    FriendRemark = {viewName = "FriendRemarkView", viewPath = "UIView/Friend", prefabName = "FriendRemarkPanel", viewLayer = UILAYER.MIDLE},
    FriendLog = {viewName = "FriendLogView", viewPath = "UIView/Friend", prefabName = "FriendLogPanel", viewLayer = UILAYER.MIDLE},

    --商城可视化
    BgmPreview = {viewName = "BgmPreviewView", viewPath = "UIView/Preview", prefabName = "BgmPreviewPanel", viewLayer = UILAYER.MIDLE},
    TableEquipPreview = {viewName = "TableEquipPreviewView", viewPath = "UIView/Preview", prefabName = "TableEquipPreviewPanel", viewLayer = UILAYER.MIDLE},
    TableEquipPreviewAll = {viewName = "TableEquipPreviewAllView", viewPath = "UIView/Preview", prefabName = "TableEquipPreviewPanel", viewLayer = UILAYER.MIDLE},
    WatchingWindow = {viewName = "WatchingWindowView", viewPath = "UIView/WatchingWindow", prefabName = "WatchingWindowPanel", viewLayer = UILAYER.DEFUALT},
    WatchingWindowOperation = {viewName = "WatchingWindowOperationView", viewPath = "UIView/WatchingWindow", prefabName = "WatchingWindowOperationPanel", viewLayer = UILAYER.TOP,ignoreEsc = true},
    --盂兰盆节活动
    ActivityObon = {viewName = "ActivityObonView", viewPath = "UIView/Activity/Obon", prefabName = "ActivityObonPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --礼包
    SpecialPack = {viewName = "SpecialPackView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackPanel", viewLayer = UILAYER.MIDLE},
    VIPExchange = {viewName = "VIPExchangeView", viewPath = "UIView/GiftPack", prefabName = "VIPExchangePanel", viewLayer = UILAYER.MIDLE},
    VIPExpireReminder = {viewName = "VipExpireReminderView", viewPath = "UIView/GiftPack", prefabName = "VipExpireReminderPanel", viewLayer = UILAYER.NOTICE},
    VIPRewardAnimator = {viewName = "VIPRewardAnimatorView", viewPath = "UIView/GiftPack", prefabName = "VIPRewardAnimatorPanel", viewLayer = UILAYER.NOTICE},
    VIPRule = {viewName = "VIPRuleView", viewPath = "UIView/GiftPack", prefabName = "VIPRulePanel", viewLayer = UILAYER.NOTICE},

    SpecialPackNewGiftPop = {viewName = "SpecialPackNewGiftPopView", viewPath = "UIView/GiftPack", prefabName = "SpecialPackNewGiftPopPanel", viewLayer = UILAYER.MIDLE},

    --擂台活动
    ActivityChallengeMain =  {viewName = "ActivityChallengeMainView", viewPath = "UIView/Activity/Challenge", prefabName = "ActivityChallengeMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityChallengeTip =  {viewName = "ActivityChallengeTipView", viewPath = "UIView/Activity/Challenge", prefabName = "ActivityChallengeTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityChallengeRivalInfo =  {viewName = "ActivityChallengeRivalInfoView", viewPath = "UIView/Activity/Challenge", prefabName = "ActivityChallengeRivalInfoPanel", viewLayer = UILAYER.MIDLE},
    ActivityShopBuy = {viewName = "ActivityShopBuyView",viewPath = "UIView/Activity",prefabName = "ActivityShopBuyPanel", viewLayer = UILAYER.MIDLE},
    --擂台战斗
    ActivityChallengeBattle = {viewName = "ActivityChallengeBattleView",viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeBattlePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityChallengeShowTurn = {viewName = "ActivityChallengeShowTurnView",viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeShowTurnPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityChallengeResult = {viewName = "ActivityChallengeResultView",viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeResultPanel", viewLayer = UILAYER.MIDLE},
    ActivityChallengeOper = {viewName = "ActivityChallengeOperView",viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeOperPanel", viewLayer = UILAYER.MIDLE},
    ActivityChallengeSkillEff = {viewName = "ActivityChallengeSkillEffView",viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeSkillEffPanel", viewLayer = UILAYER.MIDLE},
    ActivityChallengeExit = {viewName = "ActivityChallengeExitView",viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeExitPanel", viewLayer = UILAYER.MIDLE},
    --万圣节活动
    ActivityHalloweenMain = {viewName = "ActivityHalloweenMainView",viewPath = "UIView/Activity/Halloween",prefabName = "ActivityHalloweenMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityHalloweenTip = {viewName = "ActivityHalloweenTipView",viewPath = "UIView/Activity/Halloween",prefabName = "ActivityHalloweenTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityHalloweenCardFace = {viewName = "ActivityHalloweenCardFaceView",viewPath = "UIView/Activity/Halloween",prefabName = "ActivityHalloweenCardFacePanel", viewLayer = UILAYER.MIDLE},
    ActivityHalloweenChapter = {viewName = "ActivityHalloweenChapterView",viewPath = "UIView/Activity/Halloween",prefabName = "ActivityHalloweenChapterPanel", viewLayer = UILAYER.MIDLE},
    ActivityHalloweenStory = {viewName = "ActivityHalloweenStoryView",viewPath = "UIView/Activity/Halloween",prefabName = "ActivityHalloweenStoryPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --大会战 商店
    TournamentShop = {viewName = "TournamentShopView", viewPath = "UIView/Tournament", prefabName = "TournamentShopPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    TournamentOffice = {viewName = "TournamentOfficeView", viewPath = "UIView/Tournament", prefabName = "TournamentOfficePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    TournamentOfficeDetail = {viewName = "TournamentOfficeDetailView", viewPath = "UIView/Tournament", prefabName = "TournamentOfficeDetailPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    OfficeMatching = {viewName = "OfficeMatchingView", viewPath = "UIView/Tournament", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    OfficeMatching3P = {viewName = "OfficeMatchingView", viewPath = "UIView/Tournament", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    OneRoundFightMatch3P = {viewName = "OneRoundFightMatchView", viewPath = "UIView/Activity/OneRoundFight", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    --大奖赛
    TournamentGrandPrixDetail = {viewName = "TournamentOfficeGrandPrixDetailView", viewPath = "UIView/Tournament", prefabName = "TournamentOfficeGrandPrixDetailPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --自建赛
    TournamentBuildHall = {viewName = "TournamentBuildHallView", viewPath = "UIView/Tournament", prefabName = "TournamentBuildHallPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    BuildRoleSearch = {viewName = "BuildRoleSearchView", viewPath = "UIView/Tournament", prefabName = "BuildRoleSearchPanel", viewLayer = UILAYER.MIDLE},

    --测试代码
    CodeTest = {viewName = "CodeTestView", viewPath = "UIView", prefabName = "CodeTestPanel", viewLayer = UILAYER.MIDLE},

    --大会战表格导出
    ExportTable = {viewName = "ExportTableView", viewPath = "UIView/Tournament", prefabName = "ExportTablePanel", viewLayer = UILAYER.MIDLE},
    CommonConfirmBig = {viewName = "CommonConfirmBigView", viewPath = "UIView/Common", prefabName = "CommonConfirmBigPanel", viewLayer = UILAYER.FX_MIDLE},

    --圣诞活动
    ActivityChristmasMain =  {viewName = "ActivityChristmasMainView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityChristmasTask =  {viewName = "ActivityChristmasTaskView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasTaskPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityChristmasExchange =  {viewName = "ActivityChristmasExchangeView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasExchangePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityChristmasPopupShop =  {viewName = "ActivityChristmasPopupShopView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasPopupShopPanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasBattle = {viewName = "ActivityChristmasBattleView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasBattlePanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasPatrol = {viewName = "ActivityChristmasPatrolView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasPatrolPanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasQA = {viewName = "ActivityChristmasQAView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasQAPanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasSpin = {viewName = "ActivityChristmasSpinView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasSpinPanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasRule = {viewName = "ActivityChristmasRuleView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasRulePanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasStory = {viewName = "ActivityChristmasStoryView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasStoryPanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasLetter = {viewName = "ActivityChristmasLetterView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasLetterPanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasFloorAward = {viewName = "ActivityChristmasFloorAwardView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasFloorAwardPanel", viewLayer = UILAYER.MIDLE},
    ActivityChristmasResult = {viewName = "ActivityChristmasResultView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasResultPanel", viewLayer = UILAYER.MIDLE},

    --新年签到
    ActivityNewYear =  {viewName = "ActivityNewYearView", viewPath = "UIView/Activity/NewYear", prefabName = "ActivityNewYearPanel", viewLayer = UILAYER.MIDLE},
    ActivityDrawResult = {viewName = "ActivityDrawResultView", viewPath = "UIView/Activity/NewYear", prefabName = "ActivityDrawResultPanel", viewLayer = UILAYER.MIDLE},

    --年度报告
    AnnualReport =  {viewName = "AnnualReportView", viewPath = "UIView/AnnualReport", prefabName = "AnnualReportPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    AnnualSelectWord =  {viewName = "AnnualSelectWordView", viewPath = "UIView/AnnualReport", prefabName = "AnnualSelectWordPanel", viewLayer = UILAYER.MIDLE},

    --周年庆活动
    ActivityAnniversaryMain = {viewName = "ActivityAnniversaryMainView", viewPath = "UIView/Activity/Anniversary", prefabName = "ActivityAnniversaryMainPanel", viewLayer = UILAYER.MIDLE},
    ActivityAnniversaryShop = {viewName = "ActivityAnniversaryShopView", viewPath = "UIView/Activity/Anniversary", prefabName = "ActivityAnniversaryShopPanel", viewLayer = UILAYER.MIDLE},
    ActivityAnniversaryEdit = {viewName = "ActivityAnniversaryEditView", viewPath = "UIView/Activity/Anniversary", prefabName = "ActivityAnniversaryEditPanel", viewLayer = UILAYER.MIDLE},
    ActivityAnniversaryTip = {viewName = "ActivityAnniversaryTipView", viewPath = "UIView/Activity/Anniversary", prefabName = "ActivityAnniversaryTipPanel", viewLayer = UILAYER.MIDLE},

    --白色情人节
    ActivityWhiteLoverMain = {viewName = "ActivityWhiteLoverMainView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityWhiteLoverStory = {viewName = "ActivityWhiteLoverStoryView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverStoryPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityWhiteLoverBattle = {viewName = "ActivityWhiteLoverBattleView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverBattlePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityWhiteLoverTask = {viewName = "ActivityWhiteLoverTaskView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverTaskPanel", viewLayer = UILAYER.MIDLE},
    ActivityWhiteLoverLevel = {viewName = "ActivityWhiteLoverLevelView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverLevelPanel", viewLayer = UILAYER.MIDLE},
    ActivityWhiteLoverTip = {viewName = "ActivityWhiteLoverTipView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityWhiteLoverGuide = {viewName = "ActivityWhiteLoverGuideView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverGuidePanel", viewLayer = UILAYER.MIDLE},
    ActivityWhiteLoverWatch = {viewName = "ActivityWhiteLoverWatchView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverWatchPanel", viewLayer = UILAYER.MIDLE},
    ActivityWhiteLoverEnvelope = {viewName = "ActivityWhiteLoverEnvelopeView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverEnvelopePanel", viewLayer = UILAYER.MIDLE},


    --特别推荐，情人节礼包
    SpecialBagBuy = {viewName = "SpecialBagBuyView", viewPath = "UIView/GiftPack", prefabName = "SpecialBagBuyPanel", viewLayer = UILAYER.MIDLE},

    --帮助界面
    GameHelp = {viewName = "GameHelpView", viewPath = "UIView/GameHelp", prefabName = "GameHelpPanel", viewLayer = UILAYER.MIDLE},
    GameHelpDetail = {viewName = "GameHelpDetailView", viewPath = "UIView/GameHelp", prefabName = "GameHelpDetailPanel", viewLayer = UILAYER.MIDLE},

    --shacode help
    ShaCodeTip = {viewName = "ShaCodeTipView",viewPath = "UIView/Replay",prefabName = "ShaCodeTipPanel",viewLayer = UILAYER.MIDLE},
    --方案
    TournamentCustomPlan = {viewName = "TournamentCustomPlanView",viewPath = "UIView/Tournament",prefabName = "TournamentCustomPlanPanel",viewLayer = UILAYER.MIDLE},
    TournamentCreatePlan = {viewName = "TournamentCreatePlanView",viewPath = "UIView/Tournament",prefabName = "TournamentCreatePlanPanel",viewLayer = UILAYER.MIDLE},
    --樱花祭
    ActivityCherryTip = {viewName = "ActivityCherryTipView", viewPath = "UIView/Activity/Cherry", prefabName = "ActivityCherryTipPanel", viewLayer = UILAYER.MIDLE},

    ShareScreen = {viewName = "ShareScreenView", viewPath = "UIView/ScreenShare", prefabName = "ShareScreenPanel", viewLayer = UILAYER.MIDLE},

    --役满周榜
    RankWeekVideoCoin = {viewName = "RankWeekVideoCoinView", viewPath = "UIView/RankWeekYiman", prefabName = "RankWeekVideoCoinPanel",viewLayer = UILAYER.TOP},
    RankWeekVideoLike = {viewName = "RankWeekVideoLikeView", viewPath = "UIView/RankWeekYiman", prefabName = "RankWeekVideoLikePanel",viewLayer = UILAYER.TOP},

    --成就
    AchievementMain = {viewName = "AchievementMainView", viewPath = "UIView/Achievement", prefabName = "AchievementMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    AchievementEditor = {viewName = "AchievementEditorView", viewPath = "UIView/Achievement", prefabName = "AchievementEditorPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    AchievementCollection = {viewName = "AchievementCollectionView", viewPath = "UIView/Achievement", prefabName = "AchievementCollectionPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    AchievementSelect = {viewName = "AchievementSelectView", viewPath = "UIView/Achievement", prefabName = "AchievementSelectPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    AchievementContent = {viewName = "AchievementContentView", viewPath = "UIView/Achievement", prefabName = "AchievementContentPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    AchievementInfo = {viewName = "AchievementInfoView", viewPath = "UIView/Achievement", prefabName = "AchievementInfoPanel", viewLayer = UILAYER.MIDLE},
    AchievementNotice = {viewName = "AchievementNoticeView", viewPath = "UIView/Achievement", prefabName = "AchievementNoticePanel", viewLayer = UILAYER.NOTICE},

    --1.5周年活动
    ActivityCruiseShipMain = {viewName = "ActivityCruiseShipMainView", viewPath = "UIView/Activity/CruiseShip", prefabName = "ActivityCruiseShipMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityCruiseShipTask = {viewName = "ActivityCruiseShipTaskView", viewPath = "UIView/Activity/CruiseShip", prefabName = "ActivityCruiseShipTaskPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityCruiseShipTurntable = {viewName = "ActivityCruiseShipTurntableView", viewPath = "UIView/Activity/CruiseShip", prefabName = "ActivityCruiseShipTurntablePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityCruiseShipInfo = {viewName = "ActivityCruiseShipInfoView", viewPath = "UIView/Activity/CruiseShip", prefabName = "ActivityCruiseShipInfoPanel", viewLayer = UILAYER.MIDLE},
    ActivityCruiseShipTip = {viewName = "ActivityCruiseShipTipView", viewPath = "UIView/Activity/CruiseShip", prefabName = "ActivityCruiseShipTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityCruiseShipStart = {viewName = "ActivityCruiseShipStartView", viewPath = "UIView/Activity/CruiseShip", prefabName = "ActivityCruiseShipStartPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --麻雀最强战
    MahjongStrongest = { viewName = "MahjongStrongestView", viewPath = "UIView/Activity/MahjongStrongest", prefabName = "MahjongStrongestPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MahjongStrongestRule = { viewName = "MahjongStrongestRuleView", viewPath = "UIView/Activity/MahjongStrongest", prefabName = "MahjongStrongestRulePanel", viewLayer = UILAYER.MIDLE},

    --一局战
    ActivityOneRoundFight = {viewName = "ActivityOneRoundFightView", viewPath = "UIView/Activity/OneRoundFight", prefabName = "ActivityOneRoundFightPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityOneRoundFightReward = {viewName = "ActivityOneRoundFightRewardView", viewPath = "UIView/Activity/OneRoundFight", prefabName = "ActivityOneRoundFightRewardPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --回归sys
    ComeBackMain = {viewName = "ComeBackMainView", viewPath = "UIView/ComeBack", prefabName = "ComeBackMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ComeBackCard = {viewName = "ComeBackCardView", viewPath = "UIView/ComeBack", prefabName = "ComeBackCardPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ComeBackTask = {viewName = "ComeBackTaskView", viewPath = "UIView/ComeBack", prefabName = "ComeBackTaskPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ComeBackStory = {viewName = "ComeBackStoryView", viewPath = "UIView/ComeBack", prefabName = "ComeBackStoryPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ComeBackCheckIn = {viewName = "ComeBackCheckInView", viewPath = "UIView/ComeBack", prefabName = "ComeBackCheckInPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ComeBackGiftBag = {viewName = "ComeBackGiftBagView", viewPath = "UIView/ComeBack", prefabName = "ComeBackGiftBagPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ComeBackGiftBagInfo = {viewName = "ComeBackGiftBagInfoView", viewPath = "UIView/ComeBack", prefabName = "ComeBackGiftBagInfoPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ComeBackSurvey = {viewName = "ComeBackSurveyView", viewPath = "UIView/ComeBack", prefabName = "ComeBackSurveyPanel", viewLayer = UILAYER.MIDLE},

    --联动活动 LycorisRecoil
    ActivityLycorisRecoilMain = {viewName = "ActivityLycorisRecoilMainView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityLycorisRecoilStart = {viewName = "ActivityLycorisRecoilStartView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilStartPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityLycorisRecoilTask = {viewName = "ActivityLycorisRecoilTaskView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilTaskPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityLycorisRecoilGame = {viewName = "ActivityLycorisRecoilGameView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilGamePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityLycorisRecoilSupply = {viewName = "ActivityLycorisRecoilSupplyView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilSupplyPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityLycorisRecoilTip = {viewName = "ActivityLycorisRecoilTipView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilTipPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityLycorisRecoilIntelligence = {viewName = "ActivityLycorisRecoilIntelligenceView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilIntelligencePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityLycorisRecoilGameRank = {viewName = "ActivityLycorisRecoilGameRankView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilGameRankPanel", viewLayer = UILAYER.MIDLE},
    ActivityLycorisRecoilFriendRank = {viewName = "ActivityLycorisRecoilFriendRankView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilFriendRankPanel", viewLayer = UILAYER.MIDLE},
    -- ActivityLycorisRecoilGameState = {viewName = "ActivityLycorisRecoilGameStateView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilGameStatePanel", viewLayer = UILAYER.MIDLE},
    ActivityLycorisRecoilGameTip = {viewName = "ActivityLycorisRecoilGameTipView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilGameTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityLycorisRecoilRoom = {viewName = "ActivityLycorisRecoilRoomView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilRoomPanel", viewLayer = UILAYER.OPERATE},
    ActivityLycorisRecoilConfirm = {viewName = "ActivityLycorisRecoilConfirmView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilConfirmPanel", viewLayer = UILAYER.MIDLE},
    ActivityLycorisRecoilNotice = {viewName = "ActivityLycorisRecoilNoticeView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilNoticePanel", viewLayer = UILAYER.MIDLE},
    ActivityLycorisRecoilGameOver = {viewName = "ActivityLycorisRecoilGameOverView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilGameOverPanel", viewLayer = UILAYER.MIDLE},
    ActivityLcTip = {viewName = "ActivityLcTipView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLcTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityLcCreate = {viewName = "ActivityLcCreateView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLcCreatePanel", viewLayer = UILAYER.MIDLE},


    --风林火山活动
    StarActivity = { viewName = "StarActivityMainView", viewPath = "UIView/StarActivity", prefabName = "StarActivityPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    StarActivityRule = { viewName = "StarActivityRuleView", viewPath = "UIView/StarActivity", prefabName = "StarActivityRulePanel", viewLayer = UILAYER.MIDLE},
    StarActivityTask = { viewName = "StarActivityTaskView", viewPath = "UIView/StarActivity", prefabName = "StarActivityTaskPanel", viewLayer = UILAYER.MIDLE},
    StarActivityRankMain = { viewName = "StarActivityRankMainView", viewPath = "UIView/StarActivity", prefabName = "StarActivityRankMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    StarActivityRankDetail = { viewName = "StarActivityRankDetailView", viewPath = "UIView/StarActivity", prefabName = "StarActivityRankDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    StarActivityRankRule = { viewName = "StarActivityRankRuleView", viewPath = "UIView/StarActivity", prefabName = "StarActivityRankRulePanel", viewLayer = UILAYER.MIDLE},
    StarActivityMainDetail = { viewName = "StarActivityMainDetailView", viewPath = "UIView/StarActivity", prefabName = "StarActivityMainDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    StarActivityMainMeeting = { viewName = "StarActivityMainMeetingView", viewPath = "UIView/StarActivity", prefabName = "StarActivityMainMeetingPanel", viewLayer = UILAYER.MIDLE},
    StarActivityMeetingRule = { viewName = "StarActivityMeetingRuleView", viewPath = "UIView/StarActivity", prefabName = "StarActivityMeetingRulePanel", viewLayer = UILAYER.MIDLE},
    StarActivityPre = { viewName = "StarActivityPreRewardView", viewPath = "UIView/StarActivity", prefabName = "StarActivityPreRewardPanel", viewLayer = UILAYER.MIDLE},
    StarActivityRecord = { viewName = "StarActivityRecordView", viewPath = "UIView/StarActivity", prefabName = "StarActivityRecordPanel", viewLayer = UILAYER.MIDLE},
    StarActivityPop = { viewName = "StarActivityPopView", viewPath = "UIView/StarActivity", prefabName = "StarActivityPopPanel", viewLayer = UILAYER.MIDLE},
    StarActivityRace = { viewName = "StarActivityRaceView", viewPath = "UIView/StarActivity", prefabName = "StarActivityRacePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    StarActivityTeam = { viewName = "StarActivityTeamView", viewPath = "UIView/StarActivity", prefabName = "StarActivityTeamPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    StarActivityRacePre = { viewName = "StarActivityRacePreView", viewPath = "UIView/StarActivity", prefabName = "StarActivityRacePrePanel", viewLayer = UILAYER.MIDLE},
    StarActivityShop = { viewName = "StarActivityShopView", viewPath = "UIView/StarActivity", prefabName = "StarActivityShopPanel", viewLayer = UILAYER.MIDLE},
    StarActivityPersonalReward = { viewName = "StarActivityPersonalRewardView", viewPath = "UIView/StarActivity", prefabName = "StarActivityPersonalRewardPanel", viewLayer = UILAYER.MIDLE},
    StarActivityTeamRaceReward = { viewName = "StarActivityTeamRaceRewardView", viewPath = "UIView/StarActivity", prefabName = "StarActivityTeamRaceRewardPanel", viewLayer = UILAYER.MIDLE},
    StarActivityTeamGiftTip = { viewName = "StarActivityTeamGiftTipView", viewPath = "UIView/StarActivity", prefabName = "StarActivityTeamGiftTipPanel", viewLayer = UILAYER.MIDLE},
    StarActivityPreReward = { viewName = "StarActivityPreRewardView", viewPath = "UIView/StarActivity", prefabName = "StarActivityPreRewardPanel", viewLayer = UILAYER.MIDLE},

    --极速狂飙活动
    ActivityFuriousSprint = {viewName = "ActivityFuriousSprintView", viewPath = "UIView/Activity/FuriousSprint", prefabName = "ActivityFuriousSprintPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityFuriousSprintRule = {viewName = "ActivityFuriousSprintRuleView", viewPath = "UIView/Activity/FuriousSprint", prefabName = "ActivityFuriousSprintRulePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --邀请活动
    ActivityInviteShare = { viewName = "ActivityInviteShareView", viewPath = "UIView/Activity/ActivityInvite", prefabName = "ActivityInviteSharePanel", viewLayer = UILAYER.MIDLE},
    ActivityInviteRule = { viewName = "ActivityInviteRuleView", viewPath = "UIView/Activity/ActivityInvite", prefabName = "ActivityInviteRulePanel", viewLayer = UILAYER.MIDLE},

    --新人队长试炼
    NewCaptainQuestion = { viewName = "NewCaptainQuestionView", viewPath = "UIView/NewCaptainTask", prefabName = "NewCaptainQuestionPanel", viewLayer = UILAYER.MIDLE},
    NewCaptainTask = { viewName = "NewCaptainTaskView", viewPath = "UIView/NewCaptainTask", prefabName = "NewCaptainTaskPanel", viewLayer = UILAYER.DEFUALT},
    NewCaptainSignature = { viewName = "NewCaptainSignatureView", viewPath = "UIView/NewCaptainTask", prefabName = "NewCaptainSignaturePanel", viewLayer = UILAYER.MIDLE},
    NewCaptainHelp = { viewName = "NewCaptainHelpView", viewPath = "UIView/NewCaptainTask", prefabName = "NewCaptainHelpPanel", viewLayer = UILAYER.MIDLE},
    NewCaptainChangeSign = { viewName = "NewCaptainChangeSignView", viewPath = "UIView/NewCaptainTask", prefabName = "NewCaptainChangeSignPanel", viewLayer = UILAYER.MIDLE},
    NewCaptainSignHelp = { viewName = "NewCaptainSignHelpView", viewPath = "UIView/NewCaptainTask", prefabName = "NewCaptainSignHelpPanel", viewLayer = UILAYER.MIDLE},

    --必杀技预览
    SkillPreview = { viewName = "SkillPreviewView", viewPath = "UIView/Preview", prefabName = "SkillPreviewPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    HallBgPreview =  { viewName = "HallBgPreviewView", viewPath = "UIView/Preview", prefabName = "HallBgPreviewPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    ShopBuyHallBg = {viewName = "ShopBuyHallBgView", viewPath = "UIView/Shop", prefabName = "ShopBuyHallBgPanel", viewLayer = UILAYER.MIDLE},

    --游戏的标识
    LiveModelTag = {viewName = "LiveModelTagView", viewPath = "UIView/GameSet", prefabName = "LiveModelTagPanel", viewLayer = UILAYER.FX_NOTICE},
    --任意提示
    TipAnyWhere = {viewName = "TipAnyWhereView", viewPath = "UIView/GameSet", prefabName = "TipAnyWherePanel", viewLayer = UILAYER.MIDLE},
    
    --2023圣诞节活动
    ActivityMagicRealmMain = { viewName = "ActivityMagicRealmMainView", viewPath = "UIView/Activity/MagicRealm", prefabName = "ActivityMagicRealmMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityMagicRealmTask = { viewName = "ActivityMagicRealmTaskView", viewPath = "UIView/Activity/MagicRealm", prefabName = "ActivityMagicRealmTaskPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityMagicRealmPocket = { viewName = "ActivityMagicRealmPocketView", viewPath = "UIView/Activity/MagicRealm", prefabName = "ActivityMagicRealmPocketPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityMagicRealmTip = { viewName = "ActivityMagicRealmTipView", viewPath = "UIView/Activity/MagicRealm", prefabName = "ActivityMagicRealmTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityMagicRealmStart = { viewName = "ActivityMagicRealmStartView", viewPath = "UIView/Activity/MagicRealm", prefabName = "ActivityMagicRealmStartPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityMagicRealmStory = { viewName = "ActivityMagicRealmStoryView", viewPath = "UIView/Activity/MagicRealm", prefabName = "ActivityMagicRealmStoryPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --2023圣诞节活动小游戏
    MiniGameSimulatedEnter = { viewName = "MiniGameSimulatedEnterView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedEnterPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MiniGameSimulatedRank = { viewName = "MiniGameSimulatedRankView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedRankPanel", viewLayer = UILAYER.MIDLE},
    MiniGameSimulatedBusiness = { viewName = "MiniGameSimulatedBusinessView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedBusinessPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MiniGameSimulatedStart = { viewName = "MiniGameSimulatedStartView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedStartPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MiniGameSimulatedAchievement = { viewName = "MiniGameSimulatedAchievementView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedAchievementPanel", viewLayer = UILAYER.MIDLE},
    MiniGameSimulatedStory = { viewName = "MiniGameSimulatedStoryView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedStoryPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MiniGameSimulatedSettlement = { viewName = "MiniGameSimulatedSettlementView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedSettlementPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MiniGameSimulatedChoose = { viewName = "MiniGameSimulatedChooseView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedChoosePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MiniGameSimulatedResult = { viewName = "MiniGameSimulatedResultView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedResultPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MiniGameSimulatedDayEnd = { viewName = "MiniGameSimulatedDayEndView", viewPath = "UIView/MiniGame/Simulated", prefabName = "MiniGameSimulatedDayEndPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --剧情
    StoryInterpretation = { viewName = "StoryInterpretationView", viewPath = "UIView/KindFungus", prefabName = "StoryInterpretationPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    StoryLog = { viewName = "StoryLogView", viewPath = "UIView/KindFungus", prefabName = "StoryLogPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
    DrStoryLog = { viewName = "DRStoryLogView", viewPath = "UIView/KindFungus", prefabName = "DrStoryLogPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
    AkStoryLog = { viewName = "StoryLogView", viewPath = "UIView/KindFungus", prefabName = "AkStoryLogPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},


    StorySkip = { viewName = "StorySkipView", viewPath = "UIView/KindFungus", prefabName = "StorySkipPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
    --二周年-音律华章
    MelodyMain = { viewName = "MelodyMainView", viewPath = "UIView/Activity/Melody", prefabName = "MelodyMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MelodyTask = { viewName = "MelodyTaskView", viewPath = "UIView/Activity/Melody", prefabName = "MelodyTaskPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MelodyPurchase = { viewName = "MelodyPurchaseView", viewPath = "UIView/Activity/Melody", prefabName = "MelodyPurchasePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MelodyReviewPlot = { viewName = "MelodyReviewPlotView", viewPath = "UIView/Activity/Melody", prefabName = "MelodyReviewPlotPanel", viewLayer = UILAYER.MIDLE},
    MelodyRule = { viewName = "MelodyRuleView", viewPath = "UIView/Activity/Melody", prefabName = "MelodyRulePanel", viewLayer = UILAYER.MIDLE},
    MelodyHelp = { viewName = "MelodyHelpView", viewPath = "UIView/Activity/Melody", prefabName = "MelodyHelpPanel", viewLayer = UILAYER.MIDLE},
    MelodyOpeningAni = { viewName = "MelodyOpeningAniView", viewPath = "UIView/Activity/Melody", prefabName = "MelodyOpeningAniPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   --MO聯動小游戲
   MemoriesOfRainGame = { viewName = "MemoriesOfRainGameView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainGamePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   MemoriesOfRainStory = { viewName = "MemoriesOfRainStoryView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainStoryPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   MemoriesOfRainLucky = { viewName = "MemoriesOfRainLuckyView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainLuckyPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
   MemoriesOfRainDice = { viewName = "MemoriesOfRainDiceView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainDicePanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
   MemoriesOfRainQuestion = { viewName = "MemoriesOfRainQuestionView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainQuestionPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
   MemoriesOfRainShop = { viewName = "MemoriesOfRainShopView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainShopPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
   MemoriesOfRainReward = { viewName = "MemoriesOfRainRewardView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainRewardPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
   MemoriesOfRainFragment = { viewName = "MemoriesOfRainFragmentView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainFragmentPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
   MemoriesOfRainConvert = { viewName = "MemoriesOfRainConvertView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainConvertPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
   MemoriesOfRainSunnyDoll = { viewName = "MemoriesOfRainSunnyDollView", viewPath = "UIView/MiniGame/MemoryOfRain", prefabName = "MemoriesOfRainSunnyDollPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},

  --信誉系统
   CreditSystemMain = { viewName = "CreditSystemMainView", viewPath = "UIView/CreditSystem", prefabName = "CreditSystemMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   CreditSystemRule = { viewName = "CreditSystemRuleView", viewPath = "UIView/CreditSystem", prefabName = "CreditSystemRulePanel", viewLayer = UILAYER.MIDLE},
   CreditSystemRecord = { viewName = "CreditSystemRecordView", viewPath = "UIView/CreditSystem", prefabName = "CreditSystemRecordPanel", viewLayer = UILAYER.MIDLE},
   CreditSystemLvlDes = { viewName = "CreditSystemLvlDesView", viewPath = "UIView/CreditSystem", prefabName = "CreditSystemLvlDesPanel", viewLayer = UILAYER.MIDLE},
   CreditReportPlayer = { viewName = "CreditReportPlayerView", viewPath = "UIView/CreditSystem", prefabName = "CreditReportPlayerPanel", viewLayer = UILAYER.MIDLE},
   CreditSystemHangUpSmall = { viewName = "CreditSystemHangUpSmallView", viewPath = "UIView/CreditSystem", prefabName = "CreditSystemHangUpSmallPanel", viewLayer = UILAYER.TOP},
   CreditSystemHangUpBig = { viewName = "CreditSystemHangUpBigView", viewPath = "UIView/CreditSystem", prefabName = "CreditSystemHangUpBigPanel", viewLayer = UILAYER.MIDLE},

   --指令战
   DirectiveLog = {viewName = "DirectiveLogView", viewPath = "UIView/Room/Common", prefabName = "DirectiveLogPanel", viewLayer = UILAYER.MIDLE},
   --场地卡指示
   DirectiveReady = {viewName = "DirectiveReadyView", viewPath = "UIView/Room/Common", prefabName = "DirectiveReadyPanel", viewLayer = UILAYER.MIDLE},
   --手牌信息
   DirectiveStart = {viewName = "DirectiveStartView", viewPath = "UIView/Room/Common", prefabName = "DirectiveStartPanel", viewLayer = UILAYER.MIDLE},
   --反制干扰
   DirectiveWreck = {viewName = "DirectiveWreckView", viewPath = "UIView/Room/Common", prefabName = "DirectiveWreckPanel", viewLayer = UILAYER.MIDLE},
   --补牌
   DirectiveReplenish = {viewName = "DirectiveReplenishView", viewPath = "UIView/Room/Common", prefabName = "DirectiveReplenishPanel", viewLayer = UILAYER.MIDLE},
   --针对角色使用
   DirectiveSelectPlayer =  {viewName = "DirectiveSelectPlayerView", viewPath = "UIView/Room/Common", prefabName = "DirectiveSelectPlayerPanel", viewLayer = UILAYER.MIDLE},
   --指令卡描述信息
   DirectiveCardInfo =  {viewName = "DirectiveCardInfoView", viewPath = "UIView/Room/Common", prefabName = "DirectiveCardInfoPanel", viewLayer = UILAYER.MIDLE},
   --手牌操作信息
   DirectiveCardOper = {viewName = "DirectiveCardOperView", viewPath = "UIView/Room/Common", prefabName = "DirectiveCardOperPanel", viewLayer = UILAYER.OPERATE},
   --指令战匹配
   DirectiveMatching =  {viewName = "DirectiveMatchingView", viewPath = "UIView/Room/Common", prefabName = "OfficeMatchingPanel", viewLayer = UILAYER.MIDLE},
   --指令状态信息
   DirectiveStateInfo = {viewName = "DirectiveStateInfoView", viewPath = "UIView/Room/Common", prefabName = "DirectiveStateInfoPanel", viewLayer = UILAYER.MIDLE},
   --指令听牌提示
   DirectiveTingTip = {viewName = "DirectiveTingTipView", viewPath = "UIView/Room/Common", prefabName = "DirectiveTingTipPanel", viewLayer = UILAYER.MIDLE},

   --独珍服饰店
   ActivityClothDrawMain = {viewName = "ActivityClothDrawMainView", viewPath = "UIView/Activity/ClothDraw", prefabName = "ActivityClothDrawMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   ActivityClothDrawTip = {viewName = "ActivityClothDrawTipView", viewPath = "UIView/Activity/ClothDraw", prefabName = "ActivityClothDrawTipPanel", viewLayer = UILAYER.MIDLE},
   ActivityClothDrawProbability = {viewName = "ActivityClothDrawProbabilityView", viewPath = "UIView/Activity/ClothDraw", prefabName = "ActivityClothDrawProbabilityPanel", viewLayer = UILAYER.MIDLE},

   --不间断讨论
   DRDiscussionStart = {viewName = "DRDiscussionStartView", viewPath = "UIView/MiniGame/Discussion", prefabName = "DRDiscussionStartPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   DRDiscussionGuide = {viewName = "DRDiscussionGuideView", viewPath = "UIView/MiniGame/Discussion", prefabName = "DRDiscussionGuidePanel", viewLayer = UILAYER.MIDLE},
   DRDiscussionMain = {viewName = "DRDiscussionMainView", viewPath = "UIView/MiniGame/Discussion", prefabName = "DRDiscussionMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   DRDiscussionAbout = {viewName = "DRDiscussionAboutView", viewPath = "UIView/MiniGame/Discussion", prefabName = "DRDiscussionAboutPanel", viewLayer = UILAYER.MIDLE},
   DRDiscussionFireTip = {viewName = "DRDiscussionFireTipView", viewPath = "UIView/MiniGame/Discussion", prefabName = "DRDiscussionFireTipPanel", viewLayer = UILAYER.MIDLE},

   --高级队长助手
   CustomerService = {viewName = "CustomerServiceView", viewPath = "UIView/Shop", prefabName = "CustomerServicePanel", viewLayer = UILAYER.MIDLE},

    --合成麻将小游戏
    DropMjGame = {viewName = "DropMjGameView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DropMjGameItemSelect = {viewName = "DropMjGameItemSelectView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameItemSelectPanel", viewLayer = UILAYER.MIDLE},
    DropMjGameSetting = {viewName = "DropMjGameSettingView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameSettingPanel", viewLayer = UILAYER.MIDLE},
    DropMjGameOver = {viewName = "DropMjGameOverView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameOverPanel", viewLayer = UILAYER.MIDLE},
    DropMjGameHelp = {viewName = "DropMjGameHelpView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameHelpPanel", viewLayer = UILAYER.MIDLE},
    DropMjGameGameResult = {viewName = "DropMjGameGameResultView", viewPath = "UIView/DropMjGame", prefabName = "GameResultSinglePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DropMjGameGameResultCheat = {viewName = "DropMjGameGameResultCheatView", viewPath = "UIView/DropMjGame", prefabName = "GameResultCheatPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DropMjGameActivity = {viewName = "DropMjGameActivityView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameActivityPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    DropMjGameRank = {viewName = "DropMjGameRankView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameRankPanel", viewLayer = UILAYER.MIDLE},
    DropMjGamePropItemTips = {viewName = "DropMjGamePropItemTipsView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGamePropItemTipsPanel", viewLayer = UILAYER.MIDLE},
    DropMjGameBuffSelect = {viewName = "DropMjGameBuffSelectView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameBuffSelectPanel", viewLayer = UILAYER.MIDLE},
    DropMjGameMain = {viewName = "DropMjGameMainView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --SG联动
    ActivitySgMain = {escHandler = "OnClickClose",viewName = "ActivitySgMainView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivitySgTask = {viewName = "ActivitySgTaskView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivitySgGameEnter = {viewName = "ActivitySgGameEnterView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgGameEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivitySgWalking = {viewName = "ActivitySgWalkingView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgWalkingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivitySgWatch = {viewName = "ActivitySgWatchView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgWatchPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivitySgGameRank = {viewName = "ActivitySgGameRankView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgGameRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivitySgTip = {viewName = "ActivitySgTipView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivitySgGuide = {viewName = "ActivitySgGuideView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivitySgStart = {viewName = "ActivitySgStartView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgStartPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivitySgEnd = {viewName = "ActivitySgEndView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgEndPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --客服系统
    CustomerSystem = {viewName = "CustomerSystemView", viewPath = "UIView/CustomerSystem", prefabName = "CustomerSystemPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    CustomerEmoji = {viewName = "CustomerEmojiView", viewPath = "UIView/CustomerSystem", prefabName = "CustomerEmojiPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --台麻玩法
    TaiwanMahjongEnter = {viewName = "TaiwanMahjongEnterView", viewPath = "UIView/LeisureGames/TaiwanMahjong", prefabName = "TaiwanMahjongEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TaiwanMahjongRule= {viewName = "TaiwanMahjongRuleView", viewPath = "UIView/LeisureGames/TaiwanMahjong", prefabName = "TaiwanMahjongRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TaiwanMahjongSeat = {viewName = "TaiwanMahjongSeatView", viewPath = "UIView/LeisureGames/TaiwanMahjong", prefabName = "TaiwanMahjongSeatPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TaiwanMahjongMatching = {viewName = "TaiwanMahjongMatchingView", viewPath = "UIView/LeisureGames/TaiwanMahjong", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TaiwanMahjongGameStart = {viewName = "TaiwanMahjongGameStartView", viewPath = "UIView/LeisureGames/TaiwanMahjong", prefabName = "TaiwanMahjongGameStartPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- 吃豆人
    PacManGame = {viewName = "PacManGameView", viewPath = "UIView/PacMan", prefabName = "PacManGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    PacManGameStop = {viewName = "PacManGameStopView", viewPath = "UIView/PacMan", prefabName = "PacManGameStopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},


   --独珍服饰 元道雪
   ActivityYdxDrawMain = {viewName = "ActivityYdxDrawMainView", viewPath = "UIView/Activity/YdxDraw", prefabName = "ActivityYdxDrawMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
   ActivityYdxDrawTip = {viewName = "ActivityYdxDrawTipView", viewPath = "UIView/Activity/YdxDraw", prefabName = "ActivityYdxDrawTipPanel", viewLayer = UILAYER.MIDLE},
   ActivityYdxDrawProbability = {viewName = "ActivityYdxDrawProbabilityView", viewPath = "UIView/Activity/YdxDraw", prefabName = "ActivityYdxDrawProbabilityPanel", viewLayer = UILAYER.MIDLE},

   ---皮肤游戏
   SkinYdxGame = {viewName = "SkinYdxGameView", viewPath = "UIView/SkinGame/Ydx", prefabName = "SkinYdxGamePanel", viewLayer = UILAYER.MIDLE},

   --对局总结
   MatchSummarize = {viewName = "MatchSummarizeView", viewPath = "UIView/Room/Result", prefabName = "MatchSummarizePanel", viewLayer = UILAYER.MIDLE},

    -- AK二人麻将
    AK2PMain = {viewName = "AK2PMainView", viewPath = "UIView/AK2P", prefabName = "AK2PMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AK2PMatching = {viewName = "AK2PMatchingView", viewPath = "UIView/AK2P", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AK2PFriendCreate = {viewName = "AK2PFriendCreateView", viewPath = "UIView/AK2P", prefabName = "AK2PFriendCreatePanel", viewLayer = UILAYER.MIDLE},
    AK2PFriendReady = {viewName = "AK2PFriendReadyView", viewPath = "UIView/AK2P", prefabName = "AK2PFriendReadyPanel", viewLayer = UILAYER.MIDLE},
    AK2PRank = {viewName = "AK2PRankView", viewPath = "UIView/AK2P", prefabName = "AK2PRankPanel", viewLayer = UILAYER.MIDLE},
    AK2PGuessMahjong = {viewName = "AK2PGuessMahjongView", viewPath = "UIView/AK2P", prefabName = "AK2PGuessMahjongPanel", viewLayer = UILAYER.OPERATE},
    AK2PStageChange = {viewName = "AK2PStageChangeView", viewPath = "UIView/AK2P", prefabName = "AK2PStageChangePanel", viewLayer = UILAYER.OPERATE},
    AK2PGuessResult = {viewName = "AK2PGuessResultView", viewPath = "UIView/AK2P", prefabName = "AK2PGuessResultPanel", viewLayer = UILAYER.OPERATE, fullScreen = true},
    AK2PActivityMain = {viewName = "AK2PActivityMainView", viewPath = "UIView/AK2P", prefabName = "AK2PActivityMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AK2PDirectTips = {viewName = "AK2PDirectTipsView", viewPath = "UIView/AK2P", prefabName = "AK2PDirectTipsPanel", viewLayer = UILAYER.FX_MIDLE},
    AK2PTask = {viewName = "AK2PTaskView", viewPath = "UIView/AK2P", prefabName = "AK2PTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AK2PShop = {viewName = "AK2PShopView", viewPath = "UIView/AK2P", prefabName = "AK2PShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AK2PStory = {viewName = "AK2PStoryView", viewPath = "UIView/AK2P", prefabName = "AK2PStoryPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AK2PHelp = {viewName = "AK2PHelpView", viewPath = "UIView/AK2P", prefabName = "AK2PHelpPanel", viewLayer = UILAYER.MIDLE},
    AK2PRule = {viewName = "AK2PRuleView", viewPath = "UIView/AK2P", prefabName = "AK2PRulePanel", viewLayer = UILAYER.MIDLE},
    AK2PConfirm = {viewName = "AK2PConfirmView", viewPath = "UIView/AK2P", prefabName = "AK2PConfirmPanel", viewLayer = UILAYER.FX_MIDLE},
    AK2PStoryUnlockConfirm = {viewName = "AK2PStoryUnlockConfirmView", viewPath = "UIView/AK2P", prefabName = "AK2PStoryUnlockConfirmPanel", viewLayer = UILAYER.FX_MIDLE},
    AK2POpening = {viewName = "AK2POpeningView", viewPath = "UIView/AK2P", prefabName = "AK2POpeningPanel", viewLayer = UILAYER.MIDLE},
    AK2PGameHelp = {viewName = "AK2PGameHelpView", viewPath = "UIView/AK2P", prefabName = "AK2PGameHelpPanel", viewLayer = UILAYER.MIDLE},
    AK2PGameRule = {viewName = "AK2PGameRuleView", viewPath = "UIView/AK2P", prefabName = "AK2PRulePanel", viewLayer = UILAYER.MIDLE},
    AK2PRoomSetting = {viewName = "AK2PRoomSettingView", viewPath = "UIView/AK2P", prefabName = "AK2PRoomSettingPanel", viewLayer = UILAYER.MIDLE},

    -- AK东西大战
    AKBattleMain = {viewName = "AKBattleMainView", viewPath = "UIView/AKBattle", prefabName = "AKBattleMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AKBattleRanking = {viewName = "AKBattleRankingView", viewPath = "UIView/AKBattle", prefabName = "AKBattleRankingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    AKBattleShare = {viewName = "AKBattleShareView", viewPath = "UIView/AKBattle", prefabName = "AKBattleSharePanel", viewLayer = UILAYER.MIDLE},
    AKBattleRule = {viewName = "AKBattleRuleView", viewPath = "UIView/AKBattle", prefabName = "AKBattleRulePanel", viewLayer = UILAYER.MIDLE},
    AKBattleAward = {viewName = "AKBattleAwardView", viewPath = "UIView/AKBattle", prefabName = "AKBattleAwardPanel", viewLayer = UILAYER.MIDLE},

    --roguelike mini game
    RogueLikeGameMain = {viewName = "RogueLikeGameMainView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameMainPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGamePause = {viewName = "RogueLikeGamePauseView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGamePausePanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameGoodsSelect = {viewName = "RogueLikeGameGoodsSelectView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameGoodsSelectPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameArmUp = {viewName = "RogueLikeGameArmUpView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameArmUpPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameReady = {viewName = "RogueLikeGameReadyView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameReadyPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameShop = {viewName = "RogueLikeGameShopView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameShopPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameEnd = {viewName = "RogueLikeGameEndView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameEndPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameTip = {viewName = "RogueLikeGameTipView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameTipPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameGuide = {viewName = "RogueLikeGameGuideView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameGuidePanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameRank = {viewName = "RogueLikeGameRankView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameRankPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameEnter = {viewName = "RogueLikeGameEnterView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameEnterPanel", viewLayer = UILAYER.MIDLE},
    RogueLikeGameTest = {viewName = "RogueLikeGameTestView", viewPath = "UIView/MiniGame/RogueLike", prefabName = "RogueLikeGameTestPanel", viewLayer = UILAYER.MIDLE},

    --悠悠麻将
    YouYouMahjongMatching = {viewName = "YouYouMahjongMatchingView", viewPath = "UIView/LeisureGames/YouYouMahjong", prefabName = "MatchingLoadingPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    YouYouOper = {viewName = "YouYouOperView", viewPath = "UIView/LeisureGames/YouYouMahjong", prefabName = "YouYouOperPanel", viewLayer = UILAYER.OPERATE},

    -- 悠悠夏雀
    YouYouMahjongMain = {viewName = "YouYouMahjongMainView", viewPath = "UIView/YouYouMahjong", prefabName = "YouYouMahjongMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    YouYouMahjongRank = {viewName = "YouYouMahjongRankView", viewPath = "UIView/YouYouMahjong", prefabName = "YouYouMahjongRankPanel", viewLayer = UILAYER.MIDLE},
    YouYouMahjongTask = {viewName = "YouYouMahjongTaskView", viewPath = "UIView/YouYouMahjong", prefabName = "YouYouMahjongTaskPanel", viewLayer = UILAYER.MIDLE},
    YouYouMahjongShop = {viewName = "YouYouMahjongShopView", viewPath = "UIView/YouYouMahjong", prefabName = "YouYouMahjongShopPanel", viewLayer = UILAYER.MIDLE},
    YouYouMahjongRankRule = {viewName = "YouYouMahjongRankRuleView", viewPath = "UIView/YouYouMahjong", prefabName = "YouYouMahjongRankRulePanel", viewLayer = UILAYER.MIDLE},
    YouYouMahjongRule = {viewName = "YouYouMahjongRuleView", viewPath = "UIView/YouYouMahjong", prefabName = "YouYouMahjongRulePanel", viewLayer = UILAYER.MIDLE},

    --智雀学院
    MahjongStudyMain            = {viewName = "MahjongStudyMainView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MahjongStudyAnalyze         = {viewName = "MahjongStudyAnalyzeView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyAnalyzePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MahjongStudyQA              = {viewName = "MahjongStudyQAView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyQAPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MahjongStudyTip             = {viewName = "MahjongStudyTipView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyTipPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyKeep            = {viewName = "MahjongStudyKeepView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyKeepPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MahjongStudyEvaluate        = {viewName = "MahjongStudyEvaluateView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyEvaluatePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MahjongStudyData            = {viewName = "MahjongStudyDataView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyDataPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudySigned          = {viewName = "MahjongStudySignedView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudySignedPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MahjongStudyState           = {viewName = "MahjongStudyStateView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyStatePanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyGuide           = {viewName = "MahjongStudyGuideView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyGuidePanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MahjongStudyStinger         = {viewName = "MahjongStudyStingerView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyStingerPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MahjongStudyGraduate        = {viewName = "MahjongStudyGraduateView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyGraduatePanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyTestResult      = {viewName = "MahjongStudyTestResultView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyTestResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MahjongStudyDifficulty      = {viewName = "MahjongStudyDifficultyView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyDifficultyPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyFilterData      = {viewName = "MahjongStudyFilterDataView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyFilterDataPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyUnLocked        = {viewName = "MahjongStudyUnLockedView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyUnLockedPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyContestData     = {viewName = "MahjongStudyContestDataView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyContestDataPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyContestResult   = {viewName = "MahjongStudyContestResultView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyContestResultPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MahjongStudyContestStart    = {viewName = "MahjongStudyContestStartView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyContestStartPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MahjongStudyContestTip      = {viewName = "MahjongStudyContestTipView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyContestTipPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyVerify          = {viewName = "MahjongStudyVerifyView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyVerifyPanel", viewLayer = UILAYER.MIDLE},
    MahjongStudyCreate          = {viewName = "MahjongStudyCreateView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyCreatePanel", viewLayer = UILAYER.MIDLE},
    MahjongStudySimulationReady = {viewName = "MahjongStudySimulationReadyView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudySimulationReadyPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    MahjongStudyPxCal           = {viewName = "MahjongStudyPxCalView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyPxCalPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
    MahjongStudyPxSet           = {viewName = "MahjongStudyPxSetView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyPxSetPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},

    -- 十七步
    SeventeenSelectCard = {viewName = "SeventeenSelectCardView", viewPath = "UIView/Seventeen", prefabName = "SeventeenSelectCardPanel", viewLayer = UILAYER.OPERATE, fullScreen = true},
    SeventeenGuide = {viewName = "SeventeenGuideView", viewPath = "UIView/Seventeen", prefabName = "SeventeenGuidePanel", viewLayer = UILAYER.MIDLE},
    SeventeenRule = {viewName = "SeventeenRuleView", viewPath = "UIView/Seventeen", prefabName = "SeventeenRulePanel", viewLayer = UILAYER.MIDLE},
    SeventeenFriendRule = {viewName = "SeventeenFriendRuleView", viewPath = "UIView/Seventeen", prefabName = "SeventeenFriendRulePanel", viewLayer = UILAYER.MIDLE},
    SeventeenFriendGuide = {viewName = "SeventeenGuideView", viewPath = "UIView/Seventeen", prefabName = "SeventeenFriendGuidePanel", viewLayer = UILAYER.MIDLE},

    -- OV联动
    OVActivityMain = {viewName = "OVActivityMainView", viewPath = "UIView/OV", prefabName = "OVActivityMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    OVHelp = {viewName = "OVHelpView", viewPath = "UIView/OV", prefabName = "OVHelpPanel", viewLayer = UILAYER.MIDLE},
    OVRule = {viewName = "OVRuleView", viewPath = "UIView/OV", prefabName = "OVRulePanel", viewLayer = UILAYER.MIDLE},
    OVStory = {viewName = "OVStoryView", viewPath = "UIView/OV", prefabName = "OVStoryPanel", viewLayer = UILAYER.MIDLE},
    OVTask = {viewName = "OVTaskView", viewPath = "UIView/OV", prefabName = "OVTaskPanel", viewLayer = UILAYER.MIDLE},
    OVBattleMap = {viewName = "OVBattleMapView", viewPath = "UIView/OV", prefabName = "OVBattleMapPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    OVBattleLevelInfo = {viewName = "OVBattleLevelInfoView", viewPath = "UIView/OV", prefabName = "OVBattleLevelInfoPanel", viewLayer = UILAYER.MIDLE},
    OVBattle = {viewName = "OVBattleView", viewPath = "UIView/OV", prefabName = "OVBattlePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    OVLoginAward = {viewName = "OVLoginAwardView", viewPath = "UIView/OV", prefabName = "OVLoginAwardPanel", viewLayer = UILAYER.MIDLE},

    -- OV Flappy Bird
    OVFlappyBirdGame = {viewName = "OVFlappyBirdGameView", viewPath = "UIView/OV/FlappyBird", prefabName = "OVFlappyBirdGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    OVFlappyBirdGameOver = {viewName = "OVFlappyBirdGameOverView", viewPath = "UIView/OV/FlappyBird", prefabName = "OVFlappyBirdGameOverPanel", viewLayer = UILAYER.MIDLE},
    OVFlappyBirdMenu = {viewName = "OVFlappyBirdMenuView", viewPath = "UIView/OV/FlappyBird", prefabName = "OVFlappyBirdMenuPanel", viewLayer = UILAYER.MIDLE},
    OVFlappyBirdRank = {viewName = "OVFlappyBirdRankView", viewPath = "UIView/OV/FlappyBird", prefabName = "OVFlappyBirdRankPanel", viewLayer = UILAYER.MIDLE},
    OVFlappyBirdHelp = {viewName = "OVFlappyBirdHelpView", viewPath = "UIView/OV/FlappyBird", prefabName = "OVFlappyBirdHelpPanel", viewLayer = UILAYER.MIDLE},

    --独珍服饰店 小仓奏
    ActivityXczDrawMain = {viewName = "ActivityXczDrawMainView", viewPath = "UIView/Activity/XczDraw", prefabName = "ActivityXczDrawMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityXczDrawTip = {viewName = "ActivityXczDrawTipView", viewPath = "UIView/Activity/XczDraw", prefabName = "ActivityXczDrawTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityXczDrawProbability = {viewName = "ActivityXczDrawProbabilityView", viewPath = "UIView/Activity/XczDraw", prefabName = "ActivityXczDrawProbabilityPanel", viewLayer = UILAYER.MIDLE},

    --独珍服饰店 艾尔茜
    ActivityArxUrDrawMain = {viewName = "ActivityArxUrDrawMainView", viewPath = "UIView/Activity/ArxDraw", prefabName = "ActivityArxUrDrawMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    ActivityArxUrDrawTip = {viewName = "ActivityArxUrDrawTipView", viewPath = "UIView/Activity/ArxDraw", prefabName = "ActivityArxUrDrawTipPanel", viewLayer = UILAYER.MIDLE},
    ActivityArxUrDrawProbability = {viewName = "ActivityArxUrDrawProbabilityView", viewPath = "UIView/Activity/ArxDraw", prefabName = "ActivityArxUrDrawProbabilityPanel", viewLayer = UILAYER.MIDLE},

    --流血玩法
    BleedLog                = {viewName = "BleedLogView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "BleedLogPanel", viewLayer = UILAYER.MIDLE},
    BleedOper               = {viewName = "BleedOperView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "BleedOperPanel", viewLayer = UILAYER.OPERATE},
    BleedRecord             = {viewName = "BleedRecordView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "BleedRecordPanel", viewLayer = UILAYER.MIDLE},
    BleedResultScore        = {viewName = "BleedResultScoreView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "GameResultScorePanel", viewLayer = UILAYER.MIDLE},
    BleedResultSingle       = {viewName = "BleedResultSingleView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "BleedResultSinglePanel", viewLayer = UILAYER.MIDLE},
    BleedCurrencySettlement = {viewName = "BleedCurrencySettlementView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "BleedCurrencySettlementPanel", viewLayer = UILAYER.DEFUALT},
    BleedPop                = {viewName = "BleedPopView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "BleedPopPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},


    --3.5周年
    Anniversary35rdMain     = {viewName = "Anniversary35rdMainView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdMainPanel",   viewLayer = UILAYER.MIDLE,fullScreen = true},
    Anniversary35rdShop     = {viewName = "Anniversary35rdShopView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdShopPanel",   viewLayer = UILAYER.MIDLE,fullScreen = true},
    Anniversary35rdTask     = {viewName = "Anniversary35rdTaskView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdTaskPanel",   viewLayer = UILAYER.MIDLE,fullScreen = true},
    Anniversary35rdGame     = {viewName = "Anniversary35rdGameView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdGamePanel",   viewLayer = UILAYER.MIDLE,fullScreen = true},
    Anniversary35rdRule     = {viewName = "Anniversary35rdRuleView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdRulePanel",   viewLayer = UILAYER.MIDLE},
    Anniversary35rdAct      = {viewName = "Anniversary35rdActView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdActPanel",   viewLayer = UILAYER.MIDLE},
    Anniversary35rdGuide    = {viewName = "Anniversary35rdGuideView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdGuidePanel",   viewLayer = UILAYER.MIDLE},
    Anniversary35rdStory    = {viewName = "Anniversary35rdStoryView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdStoryPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    Anniversary35rdSurprise = {viewName = "Anniversary35rdSurpriseView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdSurprisePanel", viewLayer = UILAYER.MIDLE},

    --GH小游戏
    SuShiGameMain   = {viewName = "SuShiGameMainView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiGameMainPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    SuShiFormula    = {viewName = "SuShiFormulaView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiFormulaPanel", viewLayer = UILAYER.MIDLE},
    SuShiLevelUp    = {viewName = "SuShiLevelUpView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiLevelUpPanel", viewLayer = UILAYER.MIDLE},
    SuShiGamePause  = {viewName = "SuShiGamePauseView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiGamePausePanel", viewLayer = UILAYER.MIDLE},
    SuShiGameResult = {viewName = "SuShiGameResultView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiGameResultPanel", viewLayer = UILAYER.MIDLE},
    SuShiGameGuide  = {viewName = "SuShiGameGuideView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiGameGuidePanel", viewLayer = UILAYER.MIDLE},
    SuShiGameRank   = {viewName = "SuShiGameRankView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiGameRankPanel", viewLayer = UILAYER.MIDLE},
    SuShiGameEnter  = {viewName = "SuShiGameEnterView", viewPath = "UIView/MiniGame/Sushi", prefabName = "SuShiGameEnterPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},

    --怒涛战-万能牌
    LeisureBleed ={viewName = "LeisureBleedView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "LeisureBleedPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    BleedGuide ={viewName = "BleedGuideView", viewPath = "UIView/LeisureGames/BleedMahjong", prefabName = "BleedGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --肉鸽麻将Old
    SkillMahjongSearchBox  = {viewName = "SkillMahjongSearchBoxView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongSearchBoxPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongItemTip    = {viewName = "SkillMahjongItemTipView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongItemTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --肉鸽麻将New 
    SkillMahjongMap          = {viewName = "SkillMahjongMapView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongMapPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongGameEnter    = {viewName = "SkillMahjongGameEnterView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongGameEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongRank         = {viewName = "SkillMahjongRankView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongAttack       = {viewName = "SkillMahjongAttackView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongAttackPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongEventTrigger = {viewName = "SkillMahjongEventTriggerView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongEventTriggerPanel", viewLayer = UILAYER.MIDLE, fullScreen = false, ignoreEsc = true},
    SkillMahjongPause        = {viewName = "SkillMahjongPauseView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongPausePanel", viewLayer = UILAYER.FX_MIDLE, fullScreen = true},
    SkillMahjongSearch       = {viewName = "SkillMahjongSearchView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongSearchPanel", viewLayer = UILAYER.MIDLE, fullScreen = false,ignoreEsc = true},
    SkillMahjongSelectGoods  = {viewName = "SkillMahjongSelectGoodsView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongSelectGoodsPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongStrengthen   = {viewName = "SkillMahjongStrengthenView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongStrengthenPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongReady        = {viewName = "SkillMahjongReadyView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongReadyPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongFail         = {viewName = "SkillMahjongFailView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongFailPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongWin          = {viewName = "SkillMahjongWinView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongWinPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongShop         = {viewName = "SkillMahjongShopView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = false,ignoreEsc = true},
    SkillMahjongItemInfo     = {viewName = "SkillMahjongItemInfoView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongItemInfoPanel", viewLayer = UILAYER.FX_MIDLE, fullScreen = true},
    SkillMahjongPack         = {viewName = "SkillMahjongPackView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongPackPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongResult       = {viewName = "SkillMahjongResultView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongAnim         = {viewName = "SkillMahjongAnimView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongAnimPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongSettlement   = {viewName = "SkillMahjongSettlementView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongSettlementPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongHandBuild    = {viewName = "SkillMahjongHandBuildView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongHandBuildPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongRoom         = {viewName = "SkillMahjongRoomView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongRoomPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    SkillMahjongOper         = {viewName = "SkillMahjongOperView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongOperPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongCardInfo     = {viewName = "SkillMahjongCardInfoView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongCardInfoPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongBook         = {viewName = "SkillMahjongBookView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongBookPanel", viewLayer = UILAYER.FX_MIDLE, fullScreen = true},
    SkillMahjongConfirm      = {viewName = "SkillMahjongConfirmView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongConfirmPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongGetReward    = {viewName = "SkillMahjongGetRewardView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongGetRewardPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongGameReward   = {viewName = "SkillMahjongGameRewardView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongSelectGoodsPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    SkillMahjongEffect       = {viewName = "SkillMahjongEffectView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongEffectPanel", viewLayer = UILAYER.MIDLE, fullScreen = false,ignoreEsc = true},
    SkillMahjongGuide        = {viewName = "SkillMahjongGuideView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongGuidePanel", viewLayer = UILAYER.FX_MIDLE, fullScreen = false},
    SkillMahjongTrail        = {viewName = "SkillMahjongTrailView", viewPath = "UIView/MiniGame/SkillMahjong", prefabName = "SkillMahjongTrailPanel", viewLayer = UILAYER.FX_MIDLE, fullScreen = false,ignoreEsc = true},

    --JD联动
    ActivityJDSign = {viewName = "ActivityJDSignView", viewPath = "UIView/Activity/ActJD", prefabName = "ActivityJDSignPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivityJDShare = {viewName = "ActivityJDShareView", viewPath = "UIView/Activity/ActJD", prefabName = "ActivityJDSharePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    --GH Game Match
    GhGameMatchSignUp = {viewName = "GhGameMatchSignUpView", viewPath = "UIView/GHGameMatch", prefabName = "GhGameMatchSignUpPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --星辰群聊
    StarChatMain =  {viewName = "StarChatMainView", viewPath = "UIView/StarChat", prefabName = "StarChatMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    StarChatImg =  {viewName = "StarChatImgView", viewPath = "UIView/StarChat", prefabName = "StarChatImgPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
 
    --DAL联动
    ActivityDalSign = {viewName = "ActivityDalSignView", viewPath = "UIView/Activity/ActDal", prefabName = "ActivityDalSignPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivityDalShare = {viewName = "ActivityDalShareView", viewPath = "UIView/Activity/ActDal", prefabName = "ActivityDalSharePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    GameXiangTingTip =  {viewName = "GameXiangTingTipView", viewPath = "UIView/Room/Common", prefabName = "GameXiangTingTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    GameRecommendOutCardTip = {viewName = "GameRecommendOutCardTipView", viewPath = "UIView/Room/Common", prefabName = "GameRecommendOutCardTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --新手路径优化
    GuideBranch    = {viewName = "GuideBranchView", viewPath = "UIView/Guide", prefabName = "GuideBranchPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    GuideDirection = {viewName = "GuideDirectionView", viewPath = "UIView/Guide", prefabName = "GuideDirectionPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    GuideProgress  = {viewName = "GuideProgressView", viewPath = "UIView/Guide", prefabName = "GuideProgressPanel", viewLayer = UILAYER.NOTICE, fullScreen = false},
    PromotionInfo  = {viewName = "PromotionInfoView", viewPath = "UIView/Guide", prefabName = "PromotionInfoPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    TeachChoose    = {viewName = "GuideBranchView", viewPath = "UIView/Guide", prefabName = "GuideBranchPanel", viewLayer = UILAYER.NOTICE,banEsc = true},

    --pp礼包
    ActivityPPSign = {viewName = "ActivityPPSignView", viewPath = "UIView/Activity/ActPP", prefabName = "ActivityPPSignPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivityPPShare = {viewName = "ActivityPPShareView", viewPath = "UIView/Activity/ActPP", prefabName = "ActivityPPSharePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    
    --艾尔西小游戏
    AierXiRhythmGameMain = {viewName = "AierXiRhythmGameMainView", viewPath = "UIView/MiniGame/AierXiRhythm", prefabName = "AierXiRhythmGameMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    AierXiRhythmGamePause = {viewName = "AierXiRhythmGamePauseView", viewPath = "UIView/MiniGame/AierXiRhythm", prefabName = "AierXiRhythmGamePausePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    AierXiRhythmGameEnd = {viewName = "AierXiRhythmGameEndView", viewPath = "UIView/MiniGame/AierXiRhythm", prefabName = "AierXiRhythmGameEndPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --LR回归
    ActivityLRSign  = {viewName = "ActivityLRSignView", viewPath = "UIView/Activity/ActLRSign", prefabName = "ActivityLRSignPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivityLRShare = {viewName = "ActivityLRShareView", viewPath = "UIView/Activity/ActLRSign", prefabName = "ActivityLRSharePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    
    --福利商店
    TianShenShopTip =  {viewName = "TianShenShopTipView", viewPath = "UIView/Shop", prefabName = "TianShenShopTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    TianShenExchange =  {viewName = "TianShenExchangeView", viewPath = "UIView/Shop", prefabName = "TianShenExchangePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},


    --台麻段位战
    TaiWanMatchSelect = {viewName = "TaiWanMatchSelectView", viewPath = "UIView/TaiWanRank", prefabName = "TaiWanMatchSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = false, ignoreEsc = true},
    --游戏标识
    GameLogoTag = {viewName = "GameLogoTagView", viewPath = "UIView/GameSet", prefabName = "GameLogoTagPanel", viewLayer = UILAYER.FX_NOTICE},
    --隐牌战
    HiddenWarGameEnter = {viewName = "HiddenWarGameEnterView", viewPath = "UIView/MiniGame/HiddenWar", prefabName = "HiddenWarGameEnterPanel", viewLayer = UILAYER.MIDLE,fullScreen = true},
    HiddenWarGuide = {viewName = "HiddenWarGuideView", viewPath = "UIView/MiniGame/HiddenWar", prefabName = "HiddenWarGuidePanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
    HiddenWarDisplayRule = {viewName = "HiddenWarDisplayRuleView", viewPath = "UIView/MiniGame/HiddenWar", prefabName = "HiddenWarDisplayRulePanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
    --玄学vs科学
    XKDisplayRule = {viewName = "XKDisplayRuleView", viewPath = "UIView/XuanXueOrKeXue", prefabName = "XKDisplayRulePanel", viewLayer = UILAYER.MIDLE,fullScreen = false},
    XKTip = {viewName = "XKTipView", viewPath = "UIView/XuanXueOrKeXue", prefabName = "XKTipPanel", viewLayer = UILAYER.MIDLE,fullScreen = false},

    --KD poster
    KdActMain =  {viewName = "KdActMainView", viewPath = "UIView/Activity/KdAct", prefabName = "KDActMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KdActTask =  {viewName = "KdActTaskView", viewPath = "UIView/Activity/KdAct", prefabName = "KDActTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KdActShop =  {viewName = "KdActShopView", viewPath = "UIView/Activity/KdAct", prefabName = "KDActShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KdActTip  =  {viewName = "KdActTipView", viewPath = "UIView/Activity/KdAct", prefabName = "KDActTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    KdActTip2  =  {viewName = "KdActTip2View", viewPath = "UIView/Activity/KdAct", prefabName = "KdActTip2Panel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    KdActGuide =  {viewName = "KdActGuideView", viewPath = "UIView/Activity/KdAct", prefabName = "KdActGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --KJ 麻雀破戒录
    KJActMain =  {viewName = "KJActMainView", viewPath = "UIView/Activity/KJAct", prefabName = "KJMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    KJActRule =  {viewName = "KJActRuleView", viewPath = "UIView/Activity/KJAct", prefabName = "KJRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    KJActShop =  {viewName = "KJActShopView", viewPath = "UIView/Activity/KJAct", prefabName = "KJShopPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    KJActStory =  {viewName = "KJActStoryView", viewPath = "UIView/Activity/KJAct", prefabName = "KJStoryPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    KJActTask =  {viewName = "KJActTaskView", viewPath = "UIView/Activity/KJAct", prefabName = "KJTaskPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    KJActTip =  {viewName = "KJActTipView", viewPath = "UIView/Activity/KJAct", prefabName = "KJTipPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --TR 小游戏
    TRRhythmGameMain =  {viewName = "TRRhythmGameMainView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGameMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TRRhythmGameGuide =  {viewName = "TRRhythmGameGuideView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGameGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    TRRhythmGameSet =  {viewName = "TRRhythmGameSetView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGameSetPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    TRRhythmGamePlay =  {viewName = "TRRhythmGamePlayView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGamePlayPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TRRhythmGameRank =  {viewName = "TRRhythmGameRankView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGameRankPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TRRhythmGamePause =  {viewName = "TRRhythmGamePauseView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGamePausePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TRRhythmGameResult =  {viewName = "TRRhythmGameResultView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGameResultPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    TRRhythmGameDiff =  {viewName = "TRRhythmGameDiffView", viewPath = "UIView/MiniGame/TRRhythm", prefabName = "TRRhythmGameDiffPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --社团
    ClubMain          = {viewName = "ClubMainView", viewPath = "UIView/Club", prefabName = "ClubMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ClubManager       = {viewName = "ClubManagerView", viewPath = "UIView/Club", prefabName = "ClubManagerPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubLevelUp       = {viewName = "ClubLevelUpView", viewPath = "UIView/Club", prefabName = "ClubLevelUpPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubWelcome       = {viewName = "ClubWelcomeView", viewPath = "UIView/Club", prefabName = "ClubWelcomePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubLog           = {viewName = "ClubLogView", viewPath = "UIView/Club", prefabName = "ClubLogPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubMgr           = {viewName = "ClubMgrView", viewPath = "UIView/Club", prefabName = "ClubMgrPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubReq           = {viewName = "ClubReqView", viewPath = "UIView/Club", prefabName = "ClubReqPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubIconSelect    = {viewName = "ClubIconSelectView", viewPath = "UIView/Club", prefabName = "ClubIconSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubPosition      = {viewName = "ClubPositionView", viewPath = "UIView/Club", prefabName = "ClubPositionPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubTagSelect     = {viewName = "ClubTagSelectView", viewPath = "UIView/Club", prefabName = "ClubTagSelectPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubTaskGoodsInfo = {viewName = "ClubTaskGoodsInfoView", viewPath = "UIView/Club", prefabName = "ClubTaskGoodsInfoPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubIntroduct     = {viewName = "ClubIntroductView", viewPath = "UIView/Club", prefabName = "ClubIntroductPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubCreateConfirm = {viewName = "ClubCreateConfirmView", viewPath = "UIView/Club", prefabName = "ClubCreateConfirmPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubSortFilter    = {viewName = "ClubSortFilterView", viewPath = "UIView/Club", prefabName = "ClubSortFilterPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubDisplayRule   = {viewName = "ClubDisplayRuleView", viewPath = "UIView/Club", prefabName = "ClubDisplayRulePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubTips          = {viewName = "ClubTipsView", viewPath = "UIView/Club", prefabName = "ClubTipsPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ClubPopMbInfo     = {viewName = "ClubPopMbInfoView", viewPath = "UIView/Club", prefabName = "ClubPopMbInfoPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --KJ联动倒计时
    ActivityKJSign = {viewName = "ActivityKJSignView", viewPath = "UIView/Activity/ActKJ", prefabName = "ActivityKJSignPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ActivityKJShare = {viewName = "ActivityKJShareView", viewPath = "UIView/Activity/ActKJ", prefabName = "ActivityKJSharePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

    --CXL UR miniGame 
    CxlURMiniGame = {viewName = "CxlURMiniGameView", viewPath = "UIView/MiniGame/CxlUR", prefabName = "CxlURMiniGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = false,ignoreEsc = true},
    ActivityCxlUrDrawProbability = {viewName = "ActivityCxlUrDrawProbabilityView", viewPath = "UIView/Activity/CxlUrDraw", prefabName = "ActivityCxlUrDrawProbabilityPanel", viewLayer = UILAYER.MIDLE},
    ActivityCxlUrDrawTip = {viewName = "ActivityCxlUrDrawTipView", viewPath = "UIView/Activity/CxlUrDraw", prefabName = "ActivityCxlUrDrawTipPanel", viewLayer = UILAYER.MIDLE},

    --周报 段位战详细信息
    ReportWeeklyMatchDetail = {viewName = "ReportWeeklyMatchDetailView", viewPath = "UIView/ReportWeekly", prefabName = "ReportWeeklyMatchDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ReportWeeklyTaiDetail = {viewName = "ReportWeeklyTaiDetailView", viewPath = "UIView/ReportWeekly", prefabName = "ReportWeeklyTaiDetailPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ReportWeeklyMain = {viewName = "ReportWeeklyMainView", viewPath = "UIView/ReportWeekly", prefabName = "ReportWeeklyMainPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ReportWeeklyMsEnter = {viewName = "ReportWeeklyMsEnterView", viewPath = "UIView/ReportWeekly", prefabName = "ReportWeeklyMsEnterPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ReportWeeklyMsGame = {viewName = "ReportWeeklyMsGameView", viewPath = "UIView/ReportWeekly", prefabName = "ReportWeeklyMsGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ReportWeeklyMsEnd = {viewName = "ReportWeeklyMsEndView", viewPath = "UIView/ReportWeekly", prefabName = "ReportWeeklyMsEndPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},
    ReportWeeklyShare = {viewName = "ReportWeeklyShareView", viewPath = "UIView/ReportWeekly", prefabName = "ReportWeeklySharePanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

}

UISubViewDef = {

    NewbieAreaMajhongUpgradeReward = {viewName = "NewbieAreaMajhongUpgradeRewardView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaMajhongUpgradeReward"},
    NewbieAreaMajhongUpgradeStarted = {viewName = "NewbieAreaMajhongUpgradeStartedView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaMajhongUpgradeStarted"},
    NewbieAreaMajhongUpgradeSimulate = {viewName = "NewbieAreaMajhongUpgradeSimulateView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaMajhongUpgradeSimulate"},
    NewbieAreaMajhongUpgradePractise = {viewName = "NewbieAreaMajhongUpgradePractiseView", viewPath = "UIView/NewbieArea", prefabName = "NewbieAreaMajhongUpgradePractise"},
    --watch loading
    TinyWatchLoading = {viewName = "TinyWatchLoadingView", viewPath = "UIView/WatchingWindow"},
    --leaderBoard
    LeaderBoardFourSegmentView = {viewName = "LeaderBoardFourSegmentView", viewPath = "UIView/LeaderBoard"},
    LeaderBoardFourRView = {viewName = "LeaderBoardFourRView", viewPath = "UIView/LeaderBoard"},
    LeaderBoardThreeSegmentView = {viewName = "LeaderBoardThreeSegmentView", viewPath = "UIView/LeaderBoard"},
    LeaderBoardThreeRView = {viewName = "LeaderBoardThreeRView", viewPath = "UIView/LeaderBoard"},
    LeaderBoardOneFanView = {viewName = "LeaderBoardOneFanView", viewPath = "UIView/LeaderBoard"},
    LeaderBoardOneFanFourView = {viewName = "LeaderBoardOneFanFourView", viewPath = "UIView/LeaderBoard"},

    RankWeekYimanView = {viewName = "RankWeekYimanView", viewPath = "UIView/RankWeekYiman"},

    TopCurrency = {viewName = "TopCurrencyView", viewPath = "UIView/Common"},
    HeadInfo = {viewName = "HeadInfoView", viewPath = "UIView/Common"},

    --(HallView)
    HallRoleInfo = {viewName = "HallRoleInfoView", viewPath = "UIView/Hall"},
    HallViewRB   = {viewName = "HallViewRB", viewPath = "UIView/Hall"},
    HallViewRC   = {viewName = "HallViewRC", viewPath = "UIView/Hall"},
    HallViewLC   = {viewName = "HallViewLC", viewPath = "UIView/Hall"},

    --(RoomView)
    RoomPlayersInfo = {viewName = "RoomPlayerInfoView", viewPath = "UIView/Room/Common"},

    --TournamentView
    TournamentRecommonBuildList = {viewName = "TournamentRecommonBuildListView", viewPath = "UIView/Tournament"},
    TournamentBuildList = {viewName = "TournamentBuildListView", viewPath = "UIView/Tournament"},
    TournamentOfficeList = {viewName = "TournamentOfficeListView", viewPath = "UIView/Tournament"},
    TournamentMyList = {viewName = "TournamentMyListView", viewPath = "UIView/Tournament"},

    --TournamentBuild
    BuildMainPage = {viewName = "BuildMainPageView", viewPath = "UIView/Tournament"},
    BuildWatch = {viewName = "BuildWatchView", viewPath = "UIView/Tournament"},
    BuildLog = {viewName = "BuildLogView", viewPath = "UIView/Tournament"},
    BuildManage = {viewName = "BuildManageView", viewPath = "UIView/Tournament"},
    BuildRank = {viewName = "BuildRankView", viewPath = "UIView/Tournament"},
    BuildRoleManage = {viewName = "BuildRoleManageView", viewPath = "UIView/Tournament"},
    BuildManageRandom = {viewName = "BuildManageRandomView", viewPath = "UIView/Tournament"},
    BuildManageSet = {viewName = "BuildManageSetView", viewPath = "UIView/Tournament"},
    BuildRolePlan = {viewName = "BuildRolePlanView", viewPath = "UIView/Tournament"},
    BuildTeamPlan = {viewName = "BuildTeamPlanView", viewPath = "UIView/Tournament"},
    BuildTeamRank = {viewName = "BuildTeamRankView", viewPath = "UIView/Tournament"},

    --Personal
    Personal =  {viewName = "PersonalView", viewPath = "UIView/Personal", prefabName = "PersonalPanel"},
    PersonalBase = {viewName = "PersonalBaseView", viewPath = "UIView/Personal"},
    PersonalData = {viewName = "PersonalDataView", viewPath = "UIView/Personal"},
    PersonalDetailData = {viewName = "PersonalDetailDataView", viewPath = "UIView/Personal"},
    PersonalAchExhibit = {viewName = "PersonalAchExhibitView", viewPath = "UIView/Personal"},
    PersonalReportWeekly = {viewName = "PersonalReportWeeklyView", viewPath = "UIView/Personal"},
    HonorChange =  {viewName = "HonorChangeView", viewPath = "UIView/Personal", prefabName = "HonorChangePanel", viewLayer = UILAYER.MIDLE},
    RoleChoose =  {viewName = "RoleChooseView", viewPath = "UIView/Personal", prefabName = "RoleChoosePanel", viewLayer = UILAYER.MIDLE},

    --Role
    RoleSkin = {viewName = "RoleSkinView", viewPath = "UIView/Role"},
    RoleCharging = {viewName = "RoleChargingView", viewPath = "UIView/Role"},
    RoleAwake = {viewName = "RoleAwakeView", viewPath = "UIView/Role"},
    AvatarFrameNode = {viewName = "AvatarFrameNodeView", viewPath = "UIView/Role"},
    TitleNode = {viewName = "TitleNodeView", viewPath = "UIView/Role"},
    CustomAvatarNode = {viewName = "CustomAvatarNodeView", viewPath = "UIView/Role"},
    --RoleDes = {viewName = "RoleDesView", viewPath = "UIView/Role"},
    --RoleSound = {viewName = "RoleSoundView", viewPath = "UIView/Role"},

    --new role
    RoleDes = {viewName = "RoleNewDesView", viewPath = "UIView/Role"},
    RoleSound = {viewName = "RoleNewSoundView", viewPath = "UIView/Role"},
    Record = {viewName = "RoleNewRecordView", viewPath = "UIView/Role"},

    --Shop
    SpecialRecommend = {viewName = "SpecialRecommendView", viewPath = "UIView/Shop"},
    GiftBag = {viewName = "GiftBagView", viewPath = "UIView/Shop"},
    ShopWelfare = {viewName = "ShopWelfareView", viewPath = "UIView/Shop"},
    TianShenShop = {viewName = "TianShenShopView", viewPath = "UIView/Shop"},

    --Set
    SetBase = {viewName = "SetBaseView", viewPath = "UIView/Set", prefabName = "SetBasePanel"},
    FanYi = {viewName = "FanYiView", viewPath = "UIView/Set", prefabName = "FanYiPanel"},
    DropMjGameFanYi = {viewName = "DropMjGameFanYiView", viewPath = "UIView/DropMjGame", prefabName = "DropMjGameFanYiPanel"},
    GameRule = {viewName = "GameRuleView", viewPath = "UIView/Set", prefabName = "GameRulePanel"},
    UserAgreement = {viewName = "UserAgreementView", viewPath = "UIView/Set", prefabName = "UserAgreementPanel"},
    Privacy = {viewName = "PrivacyView", viewPath = "UIView/Set", prefabName = "PrivacyPanel"},
    SetRoleSound = {viewName = "SetRoleSoundView", viewPath = "UIView/Set", prefabName = "SetRoleSoundPanel"},
    BindAccount = {viewName = "BindAccountView",viewPath = "UIView/Set",prefabName = "BindAccountPanel"},
    GameHelpRule = {viewName = "GameHelpRuleView", viewPath = "UIView/GameHelp", prefabName = "GameHelpRulePanel"},

    --newSet
    GameSetNormal = {viewName = "GameSetNormalView", viewPath = "UIView/GameSet", prefabName = "GameSetNormalPanel"},
    GameSetSound = {viewName = "GameSetSoundView", viewPath = "UIView/GameSet", prefabName = "GameSetSoundPanel"},
    GameSetMatch = {viewName = "GameSetMatchView", viewPath = "UIView/GameSet", prefabName = "GameSetMatchPanel"},
    GameSetAccount = {viewName = "GameSetAccountView", viewPath = "UIView/GameSet", prefabName = "GameSetAccountPanel"},
    GameSetDownload = {viewName = "GameSetDownloadView", viewPath = "UIView/GameSet", prefabName = "GameSetDownloadPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    GameSetShowRole = {viewName = "GameSetShowRoleView", viewPath = "UIView/GameSet", prefabName = "GameSetShowRolePanel"},

    --Acitivity
    Sign = {viewName = "SignView", viewPath = "UIView/Activity", prefabName = "SignPanel"},
    ActivityImage = {viewName = "ActivityImageView", viewPath = "UIView/Activity", prefabName = "ActivityImagePanel"},
    ActivityClubGuess = {viewName = "ActivityClubGuessView", viewPath = "UIView/Activity", prefabName = "ActivityClubGuessPanel"},
    ActivityNewerSevenDays = {viewName = "ActivityNewerSevenDaysView", viewPath = "UIView/Activity", prefabName = "ActivityNewerSevenDaysPanel"},
    ActivityNewCaptainTask = {viewName = "ActivityNewCaptainTaskView", viewPath = "UIView/Activity", prefabName = "ActivityNewCaptainTaskPanel"},
    --周年签到
    ActivityAnniversarySign = {viewName = "ActivityAnniversarySignView", viewPath = "UIView/Activity", prefabName = "ActivityAnniversarySignPanel"},
    ActivityAnniversaryAllRoleSkins = {viewName = "ActivityAnniversaryAllRoleSkinsView", viewPath = "UIView/Activity", prefabName = "ActivityAnniversaryAllSkinPanel"},
    ActivityAnniversaryNewSkin = {viewName = "ActivityAnniversaryNewSkinView", viewPath = "UIView/Activity", prefabName = "ActivityAnniversaryNewSkinPanel"},
    --问卷调查
    ActivitySurvey = {viewName = "ActivityNewSurveyView", viewPath = "UIView/Activity/Survey", prefabName = "ActivitySurveyPanel"},
    --新手常驻问卷
    ActivityNewbieSurvey = {viewName = "ActivityNewbieSurveyView", viewPath = "UIView/Activity/Survey", prefabName = "ActivityNewbieSurveyPanel"},

    --放课后活动
    ActivityAfterSchool = {viewName = "ActivityAfterSchoolView", viewPath = "UIView/ActivityAfterSchool", prefabName = "ActivityAfterSchoolPanel", viewLayer = UILAYER.MIDLE},

    --神秘活动
    ActivityHedgeTask =  {viewName = "ActivityHedgeTaskView", viewPath = "UIView/Activity"},
    ActivityHedgeShop =  {viewName = "ActivityHedgeShopView", viewPath = "UIView/Activity"},
    ActivityHedgeLuck =  {viewName = "ActivityHedgeLuckView", viewPath = "UIView/Activity"},
    ActivityHedgeSecret =  {viewName = "ActivityHedgeSecretView", viewPath = "UIView/Activity", prefabName = "ActivityHedgeSecretPanel"},

    --夏日live活动
    ActivitySummerLiveTask =  {viewName = "ActivitySummerLiveTaskView", viewPath = "UIView/Activity/SummerLive"},
    ActivitySummerLiveReward =  {viewName = "ActivitySummerLiveRewardView", viewPath = "UIView/Activity/SummerLive"},
    ActivitySummerLivePoster =  {viewName = "ActivitySummerLivePosterView", viewPath = "UIView/Activity/SummerLive", prefabName = "ActivitySummerLivePosterPanel", viewLayer = UILAYER.MIDLE},


    --盂兰盆节活动
    ActivityObonExchange = {viewName = "ActivityObonExchangeView", viewPath = "UIView/Activity/Obon"},
    ActivityObonTask = {viewName = "ActivityObonTaskView", viewPath = "UIView/Activity/Obon"},

    --其他活动
    ActivitySteam = {viewName = "ActivitySteamView", viewPath = "UIView/Activity", prefabName = "ActivitySteamPanel"},
    ActivityDiscord = {viewName = "ActivityDiscordInviteView", viewPath = "UIView/Activity", prefabName = "ActivityDiscordInvitePanel"},
    ActivityDraw = {viewName = "ActivityDrawView", viewPath = "UIView/Activity", prefabName = "ActivityDrawPanel"},
    ActivityShop = {viewName = "ActivityShopView", viewPath = "UIView/Activity", prefabName = "ActivityShopPanel"},
    ActivityNewSkin = {viewName = "ActivityNewSkinView", viewPath = "UIView/Activity", prefabName = "ActivityNewSkinPanel"},
    ActivityRechargeReSet = {viewName = "ActivityRechargeReSetView", viewPath = "UIView/Activity", prefabName = "ActivityRechargeReSetPanel"},
    --擂台活动
    ActivityChallengeTask = {viewName = "ActivityChallengeTaskView", viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeTaskPanel"},
    ActivityChallengeShop = {viewName = "ActivityChallengeShopView", viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeShopPanel"},
    ActivityChallengeHouse = {viewName = "ActivityChallengeHouseView", viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeHousePanel"},
    ActivityChallengeArena = {viewName = "ActivityChallengeArenaView", viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeArenaPanel"},
    ActivityChallengeRole = {viewName = "ActivityChallengeRoleView", viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeRolePanel"},
    ActivityChallengeTalent = {viewName = "ActivityChallengeTalentView", viewPath = "UIView/Activity/Challenge",prefabName = "ActivityChallengeTalentPanel"},
    --新皮肤购买
    ActivityHalloweenShop = {viewName = "ActivityHalloweenShopView",viewPath = "UIView/Activity/Halloween",prefabName = "ActivityHalloweenShopPanel", viewLayer = UILAYER.MIDLE},
    ActivityHalloweenImg = {viewName = "ActivityHalloweenImgView",viewPath = "UIView/Activity/Halloween",prefabName = "ActivityImgHalloweenPanel", viewLayer = UILAYER.MIDLE},
    --社群邀请活动
    ActivitySocialGroup = {viewName = "ActivitySocialGroupView", viewPath = "UIView/Activity", prefabName = "ActivitySocialGroupPanel"},

    --服饰券
    ActivityOutfit = {viewName = "ActivityOutfitView", viewPath = "UIView/Activity", prefabName = "ActivityOutfitPanel"},
    --VIP
    ActivityVip = {viewName = "ActivityVipView", viewPath = "UIView/Activity", prefabName = "ActivityVipPanel"},

    --圣诞活动
    ActivityChristmasBuyList =  {viewName = "ActivityChristmasBuyListView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasBuyListPanel"},
    ActivityChristmasImg = {viewName = "ActivityChristmasImgView", viewPath = "UIView/Activity/Christmas", prefabName = "ActivityChristmasImgPanel"},

    --新年签到
    ActivityNewYearImg = {viewName = "ActivityNewYearImgView", viewPath = "UIView/Activity/NewYear", prefabName = "ActivityNewYearImgPanel"},
    ActivityNewYearSkin = {viewName = "ActivityNewYearSkinView", viewPath = "UIView/Activity/NewYear", prefabName = "ActivityNewYearSkinPanel"},

    --周年庆
    ActivityAnniversaryPoster = {viewName = "ActivityAnniversaryPosterView", viewPath = "UIView/Activity/Anniversary", prefabName = "ActivityAnniversaryPosterPanel"},

    --年度报告
    ActivityAnnualReportPoster = {viewName = "ActivityAnnualReportPosterView", viewPath = "UIView/AnnualReport", prefabName = "ActivityAnnualReportPosterPanel"},

    --限制霞月问卷
    ActivityLimitXiaYueSurvey = {viewName = "ActivityLimitXiaYueSurveyView", viewPath = "UIView/Activity", prefabName = "ActivityLimitXiaYueSurveyPanel"},

    ActivityWhiteLoverPoster = {viewName = "ActivityWhiteLoverPosterView", viewPath = "UIView/Activity/WhiteLover", prefabName = "ActivityWhiteLoverPosterPanel", viewLayer = UILAYER.MIDLE},

    --Sha256
    ShaCodeVerify = {viewName = "ShaCodeVerifyView",viewPath = "UIView/Replay",prefabName = "ShaCodeVerifyPanel"},
    ShaCodeDetail = {viewName = "ShaCodeDetailView",viewPath = "UIView/Replay",prefabName = "ShaCodeVerifyPanel"},

    ActivityBindMailPoster = {viewName = "ActivityBindMailPosterView", viewPath = "UIView/Activity/BindMail", prefabName = "ActivityBindMailPosterPanel"},

    ActivityCherryPoster = {viewName = "ActivityCherryPosterView", viewPath = "UIView/Activity/Cherry", prefabName = "ActivityCherryPosterPanel"},

    --活动
    ActivityGrandPrix = {viewName = "ActivityGrandPrixView", viewPath = "UIView/Activity", prefabName = "ActivityGrandPrixPanel"},
    ActivityCruiseShipPoster =  {viewName = "ActivityCruiseShipPosterView", viewPath = "UIView/Activity/CruiseShip", prefabName = "ActivityCruiseShipPosterPanel"},

    --麻雀最强战
    ActivityMahjongStrongest = {viewName = "ActivityMahjongStrongestView", viewPath = "UIView/Activity/MahjongStrongest", prefabName = "ActivityMahjongStrongestPanel"},

    --雨声回忆
    ActivityMemoryRain = {viewName = "ActivityMemoryRainView", viewPath = "UIView/Activity/MemoryRain", prefabName = "ActivityMemoryRainPanel"},

    --邀请活动
    ActivityInvite = {viewName = "ActivityInviteView", viewPath = "UIView/Activity/ActivityInvite", prefabName = "ActivityInvitePanel"},

    --风林火山
    ActivityStarActivityCenter = {viewName = "ActivityStarActivityCenterView", viewPath = "UIView/StarActivity", prefabName = "ActivityStarActivityCenterPanel"},

    --莉可丽丝 poster
    ActivityLycorisRecoilPoster = {viewName = "ActivityLycorisRecoilPosterView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilPosterPanel"},

    --莉可丽丝 poster
    ActivityLycorisRecoilPreview = {viewName = "ActivityLycorisRecoilPreviewView", viewPath = "UIView/Activity/LycorisRecoil", prefabName = "ActivityLycorisRecoilPreviewPanel"},

    --极速狂飙
    ActivityFuriousSprintBanner = {viewName = "ActivityFuriousSprintBannerView", viewPath = "UIView/Activity/FuriousSprint", prefabName = "ActivityFuriousSprintBannerPanel", viewLayer = UILAYER.MIDLE},

    --排行榜相关
    StarActivityWatch = {viewName = "StarActivityWatchView", viewPath = "UIView/StarActivity"},
    StarActivityLog = {viewName = "StarActivityLogView", viewPath = "UIView/StarActivity"},
    StarActivityMeetingRank = {viewName = "StarActivityMeetingRankView", viewPath = "UIView/StarActivity"},

    --2023圣诞节活动
    ActivityMagicRealmPoster = {viewName = "ActivityMagicRealmPosterView", viewPath = "UIView/Activity/MagicRealm", prefabName = "ActivityMagicRealmPosterPanel"},

    ActivityCampMelee = {viewName = "ActivityCampMeleeView", viewPath = "UIView/Activity/ActivityCamp", prefabName = "ActivityCampMeleePanel", viewLayer = UILAYER.MIDDLE},
    ActivityCampMeleeRank = {viewName = "ActivityCampMeleeRankView", viewPath = "UIView/Activity/ActivityCamp", prefabName = "ActivityCampMeleeRankPanel", viewLayer = UILAYER.MIDDLE},
    ActivityCampMeleeQuiz = {viewName = "ActivityCampMeleeQuizView", viewPath = "UIView/Activity/ActivityCamp", prefabName = "ActivityCampMeleeQuizPanel", viewLayer = UILAYER.MIDLE},
    --二周年-音律华章
    ActivityMelody = { viewName = "ActivityMelodyView", viewPath = "UIView/Activity/Melody", prefabName = "ActivityMelodyPanel"},

    --雀习手记
    ActivityPassReward = {viewName = "ActivityPassRewardView", viewPath = "UIView/PassReward", prefabName = "ActivityPassRewardPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --DR联动
    ActivityDRLinkage = {viewName = "ActivityDRLinkageView", viewPath = "UIView/DRLinkage", prefabName = "ActivityDRLinkagePanel", viewLayer = UILAYER.MIDLE},
    DRCampusDiagnosisPoster = {viewName = "DRCampusDiagnosisPosterView", viewPath = "UIView/Activity/DRCampusDiagnosis", prefabName = "DRCampusDiagnosisPosterPanel", viewLayer = UILAYER.MIDLE},

    ActivityAnnualSummer = {viewName = "ActivityAnnualSummerView", viewPath = "UIView/AnnualSummer", prefabName = "ActivityAnnualSummerPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityAILog = {viewName = "ActivityAILogView", viewPath = "UIView/AILogSheet", prefabName = "ActivityAILogPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},    --SG联动Poster
    --SG活动
    ActivitySgPoster = {viewName = "ActivitySgPosterView", viewPath = "UIView/Activity/ActSg", prefabName = "ActivitySgPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivitySgLabMemPoster = {viewName = "ActivitySgLabMemPosterView", viewPath = "UIView/Activity/SgLabmen", prefabName = "ActivitySgLabMemPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --大厅装饰品设计
    HallDiyDesignMainDetails = {viewName = "HallDiyDesignMainDetailsView", viewPath = "UIView/HallDiyDesign"},
    HallDiyDesignSkin = {viewName = "HallDiyDesignSkinView", viewPath = "UIView/HallDiyDesign"},
    HallDiyDesignCommon = {viewName = "HallDiyDesignCommonView", viewPath = "UIView/HallDiyDesign"},
    HallDiyDesignMainDoubleDetails = {viewName = "HallDiyDesignMainDoubleDetailsView", viewPath = "UIView/HallDiyDesign"},
    HallDiyDesignDoubleSkin = {viewName = "HallDiyDesignDoubleSkinView", viewPath = "UIView/HallDiyDesign"},
    HallDiyDesignDoubleCommon = {viewName = "HallDiyDesignDoubleCommonView", viewPath = "UIView/HallDiyDesign"},

    --赛博月
    ActivityCyberpunkMainCurrency = {viewName = "ActivityCyberpunkMainCurrencyView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkMainCurrency", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkMainBtnsView = {viewName = "ActivityCyberpunkMainBtnsView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkMainBtns", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityCyberpunkPoster = {viewName = "ActivityCyberpunkPosterView", viewPath = "UIView/Activity/Cyberpunk", prefabName = "ActivityCyberpunkPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --AI突围挑战赛
    ActivityAIChallengeHall = {viewName = "ActivityAIChallengeHallView", viewPath = "UIView/Activity/AIChallenge", prefabName = "ActivityAIChallengeHallPanel", viewLayer = UILAYER.MIDLE},

    --梦狐活动
    ActivityDreamFox = {viewName = "ActivityDreamFoxView", viewPath = "UIView/DreamFox", prefabName = "ActivityDreamFoxPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- AK联动
    ActivityAK2P = {viewName = "ActivityAK2PView", viewPath = "UIView/AK2P", prefabName = "ActivityAK2PPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityAK2PGame = {viewName = "ActivityAK2PGameView", viewPath = "UIView/AK2P", prefabName = "ActivityAK2PGamePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityAKBattle = {viewName = "ActivityAKBattleView", viewPath = "UIView/AKBattle", prefabName = "ActivityAKBattlePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --四季灯会
    ActivityLanternGuess =  {viewName = "ActivityLanternGuessView", viewPath = "UIView/Activity/ActivityLantern"},
    ActivityLanternGroup =  {viewName = "ActivityLanternGroupView", viewPath = "UIView/Activity/ActivityLantern"},
    ActivityLanternPre = {viewName = "ActivityLanternPreView", viewPath = "UIView/Activity/ActivityLantern", prefabName = "ActivityLanternPrePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},


    --吸血鬼头像框
    ActivityVamAvatarPoster = {viewName = "ActivityVamAvatarPosterView", viewPath = "UIView/Activity/ActivityVamAvatar", prefabName = "ActivityVamAvatarPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    --春季运动会
    ActivitySpringSport = {viewName = "ActivitySpringSportView", viewPath = "UIView/Activity/ActivitySpringSport", prefabName = "ActivitySpringSportPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- OV联动
    ActivityOV = {viewName = "ActivityOVView", viewPath = "UIView/OV", prefabName = "ActivityOVPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityOVH5 = {viewName = "ActivityOVH5View", viewPath = "UIView/OV", prefabName = "ActivityOVH5Panel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityOVLoginAward = {viewName = "ActivityOVLoginAwardView", viewPath = "UIView/OV", prefabName = "ActivityOVLoginAwardPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- 职场密录
    ActivityWorkPlaceCenter = {viewName = "ActivityWorkPlaceCenterView", viewPath = "UIView/Activity/ActivityWorkPlace", prefabName = "ActivityWorkPlaceCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- 奇幻夜活动
    ActivityFantasyNight = {viewName = "ActivityFantasyNightView", viewPath = "UIView/Activity/ActivityFantasyNight", prefabName = "ActivityFantasyNightPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    -- 悠悠夏雀
    ActivityYouYouMahjong = {viewName = "ActivityYouYouMahjongView", viewPath = "UIView/YouYouMahjong", prefabName = "ActivityYouYouMahjongPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- 诡异童谣活动
    ActivityRhymesNight = {viewName = "ActivityRhymesNightView", viewPath = "UIView/Activity/RhymesNight", prefabName = "ActivityRhymesNightPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- 刑期合伙人
    ActivityPrisonCenter = {viewName = "ActivityPrisonCenterView", viewPath = "UIView/Activity/ActivityPrison", prefabName = "ActivityPrisonCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    -- 问道活动
    WendaoActCenter = {viewName = "WendaoActCenterView", viewPath = "UIView/WendaoAct", prefabName = "WendaoActCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --合并UR抽卡活动
    ActivityURDrawXiaHai = {viewName = "ActivityURDrawXiaHaiView", viewPath = "UIView/Activity/ClothDrawNew", prefabName = "ActivityClothDrawXh"},
    ActivityURDrawYdx = {viewName = "ActivityURDrawYdxView", viewPath = "UIView/Activity/ClothDrawNew", prefabName = "ActivityClothDrawYdx"},
    ActivityBuPoDrawMain = {viewName = "ActivityBuPoDrawMainView", viewPath = "UIView/BuPoDraw", prefabName = "ActivityBuPoDrawMainPanel"},
    ActivityXczDrawMain = {viewName = "ActivityXczDrawMainView", viewPath = "UIView/Activity/XczDraw", prefabName = "ActivityXczDrawMainPanel"},
    ActivityArxDrawMain = {viewName = "ActivityArxUrDrawMainView", viewPath = "UIView/Activity/ArxDraw", prefabName = "ActivityArxUrDrawMainPanel"},
    ActivityCxlUrDrawMain = {viewName = "ActivityCxlUrDrawMainView", viewPath = "UIView/Activity/CxlUrDraw", prefabName = "ActivityCxlUrClothDrawPanel"},

    --3.5周年
    Anniversary35rdPoster = {viewName = "Anniversary35rdPosterView", viewPath = "UIView/Activity/Anniversary35rd", prefabName = "Anniversary35rdPosterPanel"},

    --GH
    GHLycorisActCenter = {viewName = "GHLycorisActCenterView", viewPath = "UIView/GHLycoris", prefabName = "GHLycorisActCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ---

    -- Wish & Gift 关注活动
    ActCenterMpGuide = {viewName = "ActCenterMpGuideView", viewPath = "UIView/Activity/ActCenterMpGuide", prefabName = "ActCenterMpGuidePanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActCenterKJH5 = {viewName = "ActCenterKJH5View", viewPath = "UIView/KJH5", prefabName = "ActCenterKJH5Panel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    MahjongStudyContestPoster = {viewName = "MahjongStudyContestPosterView", viewPath = "UIView/MahjongStudy", prefabName = "MahjongStudyContestPosterPanel", viewLayer = UILAYER.MIDLE},

    BartendingActCenter = {viewName = "BartendingActCenterView", viewPath = "UIView/Activity/Bartending", prefabName = "BartendingActCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    BleedMahjongPoster = {viewName = "BleedMahjongPosterView", viewPath = "UIView/MahjongStudy", prefabName = "BleedMahjongPosterPanel"},

    ActivityCenterGhH5 = {viewName = "ActivityCenterGhH5View", viewPath = "UIView/GHLycoris", prefabName = "ActivityCenterGhH5Panel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    GHlotteryActCenter = {viewName = "GHlotteryActCenterView", viewPath = "UIView/Activity", prefabName = "GHlotteryActCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    GhGameMatchPoster = {viewName = "GhGameMatchPosterView", viewPath = "UIView/GHGameMatch", prefabName = "GhGameMatchPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    ActivityNewbieAreaMajhongStudy = {viewName = "ActivityNewbieAreaMajhongStudyView", viewPath = "UIView/Activity", prefabName = "ActivityNewbieAreaMajhongStudy"},

    ActivityNewbieRoleGiveAway = {viewName = "ActivityNewbieRoleGiveAwayView", viewPath = "UIView/Activity", prefabName = "ActivityNewbieRoleGiveAway"},
    Anniversary4Center = {viewName = "Anniversary4CenterView", viewPath = "UIView/Anniversary4", prefabName = "Anniversary4CenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    DALLinkageH5 = {viewName = "DALLinkageH5View", viewPath = "UIView/DALLinkageH5", prefabName = "DALLinkageH5Panel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    DALLinkageCenter = {viewName = "DALLinkageCenterView", viewPath = "UIView/DALLinkage", prefabName = "DALLinkageCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    LeisureRankHelpRule = {viewName = "LeisureRankHelpRuleView", viewPath = "UIView/GameHelp", prefabName = "LeisureRankHelpRulePanel"},
    DiscordBindRule  = {viewName = "ActivityDiscordRuleView", viewPath = "UIView/GameHelp", prefabName = "ActivityDiscordRulePanel"},

    --台麻段位战
    TaiWanMatchPoster = {viewName = "TaiWanMatchPosterView", viewPath = "UIView/TaiWanRank", prefabName = "TaiWanMatchPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    ActivityFarewelGardenCenter = {viewName = "ActivityFarewelGardenCenterView", viewPath = "UIView/FarewelGarden", prefabName = "ActivityFarewelGardenCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    XuanXueOrKeXuePoster =  {viewName = "XuanXueOrKeXuePosterView", viewPath = "UIView/XuanXueOrKeXue", prefabName = "XuanXueOrKeXuePosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --KD 联动
    KdActPoster = {viewName = "KdActPosterView", viewPath = "UIView/Activity/KdAct", prefabName = "KdActPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    -- LoveCare
    LoveCareCenter = {viewName = "LoveCareCenterView", viewPath = "UIView/LoveCare", prefabName = "LoveCareCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},

    --KJ
    KJActCenter =  {viewName = "KJActCenterView", viewPath = "UIView/Activity/KJAct", prefabName = "KJActCenterPanel", viewLayer = UILAYER.MIDLE, fullScreen = true},
    --社团活动
    ClubActPoster     = {viewName = "ClubActPosterView", viewPath = "UIView/Club", prefabName = "ClubActPosterPanel", viewLayer = UILAYER.MIDLE, fullScreen = false},

}   

--[[
    资源预加载, 打开UIViewDef里面的界面时候需要预先加载的子界面资源
]]
UIPreloadDef = {

}

--[[
    一些入口UI
    入口UI打开后，会进入一个栈， 关闭后会退出栈
]]
UIEntryDef = {
    [UIViewDef.Hall] = true,
    [UIViewDef.PersonalCenter] = true,
    [UIViewDef.ActivitySummerLiveMain] = true,
    [UIViewDef.Shop] = true,
    [UIViewDef.Matching] = true,
    [UIViewDef.Draw] = true,
    [UIViewDef.FriendRoomMain] = true
}

function M.HideView(def)
    if def == nil then
        logError("HideView def is nil")
        return
    end
    GameModules.UIMgr:CloseView(def.viewName)
end

function M.ActiveView(def,state)
    if def == nil then
        logError("ActiveView def is nil")
        return
    end
    GameModules.UIMgr:ActiveView(def.viewName,state)
end

function M.ShowView(def, ...)
    if def == nil then
        logError("ShowView def is nil")
        return
    end

    if def then
        if def.fullScreen then
            local args = {...}
            if not ((def.viewName == "MatchingView" and args[1] == true) or def.viewName == "LoginView" ) then
                SoundManager.StopAudioByType(SoundType.RoleAct)
                SoundManager.StopAudioByType(SoundType.RoleAuto)
                SoundManager.StopAudioByType(SoundType.Voice)
            end
        end
        Event.Brocast(InternalEvt.on_ready_view_show,def.fullScreen,def.viewName)
    end
   GameModules.UIMgr:ShowViewAsync(def, ...)
end

function M.IsViewShow(def)
    if def == nil then
        logError("IsViewShow def is nil")
        return
    end

    return GameModules.UIMgr:IsViewShow(def.viewName)
end

function M.FindView(def)
    if def == nil then
        logError("FindView def is nil")
        return
    end
    return GameModules.UIMgr:FindView(def.viewName)
end

function M.CloseOtherFriendRoom(ignoreView)
    local friendRoomViews = {
        UIViewDef.AK2PFriendReady,
        UIViewDef.FriendRoomReady,
        UIViewDef.MemoryMahjongRoom,
    }
    for i, v in ipairs(friendRoomViews) do
        if v ~= ignoreView then
            UIHelper.HideView(v)
        end
    end
end

--有些技能必杀技需要限制尺寸
function M.IsScreenLimitSkillViewDef(UIViewDefName)
    if UIViewDefName == UIViewDef.SkillEmoSpine
    then
        return true
    end
    return false
end

----------各种技能弹窗------------
---@return UIViewDef time state:是否是替代的必杀技显示
function M.GetSkillViewDef(role_id, skin_id,model,is_preview,extraParam1)
    local skill_spine_res_name = CommonHelper.GetSkillSpineResName(role_id,skin_id,model)
    if CommonHelper.CheckRoleSpineExist(skill_spine_res_name) == false then
        return UIViewDef.SkillSpine,nil,true
    end

    if role_id == EnumDefine.SpecialRole.EnomiyaMio then

        if skin_id == 1001604 then
            return UIViewDef.SkillJglSp,4.2
        else
           return UIViewDef.SkillEmoSpine,2.7
        end

    elseif role_id == EnumDefine.SpecialRole.AURORA then

        if skin_id == 1001203 then
            return UIViewDef.SkillXixueSP,4
        else
            return UIViewDef.SkillVampire,3.5
        end
    elseif skin_id == 1004903 then
        return UIViewDef.SkillEllaSp,6
    elseif skin_id == 1002202 then
        return UIViewDef.SkillSnowQueen,3.7
    elseif skin_id == 1001505 then
        return UIViewDef.SkillYwyzSp,6
    elseif skin_id == 1001402 then
        return UIViewDef.SkillSpine,3
    elseif skin_id == 1002205 then
        return UIViewDef.SkillBupoSp, 4.6
    elseif skin_id == 1002206 then
        if model == 0 then
            return UIViewDef.SkillBupoUR1, 5.8
        else
            return UIViewDef.SkillBupoUR2, 5.8
        end
    elseif role_id == EnumDefine.SpecialRole.LongGirl then
        if skin_id == 1002402 then
            return UIViewDef.SkillGuitar
        elseif skin_id == 1002404 then
            return UIViewDef.SkillYzSp,6.5
        else
            return UIViewDef.SkillDragon
        end
    elseif role_id == 10007 and skin_id == 1000705 then
        return UIViewDef.SkillSakura,5.0
    elseif role_id == 10009 and skin_id == 1000905 then
        return UIViewDef.SkillMarinUR,3.5
    elseif role_id == 10021 and skin_id == 1002105 then
        return UIViewDef.SkillKokura,3.5
    elseif role_id == 10034 and skin_id == 1003403 then
        return UIViewDef.SkillAirXi,4.0
    elseif role_id == 10014 and skin_id == 1001405 then
        return UIViewDef.SkillYdxUR,6
    elseif role_id == 10034 and skin_id == 1003406 then
        return UIViewDef.SkillAirXiUR,6.3
    elseif role_id == 10013 and skin_id == 1001306 then 
        return UIViewDef.SkillByFnSp,6
    elseif role_id == 10035 then            
        if skin_id == 1003502 then
            return UIViewDef.SkillRuYue2,4
        elseif skin_id == 1003504 then
            return UIViewDef.SkillRyls, 4.6
        elseif skin_id == 1003505 then
            return UIViewDef.SkillRylsSP,5.5
        else
            return UIViewDef.SkillRuYue1,3
        end
    elseif role_id == EnumDefine.SpecialRole.Gemini then
         if  skin_id == 1004104 then
            return UIViewDef.SkillszSp,6
         else
            return UIViewDef.SkillTysz, 3.5
         end
         
    elseif role_id == 20008 and skin_id == 2000802 then
        return UIViewDef.SkillSpineChiMu, 4.5
    elseif role_id == 20008 and skin_id == 2000801 then
        return UIViewDef.SkillSpineChiMuJueXing
    elseif role_id == 20014 then
        if skin_id == 2001401 then
            return UIViewDef.SkillYtksSkin1,4
        elseif skin_id == 2001402 then
            return UIViewDef.SkillYtksSkin2,4
        elseif skin_id == 2001403 then
            return UIViewDef.SkillYtksSkin3,4
        end
        return UIViewDef.SkillYtks,4
    elseif role_id == 10010 and skin_id == 1001005 then
        return UIViewDef.SkillAlsSP, 3.4
    elseif role_id == 10021 then
        if skin_id == 1002107 then
            return UIViewDef.SkillxczUR,6
        elseif skin_id == 1002108 then
            return UIViewDef.SkillXczSp,5.5
        else
            return UIViewDef.SkillSpine
        end
    elseif role_id == 10030 and skin_id == 1003004 then
        return UIViewDef.SkillFjsp, 6
    elseif role_id == 10048 then
        if skin_id == 1004802 then
            return UIViewDef.SkillWeiLeDarkness, 4
        end
        return UIViewDef.SkillWeiLeLight, 3.2
    elseif role_id == 10042 and skin_id == 1004203 then
        return UIViewDef.SkillYin,6
    elseif role_id == 10023 and skin_id == 1002304 then
        return UIViewDef.SkillYangCai,5.3
    elseif skin_id == 1005002 then
        return UIViewDef.SkillCxlSp,6
    elseif skin_id == 1005005 then
        return UIViewDef.SkillCxlUR,6.8
    elseif skin_id == 1005003 then
        return UIViewDef.SkillCxlTTSp,4.8

    elseif role_id == EnumDefine.SpecialRole.MiXiao then
        if skin_id == 0 then
            if extraParam1 == 1 then
                return UIViewDef.SkillNiXiaoA2, 6
            else
                return UIViewDef.SkillNiXiaoA1, 6
            end
        elseif skin_id == 1005701 then
            if extraParam1 == 1 then
                return UIViewDef.SkillNiXiaoB2, 6
            else
                return UIViewDef.SkillNiXiaoB1, 6
            end
        elseif skin_id == 1005702 then
            return UIViewDef.SkillBpmxSpecial,7.5
        elseif skin_id == 1005703 then
            return UIViewDef.SkillBpmxSwim,3.5
        end
        return UIViewDef.SkillNiXiaoA1, 6
    elseif skin_id == 1003604 then
        return UIViewDef.SkillHuiYaZiSp,6.5
    elseif skin_id == 1003606 then
        return UIViewDef.SkillHyzSp,6.2
    elseif skin_id == 1001105 then
        return UIViewDef.SkillMnySp, 5.8
    elseif skin_id == 1006502 then
        return UIViewDef.SkillqxSp,5.7
    elseif skin_id == 1005103 then
        return UIViewDef.SkillSlfnSp,5.2
    elseif role_id == EnumDefine.SpecialRole.LuoQiYa then
        if skin_id == 0 then
            return UIViewDef.SkillLqy1, 5
        elseif skin_id == 1006601 then
            return UIViewDef.SkillLqy2, 5
        elseif skin_id == 1006602 then
            return UIViewDef.SkillLqy3,5
        elseif skin_id == 1006603 then
            return UIViewDef.SkillLqy4,7
        end
        return UIViewDef.SkillLqy1, 5
    elseif skin_id == 1004404 then
        return UIViewDef.SkillLuoLeiLai,5.3
    elseif skin_id == 1001703 then
        return UIViewDef.SkillJsqsSp,5.7
    elseif skin_id == 1001803 then
        return UIViewDef.SkillJslnSp,5.7
    elseif skin_id == 1006702 then
        return UIViewDef.SkillYxnSp,6.5
    else
        return UIViewDef.SkillSpine
    end 
end

function M.ShowSkillView(role_id, skin_id,model,preview,extraParam1)

    local def,time,state = M.GetSkillViewDef(role_id,skin_id,model,false,extraParam1)
    if state == true then--如果资源不存在，通临时替代方案
        logError("Role Skill not exsits %s %s",role_id,skin_id);
        return;
    end

    if UIHelper.IsViewShow(UIViewDef.ReportWeeklyMain) then
        local model = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
        if model then
            local video_data = model:GetCurVideoData()
            if video_data and video_data.isWeeklyReport then
                --需要调整必杀技的层级
                def.weekly_pop_layer = UILAYER.MIDLE       
            end
        end
    end
    UIHelper.ShowView(def,role_id,skin_id,model,preview)
    def.weekly_pop_layer = nil
end

function M.HideAllSkillView()
    UIHelper.HideView(UIViewDef.SkillEmoSpine)
    UIHelper.HideView(UIViewDef.SkillSpine)
    UIHelper.HideView(UIViewDef.SkillSnowQueen)
    UIHelper.HideView(UIViewDef.SkillDragon)
    UIHelper.HideView(UIViewDef.SkillGuitar)
    UIHelper.HideView(UIViewDef.SkillSakura)
    UIHelper.HideView(UIViewDef.SkillMarinUR)
    UIHelper.HideView(UIViewDef.SkillKokura)
    UIHelper.HideView(UIViewDef.SkillAirXi)
    UIHelper.HideView(UIViewDef.SkillRuYue1)
    UIHelper.HideView(UIViewDef.SkillRuYue2)
    UIHelper.HideView(UIViewDef.SkillYdxUR)
    UIHelper.HideView(UIViewDef.SkillVampire)
    UIHelper.HideView(UIViewDef.SkillXixueSP)
    UIHelper.HideView(UIViewDef.SkillSpineChiMu)
    UIHelper.HideView(UIViewDef.SkillSpineChiMuJueXing)
    UIHelper.HideView(UIViewDef.SkillAlsSP)
    UIHelper.HideView(UIViewDef.SkillxczUR)
    UIHelper.HideView(UIViewDef.SkillXczSp)
    UIHelper.HideView(UIViewDef.SkillFjsp)
    UIHelper.HideView(UIViewDef.SkillWeiLeDarkness)
    UIHelper.HideView(UIViewDef.SkillWeiLeLight)
    UIHelper.HideView(UIViewDef.SkillYin)
    UIHelper.HideView(UIViewDef.SkillYangCai)
    UIHelper.HideView(UIViewDef.SkillJglSp)
    UIHelper.HideView(UIViewDef.SkillCxlSp)
    UIHelper.HideView(UIViewDef.SkillCxlUR)
    UIHelper.HideView(UIViewDef.SkillRylsSP)
    UIHelper.HideView(UIViewDef.SkillCxlTTSp)
    UIHelper.HideView(UIViewDef.SkillAirXiUR)
    UIHelper.HideView(UIViewDef.SkillLqy1)
    UIHelper.HideView(UIViewDef.SkillLqy2)
    UIHelper.HideView(UIViewDef.SkillLqy3)
    UIHelper.HideView(UIViewDef.SkillLuoLeiLai)
    UIHelper.HideView(UIViewDef.SkillszSp)
    UIHelper.HideView(UIViewDef.SkillYtks)
    UIHelper.HideView(UIViewDef.SkillYtksSkin1)
    UIHelper.HideView(UIViewDef.SkillYtksSkin2)
    UIHelper.HideView(UIViewDef.SkillYtksSkin3)
    UIHelper.HideView(UIViewDef.SkillHyzSp)
end
------------------------------------

--初始动画按钮
function M.InitAnimBtn(viewInst, btnGo, clickHandle)
    local tmpBtnInfo = {}
    tmpBtnInfo.btnGo = btnGo
    -- 按钮动画及事件
    local tmpAnimTrans = btnGo.transform:Find("Animator")
    local tmpButtonAnimationCmpt = (tmpAnimTrans and tmpAnimTrans:GetComponent("ButtonAnimation") or nil)
    if FunctionUtil.IsNil(tmpButtonAnimationCmpt) or not tmpButtonAnimationCmpt.enabled then
        if clickHandle then
            UITools.AddSelfClickHandle(viewInst, tmpBtnInfo.btnGo, clickHandle)
        end
    else
        tmpBtnInfo.animGo = tmpAnimTrans.gameObject
        tmpBtnInfo.btnAnimCmpt = tmpButtonAnimationCmpt
        if clickHandle then
            tmpButtonAnimationCmpt.Click = function(clickGo)
                clickHandle(viewInst, clickGo)
            end
        end
    end

    -- 红点
    local tmpRedDotTrans
    if FunctionUtil.IsNil(tmpAnimTrans) then
        tmpRedDotTrans = btnGo.transform:Find("RedDot")
    else
        tmpRedDotTrans = tmpAnimTrans:Find("RedDot")
    end

    if not FunctionUtil.IsNil(tmpRedDotTrans) then
        tmpBtnInfo.redDotGo = tmpRedDotTrans.gameObject
        tmpBtnInfo.redDotGo:SetActive(false)
    end

    return tmpBtnInfo
end

--[[
    elemsBinder: cardBg:牌的背景图(白板)， cardFlag:牌的纹理图
    flag:牌的数值
    resLoad:对应UI界面的uiResLoaderCmptCache
]]
function M.ShowCardFlag(cardGo, flag, resLoad,card_bg_id,card_face_id)

    local bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local card_bg_id = card_bg_id and card_bg_id or bagPackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    local card_face_id = card_face_id and card_face_id or bagPackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    if card_bg_id == nil then
        card_bg_id = 14001
    end
    --牌面
    if card_face_id == nil or card_face_id == 0 or card_face_id == 26002 then
        card_face_id = 26001
    end
    local card_bg_res = "back_white_" .. card_bg_id
    local elemsBinder = CommonHelper.GetUIElemBinder(cardGo)
    elemsBinder.cardBg.sprite = resLoad:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
    if GameHelper.IsBaiBan(flag) then
        elemsBinder.cardFlag.gameObject:SetActive(false)
        M.SetUiCardWGNumSprite(elemsBinder.cardWG,flag,resLoad)
        return elemsBinder
    else
        elemsBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_"..card_face_id
        elemsBinder.cardFlag.sprite = resLoad:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag))
    end
    M.SetUiCardWGNumSprite(elemsBinder.cardWG,flag,resLoad)
    return elemsBinder
end

function M.ShowCardBack(cardGo, resLoad,card_bg_id)
    local card_bg_id = card_bg_id and card_bg_id or GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.CardBack)
    if card_bg_id == nil then
        card_bg_id = 14001
    end
    local card_bg_res = "back_" .. card_bg_id
    local elemsBinder = CommonHelper.GetUIElemBinder(cardGo)
    elemsBinder.cardFlag.gameObject:SetActive(false)
    if elemsBinder.cardWG then
        elemsBinder.cardWG.gameObject:SetActive(false)
    end
    elemsBinder.cardBg.sprite = resLoad:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
end

function M.SetUiCardWGNumSprite(imgComp,flag,res)
    if res == nil or imgComp == nil  then
        return
    end
    
    if imgComp then
        if GameHelper.IsHuaCard(flag) then
            imgComp.gameObject:SetActive(false)
            return
        end

        if GameHelper.IsYouCard(flag) then
            imgComp.gameObject:SetActive(false)
            return
        end

        if GameHelper.IsUniCard(flag) or GameHelper.IsPurgatoryWildCard(flag) then
            imgComp.gameObject:SetActive(false)
            return
        end

        local sprite_name = GameHelper.GetTexWGNameByFlag(flag)
        if sprite_name then
            imgComp.sprite = res:LoadAtlasSpr("CardsWG",sprite_name)
        end 
       if GameParam.ShowMjTileWG then
           imgComp.gameObject:SetActive(true)
       else
           imgComp.gameObject:SetActive(false)
       end
    end
end

function M.LoadUiEquipCardFlag(flag,resLoad)
    local bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local card_face_id = bagPackModel:GetEquipID(EnumDefine.ItemType.CardFace) 
    --牌面
    if card_face_id == nil or card_face_id == 0  or card_face_id == 26002 then
       card_face_id = 26001
    end
    local path = EnumDefine.AtlasName.Cards.."/card_"..card_face_id
    return resLoad:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag))
end

function M.LoadUiCardFlag(card_face_id,flag,resLoad)

    if card_face_id == nil or card_face_id == 0  or card_face_id == 26002 then
        card_face_id = 26001
    end
    local path = EnumDefine.AtlasName.Cards.."/card_"..card_face_id
    return resLoad:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag)) 
end

--[[
    重用节点下的UI元素
]]
function M.GetChildObj(roots, go, num)
    local childCount = roots.childCount
    
    if childCount >= num then
        local go = roots:GetChild(num - 1)
        go.gameObject:SetActive(true)
        return go.gameObject
    else
        return FunctionUtil.newObject(go, roots)
    end
end

function M.HideLeftObj(roots, activeNum)
    local childCount = roots.childCount
    if childCount > activeNum then
        for i = activeNum + 1, childCount do
            local go = roots:GetChild(i - 1)
            go.gameObject:SetActive(false)
        end
    end
end

function M.DestroyChildObj(roots)
    local childCount = roots.childCount
    for i = 1, childCount do
        local go = roots:GetChild(i - 1)
        FunctionUtil.destroy(go.gameObject)
    end
end

--[[
    重用节点下的UI元素,当前节点下可能会有多个种类的元素
    例如包含了牌和间隔
    cache_tab:用来缓存元素的, 首次会传回去，后续都要传过来
]]

function M.GetChildObjByCache(roots, go, num, cache_tab, using_tab,setparent)
    if cache_tab == nil then
        cache_tab = {}
        cache_tab[1] = go
        using_tab = {}
    end
    local newGo
    if #cache_tab > 0 then
        newGo = cache_tab[1]
        table.remove(cache_tab, 1)
        newGo:SetActive(true)
        if setparent then
            newGo.transform:SetParent(roots)
            newGo.transform.localScale = Vector3(1,1,1);
        end
        newGo.transform:SetSiblingIndex(num - 1)
        table.insert(using_tab, newGo)
        return newGo, cache_tab, using_tab
    else
        local newGo = FunctionUtil.newObject(go, roots)
        newGo.transform:SetSiblingIndex(num - 1)
        table.insert(using_tab, newGo)
       return newGo, cache_tab, using_tab
    end
end

function M.HideLeftObjByCache(cache_tab, using_tab)
    if cache_tab == nil or #cache_tab <= 0 then
        return
    end

    for _, go in ipairs(cache_tab) do
        go:SetActive(false)
    end
end

function M.RecycleObj(cache_tab, using_tab)
    if cache_tab == nil or using_tab == nil then
        return
    end
    local len = #using_tab
    for i = len, 1, -1 do
        table.insert(cache_tab, using_tab[i])
        table.remove(using_tab, i)
    end
end

---@param isRoleImg 仅仅立绘特殊处理
---@param number voiceModel 仅限于不破弥霄机制要用到的，加载时有个特殊判断逻辑
local function GetRoleResName(role_id, skin_id,model, default_name,isRoleImg,voiceModel)
    if skin_id == nil or role_id == nil then
        logError("LoadRoleImg skin_id is nil")
        return default_name
    end
    local res_name
    if role_id == 0 then
        res_name = default_name
    else
        if skin_id == -1 then
            res_name = default_name
        else
            if skin_id == 0 then
                res_name = string.format("%s_%s", role_id, skin_id)
                if role_id == EnumDefine.SpecialRole.AURORA then
                    if model ~= nil and model ~= 0 then
                        res_name = res_name.."_"..model
                    end
                elseif isRoleImg and voiceModel and role_id == EnumDefine.SpecialRole.MiXiao then
                    res_name = res_name .."_"..voiceModel
                end
            else
                local skin_cfg_item = Configuration.role_skin_config[skin_id]
                if skin_cfg_item == nil then
                    logError("skin_cfg_item is nil skin_id = %s", skin_id)
                    return default_name
                end
                res_name = skin_cfg_item.skin_img
                --不同形态不同的资源
                if role_id == EnumDefine.SpecialRole.AURORA then
                    if model ~= nil and model ~= 0 and skin_id ~= 1001202 and skin_id ~= 1001203 then --吸血鬼有个皮肤不区分黑白天
                        res_name = res_name.."_"..model
                    end
                elseif isRoleImg and role_id == EnumDefine.SpecialRole.BuPo then
                    if model ~= nil and model ~= 0 and skin_id == 1002206 then
                        res_name = res_name.."_"..model
                    end
                elseif isRoleImg and voiceModel and role_id == EnumDefine.SpecialRole.MiXiao and skin_id ~= 1005702 and skin_id ~= 1005703 then
                    res_name = res_name .."_"..voiceModel
                end
            end
        end
    end
    return res_name
end

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

--[[
    加载角色立绘
]]
function M.LoadRoleImg(role_id, skin_id, model, resLoad, img, panel_name,voiceModel)

    local res_name = GetRoleResName(role_id, skin_id,model, "personal_img_unknown",true,voiceModel)
    local role_show_cfg_item
    local panel_cfg_item

    if img ~= nil and res_name ~= "personal_img_unknown" then
        role_show_cfg_item = Configuration.role_show_config[res_name]
        if role_show_cfg_item == nil then
            logError("LoadRoleImg role_show_cfg_item is nil role_id %s, skin_id = %s ,res_name = %s", role_id, skin_id,res_name)
            return
        end
        panel_cfg_item = role_show_cfg_item[panel_name]
        if panel_cfg_item == nil then
            logError("panel_cfg_item is nil %s,%s,%s", panel_name, role_id, skin_id)
        end
        res_name = panel_cfg_item.img
    end
    --
    local role_sprite = resLoad:LoadSingleSprite(EResType.RoleImg, res_name)
    if img ~= nil then
        img.sprite = role_sprite
        if panel_cfg_item ~= nil then
            img.transform.anchoredPosition = cache_vec2:Set(panel_cfg_item.pos.x, panel_cfg_item.pos.y)
            img.transform.sizeDelta = cache_vec2:Set(panel_cfg_item.size.x, panel_cfg_item.size.y)
            img.transform.localEulerAngles = cache_vec3:Set(panel_cfg_item.rot.x, panel_cfg_item.rot.y, panel_cfg_item.rot.z)
        end
    end
    return role_sprite
end

function M.LoadHeadSimpleInTable(role_id,skin_id,model,display,resLoad)
    local res_name = GetRoleResName(role_id, skin_id,model, "10001_0")
    if display and role_id == EnumDefine.SpecialRole.EnomiyaMio then
        if model == 0 or model == nil then
            res_name = res_name.."_0_"..EnumDefine.RoleDisplayType.OpenEye
        else
            res_name = res_name.."_"..EnumDefine.RoleDisplayType.OpenEye
        end
    end
    return resLoad:LoadSprite(EResType.Icon_SimpleHead, res_name)
end

function M.LoadHeadSimple(role_id, skin_id,model, resLoad)

    local res_name = GetRoleResName(role_id, skin_id,model, "10001_0")
    return resLoad:LoadSprite(EResType.Icon_SimpleHead, res_name)
end



function M.LoadCustomHead(headId,role_id,skin_id,model,resLoad)
    local res_name = "10001_0"
    if headId ~= nil and headId > 0 then
        if headId > 100000000 then
            local idStr = tostring(headId)
            role_id = tonumber(string.sub(idStr,1,5))
            local transSkinId = tonumber(string.sub(idStr,6,7))
            model = tonumber(string.sub(idStr,8,9))
            if transSkinId > 0 then
                skin_id = tonumber(string.sub(idStr,1,7))
            else
                skin_id = 0
            end
            res_name = GetRoleResName(role_id, skin_id,model, "10001_0")
        else
            res_name = tostring(headId)
        end
    else
        if headId == nil then
            logError("headId Nil!")
        end
        res_name = GetRoleResName(role_id, skin_id,model, "10001_0")
    end
    return resLoad:LoadSprite(EResType.Icon_SimpleHead, res_name)
end

-- --过时！！！！
-- function M.LoadHead(role_id, skin_id,model, resLoad)
--     local res_name = GetRoleResName(role_id, skin_id,model, "10001_0")
--     return resLoad:LoadSprite(EResType.Icon_Head, res_name)
-- end

function M.LoadBigHead(role_id, skin_id,model, resLoad)
    local res_name = GetRoleResName(role_id, skin_id,model, "10001_0")
    return resLoad:LoadSprite(EResType.Icon_BigHead, res_name)
end

local yiman_num_to_sprite_name = {
    [1] = "yiman",
    [2] = "erbeiyiman",
    [3] = "sanbeiyiman",
    [4] = "sibeiyiman",
    [5] = "wubeiyiman",
    [6] = "liubeiyiman",
    [7] = "qibeiyiman",
    [8] = "babeiyiman",
}
--[[
]]
function M.GetSpecialTitleName(suffix, all_point, all_fang_num, isSpecialFan)
    local sprite_name
    if all_fang_num >= 5 then
        sprite_name = "manguan"
        --6-7跳满
        if all_fang_num >= 6 then
            sprite_name = "tiaoman"
        end
        --倍满
        if all_fang_num >= 8 then
            sprite_name = "beiman"
        end
        --三倍满
        if all_fang_num >= 11 then
            sprite_name = "sanbeiman"
        end
        --役满（四倍满）
        if all_fang_num >= 13 then
             --,2-8倍役满
            local num = math.floor(all_fang_num / 13)
            if num > 8 then
                num = 8
            end
            sprite_name = yiman_num_to_sprite_name[num]
            if num == 1 and not isSpecialFan then
                sprite_name = "leijiyiman"
            end
        end
    else
        if all_point >= 2000 then
            sprite_name = "manguan"
        end
    end
    if sprite_name ~= nil and suffix ~= nil then
        return suffix .. sprite_name
    end
    return sprite_name
end

function M.GetBleedHuSpecialTitleName(suffix, all_point, all_fang_num, isSpecialFan)
    
    local sprite_name
    if all_fang_num >= 5 then
        sprite_name = "manguan"
        --6-7跳满
        if all_fang_num >= 6 then
            sprite_name = "tiaoman"
        end
        --倍满
        if all_fang_num >= 8 then
            sprite_name = "beiman"
        end
        --三倍满
        if all_fang_num >= 11 then
            sprite_name = "sanbeiman"
        end
        --役满（四倍满）
        if all_fang_num >= 13 then
            sprite_name = "yiman"
        end
    else
        if all_point >= 2000 then
            sprite_name = "manguan"
        end
    end
    if sprite_name ~= nil and suffix ~= nil then
        return suffix .. sprite_name
    end
    return sprite_name
end

--数字 -> 中文大写数字
function M.NumToCapNum(num)
    return i18NStr["COMMON_NUM_CAP_" .. num]
end

local test_skin_ids = { 0, 1000101,1000201,1000202,1000301, 1000401, 1000501, 1000601,2000101, 2000201}
local test_role_ids = {10001, 10002, 10003, 10004, 10005, 10006, 20001, 20002}
function M.GetTestRoleID()
    local role_idx = math.random(1, #test_role_ids)
    local skin_idx = math.random(1, #test_skin_ids)
    return test_role_ids[role_idx], test_skin_ids[skin_idx]
end

--[[
    一番券 -》 图标
]]
function M.GetTickIcon(num)
    if num <= 80 then
        return "common_icon_quan_60"
    elseif num <= 400 then
        return "common_icon_quan_300"
    elseif num <= 850 then
        return "common_icon_quan_600"
    elseif num <= 1700 then
        return "common_icon_quan_1200"
    elseif num <= 2700 then
        return "common_icon_quan_2500"
    elseif num <= 4500 then
        return "common_icon_quan_3500"
    elseif num <= 10000 then
        return "common_icon_quan_10000"
    else
        return "common_icon_quan_10000"
    end
end

--猫头鹰比数量-> 图标
function M.GetCoinIcon(num)
    if num <= 5000 then
        return "common_icon_bi_1"
    elseif num <= 30000 then
        return "common_icon_bi_2"
    elseif num <= 70000 then
        return "common_icon_bi_3"
    elseif num <= 150000 then
        return "common_icon_bi_4"
    elseif num <= 310000 then
        return "common_icon_bi_5"
    elseif num <= 520000 then
        return "common_icon_bi_6"
    elseif num <= 1100000 then
        return "common_icon_bi_7"
    else
        return "common_icon_bi_7"
    end
end

--服饰券S数量-》图标

function M.GetOutfitIcon(num)
    if num <= 80 then
        return "common_icon_qutfit_1"
    elseif num <= 400 then
        return "common_icon_qutfit_2"
    elseif num <= 800 then
        return "common_icon_qutfit_3"
    elseif num <= 1650 then
        return "common_icon_qutfit_4"
    elseif num <= 2500 then
        return "common_icon_qutfit_5"
    elseif num <= 4200 then
        return "common_icon_qutfit_6"
    else
        --8500
        return "common_icon_qutfit_7"
    end
end

function M.GetItemIcon(item_cfg, num)
    if item_cfg.id == EnumDefine.VirtualItemID.Ticket then
        return M.GetTickIcon(num)
    elseif item_cfg.id == EnumDefine.VirtualItemID.Coin then
        return M.GetCoinIcon(num)
    else
        return item_cfg.icon
    end
end

function M.LoadItemIcon(item_cfg, num, uiResLoaderCmptCache)
    return uiResLoaderCmptCache:LoadItem(item_cfg.icon)
end

function M.LoadTableBtnsIcon(sprite,name,uiResLoaderCmptCache,needLanguage,item_id)
    local atlas = "RoomBtns"
    local default_id = 40002--40002为默认按钮样式
    if item_id == nil then
        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
        local use_bgm_id = bagpackModel:GetEquipID(EnumDefine.ItemType.TableButtonStyle)
        if use_bgm_id == nil then
            use_bgm_id = default_id;
        end
        item_id = use_bgm_id
    end
    if item_id ~= default_id then
        atlas = atlas.."_"..item_id
    end
    local sprite_path, prefix = LocalizationUtil.GetLanSpritePath(nil, atlas);
    local res_name = name
    if prefix ~= nil then
        res_name = name .. prefix
    end
    --不需要多语言
    if needLanguage == false then
        res_name = name;
    end
    sprite.sprite = uiResLoaderCmptCache:LoadAtlasSpr(sprite_path,res_name);
    if sprite.sprite == nil then
        sprite.sprite = uiResLoaderCmptCache:LoadAtlasSpr("RoomBtns",res_name);
        return
    end
    sprite:SetNativeSize()
end

--[[
    获取消耗的货币图标
]]
function M.GetCostIcon(item_id)
    -- if item_id == EnumDefine.VirtualItemID.Ticket then
    --     return "common_icon_quan_small"
    -- elseif item_id == EnumDefine.VirtualItemID.Coin then
    --     return "common_icon_coin_small"
    -- else
    --     logWarn("not proces cost type item_id = %s", item_id)
    -- end
    return "icon_" .. item_id
end

function M.GetUnCostIcon(item_id)
    return "un_icon_" .. item_id
end

function M.LoadCostIcon(item_id, uiResLoaderCmptCache)
    return uiResLoaderCmptCache:LoadSprite(EResType.Icon_CostIcon, M.GetCostIcon(item_id))
end

--根据场景生成不同的事件key
function M.CreateEventKey(action)
    if action == nil then
        return "";
    end
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType();
    if pre_proce_type == EProceStateType.Hall then
        local match = GameModules.UIMgr:IsViewShow(UIViewDef.Matching.viewName);
        if match then
            action = "ranked_match_"..action;
        else
            action = "mainpage_"..action;
        end
    elseif pre_proce_type == EProceStateType.NormalRoom then
        local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local enter_room_data = normalGameModel:GetEnterRoomData()
        if enter_room_data ~= nil then
            if enter_room_data.options.player_count == 3 then
                action = "ranked_match_3_room_"..action;
            elseif enter_room_data.options.player_count == 4 then
                action = "ranked_match_4_room_"..action;
            end
        end
    else
        action = "mainpage_"..action;
    end
    return action;
end

function M.HideDirectiveView()
    UIHelper.HideView(UIViewDef.DirectiveReady)
    UIHelper.HideView(UIViewDef.DirectiveStart)
    UIHelper.HideView(UIViewDef.DirectiveCardInfo)
    UIHelper.HideView(UIViewDef.DirectiveReplenish)
    UIHelper.HideView(UIViewDef.DirectiveLog)
    UIHelper.HideView(UIViewDef.DirectiveSelectPlayer)
    UIHelper.HideView(UIViewDef.DirectiveWreck)
    UIHelper.HideView(UIViewDef.DirectiveTingTip)
end

function M.GetSpecialUserTag(user_id,user_tag,is_replay,is_watching,my_user_id)
    --圣诞标识要额外处理，正在进行中的对局，除了自己，不能看见标识
    local userId = user_id
    local userTag = user_tag
    if is_replay then
        if is_watching and userId ~= my_user_id and userTag == 4 then
            userTag = 0
        end
    else
        if userId ~= my_user_id and userTag == 4 then
            userTag = 0
        end
    end
    return userTag
end

--设置名字
function M.SetCommNameTagShow(nameTagShowGo,resLoad,name,nameTagId,childAlignment,maxWeight)
    if nameTagShowGo == nil then
        return
    end
    --nameTagId = 1
    local commNameTagShowBinder = CommonHelper.GetUIElemBinder(nameTagShowGo)
    local name = LuaUtil.ReplaceSpaceComplete(name)
    commNameTagShowBinder.nameTxt.text = name
    if nameTagId and nameTagId > 0 then
        commNameTagShowBinder.tagInconTrans.gameObject:SetActive(true)
        commNameTagShowBinder.tagIncon.sprite = resLoad:LoadAtlasSpr("PersonalNewInfo", "name_icon_"..nameTagId)
        commNameTagShowBinder.fXTagIncon.sprite = resLoad:LoadAtlasSpr("PersonalNewInfo", "name_icon_"..nameTagId)
    else
        commNameTagShowBinder.tagInconTrans.gameObject:SetActive(false)
    end
    childAlignment = childAlignment or EnumDefine.NameTagLayoutType.Mid
    if childAlignment then
        local parentTrans
        if childAlignment == EnumDefine.NameTagLayoutType.Left then
            parentTrans = commNameTagShowBinder.leftLayout.transform
        elseif childAlignment == EnumDefine.NameTagLayoutType.Mid then
            parentTrans = commNameTagShowBinder.midLayout.transform
        elseif childAlignment == EnumDefine.NameTagLayoutType.Right then
            parentTrans = commNameTagShowBinder.rightLayout.transform
        end
        commNameTagShowBinder.nameTxt.gameObject.transform.parent = parentTrans
        commNameTagShowBinder.tagInconTrans.transform.parent = parentTrans
    end
end


function M.LoadRankedIcon(rankShowGo,level, player_count,resLoad,is_tw)
    if rankShowGo == nil then
        logError("rankShowGo is nil")
        return
    end
    if level == nil then
        logError("level is nil")
        level = 1
    end
    if player_count == nil then
        player_count = 4
    end
    local suffix = ""
    if player_count == 3 then
        suffix = "_3p"
    end
    if is_tw then
        suffix = "_tw"
    end
    --level = 25
    local commRankShowBinder = CommonHelper.GetUIElemBinder(rankShowGo)
    commRankShowBinder.starLayout.gameObject:SetActive(level > 21)
    if level > 21 then
        local starNum = level - 21
        commRankShowBinder.starNumText.text = starNum
    end
    local spriteLevel = level
    if spriteLevel > 21 then
        spriteLevel = 21
    end
    commRankShowBinder.rankIcon.sprite = resLoad:LoadSprite(EResType.Icon_RankedIcon, "ranked_" .. spriteLevel .. suffix)
end


function M.LoadRankedBigIcon(rankShowGo,level,resLoad)
    if rankShowGo == nil then
        logError("rankShowGo is nil")
        return
    end
    if level == nil then
        logError("level is nil")
        level = 1
    end
    local suffix = "_tw"
    local commRankShowBinder = CommonHelper.GetUIElemBinder(rankShowGo)
    commRankShowBinder.starLayout.gameObject:SetActive(level > 21)
    if level > 21 then
        local starNum = level - 21
        commRankShowBinder.starNumText.text = starNum
    end
    local spriteLevel = level
    if spriteLevel > 21 then
        spriteLevel = 21
    end
    ---埋点排查
    local ResType = EResType.Icon_RankedBigIcon;
    if ResType == nil then
        logError("Icon_RankedBigIcon nil %s",TableUtil.ToStr(EResType));
        ResType = "Icon/RankedIconBig";
    end
    commRankShowBinder.rankIcon.sprite = resLoad:LoadSprite(ResType, "ranked_" .. spriteLevel .. suffix)
end

function M.LoadLeisureRankedIcon(rankImg,leisureGameModeType,level,resLoad)
    if rankImg == nil then
        logError("rankImg is nil")
        return
    end
    if leisureGameModeType == nil then
        logError("leisureGameModeType is nil")
        return
    end
    if level == nil then
        logError("level is nil")
        level = 1
    end
    local rankImgPath
    if leisureGameModeType == EnumDefine.LeisureGameModeType.All then
        rankImgPath = string.format("ranked_%s", level)
    else
        ---@type PlayerModel
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local leisureType = playerModel:TranslateLeisureType(leisureGameModeType)
        rankImgPath = string.format("LeisureRank_%s_%s",leisureType, level)
    end
    rankImg.sprite = resLoad:LoadSprite("Icon/LeisureRankedIcon", rankImgPath)
    rankImg:SetNativeSize()
end

--是否是休闲场
function M.IsLoadLeisureRank(gameModel)
    --目前仅这6种算是
    if gameModel == EnumDefine.GameModeType.DirectiveWar or gameModel == EnumDefine.GameModeType.TaiWan
            or gameModel == EnumDefine.GameModeType.AK2P or gameModel == EnumDefine.GameModeType.YouYou or
            gameModel == EnumDefine.GameModeType.Seventeen or gameModel == EnumDefine.GameModeType.Bleed
    then
        return true
    end
    return false
end

function M.LoadMiniRankedIcon(rankShowGo,level, player_count,resLoad)
    if rankShowGo == nil then
        logError("rankShowGo is nil")
        return
    end
    if level == nil then
        logError("level is nil")
        level = 1
    end
    if player_count == nil then
        player_count = 4
    end
    local suffix = ""
    if player_count == 3 then
        suffix = "_3p"
    end
    --level = 25
    local commRankShowBinder = CommonHelper.GetUIElemBinder(rankShowGo)
    commRankShowBinder.starLayout.gameObject:SetActive(level > 21)
    if level > 21 then
        local starNum = level - 21
        commRankShowBinder.starNumText.text = starNum
    end
    local spriteLevel = level
    if spriteLevel > 21 then
        spriteLevel = 21
    end
    commRankShowBinder.rankIcon.sprite = resLoad:LoadSprite(EResType.Icon_MiniRankedIcon, "ranked_" .. spriteLevel .. suffix)
end


function M.LoadThemeBanner(img,theme_img_path,resLoad)

    local lan_code = "null"
    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        lan_code = "en"
    end
    if lan == LanguageType.ChineseSimplified then
        lan_code = "chs"
    end

    if lan == LanguageType.ChineseTraditional then
        lan_code = "cn"
    end

    if lan == LanguageType.Japanese then
        lan_code = "jp"
    end

    if lan == LanguageType.Korean then
        lan_code = "ko"
    end

    if lan_code ~="null" then
        local themeName=theme_img_path.."_"..lan_code
        img.sprite=resLoad:LoadSprite(EResType.theme, themeName);
    else
        img.sprite=resLoad:LoadSprite(EResType.theme, theme_img_path);
    end
end

function M.LoadEmoticonIcon(uiResLoaderCmptCache,emojiImg, atlas_name,name, show_idx,isSpine)
    if isSpine then
        emojiImg.sprite = uiResLoaderCmptCache:LoadAtlasSpr("GifPoster/" .. atlas_name, name)
    else
        emojiImg.sprite = uiResLoaderCmptCache:LoadAtlasSpr("GifPoster/" .. atlas_name, name.."_"..show_idx)
    end
    --emojiImg:SetNativeSize()
end
return M
