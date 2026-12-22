--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mask:GetComponent("Image").sprite = nil
    uiElemsBinder.mask:GetComponent("Image").color = Color.New(0,0,0,0.7)
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.content.text = i18NStr.FRIEND_ROOM_CHINITSU_RULE_TEXT_1
    uiElemsBinder.posterContent.text = i18NStr.FRIEND_ROOM_CHINITSU_RULE_TEXT_2
    uiElemsBinder.posterContentEn.text = i18NStr.FRIEND_ROOM_CHINITSU_RULE_TEXT_2
    uiElemsBinder.posterContentTr.text = i18NStr.FRIEND_ROOM_CHINITSU_RULE_TEXT_2    
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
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

---------------------------------------------------------------------

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.FRIEND_ROOM_CHINITSU_RULE_TITLE

    if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
        uiElemsBinder.posterContentEn.gameObject:SetActive(false)
        uiElemsBinder.posterContent.gameObject:SetActive(false)
        uiElemsBinder.posterContentTr.gameObject:SetActive(true)

    elseif LocalizationUtil.GetLanguage() == LanguageType.English then
        uiElemsBinder.posterContentEn.gameObject:SetActive(true)
        uiElemsBinder.posterContent.gameObject:SetActive(false)
        uiElemsBinder.posterContentTr.gameObject:SetActive(false)
    else
        uiElemsBinder.posterContentTr.gameObject:SetActive(false)
        uiElemsBinder.posterContentEn.gameObject:SetActive(false)
        uiElemsBinder.posterContent.gameObject:SetActive(true)
    end
end

return M
