--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/13 15:26:21
    Comment: 抽卡界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"

local M = class(UIViewBase)
local TimerTable = require "Common/TimerTable"
local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}
--这个配置 idx 需要和界面tabs 变量idx 对应
local draw_tab_config = {

    [1] = {
        pool_type = EnumDefine.CardPoolType.CommonGril,
        name = "DRAW_POOL_9",
        limit_name = "",
        tab_sprite = "card_cebianlan",
        roles = {10014,10009,10013,10010},
        root = "normalRoot",
        display = true,
        des_title = "DRAW_NEW_FEMALE_CONTENT_TITLE",
    },
    [2] = {

        pool_type = EnumDefine.CardPoolType.CommonMale,
        name = "DRAW_POOL_8",
        limit_name = "",
        tab_sprite = "card_frame__tab_huji",
        roles = {20001,20003,20002},
        root = "boyRoot",
        display = true,
        des_title = "DRAW_NEW_MALE_CONTENT_TITLE",
    },
    [3] = {
        pool_type = EnumDefine.CardPoolType.NewbePool,
        name = "DRAW_POOL_13",
        limit_name = "",
        tab_sprite = "card_frame_bg",
        roles = {10006,10004,10003,10005},
        root = "newPoolRoot",
        display = true,
        des_title = "DRAW_NEW_RECOMMENDED_CONTENT_TITLE",
    },
    --[[[4] = {
        pool_type = EnumDefine.CardPoolType.ShirahaAsukaNew,
        name = "DRAW_POOL_7",
        limit_name = "",
        tab_sprite = "general_frame_tab_glorious",
        display_animation = "Special_Role10013",
        cacheKey = "shirahaAsukaNew_card_pool_val",
        roles = {10013},
        root = "shirahaRoot",
        display = true,
        des_title = "DRAW_NEW_WUCHIDA_CONTENT_TITLE",
        dis_top = true,
        roleOutRate = {  --角色出率
            [10013] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
            [13021] = "DRAW_NEW_CONTENT_DECOR_UP",
        },
    },]]
    --[[[5] = {
        pool_type = EnumDefine.CardPoolType.JanMaru,
        name = "DRAW_POOL_19",
        limit_name = "",
        tab_sprite = "general_frame_tab_maru",
        roles = {20001},
        root = "janMaruRoot",
        display = true,
        des_title = "DRAW_NEW_MARU_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [20001] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
    },]]
    [4] = {
        -- 小倉奏卡池
        pool_type = EnumDefine.CardPoolType.KokuraKanade,
        name = "DRAW_POOL_20",
        limit_name = "",
        tab_sprite = "card_kk_cebianlan",
        roles = {10021},
        root = "kanadeRoot",
        display = true,
        dis_top = true,
        display_animation = "KanadeRoot_Special",
        cacheKey = "kokurakanade_card_pool_val",
        des_title = "DRAW_NEW_KOKURA_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10021] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
           [13029] = "DRAW_NEW_CONTENT_DECOR_UP"
        },
    },
    --[[[7] = {
        -- 
        pool_type = EnumDefine.CardPoolType.SaekoAndRenshin,
        name = "DRAW_POOL_21",
        limit_name = "",
        tab_sprite = "card_kuangbiao_cebianlan",
        roles = {10004,10005},
        root = "saekoAndRenshinRoot",
        display = true,
        des_title = "DRAW_NEW_RACING_DRIVE_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10005] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10004] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
    },]]
    --[[[8] = {
        -- 
        pool_type = EnumDefine.CardPoolType.LycorisRecoil,
        name = "DRAW_POOL_22",
        limit_name = "DRAW_LIMIT_TIP_3",
        tab_sprite = "card_liandong_cebianlan",
        roles = {10019,10018,10017,10020},
        root = "lycoriRoot",
        display = true,
        display_animation = "LycoriRoot_Special",
        cacheKey = "lycori_card_pool_val",
        des_title = "DRAW_NEW_LYCORECO_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10017] = "DRAW_NEW_CONTENT_ROLE_UP5",
            [10018] = "DRAW_NEW_CONTENT_ROLE_UP5",
            [10019] = "DRAW_NEW_CONTENT_ROLE_UP5",
            [10020] = "DRAW_NEW_CONTENT_ROLE_UP5",
        },
        goodsOutRate = {
            [13028] = "DRAW_NEW_CONTENT_DECOR_UP3",
            [16016] = "DRAW_NEW_CONTENT_DECOR_UP3",
            [17002] = "DRAW_NEW_CONTENT_DECOR_UP3",
         },
         aim_time = 5, --动画时长
    },]]
    --[[[9] = {
        -- 
        pool_type = EnumDefine.CardPoolType.MichiyukiAndShiotsuki,
        name = "DRAW_POOL_23",
        limit_name = "",
        tab_sprite = "general_frame_tab_glorious",
        roles = {10014,10006},
        root = "michiyukiAndShiotsukiRoot",
        display = true,
        des_title = "DRAW_NEW_SAKURA_RESPLENDENCE_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10014] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10006] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13024] = "DRAW_NEW_CONTENT_DECOR_UP2",
        },
    },]]
    --[[[10] = {  --爱丽丝&梅尼亚
        -- 
        pool_type = EnumDefine.CardPoolType.AliceAndMenia,
        name = "DRAW_POOL_24",
        limit_name = "",
        tab_sprite = "card_fuguangjianying_cebianlan",
        roles = {10011,10010},
        root = "aliceAndMeniaRoot",
        display = true,
        des_title = "DRAW_NEW_POOL_24_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10010] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10011] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13018] = "DRAW_NEW_CONTENT_DECOR_UP2",
            [13019] = "DRAW_NEW_CONTENT_DECOR_UP2",
        },
    },]]
    [5] = {
        -- 不破真昼
        pool_type = EnumDefine.CardPoolType.FuwaMahiru,
        name = "DRAW_POOL_25",
        limit_name = "",
        tab_sprite = "card_kk_cebianlan",
        roles = {10022},
        root = "fuwaMahiruRoot",
        display = true,
        dis_top = true,
        display_animation = "FuwaMahiruRoot_Special",
        cacheKey = "FuwaMahiru_card_pool_val",
        des_title = "DRAW_NEW_POOL_25_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10022] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
            [13035] = "DRAW_NEW_CONTENT_DECOR_UP"
        },
    },
    --[[[12] = {
        -- 夏海复刻
        pool_type = EnumDefine.CardPoolType.NatsuumiAndSaotome2,
        name = "DRAW_POOL_26",
        limit_name = "",
        tab_sprite = "card_kk_cebianlan",
        roles = {10009,10007},
        root = "drawNatsuumiAndSaotome2Root",
        display = true,
        dis_top = true,
        display_animation = "drawNatsuumiAndSaotome2Root_Special",
        cacheKey = "NatsuumiAndSaotome2Root_card_pool_val",
        des_title = "DRAW_NEW_POOL_26_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10007] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10009] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13011] = "DRAW_NEW_CONTENT_DECOR_UP2",
            [13014] = "DRAW_NEW_CONTENT_DECOR_UP2"
        },
    },]]
    --[[[13] = {
        pool_type = EnumDefine.CardPoolType.NaoYaPool,
        name = "DRAW_POOL_16",
        limit_name = "",
        tab_sprite = "general_frame_tab_glorious",
        roles = {20003},
        root = "naoYaRoot",
        display = true,
        des_title = "DRAW_NEW_SAOTAOME_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [20003] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
            [13015] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },]]
    [6] = {
        pool_type = EnumDefine.CardPoolType.HujiNew,
        name = "DRAW_POOL_6",
        limit_name = "",
        tab_sprite = "card_buerzhentan_cebianlan",
        roles = {20004},
        root = "hujiRoot",
        display = true,
        des_title = "DRAW_NEW_POOL_6_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [20004] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
            [13022] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },
    [7] = {
        pool_type = EnumDefine.CardPoolType.YurikaNew,
        name = "DRAW_POOL_27",
        limit_name = "",
        tab_sprite = "card_yadiannafuke_cebianlan",
        roles = {10008},
        root = "yurikaRoot",
        display = true,
        des_title = "DRAW_NEW_POOL_27_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10008] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
            [13012] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },
    [8] = {  --立花薰卡池
        --
        pool_type = EnumDefine.CardPoolType.Tach,
        name = "DRAW_POOL_29",
        limit_name = "",
        tab_sprite = "general_frame_tab_Tachibana",
        roles = {20005},
        root = "tachRoot",
        display = true,
        dis_top = true,
        display_animation = "TachRoot_Special",
        cacheKey = "Tach_card_pool_val",
        des_title = "DRAW_NEW_POOL_29_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [20005] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
            [13037] = "DRAW_NEW_CONTENT_DECOR_UP",
        },
    },
    [9] = {  --犬饲阳菜卡池
        --
        pool_type = EnumDefine.CardPoolType.YangCai,
        name = "DRAW_POOL_28",
        limit_name = "",
        tab_sprite = "card_yangcai_cebianlan",
        roles = {10023},
        root = "yangCaiRoot",
        cacheKey = "YangCai_card_pool_val",
        display = true,
        dis_top = true,
        display_animation = "YangCaiRoot_Special",
        des_title = "DRAW_NEW_POOL_28_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10023] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
        goodsOutRate = {
            [13036] = "DRAW_NEW_CONTENT_DECOR_UP",
        },
    },
    [10] = {  --东方
        pool_type = EnumDefine.CardPoolType.TohoNagi,
        name = "DRAW_POOL_12",
        limit_name = "",
        tab_sprite = "card_frame_tab_tohoNew",
        rate_desc = "DRAW_NEW_IGARASHI",
        roles = {10003},
        root = "tohoRoot",
        cacheKey = "draw_toho_am_play",
        display = true,
        des_title = "DRAW_NEW_TOHO_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10003] = "DRAW_NEW_CONTENT_ROLE_UP2",
        },
    },
    [11] = {
        pool_type = EnumDefine.CardPoolType.MichiyukiAndIkuko,
        name = "DRAW_POOL_14",
        limit_name = "",
        tab_sprite = "card_frame_tab_summer",
        rate_desc = "DRAW_NEW_IGARASHI",
        roles = {10014,10015},
        root = "michiyukiAndIkukoRoot",
        display = true,
        des_title = "DRAW_NEW_AKABANE_SAOTOME_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10014] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10015] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13024] = "DRAW_NEW_CONTENT_DECOR_UP2",
            [13025] = "DRAW_NEW_CONTENT_DECOR_UP2"
        }
    },
    [12] = {
        pool_type = EnumDefine.CardPoolType.AuRoRa,
        name = "DRAW_POOL_1",
        limit_name = "DRAW_LIMIT_TIP_1",
        tab_sprite = "general_frame_tab_1",
        roles = {10012},
        root = "limitRoot",
        des_title = "DRAW_NEW_AURORA_CONTENT_TITLE",
        display = true,
        roleOutRate = {  --角色出率
            [10012] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13020] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },
    [13] = {
        pool_type = EnumDefine.CardPoolType.Enomiya,
        name = "DRAW_POOL_18",
        limit_name = "DRAW_LIMIT_TIP_1",
        tab_sprite = "card_frame_tab_15fuke",
        display_animation = "EnomiyaMioRoot_Special_Into",
        cacheKey = "enomiya_card_pool_val",
        roles = {10016},
        root = "enomiyaMioRoot",
        display = true,
        des_title = "DRAW_NEW_ENOMIYA_CONTENT_TITLE",
        dis_top = true,
        roleOutRate = {  --角色出率
            [10016] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13026] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },
    [14] = {
        pool_type = EnumDefine.CardPoolType.YuZhu,
        name = "DRAW_POOL_30",
        limit_name = "DRAW_LIMIT_TIP_2",
        tab_sprite = "card_yuzhu_cebianlan",
        display_animation = "YuzhuRoot_Special",
        cacheKey = "yuZhu_card_pool_val",
        roles = {10024,10024,10024},
        root = "yuzhuRoot",
        display = true,
        des_title = "DRAW_NEW_POOL_30_CONTENT_TITLE",
        dis_top = true,
        roleOutRate = {  --角色出率
            [10024] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13038] = "DRAW_NEW_CONTENT_DECOR_UP2",
            [26005] = "DRAW_NEW_CONTENT_DECOR_UP2",
        }
    },
    [15] = {
        pool_type = EnumDefine.CardPoolType.TransPool1,
        name = "DRAW_POOL_31",
        limit_name = "",
        tab_sprite = "card_transPool",
        roles = {10022,10021,10010},
        root = "transPool1Root",
        display = true,
        des_title = "DRAW_NEW_POOL_31_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10010] = "DRAW_NEW_CONTENT_ROLE_UP4",
            [10021] = "DRAW_NEW_CONTENT_ROLE_UP4",
            [10022] = "DRAW_NEW_CONTENT_ROLE_UP4",
        },
        goodsOutRate = {
            [13018] = "DRAW_NEW_CONTENT_DECOR_UP4",
            [13029] = "DRAW_NEW_CONTENT_DECOR_UP4",
            [13036] = "DRAW_NEW_CONTENT_DECOR_UP4",
        }
    },
    [16] = {
        pool_type = EnumDefine.CardPoolType.TransPool2,
        name = "DRAW_POOL_31",
        limit_name = "",
        tab_sprite = "card_transPool",
        roles = {10013,10004},
        root = "transPool2Root",
        display = true,
        des_title = "DRAW_NEW_POOL_31_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10004] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10013] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13021] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },
    [17] = {
        pool_type = EnumDefine.CardPoolType.TransPool3,
        name = "DRAW_POOL_31",
        limit_name = "",
        tab_sprite = "card_transPool",
        roles = {10009,10005},
        root = "transPool3Root",
        display = true,
        des_title = "DRAW_NEW_POOL_31_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10005] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10009] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13014] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },
    [18] = {
        pool_type = EnumDefine.CardPoolType.TransPool4,
        name = "DRAW_POOL_31",
        limit_name = "",
        tab_sprite = "card_transPool",
        roles = {10014,10011},
        root = "transPool4Root",
        display = true,
        des_title = "DRAW_NEW_POOL_31_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10011] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10014] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13019] = "DRAW_NEW_CONTENT_DECOR_UP2",
            [13024] = "DRAW_NEW_CONTENT_DECOR_UP2",
        }
    },
    [19] = {
        pool_type = EnumDefine.CardPoolType.TransPool5,
        name = "DRAW_POOL_31",
        limit_name = "",
        tab_sprite = "card_transPool",
        roles = {10006,10015},
        root = "transPool5Root",
        display = true,
        des_title = "DRAW_NEW_POOL_31_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10006] = "DRAW_NEW_CONTENT_ROLE_UP3",
            [10015] = "DRAW_NEW_CONTENT_ROLE_UP3",
        },
        goodsOutRate = {
            [13025] = "DRAW_NEW_CONTENT_DECOR_UP",
        }
    },
    [20] = {
        pool_type = EnumDefine.CardPoolType.MoPool,
        name = "DRAW_POOL_32",
        limit_name = "DRAW_LIMIT_TIP_3",
        tab_sprite = "left_cebianlan",
        display_animation = "MoRoot_Special",
        cacheKey = "mo_card_pool_val",
        roles = {10026,10028,10025,10027},
        root = "moRoot",
        display = true,
        aim_time = 8.4,
        des_title = "DRAW_NEW_POOL_32_CONTENT_TITLE",
        roleOutRate = {  --角色出率
            [10025] = "DRAW_NEW_CONTENT_ROLE_UP5",
            [10026] = "DRAW_NEW_CONTENT_ROLE_UP5",
            [10027] = "DRAW_NEW_CONTENT_ROLE_UP5",
            [10028] = "DRAW_NEW_CONTENT_ROLE_UP5",
        },
        goodsOutRate = {
            [13039] = "DRAW_NEW_CONTENT_DECOR_UP2",
            [16018] = "DRAW_NEW_CONTENT_DECOR_UP2",
        }
    },
    --小心有坑：(DragContainer用来接收拖动事件)
    --新加卡池需要注意：eiElemsBinder需要绑定bg (img组件)
    --立绘或者Spine raycastTarget 需要关闭
}

Configuration.draw_pool_config  = draw_tab_config

local get_idx_by_pool_type= function(pool_type)
    for k,v in pairs(draw_tab_config or {}) do
        if v and v.pool_type == pool_type then
            return k
        end
    end
end

local get_draw_pool_cfg_by_type = function(pool_type)
    for k,cfg in pairs(draw_tab_config or {}) do
        if cfg and cfg.pool_type == pool_type then
            return cfg
        end
    end
end

local get_time_step = function(nTime)
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s
end

function M:ctor()
end

function M:OnInit(viewGo)

    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.limitBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.limitRoot)
    self.enomiyaBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.enomiyaMioRoot)
    self.draw_tab = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    --self.shirahaBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.shirahaRoot)
    self.yuzhuBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.yuzhuRoot)
    self.kokuradeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.kanadeRoot)
    self.fuwaMahiruBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.fuwaMahiruRoot)
    self.yangCaiBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.yangCaiRoot)
    self.tachBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.tachRoot)
    self.moBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.moRoot)

    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.is_refresh_done = false  --是否刷新完成
    self.cur_setting_model = 0  --当前设定的形态
    self.cur_enomiya_display = 1 --黄昏还是黑夜
    self.cur_yuzhu_display = 1 --钰烛的形态
    self.cur_select_pool_type = nil --一进来是不知道要选哪一个的，因为最新的会在最上面
    self.count_down_timer = nil 
    self.count_down_timer_list = {} -- 定时器s
    self.limit_pool_time_list = {} -- 所剩时间集合
    self.pre_root_name = nil --上一次打开的root 
    self.anim_role_timer = nil
    self.meterial_timer = nil
    self.mo_cur_show_type = 1
    
    local hujiEle = CommonHelper.GetUIElemBinder(uiElemsBinder.hujiRoot)
    hujiEle.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.UIBg, "card_buerzhentan_bj")
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topCurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.rTPanel)
    self.topCurrencyView.position = EnumDefine.TopCurrencyPos.Draw
end

function M:OnShow(is_show_review,is_open_exchange,jump_pool_type)
    self.roleAudioTable = TimerTable.new()
    self.timerTable = TimerTable.new()
    self.showTable = TimerTable.new()
    self.shopModel:getDraw()
    self.topCurrencyView:Show()

    if self.shopModel:GetIsYuzhu() then
        self.shopModel:SetIsYuzhu(false)
        csharp.PlayerPrefs.SetInt("yuZhu_card_pool_val",0)
    end

    if self.shopModel:GetIsMo() then
        self.shopModel:SetIsMo(false)
        --csharp.PlayerPrefs.SetInt("mo_card_pool_val",0)
    end

    if self.shopModel:GetIsReplayEmo() then
        self.shopModel:SetIsReplayEmo(false)
        csharp.PlayerPrefs.SetInt("enomiya_card_pool_val",0)
    end
    if self.shopModel:GetIsReplayAsukaNew() then
        self.shopModel:SetIsReplayAsukaNew(false)
        csharp.PlayerPrefs.SetInt("shirahaAsukaNew_card_pool_val",0)
    end
    if self.shopModel:GetIsReplayBuPo() then
        self.shopModel:SetIsReplayBuPo(false)
        csharp.PlayerPrefs.SetInt("FuwaMahiru_card_pool_val",0)
    end
    if self.shopModel:GetIsYangCaiPool() then
        self.shopModel:SetIsYangCaiPool(false)
        csharp.PlayerPrefs.SetInt("YangCai_card_pool_val",0)
    end
    if self.shopModel:GetIsTachPool() then
        self.shopModel:SetIsTachPool(false)
        csharp.PlayerPrefs.SetInt("Tach_card_pool_val",0)
    end
    if not self.shopModel:GetIsRelay(EnumDefine.CardPoolType.KokuraKanade) then
        self.shopModel:SetIsReplay(EnumDefine.CardPoolType.KokuraKanade,true)
        csharp.PlayerPrefs.SetInt("kokurakanade_card_pool_val",0)
    end

    --抽卡結果界面過來的
    if is_show_review then
        CommonHelper.OpenReview()
    end

    if is_open_exchange then
        self:OnClickExchange()
    end

    ---进来如果没有缓存数据是不知道要显示哪一个tab的，最新的在第一个
    local tab_idx = #draw_tab_config 
    if jump_pool_type then
        self.cur_select_pool_type = jump_pool_type
        tab_idx = get_idx_by_pool_type(jump_pool_type)
    end

    --存在缓存
    local pool_list = self.shopModel:GetPoolList() 
    if pool_list and pool_list[1] and jump_pool_type == nil then
        --默认选第一个
        local last_draw_pool = self.shopModel:GetLastDrawPool()
        if last_draw_pool then
            self.cur_select_pool_type = last_draw_pool
        else
            self.cur_select_pool_type = pool_list[1].pool
        end
        tab_idx = get_idx_by_pool_type(self.cur_select_pool_type)
    end

    ---引导（必选常驻卡池）
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        SoundManager.StopBgMusic()
        self.cur_select_pool_type = EnumDefine.CardPoolType.CommonGril
        tab_idx = get_idx_by_pool_type(self.cur_select_pool_type)
    end

    --刷新tab
    self:SortTabs()
    self:RefreshTabShow()

    if self.cur_select_pool_type then
        self.draw_tab:SetSelect(tab_idx)
        self:OnTabChange(tab_idx)
    end

    --这是一个很奇葩的表现
    self.shopModel:SetAchCanPop(true)

    --当前选中的卡池，是否需要切换角色形态
    --根据时间刷新形态
    self.cur_setting_model = self:GetAnniversaryRoleModel()
    self:RefreshMultModelPoster(true)
    -- self:RefreshEmoDisplay()
end

function M:OnRefresh(is_show_review,is_open_exchange,jump_pool_type)
    self.topCurrencyView:RefreshDrawTip()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exchangeBtn, self.OnClickExchange)
    UITools.AddSelfClickHandle(self, uiElemsBinder.detailBtn, self.OnClickDetailBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.oneDrawBtn, self.OnClickOneDrawBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tenDrawBtn, self.OnClickTenDrawBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skinJumpBtn, self.OnClickSkinJumpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)

   --抽卡劵按钮
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local skip_type = shopModel:GetSkipCardEffect()
    UIToggleComp.new(uiElemsBinder.skipToggle, skip_type, nil, function(is_select,idx)
        self:OnClickSkipEffectToggle(is_select,idx)
    end,self)

    --周年庆卡池
    local limitBinder = self.limitBinder
    if limitBinder then
        UITools.AddSelfClickHandle(self,limitBinder.switchModelBtn,self.OnClickSwitchModel)
    end
    --
    local enomiyaBinder = self.enomiyaBinder
    if enomiyaBinder then
        UITools.AddSelfClickHandle(self,enomiyaBinder.switchBtn,self.OnClickEnomiyaSwitch)
    end

    if self.yuzhuBinder then
        UITools.AddSelfClickHandle(self,self.yuzhuBinder.stateBtn1,function()
            self:OnClickStateBtn(1)
        end)
        UITools.AddSelfClickHandle(self,self.yuzhuBinder.stateBtn2,function()
            self:OnClickStateBtn(2)
        end)
        UITools.AddSelfClickHandle(self,self.yuzhuBinder.stateBtn3,function()
            self:OnClickStateBtn(3)
        end)
    end

    for _,cfg in pairs(draw_tab_config or {}) do
        if cfg.display then
            local root = uiElemsBinder[cfg.root]
            if root then
                local root_ele = CommonHelper.GetUIElemBinder(root)
                for k,v in pairs(root_ele.roles or {}) do
                    local ele = CommonHelper.GetUIElemBinder(v)
                    local role_id = cfg.roles[k]
                    UITools.AddSelfClickHandle(self,ele.watchBtn,self.OnClickWatch,role_id)
                end
                if root_ele.bg then
                    root_ele.bg.raycastTarget = false
                end
                if cfg.pool_type == EnumDefine.CardPoolType.NewbePool then
                    UITools.AddSelfButtonClick(self, root_ele.newPoolDrawBtn, self.OnClickNewPoolDrawBtn)
                    UITools.AddSelfButtonClick(self, root_ele.newPoolSkinBtn, self.OnClickNewPoolSkinBtn)
                end
            end
        end
    end

    --mo联动卡池
    local moBinder = self.moBinder
    UITools.AddSelfClickHandle(self, moBinder.switchBtn, self.OnClickMoSwitch)

    ---------------------拖拽-----------------------------
    local drag_start_pos
    csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.dragContainer).onBeginDrag = function(comp, eventData)
        drag_start_pos = eventData.position
    end
    csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.dragContainer).onEndDrag = function(comp, eventData)
        local delta_pos = eventData.position - drag_start_pos
        if math.abs(delta_pos.y) >= 15 then
            self:ChangeDrawPoolType(delta_pos.y) 
        end
        SoundManager.Play(EnumDefine.SoundName.TabSwitch, SoundType.UI)
    end
    -------------------------------------------NET_EVENT-----------------------------
    Event.AddSelfListener(self, NetEvt.getDraw, self.OnGetDraw)
    Event.AddSelfListener(self, NetEvt.userDraw, self.OnUserDraw)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnRefershMsg)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnRefershMsg)
    Event.AddSelfListener(self, NetEvt.drawRed, self.OnRefershNewPoolRed)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot, self.UpdataShopRed)
end

function M:GetAnniversaryRoleModel()
    local cur_time = os.time()
    local h = tonumber(os.date("%H", cur_time))
    if h >= 6 and h <= 18 then
        return 0
    else
        return 1
    end
end

function M:ChangeDrawPoolType(offset)
    local cur_select_idx = nil
    local pool_list = self.shopModel:GetPoolList()
    for idx,v in pairs(pool_list or {}) do
        if v.pool == self.cur_select_pool_type then
            cur_select_idx = idx
            break
        end
    end
    if cur_select_idx == nil then
        return 
    end
    if offset > 0 then
        cur_select_idx = cur_select_idx + 1
    else
        cur_select_idx = cur_select_idx - 1
    end
    if  #pool_list >= cur_select_idx and cur_select_idx > 0 then
        local aim = pool_list[cur_select_idx] 
        local tab_idx = get_idx_by_pool_type(aim.pool)
        self:OnTabChange(tab_idx)
        self.draw_tab:SetSelect(tab_idx)
        local cut_num = cur_select_idx >= (#pool_list / 2) and 0 or  1
        self.uiElemsBinder.scrollView.verticalNormalizedPosition = 1 - (cur_select_idx - cut_num) / #pool_list
    end
end

function M:SortTabs()

    local uiElemsBinder = self.uiElemsBinder
    local pool_list = self.shopModel:GetPoolList() 
    if pool_list == nil  then
        return 
    end

    for idx,v in pairs( uiElemsBinder.tabs or {}) do
        v.transform.parent = uiElemsBinder.freeList
    end

    for k,v in pairs(pool_list or {}) do
        local idx = get_idx_by_pool_type(v.pool) 
        if idx then
            local obj = uiElemsBinder.tabs[idx]
            if obj then
                obj.transform.parent = uiElemsBinder.tabsList
            end
        end
    end
end

function M:OnTabChange(idx,pre_idx)
    if pre_idx == idx then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local cur_pool = draw_tab_config[idx]
    if cur_pool == nil then
        return 
    end

    if self.pre_root_name then
        local go = uiElemsBinder[self.pre_root_name]
        if go then
            --[[if self.pre_root_name == "shirahaRoot" then
                self.shirahaBinder.rootAnim:Update(9)
            end]]
            if self.pre_root_name == "yuzhuRoot" then
                self.yuzhuBinder.rootAnim:Update(9)
            end
            if self.pre_root_name == "moRoot" then
                self.moBinder.rootAnim:Update(9)
                GameHelper.PlayPoolDefaultBGM()
            end
            if self.pre_root_name == "enomiyaMioRoot" then
                self.enomiyaBinder.rootAnim:Update(9)
            end
            if self.pre_root_name == "kanadeRoot" then
                self.kokuradeBinder.rootAnim:Update(9)
            end
            if self.pre_root_name == "fuwaMahiruRoot" then
                self.fuwaMahiruBinder.rootAnim:Update(9)
            end
            if self.pre_root_name == "yangCaiRoot" then
                self.yangCaiBinder.rootAnim:Update(9)
            end
            if self.pre_root_name == "tachRoot" then
                self.tachBinder.rootAnim:Update(9)
            end
           go:SetActive(false)
        end
    end
    if cur_pool.root then
        local go = uiElemsBinder[cur_pool.root]
        if go then
            go:SetActive(true)
            self.pre_root_name = cur_pool.root
         end
    end

    --又一个特殊操作，联动卡池播放联动BGM

    if cur_pool.pool_type == EnumDefine.CardPoolType.LycorisRecoil then
        self:PlayLycoriBGM() 
    else
        self:PlayDefaultBGM()
    end

    --有特殊的展示动画
    local isPlayDisplay = false
    if cur_pool.display_animation then
        local is_play_ald = csharp.PlayerPrefs.GetInt(cur_pool.cacheKey,0)
        if is_play_ald == 0 then
            local go = uiElemsBinder[cur_pool.root]
            if go then
                local root_ele = CommonHelper.GetUIElemBinder(go)
                root_ele.rootAnim:Play(cur_pool.display_animation)
                isPlayDisplay = true
                csharp.PlayerPrefs.SetInt(cur_pool.cacheKey,1)
                if not cur_pool.dis_top then
                    go.transform.parent = uiElemsBinder.free.transform
                    if root_ele.bg then
                        root_ele.bg.raycastTarget = true
                    else
                        logError("elemsBinder bg is Null !!!!")
                    end
                    self:StopAimRoleTimer()
                    self.anim_role_timer = self.showTable:Append(function()
                        self.topCurrencyView:RefreshDrawTip()
                        go.transform.parent = uiElemsBinder.bgparent.transform
                        if root_ele.bg then
                            root_ele.bg.raycastTarget = false
                        end

                        if cur_pool.pool_type == EnumDefine.CardPoolType.MoPool then
                            if self.uiElemsBinder.drawAnimRoot then
                                self.uiElemsBinder.drawAnimRoot:Play("")
                                self.uiElemsBinder.drawAnimRoot:Play("DrawPanel_vfx_Anima")
                            end
                        end

                    end,cur_pool.aim_time or 4,1)
                end
            end
        else
            if cur_pool.pool_type == EnumDefine.CardPoolType.Enomiya then
                self:RefreshEmoDisplay()
            end
        end
    end
    if cur_pool.pool_type == EnumDefine.CardPoolType.YuZhu then
        self:RefreshYuzhuDisplay(isPlayDisplay)
    end
    if cur_pool.pool_type == EnumDefine.CardPoolType.MoPool then
        SoundManager.PlayBgMusic(EnumDefine.SoundName.MoPoolBgm)
    end
    self:PlayRoleRadio(cur_pool.pool_type,isPlayDisplay)

    uiElemsBinder.leftBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNew", cur_pool.tab_sprite)
    --当前选中的卡池
    self.cur_select_pool_type = cur_pool.pool_type

    if cur_pool.pool_type == EnumDefine.CardPoolType.NewbePool then
        self:RefershNewPoolBtns(cur_pool.root)
        self.uiElemsBinder.newPoolBtnGo:SetActive(true)
        self.uiElemsBinder.skinJumpBtn:SetActive(false)
    elseif cur_pool.pool_type == EnumDefine.CardPoolType.ShirahaAsukaNew then
        self:ShowSkinJumpBtn(10013,isPlayDisplay)
    elseif cur_pool.pool_type == EnumDefine.CardPoolType.FuwaMahiru then
        self:ShowSkinJumpBtn(10022,isPlayDisplay,true)
    elseif cur_pool.pool_type == EnumDefine.CardPoolType.YurikaNew then
        self:ShowSkinJumpBtn(10008,isPlayDisplay,true)
    elseif cur_pool.pool_type == EnumDefine.CardPoolType.YangCai then
        self:ShowSkinJumpBtn(10023,isPlayDisplay)
    elseif cur_pool.pool_type == EnumDefine.CardPoolType.Tach then
        self:ShowSkinJumpBtn(20005,isPlayDisplay)
    elseif cur_pool.pool_type == EnumDefine.CardPoolType.KokuraKanade then
        self:ShowSkinJumpBtn(10021,isPlayDisplay,true)
    elseif cur_pool.pool_type == EnumDefine.CardPoolType.TohoNagi then
        self:ShowSkinJumpBtn(10003,isPlayDisplay,true)
    else
        self.uiElemsBinder.newPoolBtnGo:SetActive(false)
        self.uiElemsBinder.skinJumpBtn:SetActive(false)
    end

    if not isPlayDisplay then
        self.topCurrencyView:RefreshDrawTip()
    end
    self:UpdataShopRed()
end

function M:UpdataShopRed()
    self.uiElemsBinder.shopBtn:SetActive(true)
    local red = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.DrawCardShopRed)
    self.uiElemsBinder.shopRed:SetActive(red)
end

function M:PlayRoleRadio(pool_type,isPlayDisplay)
    if self.roleAudioTable then
        self.roleAudioTable:Clear()
    end
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    if pool_type == EnumDefine.CardPoolType.YuZhu or pool_type == EnumDefine.CardPoolType.AuRoRa or pool_type == EnumDefine.CardPoolType.Enomiya then
        local skinId,model,audioName,roleId,audioClipDelayTime
        if pool_type == EnumDefine.CardPoolType.YuZhu then
            audioClipDelayTime = isPlayDisplay and 0.8 or 0.8 --特殊动画延迟  普通动画延迟
            roleId = 10024
            if self.cur_yuzhu_display == 1 then
                skinId = 0
                audioName = 6001
            elseif self.cur_yuzhu_display == 2 then
                skinId = 1002402
                audioName = 3005
            elseif self.cur_yuzhu_display == 3 then
                skinId = 1002403
                audioName = 4007
            end
        elseif pool_type == EnumDefine.CardPoolType.AuRoRa then
            audioClipDelayTime = isPlayDisplay and 0.8 or 0.8 --特殊动画延迟  普通动画延迟
            roleId = 10012
            if self.cur_setting_model == EnumDefine.RoleModel.Normal then
                model = 0
                audioName = 5002
            elseif self.cur_setting_model == EnumDefine.RoleModel.Black then
                model = 1
                audioName = 5003
            end
        elseif pool_type == EnumDefine.CardPoolType.Enomiya then
            audioClipDelayTime = isPlayDisplay and 0.8 or 0.8 --特殊动画延迟  普通动画延迟
            roleId = 10016
            if self.cur_enomiya_display == EnumDefine.RoleModel.Normal then
                skinId = 1001601
                audioName = 5002
            elseif self.cur_enomiya_display == EnumDefine.RoleModel.Black then
                skinId = 1001602
                audioName = 3003
            end
        end
        local isNotPlayRoleVideo = self.shopModel:GetIsNotPlayRoleVideo()
        if not isNotPlayRoleVideo then
            self.roleAudioTable:Append(function()
                SoundManager.PlayWithRole(roleId,skinId or 0,model or 0, audioName, SoundType.RoleAuto)
            end,audioClipDelayTime,1)
        else
            self.shopModel:SetIsNotPlayRoleVideo(false)
        end
    end
end

function M:ShowSkinJumpBtn(roleId,isPlayDisplay,isFanchang)
    self.isFanchang = isFanchang
    self.uiElemsBinder.newPoolBtnGo:SetActive(false)
    local aim_pool = self:GetAimPool(self.cur_select_pool_type)
    if aim_pool == nil or aim_pool.poolSkinId == 0 then
        return
    end
    local roleSkinId = aim_pool.poolSkinId
    if roleSkinId == 1001303 then
        CommonHelper.GameFlowLog("activity_gacha_baiyufeiniao_tab_display")
    end
    self.uiElemsBinder.skinJumpBtn:SetActive(true)
    if isPlayDisplay then
        self.uiElemsBinder.skinJumpAnimator:Play("SkinJumpBtn_Special",0,0)
    else
        self.uiElemsBinder.skinJumpAnimator:Play("SkinJumpBtn_Normal",0,0)
    end
    self.uiElemsBinder.skinDes.text = i18NStr.SHOP_TAB_NAME_6
    if self.isFanchang then
        self.uiElemsBinder.skinFlagText.text = i18NStr.outfit_return
    else
        self.uiElemsBinder.skinFlagText.text = i18NStr.SHOP_LIMIT_TIME
    end
    self.jumpPoolSkinId = roleSkinId
    self.uiElemsBinder.skinName.text = i18NStr["skin_name_"..self.jumpPoolSkinId]
    self.uiElemsBinder.skinHeadImg.sprite = UIHelper.LoadBigHead(roleId, self.jumpPoolSkinId,0, self.uiResLoaderCmptCache)
    local skinCfg = Configuration.role_skin_config[self.jumpPoolSkinId]
    if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 0 then
        self.uiElemsBinder.skinLevelFlag.gameObject:SetActive(true)
        self.uiElemsBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skinCfg.skin_level)
        self.uiElemsBinder.skinLevelFlag:SetNativeSize()
    else
        self.uiElemsBinder.skinLevelFlag.gameObject:SetActive(false)
    end
end

function M:RefreshTabShow()
    local pool_data = self.shopModel:GetPoolList()
    local uiElemsBinder = self.uiElemsBinder
    for idx,v in pairs( uiElemsBinder.tabs or {}) do
        local cfg = draw_tab_config[idx]
        if cfg then
            uiElemsBinder.tabs[idx]:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.tabs[idx])
            local select_ele = CommonHelper.GetUIElemBinder(ele.select)
            local normal_ele = CommonHelper.GetUIElemBinder(ele.normal)
        
            if cfg.pool_type == EnumDefine.CardPoolType.MoPool and LocalizationUtil.GetLanguage() == LanguageType.English then
                select_ele.tabName.text = string.format("<size=30>%s</size>",i18NStr[cfg.name])
                normal_ele.tabName.text = string.format("<size=25>%s</size>",i18NStr[cfg.name])
            else
                select_ele.tabName.text = i18NStr[cfg.name]
                normal_ele.tabName.text = i18NStr[cfg.name]
            end

            if cfg.limit_name == "" then
                select_ele.limitBg:SetActive(false)
                normal_ele.limitBg:SetActive(false)
                select_ele.limitWay.text = ""
            else
                select_ele.limitBg:SetActive(true)
                normal_ele.limitBg:SetActive(true)
                select_ele.limitWay.text = i18NStr[cfg.limit_name]
                normal_ele.limitWay.text = i18NStr[cfg.limit_name]
            end
            --如果是新手卡池，特殊显示不同的图片，有计时和没有计时两种
            if cfg.pool_type == EnumDefine.CardPoolType.NewbePool then
                if self.shopModel:IsNewPoolDrawed() then
                    ele.normalImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_weixuanzhong2")
                    ele.selectImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_xuanzhong2")
                else
                    ele.normalImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_weixuanzhong1")
                    ele.selectImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", "card_xinshou_btn_xuanzhong1")
                end
                ele.normalImg:SetNativeSize()
                ele.selectImg:SetNativeSize()
                self:CheckNewPoolDrawRed()
            end
        end
        v:SetActive(false)
    end
    for k,v in pairs(pool_data or {}) do
        local idx = get_idx_by_pool_type(v.pool) 
        if idx then
            uiElemsBinder.tabs[idx]:SetActive(true)
        end
    end
end

function M:TryRefreshCountDown()
    self:StopAllTimer()  --清空定时器
    self.limit_pool_time_list = {} --清空时间
    local pool_list = self.shopModel:GetPoolList()
    for k,v in pairs(pool_list or {}) do
        if v and v.pool ~= EnumDefine.CardPoolType.CommonGril and v.pool ~= EnumDefine.CardPoolType.CommonMale then
            --不是普通池 就是限定池
            self:CountTimerItem(v,v.pool)
        end
    end
end

function M:OnClickClose()
    self:Close()
    self:PlayDefaultBGM()
    self.shopModel:SetIsMo(true)
    self.shopModel:SetIsReplayEmo(true)
    self.shopModel:SetIsReplayAsukaNew(true)
    self.shopModel:SetIsYuzhu(true)
    self.shopModel:SetIsReplayBuPo(true)
    self.shopModel:SetIsYangCaiPool(true)
    self.shopModel:SetIsTachPool(true)
    self.shopModel:CleanLastDrawPool()
    self.shopModel:CleanAllReplayState()
end

function M:CloseCurPoolPanel(aim_pool)
    if aim_pool == EnumDefine.CardPoolType.NewbePool then
        UIHelper.HideView(UIViewDef.DrawNewPoolSkin)
        UIHelper.HideView(UIViewDef.ActivityBuySkin)
    end
    self:OnClickClose()
end

function M:CountTimerItem(pool_data,aim_pool)
    if aim_pool == EnumDefine.CardPoolType.NewbePool then
        if not self.shopModel:IsNewPoolDrawed() then
            return
        end
    end
    self:StopAimTimer(aim_pool)
    local tab_idx = get_idx_by_pool_type(aim_pool)
    local tab = self.uiElemsBinder.tabs[tab_idx]
    local tab_ele = CommonHelper.GetUIElemBinder(tab)
    local normal_ele = CommonHelper.GetUIElemBinder(tab_ele.normal)
    local select_ele = CommonHelper.GetUIElemBinder(tab_ele.select)
    self.limit_pool_time_list[aim_pool] =  pool_data.leftTime + 2
    self.count_down_timer_list[aim_pool] = self.timerTable:Append(function()
        self.limit_pool_time_list[aim_pool] = self.limit_pool_time_list[aim_pool] - 1
        if  self.limit_pool_time_list[aim_pool] <= 0 then
            self:StopAimTimer(aim_pool)
            if self.cur_select_pool_type == aim_pool then
                --当前是选中的这个
                ---结束
                CommonHelper.ShowTips(i18NStr.DRAW_ANN_END)
                self:CloseCurPoolPanel(aim_pool)
            else
                --当前没有选中这个
                self.shopModel:getDraw()
            end
        else
            --更新界面显示
            local d,h,m = get_time_step(self.limit_pool_time_list[aim_pool])
            local time_str = ""
            if d > 0  then
                --显示天数 
                time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
            else
                --显示小时
                if m > 0 then
                    time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
                else
                    --不足一分钟
                    time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,1)
                end
            end
            normal_ele.limitTime.text = time_str
            select_ele.limitTime.text = time_str
            if aim_pool == EnumDefine.CardPoolType.NewbePool then
                local aim_cfg = get_draw_pool_cfg_by_type(EnumDefine.CardPoolType.NewbePool)
                local root = self.uiElemsBinder[aim_cfg.root]
                if root then
                    local root_ele = CommonHelper.GetUIElemBinder(root)
                    root_ele.timeShowNum.text = time_str
                end
            end
        end
    end,1,-1,nil,nil,true)

end

function M:GetCurSelectPoolType()

    return self.cur_select_pool_type
end

function M:StopAimTimer(aim_pool)
    local aim_timer = self.count_down_timer_list[aim_pool]
    if aim_timer then
        aim_timer:Stop()
        self.count_down_timer_list[aim_pool] = nil
    end
end

function M:StopAllTimer()
    for k,v in pairs(self.count_down_timer_list or {}) do
        if v then
            v:Stop()
        end
    end
    self.count_down_timer_list = {}
end

function M:StopAimRoleTimer()
    if self.anim_role_timer then
        self.anim_role_timer:Stop()
        self.anim_role_timer = nil
    end
end

function M:RefreshMultModelPoster()

    local limitBinder = self.limitBinder
    if limitBinder == nil then
        return
    end
    if self.cur_setting_model == EnumDefine.RoleModel.Normal then
        limitBinder.whiteNode:SetActive(true)
        limitBinder.blackNode:SetActive(false)
        limitBinder.black:SetActive(false)
        limitBinder.white:SetActive(true)
        limitBinder.adBlack:SetActive(false)
        limitBinder.adWhite:SetActive(true)
    elseif self.cur_setting_model ==  EnumDefine.RoleModel.Black then
        limitBinder.whiteNode:SetActive(false)
        limitBinder.blackNode:SetActive(true)
        limitBinder.black:SetActive(true)
        limitBinder.white:SetActive(false)
        limitBinder.adBlack:SetActive(true)
        limitBinder.adWhite:SetActive(false)
    end
end

function M:RefreshEmoDisplay()
    local enomiyaBinder = self.enomiyaBinder
    if enomiyaBinder == nil then
        return
    end

    if self.cur_enomiya_display == 0 then
        enomiyaBinder.rootAnim:Play("EnomiyaMioRoot_Normal_Duck_Into",0,0)
        enomiyaBinder.duckNode:SetActive(true)
        enomiyaBinder.nightNode:SetActive(false)
        enomiyaBinder.night:SetActive(false)
        enomiyaBinder.dusk:SetActive(true)
        enomiyaBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_DUSK
    else
        enomiyaBinder.rootAnim:Play("EnomiyaMioRoot_Normal_Night_Into",0,0)
        enomiyaBinder.duckNode:SetActive(false)
        enomiyaBinder.nightNode:SetActive(true)
        enomiyaBinder.night:SetActive(true)
        enomiyaBinder.dusk:SetActive(false)
        enomiyaBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_NIGHT
    end
end


function M:RefreshYuzhuDisplay(isPlayDisplay)
    local yuzhuBinder = self.yuzhuBinder
    if yuzhuBinder == nil then
        return
    end

    for i=1,3 do
        --yuzhuBinder["roleState"..i]:SetActive(i == self.cur_yuzhu_display)
        yuzhuBinder["stateBtn"..i]:SetActive(i == self.cur_yuzhu_display)
        yuzhuBinder.roles[i]:SetActive(i == self.cur_yuzhu_display)
    end
    if isPlayDisplay then
        return
    end
    self.yuzhuBinder.rootAnim:Play("YuzhuRoot_base"..self.cur_yuzhu_display,0,0)
end



function M:GetAimPool(aim_pool)
    local pool_list = self.shopModel:GetPoolList()
    for k,v in pairs(pool_list or {}) do
        if v and v.pool == aim_pool  then
            return v
        end
    end
    return nil
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    -- if self.show_get_role_cor ~= nil then
    --     coroutine.stop(self.show_get_role_cor)
    --     self.show_get_role_cor = nil
    -- end
    if self.roleAudioTable ~= nil then
        self.roleAudioTable:Clear()
        self.roleAudioTable = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.showTable then
        self.showTable:Clear()
        self.showTable = nil
    end
    self:StopAllTimer()
    self:StopAimRoleTimer()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
   
end

function M:OnClickSkipEffectToggle(is_select)
    local skip_type = is_select and 1 or 0
    self.shopModel:SetSkipCardEffectType(skip_type)
end

function M:OnClickExchange()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.draw)
end

function M:OnClickDetailBtn()

    local show_role_items = {}
    local show_prop_items = {}
    local show_equip_items = {}

    --限定集合
    local limit_role_ids = {}
    local limit_prop_ids = {}
    local limit_equip_ids = {}

    --up集合
    local up_role_ids = {}
    local up_prop_ids = {}
    local up_equip_ids = {}
    local aim_pool = self:GetAimPool(self.cur_select_pool_type)
    if aim_pool == nil  then
        return 
    end

    for k,v in ipairs(aim_pool.limits or {}) do
        if v.type == 1 then
            limit_role_ids[v.itemId] = true
        elseif v.type == 2 then
            limit_prop_ids[v.itemId] = true
        elseif v.type == 3 then
            limit_equip_ids[v.itemId] = true
        end
    end

    for k,v in ipairs(aim_pool.ups or {}) do
        if v.type == 1 then
            up_role_ids[v.itemId] = true
        elseif v.type == 2 then
            up_prop_ids[v.itemId] = true
        elseif v.type == 3 then
            up_equip_ids[v.itemId] = true
        end
    end

    for k,v in ipairs(aim_pool.drawProductList or {}) do
        if v.type == 1 then
            local item = {id = v.itemId,limit = limit_role_ids[v.itemId],up = up_role_ids[v.itemId] }
            table.insert(show_role_items,item)
        elseif v.type == 2 then
            local item = {id = v.itemId,limit = limit_prop_ids[v.itemId],up = up_prop_ids[v.itemId] }
            table.insert(show_prop_items,item)
        elseif v.type == 3 then
            local item = {id = v.itemId,limit = limit_equip_ids[v.itemId],up = up_equip_ids[v.itemId] }
            table.insert(show_equip_items,item)
        end
    end
    local idx = get_idx_by_pool_type(self.cur_select_pool_type)
    local cfg = draw_tab_config[idx]
    UIHelper.ShowView(UIViewDef.DrawContent,self.cur_select_pool_type,show_role_items,show_prop_items,show_equip_items,cfg)
end

function M:OnClickOneDrawBtn()
    if self:CheckInMatching(true) then
        return
    end
    local draw_info = self.shopModel:GetDrawInfo()
    if draw_info == nil then
        return
    end
    if draw_info.oneDrawItemID == EnumDefine.VirtualItemID.Ticket then
        local has_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.VirtualItemID.Ticket)
        --一番劵抽卡或者抽卡劵抽卡
        if self.draw_info.oneDrawNum > has_item_num and (draw_info.drawTicket <= 0 )then
            CommonHelper.ShowConfirm(i18NStr.DRAW_CONFIRM_BUY_TICKET, function()
                UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
            end)
            return
        end
    end

    if draw_info.oneDrawItemID == EnumDefine.VirtualItemID.Ticket then
        local pop_tip = self.shopModel:GetIsPopDrawTipToDay()
        if pop_tip then
            local item_info ={
                itemID = self.draw_info.oneDrawItemID,
                num = self.draw_info.oneDrawNum,
                times = 1
            } 
            UIHelper.ShowView(UIViewDef.DrawConfirm,item_info,function ()
                self.shopModel:userDraw(EnumDefine.DrawType.oneDraw,self.cur_select_pool_type)
            end)
        else
            self.shopModel:userDraw(EnumDefine.DrawType.oneDraw,self.cur_select_pool_type)
        end
        return
    end
    self.shopModel:userDraw(EnumDefine.DrawType.oneDraw,self.cur_select_pool_type)
end

function M:OnClickShopBtn()

    local redDotModel = self.redDotModel
    if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.DrawCardShopRed) then
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.DrawCardShopRed})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.DrawCardShopRed,false)
    end
    self:UpdataShopRed()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.draw)
    CommonHelper.GameFlowLog("gacha_exchange_click")
end

function M:OnClickSkinJumpBtn()
    local aim_pool = self:GetAimPool(self.cur_select_pool_type)
    if aim_pool == nil  then
        return
    end
    CommonHelper.GameFlowLog("activity_gacha_baiyufeiniao_outfit_click")
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin,0,0,self.jumpPoolSkinId)--aim_pool.poolSkinId)
end


function M:OnClickSwitchModel()
    self.cur_setting_model = self.cur_setting_model == 0 and EnumDefine.RoleModel.Black or 0
    self:RefreshMultModelPoster()
    self:PlayRoleRadio(EnumDefine.CardPoolType.AuRoRa)
end

function M:OnClickEnomiyaSwitch()
    self.cur_enomiya_display = self.cur_enomiya_display == 0 and 1 or 0
    self:RefreshEmoDisplay()
    self:PlayRoleRadio(EnumDefine.CardPoolType.Enomiya)
end

function M:OnClickMoSwitch()
    self.mo_cur_show_type = self.mo_cur_show_type == 1 and 2 or 1
    local moBinder = self.moBinder
    moBinder.canvasGroup2:SetActive(self.mo_cur_show_type == 2)
    moBinder.canvasGroup1:SetActive(self.mo_cur_show_type == 1)
    local spr = self.mo_cur_show_type == 1 and "center_awakening-button_image" or "center_normal-button_image" 
    local bg = self.mo_cur_show_type == 1 and "background_mo_1" or "background_mo_2"
    moBinder.switchIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawMo",spr)
    moBinder.switchTxt.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    moBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.UIBg, bg)
    moBinder.rootAnim:Play("")
    moBinder.rootAnim:Play("MoRoot_Base")
end

function M:OnClickStateBtn(state)
    if state == 1 then
        self.cur_yuzhu_display = 2
    elseif state == 2 then
        self.cur_yuzhu_display = 3
    elseif state == 3 then
        self.cur_yuzhu_display = 1
    end
    self:RefreshYuzhuDisplay()
    self:PlayRoleRadio(EnumDefine.CardPoolType.YuZhu)
end

function M:OnClickTenDrawBtn()
    if self:CheckInMatching(true) then
        return
    end
    local needTicket = 10
    local has_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.VirtualItemID.Ticket)
    if self.draw_info.tenDrawNum > has_item_num and (self.draw_info.drawTicket < needTicket) then
        CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
        end)
        return
    else
        local pop_tip = self.shopModel:GetIsPopDrawTipToDay()
        if pop_tip then
            local item_info ={
                itemID = self.draw_info.tenDrawItemID,
                num = self.draw_info.tenDrawNum,
                times = 10
            } 
            UIHelper.ShowView(UIViewDef.DrawConfirm,item_info,function ()
                self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,self.cur_select_pool_type)
            end)
        else
            self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,self.cur_select_pool_type)
        end
    end
end

function M:CheckInMatching(is_tip)
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local matching_status = lobbyModel:GetMatchingStatus()
    if matching_status == nil or #matching_status <= 0 then
        return false
    end
    local is_matching = false
    for player_count, status in pairs(matching_status) do
        for _, matching_info in ipairs(status) do
            if matching_info.is_matching then
                is_matching = true
                break
            end
        end
    end
    if is_matching then
        if is_tip then
            CommonHelper.ShowTips(i18NStr.DISABLE_DRAW_IN_MATHING)
        end
        return true
    else
        return false
    end
end

function M:OnGetDraw(data)
    --[[local item = data.poolList[1]
    item.pool = 11]]
    self.draw_info = data
    local uiElemsBinder = self.uiElemsBinder
    -- uiElemsBinder.itemNum.text = data.exchangeCurrency
    uiElemsBinder.oneCostNum.text = data.oneDrawNum
    uiElemsBinder.tenCostNum.text = data.tenDrawNum
    uiElemsBinder.tenCostIcon.sprite =  UIHelper.LoadCostIcon(data.tenDrawItemID, self.uiResLoaderCmptCache)
    --抽奖劵数据信息
    -- uiElemsBinder.drawCouponNum.text = data.drawTicket or "0"
    uiElemsBinder.oneCostIcon.sprite = UIHelper.LoadCostIcon(data.oneDrawItemID, self.uiResLoaderCmptCache)

    local refresh_tab_select = false
    if self.cur_select_pool_type  then
        local has_pool = self:GetAimPool(self.cur_select_pool_type) 
        if has_pool == nil then
            --这个卡池已经消失了
            local pool_list = self.shopModel:GetPoolList()
            if pool_list and pool_list[1] then
                self.cur_select_pool_type = pool_list[1].pool
                refresh_tab_select = true
            end
        end
    end

    if self.cur_select_pool_type == nil then
        --进来没有任何选中，选第一个
        local pool_list = self.shopModel:GetPoolList()
        if pool_list and pool_list[1] then
            self.cur_select_pool_type = pool_list[1].pool
            refresh_tab_select = true
        end
    end

    if refresh_tab_select then
        local tab_idx = get_idx_by_pool_type(self.cur_select_pool_type)
        self.draw_tab:SetSelect(tab_idx)
        self:OnTabChange(tab_idx)

    end
    self:SortTabs()

     --滚动到这个tab上
     if not self.is_refresh_done then
        local aim_idx = 0
        local pool_list = self.shopModel:GetPoolList()
        for k,v in pairs(pool_list or {}) do
            if v.pool == self.cur_select_pool_type then
                aim_idx = k
                break
            end
        end
        if aim_idx > 3 then
           uiElemsBinder.scrollView.verticalNormalizedPosition = 1 - aim_idx / #pool_list
        else
           uiElemsBinder.scrollView.verticalNormalizedPosition = 1
        end
        self.is_refresh_done = true
     end

    self:RefreshTabShow()
    self:TryRefreshCountDown()
end


function M:OnUserDraw(data, req_data)
    --展示抽卡特效，因为是单独场景做的， 需要转到场景
    --LoadingSceneHelper.LoadScene(SceneType.LotteryScene)
    local shopModel = self.shopModel
    local is_get_role = false
    local draw_datas = shopModel:GetFilterUserDrawResult()
    for _, draw_data in ipairs(draw_datas) do
        if draw_data.type == EnumDefine.DrawItemType.role then
            is_get_role = true
        end
    end

    if is_get_role then
        self.playerModel:getRoleInfo(0)
    end
    if shopModel:GetSkipCardEffect() then
        --跳过的情况下， 如果有抽到任务 则还是依次展示任务获得界面动画
        if #draw_datas > 0 then
            UIHelper.ShowView(UIViewDef.DrawCard,draw_datas,function ()
                UIHelper.ShowView(UIViewDef.DrawResult)
            end)
        else
            UIHelper.ShowView(UIViewDef.DrawResult)
        end
        return
    end
    SoundManager.StopBgMusic()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Lottery, UIViewDef.DrawResult)
end

function M:OnRefershMsg(data, req_data)
    self.shopModel:getDraw()
end

function M:OnClickShowGoods(go,cfg)

    if cfg.role then
        self:OnClickWatch(nil,cfg.id,0)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = cfg.id, num = 1}, go.transform.position)
    end
end

function M:OnClickWatch(go,id,skin)

    if UIHelper.IsViewShow(UIViewDef.RoleDes) then
        UIHelper.HideView(UIViewDef.RoleDes)
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil,skin,id,nil,nil,0)
end


function M:OnClickNewPoolSkinBtn()
    self.shopModel:SetJumpToPack(3)
    self.shopModel:SetNewPoolSkinOpended(1)
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
    Event.Brocast(NetEvt.drawRed)
end

function M:OnRefershNewPoolRed()
    self:RefershNewPoolBtns()
    self:CheckNewPoolDrawRed()
end

function M:OnClickNewPoolDrawBtn()
    if self.shopModel:IsNewPoolDrawed() then
        CommonHelper.ShowTips(i18NStr.DRAW_RECOMMENDED_TEN_DRAW_BTN_LIMIT)
        return
    end
    if self.draw_info.newerPoolCoupon <= 0 then
        CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10027, function()
            UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.giftBag)
        end)
        return
    end
    self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,self.cur_select_pool_type)
end

function M:RefershNewPoolBtns(rootNameStr)
    local root = self.uiElemsBinder[rootNameStr or "newPoolRoot"]
    if root then
        local root_ele = CommonHelper.GetUIElemBinder(root)
        local isNewPoolOpened = self.shopModel:IsNewPoolDrawed()
        root_ele.newPoolSkinBtnTxt.text = i18NStr.DRAW_RECOMMENDED_SHOP_BTN
        root_ele.tenDrawBtnTxt.text = i18NStr.DRAW_RECOMMENDED_TEN_DRAW_BTN
        root_ele.maxDrawBtnTxt.text = i18NStr.DRAW_RECOMMENDED_TEN_DRAW_BTN_LIMIT
        root_ele.timeShow:SetActive(isNewPoolOpened)
        root_ele.canDrawGo:SetActive(not isNewPoolOpened)
        root_ele.maxDrawBtnTxt.gameObject:SetActive(isNewPoolOpened)
        if isNewPoolOpened then
            root_ele.newPoolDrawBtn:SetState(EnumDefine.ButtonState.Gray)
        else
            root_ele.newPoolDrawBtn:SetState(EnumDefine.ButtonState.Normal)
        end
        local isNewPoolSkinOpened = self.shopModel:IsNewPoolSkinOpened()
        root_ele.newPoolSkinBtnReddot:SetActive(not isNewPoolSkinOpened)
        for i=1,4 do
            root_ele.rolesTexts[i].text = i18NStr.AWAKEN
        end
    end
end

function M:CheckNewPoolDrawRed()
    local redClicked = self.shopModel:IsNewPoolCheckRed()
    self.uiElemsBinder.newPoolReddot1:SetActive(not redClicked)
    self.uiElemsBinder.newPoolReddot2:SetActive(not redClicked)
end


function M:PlayDefaultBGM()
    GameHelper.PlayDefaultBGM()

end

function M:PlayLycoriBGM()
    local bg_name = "lycori_bgm"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_lycorisrecoil, bg_name, SoundType.back, true)
    end     
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.detailBtnName.text = i18NStr.DRAW_DETIAL_BTN
    uiElemsBinder.shopBtnName.text = i18NStr.DRAW_REDEEM_BTN
    uiElemsBinder.oneDrawBtnTxt.text = i18NStr.DRAW_ONE_DRAW_BTN
    uiElemsBinder.tenDrawBtnTxt.text = i18NStr.DRAW_TEN_DRAW_BTN
    uiElemsBinder.tenDrawBtnTxt.text = i18NStr.DRAW_TEN_DRAW_BTN
    uiElemsBinder.title.text = i18NStr.DRAW_NEW_TIT
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.skipText.text = i18NStr.SKIP_EFFECT_TIP
    uiElemsBinder.skinDes.text = i18NStr.SHOP_TAB_NAME_6
    if self.jumpPoolSkinId then
        if self.isFanchang then
            uiElemsBinder.skinFlagText.text = i18NStr.outfit_return
        else
            uiElemsBinder.skinFlagText.text = i18NStr.SHOP_LIMIT_TIME
        end
        uiElemsBinder.skinName.text = i18NStr["skin_name_"..self.jumpPoolSkinId]
    else
        uiElemsBinder.skinName.text = ""
        uiElemsBinder.skinFlagText.text = ""
    end
    self:RefreshTabShow()
    local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
    local isKorean = LocalizationUtil.GetLanguage() == LanguageType.Korean
    local str = (isEnglish or isKorean) and "CV: %s" or "CV: %s"
    for _,cfg in pairs(draw_tab_config or {}) do
        if cfg.display then
            local root = uiElemsBinder[cfg.root]
            if root then
                local root_ele = CommonHelper.GetUIElemBinder(root)
                LocalizationUtil.UpdateUILanguage(root_ele)
                for k,v in pairs(root_ele.roles or {}) do
                    local ele = CommonHelper.GetUIElemBinder(v)
                    local role_id = cfg.roles[k]
                    ele.cvName.text = string.format(str,i18NStr["role_cv_name_"..role_id])
                    ele.roleName.text = i18NStr["role_name_"..role_id]
                end
                if cfg.pool_type == EnumDefine.CardPoolType.NewbePool then
                    for i=1,4 do
                        root_ele.rolesTexts[i].text = i18NStr.AWAKEN
                    end
                end
            end
        end
    end

    local enomiyaBinder = self.enomiyaBinder
    if enomiyaBinder then
        enomiyaBinder.duskTxt.text = i18NStr.DRAW_NEW_ENOMIYA_DUSK
        enomiyaBinder.nightTxt.text = i18NStr.DRAW_NEW_ENOMIYA_NIGHT
        if self.cur_enomiya_display == 0 then
            enomiyaBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_DUSK
        else
            enomiyaBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_NIGHT
        end
    end

    local moBinder = self.moBinder
    if moBinder then
        moBinder.switchTxt.text = self.mo_cur_show_type == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
        moBinder.tipTxt.text = i18NStr.DRAW_LIMIT_ROLE_TIP
    end
end

return M
