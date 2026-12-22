--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/5 19:30:39
    Comment: 商店兑换界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local ExchangeView = require "UIView/Shop/ExchangeView"
local M = class(ExchangeView)

local is_gift_ex_id = {
    --[10004] = true
}

function M:OnInit(viewGo)
    self.is_from_shop = true
    self.super.OnInit(self)
end

--[[
    shop_tab_type:storeFirst
]]

function M:OnShow(product_info, shop_tab_type)

    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    self.super.OnShow(self, product_info,shop_tab_type)
    self.shop_tab_type = shop_tab_type
    uiElemsBinder.leftRoot:SetActive(false)
    --self:UpdateBuyNum()
    self.shop_tab_type = shop_tab_type
    --兑换标签先是显示每月刷新
    if CommonHelper.IsBelongExchange(shop_tab_type) or shop_tab_type == EnumDefine.storeFirst.giftBag then
        ---處理多語言顯示
        self:RefreshLanInfo()
    end

    if product_info.firstLabel == EnumDefine.storeFirst.giftBag then
        if uiElemsBinder.buyNode then
            uiElemsBinder.buyNode:SetActive(false)
        end
        if uiElemsBinder.totalNode then
            uiElemsBinder.totalNode:SetActive(false)
        end
        if  uiElemsBinder.hasNode then
            uiElemsBinder.hasNode:SetActive(false)
        end
    end

    if CommonHelper.IsBelongExchange(shop_tab_type) then
        uiElemsBinder.okTxt.text = i18NStr.ACTIVITY_GAME_BTN_EXCHANGE
        uiElemsBinder.titleTxt.text = i18NStr.EX_WIN_TITLE
        uiElemsBinder.buyNumName.text = i18NStr.EX_NUM_TIT
    else
        uiElemsBinder.okTxt.text = i18NStr.EXCHANGE_BTN_OK
        uiElemsBinder.titleTxt.text = i18NStr.EXCHANGE_TITLE
    end

    --碎片兑换处理
    if is_gift_ex_id[product_info.currencyID] then
        uiElemsBinder.buyNode:SetActive(false)
        uiElemsBinder.totalNode:SetActive(false)
        if uiElemsBinder.hasNodeRtf then
            local pos = uiElemsBinder.hasNodeRtf.anchoredPosition
            pos.x = 0
            uiElemsBinder.hasNodeRtf.anchoredPosition = pos
        end
    end

    --社团创建卡
    if product_info.itemID == EnumDefine.ItemID.ClubCreate then
        uiElemsBinder.buyNode:SetActive(false)
        uiElemsBinder.totalNode:SetActive(false)
        uiElemsBinder.hasNode:SetActive(false)
    end


end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)
end


function M:OnGetProductInfo(data, req_data)
    local uiElemsBinder = self.uiElemsBinder
    self.super.OnGetProductInfo(self, data, req_data)
    if data.isExchangeLimit then
        uiElemsBinder.leftRoot:SetActive(true)
        uiElemsBinder.leftNum.text = data.leftExchange
    else
        uiElemsBinder.leftRoot:SetActive(false)
    end
    if data.refreshType == 1 or self.shop_tab_type == EnumDefine.storeFirst.owlCoinExchange then
        uiElemsBinder.leftNumName.text = i18NStr.THE_REMAINDER
   elseif data.refreshType == 2 then
        --每周刷新
        uiElemsBinder.leftNumName.text = i18NStr.EXCHANGE_LEFT_WEEK_NUM
    else
        uiElemsBinder.leftNumName.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM
    end
end

function M:UpdateLanguage()
 
    local uiElemsBinder = self.uiElemsBinder
    self.super.UpdateLanguage(self)
    self:RefreshLanInfo()
end


function M:RefreshLanInfo()

    local uiElemsBinder = self.uiElemsBinder
    if self.shop_tab_type ~= nil and (CommonHelper.IsBelongExchange(self.shop_tab_type)  or self.shop_tab_type == EnumDefine.storeFirst.giftBag) then
        --每月刷新
        uiElemsBinder.leftNumName.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            uiElemsBinder.monthDescTxt.text = string.format("%s1>",i18NStr.EXCHANGE_NONTH)
        else
            uiElemsBinder.monthDescTxt.text = string.format("%s 1 %s",i18NStr.EXCHANGE_NONTH,i18NStr.EXCHANGE_REFRESH)
        end
    else
        uiElemsBinder.leftNumName.text = i18NStr.EXCHANGE_LEFT_NUM
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            uiElemsBinder.monthDescTxt.text = string.format("%s1",i18NStr.EXCHANGE_DAY)
        else
            uiElemsBinder.monthDescTxt.text = string.format("%s 1 %s",i18NStr.EXCHANGE_DAY,i18NStr.EXCHANGE_REFRESH)
        end
    end
end

return M
