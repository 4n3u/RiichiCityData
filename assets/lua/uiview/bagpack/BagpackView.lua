--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/25 17:57:59
    Comment: 背包界面
]]

local TimerTable = require "Common/TimerTable"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local ItemType = EnumDefine.ItemType

local menu_colors = {
    Color.New(39 / 255, 76 / 255, 117 / 255, 1),
    Color.New(1, 1, 1, 1),
}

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


local MenuType = {
    Tools            = 1,    --道具
    Gift             = 2,    --礼物 
    Awake            = 3,    --觉醒材料
    Lizhi            = 4,    --立直棒
    TableCloth       = 5,    --桌布
    Card             = 6,    --牌背
    TableEdge        = 7,    --桌子边框
    Effect           = 8,    --特效
    Music            = 9,    --音乐
    TableHand        = 10,   --牌桌手
    TableButtonStyle = 11,   --牌桌按钮样式
    Emoji            = 12,   --表情
    Scene            = 13,   --场景
    Gallery          = 14,   --画廊
 
}

local ItemTypeOther = 0 --其他类型

--道具展示的tab {由什么类型的物品构成}
local show_menus_config = {
    [1] = { ItemTypeOther }, --任何其他的都会放在1中
    [2] = { ItemType.Gift },
    [3] = { ItemType.Awaken },
    [4] = { ItemType.RiichiStick },
    [5] = { ItemType.Tablecloth },
    [6] = { ItemType.CardFace, ItemType.CardBack },
    [7] = { ItemType.TableEdge },
    [8] = { ItemType.SpecialEffect, ItemType.LiZhiEffect, ItemType.MingpaiEff },
    [9] = { ItemType.HallBGM, ItemType.LZBGM, ItemType.MatchBGM, ItemType.RankBGM },
    [10] = { ItemType.TableHand },
    [11] = { ItemType.TableButtonStyle},
    [12] = { ItemType.Emoji},
    [13] = { ItemType.SceneEffect, ItemType.HallBg ,ItemType.ClickEff},
    [14] = { ItemType.Gallery },
 
 }

--根据物品类型，获取需要在哪个menu下展示
local get_menu_idx_by_item_type = function(item_type)
    for idx, item in pairs(show_menus_config) do
        for _, v in pairs(item or {}) do
            if v == item_type then
                return idx
            end
        end
    end
    return 1
end

--音乐分类
local music_header_list = {

    {
        item_type = ItemType.HallBGM,
        header_name = "BAG_BGM_TYPE_1",
        menu_type = MenuType.Music
    },
    {
        item_type = ItemType.RankBGM,
        header_name = "BAG_BGM_TYPE_2",
        menu_type = MenuType.Music
    },
    {
        item_type = ItemType.LZBGM,
        header_name = "BAG_BGM_TYPE_3",
        menu_type = MenuType.Music
    },
}

--场景分类
local scene_header_list = {
    {
        item_type = ItemType.HallBg,
        header_name = "BAG_SCENE_TYPE_1",
        menu_type = MenuType.Scene
    },
    {
        item_type = ItemType.SceneEffect,
        header_name = "BAG_SCENE_TYPE_2",
        menu_type = MenuType.Scene
    },
    {
        item_type = ItemType.ClickEff,
        header_name = "BAG_Animation_TYPE_3",
        menu_type = MenuType.Scene
    }
}

--特效分类
local effect_header_list = {
    {
        item_type = ItemType.SpecialEffect,
        header_name = "BAG_Animation_TYPE_1",
        menu_type = MenuType.Effect
    },
    {
        item_type = ItemType.LiZhiEffect,
        header_name = "BAG_Animation_TYPE_2",
        menu_type = MenuType.Effect
    },
    {
        item_type = ItemType.MingpaiEff,
        header_name = "BAG_Animation_TYPE_4",
        menu_type = MenuType.Effect
    },
}

--牌分类
local card_header_list = {
    {
        item_type = ItemType.CardFace,
        header_name = "BAG_TILES_TYPE_1",
        menu_type = MenuType.Card
    },
    {
        item_type = ItemType.CardBack,
        header_name = "BAG_TILES_TYPE_2",
        menu_type = MenuType.Card
    }
}

--emoji分类
local emoji_header_list = {
    {
        item_type = ItemType.Emoji,
        header_name = "BAG_EMOTES_TYPE_1",
        menu_type = MenuType.Emoji,
    },
}

--一些特殊物品，并入觉醒材料
local speecial_waken_material = {
    [10003] = true,
    [10005] = true,
    [32001] = true,
}

--一些特殊物品，并入礼物 
local special_gift_items = {

}

--可以被批量打开的
local can_open_batch = {
    [10034] = true,
    [10015] = true,
    [34005] = true,
    [34006] = true,
    [34007] = true,
    [34008] = true,
    [34009] = true,
    [34010] = true,
    [34011] = true,
    [34012] = true,
    [34013] = true,
    [34014] = true,
    [34015] = true,
    [34016] = true,
    [34018] = true,
    [34019] = true,
    [34020] = true,
    [34024] = true,
    [34026] = true,
}

---物品名字去掉前缀
local get_goods_short_name = function(origin_name, split_char,id)
    if origin_name == nil then
        return
    end
    if id == 10042 then
        return origin_name    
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

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local uiElemsBinder = self.uiElemsBinder
    self.menu_list_view = SimpleListView.new(uiElemsBinder.menuContent, uiElemsBinder.menuItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self)
    self.item_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.scrollItem, self.OnInitItem, self.OnUpdateItem, self)

    --这里后面可以拆出来，有好有坏吧
    self.music_list_view = SimpleListView.new(uiElemsBinder.musicContent, uiElemsBinder.musicFlyItem, self.OnInitClassFlyItem, self.OnUpdateClassFlyItem, self)
    self.scene_list_view = SimpleListView.new(uiElemsBinder.sceneContent, uiElemsBinder.sceneFlyItem, self.OnInitClassFlyItem, self.OnUpdateClassFlyItem, self)
    self.effect_list_view = SimpleListView.new(uiElemsBinder.effectContent, uiElemsBinder.effectFlyItem, self.OnInitClassFlyItem, self.OnUpdateClassFlyItem, self)
    self.card_list_view = SimpleListView.new(uiElemsBinder.cardContent, uiElemsBinder.cardFlyItem, self.OnInitClassFlyItem, self.OnUpdateClassFlyItem, self)
    self.tableStyle_list_view = SimpleListView.new(uiElemsBinder.tableStyleContent, uiElemsBinder.tableStyleItem, self.OnInitTableStyleItem, self.OnUpdateTableStyleItem, self)
    self.gallery_list_view = SimpleListView.new(uiElemsBinder.galleryContent, uiElemsBinder.galleryItem, self.OnInitItem, self.OnUpdateGalleryItem, self)
    self.emoji_list_view = SimpleListView.new(uiElemsBinder.emojiContent, uiElemsBinder.emojiFlyItem, self.OnInitClassFlyItem, self.OnUpdateClassFlyItem, self)

    self.equipElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.equipNode)
    self.recoverElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.recoverNode)
    self.cakeElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.cakeNode)
    self.giftBagBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.giftBagNode)
    self.matCurElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.matCurNode)
    self.batchElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.batchNode)
    self.emptyElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.emptyNode)

    self.allSelectToggle = nil
    self.onlyShowHaveToggle = nil
    self.cur_select_tab_idx = 1 --当前选中tab
    self.cur_select_id = nil --当前选中的物品id
    self.menu_inner_datas_with_not_have = {} --各菜单下数据包含未拥有的
    self.show_not_have_goods = false
    self.all_gallery_selected = false
    self.all_item_datas = nil
    self.is_doing_batch = false --正在进行批量处理
    self.select_batch_ids = {}
    self.show_get_role_cor = nil
    self.topcurrencyView = nil --货币栏

    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type DecoratDesignModel
    self.decoratDesignModel = GameModules.ModelMgr:GetModel(EModelType.DecoratDesignModel)
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.currencyNode)
end

function M:OnShow(tab_idx)
    self.timerTable = TimerTable.new()
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    --其他物品
    ---@type BagpackModel
    self.bagpackModel = bagpackModel
    bagpackModel:userItemList()

    if tab_idx == nil then
        tab_idx = 1
    end
    self.cur_select_tab_idx = tab_idx
    self.music_list_view:UpdateListData(music_header_list)
    self.scene_list_view:UpdateListData(scene_header_list)
    self.effect_list_view:UpdateListData(effect_header_list)
    self.card_list_view:UpdateListData(card_header_list)
    self.menu_list_view:UpdateListData(show_menus_config)
    self.emoji_list_view:UpdateListData(emoji_header_list)
    if tab_idx == 2 then
        self.recoverElemsBinder.oneKeyRecycleBtn:SetActive(true)
    end
    --self.topcurrencyView:Show()
    CommonHelper.GameFlowLog("aciton_bag_display")
    self.gallertSelects = {};
    --emoji表情装备limit
    local uiElemsBinder = self.uiElemsBinder
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    local isOnlyShowHave = csharp.PlayerPrefs.GetInt("bag_isOnlyShowHave",0) == 1
    self.show_not_have_goods = isOnlyShowHave
    self.onlyShowHaveToggle = UIToggleComp.new(uiElemsBinder.showOwnToggle, self.show_not_have_goods, nil, function(is_select, idx)
        if not self.is_doing_batch then
            self:SetToggleShowNotHaveGoods(is_select, idx)
        end
    end, self)
    --self.onlyShowHaveToggle:SetSelect(isOnlyShowHave)


    self.galleryAllToggle = UIToggleComp.new(uiElemsBinder.galleryAllSelectToggle, self.all_gallery_selected, nil, function(is_select, idx)
            self:SetToggleAllGallerySelect(is_select, idx)
    end, self)

    --礼物
    local recoverElemsBinder = self.recoverElemsBinder
    UITools.AddSelfClickHandle(self, recoverElemsBinder.oneKeyRecycleBtn, self.OnClickOnKeyRecover)
    UITools.AddSelfButtonClick(self, recoverElemsBinder.sendBtn, self.OnClickSend)
    UITools.AddSelfButtonClick(self, recoverElemsBinder.recycleBtn, self.OnClickRecycle)
    UITools.AddSelfButtonClick(self, recoverElemsBinder.toGetBtn, self.OnClickToGet)

    -- 装备
    local equipElemsBinder = self.equipElemsBinder
    UITools.AddSelfButtonClick(self, equipElemsBinder.useBtn, self.OnClickUse)
    UITools.AddSelfClickHandle(self, equipElemsBinder.bgmPlayBtn, self.OnClickBgmPlay)
    UITools.AddSelfClickHandle(self, equipElemsBinder.previewBtn, self.OnClickPreview)
    UITools.AddSelfButtonClick(self, equipElemsBinder.toGetBtn, self.OnClickToGet)
    UITools.AddSelfClickHandle(self, equipElemsBinder.takeOffBtn, self.OnClickTakeOff)
    UITools.AddSelfClickHandle(self, equipElemsBinder.changeDesignBtn, self.OnClickChangeDesignBtn)

    ---觉醒
    local matCurElemsBinder = self.matCurElemsBinder
    UITools.AddSelfClickHandle(self, matCurElemsBinder.toWakeBtn, self.OnClickToWake)
    UITools.AddSelfButtonClick(self, matCurElemsBinder.toGetBtn, self.OnClickToGet)
    UITools.AddSelfClickHandle(self, matCurElemsBinder.useBtn, self.OnClickUse)
    UITools.AddSelfClickHandle(self, matCurElemsBinder.exBtn, self.OnClickUse)

    --蛋糕
    local cakeElemsBinder = self.cakeElemsBinder
    UITools.AddSelfButtonClick(self, cakeElemsBinder.addCakeBtn, self.OnClickAddCake)
    UITools.AddSelfButtonClick(self, cakeElemsBinder.reduceCakeBtn, self.OnClickReduceCake)
    UITools.AddSelfButtonClick(self, cakeElemsBinder.maxCakeBtn, self.OnClickMaxCake)
    UITools.AddSelfButtonClick(self, cakeElemsBinder.openCakeBtn, self.OnClickOpenCake)


    --礼包
    local giftBagBinder = self.giftBagBinder
    UITools.AddSelfClickHandle(self, giftBagBinder.openBtn, self.OnClickGiftBagOpen)

    --礼物批量回收
    local batchElemsBinder = self.batchElemsBinder
    UITools.AddSelfClickHandle(self, batchElemsBinder.closeBatch, self.OnClickCloseBatch)
    UITools.AddSelfButtonClick(self, batchElemsBinder.batchOKBtn, self.OnClickBatchOk)
    self.allSelectToggle = UIToggleComp.new(batchElemsBinder.allSelectToggle, false, nil, function(is_select, idx)
        self:OnSelectAllItems(is_select, idx)
    end, self)

    --装饰品按钮
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.designBtn, self.OnClickDesignBtn)

    --物品列表
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.recycleGift, self.OnRecycleGift)
    Event.AddSelfListener(self, NetEvt.equipItem, self.OnEquipItem)
    Event.AddSelfListener(self, NetEvt.unloadEquip, self.OnUnLoadEquip)
    Event.AddSelfListener(self, NetEvt.openGiftBag, self.OnOpenGiftBag)
    Event.AddSelfListener(self, NetEvt.openItem, self.OnOpenItem)

    --更新物品
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.updateNickname, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.giveCultivateGift, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.userDraw, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.receiveWelfareAward, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.userAwaken, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.useEquipSuit, self.OnUpdateItems)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, InternalEvt.on_bagpack_guide_click, self.OnClickPreview)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.item_list_data = nil
    self:PlayHallBgm()

    if self.show_get_role_cor ~= nil then
        coroutine.stop(self.show_get_role_cor)
    end
    Event.Brocast(InternalEvt.on_bagpack_view_close)
end

--界面销毁
function M:OnDestroy()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end
function M:PlayHallBgm()
    SoundManager.StopAudioByType(SoundType.PreVoice)
    GameHelper.PlayDefaultBGM()
    --[[--重新播回正常bgm
    local use_bgm_id = self.bagpackModel:GetEquipID(ItemType.HallBGM)
    local audio_src = CommonHelper.GetBgmRes(ItemType.HallBGM, use_bgm_id)
    if not SoundManager.IsPlayBgMusic(audio_src) then
        SoundManager.PlayBgMusic(audio_src)
    end]]
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOnKeyRecover()

    --批量回收
    local uiElemsBinder = self.uiElemsBinder
    self.is_doing_batch = true
    self.allSelectToggle:SetSelect(true)
    self.onlyShowHaveToggle:SetSelect(true)
    self:SetToggleShowNotHaveGoods(true,nil,true)
    uiElemsBinder.batchNode:SetActive(true)
    uiElemsBinder.equipNode:SetActive(false)
    uiElemsBinder.matCurNode:SetActive(false)
    uiElemsBinder.recoverNode:SetActive(false)
    uiElemsBinder.cakeNode:SetActive(false)
    uiElemsBinder.giftBagNode:SetActive(false)
    uiElemsBinder.emptyNode:SetActive(false)
    self.onlyShowHaveToggle:DisableEditor(true)
    self:SelectBatchAll()
    self.item_list_view:ReloadDatas()
    self:RefreshBatchInfo()
end

function M:SelectBatchAll()

    self.select_batch_ids = {}
    -- 选中所有已经拥有的道具
    local select_tab_idx = self.cur_select_tab_idx
    local aim_list_data = self:GetItemListDataByMenuType(select_tab_idx)
    for k, v in pairs(aim_list_data or {}) do
        local item_cfg = Configuration.item_config[v.itemID]
        if item_cfg and item_cfg.is_lock == 0 and item_cfg.type == EnumDefine.ItemType.Gift then
            local id = v.itemID
            self.select_batch_ids[id] = true
        end
    end
end

function M:RefreshBatchInfo()

    local select_tab_idx = self.cur_select_tab_idx
    local aim_list_data = self:GetItemListDataByMenuType(select_tab_idx)

    local can_rec_num = 0 --真正能回收的数量
    for k, v in pairs(aim_list_data or {}) do
        local cfg = Configuration.item_config[v.itemID]
        if cfg and cfg.is_lock == 0 then
            can_rec_num = can_rec_num + 1
        end
    end

    local num = 0
    for k, v in pairs(self.select_batch_ids or {}) do
        if v then
            num = num + 1
        end
    end

    local batchElemsBinder = self.batchElemsBinder

    if num == can_rec_num then
        --全选
        self.allSelectToggle:SetSelect(true)
    else
        self.allSelectToggle:SetSelect(false)
    end

    local _, get_num, all_num = self:GetBatchSelectItems()
    batchElemsBinder.hasSelectNum.text = string.format("%s", all_num)
    batchElemsBinder.canGetTxtNum.text = get_num
    local batch_state = num > 0 and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    batchElemsBinder.batchOKBtn:SetState(batch_state)
end

function M:GetBatchSelectItems()

    local select_tab_idx = self.cur_select_tab_idx
    local aim_list_data = self:GetItemListDataByMenuType(select_tab_idx)
    local res = {}
    local get_num = 0
    local item_num = 0
    for k, v in pairs(aim_list_data or {}) do
        local item_cfg = Configuration.item_config[v.itemID]
        if self.select_batch_ids[v.itemID] and v.num > 0 and item_cfg.is_lock == 0 and item_cfg.type == EnumDefine.ItemType.Gift then
            local item = { itemID = v.itemID, num = v.num }
            table.insert(res, item)
            item_num = item_num + v.num
            get_num = get_num + (v.recycleNum * v.num)
        end
    end
    return res, get_num, item_num
end

function M:OnDoubleClick()
    local item_data, item_cfg = self:GetCurSelectItem()
    if item_data == nil or item_data.num <= 0 or (not CommonHelper.IsEquip(item_cfg.type)) then
        return
    end

    self:OnClickUse()
end

function M:CheckNewPoolDrawJump(itemID)
    if itemID == 10035 then
        --专向十连抽卡券使用跳转
        ---@type ShopModel
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        local isNewPoolCanOpen = shopModel:IsNewPoolCanOpen()
        if not isNewPoolCanOpen then
            CommonHelper.ShowTips(i18NStr.DRAW_RECOMMENDED_END)
            return
        end
        UIHelper.ShowView(UIViewDef.Draw, nil, nil, EnumDefine.CardPoolType.NewbePool)
        self:OnClickClose()
        return
    end
    return false
end

function M:OnClickUse()
    CommonHelper.GameFlowLog("aciton_bag_use_click")
    local item_data, item_cfg = self:GetCurSelectItem()
    if item_data.itemID == EnumDefine.ItemID.AiLogCoin then
        UIHelper.ShowView(UIViewDef.Log)
        self:Close()
        return
    end
    if item_data.itemID == EnumDefine.ItemID.SpSkinUpgrade then
        UIHelper.ShowView(UIViewDef.SkinSPUpdateSelect)
        return
    end
    if self:CheckNewPoolDrawJump(item_data.itemID) then
        return
    end
    if item_data == nil or item_data.num <= 0 then
        return
    end
    --装饰品骚逻辑!!
    local item_type = item_cfg.type
    local isForceHideBtn = item_type == ItemType.HallBGM or item_type == ItemType.SceneEffect or item_type == ItemType.HallBg or item_type == ItemType.ClickEff
    if isForceHideBtn then
        return
    end
    if item_type == ItemType.RankBGM then
        local rankBgmModel = self.hallDiyDesignModel:GetRankBgmDesignModel()
        if rankBgmModel > 0 then
            return
        end
    end


    if item_cfg.is_can_equip == 1 then
        local isRadom = self:CheckItemTypeIsRadom(item_data.itemID)
        if isRadom then
            if item_cfg.type == ItemType.Gallery then
                if item_data.isEquip then
                    if self:CheckIsCanUnloadGallery() then
                        self.bagpackModel:batchItemEquip(item_cfg.type,{item_data.itemID},false)
                    else
                        CommonHelper.ShowTips(i18NStr.error_code_361)
                    end
                else
                    self.bagpackModel:batchItemEquip(item_cfg.type,{item_data.itemID},true)
                end
            else
                CommonHelper.ShowTips(i18NStr.error_code_910)
            end

        else
            if item_cfg.type == ItemType.Gallery then
                if item_data.isEquip then
                    if self:CheckIsCanUnloadGallery() then
                        self.bagpackModel:batchItemEquip(item_cfg.type,{item_data.itemID},false)
                    else
                        CommonHelper.ShowTips(i18NStr.error_code_361)
                    end
                else
                    self.bagpackModel:batchItemEquip(item_cfg.type,{item_data.itemID},true)
                end

            elseif item_cfg.type == ItemType.Emoji then
                if item_data.isEquip then
                    self.bagpackModel:batchItemEquip(item_cfg.type,{item_data.itemID},false)
                else
                    self.bagpackModel:batchItemEquip(item_cfg.type,{item_data.itemID},true)
                end
             
            else
                if item_data.isEquip then
                    ItemHelper.ItemUse(item_data.itemID)
                else
                    self.bagpackModel:equipItem(item_data.itemID)
                end
            end
        end
    else
        --其他物品，货币碎片，活动道具获得的
        ItemHelper.ItemUse(item_data.itemID)
    end
end

function M:OnClickBgmPlay()
    --预览
    local item_info = self:GetCurSelectItem()
    local id = item_info.itemID
    --local item_cfg = Configuration.item_config[id]
    CommonHelper.ShowEquiPreview(id, nil, true)
    --if not CommonHelper.IsAnyBGM(item_cfg.type) then
    --    CommonHelper.ShowEquiPreview(id, nil, true)
    --    return
    --end
    --local item_cfg = Configuration.item_config[id]
    --if item_cfg then
    --    UIHelper.ShowView(UIViewDef.BgmPreview, id, nil)
    --end
end

function M:OnClickPreview()
    local item_info = self:GetCurSelectItem()
    local id = item_info.itemID
    CommonHelper.ShowEquiPreview(id)
end

--去觉醒
function M:OnClickToWake()
    UIHelper.ShowView(UIViewDef.RoleCharging)
end

--去获取
function M:OnClickToGet()
    local item_info = self:GetCurSelectItem()
    local id = item_info.itemID
    UIHelper.ShowView(UIViewDef.GoodsGetWayInfo, id)
end

function M:OnClickChangeDesignBtn()
    --装饰品骚逻辑!!
    local item_info,item_cfg = self:GetCurSelectItem()
    if item_info then
        if item_cfg.type == ItemType.RankBGM or item_cfg.type == ItemType.LZBGM then
            UIHelper.ShowView(UIViewDef.DecoratDesign,1)
        else
            --跳去大厅自定义编辑
            UIHelper.ShowView(UIViewDef.HallDiyDesignMain)
            --Event.Brocast(InternalEvt.force_cancle_red)
            self:OnClickClose()
        end
    end
end

--卸下
function M:OnClickTakeOff()
    local item_info = self:GetCurSelectItem()
    if item_info then
        local id = item_info.itemID
        if item_info.itemType == ItemType.Gallery then
            if self:CheckIsCanUnloadGallery() then
                self.bagpackModel:batchItemEquip(item_info.itemType,{id},false)
            else
                CommonHelper.ShowTips(i18NStr.error_code_361)
            end
        elseif item_info.itemType == ItemType.Emoji then
            self.bagpackModel:batchItemEquip(item_info.itemType,{id},false)
        else
            self.bagpackModel:unloadEquip(id)
        end
    end
end

function M:SetToggleShowNotHaveGoods(is_select,go,isRecover)
    self.show_not_have_goods = is_select
    self:UpdateSelectMenu()
    if isRecover then
        return
    end
    csharp.PlayerPrefs.SetInt("bag_isOnlyShowHave",is_select and 1 or 0)
end

function M:CheckIsCanUnloadGallery()
    local all_list = self.gallery_list_view.list_data;
    local equipCount = 0;
    for i, v in pairs(all_list or {}) do
        if v.num > 0 and v.isEquip == true then
            equipCount = equipCount + 1
            if equipCount >= 2 then
                return true;
            end
        end
    end
    return false;
end

function M:CheckIsAllGalleryEquip()
    local all_list = self.gallery_list_view.list_data;
    for i, v in pairs(all_list or {}) do
        if v.num > 0 and v.isEquip == false then
            return false;
        end
    end
    return true;
end

function M:SetToggleAllGallerySelect(is_select)
    self.all_gallery_selected = is_select
    if self.all_gallery_selected then
        local equip_infos = self.bagpackModel:GetEquipInfo(ItemType.Gallery);
        if equip_infos then
            self.pre_gallery_ids = TableUtil.CloneTable(equip_infos.RandItemIDs);
        end
        local all_list = self.gallery_list_view.list_data;
        local equip_list = {};
        for i, v in pairs(all_list or {}) do
            if v.num > 0 and v.isEquip == false then
                table.insert(equip_list, v.itemID)
            end
        end
        self.bagpackModel:batchItemEquip(ItemType.Gallery,equip_list,true,true)
    else
        local unload_list = {};
        local equip_infos = self.bagpackModel:GetEquipInfo(ItemType.Gallery);
        for i, v in pairs(equip_infos.RandItemIDs) do
            if equip_infos.ItemID ~= v then
                table.insert(unload_list, v)
            end
        end
        if #unload_list == #equip_infos.RandItemIDs then--若果全卸载至少保留一个默认的
            for i, v in pairs(unload_list) do
                if v == 38001 then
                    table.remove(unload_list, i)
                    break;
                end
            end
        end
        if #unload_list > 0 then
            self.bagpackModel:batchItemEquip(ItemType.Gallery,unload_list,false)
        end
    end
end

function M:UpdateSelectMenu()

    local select_tab_idx = self.cur_select_tab_idx
    local uiElemsBinder = self.uiElemsBinder
    self.uiElemsBinder.showOwnToggle:SetActive(select_tab_idx ~= 1)
    local aim_list_data = self:GetItemListDataByMenuType(select_tab_idx)
    local aim_view = nil
    local aim_go = nil
    local include_data = false

    uiElemsBinder.itemListView:SetActive(false)
    uiElemsBinder.musicListView:SetActive(false)
    uiElemsBinder.sceneListView:SetActive(false)
    uiElemsBinder.effectListView:SetActive(false)
    uiElemsBinder.cardListView:SetActive(false)
    uiElemsBinder.galleryListView:SetActive(false)
    uiElemsBinder.tableStyleListView:SetActive(false)
    uiElemsBinder.emojiListView:SetActive(false)

    if select_tab_idx == MenuType.Music then
        --音乐
        aim_view = self.music_list_view
        aim_go = uiElemsBinder.musicListView
    elseif select_tab_idx == MenuType.Scene then
        aim_view = self.scene_list_view
        aim_go = uiElemsBinder.sceneListView
    elseif select_tab_idx == MenuType.Effect then
        aim_go = uiElemsBinder.effectListView
        aim_view = self.effect_list_view
    elseif select_tab_idx == MenuType.Card then
        aim_go = uiElemsBinder.cardListView
        aim_view = self.card_list_view
    elseif select_tab_idx == MenuType.Gallery then
        --画廊
        aim_view = self.gallery_list_view
        aim_go = uiElemsBinder.galleryListView
        include_data = true
    elseif select_tab_idx == MenuType.TableButtonStyle then
        aim_go = uiElemsBinder.tableStyleListView
        aim_view = self.tableStyle_list_view
        include_data = true
    elseif select_tab_idx == MenuType.Emoji then
        aim_go = uiElemsBinder.emojiListView
        aim_view = self.emoji_list_view
    else
        --其他
        include_data = true
        aim_view = self.item_list_view
        aim_go = uiElemsBinder.itemListView
    end

    self.cur_select_id = self:GetDefaultSelectItemId(select_tab_idx, aim_list_data)
    if not self.is_doing_batch then
        self:UpdateSelectItem()
    else
        self.select_batch_ids = {}
        self:RefreshBatchInfo()
    end

    --容错
    aim_list_data = aim_list_data or {}
    local is_empty = #aim_list_data <= 0 and include_data
    uiElemsBinder.empty_node:SetActive(is_empty)
    aim_go:SetActive(not is_empty)
    if include_data then
    
        aim_view:UpdateListData(aim_list_data or {})
    else
        aim_view:ReloadDatas()
    end
    self:CheckShowGalleryAllSelect(select_tab_idx);
    self:CheckGuideClickShow(select_tab_idx)
end

function M:CheckGuideClickShow(select_tab_idx)
    --引导检测
    if select_tab_idx == MenuType.Lizhi or select_tab_idx == MenuType.TableCloth or select_tab_idx == MenuType.Card or select_tab_idx == MenuType.TableEdge then
        local isShowGuide = GameModules.ModelMgr:GetModel(EModelType.RedDotModel):GetRedDotState(EnumDefine.RedPointEnum.BackpackGuide)
        if isShowGuide then
            UIHelper.ShowView(UIViewDef.BackPackGuide)
        end
    end
end

function M:GetDefaultSelectItemId(menu_idx, datas)
    if menu_idx == MenuType.Tools or menu_idx == MenuType.Gift or menu_idx == MenuType.Awake then
        if self.cur_select_id ~= nil then
            for k, v in pairs(datas or {}) do
                if v.itemID == self.cur_select_id then
                    return v.itemID
                end
            end
        end
        if datas and datas[1] then
            return datas[1].itemID
        end
    elseif menu_idx == MenuType.Gallery then
        local equipInfo = self.bagpackModel:GetEquipInfo(ItemType.Gallery)
        for k, v in pairs(datas or {}) do
            if v.itemID == equipInfo.ItemID then
                return v.itemID
            end
        end
    elseif menu_idx == MenuType.Emoji then
        local equipInfo = self.bagpackModel:GetEquipInfo(ItemType.Emoji)
        for k, v in pairs(datas or {}) do
            if v.itemID == equipInfo.ItemID then
                return v.itemID
            end
        end
    else
        for k, v in pairs(datas or {}) do
            if v and v.isEquip then
                return v.itemID
            end
        end
    end
end

function M:OnClickItem(go, item_info, from_menu_type)
    self.cur_select_id = item_info.data.itemID
    if self.is_doing_batch then
        local id = self.cur_select_id
        local item_cfg = Configuration.item_config[id]
        if item_info.data.num > 0 and item_cfg and item_cfg.is_lock == 0 then
            --选中还是反选
            if self.select_batch_ids[id] then
                self.select_batch_ids[id] = nil
            else
                self.select_batch_ids[id] = true
            end
            self:RefreshBatchInfo()
        end
    else
        self:UpdateSelectItem()
    end

    self:ReloadViewDatas(from_menu_type)
end

-----蛋糕------------------------------------------------------------------------start

function M:OnClickAddCake()
    local item_info = self:GetCurSelectItem()
    if self.open_cake_num >= item_info.num then
        return
    end
    self.open_cake_num = self.open_cake_num + 1
    self:UpdateCakeInfo()
end

function M:OnClickReduceCake()
    if self.open_cake_num <= 1 then
        return
    end
    self.open_cake_num = self.open_cake_num - 1
    self:UpdateCakeInfo()
end

function M:OnClickMaxCake()
    local item_info = self:GetCurSelectItem()
    if self.open_cake_num >= item_info.num then
        return
    end
    self.open_cake_num = item_info.num
    self:UpdateCakeInfo()
end

function M:OnClickOpenCake()
    local item_info, item_cfg = self:GetCurSelectItem()
    if item_cfg.type == EnumDefine.ItemType.ProbGiftBag then
        self.bagpackModel:openGiftBag(nil, self.open_cake_num, item_info.itemID)
    else
        self.bagpackModel:openItem(item_info.itemID, self.open_cake_num)
    end
end

function M:OnOpenItem(items, req_data)
    local rewards = items
    local awards = {}
    for _, award_data in ipairs(rewards or {}) do
        awards[_] = { itemID = award_data.itemID, num = award_data.num, category = award_data.category }
    end
    CommonHelper.ShowReward(awards)
    self.bagpackModel:userItemList()
end

function M:UpdateCakeInfo()
    local item_info = self:GetCurSelectItem()
    local cakeElemsBinder = self.cakeElemsBinder
    cakeElemsBinder.addCakeNum.text = self.open_cake_num
    if self.open_cake_num <= 1 then
        cakeElemsBinder.reduceCakeBtn:SetState(EnumDefine.ButtonState.Gray)
    else
        cakeElemsBinder.reduceCakeBtn:SetState(EnumDefine.ButtonState.Normal)
    end

    if self.open_cake_num >= item_info.num then
        cakeElemsBinder.maxCakeBtn:SetState(EnumDefine.ButtonState.Gray)
        cakeElemsBinder.addCakeBtn:SetState(EnumDefine.ButtonState.Gray)
    else
        cakeElemsBinder.maxCakeBtn:SetState(EnumDefine.ButtonState.Normal)
        cakeElemsBinder.addCakeBtn:SetState(EnumDefine.ButtonState.Normal)
    end
end

-----蛋糕------------------------------------------------------------------------------end


-------礼物--------------------------------------------------------------------------------
function M:OnClickSend()
    UIHelper.ShowView(UIViewDef.RoleCharging)
end

function M:OnClickRecycle()
    local item_data = self:GetCurSelectItem()
    UIHelper.ShowView(UIViewDef.GoodsRecycle, item_data)
end

function M:OnClickGiftBagOpen()
    local item_info,item_cfg = self:GetCurSelectItem()
    if item_info ~= nil then
        if item_cfg and item_cfg.type == ItemType.ExchangeGift then
            UIHelper.ShowView(UIViewDef.DesignSelectBox, item_info)
        else
            if item_info.giftContent and item_info.giftContent[1].itemModule == 4 then
                UIHelper.ShowView(UIViewDef.TitleGiftSelect, item_info)
            else
                UIHelper.ShowView(UIViewDef.GiftSelect, item_info)
            end
        end
    end
end

--点击装饰方案按钮
function M:OnClickDesignBtn()
    UIHelper.ShowView(UIViewDef.DecoratDesign, 1)
end

function M:OnClickCloseBatch()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.batchNode:SetActive(false)
    self:UpdateSelectItem()
    self.select_batch_ids = {}
    self.is_doing_batch = false
    self.item_list_view:ReloadDatas()
    self.onlyShowHaveToggle:DisableEditor(false)
    local isOnlyShowHave = csharp.PlayerPrefs.GetInt("bag_isOnlyShowHave",0) == 1
    self.show_not_have_goods = isOnlyShowHave
    self.onlyShowHaveToggle:SetSelect(self.show_not_have_goods)
end

function M:OnClickBatchOk()
    local select_items, get_num, _ = self:GetBatchSelectItems()
    UIHelper.ShowView(UIViewDef.GoodsBatchConfirm, get_num, select_items)
end

function M:OnSelectAllItems(is_select, idx)

    if is_select then
        self:SelectBatchAll()
    else
        self.select_batch_ids = {}
    end
    self.item_list_view:ReloadDatas()
    self:RefreshBatchInfo()
end

function M:OnInitMenuItem(item_info)
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickMenu, item_info)
end

function M:OnUpdateMenuItem(item_info, data, data_idx)

    local ele = item_info.elemsBinder
    local menu_names = {
        i18NStr.BAG_MENU_1,
        i18NStr.BAG_MENU_2,
        i18NStr.BAG_MENU_3,
        i18NStr.BAG_MENU_5,
        i18NStr.BAG_MENU_6,
        i18NStr.BAG_TAB_NAME_10,
        i18NStr.BAG_MENU_11,
        i18NStr.BAG_MENU_8,
        i18NStr.BAG_MENU_9,
        i18NStr.BAG_TAB_NAME_12,
        i18NStr.BAG_TAB_NAME_13,
        i18NStr.BAG_MENU_12,
        i18NStr.BAG_MENU_10,
        i18NStr.BAG_TAB_NAME_11,
    }
    local is_select = self.cur_select_tab_idx == data_idx
    local color_idx = is_select and 1 or 2
    ele.name_txt.text = menu_names[data_idx]
    ele.name_txt.color = menu_colors[color_idx]
    ele.select:SetActive(is_select)

    if self.is_cut_out then
        ele.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
    else
        ele.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
    end
    ele.select_img:SetNativeSize()
end

function M:OnClickMenu(go, item_info)
    local menu_idx = item_info.data_idx
    if menu_idx ~= self.cur_select_tab_idx then
        self.recoverElemsBinder.oneKeyRecycleBtn:SetActive(menu_idx == MenuType.Gift)
        self.cur_select_tab_idx = menu_idx
        self.cur_select_id = nil
        self:UpdateSelectMenu()
        self.menu_list_view:ReloadDatas()
        if self.is_doing_batch then
            self:OnClickCloseBatch()
        end
    end
end

function M:OnInitTableStyleItem(item_info)
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
    UITools.AddSelfDoubleClickHandle(self, item_info.itemGo, self.OnDoubleClick)
end
function M:OnUpdateTableStyleItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_cfg = Configuration.item_config[data.itemID]
    local btns = elemsBinder.btns;
    local lan_name = string.format("_language_%s", "btns")
    local lan_keys = elemsBinder[lan_name]
    local btnsTra = nil;
    local baseWid = 240;
    for idx, lan_key in pairs(lan_keys) do
        UIHelper.LoadTableBtnsIcon(btns[idx],lan_key,self.uiResLoaderCmptCache,true,data.itemID)
        if btnsTra == nil then
            btnsTra = btns[idx].transform.parent;
            local spriteWid = btns[idx].transform.rect.width;
            if spriteWid - baseWid > 1 then
                btnsTra.localScale = Vector3.one *  (baseWid/spriteWid)*1.02;-- 美术要求特殊处理适应大小的逻辑
            else
                btnsTra.localScale = Vector3.one;
            end
        end
    end

    elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_ItemBg, item_cfg.res_name);

    if self.cur_select_id ~= nil and self.cur_select_id == data.itemID then
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.select:SetActive(false)

    end
    if data.isEquip then
        elemsBinder.radomFlag:SetActive(true)
        elemsBinder.radomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignDetail", "backpack_frame_using_small")
        elemsBinder.useText.text = i18NStr.CBARACTER_USE_BTN
    else
        elemsBinder.radomFlag:SetActive(false)
    end
    local is_own = data.num > 0
    elemsBinder.unHave:SetActive(not is_own)
    elemsBinder.locked:SetActive(not is_own)
end

function M:OnInitItem(item_info)
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
    UITools.AddSelfDoubleClickHandle(self, item_info.itemGo, self.OnDoubleClick)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    self:SetItemShow(elemsBinder, data)
end

function M:SetItemShow(elemsBinder, data)
    local item_cfg = Configuration.item_config[data.itemID]
    if item_cfg == nil then
        return
    end

    if self.is_doing_batch then
        local is_batch_select = self.select_batch_ids[data.itemID]
        elemsBinder.selectBatch:SetActive(is_batch_select == true)
        elemsBinder.select:SetActive(false)
        local is_lock = item_cfg.is_lock == 1
        elemsBinder.batchMask:SetActive(is_lock)
    else

        if self.cur_select_id ~= nil and self.cur_select_id == data.itemID then
            elemsBinder.select:SetActive(true)
        else
            elemsBinder.select:SetActive(false)
        end
        elemsBinder.selectBatch:SetActive(false)
        elemsBinder.batchMask:SetActive(false)
    end

    local item_type = item_cfg.type
    local is_own = data.num > 0
    local is_can_equip = CommonHelper.IsEquip(item_type)
    if item_type == ItemType.Tablecloth then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == ItemType.SpecialEffect or item_type == ItemType.LiZhiEffect or item_type == ItemType.MingpaiEff then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == ItemType.TableEdge then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.75, 0.75, 0.75)
    elseif item_type == ItemType.SceneEffect or item_type == ItemType.HallBg or item_type == ItemType.ClickEff or item_type == ItemType.Emoji then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    else
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    end
    elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    elemsBinder.icon:SetNativeSize()
    elemsBinder.lockRoot:SetActive(item_cfg.is_lock == 1)
    elemsBinder.unHave:SetActive(not is_own)
    elemsBinder.locked:SetActive(not is_own)
    if elemsBinder.audioFlag then
        elemsBinder.audioFlag:SetActive(false)
    end
    local numStr = (is_can_equip or data.num <= 0) and "" or data.num
    if data.itemID == EnumDefine.VirtualItemID.Coin or data.itemID == EnumDefine.VirtualItemID.Ticket or data.itemID == EnumDefine.VirtualItemID.OutfitTokens then
        if numStr == "" then
            elemsBinder.numTxt.text = ""
        else
            elemsBinder.numTxt.text = FormatUtil.FormatAmout7(numStr)
        end
    else
        elemsBinder.numTxt.text = numStr
    end
    local isRadom = self:CheckItemIsRadom(data.itemID)
    local isTypeRadom = self:CheckItemTypeIsRadom(data.itemID)
    --装饰品骚逻辑 ！！！
    if item_type == ItemType.HallBGM or item_type == ItemType.SceneEffect or item_type == ItemType.HallBg or item_type == ItemType.ClickEff or item_type == ItemType.RankBGM then
        local isUse = false
        local audioFlagModel = -1
        if item_type == ItemType.RankBGM then
            audioFlagModel = self.hallDiyDesignModel:GetCurUseAudioDesignModel(item_type,data.itemID)
        elseif item_type == ItemType.HallBGM then
            audioFlagModel = self.hallDiyDesignModel:GetCurUseAudioDesignModel(item_type,data.itemID)
        else
            isUse = self.hallDiyDesignModel:IsUseDesign(item_type,data.itemID)
        end
        elemsBinder.radomFlag:SetActive(isUse)
        if isUse then
            elemsBinder.radomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignDetail", "backpack_frame_using_small")
            elemsBinder.useText.text = i18NStr.CBARACTER_USE_BTN
        end
        if audioFlagModel >= 0 and elemsBinder.audioFlag then
            elemsBinder.audioFlag:SetActive(true)
            elemsBinder.audioModelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",self.hallDiyDesignModel:GetAudioPlayModelImgNotNum(audioFlagModel))
        end
        return
    end

    if isTypeRadom then
        if isRadom then
            elemsBinder.radomFlag:SetActive(true)
            elemsBinder.radomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignDetail", "backpack_frame_random_small")
            elemsBinder.useText.text = i18NStr.RANDOM_LOGO_DISPLAY
        else
            elemsBinder.radomFlag:SetActive(false)
        end
    else
        if data.isEquip then
            elemsBinder.radomFlag:SetActive(true)
            elemsBinder.radomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignDetail", "backpack_frame_using_small")
            elemsBinder.useText.text = i18NStr.CBARACTER_USE_BTN
        else
            elemsBinder.radomFlag:SetActive(false)
        end
    end
end

--region 画廊

function M:OnUpdateGalleryItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    self:SetGalleryItemShow(elemsBinder, data)
end

function M:SetGalleryItemShow(elemsBinder, data)
    local item_cfg = Configuration.item_config[data.itemID]
    if item_cfg == nil then
        return
    end
    elemsBinder.bgmTag:SetActive(data.itemID == EnumDefine.BgmBindGallery.Anni3)
    elemsBinder.multTag:SetActive(data.itemID == EnumDefine.BgmBindGallery.Anni4 or data.itemID == EnumDefine.BgmBindGallery.Anni45)
    elemsBinder.select:SetActive(self.cur_select_id ~= nil and self.cur_select_id == data.itemID)
    elemsBinder.mask:SetActive(data.num <= 0)
    elemsBinder.lock:SetActive(data.num <= 0)
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopNewGallery, "gallery_bg_show_" .. data.itemID)
    elemsBinder.bg:SetNativeSize()
    local isEquip = self:CheckItemIsUsed(data.itemID)
    elemsBinder.flagStateObj:SetActive(isEquip)
    elemsBinder.flagText.text = i18NStr.CBARACTER_USE_BTN
    if data.limitedStartTime and data.limitedEndTime and data.limitedStartTime > 0 and data.limitedEndTime > 0 then
        local time = data.limitedEndTime - CommonHelper.GetCurrSrvTime()
        local d,h,m = DateUtil.TimeToDMS(data.limitedEndTime);
        elemsBinder.timeObj:SetActive(time > 0)
        elemsBinder.timeTxt.text = string.format(i18NStr.title_display_time_left, d,h,m)
    else
        elemsBinder.timeObj:SetActive(false)
    end
end

--endregion

function M:CheckItemIsRadom(itemId)
    local item_cfg = Configuration.item_config[itemId]
    if item_cfg == nil then
        return false
    end
    local item_type = item_cfg.type
    local equipInfo = self.bagpackModel:GetEquipInfo(item_type)
    if equipInfo and equipInfo.IsRand then
        for i, id in pairs(equipInfo.RandItemIDs) do
            if id == itemId then
                return true
            end
        end
    end
    return false
end

function M:CheckItemTypeIsRadom(itemId)
    local item_cfg = Configuration.item_config[itemId]
    if item_cfg == nil then
        return false
    end
    local item_type = item_cfg.type
    local equipInfo = self.bagpackModel:GetEquipInfo(item_type)
    return equipInfo and (equipInfo.IsRand and item_type ~= ItemType.Gallery and item_type ~= ItemType.Emoji) or false--Emoji不随机，画廊的随机不算真的随机
end

function M:CheckItemIsUsed(itemId)
    local item_cfg = Configuration.item_config[itemId]
    if item_cfg == nil then
        return false
    end
    local item_type = item_cfg.type
    local equipInfo = self.bagpackModel:GetEquipInfo(item_type)

    if equipInfo == nil then
        return false
    end
    if item_type == ItemType.Gallery then
        for i, v in pairs(equipInfo.RandItemIDs) do
            if v == itemId then
                return true;
            end
        end
        return false;

    elseif item_type == ItemType.Emoji then
        for i, v in pairs(equipInfo.RandItemIDs) do
            if v == itemId then
                return true;
            end
        end
        return false;
    else
        return equipInfo.ItemID == itemId
    end

end

function M:OnInitClassFlyItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.header)
    UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickClassHeaderItem, item_info)
end

function M:OnUpdateClassFlyItem(item_info, fly_data, data_idx)

    local elemsBinder = item_info.elemsBinder
    elemsBinder.headerName.text = i18NStr[fly_data.header_name]
    local datas, has_num = self:GetClassListByType(fly_data)
    local is_show_body = elemsBinder.arrowDown.gameObject.activeSelf
    elemsBinder.hasNum.text = string.format("%s%s/%s", i18NStr.title_display_owned, has_num, #datas)
    elemsBinder.body.gameObject:SetActive(#datas > 0 and is_show_body)

    local parent = elemsBinder.body.transform
    for i = 0, parent.childCount - 1 do
        local old = parent:GetChild(i)
        if i + 1 > #datas then
            old.gameObject:SetActive(false)
        end
    end

    for idx, data in pairs(datas or {}) do
        local go = UIHelper.GetChildObj(elemsBinder.body, elemsBinder.scrollItem, idx)
        local ele = CommonHelper.GetUIElemBinder(go)
        --事件
        UITools.RemoveSelfClickHandle(self, ele.scrollItem)
        local tb = {}
        tb.data = data
        UITools.AddSelfClickHandle(self, ele.scrollItem, self.OnClickItem, tb, fly_data.menu_type)
        self:SetItemShow(ele, data)
        UITools.AddSelfDoubleClickHandle(self, ele.scrollItem, self.OnClickUse)
    end
end

function M:OnClickClassHeaderItem(go, item_info)

    local elemsBinder = item_info.elemsBinder
    local is_show_body = elemsBinder.arrowDown.gameObject.activeSelf
    local datas, _ = self:GetClassListByType(item_info.data)
    elemsBinder.body.gameObject:SetActive(not is_show_body and #datas > 0)
    elemsBinder.arrowDown:SetActive(not is_show_body)
    elemsBinder.arrow:SetActive(is_show_body)
end

function M:GetClassListByType(data)
    local aim_data = {}
    local has_num = 0
    local aim = data.menu_type
    if self.menu_inner_datas_with_not_have and self.menu_inner_datas_with_not_have[aim] then
        local datas = self.menu_inner_datas_with_not_have[aim]
        for k, v in pairs(datas) do
            if self.show_not_have_goods then
                if v and v.itemType == data.item_type and v.num > 0 then
                    table.insert(aim_data, v)
                    has_num = has_num + 1
                end
            else
                if v and v.itemType == data.item_type then
                    table.insert(aim_data, v)
                    if v.num > 0 then
                        has_num = has_num + 1
                    end
                end
            end

        end
    end
    return aim_data, has_num
end

function M:UpdateSelectItem()
    local uiElemsBinder = self.uiElemsBinder
    local item_info = self:GetCurSelectItem()
    uiElemsBinder.giftBagNode:SetActive(false)
    uiElemsBinder.cakeNode:SetActive(false)
    uiElemsBinder.equipNode:SetActive(false)
    uiElemsBinder.recoverNode:SetActive(false)
    uiElemsBinder.matCurNode:SetActive(false)
    uiElemsBinder.emptyNode:SetActive(false)
    self.equipElemsBinder.takeOffTxt.text = i18NStr.BAG_TO_TAKE_OFF
    if self.cur_select_id == nil or item_info == nil then
        uiElemsBinder.emptyNode:SetActive(true)
        return
    end
    local is_own = item_info.num > 0
    local item_cfg = Configuration.item_config[item_info.itemID]
    local is_lock = item_cfg.is_lock == 1
    --是否拥有渠道获取
    local getways = item_cfg.getways
    if item_cfg.id == 15025 then
        --七日桌布要单独处理
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
        if activityModel ~= nil and activityModel:GetActivityData(EnumDefine.ActivityType.NewerChallenge) ~= nil then
            --新用户
        else
            getways = {};
        end
    end

    local can_get_way = false
    --这里由服务器控制，哪些物品不可获得
    if self.bagpackModel:CheckNotGetFromNetData(item_info.itemID) then
        can_get_way = false
    else
        can_get_way = ItemHelper.CheckItemGetWay(getways, item_info.itemID)
    end

    local limit_state = (not can_get_way) and (not is_own)
    local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
    local short_name = item_cfg.name
    short_name = get_goods_short_name(item_cfg.name, split_char,item_cfg.id)

    local equipElemsBinder = self.equipElemsBinder
    local preview_type = CommonHelper.CheckPreviewType(item_cfg.type)
    equipElemsBinder.bgmPlayBtn:SetActive(preview_type == 1)
    equipElemsBinder.previewBtn:SetActive(preview_type == 2)

    if (item_cfg.type == ItemType.Awaken or speecial_waken_material[item_info.itemID]) and item_info.itemID ~= 32001 then
        --觉醒材料
        uiElemsBinder.matCurNode:SetActive(true)
        local matCurElem = self.matCurElemsBinder
        matCurElem.goodsName.text = short_name
        matCurElem.goodsDesc.text = item_cfg.des
        matCurElem.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        matCurElem.toWakeBtn:SetActive(is_own)
        matCurElem.toGetBtn.gameObject:SetActive(not is_own and not limit_state)
        matCurElem.useBtn:SetActive(false)
        matCurElem.exBtn:SetActive(false)
        matCurElem.getWay.gameObject:SetActive(limit_state)
    elseif item_cfg.type == ItemType.Currency or item_cfg.type == ItemType.ChangeName then
        --其他各种货币

        uiElemsBinder.matCurNode:SetActive(true)
        local matCurElem = self.matCurElemsBinder
        matCurElem.goodsName.text = short_name
        matCurElem.goodsDesc.text = item_cfg.des
        matCurElem.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        matCurElem.toWakeBtn:SetActive(false)
        if item_info.itemID == EnumDefine.VirtualItemID.Ticket or item_info.itemID == EnumDefine.VirtualItemID.Coin or item_info.itemID == EnumDefine.VirtualItemID.OutfitTokens then
            matCurElem.toGetBtn.gameObject:SetActive(true)
        else
            matCurElem.toGetBtn.gameObject:SetActive(not is_own and not limit_state)
        end
        matCurElem.getWay.gameObject:SetActive(limit_state)
        matCurElem.useBtn:SetActive(is_own and item_cfg.btn == 1)
        matCurElem.exBtn:SetActive(is_own and item_cfg.btn == 2)
        if item_info.itemID == EnumDefine.ItemID.AiLogCoin then
            matCurElem.useBtn:SetActive(true)
        end
        if item_info.itemID == EnumDefine.ItemID.SpSkinUpgrade then
            matCurElem.useBtn:SetActive(true)
        end
        --服饰8折
        if item_info.itemID == EnumDefine.ItemID.SkinGiftBagCoupon or item_info.itemID == EnumDefine.ItemID.SkinGiftBagCoupon2 then
            local cur_time = CommonHelper.GetCurrSrvTime()
            local left_time = item_info.expiredAt - cur_time
            if left_time > 0 then
                matCurElem.getWay.gameObject:SetActive(true)
                local d,h,m = get_time_step(left_time )
                local time_str = string.format(i18NStr.STAMP_CARD_TIME,d,h)
                matCurElem.getWay.text = time_str
            end
        end

    elseif item_cfg.is_can_equip == 1 then
        --可装备道具
        uiElemsBinder.equipNode:SetActive(true)
        local equipElemsBinder = self.equipElemsBinder
        --是否是牌面
        equipElemsBinder.goodsName.text = item_cfg.id == 38019 and item_cfg.name or  short_name
        equipElemsBinder.goodsDesc.text = item_cfg.des
        equipElemsBinder.useBtn.gameObject:SetActive(true)
        if item_info.isEquip then
            if item_cfg.type == ItemType.Gallery then
                equipElemsBinder.takeOffBtn:SetActive(true)
                equipElemsBinder.takeOffTxt.text = i18NStr.BAG_TO_GALLERY_TAKE_OFF
                equipElemsBinder.useBtn.gameObject:SetActive(false)

            elseif item_cfg.type == ItemType.Emoji then
                equipElemsBinder.takeOffBtn:SetActive(true)
                equipElemsBinder.takeOffTxt.text = i18NStr.BAG_TO_GALLERY_TAKE_OFF
                equipElemsBinder.useBtn.gameObject:SetActive(false)
            else
                equipElemsBinder.useBtnTxt.text = i18NStr.CBARACTER_USE_BTN
                equipElemsBinder.useBtn:SetState(EnumDefine.ButtonState.Gray)
                equipElemsBinder.takeOffBtn:SetActive(false)
            end
        else
            equipElemsBinder.useBtnTxt.text = i18NStr.BAG_EQUIP_BTN
            equipElemsBinder.useBtn:SetState(EnumDefine.ButtonState.Normal)
            equipElemsBinder.takeOffBtn:SetActive(false)
        end



        local item_type = item_cfg.type
        if item_type == ItemType.SpecialEffect or item_type == ItemType.LiZhiEffect or item_type == ItemType.MingpaiEff
                or item_type == ItemType.Tablecloth or item_type == ItemType.SceneEffect or item_type == ItemType.ClickEff
                or item_type == ItemType.HallBg or item_type == ItemType.Gallery
        then
            equipElemsBinder.goodsIcon.gameObject:SetActive(false)
            equipElemsBinder.skillFrame.gameObject:SetActive(true)
            equipElemsBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        else
            equipElemsBinder.goodsIcon.gameObject:SetActive(true)
            equipElemsBinder.skillFrame.gameObject:SetActive(false)
            equipElemsBinder.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        end
        equipElemsBinder.bgmTag:SetActive( item_cfg.id == EnumDefine.BgmBindGallery.Anni3)
        equipElemsBinder.multTag:SetActive( item_cfg.id == EnumDefine.BgmBindGallery.Anni4 or item_cfg.id == EnumDefine.BgmBindGallery.Anni45)
        equipElemsBinder.goodsIcon:SetNativeSize()
        equipElemsBinder.getWay.gameObject:SetActive(limit_state)

        if item_cfg.id == 14086 or item_cfg.id == 15057 then
            equipElemsBinder.getWay.text = i18NStr.item_get_ways_46
        elseif item_cfg.id == 38008 then
            equipElemsBinder.getWay.text = i18NStr.BAG_LIMIT_USE
        else
            equipElemsBinder.getWay.text = i18NStr.BAG_LIMIT_GET
        end

        local isRadom = self:CheckItemTypeIsRadom(item_info.itemID)
        if isRadom then
            equipElemsBinder.useBtn.gameObject:SetActive(false)
        else
            equipElemsBinder.useBtn.gameObject:SetActive(is_own)
        end
        equipElemsBinder.changeDesignBtn:SetActive(false)
        equipElemsBinder.changeDesignTxt.text = i18NStr.Change_Skip_Button
        local isForceHideBtn = item_type == ItemType.HallBGM or item_type == ItemType.SceneEffect or item_type == ItemType.HallBg or item_type == ItemType.ClickEff or item_type == ItemType.RankBGM
        if isForceHideBtn then --装饰品骚逻辑!!
            if item_type == ItemType.SceneEffect or item_type == ItemType.HallBg or item_type == ItemType.ClickEff then
                local isEquip = self:CheckItemIsUsed(item_info.itemID)
                if isEquip then
                    equipElemsBinder.radomFlag:SetActive(true)
                    equipElemsBinder.radomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignDetail", "backpack_frame_using_small")
                    equipElemsBinder.useText.text = i18NStr.CBARACTER_USE_BTN
                else
                    equipElemsBinder.radomFlag:SetActive(false)
                end
            else
                equipElemsBinder.radomFlag:SetActive(false)
            end
            equipElemsBinder.useBtn.gameObject:SetActive(false)
            equipElemsBinder.toGetBtn.gameObject:SetActive(not is_own and not limit_state)
            local equipElemsBinder = self.equipElemsBinder
            local preview_type = CommonHelper.CheckPreviewType(item_cfg.type)
            equipElemsBinder.bgmPlayBtn:SetActive(preview_type == 1)
            if item_type ~= ItemType.HallBg and item_type ~= ItemType.SceneEffect and item_type ~= ItemType.ClickEff then
                equipElemsBinder.previewBtn:SetActive(false)
            end
            --骚上加骚,这几个装饰品更特殊一点，点到正在使用的装饰品是有可能出现跳转到对应方案取修改的情况
            local isShowJumpDesignBtn
            if item_type == ItemType.SceneEffect or item_type == ItemType.HallBg or item_type == ItemType.ClickEff then
                isShowJumpDesignBtn = is_own
            elseif item_type == ItemType.HallBGM then
                isShowJumpDesignBtn = is_own
            elseif item_type == ItemType.RankBGM then
                local audioPlayModel = self.hallDiyDesignModel:GetRankBgmDesignModel(item_type,item_cfg.id)
                isShowJumpDesignBtn = audioPlayModel > 0 and is_own
                if audioPlayModel <= 0 then
                    equipElemsBinder.useBtn.gameObject:SetActive(is_own)
                end
            end
            equipElemsBinder.changeDesignBtn:SetActive(isShowJumpDesignBtn)
            return
        end
        equipElemsBinder.toGetBtn.gameObject:SetActive(not is_own and not limit_state)

        if item_type == EnumDefine.ItemType.Gallery then
            --限时使用的画廊；限时未获得
            if item_info.isEquip and item_info.limitedStartTime and item_info.limitedEndTime and item_info.limitedStartTime > 0 and item_info.limitedEndTime > 0 then
                equipElemsBinder.toGetBtn.gameObject:SetActive(true)
                equipElemsBinder.useBtn.gameObject:SetActive(false)
                equipElemsBinder.takeOffBtn:SetActive(false)
            end
        end

        local isEquip = self:CheckItemIsUsed(item_info.itemID)
        local isTypeRadom = self:CheckItemTypeIsRadom(item_info.itemID)
        if isTypeRadom then
            local isRadom = self:CheckItemIsRadom(item_info.itemID)
            if isRadom then
                if item_type == ItemType.LZBGM then
                    equipElemsBinder.changeDesignBtn:SetActive(true)
                end
                equipElemsBinder.radomFlag:SetActive(true)
                equipElemsBinder.radomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignDetail", "backpack_frame_random_small")
                equipElemsBinder.useText.text = i18NStr.RANDOM_LOGO_DISPLAY
            else
                equipElemsBinder.radomFlag:SetActive(false)
            end
        else
            if isEquip then
                equipElemsBinder.radomFlag:SetActive(true)
                equipElemsBinder.radomFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignDetail", "backpack_frame_using_small")
                equipElemsBinder.useText.text = i18NStr.CBARACTER_USE_BTN
            else
                equipElemsBinder.radomFlag:SetActive(false)
            end
        end

    elseif item_cfg.type == ItemType.Gift then
        --礼物（可回收道具）
        local recoverElemsBinder = self.recoverElemsBinder
        uiElemsBinder.recoverNode:SetActive(true)
        recoverElemsBinder.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        recoverElemsBinder.goodsName.text = short_name
        recoverElemsBinder.haveNode:SetActive(is_own)
        recoverElemsBinder.toGetBtn.gameObject:SetActive(not is_own and not limit_state)
        recoverElemsBinder.recycleBtn.gameObject:SetActive(not is_lock)
        recoverElemsBinder.goodsDesc.text = item_cfg.des
        recoverElemsBinder.recDesc.gameObject:SetActive(not is_lock)
        recoverElemsBinder.getWay.gameObject:SetActive(limit_state)
        recoverElemsBinder.sendBtn.gameObject:SetActive(true)
    elseif item_cfg.id == 9000 then
        -- 一番抵扣劵(BAD)
        local recoverElemsBinder = self.recoverElemsBinder
        local isExpired = item_info.isExpired --是否过期
        if isExpired then
            uiElemsBinder.recoverNode:SetActive(true)
            recoverElemsBinder.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            recoverElemsBinder.haveNode:SetActive(is_own)
            recoverElemsBinder.toGetBtn.gameObject:SetActive(not is_own and not limit_state)
            recoverElemsBinder.getWay.gameObject:SetActive(limit_state)
            recoverElemsBinder.sendBtn.gameObject:SetActive(false)
            recoverElemsBinder.goodsName.text = short_name
            recoverElemsBinder.goodsDesc.text = item_cfg.des
            recoverElemsBinder.recDesc.gameObject:SetActive(not is_lock)
        else
            uiElemsBinder.matCurNode:SetActive(true)
            local matCurElem = self.matCurElemsBinder
            matCurElem.goodsName.text = short_name
            matCurElem.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            matCurElem.toWakeBtn:SetActive(false)
            matCurElem.toGetBtn.gameObject:SetActive(not is_own and not limit_state)
            matCurElem.getWay.gameObject:SetActive(limit_state)
            matCurElem.useBtn:SetActive(is_own and item_cfg.btn == 1)
            matCurElem.exBtn:SetActive(is_own and item_cfg.btn == 2)
            if item_info.expiredAt > 0 then
                matCurElem.goodsDesc.text = string.format(item_cfg.des, os.date("%Y/%m/%d", item_info.expiredAt))
            else
                matCurElem.goodsDesc.text = item_cfg.des
            end
        end
    elseif can_open_batch[item_cfg.id] ~= nil or item_cfg.type == EnumDefine.ItemType.ProbGiftBag then
        --概率礼包
        -----蛋糕 or 概率礼包
        local cakeElemsBinder = self.cakeElemsBinder
        uiElemsBinder.cakeNode:SetActive(true)
        cakeElemsBinder.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        cakeElemsBinder.goodsName.text = short_name
        cakeElemsBinder.addCakeNum.text = self.open_cake_num
        cakeElemsBinder.goodsDesc.text = item_cfg.des
        self.open_cake_num = 1
        cakeElemsBinder.addNumNode:SetActive(item_cfg.type ~= EnumDefine.ItemType.ProbGiftBag or can_open_batch[item_cfg.id] ~= nil)
        self:UpdateCakeInfo()
    elseif item_cfg.type == ItemType.GiftBag or item_cfg.type == ItemType.OptionalGift or item_cfg.type == ItemType.ExchangeGift then
        --礼包
        uiElemsBinder.giftBagNode:SetActive(true)
        local giftBagBinder = self.giftBagBinder
        giftBagBinder.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        giftBagBinder.goodsName.text = short_name
        giftBagBinder.goodsDesc.text = item_cfg.des
        giftBagBinder.toGetBtn.gameObject:SetActive(not is_own and not limit_state)
        giftBagBinder.getWay.gameObject:SetActive(limit_state)
        if item_cfg.type == ItemType.ExchangeGift then
            giftBagBinder.openTxt.text = i18NStr.BAG_TO_USE
        else
            giftBagBinder.openTxt.text = i18NStr.SUMMER_GOODS_OPEN
        end
    else
        --道具
        uiElemsBinder.matCurNode:SetActive(true)
        local matCurElem = self.matCurElemsBinder
        matCurElem.goodsName.text = short_name
        matCurElem.goodsDesc.text = item_cfg.des
        matCurElem.goodsIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        matCurElem.toWakeBtn:SetActive(false)
        matCurElem.toGetBtn.gameObject:SetActive(false)
        matCurElem.getWay.gameObject:SetActive(limit_state)
        matCurElem.useBtn:SetActive(is_own and item_cfg.btn == 1)
        matCurElem.exBtn:SetActive(is_own and item_cfg.btn == 2)
    end

end

function M:GetCurSelectItem()
    if self.cur_select_id == nil then
        return
    end
    --当前选中的物品id
    local select_id = self.cur_select_id
    local select_tab = self.cur_select_tab_idx
    local item_cfg = Configuration.item_config[select_id]
    if item_cfg == nil then
        return
    end
    local aim_item = nil
    local list = self:GetItemListDataByMenuType(select_tab)
    for k, v in pairs(list or {}) do
        if v and v.itemID == select_id then
            aim_item = v
            break
        end
    end
    return aim_item, item_cfg
end

--NetEvt
function M:OnUserItemList(data, req_data)

   
    --请求某一个物品数量
    if req_data.itemsID ~= nil then
        for _, itemID in ipairs(req_data.itemsID) do
            for k, v in pairs(self.all_item_datas or {}) do
                if v.itemID == itemID then
                    v.num = 0
                    break
                end
            end
        end

        local aim = nil
        for _, item in pairs(data or {}) do
            for k, v in pairs(self.all_item_datas or {}) do
                if v.itemID == item.itemID then
                    self.all_item_datas[k] = item
                    aim = self.all_item_datas[k]
                    break
                end
            end
        end

        self.item_list_view:ReloadDatas()
    else
        self.all_item_datas = data
    end
    --去掉货币类型 分类型展示
    local item_list_data = {}
    for _, item_info in ipairs(self.all_item_datas) do
        local it_cfg = Configuration.item_config[item_info.itemID]
        if it_cfg and it_cfg.bag_show_type ~= EnumDefine.BagShowType.Never and item_info.num > 0 then
            table.insert(item_list_data, item_info)
        end
    end

    --一般物品分类(拥有)
    self.menu_inner_datas_with_not_have = {}
    local temp_have_items = {}

    for k, v in pairs(show_menus_config) do
        self.menu_inner_datas_with_not_have[k] = {}
        temp_have_items[k] = {}
    end

    for idx, item in pairs(item_list_data) do
        local item_cfg = Configuration.item_config[item.itemID]
        local menu_idx = get_menu_idx_by_item_type(item_cfg.type)
        if speecial_waken_material[item.itemID] then
            menu_idx = 3
        end

        if special_gift_items[item.itemID] then
            menu_idx = 2
        end
        table.insert(self.menu_inner_datas_with_not_have[menu_idx], item)
        local id = item.itemID
        temp_have_items[menu_idx][id] = true
    end

    --构造包含未拥有的物品
    for k, item in pairs(show_menus_config) do
        if k ~= 1 then
            local aim_list = self.menu_inner_datas_with_not_have[k] or {}
            for _, v in pairs(item) do
                local all_items = self.bagpackModel:GetAllItemByType(v)
                for _, it in pairs(all_items or {}) do
                    if not temp_have_items[k][it.id] and self.bagpackModel:CanItemShow(it.id) then
                        local item_temp = self:CreateNotHaveItemTemp(it)
                        table.insert(aim_list, item_temp)
                    end
                end
            end
        end
    end

    --礼物tab下物品需要排序
    self:SortGiftItems(self.menu_inner_datas_with_not_have[MenuType.Gift])
    self:SortAwkenItems(self.menu_inner_datas_with_not_have[MenuType.Awake])
    --总碎片数量
    self.recoverElemsBinder.allRecNum.text = self.bagpackModel:GetItemNum(EnumDefine.VirtualItemID.GiftGold)
    self.item_list_data = item_list_data
    self:UpdateSelectMenu()
    self:UpdateEmojiLimitCount()   
end

function M:UpdateEmojiLimitCount()
    local uiElemsBinder = self.uiElemsBinder
    --表情包数量
    local own_count = 0
    local item_list = self.bagpackModel:GetItemListByType(EnumDefine.ItemType.Emoji)
    for k,v in pairs(item_list or {}) do
        if v.isEquip then
            own_count = own_count +1
        end
    end
    local str = string.format("%s/%s",own_count,12)
    uiElemsBinder.emojiEquipLimit.text = string.format(i18NStr.BAG_EQUIP_LIMIT_DISPLAY,str)
end

function M:SortAwkenItems(list)

    if list == nil then
        return
    end
    table.sort(list, function(a, b)
        local own_a = a.num > 0
        local own_b = b.num > 0
        if own_a == true and own_b == false then
            return true
        elseif own_a == false and own_b == true then
            return false
        elseif own_a == true and own_b == true then
            return a.itemID > b.itemID
        else
            return a.itemID > b.itemID
        end
    end)
end

function M:SortGiftItems(list)
    if list == nil then
        return
    end
    table.sort(list, function(a, b)
        --可回收在前，高雀感在前
        local own_a = a.num > 0
        local own_b = b.num > 0

        local config_a = Configuration.item_config[a.itemID]
        local config_b = Configuration.item_config[b.itemID]
        local lock_a = false
        local lock_b = false
        local quality_a = EnumDefine.ItemQualitySample[config_a.frame]
        local quality_b = EnumDefine.ItemQualitySample[config_b.frame]

        local is_special_bag_a = config_a.type ~= EnumDefine.ItemType.Gift
        local is_special_bag_b = config_b.type ~= EnumDefine.ItemType.Gift
        local is_special_gift_a = quality_a == 5
        local is_special_gift_b = quality_b == 5
        if config_a and config_a.is_lock == 1 then
            lock_a = true
        end
        if config_b and config_b.is_lock == 1 then
            lock_b = true
        end

        if is_special_bag_a == true and is_special_bag_b == false then
            return true
        elseif is_special_bag_b == true and is_special_bag_a == false then
            return false
        else
            local both_own = own_a and own_b
            if is_special_gift_a == true and is_special_gift_b == false and both_own then
                return true
            elseif is_special_gift_a == false and is_special_gift_b == true and both_own then
                return false
            elseif is_special_gift_a == true and is_special_gift_b == true and both_own then
                return a.itemID > b.itemID
            else
                if own_a == true and own_b == false then
                    return true
                elseif own_a == false and own_b == true then
                    return false
                elseif own_a == true and own_b == true then

                    local feel_a = a.feelValue or 0
                    local feel_b = b.feelValue or 0

                    if lock_a == false and lock_b == true then
                        return true
                    elseif lock_a == true and lock_b == false then
                        return false
                    elseif (lock_a == false and lock_b == false) or (lock_a == true or lock_b == true) then
                        if feel_a > feel_b then
                            return true
                        elseif feel_a < feel_b then
                            return false
                        else
                            return a.itemID > b.itemID
                        end
                    end
                else
                    if lock_a == false and lock_b == true then
                        return true
                    elseif lock_a == true and lock_b == false then
                        return false
                    else
                        if quality_a > quality_b then
                            return true
                        elseif quality_a < quality_b then
                            return false
                        else
                            return a.itemID > b.itemID
                        end
                    end
                end
            end
        end
    end)
end

function M:CreateNotHaveItemTemp(item_cfg)
    local item = {}
    item.recycleNum = item_cfg.recycle_num
    item.isExpired = false
    item.num = 0
    item.isEquip = false
    item.label = 0
    item.giftContent = {}
    item.itemType = item_cfg.type
    item.name = item_cfg.name
    item.itemID = item_cfg.id
    return item
end

function M:OnRecycleGift(data, req_data)
    if req_data.isAll then
        self.cur_select_id = nil
    else
        if self.cur_select_id ~= nil then
            local item_info = self:GetCurSelectItem()
            for k, v in pairs(req_data.items or {}) do
                if item_info and item_info.itemID == v.itemID then
                    if v.num >= item_info.num then
                        self.cur_select_id = nil
                        break
                    end
                end
            end
        end
    end

    self.bagpackModel:userItemList()
    CommonHelper.ShowTips(i18NStr.BAG_RECYCLE_SUCCESS)
end

function M:OnEquipItem(data, req_data)
    --装扮内 同时只会装扮一个
    local cfg_item = Configuration.item_config[req_data.itemID]
    local findCount = 0;
    for _, item_info in ipairs(self.item_list_data) do

        if req_data.itemIDs and #req_data.itemIDs > 0 then--画廊可以同时装备多个
            for i, itemID in pairs(req_data.itemIDs) do
                if item_info.itemID == itemID then
                    item_info.isEquip = true
                    findCount = findCount + 1
                    if findCount >= #req_data.itemIDs then
                        break
                    end
                end
            end
        else
            if item_info.itemID == req_data.itemID then
                item_info.isEquip = true
            else
                if item_info.itemType == cfg_item.type then
                    item_info.isEquip = false
                end
            end
        end

    end
    self:UpdateSelectItem()
    self:ReloadViewDatas()
    self:UpdateEmojiLimitCount()
    if req_data.itemType == ItemType.Gallery then
        CommonHelper.ShowTips(i18NStr.BAG_EQUIP_GALLERY_SUCCESS)
    else
        CommonHelper.ShowTips(i18NStr.BAG_EQUIP_SUCCESS)
    end

end

function M:OnUnLoadEquip(data, req_data)
    --牌面卸下
    local findCount = 0;
    for _, item_info in ipairs(self.item_list_data) do
        if req_data.itemIDs and #req_data.itemIDs > 0 then
            for _, itemID in ipairs(req_data.itemIDs) do
                if item_info.itemID == itemID then
                    item_info.isEquip = false
                    findCount = findCount + 1
                    if findCount >= #req_data.itemIDs then
                        break
                    end
                end
            end
            if findCount >= #req_data.itemIDs then
                break
            end
            CommonHelper.ShowTips(i18NStr.AVATAR_TIPS_GALLERY_SUCCESS_REMOVE)
        else
            if item_info.itemID == req_data.itemID then
                item_info.isEquip = false
                break
            end
        end
    end
    self:UpdateSelectItem()
    self:UpdateEmojiLimitCount()
    self:ReloadViewDatas()
end

--判断要刷新哪一个列表
function M:ReloadViewDatas(from_menu_type)
    local select_tab_idx = from_menu_type or self.cur_select_tab_idx
    local aim_view = nil
    --音乐
    if select_tab_idx == MenuType.Music then
        aim_view = self.music_list_view
    elseif select_tab_idx == MenuType.Scene then
        aim_view = self.scene_list_view
    elseif select_tab_idx == MenuType.Effect then
        aim_view = self.effect_list_view
    elseif select_tab_idx == MenuType.Card then
        aim_view = self.card_list_view
    elseif select_tab_idx == MenuType.Gallery then
        aim_view = self.gallery_list_view
    elseif select_tab_idx == MenuType.TableButtonStyle then
        aim_view = self.tableStyle_list_view
    elseif select_tab_idx == MenuType.Emoji then
        aim_view = self.emoji_list_view
    else
        aim_view = self.item_list_view
    end
    if aim_view then
        aim_view:ReloadDatas()
    end
    self:CheckShowGalleryAllSelect(select_tab_idx);
end

function M:CheckShowGalleryAllSelect(select_tab_idx)
    if select_tab_idx == MenuType.Gallery then
        if self:CheckIsAllGalleryEquip() then
            self.galleryAllToggle:SetSelect(true)
        else
            self.galleryAllToggle:SetSelect(false)
        end
    end
end

--统一刷物品
function M:OnUpdateItems()
    self.bagpackModel:userItemList()
end

function M:OnCMDRefreshCurrency() 
    if  self.cur_select_tab_idx == 1 then
        self.item_list_view:ReloadDatas()
    end
end

function M:OnOpenGiftBag(data, req_data, itemData)
    if itemData then
        --概率礼包
        local awards = {}
        local get_role_id = nil
        for k, v in pairs(itemData.itemsInfo or {}) do
            if v and v.itemModule == EnumDefine.Category.Role then
                get_role_id = v.itemID
            elseif v and v.itemModule == EnumDefine.Category.Item then
                table.insert(awards, { itemID = v.itemID, num = v.num })
            end
        end
        if get_role_id ~= nil then
            local is_re_get = false --是否重复获得
            for k, role_id in pairs(itemData.rolesID or {}) do
                if role_id == get_role_id then
                    is_re_get = true
                    break
                end
            end
            if self.show_get_role_cor ~= nil then
                coroutine.stop(self.show_get_role_cor)
            end
            self.show_get_role_cor = coroutine.start(self.ShowGetRoleCor, self, get_role_id, 0, 0, is_re_get, awards)
        else
            if #awards > 0 then
                CommonHelper.ShowReward(awards)
            end
        end
    end
    self.bagpackModel:userItemList()
end

function M:ShowGetRoleCor(role_id, skin_id, model, is_re_get, awards)
    local args = { { role_id = role_id, skin_id = skin_id, model = model, is_wake = false, exist = is_re_get } }
    UIHelper.ShowView(UIViewDef.DrawCard, args)
    if is_re_get then
        --是否重复获得
        coroutine.wait(7)
        if #awards > 0 then
            CommonHelper.ShowReward(awards)
        end
        coroutine.wait(4)
        UIHelper.HideView(UIViewDef.DrawCard)
        UIHelper.HideView(UIViewDef.Reward)
    else
        coroutine.wait(9)
        UIHelper.HideView(UIViewDef.DrawCard)
        if #awards > 0 then
            CommonHelper.ShowReward(awards)
        end
    end
end

--根据menuid 来获取展示在这个menu 下的所有物品列表
function M:GetItemListDataByMenuType(menu_type)
    local aim_data = nil
    if self.menu_inner_datas_with_not_have then
        aim_data = self.menu_inner_datas_with_not_have[menu_type]
    end

    local new_data = {}
    if self.show_not_have_goods then
        for k, v in pairs(aim_data) do
            if v and v.num > 0 then
                table.insert(new_data, v)
            end
        end
        aim_data = new_data
    end
    return aim_data
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.empty_txt.text = i18NStr.BAG_ITEMS_EMPTY
    uiElemsBinder.empty_txt2.text = i18NStr.BAG_DES_EMPTY
    uiElemsBinder.showOwnTxt.text = i18NStr.BAG_ONLY_SHOW_HAVE
    uiElemsBinder.title.text = i18NStr.BAG_SYS_TIT

    --可回收礼物
    local recoverElemsBinder = self.recoverElemsBinder
    recoverElemsBinder.oneKeyRecycleTxt.text = i18NStr.BAG_BATCH_REC
    recoverElemsBinder.recycleTxt.text = i18NStr.RECOVER_BTN_NAME
    recoverElemsBinder.sendTxt.text = i18NStr.BAG_TO_SEND
    recoverElemsBinder.toGetTxt.text = i18NStr.BAG_TO_GET
    recoverElemsBinder.recDesc.text = i18NStr.REC_DESC_TIP
    recoverElemsBinder.getWay.text = i18NStr.BAG_LIMIT_GET

    -----蛋糕
    local cakeElemsBinder = self.cakeElemsBinder
    cakeElemsBinder.openCakeTxt.text = i18NStr.SUMMER_GOODS_OPEN
    --这里要把Max字体缩小
    local useBtnTxt = cakeElemsBinder.maxCakeBtn.transform:Find("UseBtnTxt")
    if useBtnTxt then
        useBtnTxt:GetComponent("Text").fontSize = 34
    end

    --礼包
    local giftBagBinder = self.giftBagBinder
    giftBagBinder.getWay.text = i18NStr.BAG_LIMIT_GET
    giftBagBinder.toGetTxt.text = i18NStr.BAG_TO_GET
    giftBagBinder.openTxt.text = i18NStr.SUMMER_GOODS_OPEN


    --材料和货币
    local matCurElem = self.matCurElemsBinder
    matCurElem.toWakeTxt.text = i18NStr.BAG_TO_WAKE
    matCurElem.toGetTxt.text = i18NStr.BAG_TO_GET
    matCurElem.useBtnTxt.text = i18NStr.BAG_TO_USE
    matCurElem.exBtnTxt.text = i18NStr.BAG_TO_EX
    matCurElem.getWay.text = i18NStr.BAG_LIMIT_GET

    --装备
    local equipElemsBinder = self.equipElemsBinder
    equipElemsBinder.getWay.text = i18NStr.BAG_LIMIT_GET
    equipElemsBinder.useBtnTxt.text = i18NStr.BAG_TO_USE
    equipElemsBinder.toGetText.text = i18NStr.BAG_TO_GET
    equipElemsBinder.takeOffTxt.text = i18NStr.BAG_TO_TAKE_OFF

    ---批量处理
    local batchElemsBinder = self.batchElemsBinder
    batchElemsBinder.batchTitle.text = i18NStr.BAG_GIFT_BATCH_REC
    batchElemsBinder.batchDesc.text = i18NStr.BAG_GIFT_BATCH_REC_DESC
    batchElemsBinder.allSelectTxt.text = i18NStr.BAG_ALL_SELECT
    batchElemsBinder.hasSelectTxt.text = i18NStr.BAG_HAS_SELECT
    batchElemsBinder.canGetTxt.text = i18NStr.BAG_CAN_GET
    batchElemsBinder.batchOkTxt.text = i18NStr.BAG_BATCH_REC

    --使用img
    local SceneEle = CommonHelper.GetUIElemBinder(uiElemsBinder.sceneFlyItem)
    local SceneItem = CommonHelper.GetUIElemBinder(SceneEle.scrollItem)
    LocalizationUtil.UpdateUILanguage(SceneItem)

    local MusicEle = CommonHelper.GetUIElemBinder(uiElemsBinder.musicFlyItem)
    local MusicItem = CommonHelper.GetUIElemBinder(MusicEle.scrollItem)
    LocalizationUtil.UpdateUILanguage(MusicItem)

    local EffectEle = CommonHelper.GetUIElemBinder(uiElemsBinder.effectFlyItem)
    local EffectItem = CommonHelper.GetUIElemBinder(EffectEle.scrollItem)
    LocalizationUtil.UpdateUILanguage(EffectItem)

    local cardEle = CommonHelper.GetUIElemBinder(uiElemsBinder.cardFlyItem)
    local cardItem = CommonHelper.GetUIElemBinder(cardEle.scrollItem)
    LocalizationUtil.UpdateUILanguage(cardItem)
end

return M
