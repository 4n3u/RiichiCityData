--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase       = require "Modules/UIView/UIViewBase"
local TimerTable       = require "Common/TimerTable"
local MultiToggleComp  =  require "UIView.Common.MultiToggleComp"
local M                = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.sort_cmp         = MultiToggleComp.new(uiElemsBinder.sorts, 1, nil, self.OnSortSelect, self)
    self.select_idx       = 0
end

function M:OnShow(cur_select_idx,callback)
    cur_select_idx = cur_select_idx + 1
    local uiElemsBinder = self.uiElemsBinder
    self.callback = callback
    self.select_idx = cur_select_idx
    self.sort_cmp:SetSelect(self.select_idx)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickOK)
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

function M:OnSortSelect(idx)
    self.select_idx = idx
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOK()
    if self.callback then
        self.callback(self.select_idx - 1)
    end
    self:OnClickClose()
end

function M:OnClickSetTip(go)
    local tip = i18NStr.Club_Rank_Tips
    UIHelper.ShowView(UIViewDef.LeftDirectTips,tip, go.transform.position)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.winTitle.text = i18NStr.TOURNAMENT_RANK_EDIT_TITLE
    self.sort_cmp:UpdateName({i18NStr.Club_Season1_PT_Select_1,i18NStr.Club_Season1_PT_Select_2,i18NStr.Club_Season1_PT_Select_3})
end

return M

