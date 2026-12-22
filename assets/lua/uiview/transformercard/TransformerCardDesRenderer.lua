---@class TransformerCardDesRenderer_DesRoot
---@field tabListView UnityEngine.RectTransform
---@field contentListView UnityEngine.RectTransform
---@field subTabItem UnityEngine.GameObject
---@field tabItem UnityEngine.GameObject
---@field rightAndWrongModelItem UnityEngine.GameObject
---@field normalModelItem UnityEngine.GameObject
---@field titleItem UnityEngine.GameObject
---@field subContentItem UnityEngine.GameObject
---@field contentItem UnityEngine.GameObject
---@field tabScrollView UnityEngine.UI.ScrollRect
---@field contentScrollView UnityEngine.UI.ScrollRect

---@class TransformerCardDesRenderer_SubTabItem
---@field selected UnityEngine.GameObject
---@field subTitleText UnityEngine.UI.Text

---@class TransformerCardDesRenderer_TabItem
---@field unselected UnityEngine.GameObject
---@field selected UnityEngine.GameObject
---@field unselectedTitleText UnityEngine.UI.Text
---@field selectedTitleText UnityEngine.UI.Text
---@field subTabGroup UnityEngine.GameObject
---@field subTabListView UnityEngine.RectTransform
---@field unselectedArrow UnityEngine.GameObject
---@field selectedArrow UnityEngine.GameObject

---@class TransformerCardDesRenderer_RightAndWrongModelItem
---@field cardFlagList UnityEngine.UI.Image[]
---@field addRoot UnityEngine.GameObject
---@field space UnityEngine.GameObject
---@field iconRoot UnityEngine.GameObject
---@field rightAndWrongIcon UnityEngine.UI.Image
---@field outLine UnityEngine.UI.Image

---@class TransformerCardDesRenderer_NormalModelItem
---@field mjList UnityEngine.GameObject
---@field cardFlagList UnityEngine.UI.Image[]
---@field spaceList UnityEngine.GameObject[]
---@field lineRoot UnityEngine.GameObject

---@class TransformerCardDesRenderer_TitleItem
---@field titleText UnityEngine.UI.Text

---@class TransformerCardDesRenderer_SubContentItem
---@field titleText UnityEngine.UI.Text
---@field contentText UnityEngine.UI.Text
---@field rightAndWrong UnityEngine.GameObject
---@field rightListView UnityEngine.RectTransform
---@field wrongListView UnityEngine.RectTransform
---@field normalListView UnityEngine.RectTransform
---@field tips UnityEngine.GameObject
---@field tipsText UnityEngine.UI.Text

local ContentItemType = {
    Title = 1,
    Text = 2,
    Normal = 3,
    RightAndWrong = 4,
}

local SimpleListView = require "UIView.Common.SimpleListView"
---@class TransformerCardDesRenderer
local M = class()

function M:ctor(go, uiResLoaderCmptCache)
    self.itemGo = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type TransformerCardDesRenderer_DesRoot
    self.uiElemsBinder = CommonHelper.GetUIElemBinder(go)

    self:OnInit()
end

function M:OnInit()
    local uiElemsBinder = self.uiElemsBinder

    self.tabListView = SimpleListView.new(uiElemsBinder.tabListView, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.contentListView = SimpleListView.new(uiElemsBinder.contentListView, uiElemsBinder.contentItem, self.OnInitContentItem, self.OnUpdateContentItem, self)

    self:InitConfig()
    self.tabListView:UpdateListData(self.desConfig)
    self:ChangeTab(1, 1)
end

function M:InitConfig()
    self.desConfig = {}
    local desConfigTemp = {}
    for k, v in pairs(Configuration.transformer_card_rule_config) do
        local tabConfigs = desConfigTemp[v.tabTitle]
        if not tabConfigs then
            tabConfigs = {}
            desConfigTemp[v.tabTitle] = tabConfigs
        end
        local subTitle = v.subTitle
        if subTitle == nil or subTitle == "" then
            subTitle = "NULL"
        end
        local tabSubConfigs = tabConfigs[subTitle]
        if not tabSubConfigs then
            tabSubConfigs = {}
            tabConfigs[subTitle] = tabSubConfigs
        end
        table.insert(tabSubConfigs, v)
    end

    for tabTitle, tabConfigs in pairs(desConfigTemp) do
        local config = {
            tabTitle = tabTitle,
        }
        for subTitle, subConfigs in pairs(tabConfigs) do
            if subTitle == "NULL" then
                local contents = config.contents
                if not contents then
                    contents = {}
                    config.contents = contents
                end
                for i, v in ipairs(subConfigs) do
                    table.insert(contents, v)
                end
            else
                local subTabs = config.subTabs
                if not subTabs then
                    subTabs = {}
                    config.subTabs = subTabs
                end
                local contents = {}
                local subTab = {
                    tabTitle = subTitle,
                    contents = contents,
                }
                table.insert(subTabs, subTab)
                for i, v in ipairs(subConfigs) do
                    table.insert(contents, v)
                end
            end
        end
        if config.subTabs then
            table.sort(config.subTabs, function(a, b)
                return a.contents[1].id < b.contents[1].id
            end)
        end
        table.insert(self.desConfig, config)
    end

    table.sort(self.desConfig, function(a, b)
        return self:GetId(a) < self:GetId(b)
    end)

    for _, conf in ipairs(self.desConfig) do
        if conf.subTabs then
            for __, subTabConf in ipairs(conf.subTabs) do
                for i, v in ipairs(subTabConf.contents) do
                    subTabConf.contents[i] = self:ConfigToData(v)
                end
            end
        else
            for i, v in ipairs(conf.contents) do
                conf.contents[i] = self:ConfigToData(v)
            end
        end
    end
end

function M:GetId(data)
    if data.contents then
        return data.contents[1].id
    else
        return data.subTabs[1].contents[1].id
    end
end

function M:ConfigToData(config)
    local data = {}
    local type
    if config.models and config.models ~= "" then
        data.isShowSpace = config.isShowSpace == 1
        type = ContentItemType.Normal
    elseif (config.rightModels and config.rightModels ~= "") or (config.wrongModels and config.wrongModels ~= "") then
        data.isShowAdd = config.isShowAdd == 1
        type = ContentItemType.RightAndWrong
    elseif config.content and config.content ~= "" then
        type = ContentItemType.Text
    else
        type = ContentItemType.Title
    end

    if config.title and config.title ~= "" then
        data.title = config.title
    end
    if config.tips and config.tips ~= "" then
        data.tips = config.tips
    end
    if config.content and config.content ~= "" then
        data.content = config.content
    end
    if config.models and config.models ~= "" then
        data.models = loadstring(string.format("return {%s}", config.models))()
    end
    if config.rightModels and config.rightModels ~= "" then
        data.rightModels = loadstring(string.format("return {%s}", config.rightModels))()
    end
    if config.wrongModels and config.wrongModels ~= "" then
        data.wrongModels = loadstring(string.format("return {%s}", config.wrongModels))()
    end

    return {
        data = data,
        type = type,
    }
end

function M:OnInitContentItem(itemInfo, params, index)
    itemInfo.transform = itemInfo.itemGo.transform
end

function M:OnUpdateContentItem(itemInfo, data, index)
    if data.type == ContentItemType.Title then
        if itemInfo.titleItem == nil then
            local item = FunctionUtil.newObject(self.uiElemsBinder.titleItem, itemInfo.transform)
            ---@type TransformerCardDesRenderer_TitleItem
            local elemsBinder = CommonHelper.GetUIElemBinder(item)
            itemInfo.titleItem = {
                elemsBinder = elemsBinder,
                itemGo = item,
            }
        end
        self:ContentTitleItemUpdate(itemInfo.titleItem, data)

        if itemInfo.subContentItem then
            itemInfo.subContentItem.itemGo:SetActive(false)
        end
    else
        if itemInfo.subContentItem == nil then
            local item = FunctionUtil.newObject(self.uiElemsBinder.subContentItem, itemInfo.transform)
            ---@type TransformerCardDesRenderer_SubContentItem
            local elemsBinder = CommonHelper.GetUIElemBinder(item)
            local rightListView = SimpleListView.new(elemsBinder.rightListView, self.uiElemsBinder.rightAndWrongModelItem, self.OnInitRightAndWrongModelItem, self.OnUpdateRightAndWrongModelItem, self)
            local wrongListView = SimpleListView.new(elemsBinder.wrongListView, self.uiElemsBinder.rightAndWrongModelItem, self.OnInitRightAndWrongModelItem, self.OnUpdateRightAndWrongModelItem, self)
            local normalListView = SimpleListView.new(elemsBinder.normalListView, self.uiElemsBinder.normalModelItem, self.OnInitNormalModelItem, self.OnUpdateNormalModelItem, self)
            itemInfo.subContentItem = {
                elemsBinder = elemsBinder,
                itemGo = item,
                rightListView = rightListView,
                wrongListView = wrongListView,
                normalListView = normalListView,
            }
        end
        self:ContentItemUpdate(itemInfo.subContentItem, data)

        if itemInfo.titleItem then
            itemInfo.titleItem.itemGo:SetActive(false)
        end
    end
end

function M:ContentTitleItemUpdate(itemInfo, data)
    ---@type TransformerCardDesRenderer_TitleItem
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.itemGo:SetActive(true)
    data = data.data
    elemsBinder.titleText.text = self.transformerCardModel:GetLanguage(data.title)
end

function M:ContentItemUpdate(itemInfo, data)
    ---@type TransformerCardDesRenderer_SubContentItem
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.itemGo:SetActive(true)

    local type = data.type
    data = data.data

    elemsBinder.titleText.text = self.transformerCardModel:GetLanguage(data.title)
    elemsBinder.contentText.text = self.transformerCardModel:GetLanguage(data.content)

    elemsBinder.tips:SetActive(data.tips ~= nil)
    if data.tips then
        elemsBinder.tipsText.text = self.transformerCardModel:GetLanguage(data.tips)
    end

    elemsBinder.normalListView.gameObject:SetActive(type == ContentItemType.Normal)
    elemsBinder.rightAndWrong:SetActive(type == ContentItemType.RightAndWrong)

    if type == ContentItemType.Normal then
        itemInfo.normalListView.params = { isShowSpace = data.isShowSpace, maxCnt = #data.models }
        itemInfo.normalListView:UpdateListData(data.models)
    elseif type == ContentItemType.RightAndWrong then
        itemInfo.rightListView.params = { isRight = true, isShowAdd = data.isShowAdd }
        itemInfo.wrongListView.params = { isRight = false, isShowAdd = data.isShowAdd }
        itemInfo.rightListView:UpdateListData(data.rightModels)
        itemInfo.wrongListView:UpdateListData(data.wrongModels)
    end
end

--function M:OnInitRightAndWrongModelItem(itemInfo, params, index)
--end

function M:OnUpdateRightAndWrongModelItem(itemInfo, data, index, params)
    ---@type TransformerCardDesRenderer_RightAndWrongModelItem
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.addRoot:SetActive(params.isShowAdd)
    elemsBinder.space:SetActive(not params.isShowAdd)

    elemsBinder.outLine.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", params.isRight and "DesOutline_Right" or "DesOutline_Wrong")
    elemsBinder.rightAndWrongIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", params.isRight and "DesIcon_Right" or "DesIcon_Wrong")

    for i, cardFlag in ipairs(elemsBinder.cardFlagList) do
        local flag = data[i]
        local isBaiBan = GameHelper.IsBaiBan(flag)
        cardFlag.gameObject:SetActive(not isBaiBan)
        if not isBaiBan then
            cardFlag.sprite = UIHelper.LoadUiEquipCardFlag(flag, self.uiResLoaderCmptCache)
        end
    end
end

--function M:OnInitNormalModelItem(itemInfo, params, index)
--end

function M:OnUpdateNormalModelItem(itemInfo, data, index, params)
    ---@type TransformerCardDesRenderer_NormalModelItem
    local elemsBinder = itemInfo.elemsBinder

    for i, mjGo in ipairs(elemsBinder.mjList) do
        local flag = data[i]
        local isShow = flag ~= nil
        mjGo:SetActive(isShow)
        if isShow then
            local cardFlag = elemsBinder.cardFlagList[i]
            local isBaiBan = GameHelper.IsBaiBan(flag)
            cardFlag.gameObject:SetActive(not isBaiBan)
            if not isBaiBan then
                cardFlag.sprite = UIHelper.LoadUiEquipCardFlag(flag, self.uiResLoaderCmptCache)
            end
        end
    end

    for i, spaceGo in ipairs(elemsBinder.spaceList) do
        spaceGo:SetActive(params.isShowSpace and data[i+1] ~= nil)
    end

    elemsBinder.lineRoot:SetActive(params.maxCnt ~= index)
end

function M:OnInitTabItem(itemInfo, params, index)
    itemInfo.subTabListView = SimpleListView.new(itemInfo.elemsBinder.subTabListView, self.uiElemsBinder.subTabItem, self.OnInitSubTabItem, self.OnUpdateSubTabItem, self)
end

function M:OnUpdateTabItem(itemInfo, data, index)
    ---@type TransformerCardDesRenderer_TabItem
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.selectedTitleText.text = self.transformerCardModel:GetLanguage(data.tabTitle)
    elemsBinder.unselectedTitleText.text = self.transformerCardModel:GetLanguage(data.tabTitle)

    local isSelected = self.curTabIndex == index
    elemsBinder.selected:SetActive(isSelected)
    elemsBinder.unselected:SetActive(not isSelected)

    local hasSubTab = data.subTabs ~= nil
    elemsBinder.selectedArrow:SetActive(hasSubTab)
    elemsBinder.unselectedArrow:SetActive(hasSubTab)

    if hasSubTab and isSelected then
        elemsBinder.subTabGroup:SetActive(true)
        itemInfo.subTabListView:UpdateListData(data.subTabs)
    else
        elemsBinder.subTabGroup:SetActive(false)
    end

    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnTabItemClick, index)
end

function M:OnTabItemClick(go, index)
    self:ChangeTab(index, 1)
end

--function M:OnInitSubTabItem(itemInfo, params, index)
--end

function M:OnUpdateSubTabItem(itemInfo, data, index)
    ---@type TransformerCardDesRenderer_SubTabItem
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.subTitleText.text = self.transformerCardModel:GetLanguage(data.tabTitle)
    elemsBinder.selected:SetActive(self.curSubTabIndex == index)

    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnSubTabItemClick, index)
end

function M:OnSubTabItemClick(go, index)
    self:ChangeTab(self.curTabIndex, index)
end

function M:ChangeTab(tabIndex, subTabIndex)
    if self.curTabIndex == tabIndex and self.curSubTabIndex == subTabIndex then
        return
    end

    self.curTabIndex = tabIndex
    self.curSubTabIndex = subTabIndex

    self.tabListView:ReloadDatas()

    local conf = self.desConfig[self.curTabIndex]
    local contents = nil

    if conf.subTabs then
        contents = conf.subTabs[self.curSubTabIndex].contents
    else
        contents = conf.contents
    end

    self.contentListView:UpdateListData(contents)

    self.uiElemsBinder.contentScrollView.verticalNormalizedPosition = 1
end

return M