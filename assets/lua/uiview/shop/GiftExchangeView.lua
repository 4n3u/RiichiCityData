--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/8/16 12:09:38
    Comment: 禮包購買
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local txt_color_normal = Color.New(62 / 255, 29 / 255, 5 / 255, 1)
local txt_color_gray = Color.New(65 / 255, 65 / 255, 65 / 255, 1)


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
    self.optional_gift_select = {}
end

function M:OnShow(product_info, tab_type, sub_tab_type)
    --self.timerTable = TimerTable.new()
    self.product_info = product_info
    self.tab_type = tab_type
    self.sub_tab_type = sub_tab_type
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.shopModel = shopModel
    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.payModel = payModel
    shopModel:getProductInfo(product_info.productID)
    self.buyNum = 1
    local item_cfg = Configuration.item_config[product_info.itemID] 
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.nameTxt.text = item_cfg.name

    if product_info.productPrice ~= nil and product_info.productPrice ~= 0 then
        --RMB购买价格
        local product = self.payModel:GetProductWithID(product_info.productSKU)
        if product ~= nil and CommonHelper.IsOtherPay() == false then
            uiElemsBinder.currencyTxt.text = product.metadata.isoCurrencyCode
            --uiElemsBinder.okTxt.text = product.metadata.localizedPriceString
            uiElemsBinder.okTxt.text =  LuaUtil.NumToStr(product.metadata.localizedPrice)
        else
            -- log("product is nil %s", data.productSKU)
            --local price = self:GetConfigPrice(data.productID)
            local currency, price = self.payModel:GetCurCurrency(product_info.productSKU)
            uiElemsBinder.currencyTxt.text = currency
            if currency == EnumDefine.PayCurrency.USD then
                uiElemsBinder.okTxt.text = string.format("%.2f", price)
            else
                uiElemsBinder.okTxt.text = math.floor(price)
            end
        end
    else
        uiElemsBinder.okTxt.text = product_info.currencyNum
        uiElemsBinder.currencyTxt.text = ""
    end

    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon .. "_bold")
    uiElemsBinder.icon:SetNativeSize();
    --3选一礼包
    if self.product_info and self.product_info.itemID == EnumDefine.ItemID.AnniversaryOptionalGift then
        uiElemsBinder.selectTip.text = string.format("(%s)",i18NStr.CUS_GIT_3_1)
    else
        uiElemsBinder.selectTip.text = ""
    end
    if self.product_info and self.product_info.itemID == 31062 then
        uiElemsBinder.bigGiftTipsBtn:SetActive(true)
    else
        uiElemsBinder.bigGiftTipsBtn:SetActive(false)
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bigGiftTipsBtn,self.OnClickBigGiftTipsBtn)

    Event.AddSelfListener(self, NetEvt.getProductInfo, self.OnGetProductInfo)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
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
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickBigGiftTipsBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_31062, pos)
end

function M:OnClickOk()
    if self.own_product_info == nil then
        return
    end
    local select_option_id = self:GetCurOptionSelectItemId()
    if self.product_info  and self.product_info.itemID == EnumDefine.ItemID.AnniversaryOptionalGift then
        if select_option_id == nil then
            CommonHelper.ShowTips(i18NStr.PLEASE_SELECT_ONE)
            return 
        end
    end

    if self.tab_type == EnumDefine.storeFirst.giftBag then
        CommonHelper.GameFlowLog("shop2_goods_pack_item_exchange",self.product_info.itemID);
    end
    if self.own_product_info.isExchangeLimit and self.own_product_info.leftExchange <= 0 then
        CommonHelper.ShowTips(i18NStr.EXCHANGE_LEFT_NUM_LIMIT)
        return
    end
    local total_cost_num = self.buyNum * self.product_info.currencyNum
    if self.own_product_info.ownCurrencyNum < total_cost_num then
        --CommonHelper.ShowTips(i18NStr.EXCHANGE_LEFT_NUM_LIMIT)
        local ownCurrencyID = self.own_product_info.ownCurrencyID
        CommonHelper.JumpBuyItem(ownCurrencyID, function()
            if ownCurrencyID == EnumDefine.ItemID.FangCoupon or ownCurrencyID == EnumDefine.ItemID.OwlCoin then
                --跳转到商城直接关闭当前界面
                self:Close()
            end
        end)
        return
    end
    
    if self.product_info.productPrice ~= nil and self.product_info.productPrice > 0 then
        --rmb购买
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
        if CommonHelper.IsOtherPay() then
            if AppInfo.Channel == ChannelName.steam then
                GameModules.ModelMgr:GetModel(EModelType.Pay):createPaymentOrderByItemData(self.product_info, SteamManager.Instance:GetSteamUserId(), self.product_info.productSKU,select_option_id)
            else
                UIHelper.ShowView(UIViewDef.PcPay, self.product_info,select_option_id)
            end
            return
        else
            GameModules.ModelMgr:GetModel(EModelType.Pay):IAPPay(self.product_info.productSKU,select_option_id,self.product_info)
        end
    else
        self.shopModel:buyProduct(self.product_info.productID, self.buyNum)
    end
end

function M:OnClickItem(go, item_info)
    local data = item_info.data
    local category = data.category
    if data.itemID == 34021 or data.itemID == 34022 or data.itemID == 34023 then
        UIHelper.ShowView(UIViewDef.ShopFuDaiDetail, data.itemID)
        return
    end
    if category == nil or category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
    end
end

function M:OnClickItemRoot(go,item_info)
    local elemsBinder = item_info.elemsBinder
    self:OnClickItem(elemsBinder.item.gameObject,item_info)
end

function M:GetCurOptionSelectItemId()
    local aim = nil
    for k,v in pairs(self.optional_gift_select or {}) do
        if v then
            aim = v
            break
        end
    end
    return aim
end

function M:OnClickOptionSelect(go,item_info)

    local data = item_info.data
    if data then

        local bef_select_data = self:GetCurOptionSelectItemId()
        if bef_select_data == data.itemID then
            --反选
            self.optional_gift_select[data.itemID] = nil
        else
            if bef_select_data == nil then
                self.optional_gift_select[data.itemID] = data.itemID
            else
                self.optional_gift_select[bef_select_data] = nil
                self.optional_gift_select[data.itemID] = data.itemID
            end
        end
        self.list_view:ReloadDatas()
    end
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.root, self.OnClickItemRoot, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.item, self.OnClickItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.selectNode, self.OnClickOptionSelect, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    ItemHelper.UpdateItemData(elemsBinder, data, self.uiResLoaderCmptCache)
    elemsBinder.numTxt.text = string.format("x %s", data.num)
    if self.product_info.itemID == EnumDefine.ItemID.AnniversaryOptionalGift then
        elemsBinder.selectNode:SetActive(true)
        local is_select = self.optional_gift_select[data.itemID] 
        elemsBinder.selectGoods:SetActive(is_select ~= nil)
    else
        elemsBinder.selectNode:SetActive(false)
    end
end

function M:OnGetProductInfo(data, req_data)
    self.own_product_info = data
    local uiElemsBinder = self.uiElemsBinder
    if data.isExchangeLimit then
        uiElemsBinder.leftRoot:SetActive(true)
        uiElemsBinder.leftNum.text = data.leftExchange
    else
        uiElemsBinder.leftRoot:SetActive(false)
    end
    if data.refreshType == 1 then
        --不刷新
        uiElemsBinder.leftNumName.text = i18NStr.THE_REMAINDER
    elseif data.refreshType == 2 then
        --每周刷新
        uiElemsBinder.leftNumName.text = i18NStr.EXCHANGE_LEFT_WEEK_NUM
    else
        --每月刷新
        uiElemsBinder.leftNumName.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM
    end
    --uiElemsBinder.okTxt.text =  string.format("%.2f", data.productPrice)
    self.list_view:UpdateListData(data.giftItems)
    if self.own_product_info.isExchangeLimit and self.own_product_info.leftExchange <= 0 then
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        uiElemsBinder.currencyTxt.color = txt_color_gray
    else
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
        uiElemsBinder.currencyTxt.color = txt_color_normal
    end
end

function M:OnPcPaySuccess()
    self.shopModel:getProductInfo(self.product_info.productID)
end

function M:OnPayCallback()
    self.shopModel:getProductInfo(self.product_info.productID)
end

function M:OnDmmPayCallback()
    self.shopModel:getProductInfo(self.product_info.productID)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.GIFT_EXHCANGE_TITLE
    uiElemsBinder.itemDes.text = i18NStr.GIFT_EXCHANGE_SUB_TITLE
end

return M
