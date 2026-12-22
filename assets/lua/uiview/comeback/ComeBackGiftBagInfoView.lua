--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/7/17 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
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
    self.shop_eles = {}
    for k,go in pairs(uiElemsBinder.shopitems or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.shop_eles,ele)
    end
    self.cur_shop_idx = 1
    self.shop_data = nil
    self.product_data = {}
    self.product_gift_data = {}
end

function M:OnShow(shop_idx,shop_data)
    self.shop_data = shop_data 
    self.cur_shop_idx = shop_idx
    self:RefreshShopInfo()
    self.shopModel:getProductInfo(shop_data.productID)
    CommonHelper.GameFlowLog("back_buy_buycheck_display",nil,shop_data.itemID)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    UITools.AddSelfClickHandle(self, uiElemsBinder.arrowLeft, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.arrowRight, self.OnClickRight)

    for idx,ele in pairs(self.shop_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickGoods,idx)
    end
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.getProductInfo, self.OnGetProductInfo)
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

function M:OnClickBuy()
    if self.shop_data == nil then
        return 
    end
    CommonHelper.GameFlowLog("back_buy_buycheck_yes_click",nil,self.shop_data.itemID)
    local cfg = self.comeBackModel:GetGiftBagDisplayCfg(self.shop_data.itemID)
    if not cfg.isfree and self.shop_data.productPrice ~= nil and self.shop_data.productPrice > 0 then
        --rmb购买
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
        if CommonHelper.IsOtherPay() then
            if AppInfo.Channel == ChannelName.steam then
                self.payModel:createPaymentOrderByItemData(self.shop_data, SteamManager.Instance:GetSteamUserId(),self.shop_data.productSKU,nil)
            else
                UIHelper.ShowView(UIViewDef.PcPay, self.shop_data,nil)
            end
            return
        else
            self.payModel:IAPPay(self.shop_data.productSKU,nil,self.shop_data)
        end
    else
        self.shopModel:buyProduct(self.shop_data.productID, 1)
    end
end

function M:OnClickRight()
    self.cur_shop_idx = self.cur_shop_idx + 1
    if self.cur_shop_idx > 4 then
        self.cur_shop_idx = 1
    end
    local shop_data = self.comeBackModel:GetShopData()
    if shop_data and shop_data.productList then
        self.shop_data = shop_data.productList[self.cur_shop_idx]
    end

    if self.product_data[self.shop_data.productID] then
        self:RefreshGiftItems()
    else
        self.shopModel:getProductInfo(self.shop_data.productID)
    end
    self:RefreshShopInfo()
end


function M:OnClickLeft()
    self.cur_shop_idx = self.cur_shop_idx - 1
    if self.cur_shop_idx < 1 then
        self.cur_shop_idx = 4
    end
    local shop_data = self.comeBackModel:GetShopData()
    if shop_data and shop_data.productList then
        self.shop_data = shop_data.productList[self.cur_shop_idx]
    end
    if self.product_data[self.shop_data.productID] then
        self:RefreshGiftItems()
    else
        self.shopModel:getProductInfo(self.shop_data.productID)
    end
    self:RefreshShopInfo()
end

function M:OnClickGoods(go,idx)
    local pd_data = self.product_gift_data[self.shop_data.productID]
    if pd_data then
        local award =  pd_data[idx]
        local id = award.itemID
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:RefreshShopInfo()

    local uiElemsBinder = self.uiElemsBinder
    local item_config = Configuration.item_config[self.shop_data.itemID]
    local cfg = self.comeBackModel:GetGiftBagDisplayCfg(self.shop_data.itemID)
    if cfg and item_config then
        uiElemsBinder.contentBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackGiftBag",cfg.contentbg)
        uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackGiftBag",cfg.bg)
        uiElemsBinder.dir.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackGiftBag",cfg.dir)
        uiElemsBinder.shopName.text = string.format(cfg.color,item_config.name)
        uiElemsBinder.iconRight.sprite = self.uiResLoaderCmptCache:LoadItem(item_config.icon)
        uiElemsBinder.iconLeft.sprite = self.uiResLoaderCmptCache:LoadItem(item_config.icon)
        uiElemsBinder.iconLeft:SetNativeSize()
        uiElemsBinder.iconRight:SetNativeSize()
        uiElemsBinder.title.sprite = LocalizationUtil.GetLanSprite(cfg.title,"ComeBackGiftBag",self.uiResLoaderCmptCache)
        uiElemsBinder.title:SetNativeSize()
        local time_str = ""
        if self.shop_data.leftTime ~= nil and self.shop_data.leftTime > 0 then
            local d,h,m = get_time_step(self.shop_data.leftTime)
            if d > 0 then
                --显示天数
                time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
            else
                --显示小时
                time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
            end
        end

        local less_str = ""
        if self.shop_data.exchangeLeft ~= nil then
            less_str = string.format(i18NStr.SHOP_IN_STOCK,math.max(0,self.shop_data.exchangeLeft))
        end
        uiElemsBinder.lessCount.text = less_str
        uiElemsBinder.lessTime2.text = time_str
        uiElemsBinder.lessTime1.text = time_str

        local show_price_str = ""
        if cfg.isfree then
            show_price_str = i18NStr.back_pack_free
        else

            if self.shop_data.productPrice ~= nil and self.shop_data.productPrice ~= 0 then
                local product = self.payModel:GetProductWithID(self.shop_data.productSKU)
                if product ~= nil and CommonHelper.IsOtherPay() == false then
                    show_price_str= string.format("%s  %s", product.metadata.isoCurrencyCode, LuaUtil.NumToStr(product.metadata.localizedPrice))
                else
                    local currency, price = self.payModel:GetCurCurrency(self.shop_data.productSKU)
                    if currency == EnumDefine.PayCurrency.USD then
                        local price_str =  string.format("%.2f", price)
                        show_price_str= string.format("%s  %s",currency,price_str)
                    else
                        show_price_str= string.format("%s  %s",currency,math.floor(price))
                    end
                end
            else
                show_price_str = self.shop_data.currencyNum
            end
        end

        if self.shop_data.isExchangeLimit then
            uiElemsBinder.priceBtnTxt.text = i18NStr.SOLD_OUT
            uiElemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Gray)
        else
            uiElemsBinder.priceBtnTxt.text = show_price_str
            uiElemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Normal)
        end
        uiElemsBinder.price.text = show_price_str
        uiElemsBinder.tipContent1.text = i18NStr[cfg.tip]
        uiElemsBinder.tipContent2.text = i18NStr[cfg.tip]

        local count = #cfg.gifts
        if count >= 3 then
            uiElemsBinder.tip1:SetActive(false)
            uiElemsBinder.space2:SetActive(false)
            uiElemsBinder.space1:SetActive(false)
            uiElemsBinder.tip2:SetActive(true and cfg.tip ~= "")
        else
            uiElemsBinder.space2:SetActive(true)
            uiElemsBinder.space1:SetActive(true)
            uiElemsBinder.tip2:SetActive(false)
            uiElemsBinder.tip1:SetActive(true and cfg.tip ~= "")
        end

        for idx,v in pairs(cfg.gifts or {}) do
            local ele = self.shop_eles[idx]
            ele.shopName.text = i18NStr[v]
        end
    end
end

----

function M:OnGetProductInfo(data, req_data)
    self.product_data[req_data.productID] = data
    self:RefreshGiftItems()
end

function M:RefreshGiftItems()
    local product_data = self.product_data[self.shop_data.productID]
    if product_data and product_data.giftItems then

        local show_items = product_data.giftItems
        if self.shop_data.itemID == 31035 then
            show_items = {}
            local aim_data = product_data.giftItems[1]
            table.insert(show_items,aim_data)
            table.insert(show_items,{itemID = aim_data.itemID,num = 1,itemType = aim_data.itemType,itemModule = aim_data.itemModule})
        
        elseif self.shop_data.itemID == 31036 then
            show_items = {}
            local aim_data = product_data.giftItems[1]
            table.insert(show_items,aim_data)
            table.insert(show_items,{itemID = aim_data.itemID,num = 1,itemType = aim_data.itemType,itemModule = aim_data.itemModule})
        end
        self.product_gift_data[self.shop_data.productID] = show_items
        for idx,ele in pairs(self.shop_eles or {}) do
            local data = show_items[idx]
            if data then
                ele.go:SetActive(true)
                local id = data.itemID 
                local item_cfg = Configuration.item_config[id]
                if item_cfg then
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)

                    ele.shopInfo.text = string.format("%s x %s",item_cfg.name,CommonHelper.SplitNumberByChar(data.num,3,","))
                    if idx == 3 then
                        local font_size = 25
                        if  LocalizationUtil.GetLanguage() == LanguageType.English then
                            font_size = 18
                        elseif  LocalizationUtil.GetLanguage() == LanguageType.Japanese then
                            font_size = 22
                        end
                        ele.shopInfo.fontSize = font_size
                    end
                end
            else
                ele.go:SetActive(false)
            end
        end
    end
end

function M:OnPayCallback()
    self:OnClickClose()
end

function M:OnPcPaySuccess()
    self:OnClickClose()
end

function M:OnBuyProduct(data,req_data)
    local pd_data = self.product_data[req_data.productID]
    if pd_data then
        local rewards = {}
        for k,v in pairs(pd_data.giftItems or {}) do
            local item = { itemID = v.itemID, num = v.num }
            table.insert(rewards,item)
        end
        CommonHelper.ShowReward(rewards)
    end
    self:OnClickClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end
return M
