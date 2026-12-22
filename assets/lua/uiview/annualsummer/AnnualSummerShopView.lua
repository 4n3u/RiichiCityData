local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end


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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AnnualSummerShopViewBinder
---@field moneyBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field videoBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field centerRole UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field moneyText UnityEngine.UI.Text
---@field titleImg UnityEngine.UI.Image
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type AnnualSummerShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type AnnualSummerModel
    self.annualSummerModel = GameModules.ModelMgr:GetModel(EModelType.AnnualSummer)
    ---@type ExTeamProductData[]
    self.annualSummerShopDatas = nil

    local uiElemsBinder = self.uiElemsBinder
    self.shopList = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.annualSummerModel:anniversary25ExchangeInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.moneyBtn, self.OnClickMoneyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickHelpBtn)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.anniversary25ExchangeInfo, self.RefershView)
    Event.AddSelfListener(self, NetEvt.anniversary25Exchange, self.OnRefershShop)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefershShop()
    self.annualSummerModel:anniversary25ExchangeInfo()
end

function M:RefershView()
    ---@type ExTeamProductData[]
    self.annualSummerShopDatas = self.annualSummerModel:GetSummerShopDatas()
    local sortShopList = self:SortShopList(self.annualSummerShopDatas or {})
    self.shopList:UpdateListData(sortShopList)
    --货币刷新
    self:OnExpNumChange()
end

function M:SortShopList(shopList)
    ---@param a ExTeamProductData
    ---@param b ExTeamProductData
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
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AnnualSummerCoin)
    self.uiElemsBinder.moneyText.text = FormatUtil.FormatAmout7(expTextNum)
    --local oneFanTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FangCoupon)
    --self.uiElemsBinder.oneFanText.text = FormatUtil.FormatAmout7(oneFanTextNum)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.AnnualSummerRule)
end

function M:OnClickHelpBtn()
    --CommonHelper.GameFlowLog("activity_furinkazan_gifting")
    --UIHelper.ShowView(UIViewDef.AnnualSummerRule)
    --引导界面
    UIHelper.ShowView(UIViewDef.DropMjGameHelp)
end


function M:OnClickMoneyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.AnnualSummerCoin], pos)
end


function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    ---@type ExTeamProductData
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
                reward.count = data.product.count * num
                reward.itemId = data.product.itemId
                reward.category = data.product.category
                table.insert(rewards,reward)
                self.annualSummerModel:anniversary25Exchange(data.id,num,rewards)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end

function M:OnClickGoodsItem(go,item_info)
    ---@type ExTeamProductData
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
    --UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

---@param data ExTeamProductData
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    --data.payment.itemId = EnumDefine.ItemID.FLHSHelp
    local paymentItem_cfg = Configuration.item_config[data.payment.itemId]
    local goods = elemsBinder.goodsItem
    if goods and item_cfg then
        local item_type = item_cfg.type
        local ele = CommonHelper.GetUIElemBinder(goods)
        ele.shopIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        if item_type == EnumDefine.ItemType.AvatarFrame then
            ele.iconTrans.localScale = Vector3.New(0.8, 0.8, 0.8)
        else
            ele.iconTrans.localScale = Vector3.New(1, 1, 1)
        end
        ele.shopIcon:SetNativeSize()
        ele.lockRoot.gameObject:SetActive(false)
        ele.numTxt.text = data.product.count
        --[[local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end]]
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
    if paymentItem_cfg then
        elemsBinder.paymentImg.sprite = self.uiResLoaderCmptCache:LoadItem(paymentItem_cfg.icon)
        elemsBinder.paymentImg:SetNativeSize()
    end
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
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("Close_TaskPanel",0,0)
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
    --[[local data = self.annualSummerModel:GetEXTeamPageData()
    if data and data.storeRed then
        self.annualSummerModel:eXTeamPage()
    end]]
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
