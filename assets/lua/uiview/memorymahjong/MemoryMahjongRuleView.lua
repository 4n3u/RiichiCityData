--[[
    %@des
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

---@class MemoryMahjongRuleView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码,请不要手动更改----------------------------------
---@class MemoryMahjongRuleViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field contentView1 UnityEngine.GameObject
---@field contentView2 UnityEngine.GameObject
---@field tab UnityEngine.GameObject
---@field tabList UnityEngine.RectTransform
---@field animator UnityEngine.Animator
---@field content UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type MemoryMahjongRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.selectIndex = 1
    self.tabs = {}
    local tabList = self.uiElemsBinder.tabList
    for i = 1, tabList.childCount do
        local tabGo = tabList:GetChild(i - 1).gameObject
        self.tabs[i] = CommonHelper.GetUIElemBinder(tabGo)
    end
end

function M:OnShow()
    self:SelectTab(1)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)
    for idx, ele in ipairs(self.tabs or {}) do
        UITools.AddSelfClickHandleSafe(self, ele.go, self.OnClickTab, idx)
    end
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickTab(go, idx)
    self:SelectTab(idx)
end

function M:SelectTab(index)
    self.selectIndex = indexp
    self.uiElemsBinder.contentView1:SetActive(index == 1)
    self.uiElemsBinder.contentView2:SetActive(index == 2)
    for idx, ele in ipairs(self.tabs or {}) do
        ele.select:SetActive(idx == index)
    end
    self.uiElemsBinder.contentTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kakegurui_event_rule_text_14)
    self.uiElemsBinder.contentTxt2.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kakegurui_event_rule_text_02)
end

return M
