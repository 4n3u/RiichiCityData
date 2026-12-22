--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/7/17 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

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
    self.comeBackModel = GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.shop_list_data = {}
    self.activity_data = nil
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    self.comeBackModel:returnStore()
    self:OnReturnStore()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.returnStore, self.OnReturnStore)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

---------------------
function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
end

function M:OnUpdateShopItem(item_info,data,data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_cfg_item = Configuration.item_config[data.itemID]
    if item_cfg_item == nil then
        return 
    end
    local show_cfg = self.comeBackModel:GetGiftBagDisplayCfg(data.itemID)
    if show_cfg and show_cfg.isfree then
        elemsBinder.price.text = i18NStr.back_pack_free
    else
        if data.productPrice ~= nil and data.productPrice ~= 0 then
            --RMB购买价格
            --通过iap获取
            local product = self.payModel:GetProductWithID(data.productSKU)
            if product ~= nil and  CommonHelper.IsOtherPay() == false then
                elemsBinder.price.text = string.format("%s  %s",product.metadata.isoCurrencyCode, LuaUtil.NumToStr(product.metadata.localizedPrice))     
            else
                local currency, price,orinPrice = self.payModel:GetCurCurrency(data.productSKU)
                if currency == EnumDefine.PayCurrency.USD then
                    elemsBinder.price.text = string.format("%s  %.2f", currency,price)
                else
                    elemsBinder.price.text = string.format("%s  %s",currency,math.floor(price)) 
                end
            end
        end   
    end

   
    if show_cfg then
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackGiftBag",show_cfg.contentbg)
        elemsBinder.dir.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackGiftBag",show_cfg.dir)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)
        elemsBinder.icon:SetNativeSize()
        elemsBinder.shopName.text = string.format(show_cfg.color,item_cfg_item.name)
    end

     --限时
     if data.leftTime ~= nil and data.leftTime > 0 then
        local d,h,m = get_time_step( data.leftTime)
        local time_str
        if d > 0 then
            --显示天数
            time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
        else
            --显示小时
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
        end
        elemsBinder.lessTime.text = time_str
    else
        elemsBinder.lessTime.text = ""
    end

    --库存
    if data.exchangeLeft ~= nil then
        elemsBinder.lessCount.text = string.format(i18NStr.SHOP_IN_STOCK,math.max(0,data.exchangeLeft))
    end

    if data.isExchangeLimit then
        elemsBinder.done:SetActive(true)
    else
        elemsBinder.done:SetActive(false)
    end
end

function M:OnClickShopItem(go,item_info)
    local data = item_info.data 
    if data == nil then
        return
    end
    log("the data is %s",TableUtil.ToString(data))
    if data.isExchangeLimit then
        CommonHelper.GameFlowLog("back_buy_saleout_display",nil,data.itemID)
    else
        CommonHelper.GameFlowLog("back_buy_pack_click",nil,data.itemID)
    end
    UIHelper.ShowView(UIViewDef.ComeBackGiftBagInfo,item_info.data_idx, data)
end

function M:OnReturnStore(data,req_data)

    local shop_data = self.comeBackModel:GetShopData()
    if shop_data == nil then
        return
    end
    self.shop_list_data = shop_data.productList
    self.shop_list_view:UpdateListData(self.shop_list_data)
end

function M:OnPayCallback()
     self.comeBackModel:returnStore()
end

function M:OnPcPaySuccess()
    self.comeBackModel:returnStore()
end

function M:OnBuyProduct()
    self.comeBackModel:returnStore()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
