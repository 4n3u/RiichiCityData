--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityTransformerShopViewBinder
---@field closeBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field currencyBg UnityEngine.GameObject
---@field shopListItem UnityEngine.GameObject
---@field roleImg UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field content UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type ActivityTransformerShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

---物品名字去掉前缀
local get_goods_short_name= function(origin_name,split_char)
    if origin_name == nil  then
        return
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3,#names do
            res = res..split_char..names[i]
        end
        return  FormatUtil.Trim(res)
    end
    return names[1]
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type ActivityTransformerModel
    self.activityTransformerModel = GameModules.ModelMgr:GetModel(EModelType.ActivityTransformerModel)
    ---@type TransformerExchangeItemInfoData[]
    self.transformerExchangeItemInfoDatas = nil

    self.normalShopItemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.normalShopListItem)
    self.specialShopItemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.specialShopListItem)

    self.specialShopList = SimpleListView.new(self.specialShopItemBinder.shopListContent, self.specialShopItemBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.normalShopList = SimpleListView.new(self.normalShopItemBinder.shopListContent, self.normalShopItemBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.activityTransformerModel:transformerActivityExchangeInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickCurrencyTipBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleImg, self.OnClickRoleImg)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.transformerActivityExchangeInfo, self.RefershView)
    Event.AddSelfListener(self, NetEvt.transformerActivityExchange, self.OnRefershShop)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickCurrencyTipBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.TransCard], pos)
end


function M:OnRefershShop()
    self.activityTransformerModel:transformerActivityExchangeInfo()
end

function M:RefershView()
    ---@type TransformerExchangeItemInfoData[]
    self.transformerExchangeItemInfoDatas = self.activityTransformerModel:GetTransformerExchangeItemInfoDatas()
    self.normalTagItems = {}
    self.specialTagItems = {}
    ---@type TransformerExchangeItemInfoData
    for i,data in pairs(self.transformerExchangeItemInfoDatas) do
        if data.tag == 0 then
            table.insert(self.normalTagItems,data)
        elseif data.tag == 1 then
            table.insert(self.specialTagItems,data)
        end
    end

    --self:RefershShopList()
    self:RefershShopList(true)

    --货币刷新
    self:OnExpNumChange()
end

function M:RefershShopList(isNormal)
    local shopList = isNormal and self.normalShopList or self.specialShopList
    local shopListData = isNormal and self.normalTagItems or self.specialTagItems

    local sortShopList = self:SortShopList(shopListData)
    shopList:UpdateListData(sortShopList)
end

function M:SortShopList(shopList)
    ---@param a TransformerExchangeItemInfoData
    ---@param b TransformerExchangeItemInfoData
    table.sort(shopList,function(a, b)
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

function M:OnExpNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TransCard)
    self.uiElemsBinder.currencyNum.text = FormatUtil.FormatAmout7(expTextNum)
end

function M:OnClickRoleImg()



end


function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    ---@type TransformerExchangeItemInfoData
    local data = item_info.data
    if data.exchangeMaxTime - data.exchangeTime <= 0 then
        return
    end
    if data then
        data.leftNum = data.exchangeMaxTime - data.exchangeTime
        if data.exchangeMaxTime - data.exchangeTime <= 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                local rewards = {}
                ---@type Award
                local reward = {}
                reward.count = num
                reward.itemId = data.product.itemId
                reward.category = data.product.category
                table.insert(rewards,reward)
                self.activityTransformerModel:transformerActivityExchange(data.id,num,rewards)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end

function M:OnClickGoodsItem(go,item_info)
    ---@type TransformerExchangeItemInfoData
    local data = item_info.data
    if data then
        local id = data.product.itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfButtonClick(self,elemsBinder.prizeBtn, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPreview, item_info)
    --UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

---@param data TransformerExchangeItemInfoData
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    --data.payment.itemId = EnumDefine.ItemID.FLHSHelp
    local paymentItem_cfg = Configuration.item_config[data.payment.itemId]
    local goods = elemsBinder.goodsItem
    if goods and item_cfg then
        local ele = CommonHelper.GetUIElemBinder(goods)
        ele.shopIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        ele.shopIcon:SetNativeSize()
        ele.lockRoot.gameObject:SetActive(false)
        ele.numTxt.text = data.product.count
        local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
    end
    local remainValue = data.exchangeMaxTime - data.exchangeTime
    local remainStr = remainValue
    if remainValue <= 0 then
        remainStr = string.format("<color=#D22817>%s</color>",remainValue)
    end
    if data.monthRefresh then
        elemsBinder.remainiShowText.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM..remainStr
    else
        elemsBinder.remainiShowText.text = i18NStr.THE_REMAINDER..remainStr
    end
    elemsBinder.paymentImg.sprite = self.uiResLoaderCmptCache:LoadItem(paymentItem_cfg.icon)
    elemsBinder.paymentImg:SetNativeSize()
    local item_cfg_item = Configuration.item_config[itemId]
    local item_type = item_cfg_item.type
    local short_name = item_cfg_item.name
    local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
    if CommonHelper.IsEquip(item_type) then
        short_name = get_goods_short_name(item_cfg_item.name,split_char)
    end
    elemsBinder.name.text = short_name
    elemsBinder.price.text = data.payment.count
    --是否已经兑换完了
    if remainValue <= 0 then
        --兑换完了
        elemsBinder.currencyIcon:SetActive(false)
        elemsBinder.prizeBtn:SetState(EnumDefine.ButtonState.Gray)
        elemsBinder.price.text = i18NStr.SOLD_OUT
        elemsBinder.lock:SetActive(true)
    else
        elemsBinder.currencyIcon:SetActive(true)
        --是否能兑换
        elemsBinder.prizeBtn:SetState(EnumDefine.ButtonState.Normal)
        elemsBinder.lock:SetActive(false)
    end

    --是否需要预览按钮
    local preview_type = CommonHelper.CheckPreviewType(item_type)
    elemsBinder.previewBtn:SetActive(preview_type == 2)
end

function M:OnClickPreview(go,item_info)
    local data = item_info.data
    local itemId = data.product.itemId
    CommonHelper.ShowEquiPreview(itemId,data)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTipBtn()

end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
