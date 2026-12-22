local SimpleListView = require "UIView.Common.SimpleListView"
local TransformerCardRenderer = require "UIView/TransformerCard/TransformerCardRenderer"
local UIViewBase = require "Modules/UIView/UIViewBase"

local AllCards = {
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
    0x31, 0x41, 0x51, 0x61,
    0x71, 0x81, 0x91,
}

local CardGroup = {
    {0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,},
    {0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,},
    {0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,},
    {0x31, 0x41, 0x51, 0x61, 0x71, 0x81, 0x91,},
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    self.allMjListView = SimpleListView.new(self.uiElemsBinder.allMjListView, self.uiElemsBinder.perviewMjItem, self.OnInitAllMjItem, self.OnUpdateAllMjItem, self)
    self.allSpecialListView = SimpleListView.new(self.uiElemsBinder.allSpecialListView, self.uiElemsBinder.allSpecialCardGroupItem, self.OnInitSpecialCardGroupItem, self.OnUpdateSpecialCardGroupItem, self)
    self.singleMjListView = SimpleListView.new(self.uiElemsBinder.singleMjListView, self.uiElemsBinder.perviewMjItem, self.OnInitSingleMjItem, self.OnUpdateSingleMjItem, self)
end

function M:OnInitSingleMjItem(itemInfo, params, index)
    itemInfo.elemsBinder.cntBg.gameObject:SetActive(false)
    itemInfo.mjItem = TransformerCardRenderer.new(itemInfo.elemsBinder.mjItem, self.uiResLoaderCmptCache)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, itemInfo.itemGo, self.OnTipsOpen, index)
        UITools.AddSelfOnPointerExitHandle(self, itemInfo.itemGo, self.OnTipsClose)
    else
        UITools.AddSelfClickHandle(self, itemInfo.itemGo, self.OnTipsOpen, index)
    end
end

function M:OnUpdateSingleMjItem(itemInfo, data, index)
    itemInfo.mjItem:UpdateData(data)
end

function M:OnTipsOpen(go, index)
    local cardInfo = self.allCardList[self.selectedIndex][index]

    if (cardInfo.singleEffect > 0 or #cardInfo.multiEffect > 0) then
        local args = {cardInfo = cardInfo}
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Card, args)
    else
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
    end
end

function M:OnTipsClose()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
end

function M:OnInitSpecialCardGroupItem(itemInfo, params, index)
    itemInfo.mjGroupContentListView = SimpleListView.new(itemInfo.elemsBinder.mjGroupContent, self.uiElemsBinder.perviewMjItem, self.OnInitMjGroupContentItem, self.OnUpdateMjGroupContentItem, self, index)
end

function M:OnUpdateSpecialCardGroupItem(itemInfo, data, index)
    itemInfo.elemsBinder.noneTips:SetActive(#data <= 0)
    itemInfo.mjGroupContentListView:UpdateListData(data)
end

function M:OnInitMjGroupContentItem(itemInfo, groupIndex, index)
    itemInfo.mjItem = TransformerCardRenderer.new(itemInfo.elemsBinder.mjItem, self.uiResLoaderCmptCache)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, itemInfo.elemsBinder.mjItem, self.OnGroupItemTipsOpen, index, groupIndex)
        UITools.AddSelfOnPointerExitHandle(self, itemInfo.elemsBinder.mjItem, self.OnTipsClose)
    else
        UITools.AddSelfClickHandle(self, itemInfo.elemsBinder.mjItem, self.OnGroupItemTipsOpen, index, groupIndex)
    end
end

function M:OnUpdateMjGroupContentItem(itemInfo, data, index)
    itemInfo.mjItem:UpdateData(data[1])
    self:UpdateItemCnt(itemInfo.elemsBinder, #data)
end

function M:OnGroupItemTipsOpen(go, index, groupIndex)
    local cardInfo = self.allSpecialCardList[groupIndex][index][1]

    if cardInfo.singleEffect > 0 or #cardInfo.multiEffect > 0 then
        local args = {cardInfo = cardInfo}
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Card, args)
    else
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
    end
end

function M:OnInitAllMjItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnAllMjItemClick, index)
    itemInfo.mjItemElemsBinder = CommonHelper.GetUIElemBinder(itemInfo.elemsBinder.mjItem)
end

function M:OnUpdateAllMjItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local mjItemElemsBinder = itemInfo.mjItemElemsBinder

    local flag = AllCards[index]
    if GameHelper.IsBaiBan(flag) then
        mjItemElemsBinder.cardFlag.gameObject:SetActive(false)
    else
        mjItemElemsBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_26001"
        mjItemElemsBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag))
    end

    mjItemElemsBinder.selectBg:SetActive(self.selectedIndex == index)

    self:UpdateItemCnt(elemsBinder, #data)
end

function M:OnAllMjItemClick(go, index)
    if self.selectedIndex ~= index then
        self:ShowSingleSpecial(index)
    else
        self:HideSingleSpecial()
    end
end

function M:ShowSingleSpecial(index)
    self.selectedIndex = index

    self.uiElemsBinder.allSpecialCardRoot:SetActive(false)
    self.uiElemsBinder.singleSpecialCardRoot:SetActive(true)
    self.uiElemsBinder.singleNoneTips:SetActive(#self.allCardList[index] <= 0)

    local cardName = i18NStr["CARD_NAME_" .. AllCards[index]]
    self.uiElemsBinder.singleTitleText.text = string.format(self.transformerCardModel:GetLanguage("t_gameplay_tiles_owned"), cardName)

    self.singleMjListView:UpdateListData(self.allCardList[index])
    self.allMjListView:ReloadDatas()
end

function M:HideSingleSpecial()
    self.selectedIndex = false

    self.uiElemsBinder.allSpecialCardRoot:SetActive(true)
    self.uiElemsBinder.singleSpecialCardRoot:SetActive(false)

    self.allMjListView:ReloadDatas()
end

function M:UpdateItemCnt(elemsBinder, cnt)
    elemsBinder.cntText.text = cnt

    local cntBgName = nil
    if cnt <= 0 then
        cntBgName = "CntBg_1"
    elseif cnt <= 4 then
        cntBgName = "CntBg_2"
    else
        cntBgName = "CntBg_3"
    end

    elemsBinder.cntBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", cntBgName)
end

function M:OnShow()
    if self.transformerCardModel:IsOnRoom() then
        self.transformerCardModel:transformerRoomBattleCards()
    else
        self.transformerCardModel:transformerUserBattleCardInfo()
    end
end

function M:UpdateView(cardList)
    local cardTempDict = {}
    local specialCardDict = {}

    ---@param cardInfo TransformerGameBattleCard
    for i, cardInfo in ipairs(cardList) do
        local flag = self.transformerCardModel:ConvertCardFlag(cardInfo.type, cardInfo.cardId, cardInfo.isChi)
        flag = flag & 0x0FF -- 去掉赤宝牌的标记
        if not cardTempDict[flag] then
            cardTempDict[flag] = {}
        end
        local isSpecial = self.transformerCardModel:IsSpecialCard(cardInfo)
        if isSpecial then
            local key = self.transformerCardModel:GetCardHashKey(cardInfo)
            if not specialCardDict[flag] then
                specialCardDict[flag] = {}
            end
            if not specialCardDict[flag][key] then
                specialCardDict[flag][key] = {}
            end
            table.insert(specialCardDict[flag][key], cardInfo)
        end
        table.insert(cardTempDict[flag], cardInfo)
    end

    self.allCardList = {}
    for i, flag in ipairs(AllCards) do
        table.insert(self.allCardList, cardTempDict[flag] or {})
    end

    self.allSpecialCardList = {}
    for _, flags in ipairs(CardGroup) do
        local groupData = {}
        for __, flag in ipairs(flags) do
            if specialCardDict[flag] then
                for k, v in pairs(specialCardDict[flag]) do
                    local cardInfos = {}
                    for ___, cardInfo in ipairs(v) do
                        table.insert(cardInfos, cardInfo)
                    end
                    table.insert(groupData, cardInfos)
                end
            end
        end
        table.insert(self.allSpecialCardList, groupData)
    end

    self.uiElemsBinder.titleText.text = string.format(self.transformerCardModel:GetLanguage("t_gameplay_tiles_all"), #cardList)
    self.allMjListView:UpdateListData(self.allCardList)
    self.allSpecialListView:UpdateListData(self.allSpecialCardList)

    self:HideSingleSpecial()
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerUserBattleCardInfo, self.UpdateView)
    Event.AddSelfListener(self, NetEvt.transformerRoomBattleCards, self.UpdateView)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.showAllButton, self.HideSingleSpecial)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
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
