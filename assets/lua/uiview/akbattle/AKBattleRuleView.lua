local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"

local RuleConfig = {
    {
        title = "ACTIVITY_AK_EW_RULE_TAB_1",
        content = "ACTIVITY_AK_EW_RULE_TEXT_1",
        contentHasTime = true,
    },
    {
        title = "ACTIVITY_AK_EW_RULE_TAB_2",
        content = "ACTIVITY_AK_EW_RULE_TEXT_2",
    },
    {
        title = "ACTIVITY_AK_EW_RULE_TAB_3",
        content = "ACTIVITY_AK_EW_RULE_TEXT_6",
    },
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.ruleListView = SimpleListView.new(uiElemsBinder.ruleContent, uiElemsBinder.ruleItem, self.OnInitRuleItem, self.OnUpdateRuleItem, self)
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

function M:OnShow(data)
    self.ruleListView:UpdateListData(RuleConfig)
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