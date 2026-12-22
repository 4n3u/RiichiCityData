local SimpleListView = require "UIView.Common.SimpleListView"
local TransformerCardDesRenderer = require "UIView/TransformerCard/TransformerCardDesRenderer"
local UIViewBase = require "Modules/UIView/UIViewBase"

local PageType = {
    Nano = 1,
    Des = 2,
}

local TitleKey = {
    [1] = "t_nanorules_tab2",
    [2] = "t_nanorules_tab3",
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    for i, v in ipairs(self.uiElemsBinder.selectedButtonList) do
        UITools.AddSelfClickHandleSafe(self, v, self.OnPageButtonClick, i)
    end
    for i, v in ipairs(self.uiElemsBinder.unselectedButtonList) do
        UITools.AddSelfClickHandleSafe(self, v, self.OnPageButtonClick, i)
    end

    self.nanoRootElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.pageList[1])
    self.desRoot = TransformerCardDesRenderer.new(self.uiElemsBinder.pageList[2], self.uiResLoaderCmptCache)

    self.nanoGroupListView = SimpleListView.new(self.nanoRootElemsBinder.nanoGroupListView, self.nanoRootElemsBinder.nanoGroupItem, self.OnInitNanoGroupItem, self.OnUpdateNanoGroupItem, self)

    self.curPageType = nil
end

function M:OnInitNanoGroupItem(itemInfo, params, index)
    itemInfo.nanoListView = SimpleListView.new(itemInfo.elemsBinder.nanoListView, self.nanoRootElemsBinder.nanoItem, self.OnInitNanoItem, self.OnUpdateNanoItem, self)
end

function M:OnUpdateNanoGroupItem(itemInfo, data, index)
    itemInfo.elemsBinder.groupTitleText.text = self.transformerCardModel:GetLanguage(TitleKey[index])
    itemInfo.nanoListView:UpdateListData(data)
end

--function M:OnInitNanoItem(itemInfo, params, index)
--end

function M:OnUpdateNanoItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    local isLast = data.isLast
    data = data.data

    elemsBinder.lvText.text = "Lv." .. data.level
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_winning_hand_" .. data.type)
    elemsBinder.basicScoreText.text = data.basePoint
    elemsBinder.addScoreText.text = data.addPoint
    elemsBinder.totalScoreText.text = data.basePoint + data.addPoint
    elemsBinder.cntText.text = data.times
    elemsBinder.line:SetActive(not isLast)
end

function M:OnPageButtonClick(go, pageType)
    self:ChangePage(pageType)
end

function M:OnShow()
    if self.transformerCardModel:IsOnRoom() then
        self.transformerCardModel:transformerRoomCardTypeInfo()
    else
        self.transformerCardModel:transformerUserCardTypeInfo()
    end
    self:ChangePage(PageType.Nano)
end

function M:RefreshNanoPage(data)
    local nanoGroupList = {}
    for i, v in ipairs(data) do
        local groupType = math.floor(v.type / 100)
        if not nanoGroupList[groupType] then
            nanoGroupList[groupType] = {}
        end
        table.insert(nanoGroupList[groupType], {
            data = v,
            isLast = false,
        })
    end

    for i, v in ipairs(nanoGroupList) do
        table.sort(v, function(a, b)
            return a.data.type < b.data.type
        end)
        v[#v].isLast = true
    end

    self.nanoGroupListView:UpdateListData(nanoGroupList)
end

function M:ChangePage(pageType)
    if self.curPageType == pageType then
        return
    end

    for i, v in ipairs(self.uiElemsBinder.selectedButtonList) do
        v:SetActive(i == pageType)
    end
    for i, v in ipairs(self.uiElemsBinder.unselectedButtonList) do
        v:SetActive(i ~= pageType)
    end
    for i, v in ipairs(self.uiElemsBinder.pageList) do
        v:SetActive(i == pageType)
    end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerUserCardTypeInfo, self.RefreshNanoPage)
    Event.AddSelfListener(self, NetEvt.transformerRoomCardTypeInfo, self.RefreshNanoPage)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeButton, self.OnClickClose)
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
