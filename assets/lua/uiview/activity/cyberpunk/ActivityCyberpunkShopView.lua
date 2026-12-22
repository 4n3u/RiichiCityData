local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ActivityCyberpunkShopView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

local get_goods_short_name = function(origin_name, split_char)
    if origin_name == nil then
        return
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3, #names do
            res = res .. split_char .. names[i]
        end
        return FormatUtil.Trim(res)
    end
    return names[1]
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkShopViewBinder
---@field activityCyberpunkMainBtns UnityEngine.GameObject
---@field activityCyberpunkMainCurrency UnityEngine.GameObject
---@field item1 UnityEngine.GameObject
---@field content UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type ActivityCyberpunkShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type CyberpunkModel
    self.cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)

    local uiElemsBinder = self.uiElemsBinder
    self.shopList = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)

    self.cyberpunkMainCurrencyView = self:CreateChildView(uiElemsBinder.activityCyberpunkMainCurrency.transform.parent, UISubViewDef.ActivityCyberpunkMainCurrency, uiElemsBinder.activityCyberpunkMainCurrency)
    self.cyberpunkMainCurrencyView:SetItemId(self.cyberpunkModel:GetActItemId())
    self.cyberpunkMainCurrencyView:Show()
    self.cyberpunkMainBtnsView = self:CreateChildView(uiElemsBinder.activityCyberpunkMainBtns.transform.parent, UISubViewDef.ActivityCyberpunkMainBtnsView, uiElemsBinder.activityCyberpunkMainBtns)
    self.cyberpunkMainBtnsView:SetCloseFunc(function()
        self:OnClickClose()
    end)
    self.cyberpunkMainBtnsView.uiElemsBinder.watchBtn:SetActive(false)
    self.cyberpunkMainBtnsView:Show()
end

function M:OnShow()
    self:OnRefreshView()
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.cyberExchangeInfo, self.OnCyberExchangeInfo)
    Event.AddSelfListener(self, NetEvt.cyberExchange, self.OnRefreshView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cyberpunkModel:cyberActivityInfo()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--region 注册事件

function M:OnClickClose()
    if self.cyberpunkMainCurrencyView:IsOpenTip() then
        self.cyberpunkMainCurrencyView:CloseTip()
        return
    end
    self:Close()
end

function M:OnClickShopItem(go, item_info)
    --弹出购买弹窗
    ---@type CyberpunkStoreItemInfo
    local data = item_info.data
    if data.exchangeMaxTime - data.exchangeTime <= 0 then
        return
    end
    if data then
        data.leftNum = data.exchangeMaxTime - data.exchangeTime
        if data.exchangeMaxTime - data.exchangeTime <= 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy, data, function(num, item_id)
                local rewards = {}
                ---@type Award
                local reward = {}
                reward.count = data.product.count * num
                reward.itemId = data.product.itemId
                reward.category = data.product.category
                table.insert(rewards, reward)
                self.cyberpunkModel:cyberExchange(data.id, num, rewards)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end

--endregion

--region 网络事件

function M:OnCyberExchangeInfo()
    ---@type CyberpunkStoreItemInfo[]
    self.cyberpunkShopDatas = self.cyberpunkModel:GetCyberpunkShopDatas()
    log(#self.cyberpunkShopDatas)
    local sortShopList = self:SortShopList(self.cyberpunkShopDatas or {})
    self.shopList:UpdateListData(sortShopList)
end

function M:OnRefreshView()
    self.cyberpunkModel:cyberExchangeInfo()
end

--endregion

function M:SortShopList(shopList)
    ---@param a CyberpunkStoreItemInfo
    ---@param b CyberpunkStoreItemInfo
    table.sort(shopList, function(a, b)
        local remainA = a.exchangeMaxTime - a.exchangeTime
        local remainB = b.exchangeMaxTime - b.exchangeTime
        if remainA <= 0 and remainB <= 0 then
            return a.id < b.id
        elseif remainA <= 0 then
            return false
        elseif remainB <= 0 then
            return true
        end
        return a.id < b.id
    end)
    return shopList
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.bgNormal, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.buyBtn, self.OnClickShopItem, item_info)
end

---@param data CyberpunkStoreItemInfo
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    local title_cfg = Configuration.title_config[itemId]
    if item_cfg then
        local item_type = item_cfg.type
        elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        if item_type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.itemIcon.transform.localScale = Vector3.New(0.8, 0.8, 0.8)
        else
            elemsBinder.itemIcon.transform.localScale = Vector3.New(1, 1, 1)
        end
        elemsBinder.itemIcon:SetNativeSize()

        local short_name = item_cfg.name
        local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
        if CommonHelper.IsEquip(item_type) then
            short_name = get_goods_short_name(item_cfg.name, split_char)
        end
        elemsBinder.name.text = short_name
    elseif title_cfg then
        CommonHelper.LoadTitle(elemsBinder.titleIcon, itemId, self.uiResLoaderCmptCache)
        elemsBinder.name.text = i18NStr["title_name_" .. itemId]
    end

    elemsBinder.itemIcon.gameObject:SetActive(item_cfg ~= nil)
    elemsBinder.titleIcon.gameObject:SetActive(item_cfg == nil)

    local remainValue = data.exchangeMaxTime - data.exchangeTime
    if remainValue < 0 then
        remainValue = 0
    end
    elemsBinder.itemRemain.text = string.format(i18NStr.act_xmas2023_tip_007, remainValue)

    elemsBinder.iconNum.text = data.payment.count
    elemsBinder.outState:SetActive(remainValue <= 0)
    elemsBinder.bgNormal:SetActive(remainValue > 0)
    elemsBinder.bgOut:SetActive(remainValue <= 0)

    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

return M
