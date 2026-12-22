--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/14 10:52:15
    Comment: 抽卡兑换界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local ExchangeView = require "UIView/Shop/ExchangeView"
local M = class(ExchangeView)

function M:OnInit(viewGo)
    
    self.super.OnInit(self, viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.roleElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.roleNode)
    self.show_get_role_cor = nil
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)      
    self.is_equip_item = false
end

function M:OnShow(product_info, is_from_shop,tab_type)
    local uiElemsBinder = self.uiElemsBinder
    if is_from_shop then
        self.is_from_shop = true
    else
        self.is_from_draw = true
    end
    if product_info.secondLabel == EnumDefine.storeSecond.role then
        self.product_info = product_info
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        self.shopModel = shopModel
        shopModel:getProductInfo(product_info.productID)
        uiElemsBinder.propNode:SetActive(false)
        uiElemsBinder.roleNode:SetActive(true)
        local roleElemsBinder = self.roleElemsBinder
        roleElemsBinder.priceTxt.text = self.product_info.currencyNum
        roleElemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(product_info.itemID, 0,0, self.uiResLoaderCmptCache)
        roleElemsBinder.nameTxt.text = i18NStr["role_name_" .. product_info.itemID]
        roleElemsBinder.itemDes.text = i18NStr["role_intro_" .. product_info.itemID]
        self.buyNum = 1

    elseif product_info.secondLabel == EnumDefine.storeSecond.title then
        uiElemsBinder.propNode:SetActive(true)
        uiElemsBinder.roleNode:SetActive(false)
        self.super.OnShow(self, product_info,tab_type)
        uiElemsBinder.buyNode:SetActive(false)
        uiElemsBinder.totalNode:SetActive(false)
        uiElemsBinder.hasNode:SetActive(false)
        self.is_equip_item = true
    else
        uiElemsBinder.propNode:SetActive(true)
        uiElemsBinder.roleNode:SetActive(false)
        self.super.OnShow(self, product_info,tab_type)
        local item_cfg = Configuration.item_config[product_info.itemID]
        --装饰品和每日礼包不显示额外信息
        if item_cfg ~= nil and ( CommonHelper.IsEquip(item_cfg.type) or product_info.itemID == EnumDefine.ItemID.DailyGift) then
            uiElemsBinder.buyNode:SetActive(false)
            uiElemsBinder.totalNode:SetActive(false)
            uiElemsBinder.hasNode:SetActive(false)
        end 

        if item_cfg ~= nil and CommonHelper.IsEquip(item_cfg.type) then
            self.is_equip_item = true
        end
    end
end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)

    local roleElemsBinder = self.roleElemsBinder
    UITools.AddSelfButtonClick(self, roleElemsBinder.okbtn, self.OnClickExchange)
end

function M:OnClickExchange()
    self:OnClickOk()
end

function M:OnGetProductInfo(data, req_data)
    if self.product_info.secondLabel == EnumDefine.storeSecond.role  then
        self.own_product_info = data
        local roleElemsBinder = self.roleElemsBinder
        local total_cost_num = self.product_info.currencyNum
        
        -- hasNum
        if roleElemsBinder.hasNum then
            roleElemsBinder.hasNum.text = self.own_product_info.ownNum or 0
        end

        if self.uiElemsBinder.hasNum then
            self.uiElemsBinder.hasNum.text = self.own_product_info.ownNum or 0
        end
        if self.own_product_info.isExchangeLimit and self.buyNum > self.own_product_info.leftExchange then
            roleElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        else
            if self.own_product_info.ownCurrencyNum < total_cost_num then
                roleElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
            else
                roleElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
            end
        end
    else
        self.super.OnGetProductInfo(self, data, req_data)
        local uiElemsBinder = self.uiElemsBinder
        if uiElemsBinder.dailyGiftLeft and (not self.is_equip_item) then 
            if data.isExchangeLimit then
                uiElemsBinder.dailyGiftLeft.gameObject:SetActive(true)
                uiElemsBinder.dailyGiftLeft.text = ""
            else
                uiElemsBinder.dailyGiftLeft.gameObject:SetActive(false)
            end
            if data.refreshType == 2 then
                --每周刷新
                uiElemsBinder.dailyGiftLeft.text = string.format("%s%s",i18NStr.EXCHANGE_LEFT_WEEK_NUM,data.leftExchange)
            elseif data.refreshType == 1 then
                --剩余
                uiElemsBinder.dailyGiftLeft.text =  string.format("%s%s",i18NStr.THE_REMAINDER,data.leftExchange)
            elseif data.refreshType == 0 then
                --每月
                uiElemsBinder.dailyGiftLeft.text = string.format("%s%s",i18NStr.EXCHANGE_LEFT_MONTH_NUM,data.leftExchange) 
            end
        end
    end

    
end

function M:OnBuyProduct(data, req_data)
    --是否购买皮肤
    if self.product_info.secondLabel == EnumDefine.storeSecond.role then
        local args = {{role_id = self.product_info.itemID,skin_id = 0,model = 0,is_wake = false,exist = false}}
        UIHelper.ShowView(UIViewDef.DrawCard,args,function ()
            self:Close()
        end)
        --同步一下角色信息
        self.playerModel:getRoleInfo(self.product_info.itemID)
    else
        if self.product_info.secondLabel ~= EnumDefine.storeSecond.title then
            CommonHelper.ShowReward({[1] = {itemID = self.product_info.itemID, num = req_data.num}})
        end
    end
    self.super.OnBuyProduct(self, data, req_data)
    --刷新下兑换信息
    self.shopModel:getDraw()
end

function M:OnClose()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    self.super.UpdateLanguage(self)
    uiElemsBinder.titleTxt.text = i18NStr.EX_WIN_TITLE
    uiElemsBinder.okTxt.text = i18NStr.EX_BTN_TIT
    uiElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE

    local roleElemsBinder = self.roleElemsBinder
    roleElemsBinder.okTxt.text = i18NStr.EX_BTN_TIT
    roleElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE

    if uiElemsBinder.hasName ~= nil then
        uiElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_NAME
    end

    if roleElemsBinder.hasName ~= nil then
        roleElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_NAME
    end
end

return M
