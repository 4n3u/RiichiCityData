--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/2/10 12:26:35
    Comment:     自建赛排序选择
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M               = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.call_back      = nil
    self.sort_type      = nil
    self.last_sort_idx  = 1
    self.war_num        = 1
    self.sort_tabs      = MultiToggleComp.new(uiElemsBinder.sorts, 1, nil, self.OnClickSortItem, self)
end

function M:OnShow(sort_type,war_num,call_back)
    local uiElemsBinder = self.uiElemsBinder
    self.sort_type = sort_type
    self.call_back = call_back
    self.war_num = war_num or 0
    self.last_sort_idx = sort_type or 1
    self.sort_tabs:SetSelect(self.last_sort_idx)
    uiElemsBinder.node:SetActive(self.last_sort_idx == 3)
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reduceBtn, self.OnClickReduce)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAdd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.setTip, self.OnClickSetTip)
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

function M:OnClickSortItem(idx,pre_idx)
    self.last_sort_idx = idx
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.node:SetActive(self.last_sort_idx == 3)
end

function M:OnClickConfirmBtn()
    if self.call_back then
        self.call_back(self.last_sort_idx,self.war_num)
    end
    self:OnClickClose()
end

function M:OnClickReduce()
    self.war_num = self.war_num - 1
    self.war_num = math.max(1,self.war_num)
    self:RefreshDisplay()
end

function M:OnClickAdd()
    self.war_num = self.war_num + 1
    self.war_num = math.min(self.war_num,10)
    self:RefreshDisplay()
end

function M:OnClickSetTip(go)
    local tip = i18NStr.TOURNAMENT_RANK_TIPS
    UIHelper.ShowView(UIViewDef.LeftDirectTips,tip, go.transform.position)
end

function M:RefreshDisplay()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.inputNum.text = self.war_num
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.winTitle.text = i18NStr.TOURNAMENT_RANK_EDIT_TITLE
    self.sort_tabs:UpdateName({i18NStr.TOURNAMENT_RANK_EDIT_1,i18NStr.TOURNAMENT_RANK_EDIT_2,i18NStr.TOURNAMENT_RANK_EDIT_3,i18NStr.TOURNAMENT_RANK_EDIT_4})
end

return M
