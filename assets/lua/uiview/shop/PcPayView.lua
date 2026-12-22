--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/18 18:53:16
    Comment: pc支付相关
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local MaxWaitTime = 4
local M = class(UIViewBase)
--[[
    localization:包含多语言
    channel:支付方式，airwallex支持card，codapay支持linepay和payme，xsolla支持kakaopay、JCB、Mycard、Toss、Konbini和xsolla，paypal支持paypal
   payer;     // 支付商，airwallex、striple、codapay、xsolla、paypal、softworld(智冠服务商)
   apk_payer :// apk支付商
]]
local pay_params = {
  [EnumDefine.PcPayWay.VISA] = {icon = "shop_icon_visa",channel = "visa", payer = "airwallex"},
  [EnumDefine.PcPayWay.MASTER] = {icon = "shop_icon_master",channel = "master",payer = "airwallex"},
  [EnumDefine.PcPayWay.AMEX] = { icon = "shop_icon_amex",channel = "amex",payer = "striple" },
  [EnumDefine.PcPayWay.UNIONPAY] = {icon = "shop_icon_unionpay",channel = "unionpay",payer = "airwallex"},
  [EnumDefine.PcPayWay.LINEPAAY] = {icon = "shop_icon_linepay", channel = "linepay", payer = "codapay"},
  [EnumDefine.PcPayWay.PAYME] = {icon = "shop_icon_hsbc", channel = "payme", payer = "codapay"},
  [EnumDefine.PcPayWay.KAKAAOPAY] = {icon = "shop_icon_payment", channel = "kakaopay", payer = "xsolla"},
  [EnumDefine.PcPayWay.KAKAAOPAY_PC] = {icon = "shop_icon_payment", channel = "kakaopay", payer = "airwallex"}, --pc包的kakaopay
  [EnumDefine.PcPayWay.XSOLLA] = {icon = "shop_icon_other", channel = "xsolla", payer = "xsolla"},
  [EnumDefine.PcPayWay.UNIONPAY2] = {icon = "shop_icon_cc", channel = "card", payer = "airwallex", localization = true}, --银联,含Visa、MasterCard，Union Pay
  [EnumDefine.PcPayWay.PAYPAL] =  {icon = "shop_icon_paypal", channel = "paypal", payer = "paypal"},
  [EnumDefine.PcPayWay.MAYCARD] =  {icon = "shop_icon_mycard", channel = "Mycard", payer = "softworld"},
  [EnumDefine.PcPayWay.JCB] =  {icon = "shop_icon_jcb", channel = "JCB", payer = "airwallex"},
  [EnumDefine.PcPayWay.KONBINI] =  {icon = "shop_icon_konbini", channel = "Konbini", payer = "airwallex"},
  [EnumDefine.PcPayWay.TOSS] =  {icon = "shop_icon_toss", channel = "Toss", payer = "xsolla"},
  [EnumDefine.PcPayWay.ALIPAY] =  {icon = "shop_icon_alipay", channel = "AlipayHK", payer = "airwallex", apk_payer = "xsolla"},
  [EnumDefine.PcPayWay.BtiCash] =  {icon = "shop_icon_bitcash", channel = "Bitcash", payer = "xsolla"},
  [EnumDefine.PcPayWay.PayEasy] =  {icon = "shop_icon_payeasy", channel = "payeasy", payer = "airwallex"},
  [EnumDefine.PcPayWay.GrabPay] =  {icon = "shop_icon_grabpay", channel = "grabpay", payer = "airwallex"},
  [EnumDefine.PcPayWay.TNG] =  {icon = "shop_icon_tng", channel = "tng", payer = "airwallex"},
  [EnumDefine.PcPayWay.Boost] =  {icon = "shop_icon_boost", channel = "boost", payer = "airwallex"},
  [EnumDefine.PcPayWay.FPX] =  {icon = "shop_icon_fpx", channel = "fpx", payer = "airwallex"},
  [EnumDefine.PcPayWay.Dana] =  {icon = "shop_icon_dana", channel = "dana", payer = "airwallex"},
  [EnumDefine.PcPayWay.DOKUWallet] =  {icon = "shop_icon_dokuwallet", channel = "doku_ewallet", payer = "airwallex"},
  [EnumDefine.PcPayWay.GCash] =  {icon = "shop_icon_gcash", channel = "gcash", payer = "airwallex"},
  [EnumDefine.PcPayWay.DragonPay] =  {icon = "shop_icon_dragonpay", channel = "dragonpay", payer = "airwallex"},
  [EnumDefine.PcPayWay.ALIPAY2] =  {icon = "shop_icon_alipay2", channel = "Alipay", payer = "xsolla"}, --大陆 braintree 2  xsolla v.2026.5.20 @HW-18066
  [EnumDefine.PcPayWay.WeChat] =  {icon = "shop_icon_wechatpay", channel = "wechatpay", payer = "airwallex"}, --微信
  [EnumDefine.PcPayWay.Braintree] =  {icon = "shop_icon_four", channel = "braintree", payer = "braintree"}, --Braintree

}

--依据玩家的地区展示支付方式，目前只能通过语言
local country_to_pay = {
    [EnumDefine.CountryCode.JP] = {--日本
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.JCB,
        EnumDefine.PcPayWay.BtiCash,
        EnumDefine.PcPayWay.KONBINI,
        EnumDefine.PcPayWay.PayEasy,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.KR] = {--韩国
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.KAKAAOPAY,
        EnumDefine.PcPayWay.TOSS,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.TW] = {--台湾
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.LINEPAAY,
        EnumDefine.PcPayWay.MAYCARD,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.HK] = {--香港
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.MAYCARD,
        EnumDefine.PcPayWay.ALIPAY,
        EnumDefine.PcPayWay.ALIPAY2,
        EnumDefine.PcPayWay.WeChat,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.US] = {--美国
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.SG] = {--新家坡
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.GrabPay,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.MY] = {--马来
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.TNG,
        EnumDefine.PcPayWay.Boost,
        EnumDefine.PcPayWay.FPX,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.ID] = {--印尼
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.Dana,
        EnumDefine.PcPayWay.DOKUWallet,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.PH] = {--菲律宾
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.GCash,
        EnumDefine.PcPayWay.DragonPay,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.OTHER] = {--其他地区
        EnumDefine.PcPayWay.VISA,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.JCB,
        EnumDefine.PcPayWay.XSOLLA,
    },
    [EnumDefine.CountryCode.CN] = {--大陆
        -- EnumDefine.PcPayWay.WeChat,
        EnumDefine.PcPayWay.ALIPAY2,
        -- EnumDefine.PcPayWay.VISA,
        -- EnumDefine.PcPayWay.UNIONPAY,
        EnumDefine.PcPayWay.PAYPAL,
        EnumDefine.PcPayWay.Braintree,
        -- EnumDefine.PcPayWay.AMEX,
        EnumDefine.PcPayWay.XSOLLA,
      
    },
}

--PC IP = 韩国的支付方式
local KR_PCPAY = {
    EnumDefine.PcPayWay.VISA,
    EnumDefine.PcPayWay.KAKAAOPAY_PC,
    EnumDefine.PcPayWay.Braintree,
    EnumDefine.PcPayWay.TOSS,
    EnumDefine.PcPayWay.AMEX,
    EnumDefine.PcPayWay.UNIONPAY,
    EnumDefine.PcPayWay.XSOLLA,
}


function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.is_apk = false
    self.timerTable = nil
    self.count_timer = nil
end

function M:CheckPayLaterTip(ip_country_code,item_info)
    if item_info and item_info.productPrice and tonumber(item_info.productPrice) >= 3500 then
        if ip_country_code == EnumDefine.CountryCode.AU
                or ip_country_code == EnumDefine.CountryCode.DE
                or ip_country_code == EnumDefine.CountryCode.ES
                or ip_country_code == EnumDefine.CountryCode.GB
                or ip_country_code == EnumDefine.CountryCode.IT
                or ip_country_code == EnumDefine.CountryCode.FR
                or ip_country_code == EnumDefine.CountryCode.US then
            self.uiElemsBinder.payLater:SetActive(true);
            return true;
        else
            self.uiElemsBinder.payLater:SetActive(false);
        end
    end
end

function M:OnShow(item_info,select_option_id)
    --self.timerTable = TimerTable.new()
    if  item_info == nil then
        return 
    end
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    self.quesmail = "payments@mahjong-jp.com"
    self.select_option_id = select_option_id -- 自选礼包选择的物品id
    self.item_info = item_info
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local country_code = sdkModel:GetCountryCode()
    local pay_type_config = country_to_pay[country_code]
    if pay_type_config == nil then
        country_code = EnumDefine.CountryCode.OTHER;
        pay_type_config = country_to_pay[EnumDefine.CountryCode.OTHER]
    end
    local ip_country_code = sdkModel:GetIPCountryCode()
    if ip_country_code == EnumDefine.CountryCode.CN or ip_country_code == EnumDefine.CountryCode.HK then
        pay_type_config = country_to_pay[ip_country_code]
        country_code = ip_country_code
    end

    local os_type = Channel.current.ostype
    --pc包 韩国IP ，Kakaopay 支付商 => airwallex
    if os_type == const.os_type.win and AppInfo.Channel ~= ChannelName.steam then
        if ip_country_code == EnumDefine.CountryCode.KR then
            pay_type_config = KR_PCPAY
        end
    end

    local showtips = self:CheckPayLaterTip(ip_country_code,item_info);

    self.is_apk = os_type == const.os_type.android
    --apk/ pc 包不显示微信支付
    local new_pay_config = {}
    for k,v in pairs(pay_type_config or {}) do
        if not (v == EnumDefine.PcPayWay.WeChat and self.is_apk) then
            table.insert(new_pay_config,v)
        end
    end

    pay_type_config = new_pay_config
    for idx, pay_way in ipairs(pay_type_config) do 
        local cfg_item = pay_params[pay_way]
        local go = uiElemsBinder.payItem
        if idx > 1 then
            go = FunctionUtil.newObject(go, uiElemsBinder.contentRtf)
        else
            go:SetActive(true)
        end

        local ele = CommonHelper.GetUIElemBinder(go)
        local icon_name = string.format("%s_%s", cfg_item.icon, string.lower(country_code))
        local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.PcPay, icon_name)
        if sprite then
            ele.payIcon.sprite = sprite
            UITools.AddSelfClickHandle(self, go, self.OnClickPayItem, pay_way, cfg_item)
        else
            go:SetActive(false)
        end
        if pay_way == EnumDefine.PcPayWay.PAYPAL and showtips then
            ele.payLaterTip:SetActive(true);
        else
            ele.payLaterTip:SetActive(false);
        end
    end

    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    local item_cfg_item = Configuration.item_config[item_info.itemID]
    if item_info.itemID == EnumDefine.VirtualItemID.Ticket or item_info.itemID == EnumDefine.VirtualItemID.OutfitTokens then
        local shopName = string.format("%s %s", item_info.num, item_cfg_item.name)
        self.uiElemsBinder.shopName.text = string.format("%s  <color=#f56d96>%s</color>",i18NStr.PC_PAY_SHOP_NAME,shopName)
        -- local currency = "USD"
        -- local price = self:GetCurPrice()
        -- self.uiElemsBinder.moneyCost.text = string.format("%s  <color=#f56d96>%s %s</color>",i18NStr.PC_PAY_SHOP_COST,currency,price)
    else
        self.uiElemsBinder.shopName.text = string.format("%s  <color=#f56d96>%s</color>",i18NStr.PC_PAY_SHOP_NAME, item_cfg_item.name)
    end
    self:UpdateCurrency()
    self.uiElemsBinder.payTip.text =  string.format("%s %s",i18NStr.PC_QUES_TIP, self.quesmail) 
    self.uiElemsBinder.title.text = i18NStr.PC_PAY_WAY
    -----------------
    self.item_name = item_cfg_item.name
    self.payModel:getExchangeRate()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.payShow,self.OnClickEMail)

    Event.AddSelfListener(self, NetEvt.createPaymentOrder, self.OnCreatePaymentOrder)
    Event.AddSelfListener(self, NetEvt.getExchangeRate, self.OnGetExchangeRate)
    Event.AddSelfListener(self, NetEvt.getProductPriceList, self.OnGetProductPriceList)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
end

function M:OnClickPayItem(go, idx, cfg_item)
    --打开链接
    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    local data = cfg_item
    local channel = data.channel
    local payer = data.payer

    --就离谱，这种参数
    if self.is_apk and data.apk_payer then
        payer = data.apk_payer
    end
    if self.is_apk and data.channel_apk then
        channel = data.channel_apk 
    end
    local email = payModel:GetCurEmail()
    local amount = payModel:GetCurPrice(self.item_info.productSKU)        --支付金额，单位美元
    local site_type = payModel:GetCurSiteType()  --来源，1表示apk，2表示ios,3pc
    local lang = payModel:GetCurLangCode()
    local item_id  = self.item_info.itemID
    local item_name = self.item_name

    if channel == "Mycard" then
        item_name = string.gsub(item_name or "", "[()%)]", "")
    end 
    payModel:createPaymentOrder(channel, payer, lang, email, amount, site_type, item_id, item_name, self.item_info.productSKU, self.item_info.num,self.select_option_id)

    --打点放这里也是没谁了(这几个道具有打点需求)
    if item_id == 31034 or item_id == 31035 or item_id == 31036 or item_id == 31037 then
        CommonHelper.GameFlowLog("back_buy_buyway_click",nil,item_id)
    end
    --打开waiting
    UIHelper.ShowView(UIViewDef.Waiting,true)
    self:TryCloseWaiting()
end

function M:TryCloseWaiting()
    self:StopCountTimer()
    self.count_timer = self.timerTable:Append(function()
        if UIHelper.IsViewShow(UIViewDef.Waiting) then
            UIHelper.HideView(UIViewDef.Waiting)
        end
    end,MaxWaitTime,1)
end

function M:StopCountTimer()

    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickEMail()
    csharp.NativeBridge.CopyTextToClipboard( self.quesmail)
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
end

function M:OnCreatePaymentOrder(data,req_data)
    -- self:Close()
    if UIHelper.IsViewShow(UIViewDef.Waiting) then
        UIHelper.HideView(UIViewDef.Waiting)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
    self:StopCountTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateCurrency()
    local item_info = self.item_info
    if item_info.itemID == EnumDefine.VirtualItemID.Ticket then
        local currency, price = self.payModel:GetCurCurrency(self.item_info.productSKU)
        --local price = self:GetCurPrice()
        local price_str
        if currency == EnumDefine.PayCurrency.USD then
            price_str = string.format("%.2f", price)
        else
            price_str = math.floor(price)
        end
        self.uiElemsBinder.moneyCost.text = string.format("%s  <color=#f56d96>%s %s</color>", i18NStr.PC_PAY_SHOP_COST, currency, price_str)
    else
        local currency, price = self.payModel:GetCurCurrency(self.item_info.productSKU)
        --local price = self:GetCurPrice()
        local price_str
        if currency == EnumDefine.PayCurrency.USD then
            price_str = string.format("%.2f", price)
        else
            price_str = math.floor(price)
        end
        self.uiElemsBinder.moneyCost.text = string.format("%s  <color=#f56d96>%s %s</color>", i18NStr.PC_PAY_SHOP_COST, currency, price_str)
    end
end

function M:OnGetProductPriceList()
    self:UpdateCurrency()
end

function M:OnGetExchangeRate()
    self:UpdateCurrency()
end

function M:OnPcPaySuccess(data)
    if CommonHelper.IsOtherPay() then
        CommonHelper.LogPurchaseEvent();
        -- if self.item_info.productSKU == data.productId then
        --     for __, cfg in ipairs(Configuration.product_config) do
        --         if cfg.voucher_id == self.item_info.productSKU then
        --             -- local giftItems = self.item_info.giftItems
        --             -- if giftItems ~= nil and #giftItems > 0 then
        --             --     CommonHelper.ShowReward(giftItems)
        --             -- else
        --             --     CommonHelper.ShowReward({[1] = {num = cfg.voucher_num, itemID = cfg.item_id}})
        --             -- end
        --             local item_cfg = Configuration.item_config[cfg.item_id]
        --             if item_cfg.award ~= nil and #item_cfg.award > 0 then
        --                 --显示礼包里面的内容
        --                 CommonHelper.ShowReward(item_cfg.award)
        --             else
        --                 CommonHelper.ShowReward({[1] = {num = cfg.voucher_num, itemID = cfg.item_id}}) 
        --             end
        --             break
        --         end
        --     end
        -- end
        self:Close()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
