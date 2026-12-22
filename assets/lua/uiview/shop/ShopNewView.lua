--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/22 11:26:58
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local DropDownListComp = require "UIView/Common/DropDownListComp"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local ItemType = EnumDefine.ItemType
local DOTween = csharp.DOTween
local cache_vec3 = Vector3.New(0, 0, 0)
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

NetEvt.setShopMenu = "setShopMenu"

local role_sound = {
    4007,
    4003
}

local productLabel_tag_cfg = {
    [EnumDefine.productLabel.activity] = {
        key = "SHOP_ACT_TAG",
        spr = "store_tips_tag_1"
    },
    [EnumDefine.productLabel.weekly] = {
        key = "SHOP_WEEKLY",
        spr = "store_tips_tag_2"
    },
    [EnumDefine.productLabel.timeLimit] = {
        key = "DRAW_LIMIT_TAG",
        spr = "store_tips_tag_3"
    },
    [EnumDefine.productLabel.sellpack] = {
        key = "SHOP_BAG_TAG",
        spr = "store_tips_tag_2"
    }
}

local menus_configs = {
    {
        tab_type = EnumDefine.storeFirst.recommend,
        name = "SHOP_MENU_1",
        currency = { "coinBg", "outfitBg", "drawBg", "ticketBg" },
        redpoint = false,
        local_key = "recommend_red",
        local_val = 1,
    },
    {
        tab_type = EnumDefine.storeFirst.giftBag,
        name = "SHOP_MENU_4",
        currency = { "coinBg", "outfitBg", "drawBg", "ticketBg" },
        redpoint = false,
        local_key = "giftBag_red",
        local_val = 1,
    },
    {
        tab_type = EnumDefine.storeFirst.modelingShop, --造型
        name = "SHOP_MENU_6",
        when_open_vertial = 1,
        children = {
            {
                name = "SHOP_MENU_6_1",
                tab_type = EnumDefine.storeFirst.skin,
                currency = { "outfitBg" },
                root_type = EnumDefine.storeFirst.modelingShop,
                redpoint = false,
                local_key = "skin_theme_red",
                local_val = 1,
            },
            {
                name = "SHOP_MENU_6_2",
                tab_type = EnumDefine.storeFirst.skinFeatured,
                currency = { "outfitBg" },
                root_type = EnumDefine.storeFirst.modelingShop,
                redpoint = false,
                local_key = "skin_featured_red",
                local_val = 1,
            },
            {
                name = "SHOP_MENU_6_3",
                tab_type = EnumDefine.storeFirst.shiningLadder,
                currency = { "outfitBg" },
                root_type = EnumDefine.storeFirst.modelingShop,
                redpoint = false,
                local_key = "skin_shining_ladder",
                local_val = 1,
            }
        }
    },
    {   --场景&BGM
        tab_type = EnumDefine.storeFirst.BGAndBgm,
        name = "SHOP_MENU_BG_BGM",
        when_open_vertial = 1,
        children = {
            {
                tab_type = EnumDefine.storeFirst.lobbyBackGround,
                root_type = EnumDefine.storeFirst.BGAndBgm,
                name = "SHOP_MENU_9",
                currency = { "outfitBg" },
                redpoint = false,
                local_key = "lobbyBackGround_red",
                local_val = 1,
            },
            {
                tab_type = EnumDefine.storeFirst.bgmExchange,
                root_type = EnumDefine.storeFirst.BGAndBgm,
                name = "BAG_TAB_NAME_9",
                currency = { "outfitBg" },
                redpoint = false,
                local_key = "bgmExchange_red",
                local_val = 1,
            },
            {
                tab_type = EnumDefine.storeFirst.clickEff,
                root_type = EnumDefine.storeFirst.BGAndBgm,
                name = "BAG_Animation_TYPE_3",
                currency = { "outfitBg" },
                redpoint = false,
                local_key = "clickeff_red",
                local_val = 1,
            },
            {
                tab_type = EnumDefine.storeFirst.mingPaiEff,
                root_type = EnumDefine.storeFirst.BGAndBgm,
                name = "BAG_Animation_TYPE_4",
                currency = { "outfitBg" },
                redpoint = false,
                local_key = "mingPaiEff_red",
                local_val = 1,
            }
        }
    },
    {
        tab_type = EnumDefine.storeFirst.exchangeShop,
        name = "SHOP_MENU_7",
        when_open_vertial = 0,
        children = {
           
            {
                name = "SHOP_MENU_7_1",
                tab_type = EnumDefine.storeFirst.fangCouponExchange,
                currency = { "ticketBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "fangCouponExchange_red",
                local_val = 1,

            },
            {
                name = "SHOP_MENU_7_2",
                tab_type = EnumDefine.storeFirst.owlCoinExchange,
                currency = { "coinBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "owlCoinExchange_red",
                local_val = 1,
            },
            {
                name = "ai_study_credit_store",
                tab_type = EnumDefine.storeFirst.mahjongStudyExchange,
                currency = { "studyBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "mahjongStudyExchange_red",
                local_val = 1,
            },
            {
                name = "SHOP_MENU_7_3",
                tab_type = EnumDefine.storeFirst.stampExchange,
                currency = { "stampBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "stampExchange_red",
                local_val = 1,
            },
            {
                name = "SHOP_MENU_7_4",
                tab_type = EnumDefine.storeFirst.pointsShopExchange,
                currency = { "tournamentScoreBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "pointsShopExchange_red",
                local_val = 1,
            },
            {
                name = "SHOP_MENU_7_6",
                tab_type = EnumDefine.storeFirst.draw,
                currency = { "drawExBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "drawExchange_red",
                local_val = 1,
            },
            {
                name = "SHOP_MENU_7_5",
                tab_type = EnumDefine.storeFirst.sundryExchange,
                currency = { "giftBg", "ticketBg", "coinBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "sundryExchange_red",
                local_val = 1,
            },
            {
                name = "SHOP_MENU_7_7",
                tab_type = EnumDefine.storeFirst.galleryBackGround,
                currency = { "drawExBg", "galleryBg" },
                root_type = EnumDefine.storeFirst.exchangeShop,
                redpoint = false,
                local_key = "galleryExchange_red",
                local_val = RedEnumDefine.ClientRedValue.GalleryTabRedValue,
            },
        }
    },
}

Configuration.shop_menu_configs = menus_configs

local no_skin_cfg = {}
local truely_menu_config = {}

--[[
      skinTheme = {
        WhiteSweet=1,--白色甜心
        HotSpring=2,--和风温泉
        BlueMind=3,--蓝色回忆
        Halloween=4,--万圣夜
        SnowWish=5,--雪之祝福
        MoonVisit=6,--月至巡礼
        GrandCeremony=7--盛典之邀
    },
]]
local skinThemeBanners = {
    {
        themeType = EnumDefine.skinTheme.FourthYearSkin,
        res = "store_sculpt_banner_01sizhounian",
        isNew = true,
    },
    {
        themeType = EnumDefine.skinTheme.JiaoZhiDeJiXia,
        res = "store_sculpt_banner_02jiaozhi",
    },
    {
        themeType = EnumDefine.skinTheme.Halloween,
        res = "store_sculpt_banner_03yutu",
    },
    {
        themeType = EnumDefine.skinTheme.FanHuaChunRiJi,
        res = "store_sculpt_banner_04fanhua",
    },
    {
        themeType = EnumDefine.skinTheme.YingJiDefeng,
        res = "store_sculpt_banner_05yingji",
    },
    {
        themeType = EnumDefine.skinTheme.AThousandMeet,
        res = "store_sculpt_banner_06yiqian",
    },
    {
        themeType = EnumDefine.skinTheme.ZhiChangXieXou,
        res = "store_sculpt_banner_07zhichang",
    },
    {
        themeType = EnumDefine.skinTheme.MoonVisit,
        res = "store_sculpt_banner_08yongye",
    },
    {
        themeType = EnumDefine.skinTheme.NewYear,
        res = "store_sculpt_banner_09linxinsui",
    },
    {
        themeType = EnumDefine.skinTheme.SnowWish,
        res = "store_sculpt_banner_10saidao",
    },
}

local get_menu_config_by_idx = function(idx, idx2)
    if truely_menu_config[idx] and truely_menu_config[idx].children and idx2 then
        return truely_menu_config[idx].children[idx2]
    end
    return truely_menu_config[idx]
end

--这个方法会深入到children里面
local get_menu_idx_by_type = function(tab_type)
    for k, v in pairs(truely_menu_config or {}) do
        if v.children then
            for _, child in pairs(v.children or {}) do
                if child.tab_type == tab_type then
                    return k, _
                end
            end
        else
            if v.tab_type == tab_type then
                return k, nil
            end
        end
    end
end

--这个只会找最外层tab_type
local get_menu_root_idx_by_type = function(tab_type)
    for idx, v in pairs(menus_configs or {}) do
        if v.tab_type == tab_type then
            return idx
        end
    end
    return nil
end

local nav_classfly = {

    [1] = 0, --全部
    [2] = ItemType.AvatarFrame,
    [3] = ItemType.RiichiStick,
    [4] = ItemType.Tablecloth,
    [5] = ItemType.CardBack,
    [6] = ItemType.SpecialEffect,
    [7] = 1000, --BGM
    [8] = ItemType.SceneEffect,
    [9] = ItemType.TableEdge,
    [10] = ItemType.CardFace,
    [11] = 4000,
    [12] = 5000,--称号
}

local nav_classfly_draw = {
    [1] = 0,
    [2] = 2000, --雀士
    [3] = ItemType.AvatarFrame,
    [4] = 1000, --BGM
    [5] = ItemType.SpecialEffect,
    [6] = ItemType.Tablecloth,
    [7] = ItemType.RiichiStick,
    [8] = ItemType.CardFace,
    [9] = ItemType.TableEdge,
    [10] = 3000, --觉醒材料
    [11] = ItemType.TableHand,
    [12] = ItemType.MingpaiEff,
}

local nav_classfly_bgm = {
    [1] = 0,
    [2] = ItemType.HallBGM,
    [3] = ItemType.RankBGM,
    [4] = ItemType.LZBGM,
}

local get_classfly_types = function(idx)
    return nav_classfly[idx]
end

local get_classfly_draw_types = function(idx)
    return nav_classfly_draw[idx]
end

local get_classfly_bgm_types = function(idx)
    return nav_classfly_bgm[idx]
end

--货币栏
local all_cfg = { "tournamentScoreBg", "stampBg", "ticketBg", "outfitBg", "drawBg", "coinBg", "giftBg", "drawExBg", "galleryBg","studyBg" }

local get_currency_cfg = function(tab1, tab2)

    for k, v in pairs(menus_configs) do
        if v.tab_type == tab1 then
            if tab2 == nil then
                return v.currency or {}
            else
                for _, sub in pairs(v.children or {}) do
                    if sub.tab_type == tab2 then
                        return sub.currency or {}
                    end
                end
            end
        end
    end
    return {}
end

local tab_clolors = {
    Color.New(255 / 255, 255 / 255, 255 / 255, 1),
    Color.New(209 / 255, 225 / 255, 246 / 255, 1),
}

local priceColor = {
    Color.New(60 / 255, 129 / 255, 167 / 255, 1),
    Color.New(254 / 255, 184 / 255, 65 / 255, 1),
}

local get_time_step = function(nTime)

    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d, h, m, s
end

local get_time_step2 = function(nTime)
    local h, m, s
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return h, m, s
end

local OutLineColorEnum = {
    LimitSkin = Color.New(248 / 255, 66 / 255, 79 / 255, 1),
    GiftBag = Color.New(231 / 255, 109 / 255, 0, 1),
    NewPoolGift = Color.New(0, 125 / 255, 231 / 255, 1),
}

---物品名字去掉前缀
local get_goods_short_name = function(origin_name, split_char)
    if origin_name == nil then
        return
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3, #names do
            res = res .. split_char .. names[i]
        end
        return FormatUtil.Trim(res)
    end
    return names[1]
end

--角色打折
local role_exchange_origin = {
    --[10041] = { origin_price = 260 }
    --[10048] = { origin_price = 260 },
    --[10066] = { origin_price = 260 }
}

--礼包类型
local GIFT_PACKET_TYPE = {
    All = 1,
    RoleDraw = 2, --角色招募
    RoleFeed = 3, --角色养成
}

local GIFT_PACKET_LIST = {
    [GIFT_PACKET_TYPE.RoleDraw] = {
        ["com.riichicity.happywoods_31021"] = 1,
        ["com.riichicity.happywoods_31004"] = 1,
        ["com.riichicity.happywoods_31005"] = 1,
        ["com.riichicity.happywoods_31006"] = 1,
        ["com.riichicity.happywoods_31007"] = 1,
        ["com.riichicity.happywoods_31043"] = 1,
        ["com.riichicity.happywoods_31044"] = 1,
        ["com.riichicity.happywoods_31045"] = 1,
    },
    [GIFT_PACKET_TYPE.RoleFeed] = {
        ["com.riichicity.happywoods_31022"] = 1,
        ["com.riichicity.happywoods_31023"] = 1,
        ["com.riichicity.happywoods_31024"] = 1,
    }
}

function M:ctor()

end

function M:OnInit(viewGo)

    no_skin_cfg = {}
    for k, v in pairs(menus_configs or {}) do
        if v.tab_type ~= EnumDefine.storeFirst.modelingShop then
            table.insert(no_skin_cfg, v)
        end
    end

    truely_menu_config = TableUtil.CloneTable(menus_configs)

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.rechargeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.rechargeNode)
    self.shopBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.shopNode)

    local integralBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.integralNode)
    self.classFlyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.classFlyNode)

    self.currencyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.currencyNode)
    self.recommendBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.recommendNode)
    self.refreshBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.refreshNode)
    self.skinBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.skinNode)
    self.skinThemeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.skinThemeNode)
    self.bgSaleBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.bgSaleNode)
    self.giftBagBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.giftBagNode)
    self.galleryBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.galleryNode)

    self.menu_list_view = SimpleListView.new(uiElemsBinder.menuContent, uiElemsBinder.menuItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self)
    self.recharge_list_view = SimpleListView.new(self.rechargeBinder.content, self.rechargeBinder.rechangeItem, self.OnInitReChargeItem, self.OnUpdateReChargeItem, self)
    self.shop_list_view = SimpleListView.new(self.shopBinder.content, self.shopBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.skin_list_view = SimpleListView.new(self.skinBinder.content, self.skinBinder.skinItem, self.OnInitSkinItem, self.OnUpdateSkinItem, self)
    self.skin_theme_list_view = SimpleListView.new(self.skinThemeBinder.content, self.skinThemeBinder.skinItem, self.OnInitThemeSkinItem, self.OnUpdateThemeSkinItem, self)
    self.bg_list_view = SimpleListView.new(self.bgSaleBinder.content, self.bgSaleBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.tournament_tab = MultiToggleComp.new(integralBinder.tabs, 1, tab_clolors, self.OnTournamentTabChange, self)
    self.classfly_nav = DropDownListComp.new(self.classFlyBinder.navItem, 1, nil, self.OnClassFlySelect, self)
    self.gallery_list_view = SimpleListView.new(self.galleryBinder.content, self.galleryBinder.shopItem, self.OnInitGalleryItem, self.OnUpdateGalleryItem, self)

    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.shopWelfareView = nil
    self.specialRecommendView = nil
    self.giftBagView = nil

    self.curSelectSkinTheme = nil;
    self.select_root_idx = 1  --选中第一级菜单
    self.select_child_idx = 1 --选中第二级菜单
    self.select_nav_idx = 1   --选中筛选项
    self.select_skin_idx = 1  --选中的皮肤
    self.select_tab_idx = 1   --选中的积分商城 分页
    --
    self.skin_product_list = {}
    self.cur_skin_product_type = nil --当前的skin product list 类型
    self.product_list_data = nil
    --
    self.print_cor = nil
    self.welfare_lv = nil
    self.is_select = false

    self.count_down_timer = nil
    --剩余刷新时间
    self.refresh_left_time = 0

    self.jump_skin_id = nil
    self.storeActivity = nil
    self.welfare_show_idx = 1
    self.replay_timer = nil
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.shopWelfareView = self:CreateChildView(nil, UISubViewDef.ShopWelfare, tmpUIElemsBinder.welfareRoot)
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.currencyNode)
    self.specialRecommendView = self:CreateChildView(nil, UISubViewDef.SpecialRecommend, tmpUIElemsBinder.recommendNode)
    self.giftBagView = self:CreateChildView(nil, UISubViewDef.GiftBag, tmpUIElemsBinder.giftBagNode)
    self.topcurrencyView.position = EnumDefine.TopCurrencyPos.Shop
end

function M:OnShow(tab_type, sub_type, welfare_lv, skin_id, filterType, isGuide)
    self.timerTable = TimerTable.new()
    self.delayTable = TimerTable.new()
    self.soundTable = TimerTable.new()
    self.jump_skin_id = skin_id

    self.isGuide = isGuide
    if isGuide then
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(2001)
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ShopGuide)
    end

    self.default_nav_idx = filterType;
    if self.default_nav_idx == nil then
        self.default_nav_idx = 1;
    end
    local init_tab = tab_type or EnumDefine.storeFirst.recommend
    --有google play 但是是 官方包
    self.topcurrencyView:Show()


    -- self:RollText()
    if not self.payModel:IsIAPInit() and CommonHelper.IsOtherPay() == false then
        self.payModel:InitIAP()
    end

    local has_state = self.shopModel:GetIsExitSkinTab()
    if has_state ~= nil then
        truely_menu_config = has_state and TableUtil.CloneTable(menus_configs) or TableUtil.CloneTable(no_skin_cfg)
        if has_state then
            --有造型
            local skin_classfly = self.shopModel:GetSkinClassFly()
            truely_menu_config = self:GetCalcMenuConfig(skin_classfly)
        end
        self.menu_list_view:UpdateListData(truely_menu_config)
    end

    self.welfare_lv = welfare_lv

    --这个是sub tab目前只有积分商城有
    if sub_type then
        if sub_type == EnumDefine.storeSecond.giftBag then
            self.select_tab_idx = 2
        elseif sub_type == EnumDefine.storeSecond.equip then
            self.select_tab_idx = 1
        end
        self.tournament_tab:SetSelect(self.select_tab_idx)
    end

    self.isShow95Discount = CommonHelper.Is95Discount();
    self:SetSelectMenu(init_tab)
    self:UpdateNavSelect()
    self.payModel:getExchangeRate()
    self:RefreshBankingIconState()
    --播放入场音效
    SoundManager.PlayWithPath("shop", "se_enter_shop", SoundType.GameAct)
    local bg_name = "bgm_shop"
    if not SoundManager.IsPlayBgMusic(bg_name) then
        self.timerTable:Append(function()
            SoundManager.PlayBgMusic(bg_name)
        end, 1, 1)
    end
    --播放角色语音
    if init_tab == EnumDefine.storeFirst.recommend then
        --self.soundTable:Append(function()
        --    local randomIdx = math.random(1,#role_sound)
        --    SoundManager.PlayWithRole(10002,1000201,0, role_sound[randomIdx], SoundType.Voice)   
        --end,1,1)
    elseif init_tab == EnumDefine.storeFirst.fangCouponExchange then
        --GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewExchange)
    end
    CommonHelper.GameFlowLog("shop2_visit")

    --福利商店信息
    self.shopModel:getWelfareInfo(nil)
    self:OnRefreshWelfareInfo()
end

function M:OnRefresh(tab, sub_type, welfare_lv, skin_id, filterType, isGuide)
    if tab ~= nil then
        self.jump_skin_id = skin_id
        self.welfare_lv = welfare_lv
        --这个是sub tab目前只有积分商城有
        if sub_type then
            if sub_type == EnumDefine.storeSecond.giftBag then
                self.select_tab_idx = 2
            elseif sub_type == EnumDefine.storeSecond.equip then
                self.select_tab_idx = 1
            end
            self.tournament_tab:SetSelect(self.select_tab_idx)
        end
        self:SetSelectMenu(tab)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn1, self.OnClickRule1) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn2, self.OnClickRule2) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.bankingIconObj, self.OnClickBankingIcon)
    UITools.AddSelfButtonClick(self, uiElemsBinder.guideBankingBtn, self.OnClickBankingIcon)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tianShenShop, self.OnClickWelfareInfo)

    --货币栏
    local refreshBinder = self.refreshBinder
    UITools.AddSelfButtonClick(self, refreshBinder.refreshBtn, self.OnClickRefresh)

    local skinBinder = self.skinBinder
    UITools.AddSelfClickHandle(self, skinBinder.buySkinBtn, self.OnClickBuySkin)
    UITools.AddSelfClickHandle(self, skinBinder.onlyBuySkinBtn, self.OnClickBuySkin)
    UITools.AddSelfClickHandle(self, skinBinder.buySkinGiftBtn, self.OnClickBuySkinGiftBtn)
    UITools.AddSelfClickHandle(self, skinBinder.roleInfoBtn, self.OnClickRoleInfo)
    UITools.AddSelfClickHandle(self, skinBinder.previewSkillBtn, self.OnClickPreviewSkill)
    UITools.AddSelfClickHandle(self, skinBinder.jumpToBuyBtn, self.OnClickJumpToBuy)
    UITools.AddSelfClickHandle(self, skinBinder.onlyBuySkinUpgradeBtn, self.OnClickOnlyBuySkinUpgradeBtn)

    -----------------------------------------NET_EVENT
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.refreshSundry, self.OnRefreshSundry)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.cmd_welfare_rank_up, self.RefreshBankingIconState)
    Event.AddSelfListener(self, NetEvt.storeRed, self.RefreshBankingIconState)
    Event.AddSelfListener(self, NetEvt.getWelfareInfo, self.OnRefreshWelfareInfo)
    Event.AddSelfListener(self, InternalEvt.ON_IAP_INIT_RESULT, self.OnIAPInitResult)


    --支付成功
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.getExchangeRate, self.OnGetExchangeRate)

    Event.AddSelfListener(self, NetEvt.setShopMenu, self.OnEventSelectMenu)

    uiElemsBinder.koreanRuleText.fnOnHrefClick = function(funName,paramStr)
        CommonHelper.ShowStoveRuleAlert();
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    --重新播回正常bgm
    local drawView = UIHelper.FindView(UIViewDef.Draw)
    if drawView and drawView.IsShow then
        GameHelper.PlayPoolDefaultBGM()
    else
        GameHelper.PlayDefaultBGM()
    end
    self.shopModel:SetIsExitSkinTab(nil)--清除标记
    self.shopModel:storeRed()
end

--界面销毁
function M:OnDestroy()
    if self.print_cor then
        coroutine.stop(self.print_cor)
        self.print_cor = nil
    end
    DOTween.Kill("roll_banking_text")
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.delayTable then
        self.delayTable:Clear()
        self.delayTable = nil
    end

    if self.soundTable then
        self.soundTable:Clear()
        self.soundTable = nil
    end

    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end

    self:StopReplayTimer()
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("shop2_back")
    self:Close()
end
-----------------------------------------------MENU_START--------------------------------
function M:RefreshRollText(...)
    if CommonHelper.Is95Discount() then
        self.uiElemsBinder.trumpetTxt.text = i18NStr.SHOP_AD_ROLL_2
    else
        self.uiElemsBinder.trumpetTxt.text = i18NStr.SHOP_AD_ROLL_1
    end
end

function M:RollText()
    -- -跑马灯
    self:RefreshRollText();
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.trumpetRtf)
    local text_len = self.uiElemsBinder.trumpetRtf.rect.width
    local ac1 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(-text_len - (292 / 2), 10)
    ac1:SetEase(csharp.Ease.Linear)
    local ac2 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(292, 0)
    local seq = DOTween.Sequence()
    seq:SetId("roll_banking_text")
    seq:SetAutoKill(true)
    seq:Append(ac1)
    seq:Append(ac2)
    seq:SetLoops(-1)
end

function M:OnRefreshWelfareInfo()
    self:PlayWelfareInfo()
end

function M:PlayWelfareInfo()
    local uiElemsBinder = self.uiElemsBinder
    local welfare_data = self.shopModel:GetCurWelfareData()
    if welfare_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local welfare_data = self.shopModel:GetCurWelfareData()
    if welfare_data == nil then
        return
    end
    local point = welfare_data.rechargePoints
    CommonHelper.LoadTitle(uiElemsBinder.shopTitle, welfare_data.titleID, self.uiResLoaderCmptCache)
    uiElemsBinder.progress.fillAmount = welfare_data.rechargePoints / welfare_data.upgradeNextPoints
    if point < 6 then
        local msg = i18NStr.bonus_6above or "距离升级还差%s"
        uiElemsBinder.shopLv.text = string.format(msg,welfare_data.upgradeNextPoints - welfare_data.rechargePoints)
    elseif point >= 20000 then
        uiElemsBinder.shopLv.text = i18NStr.bonus_max
    else
        local msg = i18NStr.bonus_6above or "距离升级还差%s"
        uiElemsBinder.shopLv.text = string.format(msg,welfare_data.upgradeNextPoints - welfare_data.rechargePoints)
    end
end

function M:StopReplayTimer()
    if self.replay_timer then
        self.replay_timer:Stop()
        self.replay_timer = nil
    end
end

function M:SetSelectMenu(tab_type)
    self.is_select = true
    local tab_idx1, tab_idx2 = get_menu_idx_by_type(tab_type)
    if tab_idx1 == nil then
        tab_idx1 = 1
        tab_idx2 = nil
        tab_type = EnumDefine.storeFirst.recommend
    end
    self.select_root_idx = tab_idx1
    self.select_child_idx = tab_idx2
    local menu_config = get_menu_config_by_idx(tab_idx1, tab_idx2)
    if menu_config and menu_config.root_type then
        self:SelectMenu(menu_config.root_type, tab_type)
    else
        self:SelectMenu(tab_type)
    end
    self.menu_list_view:ReloadDatas()
end

function M:GetJumpWelfareLevel()
    return self.welfare_lv
end

function M:OnClickRule1()
    if AppInfo.Channel == ChannelName.dmm then
        csharp.Application.OpenURL("https://dmg.mahjong-jp.com/legal2")
    else
        csharp.Application.OpenURL("https://mahjong-jp.com/legal2")
    end
end


function M:OnClickRule2()
    if AppInfo.Channel == ChannelName.dmm then
        csharp.Application.OpenURL("https://dmg.mahjong-jp.com/legal1")
    else
        csharp.Application.OpenURL("https://mahjong-jp.com/legal1")
    end
end


function M:OnClickBankingIcon()
    self.uiElemsBinder.bubbleObj:SetActive(false)
    UIHelper.ShowView(UIViewDef.MoneyBanking)
end

function M:OnClickWelfareInfo()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.welfare)
end

function M:OnClickRefresh()

    if self.product_list_data == nil then
        return
    end
    local refreshItemID = self.product_list_data.refreshItemID
    if refreshItemID ~= nil and refreshItemID ~= 0 then

        local item_num = self.bagpackModel:GetItemNum(refreshItemID)
        if self.product_list_data.refreshItemNum > item_num then
            local item_cfg_item = Configuration.item_config[refreshItemID]
            CommonHelper.ShowTips(string.format(i18NStr.SHOP_BUY_ITEM_LACK, item_cfg_item.name))
            return
        end
    end
    CommonHelper.GameFlowLog("shop2_goods_exchange_coin_refresh_click", refreshItemID)
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.SHOP_REFRESH_TIPS, function()
        CommonHelper.GameFlowLog("shop2_goods_exchange_coin_refresh_doublecheck_yes", refreshItemID)
        self.shopModel:refreshSundry()
    end)
end

function M:OnClickBuySkin()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil then
        return
    end

    if data.isExchangeLimit then
        return
    end
    local currencyID = data.currencyID
    local currencyNum = data.currencyNum
    if currencyID == EnumDefine.VirtualItemID.Coin or currencyID == EnumDefine.VirtualItemID.Ticket or currencyID == EnumDefine.VirtualItemID.OutfitTokens then
        CommonHelper.GameFlowLog("shop2_goods_outfit_item_btn_pack_click", data.itemID)
        UIHelper.ShowView(UIViewDef.ActivityBuySkin, data)
    end
end

function M:OnClickOnlyBuySkinUpgradeBtn()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil then
        return
    end

    self:SetSelectMenu(EnumDefine.storeFirst.sundryExchange)
end

function M:OnClickBuySkinGiftBtn()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil then
        return
    end
    if data.discountBag and data.discountBag[1] and data.discountBag[1].bagType then
        if data.isExchangeLimit then
            CommonHelper.GameFlowLog("shop2_goods_outfit_item_btn_pack_have_outfit_click", data.itemID)
        else
            CommonHelper.GameFlowLog("shop2_goods_outfit_item_btn_outfit_only_click", data.itemID)
        end

        if data.discountBag[1].bagType == EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate or data.discountBag[1].bagType == EnumDefine.SpecialPackType.SpeedFastIntegrate then
            UIHelper.ShowView(UIViewDef.SpecialPack, true, data.discountBag[1].bagType, data.itemID)
        elseif data.discountBag[1].bagType == EnumDefine.SpecialPackType.NewPoolGift then
            UIHelper.ShowView(UIViewDef.SpecialPack, true, data.discountBag[1].bagType, data.itemID)
        else
            UIHelper.ShowView(UIViewDef.SpecialPack, true, data.discountBag[1].bagType)
        end
    else

    end
end

--时尚精选--跳转到礼包
function M:OnClickJumpToBuy()
    self:OnClickBuySkinGiftBtn()
end

function M:OnClickRoleInfo()

    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil then
        return
    end
    local skin_id = data.itemID
    local role_id = tonumber(string.sub(tostring(skin_id), 1, 5))
    if UIHelper.IsViewShow(UIViewDef.RoleDes) then
        UIHelper.HideView(UIViewDef.RoleDes)
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil, skin_id, role_id, nil, nil, 0)
    CommonHelper.GameFlowLog("shop2_goods_outfit_detail", skin_id)
end

function M:OnClickPreviewSkill()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil then
        return
    end
    local skin_id = data.itemID
    local role_id = tonumber(string.sub(tostring(skin_id), 1, 5))
    local model = 0
    CommonHelper.ShowSkillPreview(role_id, skin_id, model)
    CommonHelper.GameFlowLog("shop2_goods_outfit_animation", skin_id)
end

function M:OnInitMenuItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.header)
    UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickMenuHeaderItem, item_info)
    for k, go in pairs(elemsBinder.body_list or {}) do
        UITools.RemoveSelfClickHandle(self, go)
        UITools.AddSelfClickHandle(self, go, self.OnClickMenuBodyItem, item_info, k)
    end
end

function M:OnUpdateMenuItem(item_info, data)

    local cur_idx = item_info.data_idx
    local elemsBinder = item_info.elemsBinder
    local color_format = "<color=#ffffff>%s</color>"
    local select = false
    if cur_idx == self.select_root_idx then
        elemsBinder.select:SetActive(true)
        color_format = "<color=#274c75>%s</color>"
        elemsBinder.arrow.color = Color.New(14 / 255, 84 / 255, 134 / 255, 1)
        select = true
        CommonHelper.SetLocalNewTagState(data.local_key, data.local_val)
    else
        elemsBinder.arrow.color = Color.New(1, 1, 1, 1)
        elemsBinder.select:SetActive(false)
        elemsBinder.body:SetActive(false)
    end

    --是否进行了偏移
    if self.is_cut_out then
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
    else
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
    end
    elemsBinder.select_img:SetNativeSize()

    elemsBinder.arrow.gameObject:SetActive(data.children ~= nil)

    local has_red_point = self:GetHasRedPoint(data)
    if data.tab_type == EnumDefine.storeFirst.giftBag then
        elemsBinder.newTag:SetActive(false)
        self:RegisterRed(RedEnumDefine.RedName.HallShopGiftTab,elemsBinder.redPoint)

        --[[if self:HasXmasPacketRedpoint() then
            elemsBinder.redPoint:SetActive(false)
            elemsBinder.newTag:SetActive(true)
        else
            local is_not_rec_daily_gift = self.shopModel:GetIsDailyNot()
            elemsBinder.redPoint:SetActive(is_not_rec_daily_gift)
            elemsBinder.newTag:SetActive(has_red_point and not is_not_rec_daily_gift)
        end]]
    elseif data.tab_type == EnumDefine.storeFirst.welfare then
        if self:HasWelfareRedpoint() then
            elemsBinder.redPoint:SetActive(true)
        else
            elemsBinder.redPoint:SetActive(false)
        end
        elemsBinder.newTag:SetActive(has_red_point)
    elseif data.tab_type == EnumDefine.storeFirst.BGAndBgm then
        elemsBinder.newTag:SetActive(false)
        self:RegisterRed(RedEnumDefine.RedName.HallShopEffectSold,elemsBinder.redPoint)
    elseif data.tab_type == EnumDefine.storeFirst.exchangeShop then
        elemsBinder.newTag:SetActive(false)
        self:RegisterRed(RedEnumDefine.RedName.HallShopExchange,elemsBinder.redPoint)
    else
        elemsBinder.redPoint:SetActive(false)
        elemsBinder.newTag:SetActive(has_red_point)
    end

    if data.discountTag == true and CommonHelper.Is95Discount() then
        elemsBinder.discount:SetActive(true);
        elemsBinder.discountText.text = i18NStr.SHOP_DISCOUNT;
    else
        elemsBinder.discount:SetActive(false);
    end

    elemsBinder.name_txt.text = string.format(color_format, i18NStr[data.name])

    --子选项
    if data.children then
        for idx, _ in pairs(elemsBinder.body_list or {}) do
            if idx <= #data.children then
                elemsBinder.body_list[idx]:SetActive(true)
            else
                elemsBinder.body_list[idx]:SetActive(false)
            end
        end
    end

    for k, child_data in pairs(data.children or {}) do
        local item = elemsBinder.body_list[k]
        item:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(item)
        if child_data.tab_type == EnumDefine.storeFirst.clickEff then
            ele.newTag:SetActive(false)
            ele.redPoint:SetActive(true)
            self:RegisterRed(RedEnumDefine.RedName.HallShopCheckClickEff,ele.redPoint)
        elseif child_data.tab_type == EnumDefine.storeFirst.mingPaiEff then
            ele.newTag:SetActive(false)
            ele.redPoint:SetActive(true)
            self:RegisterRed(RedEnumDefine.RedName.HallShopCheckMingPaiEff,ele.redPoint)
        elseif child_data.tab_type == EnumDefine.storeFirst.galleryBackGround then
            ele.newTag:SetActive(false)
            ele.redPoint:SetActive(true)
            self:RegisterRed(RedEnumDefine.RedName.HallShopGalleryTab,ele.redPoint)
        else
            local red_point = self:GetHasRedPoint(child_data)
            ele.newTag:SetActive(red_point)
            ele.redPoint:SetActive(false)
        end

        color_format = "<color=#eaf8fd>%s</color>"
        if self.select_child_idx == k then
            ele.select:SetActive(true)
            ele.newTag:SetActive(false)
            CommonHelper.SetLocalNewTagState(child_data.local_key, child_data.local_val)
            --暂时屏蔽画廊的红点，这个和目前红点系统干扰了
            if child_data.tab_type ~= EnumDefine.storeFirst.galleryBackGround and child_data.tab_type ~= EnumDefine.storeFirst.fangCouponExchange then
                has_red_point = self:GetHasRedPoint(data)
                elemsBinder.newTag:SetActive(has_red_point)
            end
        else
            ele.nameAin.enabled = false
            ele.select:SetActive(false)
        end
        ele.name_txt.text = string.format(color_format, i18NStr[child_data.name])
    end

    if self.is_select and select and data.children ~= nil then
        self.is_select = false
        elemsBinder.body:SetActive(true)
        self.delayTable:Append(function()
            self.uiElemsBinder.menuList.verticalNormalizedPosition = data.when_open_vertial
            elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
        end, 0.1, 0)
    end

    local body_open = elemsBinder.body.activeSelf
    if body_open then
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
    else
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0, 0, -90)
    end
end

function M:OnClickMenuHeaderItem(go, item_info)
    local idx = item_info.data_idx
    local data = item_info.data
    --打点
    local elemsBinder = item_info.elemsBinder
    if data.children ~= nil then
        self.select_root_idx = idx
        elemsBinder.nameAin.enabled = true
        elemsBinder.name_txt.gameObject:SetActive(false)
        elemsBinder.name_txt.gameObject:SetActive(true)

        if not elemsBinder.body.activeSelf then
            --展开
            self.select_child_idx = 1
            elemsBinder.body:SetActive(true)
            local child_type = data.children[self.select_child_idx].tab_type
            self.shopModel:ClearRedByType(child_type)
            self:SelectMenu(data.tab_type, child_type)
            self:LogEvent(data.tab_type, child_type)
            local root_menu_cfg = truely_menu_config[self.select_root_idx]
            self.delayTable:Append(function()
                self.uiElemsBinder.menuList.verticalNormalizedPosition = root_menu_cfg.when_open_vertial
            end, 0.1, 1)
        else
            --收起
            elemsBinder.body:SetActive(false)
            self.uiElemsBinder.menuList.verticalNormalizedPosition = 1
        end
    else
        if idx ~= self.select_root_idx then
            self.select_root_idx = idx
            elemsBinder.nameAin.enabled = true
            elemsBinder.name_txt.gameObject:SetActive(false)
            elemsBinder.name_txt.gameObject:SetActive(true)
            self.select_child_idx = nil
            self.shopModel:ClearRedByType(data.tab_type)
            self:SelectMenu(data.tab_type, nil)
            if data.tab_type == EnumDefine.storeFirst.giftBag then
                self:ReadXmasPacket();
            end
            self:LogEvent(data.tab_type, nil)
        end
    end
    self.menu_list_view:ReloadDatas()
end

function M:OnClickMenuBodyItem(go, item_info, idx)
    if idx ~= self.select_child_idx then
        self.select_root_idx = item_info.data_idx
        self.select_child_idx = idx

        local elemsBinder = item_info.elemsBinder
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.body_list[idx])
        ele.nameAin.enabled = true
        ele.name_txt.gameObject:SetActive(false)
        ele.name_txt.gameObject:SetActive(true)
        local data = item_info.data
        local child_type = data.children[idx].tab_type
        self.shopModel:ClearRedByType(child_type)
        self.menu_list_view:ReloadDatas()
        self:SelectMenu(data.tab_type, child_type)
        self:LogEvent(data.tab_type, child_type, true)
    end
end

--事件跳转tab
function M:OnEventSelectMenu(tab1, tab2)
    local tab1Index = nil
    local tab2Index = nil
    for i, v in ipairs(self.menu_list_view.list_data) do
        if v.tab_type == tab1 then
            if v.children then
                for i1, v1 in ipairs(v.children) do
                    if v1.tab_type == tab2 then
                        tab1Index = i
                        tab2Index = i1
                        break
                    end
                end
            else
                tab1Index = i
                break
            end
        end
    end
    if tab2Index ~= nil then
        local itemInfo = self.menu_list_view:GetItemInfoByIdx(tab1Index)
        self:OnClickMenuBodyItem(nil, itemInfo, tab2Index)
    else
        if tab1Index ~= nil then
            local itemInfo = self.menu_list_view:GetItemInfoByIdx(tab1Index)
            self:OnClickMenuHeaderItem(nil, itemInfo)
        end
    end
end

-----------------------------------------------MENU_END--------------------------------

-----------------------------------------------RECHARGE_START--------------------------------
function M:OnInitReChargeItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickRechargeItem, item_info)
end

function M:OnUpdateReChargeItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local item_cfg_item = Configuration.item_config[data.itemID]
    elemsBinder.name.text = string.format("%s %s", data.num, item_cfg_item.name)
    elemsBinder.doubleTxt.text = i18NStr.SHOP_DOUBLE_RE
    elemsBinder.doubleTag:SetActive(data.labelType == 1)
    elemsBinder.addition.text = string.format("+%s", data.num)
    local icon_name = UIHelper.GetTickIcon(data.num)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, icon_name)
    elemsBinder.addNode:SetActive(false)
    elemsBinder.discountTag:SetActive(false)
    elemsBinder.orinPrice:SetActive(false)

    --通过IAP 读取价格
    local product = self.payModel:GetProductWithID(data.productSKU)
    if product ~= nil and CommonHelper.IsOtherPay() == false then
        elemsBinder.price.text = string.format("%s  %s", product.metadata.isoCurrencyCode, LuaUtil.NumToStr(product.metadata.localizedPrice))
    else
        local currency, price, orinPrice = self.payModel:GetCurCurrency(data.productSKU)
        if currency == EnumDefine.PayCurrency.USD then
            elemsBinder.price.text = string.format("%s  %.2f", currency, price)
        else
            elemsBinder.price.text = string.format("%s  %s", currency, math.floor(price))
        end
        elemsBinder.price.color = priceColor[1];
        if CommonHelper.Is95Discount() then
            if orinPrice ~= 0 then
                elemsBinder.discountTag:SetActive(true)
                elemsBinder.orinPrice:SetActive(true)
                if currency == EnumDefine.PayCurrency.USD then
                    elemsBinder.orinPriceDesc.text = string.format("%s  %.2f", currency, orinPrice)
                else
                    elemsBinder.orinPriceDesc.text = string.format("%s  %s", currency, math.floor(orinPrice))
                end
                elemsBinder.price.color = priceColor[2];
            end
        end
    end

    --折扣
    if data.discount ~= nil and data.discount > 0 then
        elemsBinder.addNode:SetActive(true)
    else
        elemsBinder.addNode:SetActive(false)
    end

end

function M:OnClickRechargeItem(go, item_info)
    local currencyID = item_info.data.currencyID
    self:LogEventClickItem(EnumDefine.storeFirst.fangCouponRecharge, item_info)
    if (currencyID == 0 or currencyID == nil) then
        --直接拉起支付
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
        if CommonHelper.IsOtherPay() then
            if AppInfo.Channel == ChannelName.steam then
                self.payModel:createPaymentOrderByItemData(item_info.data, SteamManager.Instance:GetSteamUserId(), item_info.data.productSKU)
            else
                UIHelper.ShowView(UIViewDef.PcPay, item_info.data)
            end
            return
        else
            self.payModel:IAPPay(item_info.data.productSKU, nil, item_info.data)
        end
    end
end
-----------------------------------------------RECHARGE_END--------------------------------

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPreview, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.playBtn, self.OnClickPlay, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.iconPreview, self.OnClickPreview, item_info)
end

function M:OnInitGalleryItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPreview, item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.role:SetActive(false)
    elemsBinder.done:SetActive(false)
    elemsBinder.recBtn:SetActive(false)
    elemsBinder.buyBtn.gameObject:SetActive(true)
    elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Normal)
    elemsBinder.discountNode:SetActive(false)
    elemsBinder.addNode:SetActive(false)
    elemsBinder.fromTag.gameObject:SetActive(false)
    if elemsBinder.live2DTag then
        elemsBinder.live2DTag.gameObject:SetActive(false)
    end
    elemsBinder.timeNode:SetActive(false)
    elemsBinder.redPoint:SetActive(false)
    elemsBinder.avatar:SetActive(false)
    elemsBinder.quality.gameObject:SetActive(false)
    if elemsBinder.discountTag ~= nil then
        elemsBinder.discountTag:SetActive(false)
        elemsBinder.orinPrice:SetActive(false)
    end
    elemsBinder.icon.gameObject:SetActive(true)
    elemsBinder.lessTxt.gameObject:SetActive(false)
    elemsBinder.iconBg:SetActive(false)
    elemsBinder.previewBtn:SetActive(false)
    elemsBinder.playBtn:SetActive(false)
    elemsBinder.locked:SetActive(false)
    elemsBinder.iconPreview:SetActive(false)
    elemsBinder.cutNode:SetActive(false)
    elemsBinder.shopNameImg.gameObject:SetActive(false)

    if data.secondLabel == EnumDefine.storeSecond.role then
        --角色
        elemsBinder.role:SetActive(true)
        elemsBinder.icon.gameObject:SetActive(false)
        elemsBinder.roleIcon.sprite = UIHelper.LoadHeadSimple(data.itemID, 0, 0, self.uiResLoaderCmptCache)
        elemsBinder.name.text = i18NStr["role_name_" .. data.itemID]
        elemsBinder.price.text = data.currencyNum
        elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
        elemsBinder.priceIcon.gameObject:SetActive(true)

        if data.isExchangeLimit then
            elemsBinder.outTag.gameObject:SetActive(false)
            elemsBinder.ownBtn:SetActive(true)
            elemsBinder.buyBtn.gameObject:SetActive(false)
            elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
        else
            elemsBinder.ownBtn:SetActive(false)
            elemsBinder.outTag.gameObject:SetActive(false)
        end

        --限时
        if data.leftTime ~= nil and data.leftTime > 0 then
            elemsBinder.timeNode:SetActive(true)
            elemsBinder.timeTxt.text = i18NStr.SHOP_GIFTPACK_TIMELIMIT
            local d, h, m = get_time_step(data.leftTime)
            local time_str
            if d > 0 then
                --显示天数
                time_str = string.format(i18NStr.SHOP_LESS_TIME_1, d, h, m)
            else
                --显示小时
                time_str = string.format(i18NStr.SHOP_LESS_TIME_2, h, m)
            end
            elemsBinder.timeTxt.text = time_str
        else
            elemsBinder.timeNode:SetActive(false)
        end
        --折扣
        if data.discount ~= nil and data.discount > 0 then
            elemsBinder.discountNode:SetActive(true)
            elemsBinder.discount_num.text = data.discount
        else
            elemsBinder.discountNode:SetActive(false)
        end

        --标签 活动
        if productLabel_tag_cfg[data.labelType] then
            local pfg = productLabel_tag_cfg[data.labelType]
            elemsBinder.fromTag.gameObject:SetActive(true)
            elemsBinder.fromTag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", pfg.spr)
            elemsBinder.fromTxt.text = i18NStr[pfg.key]
        end

        --配置的兑换的折扣
        if role_exchange_origin[data.itemID] then
            elemsBinder.cutNode:SetActive(true)
            elemsBinder.cutIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
            elemsBinder.cutPrice.text = role_exchange_origin[data.itemID].origin_price
        end
    else

        if data.secondLabel == EnumDefine.storeSecond.title then
            --称号
            local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "·"
            local short_name = get_goods_short_name( i18NStr["title_name_"..data.itemID] or "", split_char)
            short_name = get_goods_short_name(short_name or "", "・") 
            elemsBinder.name.text = short_name
            elemsBinder.price.text = data.currencyNum
            elemsBinder.fromTag.gameObject:SetActive(false)
            elemsBinder.avatar:SetActive(true)
            elemsBinder.icon.gameObject:SetActive(false)
            --elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.55, 0.55, 0.55)
            CommonHelper.LoadTitle(elemsBinder.avatar.transform,data.itemID,self.uiResLoaderCmptCache)
            elemsBinder.locked:SetActive(false)
            elemsBinder.priceIcon.gameObject:SetActive(true)
            elemsBinder.timeNode:SetActive(false)
            elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
            elemsBinder.playBtn:SetActive(false)
            elemsBinder.previewBtn:SetActive(true)
            elemsBinder.iconPreview:SetActive(true)
            if data.isExchangeLimit then
                elemsBinder.outTag.gameObject:SetActive(false)
                elemsBinder.ownBtn:SetActive(true)
                elemsBinder.buyBtn.gameObject:SetActive(false)
            else
                elemsBinder.ownBtn:SetActive(false)
                elemsBinder.outTag.gameObject:SetActive(false)
            end

        else                
            --道具
            local item_cfg_item = Configuration.item_config[data.itemID]
            local item_type = item_cfg_item.type
            --一些多语言
            elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
            elemsBinder.recTxt.text = i18NStr.SHOP_REC_FREE
            elemsBinder.doneTxt.text = i18NStr.SHOP_REC_FREE
        --[[ if elemsBinder.live2DTag and item_cfg_item and item_cfg_item.live2D_type and item_cfg_item.live2D_type == 1 then
                elemsBinder.live2DTag.gameObject:SetActive(true)
                elemsBinder.live2DTxt.text = i18NStr.DRAW_LIMIT_TIP_6
            end]]
            if data.itemID == EnumDefine.VirtualItemID.OutfitTokens then
                --服饰券
                elemsBinder.avatar:SetActive(false)
                elemsBinder.name.text = string.format("%s %s", data.num, item_cfg_item.name)
                local icon_name = UIHelper.GetOutfitIcon(data.num)
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, icon_name)

                if data.currencyID == EnumDefine.VirtualItemID.Ticket then
                    elemsBinder.priceIcon.gameObject:SetActive(true)
                    elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
                    elemsBinder.price.text = data.currencyNum
                else
                    --通过IAP 读取价格
                    elemsBinder.priceIcon.gameObject:SetActive(false)
                    local product = self.payModel:GetProductWithID(data.productSKU)
                    if product ~= nil and CommonHelper.IsOtherPay() == false then
                        elemsBinder.price.text = string.format("%s  %s", product.metadata.isoCurrencyCode, LuaUtil.NumToStr(product.metadata.localizedPrice))
                    else
                        local currency, price, orinPrice = self.payModel:GetCurCurrency(data.productSKU)
                        if currency == EnumDefine.PayCurrency.USD then
                            elemsBinder.price.text = string.format("%s  %.2f", currency, price)
                        else
                            elemsBinder.price.text = string.format("%s  %s", currency, math.floor(price))
                        end
                        if CommonHelper.Is95Discount() then
                            if orinPrice ~= 0 then
                                elemsBinder.discountTag:SetActive(true)
                                elemsBinder.orinPrice:SetActive(true)
                                if currency == EnumDefine.PayCurrency.USD then
                                    elemsBinder.orinPriceDesc.text = string.format("%s  %.2f", currency, orinPrice)
                                else
                                    elemsBinder.orinPriceDesc.text = string.format("%s  %s", currency, math.floor(orinPrice))
                                end
                            end
                        end
                    end
                end

            elseif data.itemID == EnumDefine.VirtualItemID.Coin then
                elemsBinder.fromTag.gameObject:SetActive(false)
                elemsBinder.avatar:SetActive(false)
                elemsBinder.icon.gameObject:SetActive(true)
                elemsBinder.name.text = string.format("%s %s", data.num, item_cfg_item.name)
                elemsBinder.price.text = data.currencyNum
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, UIHelper.GetCoinIcon(data.num))
                elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
                elemsBinder.priceIcon.gameObject:SetActive(true)
            else

                local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
                local short_name = item_cfg_item.name
                if CommonHelper.IsEquip(item_type) or CommonHelper.IsAnyGiftBag(item_type) then
                    short_name = get_goods_short_name(item_cfg_item.name, split_char)
                    if LocalizationUtil.GetLanguage() ~= LanguageType.English then
                        --那些多语言配得乱七八糟，要这种需求为什么要配前缀呢！！！！！ 
                        short_name = get_goods_short_name(short_name, " · ")
                    end
                end

                elemsBinder.name.text = short_name
                elemsBinder.price.text = data.currencyNum
                elemsBinder.fromTag.gameObject:SetActive(false)

                if item_type == EnumDefine.ItemType.GiftBag or item_type == EnumDefine.ItemType.OptionalGift then
                    if data.productPrice ~= nil and data.productPrice ~= 0 then
                        --RMB购买价格
                        --通过iap获取
                        elemsBinder.priceIcon.gameObject:SetActive(false)
                        local product = self.payModel:GetProductWithID(data.productSKU)
                        if product ~= nil and CommonHelper.IsOtherPay() == false then
                            elemsBinder.price.text = string.format("%s  %s", product.metadata.isoCurrencyCode, LuaUtil.NumToStr(product.metadata.localizedPrice))
                        else
                            local currency, price, orinPrice = self.payModel:GetCurCurrency(data.productSKU)

                            if currency == EnumDefine.PayCurrency.USD then
                                elemsBinder.price.text = string.format("%s  %.2f", currency, price)
                            else
                                elemsBinder.price.text = string.format("%s  %s", currency, math.floor(price))
                            end
                            if CommonHelper.Is95Discount() then
                                if orinPrice ~= 0 then
                                    elemsBinder.discountTag:SetActive(true)
                                    elemsBinder.orinPrice:SetActive(true)
                                    if currency == EnumDefine.PayCurrency.USD then
                                        elemsBinder.orinPriceDesc.text = string.format("%s  %.2f", currency, orinPrice)
                                    else
                                        elemsBinder.orinPriceDesc.text = string.format("%s  %s", currency, math.floor(orinPrice))
                                    end
                                end
                            end
                        end
                    else
                        if data.itemID == EnumDefine.ItemID.DailyGift then
                            elemsBinder.priceIcon.gameObject:SetActive(false)
                            local can_rec = self.shopModel:GetIsDailyNot() and (not data.isExchangeLimit)
                            elemsBinder.redPoint:SetActive(can_rec)
                            if can_rec then
                                elemsBinder.recBtn:SetActive(true)
                            else
                                elemsBinder.done:SetActive(true)
                            end
                            elemsBinder.buyBtn.gameObject:SetActive(false)
                        else
                            elemsBinder.priceIcon.gameObject:SetActive(true)
                            elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
                        end
                    end
                else
                    elemsBinder.priceIcon.gameObject:SetActive(true)
                    elemsBinder.timeNode:SetActive(false)
                    elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
                end
                if elemsBinder.priceSizeFilter then
                    elemsBinder.priceSizeFilter:SetLayoutHorizontal()
                end
                if item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.ClickEff or item_type == EnumDefine.ItemType.MingpaiEff then
                    --特殊处理
                    elemsBinder.iconBg:SetActive(true)
                    elemsBinder.avatar:SetActive(false)
                    elemsBinder.icon.gameObject:SetActive(true)
                    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)

                elseif item_type == EnumDefine.ItemType.HallBg then
                    --背景的售卖
                    elemsBinder.name.text = ""
                    elemsBinder.icon.gameObject:SetActive(false)
                    elemsBinder.shopNameImg.gameObject:SetActive(true)
                    elemsBinder.shopNameImg.sprite = LocalizationUtil.GetLanSprite("bg_sale_name_" .. data.itemID, EnumDefine.AtlasName.ShopNewBackGround, self.uiResLoaderCmptCache)
                    elemsBinder.shopNameImg:SetNativeSize()
                    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopNewBackGround, "bg_sale_poster_" .. data.itemID)
                    local isLive2DBg = GameHelper.IsLive2dBg(data.itemID)
                    if elemsBinder.live2DFlag then
                        elemsBinder.live2DFlag:SetActive(false)
                    end
                    if elemsBinder.limitBgFlag then
                        elemsBinder.limitBgFlag:SetActive(isLive2DBg)
                        if isLive2DBg then
                            elemsBinder.limitBgFlagImg.sprite = LocalizationUtil.GetLanSprite("bg_sale_limit" , "ShopNewBackGround", self.uiResLoaderCmptCache)
                        end
                    end
                elseif item_type == EnumDefine.ItemType.AvatarFrame then
                    elemsBinder.avatar:SetActive(true)
                    --elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
                    elemsBinder.icon.gameObject:SetActive(false)
                    local frame_id = data.itemID
                    CommonHelper.SetAvatarFrame(frame_id, elemsBinder.avatar.transform)
                else
                    elemsBinder.avatar:SetActive(false)
                    elemsBinder.icon.gameObject:SetActive(true)
                    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)
                end
            end

            --限时
            if data.leftTime ~= nil and data.leftTime > 0 then
                elemsBinder.timeNode:SetActive(true)
                elemsBinder.timeTxt.text = i18NStr.SHOP_GIFTPACK_TIMELIMIT
                local d, h, m = get_time_step(data.leftTime)
                local time_str
                if d > 0 then
                    --显示天数
                    time_str = string.format(i18NStr.SHOP_LESS_TIME_1, d, h, m)
                else
                    --显示小时
                    time_str = string.format(i18NStr.SHOP_LESS_TIME_2, h, m)
                end
                elemsBinder.timeTxt.text = time_str
            else
                elemsBinder.timeNode:SetActive(false)
            end
            --折扣
            if data.discount ~= nil and data.discount > 0 then
                elemsBinder.discountNode:SetActive(true)
                elemsBinder.discount_num.text = data.discount
            else
                elemsBinder.discountNode:SetActive(false)
            end

            --库存
            if data.exchangeLeft ~= nil then
                if data.exchangeLeft == 0 then
                    elemsBinder.outTag.gameObject:SetActive(true)
                    elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Gray)
                elseif data.exchangeLeft > 0 and not CommonHelper.IsEquip(item_type) then
                    elemsBinder.lessTxt.gameObject:SetActive(true)
                    elemsBinder.lessTxt.text = string.format(i18NStr.SHOP_IN_STOCK, data.exchangeLeft)
                end
            end

            elemsBinder.icon:SetNativeSize()
            --是否需要预览按钮
            local preview_type = CommonHelper.CheckPreviewType(item_type)
            elemsBinder.playBtn:SetActive(preview_type == 1)
            elemsBinder.previewBtn:SetActive(preview_type == 2)
            elemsBinder.iconPreview:SetActive(preview_type == 2 or preview_type == 1)
            --是否有品质底图
            CommonHelper.SetQualitySprite(elemsBinder.quality, item_cfg_item, self.uiResLoaderCmptCache)
            --是否是锁定商品
            local is_lock = item_cfg_item.is_lock == 1
            if elemsBinder.locked then
                elemsBinder.locked:SetActive(is_lock)
            end

            if data.isExchangeLimit then
                if CommonHelper.IsEquip(item_type) then
                    elemsBinder.outTag.gameObject:SetActive(false)
                    elemsBinder.ownBtn:SetActive(true)
                    elemsBinder.buyBtn.gameObject:SetActive(false)
                else
                    elemsBinder.ownBtn:SetActive(false)
                    elemsBinder.outTag.gameObject:SetActive(true)
                    elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Gray)
                end
            else
                elemsBinder.ownBtn:SetActive(false)
                elemsBinder.outTag.gameObject:SetActive(false)
            end
        end

        --标签 活动
        if productLabel_tag_cfg[data.labelType] then
            local pfg = productLabel_tag_cfg[data.labelType]
            elemsBinder.fromTag.gameObject:SetActive(true)
            elemsBinder.fromTag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", pfg.spr)
            elemsBinder.fromTxt.text = i18NStr[pfg.key]
        end

    end
end

function M:OnUpdateGalleryItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.bgmTag:SetActive(data.itemID == EnumDefine.BgmBindGallery.Anni3)
    elemsBinder.multTag:SetActive(data.itemID == EnumDefine.BgmBindGallery.Anni4 or data.itemID == EnumDefine.BgmBindGallery.Anni45)
    elemsBinder.shopNameImg.sprite = LocalizationUtil.GetLanSprite("gallery_bg_name_" .. data.itemID, EnumDefine.AtlasName.ShopNewGallery, self.uiResLoaderCmptCache)
    elemsBinder.shopNameImg:SetNativeSize()
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopNewGallery, "gallery_bg_buy_" .. data.itemID)
    elemsBinder.ownBtn:SetActive(data.isExchangeLimit)

    elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
    elemsBinder.price.text = data.currencyNum
    elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE

    --标签 活动
    if productLabel_tag_cfg[data.labelType] then
        local pfg = productLabel_tag_cfg[data.labelType]
        elemsBinder.fromTag.gameObject:SetActive(true)
        elemsBinder.fromTag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", pfg.spr)
        elemsBinder.fromTxt.text = i18NStr[pfg.key]
    else
        elemsBinder.fromTag.gameObject:SetActive(false)
    end

    --限时
    if data.leftTime ~= nil and data.leftTime > 0 then
        elemsBinder.timeNode:SetActive(true)
        elemsBinder.timeTxt.text = i18NStr.SHOP_GIFTPACK_TIMELIMIT
        local d, h, m = get_time_step(data.leftTime)
        local time_str
        if d > 0 then
            --显示天数
            time_str = string.format(i18NStr.title_display_time_left, d, h, m)
        else
            --显示小时
            time_str = string.format(i18NStr.title_display_time_left,0, h, m)
        end
        elemsBinder.timeTxt.text = time_str
    else
        elemsBinder.timeNode:SetActive(false)
    end
end

function M:OnClickShopItem(go, item_info)
    local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
    self:LogEventClickItem(menu_config.tab_type, item_info)
    --每日礼包售完不展示
    if item_info.data.isExchangeLimit and item_info.data.itemID == EnumDefine.ItemID.DailyGift then
        UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true, menu_config.tab_type)
        return
    end

    local currencyID = item_info.data.currencyID
    if (menu_config.tab_type == EnumDefine.storeFirst.fangCouponExchange or menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge) and (currencyID == 0 or currencyID == nil) then
        --直接拉起支付
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
        if CommonHelper.IsOtherPay() then
            if AppInfo.Channel == ChannelName.steam then
                self.payModel:createPaymentOrderByItemData(item_info.data, SteamManager.Instance:GetSteamUserId(), item_info.data.productSKU)
            else
                UIHelper.ShowView(UIViewDef.PcPay, item_info.data)
            end
            return
        else
            GameModules.ModelMgr:GetModel(EModelType.Pay):IAPPay(item_info.data.productSKU, nil, item_info.data)
        end
        return
    end

    if item_info.data.itemID == EnumDefine.VirtualItemID.Coin then
        UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data, menu_config.tab_type)
        return
    end

    if menu_config.tab_type == EnumDefine.storeFirst.giftBag then
        if item_info.data.itemID == EnumDefine.ItemID.DailyGift then
            self:OnClickRec(nil, item_info)
        else
            UIHelper.ShowView(UIViewDef.GiftExchange, item_info.data, menu_config.tab_type)
        end
        return
    end

    --装扮类或者角色
    if menu_config.tab_type == EnumDefine.storeFirst.fangCouponExchange 
       or item_info.data.secondLabel == EnumDefine.storeSecond.role 
       or menu_config.tab_type == EnumDefine.storeFirst.mahjongStudyExchange 
       then
        --一番卷兑换的
        UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true, menu_config.tab_type)
        return
    end

    if menu_config.tab_type == EnumDefine.storeFirst.lobbyBackGround then
        --背景
        UIHelper.ShowView(UIViewDef.ShopBuyHallBg, item_info.data)
        return
    end

    if menu_config.tab_type == EnumDefine.storeFirst.galleryBackGround then
        --画廊
        UIHelper.ShowView(UIViewDef.ShopBuyGalleryBg, item_info.data)
        return
    end

    local id = item_info.data.itemID
    local item_cfg_item = Configuration.item_config[id]

    if menu_config.tab_type == EnumDefine.storeFirst.bgmExchange or CommonHelper.IsAnyBGM(item_cfg_item.type) then
        --UIHelper.ShowView(UIViewDef.BgmPreview, id, item_info.data)
        CommonHelper.ShowEquiPreview(id, item_info.data);
        return
    end

    if item_cfg_item then
        if CommonHelper.IsEquip(item_cfg_item.type) then
            UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true, menu_config.tab_type)
            return
        end
    end

    UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data, menu_config.tab_type)
end

function M:OnClickRec(go, item_info)

    local data = item_info.data
    if data and (not data.isExchangeLimit) then
        self.shopModel:buyProduct(data.productID, 1)
    end
end

function M:OnClickPreview(go, item_info)
    local data = item_info.data
    local id = data.itemID
    if data.secondLabel == EnumDefine.storeSecond.title then
        CommonHelper.ShowEquiPreview(30000,nil,nil,id)
    else
        CommonHelper.ShowEquiPreview(id, data)
    end

end

function M:OnClickPlay(go, item_info)
    local data = item_info.data
    local id = data.itemID
    CommonHelper.ShowEquiPreview(id, data)
end
-----------------------------------------------SKIN_START--------------------------------
function M:OnInitThemeSkinItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickThemeSkinItem, item_info)
    return item_info;
end

function M:OnUpdateThemeSkinItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data;
    if data.isNew then
        elemsBinder.new:SetActive(true)
    else
        elemsBinder.new:SetActive(false)
    end
    elemsBinder.bg.sprite = LocalizationUtil.GetLanSprite(data.res, EnumDefine.AtlasName.ShopSkinShowBanner, self.uiResLoaderCmptCache);
end

function M:OnClickThemeSkinItem(go, item_info)
    UIHelper.ShowView(UIViewDef.SkinThemeShow, item_info.data.themeType);
end

function M:OnInitSkinItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickSkinItem, item_info)
end

function M:OnUpdateSkinItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_" .. data.itemID)
    elemsBinder.icon:SetNativeSize();
    local skin_name = CommonHelper.GetRealSkinName(data.itemID)
    skin_name = skin_name
    local is_select = self.select_skin_idx == data_idx
    local color_format1 = "<color=#fffff>%s</color>"
    if not is_select then
        color_format1 = "<color=#2a4d71>%s</color>"
    end
    if data.skinType == EnumDefine.storeFirst.skin or data.skinType == EnumDefine.storeFirst.shiningLadder or data.isOptionalSkin or data.isDualSkin then
        elemsBinder.priceIcon.gameObject:SetActive(true)
        elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
        elemsBinder.price.text = string.format(color_format1, data.currencyNum)
        elemsBinder.price.fontSize = 36
    else
        --时尚精选，不需要显示价格
        local bagType = 0
        if data.discountBag and data.discountBag[1] and data.discountBag[1].bagType then
            bagType = data.discountBag[1].bagType
        end
        local pack_name = i18NStr["SPECIAL_PACK_NAME_" .. bagType] or ""
        local get_str = ""
        if bagType == EnumDefine.SpecialPackType.NewPoolGift then
            get_str = i18NStr.SHOP_SKIN_RECOMMENDED_GACHA_BTN
        else
            get_str = string.format(i18NStr.SHOP_SKIN_BUY_TEMP_TAP, pack_name)
        end
        elemsBinder.priceIcon.gameObject:SetActive(false)
        elemsBinder.price.text = string.format(color_format1, get_str)
        elemsBinder.price.fontSize = 30
    end

    elemsBinder.skinName.text = string.format(color_format1, skin_name)
    elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
    elemsBinder.ownMask:SetActive(data.isExchangeLimit and not is_select)
    elemsBinder.ownTxt.gameObject:SetActive(data.isExchangeLimit)
    elemsBinder.selectMask:SetActive(is_select)
    elemsBinder.normalMask:SetActive(not is_select and not data.isExchangeLimit)
    elemsBinder.layout:SetActive(not data.isExchangeLimit)
    local skinCfg = Configuration.role_skin_config[data.itemID]
    if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 0 then
        elemsBinder.skinLevelFlag.gameObject:SetActive(true)
        elemsBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skinCfg.skin_level)
        elemsBinder.skinLevelFlag:SetNativeSize()
    else
        elemsBinder.skinLevelFlag.gameObject:SetActive(false)
    end
    item_info.data = data
    self:UpdateSkinTime(item_info)
end

function M:UpdateSkinTime(item_info)
    local elemsBinder = item_info.elemsBinder
    local data = item_info.data
    if data.leftTime > 0 then
        elemsBinder.timeNode:SetActive(true)
        local time_str
        if data.skinType == EnumDefine.storeFirst.skin or data.skinType == EnumDefine.storeFirst.shiningLadder or data.isOptionalSkin or data.isDualSkin then
            local d, h, m = get_time_step(data.leftTime)
            if d > 0 then
                --显示天数
                time_str = string.format(i18NStr.SHOP_SKIN_LESS_1, d, h)
            else
                --显示小时
                time_str = string.format(i18NStr.SHOP_SKIN_LESS_2, h, m)
            end
        else
            local h, m, s = get_time_step2(data.leftTime)
            time_str = string.format(i18NStr.SHOP_SKIN_RECOMMENDED_GACHA_TIME_LEFT, h, m, s)
        end
        elemsBinder.timeTxt.text = time_str
    else
        elemsBinder.timeNode:SetActive(false)
    end

    if elemsBinder.hot then
        if data.labelType == EnumDefine.productLabel.hot then
            elemsBinder.hot:SetActive(true)
        else
            elemsBinder.hot:SetActive(true)
        end
    end
end

function M:OnClickSkinItem(go, item_info)
    local idx = item_info.data_idx
    self.select_skin_idx = idx
    self.skin_list_view:ReloadDatas()
    self:RefreshSelectSkin(item_info.data)
    self:LogEventClickItem(EnumDefine.storeFirst.skin, item_info)
end

function M:RefreshSelectSkin(data)

    if data == nil then
        return
    end
    CommonHelper.GameFlowLog("shop2_goods_outfit_item_display", data.itemID)
    local skinBinder = self.skinBinder
    local skin_cfg_item = Configuration.role_skin_config[data.itemID]
    skinBinder.skinName.text = i18NStr["skin_name_" .. data.itemID]
    skinBinder.roleName.text = i18NStr["role_name_" .. skin_cfg_item.role_id]
    skinBinder.price.text = data.currencyNum
    skinBinder.onlyBuySkinPrice.text = data.currencyNum
    skinBinder.icon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
    skinBinder.rolePoster.gameObject:SetActive(true)
    UIHelper.LoadRoleImg(skin_cfg_item.role_id, data.itemID, 0, self.uiResLoaderCmptCache, skinBinder.rolePoster, EnumDefine.ShowRolePanel.Shop)
    skinBinder.limitSell.gameObject:SetActive(data.leftTime > 0)
    skinBinder.limitSell.text = i18NStr.SHOP_LIMIT_TIME
    FunctionUtil.SetOutLineColor(skinBinder.limitSellOutLine, OutLineColorEnum.LimitSkin)
    skinBinder.ownBtn:SetActive(data.isExchangeLimit)
    skinBinder.buySkinBtn:SetActive(not data.isExchangeLimit)
    if skin_cfg_item and skin_cfg_item.skin_level and skin_cfg_item.skin_level > 0 then
        skinBinder.skinLevelFlag.gameObject:SetActive(true)
        skinBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skin_cfg_item.skin_level)
        skinBinder.skinLevelFlag:SetNativeSize()
    else
        skinBinder.skinLevelFlag.gameObject:SetActive(false)
    end
    skinBinder.onlyBuySkinUpgradeBtn:SetActive(false)
    -----
    if data.discountBag and data.discountBag[1] and data.discountBag[1].discountGiftBagInfo and data.discountBag[1].discountGiftBagInfo[1] then
        local discountGiftBagInfo = data.discountBag[1].discountGiftBagInfo[1]
        --这里区分 当期限定 or 时尚精选
        if data.skinType == EnumDefine.storeFirst.skinFeatured then
            -- 时尚精选
            skinBinder.buySkinGiftBtn:SetActive(false)
            skinBinder.onlyBuySkinBtn:SetActive(false)
            skinBinder.buySkinBtn:SetActive(false)
            --有全套了
            if data.isExchangeLimit then
                skinBinder.jumpToBuyBtn:SetActive(false)
                skinBinder.ownBtn:SetActive(true)
            else
                skinBinder.limitSell.gameObject:SetActive(true)
                local bagType = data.discountBag[1].bagType or 0
                skinBinder.jumpToBuyBtn:SetActive(true)
                skinBinder.ownBtn:SetActive(false)
                local pack_name = i18NStr["SPECIAL_PACK_NAME_" .. bagType] or ""
                local btn_str = ""
                local sell_str = ""
                if bagType == EnumDefine.SpecialPackType.NewPoolGift then
                    sell_str = i18NStr.SHOP_SKIN_RECOMMENDED_GACHA_GETWAY
                    btn_str = i18NStr.SHOP_SKIN_RECOMMENDED_GACHA_BTN
                    FunctionUtil.SetOutLineColor(skinBinder.limitSellOutLine, OutLineColorEnum.NewPoolGift)
                else
                    btn_str = string.format(i18NStr.SHOP_SKIN_BUY_TEMP_BTN, pack_name)
                    sell_str = string.format(i18NStr.SHOP_SKIN_BUY_TEMP_TAP, pack_name)
                    FunctionUtil.SetOutLineColor(skinBinder.limitSellOutLine, OutLineColorEnum.GiftBag)
                end
                skinBinder.jumpWayTxt.text = btn_str
                skinBinder.limitSell.text = sell_str
            end
        else
            --当前限定
            skinBinder.buySkinGiftPrice1.text = discountGiftBagInfo.realCurrencyNum
            skinBinder.buySkinGiftPrice2.text = discountGiftBagInfo.fullCurrencyNum
            skinBinder.onlyBuySkinDes.text = i18NStr.SHOP_OUTFIT_BTN_OUTFIT_ONLY
            skinBinder.buySkinBtn:SetActive(false)
            skinBinder.jumpToBuyBtn:SetActive(false)
            --确定有礼包存在了
            --判断是否有皮肤了，如果有皮肤：显示购买相关产品礼包
            if data.isExchangeLimit then
                skinBinder.buySkinGiftPriceDes.text = i18NStr.SHOP_OUTFIT_BTN_PACK2
                skinBinder.discountGo:SetActive(false)
                skinBinder.onlyBuySkinBtn:SetActive(false)
                if discountGiftBagInfo.realCurrencyNum > 0 then
                    skinBinder.buySkinGiftBtn:SetActive(true)
                else
                    skinBinder.buySkinGiftBtn:SetActive(false)
                end
                --如果没有皮肤：显示完整礼包折扣
            else
                local has_discount = discountGiftBagInfo.realCurrencyNum > 0 and discountGiftBagInfo.realCurrencyNum ~= discountGiftBagInfo.fullCurrencyNum
                skinBinder.buySkinGiftPriceDes.text = i18NStr.SHOP_OUTFIT_BTN_PACK1
                skinBinder.discountGo:SetActive(has_discount)

                skinBinder.buySkinGiftBtn:SetActive(true)
                local isHaveUpgrade = data.spUpgradeLabel
                if isHaveUpgrade then
                    skinBinder.onlyBuySkinBtn:SetActive(false)
                    skinBinder.onlyBuySkinUpgradeBtn:SetActive(true)
                    skinBinder.onlyBuySkinUpgradeDes.text = i18NStr.SP_Upgrade_Shop_Button_1
                else
                    skinBinder.onlyBuySkinBtn:SetActive(true)
                    skinBinder.onlyBuySkinUpgradeBtn:SetActive(false)
                end
            end
        end
    else
        skinBinder.jumpToBuyBtn:SetActive(false)
        skinBinder.buySkinGiftBtn:SetActive(false)
        skinBinder.onlyBuySkinBtn:SetActive(false)
    end

    if data.leftTime > 0 and (not data.isExchangeLimit) then
        skinBinder.limitNode:SetActive(true)
        local time_str
        local d, h, m = get_time_step(data.leftTime)
        if d > 0 then
            --显示天数
            time_str = string.format(i18NStr.SHOP_SKIN_LESS_1, d, h)
        else
            --显示小时
            time_str = string.format(i18NStr.SHOP_SKIN_LESS_2, h, m)
        end
        skinBinder.timeTxt.text = time_str
    else
        skinBinder.limitNode:SetActive(false)
    end
end

function M:IsAnniversaryActivity(...)
    return self.storeActivity == 3;
end

--是否能使用皮肤升级券
function M:IsCanUseUpgrade(skinID)
    local isCanUpgrade = CommonHelper.IsCanUpgrade(skinID)
    if isCanUpgrade then
        return true
    end
    return false
end

-----------------------------------------------SKIN_END--------------------------------

function M:SelectMenu(tab1, tab2)
    --log("SelectMenu: %s _ %s", tab1, tab2)
    local uiElemsBinder = self.uiElemsBinder
    local offset_max = self.shopBinder.bgRtf.offsetMax
    local offset_min = self.shopBinder.bgRtf.offsetMin

    --不同页签下的适配
    if tab2 == EnumDefine.storeFirst.draw or tab2 == EnumDefine.storeFirst.fangCouponExchange  or tab1 == EnumDefine.storeFirst.giftBag or tab2 == EnumDefine.storeFirst.bgmExchange then
        self.shopBinder.bgRtf.offsetMax = Vector2.New(offset_max.x, -205)
        self.shopBinder.bgRtf.offsetMin = Vector2.New(offset_min.x, 86)
    elseif tab2 == EnumDefine.storeFirst.pointsShopExchange then
        self.shopBinder.bgRtf.offsetMax = Vector2.New(offset_max.x, -223)
        self.shopBinder.bgRtf.offsetMin = Vector2.New(offset_min.x, 72)
    elseif tab2 == EnumDefine.storeFirst.owlCoinExchange then
        self.shopBinder.bgRtf.offsetMax = Vector2.New(offset_max.x, -130)
        self.shopBinder.bgRtf.offsetMin = Vector2.New(offset_min.x, 163)
    else
        self.shopBinder.bgRtf.offsetMax = Vector2.New(offset_max.x, -137)
        self.shopBinder.bgRtf.offsetMin = Vector2.New(offset_min.x, 68.65)
    end
    --不同页签下背景图片
    if tab1 == EnumDefine.storeFirst.recommend then
        uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", "store_bg_0")
    else
        uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", "store_bg_1")
    end
    if tab1 == EnumDefine.storeFirst.exchangeShop then
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewExchange)
    end
    self.classfly_nav:OnClickEventMask()

    uiElemsBinder.ruleNode:SetActive(false)
    uiElemsBinder.koreanRuleNode:SetActive(false)
    uiElemsBinder.shopNode:SetActive(false)
    uiElemsBinder.recommendNode:SetActive(false)
    uiElemsBinder.giftBagNode:SetActive(false)
    uiElemsBinder.skinNode:SetActive(false)
    uiElemsBinder.skinThemeNode:SetActive(false)
    uiElemsBinder.rechargeNode:SetActive(false)
    uiElemsBinder.classFlyNode:SetActive(false)
    uiElemsBinder.refreshNode:SetActive(false)
    uiElemsBinder.integralNode:SetActive(false)
    uiElemsBinder.bgSaleNode:SetActive(false)
    uiElemsBinder.galleryNode:SetActive(false)
    uiElemsBinder.welfareRoot:SetActive(false)

    if tab1 == EnumDefine.storeFirst.recommend or tab1 == EnumDefine.storeFirst.fangCouponRecharge or tab1 == EnumDefine.storeFirst.costumeCouponRecharge or tab1 == EnumDefine.storeFirst.giftBag then
        if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
            uiElemsBinder.ruleNode:SetActive(true)
        end
    end
    if tab1 == EnumDefine.storeFirst.fangCouponRecharge or tab1 == EnumDefine.storeFirst.costumeCouponRecharge or tab1 == EnumDefine.storeFirst.giftBag then
        if CommonHelper.IsShowKoreanBuyRule() then
            uiElemsBinder.koreanRuleNode:SetActive(true)
        end
    end

    if tab1 == EnumDefine.storeFirst.modelingShop then
        --造型
        if tab2 == EnumDefine.storeFirst.skin then
            --当期限定
            if self:IsAnniversaryActivity() == false then
                self.shopModel:getProductList(tab2, 0, true)
            else
                self:ActiveEleNode(tab2)
                self.skin_theme_list_view:UpdateListData(skinThemeBanners)
                if self.curSelectSkinTheme ~= nil then
                    UIHelper.ShowView(UIViewDef.SkinThemeShow, self.curSelectSkinTheme)
                    self.curSelectSkinTheme = nil
                end
            end
        elseif tab2 == EnumDefine.storeFirst.skinFeatured or tab2 == EnumDefine.storeFirst.shiningLadder then
            --时尚精选
            self.shopModel:getProductList(tab2, 0, true)
        end
    elseif tab1 == EnumDefine.storeFirst.BGAndBgm then
        self.shopModel:getProductList(tab2, 0, true)
        if tab2 == EnumDefine.storeFirst.bgmExchange then
            self.select_nav_idx = self.default_nav_idx
            self.classfly_nav:SetSelect(self.default_nav_idx)
            self:UpdateNavSelect()
            self:UpdateNavNames()
        end
    elseif tab1 == EnumDefine.storeFirst.fangCouponRecharge then
        --一番劵
        self.shopModel:getProductList(tab1, 0, true)
    elseif tab1 == EnumDefine.storeFirst.welfare then
        --福利
        self.shopModel:getProductList(tab1, 0, true)
        uiElemsBinder.welfareRoot:SetActive(true)
        self.shopWelfareView:Show()
    elseif tab1 == EnumDefine.storeFirst.exchangeShop then
        --兑换
        if tab2 == EnumDefine.storeFirst.fangCouponExchange then
            --一番劵
            --重置筛选
            self.select_nav_idx = self.default_nav_idx
            self.classfly_nav:SetSelect(self.default_nav_idx)
            self.shopModel:getProductList(tab2, 0, true)
            self:UpdateNavSelect()
            self:UpdateNavNames()
            self.default_nav_idx = 1;
        end

        if tab2 == EnumDefine.storeFirst.mahjongStudyExchange then
            self.select_nav_idx = self.default_nav_idx
            self.classfly_nav:SetSelect(self.default_nav_idx)
            self.shopModel:getProductList(tab2, 0, true)
            self:UpdateNavSelect()
            self:UpdateNavNames()
            self.default_nav_idx = 1;
        end

        if tab2 == EnumDefine.storeFirst.owlCoinExchange              --猫头鹰币
                or tab2 == EnumDefine.storeFirst.stampExchange        --印章兑换
                or tab2 == EnumDefine.storeFirst.sundryExchange       --杂货
                or tab2 == EnumDefine.storeFirst.galleryBackGround    --画廊
        then
         
            self.shopModel:getProductList(tab2, 0, true)
        end

        if tab2 == EnumDefine.storeFirst.pointsShopExchange then
            --积分商城 
            if self.select_tab_idx == 1 then
                self.shopModel:getProductList(tab2, EnumDefine.storeSecond.equip, true)
            else
                self.shopModel:getProductList(tab2, EnumDefine.storeSecond.giftBag, true)
            end
        end

        if tab2 == EnumDefine.storeFirst.draw then
            --抽卡兑换
            self.select_nav_idx = self.default_nav_idx
            self.classfly_nav:SetSelect(self.default_nav_idx)
            self.shopModel:getProductList(tab2, 0, true)
            self:UpdateNavSelect()
            self:UpdateNavNames()
            self.default_nav_idx = 1;
        end

    elseif tab1 == EnumDefine.storeFirst.recommend then
        --推荐        
        uiElemsBinder.recommendNode:SetActive(true)
        self.specialRecommendView:Show()
        self.shopModel:getProductList(EnumDefine.storeFirst.fangCouponRecharge, 0, true)
    elseif tab1 == EnumDefine.storeFirst.giftBag then
        --礼包  
        uiElemsBinder.giftBagNode:SetActive(true)
        self.select_nav_idx = self.default_nav_idx
        --self.classfly_nav:SetSelect(self.default_nav_idx)
        self.shopModel:getProductList(tab1, 0, true)
        --self:UpdateNavSelect()
        --self:UpdateNavNames()
        self.giftBagView:Show(self.default_nav_idx)
        self.default_nav_idx = 1
    else
        --其他
        self.shopModel:getProductList(tab1, 0, true)
    end
    --刷新货币显示
    self:RefreshCurrencyBar(tab1, tab2)

    --任务相关
    if tab1 == EnumDefine.storeFirst.welfare then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewShopWafare)
    elseif tab1 == EnumDefine.storeFirst.recommend then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewFeaturedStore)
    elseif tab2 == EnumDefine.storeFirst.draw then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewDrawStore)
    elseif tab2 == EnumDefine.storeFirst.owlCoinExchange then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewCoinStore)
    elseif tab2 == EnumDefine.storeFirst.stampExchange then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewStampStore)
    elseif tab2 == EnumDefine.storeFirst.pointsShopExchange then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewTPStore)
    elseif tab2 == EnumDefine.storeFirst.sundryExchange then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewotherStore)
    elseif tab2 == EnumDefine.storeFirst.galleryBackGround then
        --CommonHelper.SetTaskViewAction()
        self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.HallShopGalleryTab)
        CommonHelper.SetLocalNewTagState("galleryExchange_red",RedEnumDefine.ClientRedValue.GalleryTabRedValue)
    end

    --检测点击消失红点
    if tab1 == EnumDefine.storeFirst.BGAndBgm then
        if tab2 == EnumDefine.storeFirst.clickEff then
            self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.HallShopCheckClickEff)
            CommonHelper.SetLocalNewTagState(PrefsKey.hallShop_check_clickeff,1)
        elseif tab2 == EnumDefine.storeFirst.mingPaiEff then
            self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.HallShopCheckMingPaiEff)
            CommonHelper.SetLocalNewTagState(PrefsKey.hallShop_check_mingpaieff,1)
        end
    end
end


--添加打点
function M:LogEvent(tab1, tab2, ignore)
    if tab1 == EnumDefine.storeFirst.modelingShop then
        --皮肤
        CommonHelper.GameFlowLog("shop2_sidebar_outfit")
    elseif tab1 == EnumDefine.storeFirst.BGAndBgm then
        --场景&BGM
        if ignore ~= true then
            CommonHelper.GameFlowLog("shop2_sidebar_bg&bgm_click")
        end
        if tab2 == EnumDefine.storeFirst.lobbyBackGround then
            CommonHelper.GameFlowLog("shop2_sidebar_bg&bgm_bg_display")
        end
        if tab2 == EnumDefine.storeFirst.bgmExchange then
            CommonHelper.GameFlowLog("shop2_sidebar_bg&bgm_bgm_display")
        end
        if tab2 == EnumDefine.storeFirst.clickEff then
            --CommonHelper.GameFlowLog("shop2_sidebar_bg&bgm_bg_display")
        end
    elseif tab1 == EnumDefine.storeFirst.exchangeShop then
        --兑换
        if ignore ~= true then
            CommonHelper.GameFlowLog("shop2_sidebar_exchange")
        end
        if tab2 == EnumDefine.storeFirst.fangCouponExchange then
            --一番劵
            CommonHelper.GameFlowLog("shop2_sidebar_exchange_voucher")
        end
        if tab2 == EnumDefine.storeFirst.owlCoinExchange then
            --猫头鹰币
            CommonHelper.GameFlowLog("shop2_sidebar_exchange_coin")
        end
        if tab2 == EnumDefine.storeFirst.stampExchange then
            CommonHelper.GameFlowLog("shop2_sidebar_exchange_stamp")
        end
        if tab2 == EnumDefine.storeFirst.pointsShopExchange then
            --积分商城 
            CommonHelper.GameFlowLog("shop2_sidebar_exchange_tp")
        end
        if tab2 == EnumDefine.storeFirst.sundryExchange then
            --杂货
            CommonHelper.GameFlowLog("shop2_sidebar_exchange_others")
        end
    elseif tab1 == EnumDefine.storeFirst.giftBag then
        CommonHelper.GameFlowLog("shop2_sidebar_pack")
    elseif tab1 == EnumDefine.storeFirst.recommend then
        --推荐
        CommonHelper.GameFlowLog("shop2_sidebar_feature")
    end
end

--点击某商品埋点
function M:LogEventClickItem(tab_type, item_info)
    if item_info == nil then
        return
    end
    if item_info.data then
        local data = item_info.data
        if tab_type == EnumDefine.storeFirst.skin then
            CommonHelper.GameFlowLog("shop2_goods_outfit_item_click", data.itemID)
        elseif tab_type == EnumDefine.storeFirst.skinFeatured then
            CommonHelper.GameFlowLog("shop2_goods_outfit_item_click", data.itemID)
        elseif tab_type == EnumDefine.storeFirst.fangCouponExchange then
            CommonHelper.GameFlowLog("shop2_goods_exchange_voucher_click", data.itemID)
        elseif tab_type == EnumDefine.storeFirst.owlCoinExchange then
            CommonHelper.GameFlowLog("shop2_goods_exchange_coin_item_click", data.itemID)
        elseif tab_type == EnumDefine.storeFirst.stampExchange then
            CommonHelper.GameFlowLog("shop2_goods_exchange_stamp_item_click", data.itemID)
        elseif tab_type == EnumDefine.storeFirst.pointsShopExchange then
            if self.select_tab_idx == 1 then
                --积分装饰品
                CommonHelper.GameFlowLog("shop2_goods_exchange_pt_decoration_item_click", data.itemID)
            else
                CommonHelper.GameFlowLog("shop2_goods_exchange_pt_gift_item_click", data.itemID)
            end
        elseif tab_type == EnumDefine.storeFirst.sundryExchange then
            CommonHelper.GameFlowLog("shop2_goods_others_item_click", data.itemID)
        end
    end
end

function M:RefreshCurrencyBar(tab1, tab2)

    local cfg = get_currency_cfg(tab1, tab2)
    local need_show = {}
    for k, v in pairs(cfg or {}) do
        need_show[v] = true
    end

    for k, v in pairs(all_cfg) do
        if need_show[v] then
            self.currencyBinder[v].transform.parent.gameObject:SetActive(true)
        else
            self.currencyBinder[v].transform.parent.gameObject:SetActive(false)
        end
    end
end

--下拉菜单

function M:OnClassFlySelect(idx)
    self.select_nav_idx = idx
    local new_list = self:FilterShopProduct()
    self.shop_list_view:UpdateListData(new_list)
    self:UpdateNavSelect()
end

function M:UpdateNavSelect()
    for k, v in pairs(self.classFlyBinder.navselects or {}) do
        v:SetActive(k == self.select_nav_idx)
    end
end

function M:UpdateNavNames()

    local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
    if menu_config == nil then
        return
    end
    local nav_names = nil
    if menu_config.tab_type == EnumDefine.storeFirst.draw then
        nav_names = {
            i18NStr.BAG_TAB_NAME_1,
            i18NStr.DRAW_NEW_CONTENT_ROLE_TILE,
            i18NStr.BAG_MENU_4,
            i18NStr.BAG_MENU_9,
            i18NStr.BAG_MENU_8,
            i18NStr.BAG_MENU_6,
            i18NStr.BAG_MENU_5,
            i18NStr.BAG_TILES_TYPE_1, --牌面
            i18NStr.BAG_MENU_11,
            i18NStr.BAG_TAB_NAME_3,
            i18NStr.BAG_TAB_NAME_12,
            i18NStr.BAG_Animation_TYPE_4,
        }
    elseif menu_config.tab_type == EnumDefine.storeFirst.fangCouponExchange or menu_config.tab_type == EnumDefine.storeFirst.mahjongStudyExchange then
        nav_names = {
            i18NStr.BAG_TAB_NAME_1,
            i18NStr.BAG_MENU_4,
            i18NStr.BAG_MENU_5,
            i18NStr.BAG_MENU_6,
            i18NStr.BAG_MENU_7,
            i18NStr.BAG_MENU_8,
            i18NStr.BAG_MENU_9,
            i18NStr.BAG_SCENE_TYPE_2,
            i18NStr.BAG_MENU_11,
            i18NStr.BAG_TAB_NAME_10,
            i18NStr.SHOP_TAB_NAME_3,
            i18NStr.title_title_name,
        }
    elseif menu_config.tab_type == EnumDefine.storeFirst.bgmExchange then
        nav_names = {
            i18NStr.BAG_TAB_NAME_1,
            i18NStr.BAG_BGM_TYPE_1,
            i18NStr.BAG_BGM_TYPE_2,
            i18NStr.BAG_BGM_TYPE_3,
            i18NStr.BAG_BGM_TYPE_4
        }
    end

    if nav_names then
        self.classfly_nav:UpdateNames(nav_names)
    end
end

function M:RefreshClassFly(need_class, nav_classfly)
    if need_class == nil then
        return
    end
    for k, v in pairs(self.classFlyBinder.navselects or {}) do
        local sp_type = nav_classfly[k]
        if sp_type == 0 or need_class[sp_type] == true then
            v.transform.parent.gameObject:SetActive(true)
        else
            v.transform.parent.gameObject:SetActive(false)
        end
    end
end

function M:OnTournamentTabChange(idx, pre_idx)
    self.select_tab_idx = idx
    if self.select_tab_idx == 1 then
        self.uiElemsBinder.shopNode:SetActive(false)
        self.shopModel:getProductList(EnumDefine.storeFirst.pointsShopExchange, EnumDefine.storeSecond.equip, true)
        CommonHelper.GameFlowLog("shop2_goods_exchange_pt_decoration_click")
    else
        CommonHelper.GameFlowLog("shop2_goods_exchange_pt_gift_click")
        self.uiElemsBinder.shopNode:SetActive(false)
        self.shopModel:getProductList(EnumDefine.storeFirst.pointsShopExchange, EnumDefine.storeSecond.giftBag, true)
    end
end

function M:RefreshBankingIconState()
    --[[self.uiElemsBinder.bankingRedPointObj:SetActive(self:HasWelfareRedpoint())
    ]]
    self.uiElemsBinder.bankingDiscountObj:SetActive(CommonHelper.Is95Discount())
    self:RegisterRed(RedEnumDefine.RedName.HallShopBank,self.uiElemsBinder.bankingRedPointObj)
end

--筛选
function M:FilterShopProduct()
    local new_list = {}
    local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
    local aim_type = 0
    if menu_config.tab_type == EnumDefine.storeFirst.draw then
        aim_type = get_classfly_draw_types(self.select_nav_idx)
    elseif menu_config.tab_type == EnumDefine.storeFirst.fangCouponExchange then
        aim_type = get_classfly_types(self.select_nav_idx)
    elseif menu_config.tab_type == EnumDefine.storeFirst.mahjongStudyExchange then
        aim_type = get_classfly_types(self.select_nav_idx)
    elseif menu_config.tab_type == EnumDefine.storeFirst.bgmExchange then
        aim_type = get_classfly_bgm_types(self.select_nav_idx)
    elseif menu_config.tab_type == EnumDefine.storeFirst.giftBag then
        --礼包
        local normal = {}
        local out = {}
        local empty = {};
        for k, v in pairs(self.product_list_data.productList) do
            local giftPacketData = GIFT_PACKET_LIST[self.select_nav_idx];
            if giftPacketData == nil or giftPacketData[v.productSKU] == 1 then
                if v.itemID == EnumDefine.ItemID.DailyGift then
                    table.insert(out, v)
                else
                    if v.exchangeLeft == 0 then
                        table.insert(empty, v)
                    else
                        table.insert(normal, v)
                    end
                end
            end
        end

        for k, v in pairs(normal) do
            table.insert(out, v)
        end
        for k, v in pairs(empty) do
            table.insert(out, v)
        end
        new_list = out
        return new_list
    end

    if aim_type == 0 then
        new_list = self.product_list_data.productList
    elseif aim_type == 1000 then
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v.secondLabel ~= EnumDefine.storeSecond.role then
                local item_cfg_item = Configuration.item_config[v.itemID]
                local item_type = item_cfg_item.type
                if CommonHelper.IsAnyBGM(item_type) then
                    table.insert(new_list, v)
                end
            end
        end
    elseif aim_type == 2000 then
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v and v.secondLabel == EnumDefine.storeSecond.role then
                table.insert(new_list, v)
            end
        end
    elseif aim_type == 3000 then
        --觉醒材料
        local speecial_waken_material = {
            [10003] = true,
            [10005] = true,
            [32001] = true,
        }
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v and v.secondLabel ~= EnumDefine.storeSecond.role then
                local item_cfg_item = Configuration.item_config[v.itemID]
                local item_type = item_cfg_item.type
                if item_type == EnumDefine.ItemType.Awaken or speecial_waken_material[v.itemID] then
                    table.insert(new_list, v)
                end
            end
        end
    elseif aim_type == EnumDefine.ItemType.SpecialEffect then
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v.secondLabel ~= EnumDefine.storeSecond.role then
                local item_cfg_item = Configuration.item_config[v.itemID]
                local item_type = item_cfg_item.type
                if item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
                    table.insert(new_list, v)
                end
            end
        end
    elseif aim_type == 4000 then --各种礼包
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v.secondLabel ~= EnumDefine.storeSecond.role then
                local item_cfg_item = Configuration.item_config[v.itemID]
                local item_type = item_cfg_item.type
                if CommonHelper.IsAnyGiftBag(item_type) then
                    table.insert(new_list, v)
                end
            end
        end

    elseif aim_type == 5000 then--称号
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v.secondLabel == EnumDefine.storeSecond.title then
                table.insert(new_list, v)
            end
        end
    elseif aim_type == EnumDefine.ItemType.SceneEffect then
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v.secondLabel ~= EnumDefine.storeSecond.role then
                local item_cfg_item = Configuration.item_config[v.itemID]
                local item_type = item_cfg_item.type
                if item_type == EnumDefine.ItemType.SceneEffect then
                    table.insert(new_list, v)
                end
            end
        end
    else
        for k, v in pairs(self.product_list_data.productList or {}) do
            if v.secondLabel ~= EnumDefine.storeSecond.role then
                local item_cfg_item = Configuration.item_config[v.itemID]
                local item_type = item_cfg_item.type
                if item_type == aim_type then
                    table.insert(new_list, v)
                end
            end
        end
    end
    return new_list
end

function M:GetHasRedPoint(data)
    if data.children == nil then
        if self.shopModel:HasRedByType(data.tab_type) then
            return true
        end
        if data.redpoint then
            local val = CommonHelper.GetLocalNewTagShow(data.local_key, data.local_val)
            return val
        end
    else
        for k, v in pairs(data.children) do
            if self.shopModel:HasRedByType(v.tab_type) then
                return true
            end
            if v.redpoint then
                local val = CommonHelper.GetLocalNewTagShow(v.local_key, v.local_val)
                if val then
                    return true
                end
            end
        end
    end
    return false
end

--是否有圣诞礼包红点
function M:HasXmasPacketRedpoint(...)
    local xmasTag = csharp.CryptoPrefs.GetInt("XmasPacket", 0);
    if xmasTag == 0 then
        return true;
    end
end

--是否有福利红点
function M:HasWelfareRedpoint(...)
    return self.shopModel:GetIsWelfareRed()
end

function M:ReadXmasPacket(...)
    csharp.CryptoPrefs.SetInt("XmasPacket", 1);
end

local pc_filter_product_dic = {
    ["com.riichicity.happywoods_1000101"] = true,
    ["com.riichicity.happywoods_1000108"] = true,
    ["com.riichicity.happywoods_1002601"] = true,
}

--商品信息
function M:OnGetProductList(data, req_data)
    if UIHelper.IsViewShow(UIViewDef.MoneyBanking) or UIHelper.IsViewShow(UIViewDef.PassRewardBackSkin) then
        return  --防止货币银行的信息刷新到这里
    end
    
    --闪耀天梯页签商品兼容(如果在当期进选择红找不到要跳转的皮肤id，则请求闪耀天梯商品)
    if self.jump_skin_id and data.firstLabel == EnumDefine.storeFirst.skin  then
        local requestShiningLadderData=true
        for k, v in pairs(data.skinLabels or {}) do
            if v==EnumDefine.storeFirst.shiningLadder then
                for _, q in pairs(data.productList or {}) do
                    if q.itemID==self.jump_skin_id then
                        requestShiningLadderData=false
                        break
                    end
                end
                if requestShiningLadderData then
                    --self.shopModel:getProductList(EnumDefine.storeFirst.shiningLadder, 0, true)
                    self:SetSelectMenu(EnumDefine.storeFirst.shiningLadder)
                    return
                end
            end
        end
        
    end
    print("OnGetProductList ",TableUtil.ToString(data))
    
    --首次打开商城进行货币银行图标引导
    if data.versionNotify and not self.isGuide then
        self.uiElemsBinder.bubbleObj:SetActive(true)
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            self.uiElemsBinder.bubbleTxt.resizeTextForBestFit = true
        end
        self.uiElemsBinder.bubbleTxt.text = i18NStr[data.version == 0 and "SHOP_GUIDE1" or "SHOP_GUIDE2"]
    end

    local presStoreActivity = self.storeActivity;
    local jump_scroll_skin_idx = nil
    self.storeActivity = data.storeActivity;
    if self:IsAnniversaryActivity() == true and data.firstLabel == EnumDefine.storeFirst.skin and presStoreActivity ~= nil then
        return ;
    end
    if presStoreActivity == nil and self:IsAnniversaryActivity() == true and data.firstLabel == EnumDefine.storeFirst.skin then
        --第一次直接跳转时
        self:ActiveEleNode(EnumDefine.storeFirst.skin);
        self.skin_theme_list_view:UpdateListData(skinThemeBanners);
        if self.jump_skin_id ~= nil then
            UIHelper.ShowView(UIViewDef.SkinThemeShow, nil, self.jump_skin_id)
            self.jump_skin_id = nil;
            self:Close();
            return ;
        end
    end
    local is_recharge_tab = data and (data.firstLabel == EnumDefine.storeFirst.fangCouponRecharge or data.firstLabel == EnumDefine.storeFirst.costumeCouponRecharge)
    if is_recharge_tab and CommonHelper.IsFilter0_99UsdProduct() then
        --去掉第一个0.99美元的商品
        for i = #data.productList, 1, -1 do
            if pc_filter_product_dic[data.productList[i].productSKU] then
                table.remove(data.productList, i)
            end
        end

    end

    local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
    if menu_config.tab_type == EnumDefine.storeFirst.recommend then
        self.specialRecommendView:RefreshShopBanner(data, self.is_show_double)
    end

    self.product_list_data = data
    if data.firstLabel == EnumDefine.storeFirst.fangCouponRecharge then
        self.recharge_list_view:UpdateListData(data.productList)
        --是否显示首充双倍
        self.is_show_double = false
        for k, v in pairs(data.productList or {}) do
            if v and v.labelType == EnumDefine.productLabel.firstDouble then
                self.is_show_double = true
            end
        end
    elseif data.firstLabel == EnumDefine.storeFirst.skin then
        --当期限定
        if self:IsAnniversaryActivity() == false then
            --造型
            local normal = {}
            local out = {}
            for k, v in pairs(data.productList or {}) do
                v.skinType = EnumDefine.storeFirst.skin
                if v and v.isExchangeLimit then
                    table.insert(out, v)
                else
                    table.insert(normal, v)
                end
            end

            for k, v in pairs(out or {}) do
                table.insert(normal, v)
            end

            local old_skin_type = self.cur_skin_product_type
            self.skin_product_list = normal

            local scroll_to = false
            if self.jump_skin_id == nil then
                self.select_skin_idx = 1
            else
                for k, v in pairs(self.skin_product_list or {}) do
                    if v and v.itemID == self.jump_skin_id then
                        self.select_skin_idx = k
                        break
                    end
                end
                self.jump_skin_id = nil
                scroll_to = true
            end

            self.skin_list_view:UpdateListData(normal)
            if scroll_to == true then
                jump_scroll_skin_idx = self.select_skin_idx
            else
                if old_skin_type ~= data.firstLabel then
                    jump_scroll_skin_idx = 1
                end
            end

            self.cur_skin_product_type = data.firstLabel
            self:RefreshSelectSkin(self.skin_product_list[self.select_skin_idx])
        end

    elseif data.firstLabel == EnumDefine.storeFirst.skinFeatured then
        --时尚精选
        local normal = {}
        local out = {}
        for k, v in pairs(data.productList or {}) do
            v.skinType = EnumDefine.storeFirst.skinFeatured
            if v and v.isExchangeLimit then
                table.insert(out, v)
            else
                table.insert(normal, v)
            end
        end
        for k, v in pairs(out or {}) do
            table.insert(normal, v)
        end
        local old_skin_type = self.cur_skin_product_type
        self.skin_product_list = normal
        local scroll_to = false
        if self.jump_skin_id == nil then
            self.select_skin_idx = 1
        else
            for k, v in pairs(self.skin_product_list or {}) do
                if v and v.itemID == self.jump_skin_id then
                    self.select_skin_idx = k
                    break
                end
            end
            self.jump_skin_id = nil
            scroll_to = true
        end
        self.skin_list_view:UpdateListData(normal)
        if scroll_to == true then
            jump_scroll_skin_idx = self.select_skin_idx
        else
            if old_skin_type ~= data.firstLabel then
                jump_scroll_skin_idx = 1
            end
        end
        self.cur_skin_product_type = data.firstLabel
        self:RefreshSelectSkin(self.skin_product_list[self.select_skin_idx])
    elseif data.firstLabel == EnumDefine.storeFirst.shiningLadder then
        --闪耀天梯
        local normal = {}
        local out = {}
        for k, v in pairs(data.productList or {}) do
            v.skinType = EnumDefine.storeFirst.shiningLadder
            if v and v.isExchangeLimit then
                table.insert(out, v)
            else
                table.insert(normal, v)
            end
        end
        for k, v in pairs(out or {}) do
            table.insert(normal, v)
        end
        local old_skin_type = self.cur_skin_product_type
        self.skin_product_list = normal
        local scroll_to = false
        if self.jump_skin_id == nil then
            self.select_skin_idx = 1
        else
            for k, v in pairs(self.skin_product_list or {}) do
                if v and v.itemID == self.jump_skin_id then
                    self.select_skin_idx = k
                    break
                end
            end
            self.jump_skin_id = nil
            scroll_to = true
        end
        self.skin_list_view:UpdateListData(normal)
        if scroll_to == true then
            jump_scroll_skin_idx = self.select_skin_idx
        else
            if old_skin_type ~= data.firstLabel then
                jump_scroll_skin_idx = 1
            end
        end
        self.cur_skin_product_type = data.firstLabel
        self:RefreshSelectSkin(self.skin_product_list[self.select_skin_idx])
    elseif data.firstLabel == EnumDefine.storeFirst.costumeCouponRecharge then
        --服饰券
        self.shop_list_view:UpdateListData(data.productList)
    elseif data.firstLabel == EnumDefine.storeFirst.giftBag then
        --礼包
        --local normal = {}
        --local out = {}
        --local empty = {};
        --for k,v in pairs(data.productList) do
        --    local giftPacketData = GIFT_PACKET_LIST[self.select_nav_idx];
        --    if giftPacketData == nil or giftPacketData[v.productSKU] == 1 then
        --        if v.itemID == EnumDefine.ItemID.DailyGift  then
        --            table.insert(out,v)
        --        else
        --            if v.exchangeLeft == 0 then
        --                table.insert(empty,v)
        --            else
        --                table.insert(normal,v)
        --            end
        --        end
        --    end
        --end
        --
        --for k,v in pairs(normal) do
        --    table.insert(out,v)
        --end
        --for k,v in pairs(empty) do
        --    table.insert(out,v)
        --end
        --self.shop_list_view:UpdateListData(out)
    elseif data.firstLabel == EnumDefine.storeFirst.lobbyBackGround or data.firstLabel == EnumDefine.storeFirst.galleryBackGround then
        --背景 画廊
        local normal = {}
        local out = {}
        for k, v in pairs(data.productList) do
            if v.isExchangeLimit then
                table.insert(out, v)
            else
                table.insert(normal, v)
            end
        end

        if data.firstLabel == EnumDefine.storeFirst.lobbyBackGround then
            --对标签进行排序
            table.sort(normal,function (a,b)
                local label_a = productLabel_tag_cfg[a.labelType]
                local label_b = productLabel_tag_cfg[b.labelType]
  
                if label_a and label_b == nil then
                    return true
                elseif label_a == nil and label_b then
                    return false
                elseif label_a and label_b then
                    return a.itemID > b.itemID
                else 
                    return a.itemID > b.itemID
                end
            end)
        end

        for k, v in pairs(out) do
            table.insert(normal, v)
        end

        data.productList = normal
        if data.firstLabel == EnumDefine.storeFirst.lobbyBackGround then
            self.bg_list_view:UpdateListData(data.productList)
        else
            self.gallery_list_view:UpdateListData(data.productList)
        end
    else
        --其他商品
        local normal = {}
        local out = {}
        for k, v in pairs(data.productList) do
            if v.isExchangeLimit then
                table.insert(out, v)
            else
                table.insert(normal, v)
            end
        end

        if data.firstLabel == EnumDefine.storeFirst.bgmExchange then
            --对标签进行排序
            table.sort(normal,function (a,b)
                local label_a = productLabel_tag_cfg[a.labelType]
                local label_b = productLabel_tag_cfg[b.labelType]
  
                if label_a and label_b == nil then
                    return true
                elseif label_a == nil and label_b then
                    return false
                elseif label_a and label_b then
                    return a.itemID > b.itemID
                else 
                    return a.itemID > b.itemID
                end
            end)
        end

        for k, v in pairs(out) do
            table.insert(normal, v)
        end
        data.productList = normal
        if data.firstLabel == EnumDefine.storeFirst.draw 
        or data.firstLabel == EnumDefine.storeFirst.fangCouponExchange
        or data.firstLabel == EnumDefine.storeFirst.mahjongStudyExchange
        then
            local show_shop_list = self:FilterShopProduct()
            self.shop_list_view:UpdateListData(show_shop_list)
        else
            self.shop_list_view:UpdateListData(data.productList)
        end
    end

    if data.firstLabel == EnumDefine.storeFirst.owlCoinExchange then
        --猫头鹰币兑换
        self:UpdateRefreshShop(data)
    end

    if data.firstLabel == EnumDefine.storeFirst.fangCouponExchange then
        --刷新下拉选项
        local need_class = {}
        for k, v in pairs(data.productList or {}) do
            local item_cfg = Configuration.item_config[v.itemID]
            need_class[item_cfg.type] = true
        end
        self:RefreshClassFly(need_class, nav_classfly)
    end

    --抽卡兑换
    if data.firstLabel == EnumDefine.storeFirst.draw then
        local need_class = {
            [1000] = true,
            [2000] = true,
            [3000] = true,
            [ItemType.AvatarFrame] = true,
            [ItemType.SpecialEffect] = true,
            [ItemType.Tablecloth] = true,
            [ItemType.RiichiStick] = true,
            [ItemType.CardFace] = true,
            [ItemType.TableEdge] = true,
            [ItemType.Awaken] = true,
            [ItemType.TableHand] = true,
            [ItemType.MingpaiEff] = true,
        }
        self:RefreshClassFly(need_class, nav_classfly_draw)
    end

    --礼包兑换
    --if data.firstLabel == EnumDefine.storeFirst.giftBag then
    --    local need_class = {
    --        [1] = true,
    --        [2] = true,
    --        [3] = true,
    --    }
    --    self:RefreshClassFly(need_class,{[1]=1,[2]=2,[3]=3})
    --end

    --BGM售卖
    if data.firstLabel == EnumDefine.storeFirst.bgmExchange then
        local need_class = {
            [0] = true,
            [ItemType.HallBGM] = true,
            [ItemType.RankBGM] = true,
            [ItemType.LZBGM] = true,
        }
        self:RefreshClassFly(need_class, nav_classfly_bgm)
    end

    local is_back_recommend = false
    local is_reload_menus = false
    local need_select_other_skin_type = false

    --这里检测是否有皮肤
    if data.isExistSkin ~= self.shopModel:GetIsExitSkinTab() or self.shopModel:CheckSkinTypeDiff(data.skinLabels) then
        self.shopModel:SetIsExitSkinTab(data.isExistSkin)
        self.shopModel:SetSkinClassFly(data.skinLabels)
        if data.isExistSkin then
            --有造型
            local cur_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)--当前选中的选项
            local cur_tab_type = cur_config.tab_type
            truely_menu_config = TableUtil.CloneTable(menus_configs)
            truely_menu_config = self:GetCalcMenuConfig(data.skinLabels)
            if cur_tab_type == EnumDefine.storeFirst.skin or cur_tab_type == EnumDefine.storeFirst.skinFeatured then
                --当前选中皮肤
                local has_type = self.shopModel:CheckHasSuchSkinType(cur_tab_type)
                if not has_type then
                    --当前选中的idx 已经消失了，选中其他皮肤页签,全没了再回到推荐
                    local try_select_other_skin_type = cur_tab_type == EnumDefine.storeFirst.skin and EnumDefine.storeFirst.skinFeatured or EnumDefine.storeFirst.skin
                    local can_select = self.shopModel:CheckHasSuchSkinType(try_select_other_skin_type)
                    if can_select then
                        need_select_other_skin_type = try_select_other_skin_type
                        local tab_idx1, tab_idx2 = get_menu_idx_by_type(try_select_other_skin_type)
                        self.select_root_idx = tab_idx1
                        self.select_child_idx = tab_idx2
                    else
                        self.select_root_idx = 1
                        self.select_child_idx = nil
                        is_back_recommend = true
                    end
                else
                    local tab_idx1, tab_idx2 = get_menu_idx_by_type(cur_tab_type)
                    self.select_root_idx = tab_idx1
                    self.select_child_idx = tab_idx2
                end
            else
                local tab_idx1, tab_idx2 = get_menu_idx_by_type(cur_tab_type)
                self.select_root_idx = tab_idx1
                self.select_child_idx = tab_idx2
            end
        else
            local cur_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
            local cur_tab_type = cur_config.tab_type
            truely_menu_config = TableUtil.CloneTable(no_skin_cfg)
            if cur_config and (cur_tab_type == EnumDefine.storeFirst.skin or cur_tab_type == EnumDefine.storeFirst.skinFeatured) then
                --回到推荐
                self.select_root_idx = 1
                self.select_child_idx = nil
                is_back_recommend = true
            else
                local tab_idx1, tab_idx2 = get_menu_idx_by_type(cur_tab_type)
                self.select_root_idx = tab_idx1
                self.select_child_idx = tab_idx2
            end
        end
        is_reload_menus = true
    end

    if self.isShow95Discount == true and CommonHelper.Is95Discount() == false then
        is_reload_menus = true
        self.isShow95Discount = false;
        -- self:RefreshRollText();
    end

    --重新加载menus
    if is_reload_menus then
        self.menu_list_view:UpdateListData(truely_menu_config)
    end

    --重新回到推荐页面
    if is_back_recommend then
        self:SetSelectMenu(EnumDefine.storeFirst.recommend)
    elseif need_select_other_skin_type then

        self:SetSelectMenu(need_select_other_skin_type)
    else
        if menu_config.tab_type == data.firstLabel then
            self.delayTable:Append(function()
                self:ActiveEleNode(data.firstLabel, jump_scroll_skin_idx)
            end, 0, 1)
        end
    end
end

function M:GetCalcMenuConfig(skinLabels)
    local skin_class_cfg = {}
    --不确定是有哪一个标签
    local idx = get_menu_root_idx_by_type(EnumDefine.storeFirst.modelingShop)
    local cfgs = menus_configs[idx]
    for _, v in pairs(cfgs.children or {}) do
        for _, skin_type in pairs(skinLabels or {}) do
            if v.tab_type == skin_type then
                table.insert(skin_class_cfg, v)
            end
        end
    end
    truely_menu_config[idx].children = TableUtil.CloneTable(skin_class_cfg) --最终需要显示的皮肤分类
    return truely_menu_config
end

function M:RefreshShopBanner(data)
    --海报
    local list = self.shopBannerEvent:GenShowBanner(self.is_show_double, data)
    if #self.poster_list ~= #list then
        self.poster_list = list
        self.banner_count = #list
        self:UpdatePageDots(#list)
        self:StopBannerTimer()
        self:UpdateBannerRes(self.banner_idx)
        self.change_banner_timer = self.timerTable:Append(self.OnChangeBanner, 5, -1, self, true)
    end
end

--激活节点 防止闪烁 !~
function M:ActiveEleNode(firstLabel, jump_scroll_skin_idx)
    --log("ActiveEleNode: %s _ %s")
    local uiElemsBinder = self.uiElemsBinder
    if firstLabel == EnumDefine.storeFirst.skin then
        --当期限定 
        if self:IsAnniversaryActivity() == false then
            if #self.skin_product_list > 0 then
                uiElemsBinder.skinNode:SetActive(true)
                if jump_scroll_skin_idx then
                    self.skin_list_view:ScrollTo(jump_scroll_skin_idx)
                end
            end
        else
            uiElemsBinder.skinThemeNode:SetActive(true)
        end
    elseif firstLabel == EnumDefine.storeFirst.skinFeatured then
        --时尚精选
        uiElemsBinder.skinNode:SetActive(true)
        if jump_scroll_skin_idx then
            self.skin_list_view:ScrollTo(jump_scroll_skin_idx)
        end
    elseif firstLabel == EnumDefine.storeFirst.shiningLadder then
        --闪耀天梯
        uiElemsBinder.skinNode:SetActive(true)
        if jump_scroll_skin_idx then
            self.skin_list_view:ScrollTo(jump_scroll_skin_idx)
        end
    elseif firstLabel == EnumDefine.storeFirst.fangCouponRecharge then
        --一番劵
        uiElemsBinder.rechargeNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.fangCouponExchange then
        --一番劵兑换
        uiElemsBinder.shopNode:SetActive(true)
        uiElemsBinder.classFlyNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.owlCoin then
        --猫头鹰币
        uiElemsBinder.shopNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.giftBag then
        --礼包
        --uiElemsBinder.shopNode:SetActive(true)
        --uiElemsBinder.classFlyNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.owlCoinExchange then
        --猫头鹰币兑换
        uiElemsBinder.shopNode:SetActive(true)
        uiElemsBinder.refreshNode:SetActive(true)

    elseif firstLabel == EnumDefine.storeFirst.mahjongStudyExchange then
        --智雀学院兑换
        uiElemsBinder.shopNode:SetActive(true)         
    elseif firstLabel == EnumDefine.storeFirst.stampExchange then
        --印章
        uiElemsBinder.shopNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.pointsShopExchange then
        --积分商城 
        uiElemsBinder.integralNode:SetActive(true)
        uiElemsBinder.shopNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.costumeCouponRecharge then
        --服饰券
        uiElemsBinder.shopNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.sundryExchange then
        --杂货铺
        uiElemsBinder.shopNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.draw then
        uiElemsBinder.classFlyNode:SetActive(true)
        uiElemsBinder.shopNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.bgmExchange then
        --bgm售卖
        uiElemsBinder.classFlyNode:SetActive(true)
        uiElemsBinder.shopNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.lobbyBackGround then
        uiElemsBinder.bgSaleNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.galleryBackGround then
        uiElemsBinder.galleryNode:SetActive(true)
    elseif firstLabel == EnumDefine.storeFirst.clickEff or firstLabel == EnumDefine.storeFirst.mingPaiEff then
        uiElemsBinder.shopNode:SetActive(true)
    end
    if uiElemsBinder.shopNode.activeSelf then
        self.shop_list_view:ScrollTo(1)
    end
end

function M:OnRefreshSundry(data)
    local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
    if menu_config.tab_type == EnumDefine.storeFirst.owlCoinExchange then
        self.product_list_data = data
        self.shop_list_view:UpdateListData(data.productList)
    end
    self:UpdateRefreshShop(data)
end

function M:OnBuyProduct(data, req_data)
    if UIHelper.IsViewShow(UIViewDef.MoneyBanking) then
        return  --防止货币银行购买的物品回调到这里
    end
    --是否购买皮肤
    local skin_product = nil
    if self.skin_product_list ~= nil then
        for _, product in ipairs(self.skin_product_list) do
            if product.productID == req_data.productID then
                skin_product = product
                break
            end
        end
    end
    if skin_product ~= nil then
        CommonHelper.ShowReward({ [1] = { category = EnumDefine.Category.Skin, itemID = skin_product.itemID, num = 1 } })
    else
        if data ~= nil and #data > 0 and req_data.isFromPack ~= true then
            CommonHelper.ShowReward(data)
        end
    end

    --需要刷新下界面
    local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
    if menu_config ~= nil then
        --是否是积分商城，积分商城有额外tab
        local params2 = 0
        if menu_config.tab_type == EnumDefine.storeFirst.pointsShopExchange then
            if self.select_tab_idx == 1 then
                params2 = EnumDefine.storeSecond.equip
            else
                params2 = EnumDefine.storeSecond.giftBag
            end
        end
        if menu_config.tab_type and menu_config.tab_type < 100 then
            self.shopModel:getProductList(menu_config.tab_type, params2, true)
        end
    end

    --装扮类之间装扮上  2025.6.5 干掉
    --[[if self.product_list_data ~= nil then
        for _, product in ipairs(self.product_list_data.productList) do
            if product.productID == req_data.productID then
                if product.secondLabel ~= EnumDefine.storeSecond.role then
                    local item_cfg_item = Configuration.item_config[product.itemID]
                    if item_cfg_item ~= nil then
                        if item_cfg_item.type == EnumDefine.ItemType.AvatarFrame then
                            local isRadom = self:CheckItemTypeIsRadom(product.itemID)
                            if not isRadom then
                                local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
                                playerModel:equipAvatarFrame(product.itemID)
                            end
                        elseif item_cfg_item.type == EnumDefine.ItemType.PersonalHead then
                            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
                            playerModel:updateHead(product.itemID)
                        elseif CommonHelper.IsEquip(item_cfg_item.type) and item_cfg_item.type ~= EnumDefine.ItemType.SceneEffect then
                            local isRadom = self:CheckItemTypeIsRadom(product.itemID)
                            if not isRadom then
                                local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
                                bagpackModel:equipItem(product.itemID)
                            end
                        end
                        break
                    end
                end
            end
        end
    end]]
end


function M:CheckItemTypeIsRadom(itemId)
    local item_cfg = Configuration.item_config[itemId]
    if item_cfg == nil then
        return false
    end
    local item_type = item_cfg.type
    local equipInfo = self.bagpackModel:GetEquipInfo(item_type)
    return equipInfo and equipInfo.IsRand or false
end

function M:OnPayCallback()
    --刷新礼包信息
    local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
    if menu_config.tab_type == EnumDefine.storeFirst.fangCouponRecharge then
        --刷新下双倍信息
        self.shopModel:getProductList(EnumDefine.storeFirst.fangCouponRecharge, 0, true)
    elseif menu_config.tab_type == EnumDefine.storeFirst.giftBag then
        self.shopModel:getProductList(EnumDefine.storeFirst.giftBag, 0, true)
    elseif menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge then
        self.shopModel:getProductList(EnumDefine.storeFirst.costumeCouponRecharge, 0, true)
    elseif menu_config.tab_type == EnumDefine.storeFirst.skinFeatured then
        self.shopModel:getProductList(EnumDefine.storeFirst.skinFeatured, 0, true)
    end
end

function M:OnIAPInitResult(result)
    if result then
        self:UpdateIAPProduct()
    end
end

--[[
    根据iap返回的信息填充商品价格
]]
function M:UpdateIAPProduct()
    if not self.payModel:IsIAPInit() then
        return
    end
    local menu_config = get_menu_config_by_idx(self.select_root_idx)
    if menu_config.tab_type == EnumDefine.storeFirst.fangCouponRecharge and self.product_list_data then
        self.recharge_list_view:UpdateListData(self.product_list_data.productList)
    end
end

function M:UpdateRefreshShop(data)
    --刷新次数
    local refreshBinder = self.refreshBinder
    local _, h, m, s = get_time_step(data.leftTime)
    local time_desc = string.format(i18NStr.SHOP_RF_TIME_DES, h, m, s)
    refreshBinder.refreshCountDown.text = string.format("%s <color=#439fd4>%s</color>", i18NStr.SHOP_REFRESH_NAME, time_desc)
    refreshBinder.refreshTimes.text = string.format("%s <color=#439fd4>%s</color>", i18NStr.SHOP_REFRESH_TIME_NAME, data.leftFreeTimes)
    if data.leftFreeTimes ~= 0 then
        refreshBinder.icon.gameObject:SetActive(false)
        refreshBinder.refreshCost.gameObject:SetActive(false)
        refreshBinder.refreshBtn:SetState(EnumDefine.ButtonState.Normal)
    elseif data.refreshItemID == 0 then
        --置灰
        refreshBinder.icon.gameObject:SetActive(false)
        refreshBinder.refreshCost.gameObject:SetActive(false)
        refreshBinder.refreshBtn:SetState(EnumDefine.ButtonState.Gray)
    else
        refreshBinder.icon.gameObject:SetActive(true)
        refreshBinder.refreshCost.gameObject:SetActive(true)
        refreshBinder.refreshCost.text = string.format("%s", data.refreshItemNum)
        refreshBinder.icon.sprite = UIHelper.LoadCostIcon(data.refreshItemID, self.uiResLoaderCmptCache)
        local cur_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(data.refreshItemID)
        if cur_item_num < data.refreshItemNum then
            refreshBinder.refreshBtn:SetState(EnumDefine.ButtonState.Gray)
            --置灰
        else
            refreshBinder.refreshBtn:SetState(EnumDefine.ButtonState.Normal)
            -- 正常
        end
    end
    self:ReStartCountDown(data.leftTime)
    refreshBinder.icon:SetNativeSize()
end

--实时刷新时间
function M:ReStartCountDown(leftTime)

    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end

    self.refresh_left_time = leftTime
    if self.refresh_left_time <= 0 then
        return
    end

    self.count_down_timer = self.delayTable:Append(function()
        self.refresh_left_time = self.refresh_left_time - 1
        if self.refresh_left_time <= 0 then
            self.count_down_timer:Stop()
            self.count_down_timer = nil
            --请求一次数据
            local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
            if menu_config.tab_type == EnumDefine.storeFirst.owlCoinExchange then
                self.shopModel:getProductList(EnumDefine.storeFirst.owlCoinExchange, 0, true)
            end
        else
            local _, h, m, s = get_time_step(self.refresh_left_time)
            local time_desc = string.format(i18NStr.SHOP_RF_TIME_DES, h, m, s)
            self.refreshBinder.refreshCountDown.text = string.format("%s <color=#439fd4>%s</color>", i18NStr.SHOP_REFRESH_NAME, time_desc)
        end
    end, 1, -1)
end

function M:OnPcPaySuccess()
    if CommonHelper.IsOtherPay() then
        self.shopModel:getProductList(EnumDefine.storeFirst.fangCouponRecharge, 0, true)
        --刷新礼包信息
        local menu_config = get_menu_config_by_idx(self.select_root_idx, self.select_child_idx)
        if menu_config.tab_type == EnumDefine.storeFirst.giftBag then
            self.shopModel:getProductList(EnumDefine.storeFirst.giftBag, 0, true)
        elseif menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge then
            self.shopModel:getProductList(EnumDefine.storeFirst.costumeCouponRecharge, 0, true)
        elseif menu_config.tab_type == EnumDefine.storeFirst.skinFeatured then
            self.shopModel:getProductList(EnumDefine.storeFirst.skinFeatured, 0, true)
        end
    end
end

function M:OnUserItemList()

end

function M:OnGetExchangeRate(data, req_data)
    if CommonHelper.IsOtherPay() then
        local menu_config = get_menu_config_by_idx(self.select_root_idx)
        if menu_config.tab_type == EnumDefine.storeFirst.fangCouponRecharge or menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge then
            return
        end
        self.shop_list_view:ReloadDatas()
        self.bg_list_view:ReloadDatas()
        self.gallery_list_view:ReloadDatas()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.SHOP_SYS_TIT
    self.refreshBinder.refreshTxt.text = i18NStr.SHOP_REFRESH_BTN_NAME
    self.skinBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
    self.skinBinder.previewSkillTxt.text = i18NStr.CHARACTER_ANIMATION
    self.skinBinder.roleInfoTxt.text = i18NStr.CHARACTER_DETAIL
    uiElemsBinder.koreanRuleText.text = i18NStr.STOVE_REFUND_STATEMENT_BUTTON
    local tab_nammes = {
        i18NStr.TOURNAMENT_SHOP_TAB_2,
        i18NStr.TOURNAMENT_SHOP_TAB_1
    }

    self.tournament_tab:UpdateName(tab_nammes)

    local shopBinder = self.shopBinder
    local shopItem = CommonHelper.GetUIElemBinder(shopBinder.shopItem)
    LocalizationUtil.UpdateUILanguage(shopItem)
    local giftBagItem = CommonHelper.GetUIElemBinder(self.giftBagBinder.giftBagItemObj)
    LocalizationUtil.UpdateUILanguage(giftBagItem)
    local rechargeBinder = self.rechargeBinder
    local reItem = CommonHelper.GetUIElemBinder(rechargeBinder.rechangeItem)
    LocalizationUtil.UpdateUILanguage(reItem)
    LocalizationUtil.UpdateUILanguage(self.recommendBinder)
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.skinThemeBinder)
    self.skinThemeBinder.titleText.text = DateUtil.TransLocalTimeByStr(i18NStr.Anniversary_Shop_Skin_Title2)
end

return M
