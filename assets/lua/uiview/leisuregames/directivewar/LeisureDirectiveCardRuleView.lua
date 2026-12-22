--[[
    %@des
]]
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

function M:ctor()
end

local CardRuleType = {}
CardRuleType.Type1 = 1
CardRuleType.Type2 = 2
CardRuleType.Type3 = 3
CardRuleType.Type4 = 4
CardRuleType.Type5 = 5
CardRuleType.Type6 = 6

local getTabNames = function()
    return {i18NStr.command_card_rule_tab2,i18NStr.command_card_rule_tab3,i18NStr.command_card_rule_tab4,i18NStr.command_card_rule_tab5,i18NStr.Casual_command_card_rule_tab5_subtitle1}
end

local tab_clolors = {
    Color.New(88 / 255, 140 / 255, 191 / 255, 1),
    Color.New(1, 1, 1, 1),
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DirectiveCardRuleViewBinder
---@field tab UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field tabShow UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type DirectiveCardRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.ruleBinders = {}
    for i,go in pairs(uiElemsBinder.panels) do
        local binder = CommonHelper.GetUIElemBinder(go)
        self.ruleBinders[i] = binder
    end
    local cardBiner = self.ruleBinders[CardRuleType.Type4]
    self.cardBiner = cardBiner
    self.listView1 = SimpleListView.new(cardBiner.cardView1, cardBiner.directiveCardGo, self.OnInitDirectiveCardItem, self.OnUpdateDirectiveCardItem, self)
    self.listView2 = SimpleListView.new(cardBiner.cardView2, cardBiner.directiveCardGo, self.OnInitDirectiveCardItem, self.OnUpdateDirectiveCardItem, self)
    self.listView3 = SimpleListView.new(cardBiner.cardView3, cardBiner.directiveCardGo, self.OnInitDirectiveCardItem, self.OnUpdateDirectiveCardItem, self)
    self.listView4 = SimpleListView.new(cardBiner.cardView4, cardBiner.directiveCardGo, self.OnInitDirectiveCardItem, self.OnUpdateDirectiveCardItem, self)

    self.selectIdx = 1
    self.tab_comp = MultiToggleComp.new(self.uiElemsBinder.tabList, self.selectIdx, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(getTabNames())
end

function M:OnShow()
    self.selectIdx = 1
    self.tab_comp:SetSelect(self.selectIdx)
    self:OnTabChange(self.selectIdx)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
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

function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx + 1
    for i = 1,#self.uiElemsBinder.panels do
        if idx + 1 == i then
            self.uiElemsBinder.panels[i]:SetActive(true)
        else
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    if self.selectIdx == CardRuleType.Type4 then
        self.listView1:UpdateListData({1001,1002,1003,1004,1005,1006,1007,1008})
        self.listView2:UpdateListData({2001,2002,2003})
        self.listView3:UpdateListData({3001,3002,3003})
        self.listView4:UpdateListData({4001,4002,4003})
    end
end

function M:OnInitDirectiveCardItem(itemInfo)
    local item_info = itemInfo
    local elemsBinder = itemInfo.elemsBinder
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickCardItem, item_info)
    return item_info
end

function M:OnClickCardItem(go,itemInfo)
    local id = itemInfo.data
    UIHelper.ShowView(UIViewDef.DirectiveCardInfo,{card = id},nil,true)
end

---@param data number 卡片ID
function M:OnUpdateDirectiveCardItem(item_info, data, data_idx)
    ---@type DecoratItemBinder
    local elemsBinder  = item_info.elemsBinder
    local id = data
    local cfg = Configuration.directive_card_config[id]
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadDirectiveIcon(id)
    elemsBinder.cardName.text = i18NStr["command_card_name_"..id]
    elemsBinder.contentDes.text = i18NStr["command_card_des_"..id]
    elemsBinder.tag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DirectiveWar",cfg.tag)
    local tip_count = 0
    if cfg.use_tips[1] then
        elemsBinder.useTip.text = i18NStr[cfg.use_tips[1]]
        tip_count = tip_count + 1
    else
        elemsBinder.useTip.text = ""
    end
    if cfg.use_tips[2] then
        tip_count = tip_count + 1
        elemsBinder.useTip2.text = i18NStr[cfg.use_tips[2]]
    else
        elemsBinder.useTip2.text = ""
    end
    if tip_count <= 0 then
        elemsBinder.contentDesRtf.sizeDelta = cache_vec3:Set(347,186,0)
    elseif tip_count == 1 then
        elemsBinder.contentDesRtf.sizeDelta = cache_vec3:Set(347,151,0)
    elseif tip_count == 2 then
        elemsBinder.contentDesRtf.sizeDelta = cache_vec3:Set(347,128,0)
    end
    elemsBinder.back:SetActive(false)
    elemsBinder.front:SetActive(true)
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
    self.tab_comp:UpdateName(getTabNames())

    self.uiElemsBinder.contentTimeTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.command_card_rule_tab1_subtitle3_des)
end

return M
