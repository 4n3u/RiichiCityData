---@class DMMGamesSDKModel
local M = class()

local DEFAULT_PRODUCT_TYPE = 0
local Application = UnityEngine.Application
local RuntimePlatform = UnityEngine.RuntimePlatform
local DMM_PRODUCT_ICON_ITEM_IDS = {
    [EnumDefine.VirtualItemID.Ticket] = UIHelper.GetTickIcon,
    [EnumDefine.VirtualItemID.OutfitTokens] = UIHelper.GetOutfitIcon,
}
local function safeDecode(json)
    if json == nil or json == "" then
        return nil
    end

    local ok, data = pcall(function()
        return Json.decode(json)
    end)

    if ok then
        return data
    end

    logError("DMMGamesSDKModel decode json failed %s", json)
    return nil
end

local function safeEncode(data)
    if data == nil then
        return ""
    end

    if type(data) == "string" then
        return data
    end

    local ok, json = pcall(function()
        return Json.encode(data)
    end)

    return ok and json or ""
end

local function decodeMaybeJson(data)
    if data == nil or data == "" then
        return nil
    end

    if type(data) == "table" then
        return data
    end

    return safeDecode(data)
end

local function pick(data, ...)
    if data == nil then
        return nil
    end

    for i = 1, select("#", ...) do
        local key = select(i, ...)
        if data[key] ~= nil then
            return data[key]
        end
    end

    return nil
end

local function normalizeProductKey(value)
    if value == nil or value == "" then
        return nil
    end

    return tostring(value)
end

local function getProductKey(data)
    return normalizeProductKey(pick(data, "storeSpecificId", "productId", "productID", "voucher_id"))
end

local function getDMMIAPStaticProperty(propertyName)
    local ok, value = pcall(function()
        require 'tolua.reflection'
        tolua.loadassembly("dmm.games.sdk.iap")
        tolua.loadassembly("dmm.games.sdk")

        local BindingFlags = System.Reflection.BindingFlags
        local publicStatic = BindingFlags.Public | BindingFlags.Static
        local modelPropertyFlags = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance
        local utilType = tolua.findtype("Dmm.Games.Sdk.Unity.Purchasing.DmmGamesIapUtil")
        if utilType == nil then
            utilType = typeof("Dmm.Games.Sdk.Unity.Purchasing.DmmGamesIapUtil")
        end
        if utilType ~= nil then
            local property = tolua.getproperty(utilType, propertyName, publicStatic)
            if property ~= nil then
                local result = property:Get(nil, {})
                print("getDMMIAPStaticProperty1 ",result);
                if result ~= nil then
                    return tostring(result)
                end
            end

            local initModelProperty = tolua.getproperty(utilType, "InitModel", publicStatic)
            local initModel = initModelProperty ~= nil and initModelProperty:Get(nil, {}) or nil
            if initModel ~= nil then
                local initModelType = initModel:GetType()
                local modelProperty = tolua.getproperty(initModelType, propertyName, modelPropertyFlags)
                if modelProperty ~= nil then
                    local result = modelProperty:Get(initModel, {})
                    print("getDMMIAPStaticProperty2 ",result);
                    if result ~= nil then
                        return tostring(result)
                    end
                end
            end

            local method = tolua.gettypemethod(utilType, "get_" .. propertyName, publicStatic)
            if method ~= nil then
                local result = method:Call()
                if result ~= nil then
                    return tostring(result)
                end
            end
        end

        local iapType = tolua.findtype("Dmm.Games.Sdk.DmmGamesSdk+Iap")
        if iapType == nil then
            iapType = typeof("Dmm.Games.Sdk.DmmGamesSdk+Iap")
        end
        if iapType == nil then
            return ""
        end

        local property = tolua.getproperty(iapType, propertyName, publicStatic)
        if property ~= nil then
            local result = property:Get(nil, {})
            if result ~= nil then
                return tostring(result)
            end
        end

        local method = tolua.gettypemethod(iapType, "get_" .. propertyName, publicStatic)
        if method == nil then
            return ""
        end

        local result = method:Call()
        return result ~= nil and tostring(result) or ""
    end)
    return ok and value or ""
end

local function callListener(callback, callbackSelf, ...)
    if callback == nil then
        return
    end

    if callbackSelf ~= nil then
        callback(callbackSelf, ...)
    else
        callback(...)
    end
end

function M:Init()
    self.config = {}
    self.openId = ""
    self.accessToken = ""
    self.gamesId = ""
    self.oneTimeToken = ""
    self.initSuccess = false
    self.isIAPInitialize = false
    self.productsData = {}
    self.iapProductsByProductId = {}
    self.pendingOrders = {}
    self.buyPayloadByProductId = {}
    self.curBuyProductId = nil
    self.isDMMBuying = false
    self.loginCallBack = nil
    self.loginSelf = nil
    self.sdkCallback = nil
    self.sdkCallbackSelf = nil
    self.payCallback = nil
    self.payCallbackSelf = nil
end

function M:Release()
    self:UnInit()
end


function M:SetConfig(config)
    if config == nil then
        config = {
            appId = "",
            consumerKey= "",
            consumerSecret = "",
            gameName = "麻雀一番街",
            sandbox = true,
            standaloneAuthEnable = false,
            profileRegisterSkipEnable = true,
            oauthSignaturePublicKey = "",
            webViewTimeoutMillis = 0,
            commandPrefix = "",
            --androidAuthParams={
            --    clientId = "",
            --    clientSecret = "",
            --    secretKey = "",
            --    redirectUri = "",
            --    connectionTimeoutMillis = 0,
            --    readTimeoutMillis = 0
            --}
        }
        
        if AppInfo.ChannelCode =="sandbox" then
            config.sandbox = true;
            if Application.platform == RuntimePlatform.Android then
                config.appId = "709278";
                config.consumerKey = "YZsa3nDW30pPBc2b";
                config.consumerSecret = "3pc7f4ZTFDgkTyZGmcGfr?9j3h5pkWr?";
                config.apiToken = "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJqdGkiOiJiZjc0YWQ4MS1iMWQyLTQxYjMtYTlmNS1kMjhlNDJhZDIxNjQiLCJhdWQiOiI1YjAxOGJiZS02ODEwLTQ0ZmYtYjVjZi04YTlmOWM5MzQzYjUifQ.XSdmtLzFBl_Jbl9GCmvjHMpxAVimzQaHVCrxnc3HMkY14zpmJJ5uDYKGULugj9kDXvmBdjtf05jQD1PKyXsNuQfW7GUDgLPv9j25ZUt8BmId9TStXrW4O802Lwcu4tKIv0q6tYfL9m-qrhW2-p4c_e5AiVzs0M-VDE6i1pumllO4jTDjWlx_moGyd99TLZ-5ynmNv1uIAkdjQln8HLR6kAwlSjay4kbbhR5FjDnAS4ijzDfAaVtkj4rUAoyrCChEvEthZJQ3ZMWvAC-hQvLgKqJVuYjaFTBcJgryAMopXEP4yLjHdeZVbJZUvDwCTa6mErs8CPcaw2_EQm0YzFYIPg";
            elseif Application.platform == RuntimePlatform.WindowsPlayer then
                config.appId = "1303";
                config.consumerKey = "4PsldIUIkVq9M63H";
                config.consumerSecret = "ld9pgdPf@c[_myNjL-rS0C8V6C9-OutH";
                config.apiToken = "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJqdGkiOiJiOTA4NDE1YS03Mzk5LTRiM2YtYTI2NC1kYTRjYTJmMWUzMTQiLCJhdWQiOiI1NGQzZTk3OS0yYjczLTRhYzItYmI1OS0xOTdjZjgwMjhkM2IifQ.NbeFtvV4Uvj3GE8LFTb3KZ0CacEzJr6_SBIqrJK6wjeW4l3M1A1OdzzB1ULSFsV9p432kRTkOSLXEw-lGBOtOVDWkun-VLbD-KgUgQh8c2zrlQpCd1qkgrsNUEgZUqsQutCG732Jf8VkLk2WJ-0ffIggBFV3k6H72RiJMgsTVh_Y9Yk7AkQwITxWRzE-obo12OoZxZ32fq4kjdJyCEkh5d7WNo8W2JuIfB087NFwmfUgGwxz3A8nILTCiMRaxFIEa8uVLKEHb8M8C3aGvH49jsmJccqKGeURPkGFzw4iHjQ4y9akTzwB0M00ko_4PEnXbcaBsc5rB6XFS23p_6GtzQ";
            end
        else
            config.sandbox = false;
            if Application.platform == RuntimePlatform.Android then
                config.appId = "704503";
                config.consumerKey = "sOT6mADdAyEq5GRO";
                config.consumerSecret = "O]PQIByBHwNa5kGgs1gq[1wDVKAHMwo8";
                config.apiToken = "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJqdGkiOiJiZjc0YWQ4MS1iMWQyLTQxYjMtYTlmNS1kMjhlNDJhZDIxNjQiLCJhdWQiOiI1YjAxOGJiZS02ODEwLTQ0ZmYtYjVjZi04YTlmOWM5MzQzYjUifQ.XSdmtLzFBl_Jbl9GCmvjHMpxAVimzQaHVCrxnc3HMkY14zpmJJ5uDYKGULugj9kDXvmBdjtf05jQD1PKyXsNuQfW7GUDgLPv9j25ZUt8BmId9TStXrW4O802Lwcu4tKIv0q6tYfL9m-qrhW2-p4c_e5AiVzs0M-VDE6i1pumllO4jTDjWlx_moGyd99TLZ-5ynmNv1uIAkdjQln8HLR6kAwlSjay4kbbhR5FjDnAS4ijzDfAaVtkj4rUAoyrCChEvEthZJQ3ZMWvAC-hQvLgKqJVuYjaFTBcJgryAMopXEP4yLjHdeZVbJZUvDwCTa6mErs8CPcaw2_EQm0YzFYIPg";
            elseif Application.platform == RuntimePlatform.WindowsPlayer then
                config.appId = "716223";
                config.consumerKey = "lyBO29SP7YCJojGH";
                config.consumerSecret = "hwIQ?JzTdFTAEnfNPRaRuFg6Huunpi5Z";
                config.apiToken = "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJqdGkiOiJiOTA4NDE1YS03Mzk5LTRiM2YtYTI2NC1kYTRjYTJmMWUzMTQiLCJhdWQiOiI1NGQzZTk3OS0yYjczLTRhYzItYmI1OS0xOTdjZjgwMjhkM2IifQ.NbeFtvV4Uvj3GE8LFTb3KZ0CacEzJr6_SBIqrJK6wjeW4l3M1A1OdzzB1ULSFsV9p432kRTkOSLXEw-lGBOtOVDWkun-VLbD-KgUgQh8c2zrlQpCd1qkgrsNUEgZUqsQutCG732Jf8VkLk2WJ-0ffIggBFV3k6H72RiJMgsTVh_Y9Yk7AkQwITxWRzE-obo12OoZxZ32fq4kjdJyCEkh5d7WNo8W2JuIfB087NFwmfUgGwxz3A8nILTCiMRaxFIEa8uVLKEHb8M8C3aGvH49jsmJccqKGeURPkGFzw4iHjQ4y9akTzwB0M00ko_4PEnXbcaBsc5rB6XFS23p_6GtzQ";
            end
        end
    end
    self.config = config or {}
end

function M:GetConfig()
    return self.config or {}
end

function M:SetSDKCallback(callback, callbackSelf)
    self.sdkCallback = callback
    self.sdkCallbackSelf = callbackSelf
end

function M:SetPayCallback(callback, callbackSelf)
    self.payCallback = callback
    self.payCallbackSelf = callbackSelf
end

function M:LoginCallBack()
    UIHelper.HideView(UIViewDef.Waiting)
    if self.loginCallBack ~= nil then
        callListener(self.loginCallBack, self.loginSelf, self)
        self.loginCallBack = nil
        self.loginSelf = nil
    end
end

function M:InitSDK(config, callback, callbackSelf)
    self:SetConfig(config)
    self.loginCallBack = callback
    self.loginSelf = callbackSelf
    self.initSuccess = false

    local cfg = self:GetConfig()
    local androidAuth = cfg.androidAuthParams or cfg.authParams
    if androidAuth ~= nil then
        DMMGamesSDKManager.Instance:SetAndroidAuthParams(
            androidAuth.clientId or "",
            androidAuth.clientSecret or "",
            androidAuth.secretKey or "",
            androidAuth.redirectUri or "",
            androidAuth.connectionTimeoutMillis or 0,
            androidAuth.readTimeoutMillis or 0)
    end

    DMMGamesSDKManager.Instance:InitByCurrentPlatform(function(type, success, error, openId, accessToken, gamesId, oneTimeToken)
        self:OnSDKCallback(type, success, error, openId, accessToken, gamesId, oneTimeToken)
    end,
        cfg.appId or "",
        cfg.consumerKey or "",
        cfg.consumerSecret or "",
        cfg.gameName or "",
        cfg.sandbox == true,
        cfg.standaloneAuthEnable == true,
        cfg.profileRegisterSkipEnable == true,
        cfg.oauthSignaturePublicKey or cfg.oauthPublicKey or "",
        cfg.webViewTimeoutMillis or 0,
        cfg.commandPrefix or "")
end

function M:OnSDKCallback(type, success, error, openId, accessToken, gamesId, oneTimeToken)
    log("DMMGamesSDKManager sdk callback %s %s %s %s %s %s %s", type, success, error,openId,accessToken,gamesId,oneTimeToken);
    if type == DMMGamesCallbackEnum.DMMInitComplete then
        self.initSuccess = true
        self.openId = openId or DMMGamesSDKManager.Instance:GetOpenId()
        self.accessToken = accessToken or DMMGamesSDKManager.Instance:GetAccessToken()
        self.gamesId = gamesId or DMMGamesSDKManager.Instance:GetGamesId()
        self.oneTimeToken = oneTimeToken or DMMGamesSDKManager.Instance:GetOneTimeToken()
        self:InitIAP(Configuration.product_config)
    elseif type == DMMGamesCallbackEnum.DMMInitFail then
        self.initSuccess = false
        logError("DMMGamesSDKManager init failed %s", error)
        GameModules.UIMgr:ShowMask(false)
    end

    callListener(self.sdkCallback, self.sdkCallbackSelf, type, success, error, openId, accessToken, gamesId, oneTimeToken)
end

function M:IsInitSuccess()
    return self.initSuccess or DMMGamesSDKManager.Instance:IsInitialized()
end

function M:IsIAPInit()
    return self.isIAPInitialize or DMMGamesSDKManager.Instance:IsIAPInitialized()
end

function M:GetToken()
    if self.accessToken == nil or self.accessToken == "" then
        self.accessToken = DMMGamesSDKManager.Instance:GetAccessToken()
    end
    return self.accessToken or ""
end

function M:GetOneTimeToken()
    if self.oneTimeToken == nil or self.oneTimeToken == "" then
        self.oneTimeToken = DMMGamesSDKManager.Instance:GetOneTimeToken()
    end
    return self.oneTimeToken or ""
end

function M:GetLoginToken()
    local oneTimeToken = self:GetOneTimeToken()
    print("GetLoginToken1 ",oneTimeToken);
    if oneTimeToken ~= nil and oneTimeToken ~= "" then
        return oneTimeToken
    end
    print("GetLoginToken2 ",self:GetToken());
    return self:GetToken()
end

function M:GetServerLoginParams()
    print("GetServerLoginParams ","open:",self:GetOpenId(),"GetGamesId:",self:GetGamesId(),"GetGamesId:",self:GetIAPGamesId());
    if Application.platform == RuntimePlatform.Android then
        local gamesIdToken = self:GetIAPGamesId()
        local gamesIdSign = self:GetGamesIdSignature()
        local viewerId = self:GetGamesId();
        return gamesIdSign or "", gamesIdToken or "",viewerId or ""
    end

    return self:GetGamesIdSignature(), self:GetOpenId(), self:GetIAPGamesId()
end



function M:GetOpenId()
    if self.openId == nil or self.openId == "" then
        self.openId = DMMGamesSDKManager.Instance:GetOpenId()
    end
    return self.openId or ""
end

function M:GetGamesId()
    if self.gamesId == nil or self.gamesId == "" then
        self.gamesId = DMMGamesSDKManager.Instance:GetGamesId()
    end
    return self.gamesId or ""
end

function M:GetIAPGamesId()
    return DMMGamesSDKManager.Instance:GetIAPGamesId() or ""
end

function M:GetGamesIdSignature()
    return DMMGamesSDKManager.Instance:GetGamesIdSignature() or ""
end

function M:GetIAPViewerId()
    return getDMMIAPStaticProperty("ViewerId")
end

function M:GetWelcomeName()
    local gamesId = self:GetGamesId()
    if gamesId ~= nil and gamesId ~= "" then
        return gamesId
    end

    return self:GetOpenId()
end

function M:SetLoginCallBack(callback, callbackSelf)
    UIHelper.ShowView(UIViewDef.Waiting, false)
    self.loginCallBack = callback
    self.loginSelf = callbackSelf

    if self:IsInitSuccess() then
        self:LoginCallBack();
    else
        self:InitSDK(self:GetConfig(), callback, callbackSelf)
    end
end

function M:BuildProductArrays(products)
    local productIds = {}
    local storeSpecificIds = {}
    local productTypes = {}

    for _, product in ipairs(products or {}) do
        local productId = pick(product, "voucher_id")
        if productId ~= nil and productId ~= "" then
            local storeSpecificId = pick(product, "voucher_id") or productId
            local productType = DEFAULT_PRODUCT_TYPE
            table.insert(productIds, tostring(productId))
            table.insert(storeSpecificIds, tostring(storeSpecificId))
            table.insert(productTypes, tonumber(productType) or DEFAULT_PRODUCT_TYPE)
        end
    end

    return productIds, storeSpecificIds, productTypes
end

function M:LoadProductItemSprite(product)
    local itemId = tonumber(pick(product, "item_id", "itemID"))
    if itemId == nil then
        return nil
    end

    local getIconName = DMM_PRODUCT_ICON_ITEM_IDS[itemId]
    if getIconName ~= nil then
        local num = tonumber(pick(product, "num", "voucher_num"))
        if num == nil then
            logWarn("DMM product item num missing itemId=%s", tostring(itemId))
            return nil
        end

        local iconName = getIconName(num)
        if iconName == nil or iconName == "" then
            logWarn("DMM product item icon name missing itemId=%s num=%s", tostring(itemId), tostring(num))
            return nil
        end

        local sprite = GameModules.ResMgr:LoadAtlasSprite(EnumDefine.AtlasName.ShopItems, iconName)
        if sprite == nil then
            logWarn("DMM product item sprite missing itemId=%s icon=%s", tostring(itemId), tostring(iconName))
        end
        return sprite
    end

    local itemCfg = Configuration.item_config and Configuration.item_config[itemId]
    if itemCfg == nil or itemCfg.icon == nil or itemCfg.icon == "" then
        logWarn("DMM product item icon config missing itemId=%s", tostring(itemId))
        return nil
    end

    local sprite = GameModules.ResMgr:LoadSprite(EResType.Icon_Item, itemCfg.icon)
    if sprite == nil then
        logWarn("DMM product item sprite missing itemId=%s icon=%s", tostring(itemId), tostring(itemCfg.icon))
    end
    return sprite
end

function M:SetupProductIcon(product)
    local productId = pick(product, "voucher_id")
    if productId == nil or productId == "" then
        return
    end

    local sprite = self:LoadProductItemSprite(product)
    if sprite ~= nil then
        DMMGamesSDKManager.Instance:SetProductIconBySprite(tostring(productId), sprite)
    end
end

function M:InitIAP(products, callback, callbackSelf)
    local cfg = self:GetConfig()
    local token = cfg.apiToken;
    local productList = products;
    self.iapProductsByProductId = {}
    for _, product in ipairs(productList or {}) do
        local productId = pick(product, "voucher_id")
        if productId ~= nil and productId ~= "" then
            self.iapProductsByProductId[tostring(productId)] = product
        end
    end
    local productIds, storeSpecificIds, productTypes = self:BuildProductArrays(productList)

    log("DMM IAP Init start, product count = %s", #(productList or {}))
    log("DMM IAP Init productIds = %s", TableUtil.ToString(productIds))
    log("DMM IAP Init storeSpecificIds = %s", TableUtil.ToString(storeSpecificIds))

    self.payCallback = callback or self.payCallback
    self.payCallbackSelf = callbackSelf or self.payCallbackSelf
    self.isIAPInitialize = false

    DMMGamesSDKManager.Instance:IAPInitialize(token, productIds, storeSpecificIds, productTypes, function(type, success, error, data, extra)
        self:OnPayCallback(type, success, error, data, extra)
    end)
end

function M:OnPayCallback(type, success, error, data, extra)
    log("=== DMMGamesSDKManager pay callback === type=%s success=%s error=%s", tostring(type), tostring(success), tostring(error))

    if type == DMMGamesCallbackEnum.DMMIAPInitComplete then
        self.isIAPInitialize = true
        Event.Brocast(InternalEvt.ON_IAP_INIT_RESULT, true)
        log("gamesid_token %s",self:GetIAPGamesId())
        log("gamesid_sign %s",self:GetGamesIdSignature())
        self:LoginCallBack();
        --self:RestorePurchases()
    elseif type == DMMGamesCallbackEnum.DMMIAPInitFail then
        self.isIAPInitialize = false
        Event.Brocast(InternalEvt.ON_IAP_INIT_RESULT, false)
        logError("DMM IAP init failed %s", error)
    elseif type == DMMGamesCallbackEnum.DMMProductsFetched then
        log("DMM products fetched raw data = %s", data)
        self:SetDMMProducts(data)
    elseif type == DMMGamesCallbackEnum.DMMProductsFetchFailed then
        logError("DMM products fetch failed %s", error)
    elseif type == DMMGamesCallbackEnum.DMMPurchasePending then
        self:OnPurchasePending(data, extra)
    elseif type == DMMGamesCallbackEnum.DMMPurchaseConfirmed then
        self:OnPurchaseConfirmed(success, error, data)
    elseif type == DMMGamesCallbackEnum.DMMPurchaseFailed then
        self:OnPurchaseFailed(error, data, extra)
    elseif type == DMMGamesCallbackEnum.DMMRestorePurchasesFetched then
        self:OnRestorePurchasesFetched(data)
    elseif type == DMMGamesCallbackEnum.DMMRestorePurchasesFailed then
        logError("DMM restore purchases failed %s", error)
    elseif type == DMMGamesCallbackEnum.DMMStorePaymentCreated then
        self.lastStorePayment = safeDecode(data)
    elseif type == DMMGamesCallbackEnum.DMMStorePaymentDialogResult then
        self.lastStorePaymentDialogResult = safeDecode(data)
    elseif type == DMMGamesCallbackEnum.DMMError then
        logError("DMM error %s", error)
        if self.isDMMBuying == true then
            self:ClearDMMBuyingState(nil, "dmm_error", self:GetIAPError())
        end
    end
    callListener(self.payCallback, self.payCallbackSelf, type, success, error, data, extra)
end

function M:SetDMMProducts(productsJson)
    local products = safeDecode(productsJson)
    if products == nil then
        logError("DMM SetDMMProducts decode failed, raw json = %s", productsJson)
        return
    end

    self.productsData = {}
    log("DMM SetDMMProducts decoded count = %s", #products)
    for _, item in ipairs(products) do
        local productKey = getProductKey(item)
        if productKey ~= nil then
            item.metadata = {
                localizedTitle = item.localizedTitle,
                localizedDescription = item.localizedDescription,
                localizedPriceString = item.localizedPriceString,
                localizedPrice = tonumber(item.localizedPrice) or 0,
                isoCurrencyCode = item.isoCurrencyCode,
            }
            self.productsData[productKey] = item
            log("DMM Product loaded productId=%s storeSpecificId=%s title=%s price=%s currency=%s priceStr=%s",
                tostring(item.productId),
                tostring(item.storeSpecificId),
                tostring(item.localizedTitle),
                tostring(item.localizedPrice),
                tostring(item.isoCurrencyCode),
                tostring(item.localizedPriceString))
        else
            logWarn("DMM Product item missing key, raw item = %s", TableUtil.ToString(item))
        end
    end

    log("DMM products cache complete, total cached = %s", TableUtil.ToString(self.productsData))
end

function M:GetDMMProduct(productKey)
    productKey = normalizeProductKey(productKey)
    return self.productsData and self.productsData[productKey]
end

function M:GetProduct(productId)
    return self:GetDMMProduct(productId)
end

function M:BuyProduct(productId, developerPayload)
    local productKey = normalizeProductKey(productId)
    if productKey == nil then
        logError("DMM BuyProduct productId is empty")
        return
    end

    if not self:IsIAPInit() then
        logError("DMM BuyProduct IAP is not initialized %s", productKey)
        return
    end

    self:SetupProductIcon((self.iapProductsByProductId and self.iapProductsByProductId[productKey]) or self:GetDMMProduct(productKey))
    self.curBuyProductId = productKey
    self.isDMMBuying = true
    GameModules.UIMgr:ShowMask(true)
    self.buyPayloadByProductId[productKey] = developerPayload
    log("DMM BuyProduct productId=%s payload=%s", tostring(productKey), TableUtil.ToString(developerPayload))
    DMMGamesSDKManager.Instance:BuyProduct(productKey, safeEncode(developerPayload))
end

function M:ClearDMMBuyingState(productKey, reason, iapError)
    productKey = normalizeProductKey(productKey) or self.curBuyProductId
    local iapErrorText = iapError ~= nil and TableUtil.ToString(iapError) or ""
    log("DMM clear buying state productId=%s reason=%s iapError=%s", tostring(productKey), tostring(reason), tostring(iapErrorText))

    self.isDMMBuying = false
    self.curBuyProductId = nil
    GameModules.UIMgr:ShowMask(false)
    UIHelper.HideView(UIViewDef.Waiting)
    self:ForceRemoveTouchBlock()
    self:ClearIAPError()

    if productKey ~= nil then
        self.pendingOrders[productKey] = nil
        self.buyPayloadByProductId[productKey] = nil
    end

    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    if payModel ~= nil then
        payModel:SetPayingSku(nil)
    end
end

function M:OnPurchasePending(orderJson, extra)
    log("DMM OnPurchasePending raw orderJson = %s", tostring(orderJson))

    local order = safeDecode(orderJson)
    if order == nil then
        logError("DMM OnPurchasePending decode failed")
        return
    end

    local callbackExtra = decodeMaybeJson(extra)
    local productKey = getProductKey(order)
    local inAppPurchaseData = pick(order, "inAppPurchaseData", "purchaseData", "data")
    local inAppDataSignature = pick(order, "inAppDataSignature", "signature")

    if inAppPurchaseData == nil and callbackExtra ~= nil then
        inAppPurchaseData = pick(callbackExtra, "inAppPurchaseData", "purchaseData", "data")
    end
    if inAppDataSignature == nil and callbackExtra ~= nil then
        inAppDataSignature = pick(callbackExtra, "inAppDataSignature", "signature")
    end
    if inAppDataSignature == nil and order.extra ~= nil then
        inAppDataSignature = pick(order.extra, "inAppDataSignature", "signature")
    end
    if inAppPurchaseData == nil and order.extra ~= nil then
        inAppPurchaseData = pick(order.extra, "inAppPurchaseData", "purchaseData", "data")
    end
    if productKey == nil and callbackExtra ~= nil then
        productKey = getProductKey(callbackExtra)
    end

    if productKey ~= nil then
        self.pendingOrders[productKey] = order
    end

    log("DMM OnPurchasePending parsed productId=%s hasPurchaseData=%s hasSignature=%s",
        tostring(productKey),
        tostring(inAppPurchaseData ~= nil and inAppPurchaseData ~= ""),
        tostring(inAppDataSignature ~= nil and inAppDataSignature ~= ""))

    if inAppPurchaseData == nil or inAppPurchaseData == "" or inAppDataSignature == nil or inAppDataSignature == "" then
        logError("DMM OnPurchasePending missing purchase fields order=%s", TableUtil.ToString(order))
        self:ClearDMMBuyingState(productKey, "pending_missing_fields", self:GetIAPError())
        return
    end

    local payload = productKey and self.buyPayloadByProductId[productKey] or nil
    local optionalItemId = payload and payload.optionalItemId or nil

    local ok, err = xpcall(function()
        GameModules.ModelMgr:GetModel(EModelType.Shop):dmmPayCallback(
            inAppPurchaseData,
            inAppDataSignature,
            productKey,
            optionalItemId
        )
    end, debug.traceback)

    if not ok then
        logError("DMM OnPurchasePending dmmPayCallback failed %s", tostring(err))
        self:ClearDMMBuyingState(productKey, "pending_callback_failed", self:GetIAPError())
    end
end

function M:OnPurchaseConfirmed(success, error, orderJson)
    local order = safeDecode(orderJson)
    local productKey = getProductKey(order)
    if productKey ~= nil then
        self.pendingOrders[productKey] = nil
        self.buyPayloadByProductId[productKey] = nil
    end

    if not success then
        logError("DMM purchase confirm failed %s", error)
        self:ClearDMMBuyingState(productKey, "confirm_failed", self:GetIAPError())
    else
        self:ClearDMMBuyingState(productKey, "confirmed", nil)
    end
end

function M:OnPurchaseFailed(error, productId, orderJson)
    local productKey = normalizeProductKey(productId)
    local order = safeDecode(orderJson)
    if productKey == nil then
        productKey = getProductKey(order)
    end

    local errorText = tostring(error or "")
    local isUserCanceled = string.find(errorText, "User canceled", 1, true) ~= nil
        or string.find(errorText, "code : 809", 1, true) ~= nil
        or string.find(errorText, "code: 809", 1, true) ~= nil

    if isUserCanceled then
        log("DMM purchase canceled productId=%s error=%s", tostring(productKey), errorText)
    else
        logError("DMM purchase failed %s %s", productKey, error)
        logError("DMM purchase failed productId=%s error=%s orderJson=%s", tostring(productKey), tostring(error), tostring(orderJson))
    end
    local iapError = self:GetIAPError()
    self:ClearDMMBuyingState(productKey, isUserCanceled and "cancel" or "failed", iapError)
end

function M:OnRestorePurchasesFetched(ordersJson)
    local orders = safeDecode(ordersJson)
    if orders == nil then
        logError("DMM restore purchases decode failed raw=%s", tostring(ordersJson))
        return
    end

    log("DMM restore purchases fetched pendingCount=%s raw=%s",
        tostring(orders.pending and #orders.pending or 0),
        tostring(ordersJson))

    self.pendingOrders = {}
    for _, order in ipairs(orders.pending or {}) do
        local productKey = getProductKey(order)
        if productKey ~= nil then
            self.pendingOrders[productKey] = order
        end

        local inAppPurchaseData = pick(order, "inAppPurchaseData", "purchaseData", "data")
        local inAppDataSignature = pick(order, "inAppDataSignature", "signature")

        if (inAppPurchaseData == nil or inAppPurchaseData == "") and order.extra ~= nil then
            inAppPurchaseData = pick(order.extra, "inAppPurchaseData", "purchaseData", "data")
        end
        if (inAppDataSignature == nil or inAppDataSignature == "") and order.extra ~= nil then
            inAppDataSignature = pick(order.extra, "inAppDataSignature", "signature")
        end

        local optionalItemId = nil
        local purchaseData = decodeMaybeJson(inAppPurchaseData)
        local developerPayload = purchaseData and decodeMaybeJson(pick(purchaseData, "developerPayload", "payload"))
        if developerPayload ~= nil then
            optionalItemId = developerPayload.optionalItemId
        end

        if productKey ~= nil and inAppPurchaseData ~= nil and inAppPurchaseData ~= "" and inAppDataSignature ~= nil and inAppDataSignature ~= "" then
            log("DMM restore order replay productId=%s", tostring(productKey))
            GameModules.ModelMgr:GetModel(EModelType.Shop):dmmPayCallback(
                inAppPurchaseData,
                inAppDataSignature,
                productKey,
                optionalItemId
            )
        else
            logWarn("DMM restore order skipped productId=%s hasPurchaseData=%s hasSignature=%s",
                tostring(productKey),
                tostring(inAppPurchaseData ~= nil and inAppPurchaseData ~= ""),
                tostring(inAppDataSignature ~= nil and inAppDataSignature ~= ""))
        end
    end
end

function M:GetPendingOrder(productId)
    productId = normalizeProductKey(productId)
    return self.pendingOrders and self.pendingOrders[productId]
end

function M:ConfirmPendingPurchase(productId)
    local productKey = normalizeProductKey(productId)
    log("DMM ConfirmPendingPurchase productId=%s", tostring(productKey))
    DMMGamesSDKManager.Instance:ConfirmPendingPurchase(productKey)
end

function M:RestorePurchases()
    DMMGamesSDKManager.Instance:RestorePurchases()
end

function M:ClearIAPError()
    DMMGamesSDKManager.Instance:ClearIAPError()
end

function M:GetIAPError()
    return safeDecode(DMMGamesSDKManager.Instance:GetIAPError())
end

function M:SetPurchaseDialogSortOrderOffset(offset)
    DMMGamesSDKManager.Instance:SetPurchaseDialogSortOrderOffset(offset or 0)
end

function M:SetTouchBlock(enable)
    DMMGamesSDKManager.Instance:SetTouchBlock(enable == true)
end

function M:ForceRemoveTouchBlock()
    DMMGamesSDKManager.Instance:ForceRemoveTouchBlock()
end

function M:CreateStorePayment(param)
    param = param or {}
    DMMGamesSDKManager.Instance:CreateStorePayment(
        param.appId or "",
        param.guid or "",
        param.selector or "",
        param.message or "",
        param.callbackUrl or "",
        param.itemId or "",
        param.itemName or "",
        param.unitPrice or 0,
        param.quantity or 1,
        param.imageUrl or "",
        param.description or "")
end

function M:OpenLastStorePaymentDialog()
    DMMGamesSDKManager.Instance:OpenLastStorePaymentDialog()
end

function M:UnInit()
    self.isDMMBuying = false
    self.initSuccess = false
    self.isIAPInitialize = false
    self.loginCallBack = nil
    self.loginSelf = nil
    self.sdkCallback = nil
    self.sdkCallbackSelf = nil
    self.payCallback = nil
    self.payCallbackSelf = nil
    self.productsData = {}
    self.iapProductsByProductId = {}
    self.pendingOrders = {}
    self.buyPayloadByProductId = {}
    self.oneTimeToken = ""

    if DMMGamesSDKManager and not FunctionUtil.IsNil(DMMGamesSDKManager.Instance) then
        DMMGamesSDKManager.Instance:ClearCallbacks()
    end
end

return M
