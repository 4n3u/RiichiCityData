--[[
    商城-特惠礼包
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local ShopBannerEvent = require "UIView/Shop/ShopBannerEvent"

local TAB_NUM = 3 --标签数量
local IconType = {
    daily     = 1, -- 每日福利
    draw      = 2, -- 招募专供
    cultivate = 3, -- 养成专供
    supply    = 4, -- 补给礼包
}
---@type UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    --标签栏
    self.tablistView = SimpleListView.new(self.uiElemsBinder.tabListContentRTran, self.uiElemsBinder.tabItemObj, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.tabInfoList = {}
    for i = 1, TAB_NUM do
        self.tabInfoList[i] = {
            title = "SHOP_GIFTBAG_TAB_TITLE_" .. i,
            subhead = "SHOP_GIFTBAG_TAB_SUBHEAD_" .. i,
        }
    end
    --物品列表    
    self.itemListView = SimpleListView.new(self.uiElemsBinder.itemContentRTran, self.uiElemsBinder.giftBagItemObj, self.OnInitItem, self.OnUpdateItem, self)
    if DeviceConfig.IS_WINDOW_CUTOUT and self.uiElemsBinder.contentListRTran then --刘海屏处理
        local vt2 = self.uiElemsBinder.contentListRTran.offsetMax
        vt2.x = vt2.x - DeviceConfig.DISPLAY_CUTOUT_VALUE.x
        self.uiElemsBinder.contentListRTran.offsetMax = vt2        
    end
end

function M:OnShow(defaultTabIdx)
    self.timerTable = TimerTable.new()
    self.selTabIdx = defaultTabIdx or 1
    self.tablistView:UpdateListData(self.tabInfoList)
end

function UIViewBase:OnRefresh()
    if self.productData then
        self.itemListView:UpdateListData({})
    end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.dmmPayCallback, self.OnDmmPayCallback)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    self.shopBannerEvent:Reset()
    self.shopBannerEvent = nil
    self:StopBannerTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnGetProductList(data)
    if data.firstLabel ~= EnumDefine.storeFirst.giftBag then
        return
    end
    self.productData = data
    self:RefreshProductList()
end

function M:OnDmmPayCallback()
    self.shopModel:getProductList(EnumDefine.storeFirst.giftBag, 0, true)
end

function M:RefreshProductList()
    if self.productData == nil then
        return
    end
    local filterList = {}
    if self.selTabIdx == 1 then
        filterList = self.productData.productList
    else
        local list = self.productData.productList
        for i = 1, #list do
            local item = list[i]
            if item.iconType == IconType.supply or item.iconType == self.selTabIdx then
                table.insert(filterList, item)
            end
        end
    end
    local normal = {}
    local sortResult = {}
    local empty = {};
    for k,v in pairs(filterList) do
        if v.itemID ~= 31008 then
            if v.exchangeLeft == 0 then
                table.insert(empty,v)
            else
                if v.itemID == EnumDefine.ItemID.DailyGift  then
                    table.insert(sortResult,v)
                else
                    table.insert(normal,v)
                end
            end
        end
    end    
    for k,v in pairs(normal) do
        table.insert(sortResult,v)
    end
    for k,v in pairs(empty) do
        table.insert(sortResult,v)
    end
    self.itemListView:UpdateListData({}) --先隐藏再刷新，确保动效切换标签时也能播放
    self.itemListView:UpdateListData(sortResult)
    self.itemListView:ScrollTo(1)
end

function M:OnInitTabItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTabItem, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local isSelect = data_idx == self.selTabIdx
    elemsBinder.select:SetActive(isSelect);
    elemsBinder.lineObj:SetActive(not isSelect and (data_idx~=TAB_NUM));
    local colorStr = isSelect and "<color=#ffffff>%s</color>" or "<color=#376993>%s</color>"
    elemsBinder.titleTxt.text = string.format(colorStr, i18NStr[data.title])
    colorStr = isSelect and "<color=#aecde0>%s</color>" or "<color=#91b9ce>%s</color>"
    elemsBinder.subheadTxt.text = string.format(colorStr, i18NStr[data.subhead])
end

function M:OnClickTabItem(go, item_info)
    self.selTabIdx = item_info.data_idx
    self.tablistView:ReloadDatas()    
    self:RefreshProductList()
end

function M:OnInitItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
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

function M:OnUpdateItem(item_info, data, data_idx) 
    local elemsBinder = item_info.elemsBinder
    elemsBinder.itemAnim.enabled = true
    elemsBinder.itemAnim:Update(-0.05*data_idx)
    local itemCfg = Configuration.item_config[data.itemID]
    local cur_language =  LocalizationUtil.GetLanguage()
    if cur_language == LanguageType.English then
        elemsBinder.classNameTxt.fontSize = 46
        elemsBinder.nameTxt.fontSize = 34
    elseif cur_language == LanguageType.Japanese then
        elemsBinder.classNameTxt.fontSize = 48
        elemsBinder.nameTxt.fontSize = 34
    else
        elemsBinder.classNameTxt.fontSize = 54
        elemsBinder.nameTxt.fontSize = 34
    end
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", itemCfg.giftBagBg)
    elemsBinder.iconImg.sprite = self.uiResLoaderCmptCache:LoadItem(itemCfg.icon)
    elemsBinder.iconImg:SetNativeSize()
    elemsBinder.classNameTxt.text = i18NStr["SHOP_GIFTBAG_TYPE_"..data.iconType]
    elemsBinder.nameTxt.text = itemCfg.name
    --标签:活动
    if data.labelType ~= EnumDefine.productLabel.empty then
        elemsBinder.fromTagObj:SetActive(true)
        elemsBinder.fromTxt.text = i18NStr.SHOP_ACT_TAG
    else
        elemsBinder.fromTagObj:SetActive(false)
    end
    --限时
    if data.leftTime ~= nil and data.leftTime > 0 then
        elemsBinder.timeBgObj:SetActive(true)
        elemsBinder.timeTxt.text = i18NStr.SHOP_GIFTPACK_TIMELIMIT
        local d,h,m = get_time_step( data.leftTime)
        local time_str
        if d > 0 then --显示天数
            time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
        else --显示小时
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
        end
        elemsBinder.timeTxt.text = time_str
    else
        elemsBinder.timeBgObj:SetActive(false)
    end
    --价格
    local buttonBgImgName = "button_bg_1"
    if data.productPrice ~= nil and data.productPrice ~= 0 then
        buttonBgImgName = "button_bg_2"
        --RMB购买价格，通过iap获取
        local product = self.payModel:GetProductWithID(data.productSKU)
        if product ~= nil and CommonHelper.IsOtherPay() == false then
            elemsBinder.priceTxt.text =  string.format("%s  %s",product.metadata.isoCurrencyCode, LuaUtil.NumToStr(product.metadata.localizedPrice))
        else
            local currency, price = self.payModel:GetCurCurrency(data.productSKU)
            if currency == EnumDefine.PayCurrency.USD then
                elemsBinder.priceTxt.text = string.format("%s  %.2f", currency,price)
            else
                elemsBinder.priceTxt.text = string.format("%s  %s",currency,math.floor(price))
            end
        end
    else
        if data.exchangeLeft == 0 then
            elemsBinder.priceTxt.text = i18NStr.SHOP_REC_FREE
        else
            elemsBinder.priceTxt.text = string.format("<color=#3d0909>%s</color>", i18NStr.SHOP_REC_FREE)
        end
    end
    --库存
    elemsBinder.stockTxt.text = ""
    elemsBinder.outTagObj:SetActive(false)
    if data.exchangeLeft ~= nil then
        elemsBinder.redPointObj:SetActive(data.exchangeLeft > 0 and data.itemID == EnumDefine.ItemID.DailyGift)        
        if  data.exchangeLeft == 0  then
            if data.itemID == EnumDefine.ItemID.DailyGift then --已经领取了盲盒
                self.shopModel:SetIsDailyNot(false)
                self.ParentView.menu_list_view:ReloadDatas()
            end
            elemsBinder.outTagObj:SetActive(true)
            buttonBgImgName = "button_bg_0"
        elseif data.exchangeLeft > 0  and not CommonHelper.IsEquip(itemCfg.type) then
            elemsBinder.stockTxt.gameObject:SetActive(true)
            elemsBinder.stockTxt.text = string.format(i18NStr.SHOP_IN_STOCK, data.exchangeLeft)
        end
    end
    elemsBinder.buttonBgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", buttonBgImgName)
end

function M:OnClickItem(go, item_info)
    if item_info.data.itemID == EnumDefine.ItemID.DailyGift then
        if item_info.data.isExchangeLimit then
            UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true, EnumDefine.storeFirst.giftBag)
        else
            self.shopModel:buyProduct(item_info.data.productID, 1)
        end
    else
        UIHelper.ShowView(UIViewDef.GiftExchange, item_info.data, EnumDefine.storeFirst.giftBag)
    end
    if item_info.data then
        local data = item_info.data
        if data.itemID == EnumDefine.ItemID.DailyGift then
            CommonHelper.GameFlowLog("shop2_goods_pack_free_click")
        else
            CommonHelper.GameFlowLog("shop2_goods_pack_item_click",data.itemID)
        end
    end
end

return M
