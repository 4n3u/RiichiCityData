--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/9/25 18:45:13
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
---@class ShopBuyHallBgView:UIViewBase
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
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.buyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.btnLayout)
end

function M:OnShow(shop_data)
    if shop_data == nil then
        self:Close()
        return
    end

    local item_cfg = Configuration.item_config[shop_data.itemID]
    if item_cfg == nil then
        self:Close()
        return
    end
    self.shop_data = shop_data
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.shopName.text = item_cfg.name
    uiElemsBinder.shopDesc.text = item_cfg.des
    self:UpdateBg(shop_data)
    self:RefreshBagInfo()

    local isSpecial = GameHelper.IsLive2dBg(shop_data.itemID)
    self.uiElemsBinder.live2DFlag:SetActive(false)
end

function M:UpdateBg(shop_data)
    self.uiElemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopNewBackGround, "bg_sale_buy_" .. shop_data.itemID)
end

function M:RefreshBagInfo()
    local data = self.shop_data
    if data == nil then
        self.uiElemsBinder.btnLayout:SetActive(false)
        return
    end
    self.uiElemsBinder.btnLayout:SetActive(true)
    local buyBinder = self.buyBinder
    --有礼包信息
    if data.discountBag and data.discountBag[1] and data.discountBag[1].discountGiftBagInfo and data.discountBag[1].discountGiftBagInfo[1] then
        local discountGiftBagInfo = data.discountBag[1].discountGiftBagInfo[1]
        buyBinder.buyGiftPrice1.text = discountGiftBagInfo.realCurrencyNum
        buyBinder.buyGiftPrice2.text = discountGiftBagInfo.fullCurrencyNum
        buyBinder.onlyBuyDes.text = i18NStr.SHOP_BUY_TIPS_ONLYBG
        buyBinder.buyBtn:SetActive(false)
        --确定有礼包存在了
        if data.isExchangeLimit then
            buyBinder.buyGiftPriceDes.text = i18NStr.SHOP_OUTFIT_BTN_PACK2
            buyBinder.discountGo:SetActive(false)
            buyBinder.onlyBuyBtn:SetActive(false)
            if discountGiftBagInfo.realCurrencyNum > 0 then
                buyBinder.buyGiftBtn:SetActive(true)
            else
                buyBinder.buyGiftBtn:SetActive(false)
            end
        else
            local has_discount = #discountGiftBagInfo.hasItemList <= 0 
            buyBinder.buyGiftPriceDes.text = i18NStr.SHOP_BUY_TIPS_PACK
            buyBinder.onlyBuyPrice.text = data.currencyNum
            buyBinder.discountGo:SetActive(has_discount)
            buyBinder.onlyBuyBtn:SetActive(true)
            buyBinder.buyGiftBtn:SetActive(true)
        end

        if discountGiftBagInfo.endTime > 0 then
            local leftTime = discountGiftBagInfo.endTime - CommonHelper.GetCurrSrvTime()
            if leftTime > 0 then
                local d,h,m = get_time_step(leftTime)
                local time_str = ""
                if d > 0 then
                    --显示天数
                    time_str = string.format(i18NStr.SHOP_SKIN_LESS_1,d,h,m)
                else
                    --显示小时
                    time_str = string.format(i18NStr.SHOP_SKIN_LESS_2,h,m)
                end
                buyBinder.offTime.text = time_str
            end
        end
    else
        --没有礼包信息
        buyBinder.buyGiftBtn:SetActive(false)
        buyBinder.onlyBuyBtn:SetActive(false)
        if data.isExchangeLimit then
            buyBinder.buyBtn:SetActive(false)
            buyBinder.ownBtn:SetActive(true)
        else
            buyBinder.buyBtn:SetActive(true)
            buyBinder.ownBtn:SetActive(false)
            buyBinder.price.text = data.currencyNum
        end
    end

    --刷新货币显示
    local spr = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
    buyBinder.icon.sprite = spr
    buyBinder.buyGifticon.sprite = spr
    buyBinder.onlyBuyIcon.sprite = spr
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)

    local buyBinder = self.buyBinder
    UITools.AddSelfClickHandle(self,buyBinder.buyBtn,self.OnClickOk)
    UITools.AddSelfClickHandle(self,buyBinder.buyGiftBtn,self.OnClickBuyGif)
    UITools.AddSelfClickHandle(self,buyBinder.onlyBuyBtn,self.OnClickOk)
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
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local currencyID = self.shop_data.currencyID
    CommonHelper.GameFlowLog("shop2_goods_outfit_item_exchange",self.shop_data.itemID)
    --判断足不足够一番卷
    local currencyNum = self.shop_data.currencyNum
    local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(currencyID)
    if hasNum >= currencyNum  then
        self.shopModel:buyProduct(self.shop_data.productID, 1,nil)
    else
        CommonHelper.JumpBuyItem(currencyID, function()
        if currencyID == EnumDefine.ItemID.FangCoupon or currencyID == EnumDefine.ItemID.OwlCoin or currencyID == EnumDefine.ItemID.OutfitTokens then
            --跳转到商城直接关闭当前界面
            self:Close()
        end
        end)
    end
end

function M:OnClickBuyGif()
    --跳转到礼包 
    local data = self.shop_data
    if data.discountBag and data.discountBag[1] and data.discountBag[1].bagType then
        if data.discountBag[1].bagType == EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate or data.discountBag[1].bagType == EnumDefine.SpecialPackType.SpeedFastIntegrate then
            UIHelper.ShowView(UIViewDef.SpecialPack,true,data.discountBag[1].bagType,data.itemID)
        elseif data.discountBag[1].bagType == EnumDefine.SpecialPackType.NewPoolGift then
            UIHelper.ShowView(UIViewDef.SpecialPack,true,data.discountBag[1].bagType,data.itemID)
        else
            UIHelper.ShowView(UIViewDef.SpecialPack,true,data.discountBag[1].bagType)
        end
        self:Close()
    end
end

function M:OnBuyProduct(data,req_data)
    self:Close()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.EXCHANGE_TITLE

    local buyBinder = self.buyBinder
    buyBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
end

return M
