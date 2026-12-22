---@class OneStoreSDKModel
local M = class()

local function decodeEvent(json)
    if json == nil or json == "" then
        return nil
    end
    local ok, value = pcall(Json.decode, json)
    if ok then
        return value
    end
    logError("ONE store callback JSON decode failed: %s", tostring(json))
    return nil
end
local onestore_iap_public_key = "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCuQ/iOkOpH3j4lLkw0LaXaU/jznkR/pmDkkrCHKbEO/5VCWG9D6Uk/xSVQTsPJKQ5GVU+Ip/lNhqSgm4D6szI2grufOYQI2kgPpWIzNciM7dNH4MgmGqSt/OQeuUlyW4X8p5bq8ADJKjkKB18iBoLAi3gk9ixw82tedGBVM0ZrJwIDAQAB";

function M:Init()
    self.isInitialized = false
    self.isIAPInitialized = false
    self.isPurchaseServiceConnected = false
    self.isIAPInitializationStarted = false
    self.productsData = {}
    self.pendingPurchases = {}
    self.buyPayloadByProductId = {}
end

function M:InitSDK()
    log("oneStore InitSDK");
    OneStoreSDKManager.Instance:Initialize(function(type, success, message, json)
        self:OnLoginCallback(type, success, message, json)
    end, onestore_iap_public_key)
    OneStoreSDKManager.Instance:InitializeIap(function(type, success, message, json)
        self:OnPayCallback(type, success, message, json)
    end)
end

function M:OnLoginCallback(type, success, message, json)
    log("oneStore OnLoginCallback type=%s success=%s message=%s", tostring(type), tostring(success), tostring(message));
    if type == OneStoreCallbackEnum.Initialized then
        log("ONE store bridge initialized; starting silent sign-in")
        OneStoreSDKManager.Instance:SilentSignIn()
    elseif type == OneStoreCallbackEnum.ServiceConnected then
        self.isPurchaseServiceConnected = success == true
        if success then
            self:TryInitIAP()
        else
            logError("ONE store purchase service connection failed: %s", tostring(json))
        end
    elseif type == OneStoreCallbackEnum.SilentSignIn or type == OneStoreCallbackEnum.SignIn then
        self.isInitialized = success == true
        if self.isInitialized then
            self:TryInitIAP()
        else
            logWarn("ONE store sign-in failed: %s", tostring(message))
        end
    elseif type == OneStoreCallbackEnum.ActionRequired then
        logWarn("ONE store action required: %s", tostring(json))
    elseif type == OneStoreCallbackEnum.Error then
        logError("ONE store login error: %s", tostring(message))
    end
end

function M:TryInitIAP()
    if not self.isInitialized or not self.isPurchaseServiceConnected or self.isIAPInitializationStarted then
        return
    end

    self.isIAPInitializationStarted = true
    self:InitIAP()
end

function M:LaunchSignIn()
    OneStoreSDKManager.Instance:LaunchSignIn()
end

function M:InitIAP()
    if not self.isInitialized or not self.isPurchaseServiceConnected then
        return
    end
    local productIds = {}
    for _, cfg in ipairs(Configuration.product_config) do
        table.insert(productIds, cfg.voucher_id)
    end
    OneStoreSDKManager.Instance:QueryProducts(productIds, OneStoreProductType.InApp)
    OneStoreSDKManager.Instance:QueryPurchases(OneStoreProductType.InApp)
end

function M:OnPayCallback(type, success, message, json)
    log("ONE store OnPayCallback: %s %s %s %s", type,success,message,json)
    local event = decodeEvent(json)
    local payload = event and event.payload or {}
    if type == OneStoreCallbackEnum.ProductDetails then
        if success then
            self:SetProducts(payload.products or {})
            self.isIAPInitialized = true
            Event.Brocast(InternalEvt.ON_IAP_INIT_RESULT, true)
        else
            self.isIAPInitialized = false
            Event.Brocast(InternalEvt.ON_IAP_INIT_RESULT, false)
        end
    elseif type == OneStoreCallbackEnum.PurchaseUpdated or type == OneStoreCallbackEnum.PurchasesQueried then
        if success then
            for _, purchase in ipairs(payload.purchases or {}) do
                self:OnPurchase(purchase)
            end
        else
            logError("ONE store purchase query failed: %s", tostring(message))
        end
    elseif type == OneStoreCallbackEnum.ConsumeCompleted then
        if success then
            local purchase = payload.purchase
            if purchase and purchase.purchaseToken then
                self.pendingPurchases[purchase.purchaseToken] = nil
            end
        else
            logError("ONE store consume failed: %s", tostring(message))
        end
    elseif type == OneStoreCallbackEnum.ActionRequired then
        logWarn("ONE store action required: %s", tostring(json))
    elseif type == OneStoreCallbackEnum.Error then
        logError("ONE store payment error: %s", tostring(message))
    end
end

function M:SetProducts(products)
    self.productsData = {}
    for _, item in ipairs(products) do
        if item.productId and item.productId ~= "" then
            item.metadata = {
                localizedTitle = item.localizedTitle,
                localizedPriceString = item.localizedPriceString,
                localizedPrice = tonumber(item.localizedPrice) or 0,
                isoCurrencyCode = item.isoCurrencyCode,
            }
            self.productsData[item.productId] = item
        end
    end
end

function M:GetProduct(productId)
    return self.productsData[productId]
end

function M:IsIAPInit()
    return self.isIAPInitialized == true
end

function M:BuyProduct(productId, developerPayload)
    if not self:IsIAPInit() then
        logError("ONE store IAP is not initialized: %s", tostring(productId))
        return
    end
    self.buyPayloadByProductId[productId] = developerPayload
    OneStoreSDKManager.Instance:BuyProduct(productId, OneStoreProductType.InApp, Json.encode(developerPayload or {}))
end

function M:OnPurchase(purchase)
    if purchase == nil or purchase.purchaseToken == nil or purchase.purchaseToken == "" then
        logError("ONE store purchase has no token")
        return
    end
    local productSKU = purchase.productId
    local purchaseToken = purchase.purchaseToken
    local optionalItemID;
    if purchase.developerPayload and purchase.developerPayload ~= "" then
        local ok, payload = pcall(Json.decode, purchase.developerPayload)
        if ok and payload ~= nil and payload.optionalItemId ~= nil then
            optionalItemID = payload.optionalItemId
        end
    end
    self.pendingPurchases[purchase.purchaseToken] = purchase
    GameModules.ModelMgr:GetModel(EModelType.Shop):oneStoreCallback(productSKU,purchaseToken,optionalItemID);
end

-- Called only after the server has verified the purchase and delivered the consumable item.
function M:ConfirmConsumable(purchaseToken)
    if purchaseToken == nil or purchaseToken == "" then
        logError("ONE store consume skipped: empty purchase token")
        return
    end
    OneStoreSDKManager.Instance:ConfirmConsumable(purchaseToken)
end

function M:Release()
    if OneStoreSDKManager and not FunctionUtil.IsNil(OneStoreSDKManager.Instance) then
        OneStoreSDKManager.Instance:ClearCallbacks()
    end
end

return M
