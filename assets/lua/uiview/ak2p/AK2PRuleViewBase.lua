local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"

local M = class(UIViewBase)

function M:ctor()
    self.titleLanKey = nil
    self.ruleConfig = nil
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder

    self.tabListView = SimpleListView.new(uiElemsBinder.tabContent, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.ruleListView = SimpleListView.new(uiElemsBinder.ruleContent, uiElemsBinder.ruleItem, self.OnInitRuleItem, self.OnUpdateRuleItem, self)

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
    elemsBinder.tabText.text = i18NStr[data.tabName]
end

--function M:OnInitRuleItem(itemInfo, params, index)
--
--end

function M:OnUpdateRuleItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.ruleTitle.text = i18NStr[data.title]
    local content = i18NStr[data.content]
    if data.contentHasTime then
        content = DateUtil.TransLocalTimeByStr(content)
    end
    elemsBinder.ruleText.text = content
end

function M:OnShow()
    if self.titleLanKey then
        self.uiElemsBinder.titleText.text = i18NStr[self.titleLanKey]
    end
    if self.ruleConfig then
        self.tabListView:UpdateListData(self.ruleConfig)
        self:SelectedTab(1)
    end
end

function M:SelectedTab(index)
    if self.selectedTabIndex == index then
        return
    end

    self.selectedTabIndex = index
    self.tabListView:ReloadDatas()
    self.ruleListView:UpdateListData(self.ruleConfig[self.selectedTabIndex].rules)
    self.uiElemsBinder.ruleListView.verticalNormalizedPosition = 1
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnMaskClick)
end

function M:OnClickClose()
    self:Close()
end

function M:OnMaskClick()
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