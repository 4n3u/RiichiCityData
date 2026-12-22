--[[
    %@des
]]
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local tab_clolors = {
    --Color.New(88 / 255, 140 / 255, 191 / 255, 1),
    Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}

local tabNames = {i18NStr.DR_ACTIVITY_RULE1,i18NStr.DR_ACTIVITY_RULE2,i18NStr.DR_ACTIVITY_INVESTIGATION,i18NStr.DR_ACTIVITY_DEBATE,i18NStr.DR_ACTIVITY_MUSIC}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageRuleViewBinder
---@field closeBtn ButtonAnimation
---@field tabList UnityEngine.RectTransform
---@field tab UnityEngine.GameObject
---@field tabShow UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type DRLinkageRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local tabCount = #tabNames
    local tabList = {}
    for i=1,tabCount do
        if i == 1 then
            table.insert(tabList,self.uiElemsBinder.tab)
        else
            local tabGo = FunctionUtil.newObject(self.uiElemsBinder.tab, self.uiElemsBinder.tabList)
            table.insert(tabList,tabGo)
        end
    end
    self.tab_comp = MultiToggleComp.new(tabList, self.selectIdx, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(tabNames)

    self.ruleBinders = {}
    for i,go in pairs(self.uiElemsBinder.panels) do
        local binder = CommonHelper.GetUIElemBinder(go)
        self.ruleBinders[i] = binder
    end
end

function M:OnShow(kind)
    self.selectIdx = kind and kind or 1
    self.tab_comp:SetSelect(self.selectIdx)
    self:OnTabChange(self.selectIdx)
end

function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx
    for i = 1,#self.uiElemsBinder.panels do
        if idx == i then
            self.uiElemsBinder.panels[i]:SetActive(true)
        else
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    self:UpdateTitleName()
end

function M:UpdateTitleName(selectIdx)
    selectIdx = selectIdx or self.selectIdx
    if not self.selectIdx then
        return
    end
    self.uiElemsBinder.titleTxt.text = tabNames[selectIdx]
end


--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    for i,binders in pairs(self.ruleBinders) do
        LocalizationUtil.UpdateUILanguage(binders)
    end
    tabNames = {i18NStr.DR_ACTIVITY_RULE1,i18NStr.DR_ACTIVITY_RULE2,i18NStr.DR_ACTIVITY_INVESTIGATION,i18NStr.DR_ACTIVITY_DEBATE,i18NStr.DR_ACTIVITY_MUSIC}
    if self.tab_comp then
        self.tab_comp:UpdateName(tabNames,#tabNames)
        self:UpdateTitleName()
    end
    self.uiElemsBinder.timeText1.text =  DateUtil.TransLocalTimeByStr(i18NStr.DR_ACTIVITY_RULE1_TITLE1_TEXT1)
end

return M
