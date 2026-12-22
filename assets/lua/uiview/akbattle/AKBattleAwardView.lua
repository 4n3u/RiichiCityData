local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"

local StyleType = {
    Normal = 0,
    Text = 1,
}

local AwardConfig = {
    [1] = {
        style = StyleType.Normal,
        data = {
            title = "ACTIVITY_AK_EW_SHARE_TEXT_5",
            award = {
                {
                    title = "ACTIVITY_AK_EW_SHARE_TEXT_3",
                    awards = {
                        { itemID = 32003, category = EnumDefine.Category.Item, num = 1 },
                        { itemID = 34011, category = EnumDefine.Category.Item, num = 5 },
                    },
                },
                {
                    title = "ACTIVITY_AK_EW_SHARE_TEXT_4",
                    awards = {
                        { itemID = 32003, category = EnumDefine.Category.Item, num = 1 },
                        { itemID = 34011, category = EnumDefine.Category.Item, num = 2 },
                    },
                },
            },
        },
    },

    [2] = {
        style = StyleType.Normal,
        data = {
            title = "ACTIVITY_AK_EW_SHARE_TEXT_2",
            award = {
                {
                    title = "ACTIVITY_AK_EW_RANK_1",
                    awards = {
                        { itemID = 13019, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 13018, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 10007, category = EnumDefine.Category.Item, num = 1 },
                        { itemID = 10002, category = EnumDefine.Category.Item, num = 20000 },
                    },
                },
                {
                    title = "ACTIVITY_AK_EW_RANK_2",
                    awards = {
                        { itemID = 13019, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 13018, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 10007, category = EnumDefine.Category.Item, num = 1 },
                        { itemID = 10002, category = EnumDefine.Category.Item, num = 10000 },
                    },
                },
                {
                    title = "ACTIVITY_AK_EW_RANK_3",
                    awards = {
                        { itemID = 13019, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 13018, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 10002, category = EnumDefine.Category.Item, num = 8000 },
                    },
                },
                {
                    title = "ACTIVITY_AK_EW_RANK_4",
                    awards = {
                        { itemID = 13019, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 13018, category = EnumDefine.Category.Title, num = 1 },
                        { itemID = 10002, category = EnumDefine.Category.Item, num = 5000 },
                    },
                },
                {
                    title = "ACTIVITY_AK_EW_RANK_5",
                    awards = {
                        { itemID = 10002, category = EnumDefine.Category.Item, num = 3000 },
                    },
                },
                {
                    title = "ACTIVITY_AK_EW_RANK_6",
                    awards = {
                        { itemID = 10002, category = EnumDefine.Category.Item, num = 2000 },
                    },
                },
            },
        },
    },

    [3] = {
        style = StyleType.Text,
        data = {
            title = "ACTIVITY_AK_EW_SHARE_TEXT_1",
        },
    },
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    local uiElemsBinder = self.uiElemsBinder
    self.tabListView = SimpleListView.new(uiElemsBinder.tabContent, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.awardListView = SimpleListView.new(uiElemsBinder.awardListView, uiElemsBinder.awardItem, self.OnInitAwardItem, self.OnUpdateAwardItem, self)

    self.selectedTabIndex = nil
end

function M:OnInitTabItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnTabItemClick, index)
end

function M:OnTabItemClick(go, index)
    self:SelectedTab(index)
end

function M:OnUpdateTabItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.selected:SetActive(self.selectedTabIndex == index)
    elemsBinder.tabText.text = i18NStr[data]
end

function M:OnInitAwardItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.rewardListView = SimpleListView.new(elemsBinder.rewardListView, self.uiElemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
end

function M:OnUpdateAwardItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.titleText.text = i18NStr[data.title]
    itemInfo.rewardListView:UpdateListData(data.awards)
end

function M:OnInitRewardItem(itemInfo)
    UITools.AddSelfClickHandle(self, itemInfo.itemGo, self.OnClickReward, itemInfo)
end

function M:OnClickReward(go, itemInfo)
    local data = itemInfo.data
    local pos = go.transform.position
    if data.category == EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, data.itemID, pos)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, data, pos)
    end
end

function M:OnUpdateRewardItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local isTitle = data.category == EnumDefine.Category.Title
    elemsBinder.titleImg.gameObject:SetActive(isTitle)
    elemsBinder.icon.gameObject:SetActive(not isTitle)

    if isTitle then
        local itemConfig = Configuration.title_config[data.itemID]
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, itemConfig.frame)
        CommonHelper.LoadTitle(elemsBinder.titleImg, data.itemID, self.uiResLoaderCmptCache)
        elemsBinder.numTxt.text = ""
    else
        ItemHelper.UpdateItemData(itemInfo.elemsBinder, data, self.uiResLoaderCmptCache)
    end
end

function M:OnShow(data)
    self.tabListView:UpdateListData({"ACTIVITY_AK_EW_SHARE_TAB_1", "FLKZ_SUPPORT_MAIN_BUTTON_2", "ACTIVITY_AK_EW_SHARE_TAB_3"})
    self:SelectedTab(1)
end

function M:SelectedTab(index)
    if self.selectedTabIndex == index then
        return
    end

    self.selectedTabIndex = index
    self.tabListView:ReloadDatas()

    local config = AwardConfig[index]
    local data = config.data

    local uiElemsBinder = self.uiElemsBinder
    local isNormal = config.style == StyleType.Normal
    uiElemsBinder.awardListView.gameObject:SetActive(isNormal)

    uiElemsBinder.titleText.text = i18NStr[data.title]
    if isNormal then
        self.awardListView:UpdateListData(data.award)
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
end

function M:OnClickClose()
    self:Close()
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