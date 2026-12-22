local UIViewBase = require "Modules/UIView/UIViewBase"

local NameTextColors = {
    Default = Color.New(217/255, 206/255, 189/255, 1),
    Light = Color.New(15/255, 12/255, 11/255, 1),
}

---@class KJGameRuleView:UIViewBase
local M = class(UIViewBase)

-- 绑定与记忆麻将规则页一致的预设字段。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化预设中已有的页签。
function M:OnInit()
    self.tabs = {}
    local tabList = self.uiElemsBinder.tabList
    for index = 1, tabList.childCount do
        self.tabs[index] = CommonHelper.GetUIElemBinder(tabList:GetChild(index - 1).gameObject)
    end
end

-- 默认显示第一个规则页。
function M:OnShow()
    self:SelectTab(1)
end

-- 注册关闭与页签点击。
function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, ui.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.mask, self.OnClickClose)
    for index, tab in ipairs(self.tabs) do
        UITools.AddSelfClickHandleSafe(self, tab.go, self.OnClickTab, index)
    end
end

-- 移除事件监听。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 使用预设绑定的多语言，规则正文专属文案待补充。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

-- 播放关闭动画。
function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

-- 点击切换规则页。
function M:OnClickTab(go, index)
    self:SelectTab(index)
    self.uiElemsBinder.scrollView1.verticalNormalizedPosition = 1
    self.uiElemsBinder.scrollView2.verticalNormalizedPosition = 1
    self.uiElemsBinder.scrollView3.verticalNormalizedPosition = 1
end

-- 切换规则内容区和对应页签选中状态。
---@param index number
function M:SelectTab(index)
    self.selectIndex = index
    self.uiElemsBinder.contentView1:SetActive(index == 1)
    self.uiElemsBinder.contentView2:SetActive(index == 2)
    self.uiElemsBinder.contentView3:SetActive(index == 3)
    for tabIndex, tab in ipairs(self.tabs) do
        tab.select:SetActive(tabIndex == index)
        tab.name_txt.color = tabIndex == index and NameTextColors.Light or NameTextColors.Default
    end
end

return M
