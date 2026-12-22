--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local colors = {
    Color.New(72 / 255, 23 / 255, 45 / 255, 1),
    Color.New(69 /255, 69 / 255, 69 / 255, 1),
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PassRewardBackSkinViewBinder
---@field ownBtn UnityEngine.GameObject
---@field buySkinGiftBtn UnityEngine.GameObject
---@field buySkinDesignBtn UnityEngine.GameObject
---@field roleInfoBtn UnityEngine.GameObject
---@field previewSkillBtn UnityEngine.GameObject
---@field skinPreBtn UnityEngine.GameObject
---@field skinItem UnityEngine.GameObject
---@field skinMask UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field buySkinGiftPrice UnityEngine.UI.Text
---@field buySkinDesignPrice UnityEngine.UI.Text
---@field limitTimeText UnityEngine.UI.Text
---@field currencyText UnityEngine.UI.Text
---@field content UnityEngine.RectTransform
---@field rolePoster UnityEngine.UI.Image
---@field skinFlagImg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type PassRewardBackSkinViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local passRewardSkinToLevel = {
    [1001404] = 1,
    [1001305] = 2,
    [1000504] = 3,
    [1002904] = 4,
    [1000305] = 5,
}

local passRewardGiftCfg = {
    [1] = {
        skinId = 1001404,
        tableId = 15090,
        cardBackId = 14144,
    },
    [2] = {
        skinId = 1001305,
        tableId = 15108,
        cardBackId = 14176,
    },
    [3] = {
        skinId = 1000504,
        tableId = 15135,
        cardBackId = 14227,
    },
    [4] = {
        skinId = 1002904,
        tableId = 15172,
        cardBackId = 14285,
    },
    [5] = {
        skinId = 1000305,
        tableId = 15195,
        cardBackId = 14327,
    },
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.shopList = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.skinItem, self.OnInitSkinItem, self.OnUpdateSkinItem, self)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type PassRewardModel
    self.PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    self.curRoleId = nil
    self.curSkinId = nil
    self.curPassRewardLevel = nil
    self.select_skin_idx = 1
    self.tableId = nil
    self.cardBackId = nil
    self.battlePassBackProductMap = {}
end

function M:OnShow(skinId)
    --self.timerTable = TimerTable.new()
    if skinId then
        self.select_skin_idx = passRewardSkinToLevel[skinId] or 1
    else
        self.select_skin_idx = 1
    end
    self.PassRewardModel:battlePassPackProductInfo()
    self:RefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)

    UITools.AddSelfClickHandle(self, uiElemsBinder.ownBtn, self.OnClickOwnBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buySkinDesignBtn, self.OnClickBuySkin)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buySkinGiftBtn, self.OnClickBuySkinGiftBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.roleInfoBtn, self.OnClickRoleInfoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.previewSkillBtn, self.OnClickPreviewSkillBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skinPreBtn, self.OnClickSkinPreBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtnBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.help, self.OnClickHelpBtn)

    for k,go in pairs(uiElemsBinder.designItemList or {} ) do
        UITools.RemoveSelfClickHandle(self,go)
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,k)
    end

    Event.AddSelfListener(self, NetEvt.battlePassPackProductInfo, self.OnBattlePassBackProduct)
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickSkinItem(go, item_info)
    local data  = item_info.data
    local backProductData = self.battlePassBackProductMap[data.productID]
    if backProductData then
        local idx = item_info.data_idx
        self.select_skin_idx = idx
        self.shopList:ReloadDatas()
        self.curProductData = item_info.data
        self:RefreshSelectSkin()
    end
end

function M:OnInitSkinItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickSkinItem, item_info)
end

function M:OnUpdateSkinItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local productInfo = data
    local backProductData = self.battlePassBackProductMap[productInfo.productID]
    local skinId = backProductData.skinID
    local skin_cfg_item = Configuration.role_skin_config[skinId]
    local roleId = skin_cfg_item.role_id
    local passRewardLevel = passRewardSkinToLevel[skinId]
    elemsBinder.passFlag.sprite = LocalizationUtil.GetLanSprite("right_you_shoujiicon", "PassRewardBackSkin", self.uiResLoaderCmptCache)
    elemsBinder.passLevel.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PassRewardBackSkin", "right_you_biaoji_" .. passRewardLevel)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PassRewardBackSkin", "right_you_pifu_" .. passRewardLevel)
    elemsBinder.passLevel:SetNativeSize()
    elemsBinder.icon:SetNativeSize()
    local is_select = self.select_skin_idx == data_idx
    elemsBinder.selectMask:SetActive(is_select)
    elemsBinder.ownMask:SetActive(false)
    if productInfo.discountBag and productInfo.discountBag[1] and productInfo.discountBag[1].discountGiftBagInfo and productInfo.discountBag[1].discountGiftBagInfo[1] then
        local discountGiftBagInfo = productInfo.discountBag[1].discountGiftBagInfo[1]
        if productInfo.isExchangeLimit and discountGiftBagInfo.realCurrencyNum <= 0 then
            elemsBinder.ownMask:SetActive(true)
            elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
        end
    end
end


function M:RefreshSelectSkin()
    if self.curProductData == nil then
        return
    end
    local productInfo = self.curProductData
    local uiElemsBinder = self.uiElemsBinder
    local backProductData = self.battlePassBackProductMap[productInfo.productID]
    local skinId = backProductData.skinID
    local skin_cfg_item = Configuration.role_skin_config[skinId]
    local roleId = skin_cfg_item.role_id
    local passRewardLevel = passRewardSkinToLevel[skinId]
    self.curRoleId = roleId
    self.curSkinId = skinId
    self.curPassRewardLevel = passRewardLevel
    self.uiElemsBinder.skinFlagImg.gameObject:SetActive(true)

    local skinFlagImg = "skin_name_s"..passRewardLevel
    self.uiElemsBinder.skinFlagImg.sprite = LocalizationUtil.GetLanSprite(skinFlagImg, "PassRewardBackSkin", self.uiResLoaderCmptCache)
    self.uiElemsBinder.skinFlagImg:SetNativeSize()
    for i,passRewardImg in pairs(self.uiElemsBinder.passRewardImgList) do
        passRewardImg:SetActive(i == passRewardLevel)
    end
    local isCanBuy = backProductData.buyState == 0
    --按钮状态
    uiElemsBinder.ownBtn:SetActive(false)
    uiElemsBinder.buySkinGiftBtn:SetActive(false)
    uiElemsBinder.buySkinDesignBtn:SetActive(false)
    if productInfo.discountBag and productInfo.discountBag[1] and productInfo.discountBag[1].discountGiftBagInfo and productInfo.discountBag[1].discountGiftBagInfo[1] then
        --确定有礼包存在了
        --判断是否有皮肤了，如果有皮肤：显示购买相关产品礼包
        self.uiElemsBinder.limitDesignLayout:SetActive(true)
        self:RefershDesignShow(productInfo.discountBag[1].discountGiftBagInfo[1])
        local discountGiftBagInfo = productInfo.discountBag[1].discountGiftBagInfo[1]
        if productInfo.isExchangeLimit then
            uiElemsBinder.buySkinGiftBtn:SetActive(false)
            if discountGiftBagInfo.realCurrencyNum > 0 then
                uiElemsBinder.buySkinDesignPriceDes.text = i18NStr.MANUSCRIPT_PASTOUTFITS_BTN_5
                uiElemsBinder.buySkinDesignPrice.text = discountGiftBagInfo.realCurrencyNum
                uiElemsBinder.buySkinDesignBtn:SetActive(true)
                uiElemsBinder.buySkinDesignBtnState:SetState(isCanBuy and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray)
                local color = colors[isCanBuy and 1 or 2]
                uiElemsBinder.buySkinDesignPrice.color = color
            else
                uiElemsBinder.ownBtn:SetActive(true)
            end
        else
            --如果没有皮肤：显示完整礼包折扣
            --local has_discount = #discountGiftBagInfo.hasItemList <= 0
            local color = colors[isCanBuy and 1 or 2]
            uiElemsBinder.buySkinGiftPriceDes.text = i18NStr.MANUSCRIPT_PASTOUTFITS_BTN_4
            uiElemsBinder.buySkinGiftPrice.text = discountGiftBagInfo.realCurrencyNum
            uiElemsBinder.buySkinGiftPrice.color = color
            uiElemsBinder.buySkinGiftBtn:SetActive(true)
            uiElemsBinder.buySkinGiftBtnState:SetState(isCanBuy and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray)
        end
    else
        self.uiElemsBinder.limitDesignLayout:SetActive(false)
    end
end

function M:OnClickGoods(go,idx)
    local itemId
    if idx == 1 then
        itemId = self.tableId
    elseif idx == 2 then
        itemId = self.cardBackId
    end
    if itemId == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemId, num = 1}, go.transform.position)
end

function M:RefershDesignShow(product_info)
    local uiElemsBinder = self.uiElemsBinder
    local designItemIds = {}
    for i,cfg in pairs(passRewardGiftCfg) do
        if cfg.skinId == self.curSkinId then
            table.insert(designItemIds,cfg.tableId)
            table.insert(designItemIds,cfg.cardBackId)
            self.tableId = cfg.tableId
            self.cardBackId = cfg.cardBackId
        end
    end

    local get_has_that_item = function(id)
        for _,v in pairs(product_info.hasItemList or {}) do
            if v.itemID == id then
                return true
            end
        end
        return false
    end

    local canBuy = false
    --物品信息
    for k,v in pairs(uiElemsBinder.designItemList or {}) do
        local id = designItemIds[k]
        local ele = CommonHelper.GetUIElemBinder(v)
        local item_cfg = Configuration.item_config[id]
        if item_cfg then
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.icon:SetNativeSize()
            local has = get_has_that_item(id)
            if not has then
                canBuy = true
            end
        end
    end
    uiElemsBinder.skinMask:SetActive(not canBuy)
end

function M:OnClickClose()
    self:Close()
end

function M:OnBuyProduct()
    self.PassRewardModel:battlePassPackProductInfo()
end

function M:OnGetProductList(data)
    if data.firstLabel ~= EnumDefine.storeFirst.passRewardSkin then
        return
    end
    local productList = data.productList
    local productMap = {}
    for i,v in pairs(productList) do
        local battlePassBackProductData = self.battlePassBackProductMap[v.productID]
        productMap[battlePassBackProductData.skinID] = v
    end
    local newProductList = {}
    for i,cfg in pairs(passRewardGiftCfg) do
        if productMap[cfg.skinId] then
            --table.insert(newProductList,productMap[cfg.skinId])
            newProductList[i] = productMap[cfg.skinId]
        end
    end
    self.shopList:UpdateListData(newProductList)
    self.curProductData = newProductList[self.select_skin_idx]
    self:RefreshSelectSkin()
end

function M:OnBattlePassBackProduct(data)
    local battlePassBackProductData = self.PassRewardModel:GetBattlePassBackProductData()
    self.battlePassBackProductMap = {}
    for i,v in pairs(battlePassBackProductData) do
        self.battlePassBackProductMap[v.productID] = v
    end
    self.shopModel:getProductList(EnumDefine.storeFirst.passRewardSkin, 0)


    ---@type BattlePassActivityInfo
    local data = self.PassRewardModel:GetBattlePassActivityInfo()
    if data.packRedPoint then
        ---@type ActivityModel
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
        self.PassRewardModel:battlePassActivityInfo()
    end
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.OutfitTokens)
    self.uiElemsBinder.currencyText.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnClickHelpBtn()
    UIHelper.ShowView(UIViewDef.CommonPopupRegular, i18NStr.MANUSCRIPT_PASTOUTFITS_RULES_TITLE_1, i18NStr.MANUSCRIPT_PASTOUTFITS_RULES_TEXT_1)
end

function M:OnClickAddBtnBtn()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.costumeCouponRecharge)
end

function M:OnClickRoleInfoBtn()
    if self.curRoleId then
        UIHelper.ShowView(UIViewDef.Role,self.curRoleId)
    end
end

function M:OnClickPreviewSkillBtn()
    if self.curRoleId and self.curSkinId then
        CommonHelper.ShowSkillPreview(self.curRoleId,self.curSkinId,0)
    end
end

function M:OnClickSkinPreBtn()
    UIHelper.ShowView(UIViewDef.ShowRole, self.curRoleId, self.curSkinId,0)
end

function M:OnClickOwnBtn()

end

function M:OnClickBuySkin()
    self:OnClickBuy()
end

function M:OnClickBuySkinGiftBtn()
    self:OnClickBuy()
end

function M:OnClickBuy()
    local data = self.curProductData
    local backProductData = self.battlePassBackProductMap[data.productID]
    if backProductData.buyState == 0 then
        if data.discountBag and data.discountBag[1] and data.discountBag[1].discountGiftBagInfo and data.discountBag[1].discountGiftBagInfo[1] then
            local product_info = data.discountBag[1].discountGiftBagInfo[1]
            if #product_info.hasItemList >= 3 then
                return
            end
            UIHelper.ShowView(UIViewDef.SpecialBagBuy,data.discountBag[1],self.curSkinId,nil,nil,nil,true)
        end
    elseif backProductData.buyState == 1 then
        CommonHelper.ShowTips(i18NStr.MANUSCRIPT_PASTOUTFITS_TOAST_1)
    elseif backProductData.buyState == 2 then
        CommonHelper.ShowTips(i18NStr.MANUSCRIPT_PASTOUTFITS_TOAST_2)
    end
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
