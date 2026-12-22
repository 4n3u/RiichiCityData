local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local KJGameConst = require "UIView/KJGame/KJGameConst"
---@class KJGameShopView
local M = class(UIViewBase)

-- 商品背景按服务端麻将品质选择。
local shopBgByQuality = {
    [KJGameConst.PurgatoryTileQuality.PurgatoryQualityGreen] = "center_item_green_panel",
    [KJGameConst.PurgatoryTileQuality.PurgatoryQualityBlue] = "center_item_blue_panel",
    [KJGameConst.PurgatoryTileQuality.PurgatoryQualityOrange] = "center_item_orange_panel",
}

-- 绑定商店预设字段。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化商品及手牌列表。
function M:OnInit()
    ---@type KJGameModel
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local ui = self.uiElemsBinder
    ---@type SimpleListView
    self.goodsList = SimpleListView.new(ui.cardConent, ui.shopItem, self.OnInitGoods, self.OnUpdateGoods, self)
    ---@type SimpleListView
    self.handList = SimpleListView.new(ui.handsRoot, ui.cardItem, nil, self.OnUpdateHand, self)
end

-- 注册商店按钮与数据事件。
function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, ui.shopBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.lockBtn, self.OnClickLock)
    UITools.AddSelfClickHandleSafe(self, ui.changeBtn, self.OnClickRefresh)
    Event.AddSelfListener(self, NetEvt.purgatoryShopBuy, self.RefreshShop)
    Event.AddSelfListener(self, NetEvt.purgatoryShopLock, self.RefreshShop)
    Event.AddSelfListener(self, NetEvt.purgatoryShopRefresh, self.RefreshShop)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_table_end, self.RefreshShop)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_phase_change, self.OnPhaseChange)
    Event.AddSelfListener(self, NetEvt.purgatoryGetGame, self.OnPhaseChange)
end

-- 移除数据监听。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 显示商店时根据当前服务端快照刷新。
function M:OnShow()
    local game = self.model.game
    self.gameId = game.gameId
    self.editRoundIdx = game.roundIdx
    self.editPhase = game.phase
    self.buyConfirmToken = nil
    self:RefreshShop()
end

-- 刷新本地化资源。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

-- 关闭商店。
function M:OnClickClose()
    self:Close()
end

-- 商店数据或阶段变化时更新当前界面。
---@param data MSGPurgatoryPhaseChange|PurgatoryGameInfo
function M:OnPhaseChange(data)
    local game = self.model.game
    if not game or game.gameId ~= self.gameId or game.roundIdx ~= self.editRoundIdx
        or game.phase ~= self.editPhase or not self.model:CanEditGame() then
        self:HideBuyConfirm()
        self:Close()
        return
    end
    self:RefreshShop()
end

-- 商品、锁定状态、概率及手牌均取当前私有数据。
function M:RefreshShop()
    local game = self.model.game
    if not game then
        return
    end
    self:HideBuyConfirm()
    local ui = self.uiElemsBinder
    local shop = game.self.shop
    local deck = TableUtil.CloneTable(game.self.deck)
    GameHelper.SortHands(deck)
    ui.cardsTitleText.text = string.format(i18NStr.Kj_Game_Main_Tiles_Title, #deck, game.self.unlockedSlots)
    ui.iconLock:SetActive(shop.locked)
    ui.iconUnlock:SetActive(not shop.locked)
    ui.refershCoinNum.text = tostring(shop.refreshCost)
    local rates = shop.shopRates
    local texts = {ui.greenText, ui.blueText, ui.orangeText}
    for index, text in ipairs(texts) do
        local rate = type(rates) == "table" and rates[index] or nil
        text.gameObject:SetActive(rate ~= nil)
        if rate ~= nil then
            text.text = tostring(rate) .. "%"
        end
    end
    self.goodsList:UpdateListData(shop.goods)
    local hand = {}
    for index = 1, game.self.unlockedSlots do
        hand[index] = {tile = deck[index]}
    end
    self.handList:UpdateListData(hand)
end

-- 注册商品点击。
function M:OnInitGoods(itemInfo)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.shopItem, self.OnClickGoods, itemInfo)
end

-- 刷新单个商品及售罄状态。
---@param goods PurgatoryShopGoods
function M:OnUpdateGoods(itemInfo, goods)
    local binder = itemInfo.elemsBinder
    binder.shopBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KJGameShop", shopBgByQuality[goods.quality])
    self.model:ShowCardFlag(itemInfo.itemGo, goods.tile, self.uiResLoaderCmptCache)
    binder.soldOut:SetActive(goods.soldOut)
    binder.priceLayout:SetActive(not goods.soldOut)
    binder.soldOutText.text = i18NStr.SOLD_OUT
    binder.priceText.text = tostring(goods.price)
    binder.shopNameText.text = i18NStr[KJGameConst.TileNameKey[goods.tile]]
end

-- 刷新下方展示用牌槽。
function M:OnUpdateHand(itemInfo, data)
    local binder = itemInfo.elemsBinder
    binder.cardFaceItem:SetActive(data.tile ~= nil)
    binder.emptyGo:SetActive(data.tile == nil)
    binder.selectBg:SetActive(false)
    if data.tile then
        self.model:ShowCardFlag(itemInfo.itemGo, data.tile, self.uiResLoaderCmptCache)
    end
end

-- 点击商品时确认购买，已勾选本局不再提示时直接购买。
function M:OnClickGoods(go, itemInfo)
    local game = self.model.game
    if itemInfo.data.soldOut then
        return
    end
    local price = itemInfo.data.price
    if not self.model:CheckBuyChips(price) then
        return
    end
    local gameId = game.gameId
    local index = itemInfo.data_idx - 1
    if self.model.shopSkipConfirmGameId == gameId then
        self.model:purgatoryShopBuy(gameId, index)
        return
    end
    local name = i18NStr[KJGameConst.TileNameKey[itemInfo.data.tile]]
    local confirmToken = {}
    self.buyConfirmToken = confirmToken
    UIHelper.ShowView(UIViewDef.KJGamePop, string.format(i18NStr.Kj_Game_Shop_Hint, price, name), function(skip)
        if self.buyConfirmToken ~= confirmToken then
            return
        end
        self.buyConfirmToken = nil
        -- 弹窗打开期间筹码可能变化，发送前使用最新余额。
        if not self.model:CheckBuyChips(price) then
            return
        end
        if skip then
            self.model.shopSkipConfirmGameId = gameId
        end
        self.model:purgatoryShopBuy(gameId, index)
    end, function()
        if self.buyConfirmToken == confirmToken then
            self.buyConfirmToken = nil
        end
    end, nil, nil, nil, nil, true)
end

-- 请求锁定或解锁，显示以服务端响应为准。
function M:OnClickLock()
    local game = self.model.game
    self.model:purgatoryShopLock(game.gameId, not game.self.shop.locked)
end

-- 请求手动刷新商店。
function M:OnClickRefresh()
    local game = self.model.game
    if not game or not self.model:CheckBuyChips(game.self.shop.refreshCost) then
        return
    end
    self.model:purgatoryShopRefresh(game.gameId)
end

-- 关闭当前商店购买确认，不影响其他用途的玩法弹窗。
function M:HideBuyConfirm()
    if self.buyConfirmToken then
        self.buyConfirmToken = nil
        UIHelper.HideView(UIViewDef.KJGamePop)
    end
end

-- 关闭商店时清理未确认的购买。
function M:OnClose()
    self:HideBuyConfirm()
end

return M
