local TimerTable = require "Common/TimerTable"

---@class EpicSDKModel
local M = class()

---@type EpicSDKModel
local _instance
local RSP = {}

---@type Epic.OnlineServices.Connect.LoginCallbackInfo
local _loginCallbackInfo = nil
---@type Epic.OnlineServices.Auth.Token
local _token = nil
---@type Epic.OnlineServices.EpicAccountId
local _localUserId = nil

function M:Init()
    _instance = self
    self.productsData = {}
    self.waitBuyProductId = nil
    self.isStartRestoreOrder = false

    self.productIdToOfferIdDict = {}
    for i, v in ipairs(Configuration.product_config) do
        self.productIdToOfferIdDict[v.voucher_id] = v.epic_offer_id
    end

    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.epicOrderCacheKey = ""

    self.timerTable = TimerTable.new()
end

function M:Release()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    _instance = nil
end

function M:Login()
    if self:IsLogin() then
        self:QueryOffers()
        return
    end

    EpicSDKManager.Instance:Login(function(loginCallbackInfo, token, localUserId)
        self:OnLoginSuccess(loginCallbackInfo, token, localUserId)
    end, function(errorCode)
        self:OnLoginFailed(errorCode)
    end)
end

function M:OnLoginSuccess(loginCallbackInfo, token, localUserId)
    _loginCallbackInfo = loginCallbackInfo
    _token = token
    _localUserId = localUserId
    self:QueryOffers()

    self:InitOrderCacheInfo()
end

function M:InitOrderCacheInfo()
    if not GameModules.ModelMgr:GetModel(EModelType.Login):IsLogin() or not self:IsLogin() or self.isStartRestoreOrder then
        return
    end

    self.isStartRestoreOrder = true
    self.epicOrderCacheKey = string.format("EpicOrderCache_%s_%s", self.playerModel:GetUserID(), self:GetLocalUserId())
    local str = csharp.CryptoPrefs.GetString(self.epicOrderCacheKey, "{}")
    self.orderCahceInfo = Json.decode(str)

    self.waitRestoreOrder = {}
    for orderId, transactionId in pairs(self.orderCahceInfo) do
        table.insert(self.waitRestoreOrder, orderId)
    end
    self:TryRestoreOrder()
end

function M:OnLoginFailed(resultCode)
    _loginCallbackInfo = nil
    _token = nil
    _localUserId = nil
    logError("Epic Login Failed %s", resultCode)
end

function M:QueryOffers()
    self.productsData = {}
    EpicSDKManager.Instance:QueryOffers(function(resultCode, queryOffers)
        for i = 0, queryOffers.Count - 1 do
            ---@type Epic.OnlineServices.Ecom.CatalogOffer
            local offer = queryOffers[i]
            local price = offer.CurrentPrice64 * (0.1 ^ offer.DecimalPoint)
            local data = { metadata = {
                isoCurrencyCode = offer.CurrencyCode:ToString(),
                localizedPrice = price
            } }
            self.productsData[offer.Id:ToString()] = data
        end

        if self.waitBuyProductId ~= nil then
            self:BuyProduct(self.waitBuyProductId)
        end
    end)
end

function M:GetProduct(productId)
    local offerId = self:ProductIdToOfferId(productId)
    return self.productsData[offerId]
end

function M:ProductIdToOfferId(productId)
    return self.productIdToOfferIdDict[productId]
end

function M:GetToken()
    return _token ~= nil and _token.AccessToken:ToString() or ""
end

function M:GetLocalUserId()
    return _localUserId ~= nil and _localUserId:ToString() or ""
end

function M:IsLogin()
    if _loginCallbackInfo == nil or _token == nil or _localUserId == nil then
        return false
    end

    return true
end

function M:BuyProduct(productId, optionalItemID, orderId)
    if not self:IsLogin() then
        self.waitBuyProductId = productId
        self:Login()
        return
    end

    self:CacheOrder(orderId, "")

    local offerId = self:ProductIdToOfferId(productId)
    self.waitBuyProductId = nil
    EpicSDKManager.Instance:CheckOutOverlay(offerId, orderId, function(checkoutCallbackInfo)
        local resultCode = checkoutCallbackInfo.ResultCode
        local transactionId = checkoutCallbackInfo.TransactionId ~= nil and checkoutCallbackInfo.TransactionId:ToString() or ""

        if resultCode == Epic.OnlineServices.Result.Success then
            local token = self:GetToken()
            local localUserId = self:GetLocalUserId()
            log("Epic BuyProduct id:%s epicId:%s code:%s oderId:%s transactionId:%s localUserId:%s", productId, offerId, resultCode, orderId, transactionId, localUserId)
            self:completePaymentOrder(orderId, token, transactionId, localUserId)
        elseif resultCode == Epic.OnlineServices.Result.EcomPurchaseProcessing then
            log("Epic BuyProduct id:%s epicId:%s code:%s oderId%s", productId, offerId, resultCode, orderId)
            self:OnEcomPurchaseProcessing(orderId, transactionId)
        elseif resultCode == Epic.OnlineServices.Result.Canceled then
            log("Epic BuyProduct id:%s epicId:%s code:%s oderId%s", productId, offerId, resultCode, orderId)
            -- 玩家主动取消订单
            self:ClearOrder(offerId)
        else
            -- 其他情况返回
            log("Epic BuyProduct id:%s epicId:%s code:%s oderId%s", productId, offerId, resultCode, orderId)
            self:CacheOrder(orderId, transactionId)
        end
    end)
end

function M:OnEcomPurchaseProcessing(orderId, transactionId)
    self:CacheOrder(orderId, transactionId)

    self.waitRestoreOrder = {}
    for orderId, transactionId in pairs(self.orderCahceInfo) do
        table.insert(self.waitRestoreOrder, orderId)
    end

    self.timerTable:StopAll()
    self.timerTable:Append(function()
        self:TryRestoreOrder()
    end, 5, 1)
end

function M:CacheOrder(orderId, transactionId)
    self.orderCahceInfo[orderId] = transactionId
    local str = Json.encode(self.orderCahceInfo)
    csharp.CryptoPrefs.SetString(self.epicOrderCacheKey, str)
end

function M:ClearOrder(orderId)
    self.orderCahceInfo[orderId] = nil
    local str = Json.encode(self.orderCahceInfo)
    csharp.CryptoPrefs.SetString(self.epicOrderCacheKey, str)
end

function M:TryRestoreOrder()
    local cnt =  #self.waitRestoreOrder
    if cnt <= 0 then
        return
    end

    local orderId = self.waitRestoreOrder[cnt]
    if orderId == nil then
        return
    end

    local transactionId = self.orderCahceInfo[orderId]
    local token = self:GetToken()
    local localUserId = self:GetLocalUserId()
    self:restorePaymentOrder(orderId, token, transactionId, localUserId)
end

--region-----------------------------------------REQ----------------------------
function M:completePaymentOrder(orderId, accessToken, transactionId, identityId)
    local data = {
        orderID = orderId,
        accessToken = accessToken,
        transactionId = transactionId,
        identityId = identityId,
    }
    HttpUtil.MjGamePost("store/completePaymentOrder", data, RSP.completePaymentOrder, data)
end

function M:restorePaymentOrder(orderId, accessToken, transactionId, identityId)
    local data = {
        orderID = orderId,
        accessToken = accessToken,
        transactionId = transactionId,
        identityId = identityId,
    }
    HttpUtil.MjGamePost("store/restorePaymentOrder", data, RSP.restorePaymentOrder, data, true)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.completePaymentOrder(ret_data, req_data)
    if not ret_data or not ret_data.data then
        return
    end

    ---@type EpicSDKModel
    local self = _instance

    self:ClearOrder(req_data.orderID)
end

function RSP.restorePaymentOrder(ret_data, req_data)
    if not ret_data then
        return
    end

    ---@type EpicSDKModel
    local self = _instance

    if ret_data.data then
        self:ClearOrder(req_data.orderID)
    end

    for i, orderId in ipairs(self.waitRestoreOrder) do
        if orderId == req_data.orderID then
            table.remove(self.waitRestoreOrder, i)
            break
        end
    end

    self:TryRestoreOrder()
end
--endregion--------------------------------------RSP----------------------------

return M