local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local PurgatoryTableHelper = require "ProceStates/Game/PurgatoryTableHelper"
local M = class(UIViewBase)

-- 仅校验配置上限时合并赤宝牌，背包和提交的牌组保留原始牌值。
local function exceedsTileLimit(tiles, addedTile)
    local counts = {}
    if addedTile then
        counts[addedTile & 0xFF] = 1
    end
    for _, tile in ipairs(tiles) do
        local base = tile & 0xFF
        counts[base] = (counts[base] or 0) + 1
        if counts[base] > 4 then
            return true
        end
    end
    return false
end

-- 绑定背包预设。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化背包和牌组列表。
function M:OnInit()
    ---@type KJGameModel
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local ui = self.uiElemsBinder
    self.bagList = SimpleListView.new(ui.cardConent, ui.bagItem, self.OnInitBagItem, self.OnUpdateBagItem, self)
    self.handList = SimpleListView.new(ui.handsRoot, ui.cardItem, self.OnInitHandItem, self.OnUpdateHandItem, self)
end

-- 注册编辑按钮和场次状态事件。
function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, ui.bagBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.finishBtn, self.OnClickFinish)
    UITools.AddSelfClickHandleSafe(self, ui.leftBtn, self.OnClickPrevious)
    UITools.AddSelfClickHandleSafe(self, ui.rightBtn, self.OnClickNext)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_phase_change, self.OnPhaseChange)
    Event.AddSelfListener(self, NetEvt.purgatoryGetGame, self.OnPhaseChange)
    Event.AddSelfListener(self, NetEvt.purgatoryEditDeck, self.OnEditDeck)
end

-- 移除事件监听。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 复制服务端牌组和背包，编辑期间不修改正式快照。
function M:OnShow()
    local game = self.model.game
    self.gameId = game.gameId
    self.editRoundIdx = game.roundIdx
    self.editPhase = game.phase
    self.uiElemsBinder.exitBtn:SetActive(false)
    self.dirty = false
    self.page = 1
    self.tiles = {}
    self.counts = {}
    self.tileTypes = {}
    for _, entry in ipairs(game.self.bag) do
        self.counts[entry.tile] = entry.num
        self.tileTypes[#self.tileTypes + 1] = entry.tile
    end
    for _, tile in ipairs(game.self.deck) do
        self.tiles[#self.tiles + 1] = tile
        if self.counts[tile] == nil then
            self.counts[tile] = 0
            self.tileTypes[#self.tileTypes + 1] = tile
        end
    end
    GameHelper.SortHands(self.tileTypes)
    GameHelper.SortHands(self.tiles)
    self:RefreshLists()
end

-- 更新本地语言资源。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

-- 按 24 项分页，牌组列表只展示已解锁格。
function M:RefreshLists()
    self.uiElemsBinder.cardsTitleText.text = string.format(i18NStr.Kj_Game_Main_Tiles_Title, #self.tiles, self.model.game.self.unlockedSlots)
    local pageItems = {}
    local start = (self.page - 1) * 24 + 1
    for index = start, math.min(start + 23, #self.tileTypes) do
        local tile = self.tileTypes[index]
        pageItems[#pageItems + 1] = {tile = tile, num = self.counts[tile]}
    end
    self.bagList:UpdateListData(pageItems)
    local hands = {}
    for index = 1, self.model.game.self.unlockedSlots do
        hands[index] = {tile = self.tiles[index]}
    end
    self.handList:UpdateListData(hands)
    local multiPage = #self.tileTypes > 24
    self.uiElemsBinder.leftBtn:SetActive(multiPage)
    self.uiElemsBinder.rightBtn:SetActive(multiPage)
    local isShowNone = #pageItems <= 0
    self.uiElemsBinder.empytText:SetActive(isShowNone)
end

-- 初始化背包牌点击。
function M:OnInitBagItem(itemInfo)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.cardFaceItem, self.OnClickBagItem, itemInfo)
end

-- 显示背包牌面和剩余数量。
function M:OnUpdateBagItem(itemInfo, data)
    self.model:ShowCardFlag(itemInfo.itemGo, data.tile, self.uiResLoaderCmptCache)
    itemInfo.elemsBinder.cardNumText.text = tostring(data.num)
    itemInfo.elemsBinder.selectBg:SetActive(false)
end

-- 初始化牌组牌点击。
function M:OnInitHandItem(itemInfo)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.cardFaceItem, self.OnClickHandItem, itemInfo)
end

-- 已装配牌与空槽分别显示。
function M:OnUpdateHandItem(itemInfo, data)
    local binder = itemInfo.elemsBinder
    binder.cardFaceItem:SetActive(data.tile ~= nil)
    binder.emptyGo:SetActive(data.tile == nil)
    binder.selectBg:SetActive(false)
    if data.tile then
        self.model:ShowCardFlag(itemInfo.itemGo, data.tile, self.uiResLoaderCmptCache)
    end
end

-- 将背包中的牌加入本地草稿，服务端仍负责最终校验。
function M:OnClickBagItem(go, itemInfo)
    local tile = itemInfo.data.tile
    if self.counts[tile] <= 0 then return end
    if PurgatoryTableHelper.IsWildTile(tile) then
        for _, selectedTile in ipairs(self.tiles) do
            if PurgatoryTableHelper.IsWildTile(selectedTile) then
                CommonHelper.ShowTips(i18NStr.Kj_Game_Edit_Error)
                return
            end
        end
    end
    if exceedsTileLimit(self.tiles, tile) then
        CommonHelper.ShowTips(i18NStr.Kj_Game_Edit_Error_2)
        return
    end
    if #self.tiles >= self.model.game.self.unlockedSlots then
        CommonHelper.ShowTips(i18NStr.Kj_Game_Edit_Finish_Error)
        return
    end
    self.counts[tile] = self.counts[tile] - 1
    self.tiles[#self.tiles + 1] = tile
    GameHelper.SortHands(self.tiles)
    self.dirty = true
    self:RefreshLists()
end

-- 将牌从草稿放回背包。
function M:OnClickHandItem(go, itemInfo)
    local tile = itemInfo.data.tile
    if not tile then return end
    table.remove(self.tiles, itemInfo.data_idx)
    self.counts[tile] = self.counts[tile] + 1
    self.dirty = true
    self:RefreshLists()
end

-- 向前循环翻页。
function M:OnClickPrevious()
    local pages = math.ceil(#self.tileTypes / 24)
    self.page = (self.page - 2) % pages + 1
    self:RefreshLists()
end

-- 向后循环翻页。
function M:OnClickNext()
    local pages = math.ceil(#self.tileTypes / 24)
    self.page = self.page % pages + 1
    self:RefreshLists()
end

-- 有未保存的编辑时先确认是否放弃。
function M:OnClickClose()
    if self.dirty then
        UIHelper.ShowView(UIViewDef.KJGamePop, i18NStr.Kj_Game_Edit_Finish_Hint_1, function() self:Close() end)
    else
        self:Close()
    end
end

-- 完成编辑时直接提交当前牌组，允许已解锁槽位留空。
function M:OnClickFinish()
    if self.model.game and self.model.game.gameId == self.gameId then
        if exceedsTileLimit(self.tiles) then
            CommonHelper.ShowTips(i18NStr.Kj_Game_Edit_Error_2)
            return
        end
        self.model:purgatoryEditDeck(self.gameId, self.tiles)
    end
end

-- 新轮/真正入桌时丢弃草稿；同阶段等待快照不改变本地编辑。
---@param data MSGPurgatoryPhaseChange|PurgatoryGameInfo
function M:OnPhaseChange(data)
    local game = self.model.game
    if not game or game.gameId ~= self.gameId or game.roundIdx ~= self.editRoundIdx
        or game.phase ~= self.editPhase or not self.model:CanEditGame() then
        UIHelper.HideView(UIViewDef.KJGamePop)
        self:Close()
    end
end

-- 当前场次的牌组提交成功后关闭。
---@param data PurgatorySelfInfo
---@param request purgatoryEditDeckReq
function M:OnEditDeck(data, request)
    if request and request.gameId == self.gameId then
        self:Close()
    end
end

return M
