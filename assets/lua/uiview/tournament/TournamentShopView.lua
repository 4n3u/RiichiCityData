--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/10/24 17:05:11
    Comment: 大会战 商店界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(209 / 255, 209 / 255, 249 / 255, 1),
}

local sub_tab_colors = {
    Color.New(1, 1, 1, 1),
    Color.New(209 / 255, 209 / 255, 249 / 255, 1),
}

local shop_tab_config = {
    {
        tab_type = EnumDefine.storeFirst.scoreEquip,
        name  = "TOURNAMENT_SHOP_TAB_2",
        sub_tabs = {
            {sub_tab_type = EnumDefine.storeSecond.equipNormal, name = "TOURNAMENT_SHOP_SUBTAB_4"},
        }
    },
    {
        tab_type = EnumDefine.storeFirst.scoreGift,
        name  = "TOURNAMENT_SHOP_TAB_1",
        sub_tabs = {
            {sub_tab_type = EnumDefine.storeSecond.giftNormal, name = "TOURNAMENT_SHOP_SUBTAB_1"},
            {sub_tab_type = EnumDefine.storeSecond.giftSenior, name = "TOURNAMENT_SHOP_SUBTAB_2"},
            {sub_tab_type = EnumDefine.storeSecond.giftPrecious, name = "TOURNAMENT_SHOP_SUBTAB_3"},
            {sub_tab_type = EnumDefine.storeSecond.giftRare, name = "TOURNAMENT_SHOP_SUBTAB_4"},
        }
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    self.sub_tab_comp = MultiToggleComp.new(uiElemsBinder.sub_tab_list, 1, sub_tab_colors, self.OnSubTabChange, self)
    self.item_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.scrollItem, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, uiElemsBinder.rTPanel)
end

function M:OnShow(tab)
    --self.timerTable = TimerTable.new()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.shopModel = shopModel
    self.topcurrencyView:Show()
    local select_tab = tab or 1
    self:OnTabChange(select_tab)
    self.tab_comp:SetSelect(select_tab)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cur_select_tab_idx = nil
    self.cur_select_sub_tab_idx = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnTabChange(idx, pre_select_idx)
    self.cur_select_tab_idx = idx
    local shop_tab_cfg_item = shop_tab_config[idx]
    local uiElemsBinder = self.uiElemsBinder
    if shop_tab_cfg_item.sub_tabs ~= nil then
        self.cur_select_sub_tab_idx = 1
        self.sub_tab_comp:SetSelect(1)
        self.sub_tab_comp:ClearDisableItems()
        local sub_tab_len = #shop_tab_cfg_item.sub_tabs
        for i = 1, sub_tab_len do
            uiElemsBinder.sub_tab_list[i]:SetActive(true)
            local sub_cfg_item = shop_tab_cfg_item.sub_tabs[i]
            if sub_cfg_item.disable then
                self.sub_tab_comp:DisableItem(i)
            end
        end
        for i = sub_tab_len + 1, #uiElemsBinder.sub_tab_list do
            uiElemsBinder.sub_tab_list[i]:SetActive(false)
        end
        local sub_tab_names = shop_tab_cfg_item.sub_tab_names
        self.sub_tab_comp:UpdateName(sub_tab_names)
    end
    self:UpdateShopData()
end

function M:OnSubTabChange(idx, pre_select_idx)
    self.cur_select_sub_tab_idx = idx
    self:UpdateShopData()
end

function M:OnClickItem(go, item_info)
    --UIHelper.ShowView(UIViewDef.ItemTips, item_info.data, go.transform.position)

    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    --购买弹窗
    local item_cfg_item = Configuration.item_config[item_info.data.itemID]
    if CommonHelper.IsEquip(item_cfg_item.type) then
        UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data)
    else
        UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data, shop_tab_cfg_item.tab_type)
    end
end

function M:OnClickBuyItem(go, item_info)
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    --购买弹窗
    local item_cfg_item = Configuration.item_config[item_info.data.itemID]
    if CommonHelper.IsEquip(item_cfg_item.type) then
        UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data)
    else
        UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data, shop_tab_cfg_item.tab_type)
    end
end

function M:OnClickPlayPreview(go, item_info)
    local data = item_info.data
    local id = data.itemID
    CommonHelper.ShowEquiPreview(id,data)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)

    UITools.RemoveSelfClickHandle(self, elemsBinder.buyBtn)
    UITools.AddSelfClickHandle(self, elemsBinder.buyBtn, self.OnClickBuyItem, item_info)

    UITools.AddSelfClickHandle(self, elemsBinder.playBtn, self.OnClickPlayPreview,item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPlayPreview,item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder, self.uiResLoaderCmptCache)
    local item_cfg_item = Configuration.item_config[data.itemID]
    local item_type = item_cfg_item.type
    ItemHelper.UpdateItemData(elemsBinder, data, self.uiResLoaderCmptCache, "common_frame_skill", 1)
    if item_type == EnumDefine.ItemType.Gift then
        --礼物使用第二套背景
        elemsBinder.frame.gameObject:SetActive(false)
        elemsBinder.frame2.gameObject:SetActive(true)
        --elemsBinder.frame2.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg_item.frame2)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
        --是否有品质底图
        CommonHelper.SetQualitySprite(elemsBinder.frame2,item_cfg_item, self.uiResLoaderCmptCache)
    else
        elemsBinder.frame.gameObject:SetActive(false)
        elemsBinder.frame2.gameObject:SetActive(false)
        if item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.frame.gameObject:SetActive(true)
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
        end
    end
    
    elemsBinder.nameTxt.text = item_cfg_item.name
    elemsBinder.costNum.text = data.currencyNum
    if elemsBinder.soldOut ~= nil then
        elemsBinder.soldOut:SetActive(data.isExchangeLimit)
    end
     --是否需要预览按钮
     local preview_type = CommonHelper.CheckPreviewType(item_type)
     elemsBinder.playBtn:SetActive(preview_type == 1)
     elemsBinder.previewBtn:SetActive(preview_type == 2)
    --是否是锁定商品
    local is_lock = item_cfg_item.is_lock == 1 
    if elemsBinder.locked then
        elemsBinder.locked:SetActive(is_lock)
    end
    if CommonHelper.IsEquip(item_type) then
        if elemsBinder.skinOwn ~= nil then
            elemsBinder.skinOwn:SetActive(true)
        end
        if elemsBinder.otherLimit ~= nil then
            elemsBinder.otherLimit:SetActive(false)
        end
    else
        if elemsBinder.skinOwn ~= nil then
            elemsBinder.skinOwn:SetActive(false)
        end
        if elemsBinder.otherLimit ~= nil then
            elemsBinder.otherLimit:SetActive(true)
        end
    end
end

function M:UpdateShopData()
    if self.cur_select_tab_idx == nil or self.cur_select_sub_tab_idx == nil then
        return
    end
    local shopModel = self.shopModel
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_tab_idx]
    shopModel:getProductList(shop_tab_cfg_item.tab_type, sub_cfg_item.sub_tab_type)
    --test
    -- local test_itemids = {11030, 11031, 11032, 12001}
    -- local shop_datas = {}
    -- for i = 1, 2 do
    --     local sub_datas = {}
    --     shop_datas[i] = sub_datas
    --     for n = 1, 4 do
    --         local datas = {}
    --         sub_datas[n] = datas
    --         for j = 1, 30 do
    --             datas[j] = {itemID = test_itemids[n], price = 10}
    --         end
    --     end
    -- end

    --self.item_list_view:UpdateListData(shop_datas[self.cur_select_tab_idx][self.cur_select_sub_tab_idx])
end

function M:OnGetProductList(data, req_data)
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_tab_idx]

    if data.firstLabel == shop_tab_cfg_item.tab_type and data.secondLabel == sub_cfg_item.sub_tab_type then
        self.item_list_view:UpdateListData(data.productList)
        self.product_list = data.productList
    end
   
end

function M:OnBuyProduct(data, req_data)
    local shopModel = self.shopModel
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_tab_idx]
    shopModel:getProductList(shop_tab_cfg_item.tab_type, sub_cfg_item.sub_tab_type)

    if data ~= nil and #data > 0 then
        CommonHelper.ShowReward(data)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    local tab_names = {}
    for _, tab_cfg_item in ipairs(shop_tab_config) do
        tab_names[_] = i18NStr[tab_cfg_item.name]
        if tab_cfg_item.sub_tabs ~= nil then
            local sub_tab_names = {}
            tab_cfg_item.sub_tab_names = sub_tab_names
            for _, sub_cfg_item in ipairs(tab_cfg_item.sub_tabs) do
                sub_tab_names[_] = i18NStr[sub_cfg_item.name]
            end
        end
    end
    self.tab_comp:UpdateName(tab_names)
    self.sub_tab_comp:UpdateName(shop_tab_config[1].sub_tab_names)
    if self.IsShow and self.cur_select_tab_idx ~= nil then
        local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
        self.item_list_view:ReloadDatas()
        if shop_tab_cfg_item.sub_tab_names ~= nil then
            self.sub_tab_comp:UpdateName(shop_tab_cfg_item.sub_tab_names)
        end
    end
end

return M
