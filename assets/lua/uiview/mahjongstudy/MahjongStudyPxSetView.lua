--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/04/14 17:27:18
    Comment:      牌效练习
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local SetItem    = require "UIView/Tournament/SetItem"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.xiangting_set        = SetItem.new(uiElemsBinder.xiangTingSet,self)
    self.zipai_set            = SetItem.new(uiElemsBinder.ziPaiSet,self)
    self.qingyise_set         = SetItem.new(uiElemsBinder.qingYiSeSet,self)
    self.card_set             = SetItem.new(uiElemsBinder.cardSet,self)
    self.callback             = nil
end

function M:OnShow(callback)
    self.xiangting_set:SetName(i18NStr.ai_study_efficiency_practice_setting_shanten)
    self.zipai_set:SetName(i18NStr.ai_study_efficiency_practice_setting_honor)
    self.qingyise_set:SetName(i18NStr.ai_study_efficiency_practice_setting_chinitsu)
    self.card_set:SetName("")
    self.card_set:SetTabNames({i18NStr.ai_study_efficiency_practice_setting_m,i18NStr.ai_study_efficiency_practice_setting_p,i18NStr.ai_study_efficiency_practice_setting_s})
    self.card_set:SetTabValDef({1,3,2})
    self.qingyise_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            self.card_set:SetActive(true)
            self.card_set:SetSelectTabByVal(1)
            self.zipai_set:SetToggle(false)
        else
            self.card_set:SetActive(false)
            self.card_set:SetSelectTabByVal(1)
        end
    end)

    self.zipai_set:BindToggleChangeCall(function ()
        self.qingyise_set:SetToggle(false)
        self.card_set:SetActive(false)
        self.card_set:SetSelectTabByVal(1) 
    end)

    local cache_rule = self.mahjongStudyModel:GetPxStudyCacheRule()
    self.xiangting_set:SetToggle(cache_rule.ting_set)
    self.zipai_set:SetToggle(cache_rule.zi_pai_set,true)
    self.qingyise_set:SetToggle(cache_rule.qing_yi_se_set,true)
    self.card_set:SetSelectTabByVal(cache_rule.card_set)
    self.callback = callback
 
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)   
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.resetBtn, self.OnClickReset)
    Event.AddSelfListener(self, NetEvt.mjEffectPracticeStart, self.OnMjEffectPracticeStart)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOk()
    local xiang_ting_set = self.xiangting_set:GetToggleOn()
    local zipai_set = self.zipai_set:GetToggleOn()
    local qing_yi_se_set = self.qingyise_set:GetToggleOn()
    local card_set = self.card_set:GetSelectTabVal()
    self.mahjongStudyModel:SetCacheStudyCacheRule(xiang_ting_set,zipai_set,qing_yi_se_set,card_set)
    if qing_yi_se_set == false then
        card_set = 0
    end
    self.mahjongStudyModel:mjEffectPracticeStart(xiang_ting_set,zipai_set,card_set)
end

function M:OnMjEffectPracticeStart(data,req_data)
    if self.callback then
        self.callback()
    end
    self:OnClickClose()
end

function M:OnClickReset()


end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title_txt.text = i18NStr.ai_study_efficiency_practice_setting_title
    uiElemsBinder.ok_txt.text = i18NStr.ai_study_efficiency_practice_start
end

return M
