--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/12/25 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.call_back = nil
    self.item_info = nil
    self.tip_toggle = nil
end

function M:OnShow(item_info,call_back)
    self.item_info = item_info
    self.call_back = call_back
    self:RefreshDisplay()
end
function M:RefreshDisplay()
    local uiElemsBinder = self.uiElemsBinder
    local lan_type = LocalizationUtil.GetLanguage()
    if lan_type == LanguageType.Japanese then
        uiElemsBinder.extrConent.fontSize = 29
        uiElemsBinder.content.fontSize = 29 
        uiElemsBinder.content2.fontSize = 29
    end
    if self.item_info.isExtra then
        if lan_type == LanguageType.Japanese or lan_type == LanguageType.Korean then
            local size = 0
            if lan_type == LanguageType.Japanese then
                size = 29
            elseif lan_type == LanguageType.Korean then
                size = 27
            end
            uiElemsBinder.extrConent.fontSize = size
            uiElemsBinder.content.fontSize = size
            uiElemsBinder.content2.fontSize = size
        end
        uiElemsBinder.extrConent.gameObject:SetActive(true)
        uiElemsBinder.extrIcon.gameObject:SetActive(true)
        uiElemsBinder.layout2:SetActive(false)
        uiElemsBinder.extrConent.text = i18NStr.DRAW_MIX_1
        uiElemsBinder.content.text = string.format(i18NStr.DRAW_MIX_2,self.item_info.needTicketNum)
        uiElemsBinder.content2.text = string.format(i18NStr.DRAW_MIX_3,self.item_info.needDrawNum)
        uiElemsBinder.extrIcon.sprite =  UIHelper.LoadCostIcon(10007, self.uiResLoaderCmptCache)
        uiElemsBinder.icon.sprite =  UIHelper.LoadCostIcon(10001, self.uiResLoaderCmptCache)
    else
        if lan_type == LanguageType.Japanese then
            uiElemsBinder.content.fontSize = 29
            uiElemsBinder.content2.fontSize = 29
        end
        uiElemsBinder.extrConent.gameObject:SetActive(false)
        uiElemsBinder.extrIcon.gameObject:SetActive(false)
        uiElemsBinder.layout2:SetActive(true)
        uiElemsBinder.content.text = string.format(i18NStr.DRAW_CF_CT_1,self.item_info.num)
        uiElemsBinder.content2.text = string.format(i18NStr.DRAW_CF_CT_3,self.item_info.times)
        uiElemsBinder.icon.sprite =  UIHelper.LoadCostIcon(self.item_info.itemID, self.uiResLoaderCmptCache)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
    local show_tip = self:GetLastState()
    self.tip_toggle = UIToggleComp.new(uiElemsBinder.notTipToggle, show_tip, nil, function(is_select,idx)
        self:OnClickTipToggle(is_select,idx)
    end,self)

end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end


function M:DoClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickClose()
    self:DoClose()
end

function M:OnClickOk()
    if self.call_back then
        self.call_back()
    end
    local is_select = self.tip_toggle:IsSelect()
    local cur_time = CommonHelper.GetCurrSrvTime()
    local save_tag = is_select and 1 or 0 
    csharp.PlayerPrefs.SetInt(PrefsKey.draw_comfirm_select, save_tag)
    self.shopModel:SetTodayDrawTipUnPop(is_select,cur_time)
    self:DoClose()
end

function M:OnClickCancel()
    self:DoClose()
end

function M:OnClickTipToggle(is_select,idx)


end

--界面销毁
function M:OnDestroy()

end

function M:GetLastState()
    local tag = csharp.PlayerPrefs.GetInt(PrefsKey.draw_comfirm_select, 1)
    return tag == 1
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
    uiElemsBinder.tipText.text = i18NStr.DRAW_NO_TIP_TODAY
end

return M
