--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/22 18:45:13
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local M = class(UIViewBase)
local reduceNum = 150
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(shop_data,newPoolBuyState,skinItemData)
    ---@type OpenNewerPoolData
    self.skinItemData = skinItemData
    self.newPoolBuyState = newPoolBuyState
    self.shop_data = shop_data
    if self.shop_data.itemID == nil then
        self.shop_data.itemID = self.shop_data.skinId
    end
    local uiElemsBinder = self.uiElemsBinder
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    uiElemsBinder.originPrice.text = shop_data.currencyNum
    uiElemsBinder.useText.text = string.format(i18NStr.SAVE_MONEY_DESC,reduceNum, shop_data.currencyNum - reduceNum)
    uiElemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_big_" .. shop_data.itemID)
    self.bagpackModel:userItemList()
    local skin_cfg_item = Configuration.role_skin_config[shop_data.itemID]
    uiElemsBinder.shopName.text = i18NStr["skin_name_"..shop_data.itemID]
    uiElemsBinder.shopDesc.text = i18NStr["role_name_"..skin_cfg_item.role_id]
    uiElemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(shop_data.currencyID, self.uiResLoaderCmptCache)

    if shop_data.itemID == 1001202 or shop_data.itemID == 1001203 then
        uiElemsBinder.shopDesc.text =  string.format("<color=#FF464A>%s</color>",i18NStr.SPECIAL_SKIN_BUY_TIP_1001202)
    else
        uiElemsBinder.shopDesc.text = i18NStr["role_name_"..skin_cfg_item.role_id]
    end
    self:RefershBtn()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okbtn,self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.buyOptionalSkin, self.OnBuyOptionProduct)
    Event.AddSelfListener(self, NetEvt.buyDualSkin, self.OnBuyOptionProduct)
    self.useToggle =  UIToggleComp.new(uiElemsBinder.useCardToggle, true, nil, function(is_select,idx)

    end,self)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershBtn()
    self.uiElemsBinder.okTxt.text = i18NStr.EXCHANGE_BTN_OK
    self.uiElemsBinder.newPoolNotGetText.text = ""
    if not self.newPoolBuyState then
        return
    end
    if self.newPoolBuyState == 1 then
        self.uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        if self.skinItemData.skinExist then
            self.uiElemsBinder.okTxt.text = i18NStr.SOLD_OUT
        end
        self.uiElemsBinder.newPoolNotGetText.text = i18NStr.DRAW_RECOMMENDED_SHOP_TIPS_1
    elseif self.newPoolBuyState == 2 then
        self.uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
    elseif self.newPoolBuyState == 3 then
        self.uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        self.uiElemsBinder.okTxt.text = i18NStr.SOLD_OUT
        if not self.skinItemData.roleExist and self.skinItemData.skinExist then
            self.uiElemsBinder.newPoolNotGetText.text = i18NStr.DRAW_RECOMMENDED_SHOP_TIPS_1
        end
    end
end

function M:CheckNewPoolBtnClick()
    if not self.newPoolBuyState then
        return false
    end
    if self.newPoolBuyState == 1 then
        return true
    elseif self.newPoolBuyState == 2 then
        return false
    elseif self.newPoolBuyState == 3 then
        return true
    end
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
    if self:CheckNewPoolBtnClick() then
        return
    end    
    CommonHelper.BuySkinCheck(self.shop_data.itemID, self.BuySkin, self)
end

function M:BuySkin()
    local is_use = self.useToggle:IsSelect() and self.uiElemsBinder.useCardToggle.activeSelf
    local currencyID = self.shop_data.currencyID
    
    CommonHelper.GameFlowLog("shop2_goods_outfit_item_exchange",self.shop_data.itemID)
    --判断足不足够一番卷
    local currencyNum = self.shop_data.currencyNum
    local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(currencyID)
    local now_reduce = is_use and reduceNum or 0
    local couponId = is_use and 9000 or nil
    if hasNum >= currencyNum - now_reduce  then
        if self.shop_data.isOptionalSkin == true then
            self.shopModel:buyOptionalSkin(self.shop_data.itemID, self.shop_data.productID);
            return;
        end
        if self.shop_data.isDualSkin == true then
            self.shopModel:buyDualSkin(self.shop_data.itemID, self.shop_data.productID);
            return;
        end
        if self.skinItemData then
            self.shopModel:buyPoolProduct(self.skinItemData.productID, EnumDefine.CardPoolType.NewbePool,self.skinItemData.skinId)
            return
        end
        self.shopModel:buyProduct(self.shop_data.productID, 1,couponId)
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.firstBuy_skin)
    else
        --CommonHelper.ShowTips(i18NStr.CURRENCY_NOT_ENOUGH)
        CommonHelper.JumpBuyItem(currencyID, function()
        if currencyID == EnumDefine.ItemID.FangCoupon or currencyID == EnumDefine.ItemID.OwlCoin or currencyID == EnumDefine.ItemID.OutfitTokens then
            --跳转到商城直接关闭当前界面
            self:Close()
        end
        end)
    end
end

function M:OnUserItemList()
    local aimId = 9000
    local has_reduce = self.bagpackModel:GetItemNum(aimId)
    if has_reduce >= 1 and self.shop_data.currencyID == EnumDefine.VirtualItemID.Ticket then
        self.uiElemsBinder.useCardToggle:SetActive(true)
    else
        self.uiElemsBinder.useCardToggle:SetActive(false)
    end
end

function M:OnBuyProduct(data,req_data)
    self:Close()
end

function M:OnBuyOptionProduct(data,req_data)
    local _req_data = {productID = req_data.productID, num = 1,itemId=req_data.itemId}
    Event.Brocast(NetEvt.buyProduct,data,_req_data)
    self:Close()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.EXCHANGE_TITLE
    --uiElemsBinder.okTxt.text = i18NStr.EXCHANGE_BTN_OK
    uiElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE

    
end

return M
