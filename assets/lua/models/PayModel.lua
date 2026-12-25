--[[
    支付管理
]]
---@class PayModel
local M = class()

local RSP = {}
local csharp = csharp

--此模块使用到的事件定义
--pc支付
NetEvt.getExchangeRate = "getExchangeRate"
NetEvt.createPaymentOrder = "createPaymentOrder"
NetEvt.steamPayFinish = "steamPayFinish"
NetEvt.getProductPriceList = "getProductPriceList"

InternalEvt.ON_IAP_INIT_RESULT = "on_iap_init_result"

local pay_product_key = "pay_product_key"

---@type PayModel
local _instance
--初始化
function M:Init()
    _instance = self
    self.payingSku = nil;
    self.productsData = {}
    ---@type table<string,PriceInfoData>
    self.skuDatasMap = nil
    ---@type StovePCSDKModel
    self.stovePCSDKModel = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK);
    ---@type EpicSDKModel
    self.epicSDKModel = GameModules.ModelMgr:GetModel(EModelType.EpicSDKModel)
    ---@type DMMGamesSDKModel
    self.dmmGamesSDKModel = GameModules.ModelMgr:GetModel(EModelType.DMMGamesSDK)
    ---@type OneStoreSDKModel
    self.oneStoreSDKModel = GameModules.ModelMgr:GetModel(EModelType.OneStoreSDK)
    self.oneStoreTokenByProduct = {}
end

function M:SetPayingSku( sku )
    self.payingSku = sku;
    log("SetPayingSku %s %s", self.payingSku,self.select_option_id)
    if AppInfo.Channel == ChannelName.default and csharp.Application.isMobilePlatform and self.select_option_id ~= nil and self.payingSku ~= nil then
        csharp.CryptoPrefs.SetString("select_option_id_"..self.payingSku, tostring(self.select_option_id))
    end
end

function M:GetPayingSkuSelectOptionId( sku )
    log("GetPayingSkuSelectOptionId %s", sku)
    if AppInfo.Channel == ChannelName.default and csharp.Application.isMobilePlatform and sku ~= nil then
        return csharp.CryptoPrefs.GetString("select_option_id_"..sku);
    end
    return nil
end

function M:ClearPayingSkuSelectOptionId( sku )
    if AppInfo.Channel == ChannelName.default and csharp.Application.isMobilePlatform and sku ~= nil then
        local key = "select_option_id_"..sku;
        if csharp.CryptoPrefs.HasKey(key) then
            csharp.CryptoPrefs.DeleteKey(key);
        end
    end
end


function M:GetPayingSku( ... )
    return self.payingSku;
end

--清理
function M:Release()
    _instance = nil
end

function M:IsIAPInit()
    if AppInfo.Channel == ChannelName.qooapp then
        if not QooappOpenSDK.isInit or not QooappOpenSDK.isLogin then
            return false
        end
        return true
    elseif AppInfo.Channel == ChannelName.dmm then
        return self.dmmGamesSDKModel:IsIAPInit()
    elseif AppInfo.Channel == ChannelName.onestore then
        return self.oneStoreSDKModel:IsIAPInit()
    end
    return csharp.IAPMgr:IsInitialized()
end

function M:InitIAP()
    log("InitIAP AppInfo.Channel = %s, ostype = %s", tostring(AppInfo.Channel), tostring(Channel.current.ostype))
    local ids = {}
    local names = {}
    self.transactionid_to_product = {}
    self.itemIdBySku = {}
    for _, cfg in ipairs(Configuration.product_config) do
        self.itemIdBySku[cfg.voucher_id] = cfg.item_id
        table.insert(ids, cfg.voucher_id)
        table.insert(names, cfg.voucher_name)
    end
    csharp.IAPMgr.OnPurchaseSuccess = function(product)
        self:OnPurchaseSuccess(product)
    end
    csharp.IAPMgr.OnPurchaseFail = function(error)
        self:OnPurchaseFail(error)
    end
    if AppInfo.Channel == ChannelName.steam then
        SteamManager.Instance.OnPurchaseCallback = function (m_unAppID,m_ulOrderID,state)--steam支付完成
            print("OnPurchaseCallback ",m_unAppID,m_ulOrderID,state);
            if state == 1 then
                self:completePaymentOrder(m_ulOrderID);
            end
        end
    elseif AppInfo.Channel == ChannelName.qooapp then
        QooappOpenSDK.RestorePurchases() --恢复已购商品
        QooappOpenSDK.QueryProducts(function(result)
            local resultData = Json.decode(result)
            if resultData.code == 200 then
                local produceDataArr = resultData.data                
                --统一显示为USD
                local currency = EnumDefine.PayCurrency.USD--self:GetCurrency()
                for _, item in ipairs(produceDataArr) do
                    for i, priceItem in ipairs(item.price) do
                        if priceItem.currency == currency then
                            self.productsData[item.product_id] = { metadata = {
                                isoCurrencyCode = priceItem.currency,
                                localizedPrice = tonumber(priceItem.amount) }
                            }
                            break
                        end
                    end
                end
                Event.Brocast(InternalEvt.ON_IAP_INIT_RESULT, true)
                --print("qooapp---QueryProducts ", TableUtil.ToString(self.productsData));
            end
        end)
        QooappOpenSDK.OnPurchaseCallback = function (json)--qooapp支付完成
            local resultData = Json.decode(json)
            --print("qooapp---OnPurchaseCallback ", json);
            if resultData.code == 200 then
                --服务端通知走URL回调，这里注释掉
                --self:PaycallBack(resultData.data.product_id, resultData.data.token, nil, self.select_option_id, resultData.data.purchase_id);
                QooappOpenSDK.Consume(resultData.data.purchase_id, resultData.data.token) --消耗订单
            end
        end
        QooappOpenSDK.OnPurchaseFail = function (error)
            self:OnPurchaseFail(error)
        end
    elseif AppInfo.Channel == ChannelName.epic then
        -- Epic 登录成功后主动调用
        -- self.epicSDKModel:QueryOffers()
    elseif AppInfo.Channel == ChannelName.dmm then
        self.dmmGamesSDKModel:InitIAP(Configuration.product_config, function(type, success)
            if type == DMMGamesCallbackEnum.DMMIAPInitComplete and success then
                self.dmmGamesSDKModel:RestorePurchases()
            end
        end)
        return
    elseif AppInfo.Channel == ChannelName.onestore then
        self.oneStoreSDKModel:InitIAP()
        return
    end
    csharp.IAPMgr:InitializePurchasing(ids, names, function()
        Event.Brocast(InternalEvt.ON_IAP_INIT_RESULT, true)
        --test print
        for _, cfg in ipairs(Configuration.product_config) do
            local product = csharp.IAPMgr:GetProductWithID(cfg.voucher_id)
            if product == nil then
                logWarn("GetProductWithID product is nil voucher_id %s", cfg.voucher_id)
            else
                log("GetProductWithID %s,%s,%s,%s,%s", product.metadata.localizedPriceString, product.metadata.localizedTitle, product.metadata.localizedDescription, product.metadata.isoCurrencyCode, product.metadata.localizedPrice)
            end
            if not self.curGoogleCurrency then
                self.curGoogleCurrency = product.metadata.isoCurrencyCode
            end
        end
        local user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
        log("init and set userid %s", user_id)
        --csharp.IAPMgr:SetApplicationUsername(user_id)
        --csharp.IAPMgr:SetObfuscatedAccountId(user_id)
        csharp.IAPMgr:SetApplicationUsername(user_id)
        csharp.IAPMgr:SetObfuscatedAccountId(user_id)
        csharp.IAPMgr:SetObfuscatedProfileId(user_id)
    end, function (error)
        Event.Brocast(InternalEvt.ON_IAP_INIT_RESULT, false)
        --CommonHelper.ShowTips(i18NStr.SHOP_PAY_INIT)
        log(string.format("init iap error %s", error))
    end)
end

--高币值用户不允许用低币值货币进行支付操作（仅谷歌渠道需要禁止）
function M:IsNotAllowPay()
    if not self.curGoogleCurrency then
        print("curGoogleCurrency is nil !!")
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local userBaseData = playerModel:GetMyUserBaseData()
    local country = userBaseData.Country
    local curGoogleHigh = true
    local playerHigh = false
    local isMatch = false
    local isMatchPlayer = false
    local logCurrencyId = 0
    local logNationId = 0
    for i,cfg in pairs(Configuration.currency_value_config) do
        if cfg.currency == self.curGoogleCurrency then
            curGoogleHigh = cfg.isHigh == 1
            isMatch = true
            logCurrencyId = cfg.id
        end
        if cfg.nation == country then
            playerHigh = cfg.isHigh == 1
            isMatchPlayer = true
            logNationId = cfg.id
        end
    end
    if not isMatch then
        logError("google return currency type:"..(self.curGoogleCurrency or "nil") .. "\n not find in config！！")
    end
    if not isMatchPlayer then
        logError("server nation return :"..(country or "nil") .. "\n not find in config！！")
    end
    if playerHigh == true and curGoogleHigh == false then
        CommonHelper.ShowTips(i18NStr.Google_Payment_Popup)
        CommonHelper.GameFlowLog("Google_Payment_Popup",self.curGoogleCurrency,country)
        return true
    end
    CommonHelper.GameFlowLog("Google_Payment_all",self.curGoogleCurrency,country)
    return false
end


---select_option_id 自选礼包选择的物品id
function M:IAPPay(product_id,select_option_id,product_data)
    log("IAPPay product_id %s", product_id)
    local os_type = Channel.current.ostype

    if os_type ~= const.os_type.android and os_type ~= const.os_type.ios and AppInfo.Channel ~= ChannelName.stove and AppInfo.Channel ~= ChannelName.epic and AppInfo.Channel ~= ChannelName.dmm and AppInfo.Channel ~= ChannelName.onestore then
        CommonHelper.ShowTips(i18NStr.SHOP_PAY_UNSUPPORT)
        return
    end
    self.select_option_id = select_option_id ---这个是自选礼包选择的物品id
    self:SetPayingSku(product_id);

    if AppInfo.Channel == ChannelName.stove then
        self:createPaymentOrderByItemData(product_data,self.stovePCSDKModel.stoveToken,product_id,select_option_id);
        --self.stovePCSDKModel:BuyProduct(product_id);
        return;
    end
    if AppInfo.Channel == ChannelName.epic then
        self:createPaymentOrderByItemData(product_data, self.epicSDKModel:GetToken(), product_id, select_option_id)
        return
    end
    local user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    if AppInfo.Channel == ChannelName.qooapp then
        local developerPayload = {userId = user_id, optionalItemId = select_option_id}
        QooappOpenSDK.BuyProduct(product_id, nil, Json.encode(developerPayload));
        return;
    end
    if AppInfo.Channel == ChannelName.dmm then
        local dmmCfg = self.dmmGamesSDKModel:GetConfig()
        local dmmGamesTerms = dmmCfg.dmmGamesTerms or {
            periodTimeDescription = "",
            termOfPayment = "https://dmg.mahjong-jp.com/termsofService",
            termOfDelivery = "https://dmg.mahjong-jp.com/termsofService",
            returnPolicy = "https://dmg.mahjong-jp.com/termsofService",
        }
        self.dmmGamesSDKModel:BuyProduct(product_id, {
            userId = user_id,
            optionalItemId = select_option_id,
            dmmGamesTerms = dmmGamesTerms,
            privacyPolicy = "https://dmg.mahjong-jp.com/privacyPolicy",
        })
        return;

        
    end

    if AppInfo.Channel == ChannelName.onestore then
        self.oneStoreSDKModel:BuyProduct(product_id, { userId = user_id, optionalItemId = select_option_id })
        return
    end

    if csharp.IAPMgr:IsInitialized() then
        --TODO 购买限制
        if os_type == const.os_type.android then
            if self:IsNotAllowPay() then
                return
            end
        end
        -- local user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
        -- user_id = tostring(user_id)
        -- log("IAPPay userid %s", user_id)
        -- csharp.IAPMgr:SetApplicationUsername(user_id)
        -- csharp.IAPMgr:SetObfuscatedAccountId(user_id)
        -- csharp.IAPMgr:SetObfuscatedProfileId(user_id)
        csharp.IAPMgr:BuyProductID(product_id)
        self.buy_product_id = product_id
        CommonHelper.GameLogEvent(EnumDefine.LogEventID.StartCharge, {product_id = product_id})
        CommonHelper.FirebaseLogEvent(EnumDefine.LogEventID.charge_try_day, "product_id", product_id);
        CommonHelper.FirebaseLogEvent(EnumDefine.LogEventID.charge_try_day_user, "product_id", product_id);
        CommonHelper.AdjustTrackEvent("4g8ors");--付费埋点
    else
        self:InitIAP()
        -- CommonHelper.ShowTips(i18NStr.SHOP_PAY_INIT)
        local msg = i18NStr.Checkout_Error_Alert
        UIHelper.ShowView(UIViewDef.Contact,true,i18NStr.PROMPT_TITLE,msg)
    end
end

--[[
        local result = [[{
    "Store":"GooglePlay",
    "TransactionID":"mbhmepmpccfcleddchhkbfeg.AO-J1OxmeudlxJysn9wRTjQUQ5SxKZqZMMWIbriIYIGM5TlaGChnm_oJt7GsfC0TaIN4E0ML89d1DgkITjvCqXNlmuZxeb1ZGw",
    "Payload":"{\"json\":\"{\"orderId\":\"GPA.3358-4485-5258-77224\",\"packageName\":\"com.riichicity.happywoods\",\"productId\":\"diamond_1\",\"purchaseTime\":1615538776210,\"purchaseState\":0,\"purchaseToken\":\"mbhmepmpccfcleddchhkbfeg.AO-J1OxmeudlxJysn9wRTjQUQ5SxKZqZMMWIbriIYIGM5TlaGChnm_oJt7GsfC0TaIN4E0ML89d1DgkITjvCqXNlmuZxeb1ZGw\",\"acknowledged\":false}\",\"signature\":\"RlpveCx+T5pqhHXBnYLtMCSGzEHh6jmFO0+4KTjLD3adSKoMuJcajP+sII7zlDoTkOu6OIaR+O28P8QjbbSinyFygMBPvvK8iulWSCinhZauPquoX0    t+DlYoIKe0ZJvI7Rr4L9PKl5vJ1mHOpbenG489xsv1nAZExVgnu4FdQWuptq6xPmgjSTMT+CDTp56zgI33Aljg6nYADUaGntQElgNTQEG/ASCNngi1a/sI+zuRWb8DYzcm6z32Fb1XYURJ8DENgUOn81qbOi4WYugx3BmfN1gJLUZGCvH50XZ9Ep/hKGrjpFYbmbGQLOzihXLOymhNXn4nWh5JzT5PpcFxcQ==\",\"skuDetails\":\"{\"productId\":\"diamond_1\",\"type\":\"inapp\",\"price\":\"MYR\u00a01.00\",\"price_amount_micros\":1000000,\"price_currency_code\":\"MYR\",\"title\":\"Diamond_1 (Loyal Flames)\",\"description\":\"In game currency\",\"skuDetailsToken\":\"AEuhp4IbuV-wIvBpiZo4J-pXy0_OONTNZmWNc1g8KC-815XxTFO89iy0yhiWgUOanas=\"}\"}"
}]]
--]]
function M:OnPurchaseSuccess(product,_receipt,_transactionID);
    local transactionID = _transactionID or product.transactionID
    local receipt = _receipt or product.receipt;
    if transactionID ~= nil then
        self.transactionid_to_product[transactionID] = product
    end
    --购买成功后通知服务器,在服务器返回成功后再调用ConfirmPendingPurchase 结束此次交易
    local receipt_data = Json.decode(receipt)
    local os_type = Channel.current.ostype
    if os_type == const.os_type.android then
        local payload = Json.decode(receipt_data.Payload)
        local playload_json = Json.decode(payload.json)
        local purchaseState = playload_json.purchaseState
        if playload_json.purchaseState == 0 then
            --检测一下user_id是不是相同
            log("obfuscatedAccountId", playload_json.obfuscatedAccountId)
            self:PaycallBack(product.definition.id, playload_json.purchaseToken, transactionID,self.select_option_id)
        elseif purchaseState == 1 then
            csharp.IAPMgr:ConfirmPendingPurchase(product.definition.id)
        else
            --Pending
        end
    else
        --const.os_type.ios
        self:PaycallBack(product.definition.id, receipt_data.Payload, transactionID,self.select_option_id)
    end
end

function M:PaycallBack(productSKU, receiveToken, transactionID, optionalItemID, tid)
    local select_id = self:GetPayingSkuSelectOptionId(productSKU);
    if select_id ~= nil and select_id ~= "" and optionalItemID == nil then
        optionalItemID = select_id
    end
    GameModules.ModelMgr:GetModel(EModelType.Shop):payCallback(productSKU, receiveToken, transactionID, optionalItemID, tid)
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.ChargeSuccess, {product_id = productSKU})
    CommonHelper.FirebaseLogEvent(EnumDefine.LogEventID.in_app_purchase_user, "product_id", productSKU);
    CommonHelper.LogPurchaseEvent();
end

function M:OnPurchaseFail(error)
    CommonHelper.ShowTips(i18NStr.SHOP_PAY_FAILED)
    if self.buy_product_id ~= nil then
        CommonHelper.GameLogEvent(EnumDefine.LogEventID.ChargeFail, {product_id = self.buy_product_id})
    end
    
    logError(string.format("AIPPay error %s", error))
end

--ShopModel调用
function M:OnPayCallback(data, req_data)
    log("OnPayCallback %s, ConfirmPendingPurchase:%s", TableUtil.ToString(req_data), req_data.productSKU)
    --根据transition id消耗
    for _, pay_info in ipairs(data) do
        self:ConfirmPendingPurchase(pay_info.productSKU, pay_info.transcationID)
        for __, cfg in ipairs(Configuration.product_config) do
            if cfg.voucher_id == pay_info.productSKU then
                local iapParameters = csharp.LuaHelper.CreateDictionary()
                csharp.LuaHelper.DictionaryAdd(iapParameters, "packagename", "com.riichicity.happywoods")
                csharp.LuaHelper.DictionaryAdd(iapParameters, "os_type", Channel.current.osName)
                csharp.LuaHelper.DictionaryAdd(iapParameters, "fb_content_id", cfg.voucher_id)
                csharp.LuaHelper.DictionaryAdd(iapParameters, "fb_num_items", 1)
                csharp.LuaHelper.DictionaryAdd(iapParameters, "fb_content_type", "product")
                if not csharp.FB.IsInitialized then
                    csharp.FaceBookSdk.Init(function()
                        csharp.FB.LogPurchase(cfg.price, "USD", iapParameters)
                    end, nil)
                else
                    csharp.FB.LogPurchase(cfg.price, "USD", iapParameters)
                end
                
                log("log to facebook %s", cfg.voucher_id)
                --统一在cmd_pay_success处理了
                -- local item_cfg = Configuration.item_config[cfg.item_id]
                -- if item_cfg.award ~= nil and #item_cfg.award > 0 then
                --     --显示礼包里面的内容
                --     CommonHelper.ShowReward(item_cfg.award)
                -- else
                --     CommonHelper.ShowReward({[1] = {num = cfg.voucher_num, itemID = cfg.item_id}}) 
                -- end
                break
            end
        end
        
        --Facebook.Unity.FB.LogPurchase(purchasePrice, GetIsoCurrencyCode(shopProducts[i].productName), iapParameters);
    end
    
    CommonHelper.ShowTips(i18NStr.SHOP_PAY_SUCCESS)
end

function M:ConfirmPendingPurchase(productSKU, transactionID)
    local product = self.transactionid_to_product[transactionID]
    if product ~= nil then
        -- require 'tolua.reflection'
        -- tolua.loadassembly("UnityEngine.Purchasing")
        -- local m_StoreController_field = tolua.getfield(csharp.IAPMgr:GetType(), "m_StoreController", 40)
        -- local IStoreController = tolua.findtype("UnityEngine.Purchasing.IStoreController")
        -- local ConfirmPendingPurchase_method = tolua.getmethod(IStoreController, "ConfirmPendingPurchase", typeof(UnityEngine.Purchasing.Product))
        -- ConfirmPendingPurchase_method:Call(m_StoreController_field:Get(csharp.IAPMgr), product)
        csharp.IAPMgr:ConfirmPendingPurchase(product)
        log("ConfirmPendingPurchase with product %s", transactionID)
    else
        csharp.IAPMgr:ConfirmPendingPurchase(productSKU)
    end
    self:ClearPayingSkuSelectOptionId(productSKU)
end

function M:GetProductWithID(product_id)
    if AppInfo.Channel == ChannelName.stove then
        return self.stovePCSDKModel:GetStoveProduct(product_id)
    elseif AppInfo.Channel == ChannelName.epic then
        return self.epicSDKModel:GetProduct(product_id)
    elseif AppInfo.Channel == ChannelName.qooapp and self.productsData[product_id] then
        return self.productsData[product_id]
    elseif AppInfo.Channel == ChannelName.dmm then
        return self.dmmGamesSDKModel:GetProduct(product_id)
    elseif AppInfo.Channel == ChannelName.onestore then
        return self.oneStoreSDKModel:GetProduct(product_id)
    end
    if not self:IsIAPInit() then
        return
    end
    return csharp.IAPMgr:GetProductWithID(product_id)
end

function M:GetRate(currency)
    if self.currency_2_rate == nil then
        return
    end
    return self.currency_2_rate[currency]
end

function M:CanBuyByDiscount( productSKU )
    local price = 0
    local is_discount = false;
    for idx, cfg in ipairs(Configuration.product_config) do
        if productSKU == cfg.voucher_id then
            price = tostring(cfg.price);
            if cfg.is_discount == 1 then
                is_discount = true;
            end
            break
        end
    end
    if is_discount == false then
        return 0;
    end
    if price == 0 then
        return price;
    end
    local currency = self:GetCurrency()
    local rate_data = self:GetRate(currency)
    if rate_data ~= nil and rate_data.discountMapped92 ~= nil and rate_data.discountMapped92[price] ~= nil then
        price = rate_data.discountMapped92[price];
    else
        price = 0;
    end
    return price;
end

--获取当前的兑换信息
function M:GetCurrentExchangeData( ... )
    local currency = self:GetCurrency();
    local rate_data = self:GetRate(currency);
    return rate_data;
end

function M:GetStore92DiscountState( ... )
    local rateData = self:GetCurrentExchangeData();
    if rateData ~= nil and rateData.discountEndAt ~= nil then
        local remainTime = CommonHelper.GetRemainTime(rateData.discountEndAt);
        if remainTime > 0 then
            return true;
        end
    end
    return false;
end

--[[
    货币 美元USD 日元JPY 韩元KRW
]]
function M:GetCurCurrency(productSKU)
    --[[local discountPrice = 0
    local cfgPrice = 0
    local is_discount = false]]
    local price = 0
    local orinPrice = 0
    local currency = self:GetCurrency()
    local skuData = self:GetSkuDataBySku(productSKU)
    if skuData then
        price = skuData.discountPrice
        orinPrice = skuData.price
    end
    --[[for idx, cfg in ipairs(Configuration.product_config) do
        if productSKU == cfg.voucher_id then
            price = cfg.price
            cfgPrice = cfg.price;
            if cfg.is_discount == 1 then
                is_discount = true;
            end
            break
        end
    end


    local rate_data = self:GetRate(currency)
    if rate_data == nil then
        currency = EnumDefine.PayCurrency.USD
    else
        local is_find_price = false
        if rate_data.mapped ~= nil then
            --直接用返回的price
            local price_str = tostring(price)
            for k, v in pairs(rate_data.mapped) do
                if k == price_str then
                    price = tonumber(v)
                    is_find_price = true
                    break
                end
            end
        end
        if is_discount == true and CommonHelper.Is95Discount() and rate_data.discountMapped92 ~= nil and cfgPrice ~= 0 then
            local price_str = tostring(cfgPrice)
            if rate_data.discountMapped92[price_str] ~= nil then
                discountPrice = rate_data.discountMapped92[price_str];
            end
        end
        if not is_find_price then
            if rate_data.rate ~= nil then
                price = rate_data.rate * price
            else
                currency = EnumDefine.PayCurrency.USD
            end
        end
        if discountPrice ~= 0 then
            local _t = price;
            price = discountPrice;
            orinPrice = _t;
        end
    end]]
    return currency, price,orinPrice
end

--region-----------------------------------------REQ----------------------------

--[[
    通过网页支付
    channel;   // 支付方式，airwallex支持card，codapay支持linepay和payme，xsolla支持kakaopay、JCB、Mycard、Toss、Konbini和xsolla，paypal支持paypal
    string payer;     // 支付商，airwallex、striple、codapay、xsolla、paypal
    string lang;      // 语言，比如：日语ja，英语en,繁体tw, 韩语ko
    string email;     // 用户邮箱
    double amount;    // 支付金额，单位美元
    int    site_type; // 充值来源1.apk;2.ios; 3.pc包
    int    item_id;   // 物品id，比如：10001 （一番券）
    string item_name; // 物品名称，比如：一番券
]]
function M:createPaymentOrder(channel,payer,lang,email,amount,site_type,item_id,item_name,product_id, item_num,giftSelectID)
    local data = {channel = channel,payer = payer,lang = lang,email = email,amount = amount,site_type = site_type,item_id = item_id,item_name = item_name, productSKU = product_id, itemNum = item_num,giftSelectID = giftSelectID}
    data.version = AppInfo.GetFullVersion()
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local ip_country_code = sdkModel:GetIPCountry()
    local area = sdkModel:GetCountry()      
    local ip_country_code_up = string.upper(ip_country_code)
    if ip_country_code_up == EnumDefine.CountryCode.CN or ip_country_code_up == EnumDefine.CountryCode.HK then
        area = ip_country_code
    end
    data.area = area
    if CommonHelper.Is95Discount() then
        local price = self:CanBuyByDiscount(product_id);
        if price ~= 0 then
            data.discount = true;
            data.discountType = 1;
        end
    end
    HttpUtil.MjGamePost("store/createPaymentOrder", data, RSP.createPaymentOrder, data)
    self:SetPayingSku(product_id);
    --打点
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.StartCharge, {product_id = product_id})
end

function M:createPaymentOrderByItemData(itemData, token_id, product_id,select_option_id)
    local data = self:createOrderParam(itemData,product_id);
    if token_id ~= nil then
        data.token_id = tostring(token_id);
    end
    data.version = AppInfo.GetFullVersion()
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local ip_country_code = sdkModel:GetIPCountry()
    local area = sdkModel:GetCountry()
    local ip_country_code_up = string.upper(ip_country_code)
    if ip_country_code_up == EnumDefine.CountryCode.CN or ip_country_code_up == EnumDefine.CountryCode.HK then
        area = ip_country_code
    end
    data.area = area
    data.giftSelectID = select_option_id --这个自选礼包选择的物品id
    local disableUI = false;
    if AppInfo.Channel == ChannelName.stove then
        disableUI = true;
    end
    HttpUtil.MjGamePost("store/createPaymentOrder", data, RSP.createPaymentOrder, data,nil,disableUI)
    self:SetPayingSku(product_id);
    --打点
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.StartCharge, {product_id = product_id})
end

function M:completePaymentOrder( orderId )
   HttpUtil.MjGamePost("store/completePaymentOrder", {orderID=orderId}, RSP.completePaymentOrder, orderId)
end

function M:createOrderParam(itemData,productSKU)
    local channel = AppInfo.Channel
    local payer = AppInfo.Channel
    local email = self:GetCurEmail()
    local amount = self:GetCurPrice(itemData.productSKU)        --支付金额，单位美元
    local site_type = self:GetCurSiteType()  --来源，1表示apk，2表示ios,3pc
    local lang = self:GetCurLangCode()
    local item_id  = itemData.itemID
    local item_cfg_item = Configuration.item_config[item_id];
    local item_name = i18NStr["item_name_"..item_id];
    --local productId = self:GetCurProductId(itemData.productID)

    local data = {channel = channel,payer = payer,lang = lang,email = email, amount = amount,site_type = site_type,item_id = item_id,item_name = item_name, productSKU = productSKU, itemNum = itemData.num}
    return data;
end

function M:GetCurPrice(productSKU)
    for idx, cfg in ipairs(Configuration.product_config) do
        if cfg.voucher_id == productSKU then
            if cfg.is_discount == 1 and CommonHelper.Is95Discount() then
                local _price = tonumber(string.format("%.2f", cfg.price*0.92));
                return _price;
            end
            return cfg.price;
        end
    end
end

function M:GetCurProductId(productID)
    for idx, cfg in ipairs(Configuration.product_config) do
        if idx == productID then
            return cfg.voucher_id
        end
    end
end


function M:GetCurSiteType()

    local site_type = 3
    local os_type = Channel.current.ostype

    if os_type == const.os_type.android and AppInfo.Channel ~= "default" then
        site_type = 1
    end
    if os_type == const.os_type.ios then
        site_type = 2
    elseif os_type == const.os_type.win then
        site_type = 3
    elseif os_type == const.os_type.mac then
        site_type = 4
    elseif os_type == const.os_type.linux then
        site_type = 5
    end

    return site_type
end

function M:GetCurLangCode()
    local lang = "en"
    local cur_lan = LocalizationUtil.GetLanguage()
    if cur_lan == LanguageType.Japanese then
        lang = "ja"
    elseif cur_lan == LanguageType.ChineseTraditional or cur_lan == LanguageType.ChineseSimplified then
        lang = "tw"
    elseif cur_lan == LanguageType.Korean then
        lang = "ko"
    end
    return lang
end

function M:GetCurEmail()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_data =  playerModel:GetUserData()
    local email = nil
    if user_data.email ~= "" then
        email = user_data.email
    end
    return email
end

function M:GetCurrency()
    --steam 渠道 根据语言选择来
    if AppInfo.Channel == ChannelName.steam then
        local cur_lan = LocalizationUtil.GetLanguage()
        if cur_lan == LanguageType.Japanese then
            return EnumDefine.PayCurrency.JPY
        elseif cur_lan == LanguageType.Korean then
            return EnumDefine.PayCurrency.KRW
        else
            return EnumDefine.PayCurrency.USD
        end
    end
    local currency = EnumDefine.PayCurrency.USD
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local ip_country_code = sdkModel:GetIPCountryCode()
    --ip为香港和大陆的 显示美元
    if ip_country_code == EnumDefine.CountryCode.CN or ip_country_code == EnumDefine.CountryCode.HK then
        return EnumDefine.PayCurrency.USD
    end
    local country_code = sdkModel:GetCountryCode()
    if country_code == EnumDefine.CountryCode.JP then
        currency = EnumDefine.PayCurrency.JPY
    elseif country_code == EnumDefine.CountryCode.KR then
        currency = EnumDefine.PayCurrency.KRW
    elseif country_code == EnumDefine.CountryCode.TW then
        currency = EnumDefine.PayCurrency.TWD
    end
    return currency
end

function M:GetItemIdBySku(sku)
    return self.itemIdBySku and self.itemIdBySku[sku]
end

---@return PriceInfoData
function M:GetSkuDataBySku(sku)
    return self.skuDatasMap and self.skuDatasMap[sku]
end

--[[
     currency;  // 货币 美元USD 日元JPY 韩元KRW
]]
function M:getExchangeRate()
    -- local cur_lan = LocalizationUtil.GetLanguage()
    --修改为通过IP显示
    local currency = self:GetCurrency()
    -- if cur_lan == LanguageType.Japanese then
    --     currency = EnumDefine.PayCurrency.JPY
    -- elseif cur_lan == LanguageType.Korean then
    --     currency = EnumDefine.PayCurrency.KRW
    -- end

    -- if currency == EnumDefine.PayCurrency.USD then
    --     --默认就是美元
    --     return
    -- end
    self:getProductPriceList()
    local data = {currency = currency}
    HttpUtil.MjGamePost("store/getExchangeRate", data, RSP.getExchangeRate, data, true)
end

function M:getProductPriceList()
    local currency = self:GetCurrency()
    local data = {currency = currency}
    HttpUtil.MjGamePost("store/getProductPriceList", data, RSP.getProductPriceList, data, true)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.createPaymentOrder(ret_data, req_data)
    print("createPaymentOrder ",Json.encode(ret_data));
    if ret_data and ret_data.code ~= ErrorCode.OK then
        log("pay bad......!")
        return 
    end
    if AppInfo.Channel == ChannelName.stove then
        _instance.stovePCSDKModel:BuyProduct(req_data.productSKU);
    elseif AppInfo.Channel == ChannelName.epic then
        _instance.epicSDKModel:BuyProduct(req_data.productSKU, req_data.giftSelectID, ret_data.orderId)
    else
        if ret_data and ret_data.url and req_data.payer ~= "steam" then
            --打开支付链接
            csharp.Application.OpenURL(ret_data.url)
        end
    end

    Event.Brocast(NetEvt.createPaymentOrder, ret_data, req_data)
end

function RSP.getExchangeRate(ret_data, req_data)
    if ret_data and ret_data.code ~= ErrorCode.OK then
        logWarn("getExchangeRate error %s", ret_data.code)
        return 
    end

    local self = _instance
    if self ~= nil then
        if self.currency_2_rate == nil then
            self.currency_2_rate = {}
        end
        self.currency_2_rate[ret_data.data.currency] = ret_data.data
    end
    Event.Brocast(NetEvt.getExchangeRate, ret_data.data, req_data)
end

---@class PriceInfoData
---@field productSKU string 商品SKU
---@field price number 原价
---@field discountPrice number 折后价格

function RSP.getProductPriceList(ret_data, req_data)
    if ret_data and ret_data.code ~= ErrorCode.OK then
        logWarn("getSKUDataMap error %s", ret_data.code)
        return
    end
    ---@type PriceInfoData[]
    local skuDatas = ret_data.data
    ---@type PayModel
    local self = _instance
    if self ~= nil then
        if self.skuDatasMap == nil then
            self.skuDatasMap = {}
        end
        for i,data in pairs(skuDatas) do
            self.skuDatasMap[data.productSKU] = data
        end
    end
    Event.Brocast(NetEvt.getProductPriceList, ret_data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
