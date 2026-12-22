local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type YouYouMahjongModel
    self.youYouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    local uiElemsBinder = self.uiElemsBinder
    self.itemListView = SimpleListView.new(uiElemsBinder.itemListView, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnInitItem(itemInfo)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnItemClick, itemInfo)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.previewButton, self.OnPreviewButtonClick, itemInfo)
end

function M:OnItemClick(go, itemInfo)
    local data = itemInfo.data

    if data.leftNum <= 0 then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
    else
        UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
            self.youYouMahjongModel:unoActivityExchange(data.id, num)
        end)
    end
end

function M:OnPreviewButtonClick(go, itemInfo)
    local data = itemInfo.data
    local itemId = data.product.itemId
    if data.product.category == EnumDefine.Category.Title then
        CommonHelper.ShowEquiPreview(30000, nil, nil, itemId)
    else
        CommonHelper.ShowEquiPreview(itemId, data)
    end
end

function M:OnUpdateItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.priceText.text = data.payment.count
    elemsBinder.cntText.text = i18NStr.THE_REMAINDER .. data.leftNum
    local isSoldOut = data.leftNum <= 0
    elemsBinder.done:SetActive(isSoldOut)

    local itemId = data.product.itemId
    local itemConfig = nil
    local isTitle = data.product.category == EnumDefine.Category.Title

    if isTitle then
        itemConfig = Configuration.title_config[itemId]
    else
        itemConfig = Configuration.item_config[itemId]
    end

    if itemConfig then
        local scale = 1
        local sprite = nil
        local iconComp = elemsBinder.icon
        if isTitle then
            sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
            scale = 0.85
        else
            sprite = self.uiResLoaderCmptCache:LoadItem(itemConfig.icon)
            scale = itemConfig.type == EnumDefine.ItemType.AvatarFrame and 0.85 or 1
        end
        iconComp.transform.localScale = Vector3.one * scale * 0.9
        iconComp.sprite = sprite
        iconComp:SetNativeSize()

        elemsBinder.nameText.text = itemConfig.name

        local previewType = CommonHelper.CheckPreviewType(itemConfig.type)
        elemsBinder.previewButton:SetActive(previewType == 2 or isTitle)
    end
end

function M:OnShow(data)
    self.youYouMahjongModel:unoActivityExchangeInfo()
    self:OnCurrencyChange()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.currency, self.OnCurrencyClick)

    Event.AddSelfListener(self, NetEvt.unoActivityExchangeInfo, self.OnUnoActivityExchangeInfo)
    Event.AddSelfListener(self, NetEvt.unoActivityExchange, self.OnUnoActivityExchange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.2

    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10089, pos)
end

function M:OnUnoActivityExchangeInfo(data)

    table.sort(data, function(a, b)
        if not a.leftNum then
            a.leftNum = a.exchangeMaxTime - a.exchangeTime
        end

        if not b.leftNum then
            b.leftNum = b.exchangeMaxTime - b.exchangeTime
        end

        local leftNumA = a.leftNum
        local leftNumB = b.leftNum

        if (leftNumA <= 0 or leftNumB <= 0) and (leftNumA ~= leftNumB) then
            return leftNumA > 0
        else
            return a.id < b.id
        end
    end)

    self.itemListView:UpdateListData(data)
end

function M:OnUnoActivityExchange(data, reqData)
    UIHelper.HideView(UIViewDef.ActivityShopBuy)

    for i, v in ipairs(self.itemListView.list_data) do
        if v.id == reqData.id and v.product.category ~= EnumDefine.Category.Title then
            local item = {
                itemID = v.product.itemId,
                count = reqData.count * v.product.count
            }
            CommonHelper.ShowReward({item})
            break
        end
    end
end

function M:OnCurrencyChange()
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.YouYouCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(cnt)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M