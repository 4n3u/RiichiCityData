local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local LIST_VIEW_COL_CNT = 3
local ROLE_ID = 20008
local SOUND_ID = 8004

local NameTextColors = {
    Default = Color.New(217/255, 199/255, 173/255, 1),
    SoldOut = Color.New(87/255, 80/255, 69/255, 1),
}

local NameTextOutlineColors = {
    Default = Color.New(51/255, 44/255, 41/255, 1),
    SoldOut = Color.New(20/255, 18/255, 16/255, 1),
}

local BuyLogConfig = {
    [10912] = 1,
    [13052] = 2,
    [10007] = 3,
}

local ItemSortConfig = {
    [10912] = 1,
    [13052] = 2,
    [10007] = 3,
    [34005] = 9999,
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.itemListView = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)

    self.bubbleTimer = nil
    self.roleGo = nil
    self.data = nil
end

function M:OnInitItem(itemInfo, params, index)
    local elemsBinder = itemInfo.elemsBinder
    local isShowBoard = (index - 1) % LIST_VIEW_COL_CNT == 0
    elemsBinder.board:SetActive(isShowBoard)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnBuyButtonClick, itemInfo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.previewButton, self.OnPreviewButtonClick, itemInfo)
end

function M:OnUpdateItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.priceText.text = data.payment.count
    elemsBinder.residueText.text = i18NStr.THE_REMAINDER .. data.leftNum
    local isSoldOut = data.leftNum <= 0
    elemsBinder.done:SetActive(isSoldOut)

    elemsBinder.nameText.color = isSoldOut and NameTextColors.SoldOut or NameTextColors.Default
    FunctionUtil.SetOutLineColor(elemsBinder.nameTextOutline, isSoldOut and NameTextOutlineColors.SoldOut or NameTextOutlineColors.Default)

    local itemId = data.product.itemId
    local itemConfig = nil
    local isTitle = data.product.category == EnumDefine.Category.Title

    if isTitle then
        itemConfig = Configuration.title_config[itemId]
    else
        itemConfig = Configuration.item_config[itemId]
    end

    elemsBinder.titleIcon.gameObject:SetActive(isTitle)
    elemsBinder.itemIcon.gameObject:SetActive(not isTitle)

    if itemConfig then
        local iconImgCmp = isTitle and elemsBinder.titleIcon or elemsBinder.itemIcon
        if isTitle then
            iconImgCmp.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
        else
            iconImgCmp.sprite = self.uiResLoaderCmptCache:LoadItem(itemConfig.icon)
        end
        iconImgCmp:SetNativeSize()

        elemsBinder.nameText.text = itemConfig.name

        local previewType = CommonHelper.CheckPreviewType(itemConfig.type)
        elemsBinder.previewButton:SetActive(previewType == 2 or isTitle)
    end

    local paymentItemConfig = Configuration.item_config[data.payment.itemId]
    elemsBinder.paymentIcon.sprite = self.uiResLoaderCmptCache:LoadItem(paymentItemConfig.icon)
    elemsBinder.paymentIcon:SetNativeSize()
end

function M:OnBuyButtonClick(go, itemInfo)
    local data = itemInfo.data

    if data.leftNum <= 0 then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
    else
        UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
            self.ak2pModel:akShopBuy(data.id, num)

            local logArg = BuyLogConfig[data.product.itemId]
            if logArg then
                CommonHelper.GameFlowLog("activity_ak_store_main_click", logArg)
            end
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

function M:OnShow(data)
    self.ak2pModel:akShopInfo()
    self:OnCurrencyChange()
    self:LoadRole()
    self:PlayBubble()
end

function M:LoadRole()
    self:UnloadRole()

    local resName = CommonHelper.GetSpineResName(ROLE_ID,0, 0)
    local rolePrefab = self.uiResLoaderCmptCache:LoadPrefab(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(rolePrefab, self.uiElemsBinder.roleRoot)
end

function M:UnloadRole()
    if not self.roleGo then
        return
    end

    FunctionUtil.destroy(self.roleGo)
    self.roleGo = nil
end

function M:PlayBubble()
    local uiElemsBinder = self.uiElemsBinder

    self:StopBubble()

    uiElemsBinder.bubble:SetActive(true)
    local key = CommonHelper.GetSoundContentName(ROLE_ID, 0, 0, SOUND_ID)
    uiElemsBinder.bubbleText.text = i18NStr[key]

    local len = SoundManager.PlayWithRole(ROLE_ID, 0, 0, SOUND_ID, SoundType.Voice)
    self.bubbleTimer = Timer.New(function()
        uiElemsBinder.bubble:SetActive(false)
    end, len, 1)
    self.bubbleTimer:Start()
end

function M:StopBubble()
    SoundManager.StopAudioByType(SoundType.Voice)
    self.uiElemsBinder.bubble:SetActive(false)
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.homeButton, self.OnHomeButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.stakesButton, self.OnStakesButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.roleRoot.gameObject, self.OnRoleClick)

    Event.AddSelfListener(self, NetEvt.akShopInfo, self.OnAkShopInfo)
    Event.AddSelfListener(self, NetEvt.akShopBuy, self.OnAKShopBuy)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
end

function M:OnClickClose()
    self.ak2pModel:akInfo()
    self:Close()
end

function M:OnHomeButtonClick()
    self.ak2pModel:CloseAllPanel()
end

function M:OnStakesButtonClick(go)
    self.ak2pModel:OpenCurrencyTips(go, EnumDefine.ItemID.AKStakes)
end

function M:OnRoleClick()
    self:PlayBubble()
end

function M:OnAkShopInfo(data)
    self.data = data

    table.sort(data.products, function(a, b)
        local itemIdA = a.product.itemId
        local itemIdB = b.product.itemId
        local leftNumA = a.leftNum
        local leftNumB = b.leftNum
        local sortA = ItemSortConfig[itemIdA] or 999
        local sortB = ItemSortConfig[itemIdB] or 999
        local paymentCntA = a.payment.count
        local paymentCntB = b.payment.count

        if (leftNumA <= 0 or leftNumB <= 0) and (leftNumA ~= leftNumB) then
            return leftNumA > 0
        elseif sortA ~= sortB then
            return sortA < sortB
        elseif paymentCntA ~= paymentCntB then
            return paymentCntA > paymentCntB
        else
            return a.id < b.id
        end
    end)

    self.itemListView:UpdateListData(data.products)
end

function M:OnAKShopBuy(data, reqData)
    UIHelper.HideView(UIViewDef.ActivityShopBuy)

    for i, v in ipairs(self.data.products) do
        if v.id == reqData.id and v.product.category ~= EnumDefine.Category.Title then
            local item = {
                itemID = v.product.itemId,
                num = reqData.num
            }
            CommonHelper.ShowReward({item})
            break
        end
    end

    self.ak2pModel:akShopInfo()
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder

    local stakesCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKStakes)
    uiElemsBinder.stakesText.text = FormatUtil.FormatAmout7(stakesCnt)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:UnloadRole()
    self:StopBubble()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M