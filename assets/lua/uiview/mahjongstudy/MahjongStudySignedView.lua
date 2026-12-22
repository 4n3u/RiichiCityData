--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.style1Binder = CommonHelper.GetUIElemBinder(uiElemsBinder.style1)
    self.style2Binder = CommonHelper.GetUIElemBinder(uiElemsBinder.style2)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
end

function M:OnShow(old_data,new_data,call_back)
    local style1Binder = self.style1Binder
    local style2Binder = self.style2Binder
    local day = new_data.count
    if day % 10 == 0 then
        style2Binder.go:SetActive(true)
        style1Binder.go:SetActive(false)
        style2Binder.signedDay.text = old_data.count
        style2Binder.signedDay2.text = new_data.count
        SoundManager.PlayWithPath("mahjongstudy", "signed_h", SoundType.UI)

        --ui适配

        if old_data.count >= 100 then
            local orginPos0 = style2Binder.signedDayRtf.anchoredPosition
            style2Binder.signedDayRtf.anchoredPosition = Vector3.New(-49.5,orginPos0.y,orginPos0.z)
            local orginPos1 = style2Binder.dayTxtRtf.anchoredPosition
            style2Binder.dayTxtRtf.anchoredPosition= Vector3.New(248,orginPos1.y,orginPos1.z)
            local orginPos2 = style2Binder.fireiconRtf.anchoredPosition
            style2Binder.fireiconRtf.anchoredPosition = Vector3.New(469,orginPos2.y,orginPos2.z)
        elseif old_data.count >= 10 then
            local orginPos0 = style2Binder.signedDayRtf.anchoredPosition
            style2Binder.signedDayRtf.anchoredPosition = Vector3.New(-165.5,orginPos0.y,orginPos0.z)
            local orginPos1 = style2Binder.dayTxtRtf.anchoredPosition
            style2Binder.dayTxtRtf.anchoredPosition= Vector3.New(132,orginPos1.y,orginPos1.z)
            local orginPos2 = style2Binder.fireiconRtf.anchoredPosition
            style2Binder.fireiconRtf.anchoredPosition = Vector3.New(353,orginPos2.y,orginPos2.z)

        else
            local orginPos0 = style2Binder.signedDayRtf.anchoredPosition
            style2Binder.signedDayRtf.anchoredPosition = Vector3.New(-217.5,orginPos0.y,orginPos0.z)
            local orginPos1 = style2Binder.dayTxtRtf.anchoredPosition
            style2Binder.dayTxtRtf.anchoredPosition= Vector3.New(80,orginPos1.y,orginPos1.z)
            local orginPos2 = style2Binder.fireiconRtf.anchoredPosition
            style2Binder.fireiconRtf.anchoredPosition = Vector3.New(301,orginPos2.y,orginPos2.z)
        end


        if new_data.count >= 100 then
            
            local orginPos0 = style2Binder.signedDayNewRtf.anchoredPosition
            style2Binder.signedDayNewRtf.anchoredPosition = Vector3.New(-182.2,orginPos0.y,orginPos0.z)
            local orginPos1 = style2Binder.dayTxtNewRtf.anchoredPosition
            style2Binder.dayTxtNewRtf.anchoredPosition= Vector3.New(244,orginPos1.y,orginPos1.z)
            local orginPos2 = style2Binder.fireIconNewRtf.anchoredPosition
            style2Binder.fireIconNewRtf.anchoredPosition = Vector3.New(454.2,orginPos2.y,orginPos2.z)

        elseif new_data.count >= 10 then
            
            local orginPos0 = style2Binder.signedDayNewRtf.anchoredPosition
            style2Binder.signedDayNewRtf.anchoredPosition = Vector3.New(-290,orginPos0.y,orginPos0.z)
            local orginPos1 = style2Binder.dayTxtNewRtf.anchoredPosition
            style2Binder.dayTxtNewRtf.anchoredPosition= Vector3.New(135.8,orginPos1.y,orginPos1.z)
            local orginPos2 = style2Binder.fireIconNewRtf.anchoredPosition
            style2Binder.fireIconNewRtf.anchoredPosition = Vector3.New(346,orginPos2.y,orginPos2.z)
        else
            
            local orginPos0 = style2Binder.signedDayNewRtf.anchoredPosition
            style2Binder.signedDayNewRtf.anchoredPosition = Vector3.New(-344.3,orginPos0.y,orginPos0.z)
            local orginPos1 = style2Binder.dayTxtNewRtf.anchoredPosition
            style2Binder.dayTxtNewRtf.anchoredPosition= Vector3.New(81.8,orginPos1.y,orginPos1.z)
            local orginPos2 = style2Binder.fireIconNewRtf.anchoredPosition
            style2Binder.fireIconNewRtf.anchoredPosition = Vector3.New(292,orginPos2.y,orginPos2.z)
        end

    else
        style2Binder.go:SetActive(false)
        style1Binder.go:SetActive(true)
        style1Binder.signedDay.text = new_data.count
        local str1,str2 = self:GetDigitAndRest(old_data.count)
        local str3,_ = self:GetDigitAndRest(new_data.count)
        style1Binder.num1.text = str1
        if str2 == "" then
            style1Binder.num2.gameObject:SetActive(false)
        else
            style1Binder.num2.text = str2  
        end
        style1Binder.num3.text = str3

        --ui适配
        if old_data.count >= 100 then

            local orginPos0 = style1Binder.num1Rtf.anchoredPosition
            style1Binder.num1Rtf.anchoredPosition = Vector3.New(79,orginPos0.y,orginPos0.z)
            local orginPos1 = style1Binder.num2Rtf.anchoredPosition
            style1Binder.num2Rtf.anchoredPosition = Vector3.New(284,orginPos1.y,orginPos1.z)
            local orginPos2 = style1Binder.num2NewRtf.anchoredPosition
            style1Binder.num2NewRtf.anchoredPosition = Vector3.New(284,orginPos2.y,orginPos2.z)
            local orginPos3 = style1Binder.fireiconOldRtf.anchoredPosition
            style1Binder.fireiconOldRtf.anchoredPosition = Vector3.New(489,orginPos3.y,orginPos3.z)
        elseif old_data.count >= 10 then
            local orginPos0 = style1Binder.num1Rtf.anchoredPosition
            style1Binder.num1Rtf.anchoredPosition = Vector3.New(-55,orginPos0.y,orginPos0.z)
            local orginPos1 = style1Binder.num2Rtf.anchoredPosition
            style1Binder.num2Rtf.anchoredPosition = Vector3.New(145,orginPos1.y,orginPos1.z)
            local orginPos2 = style1Binder.num2NewRtf.anchoredPosition
            style1Binder.num2NewRtf.anchoredPosition = Vector3.New(145,orginPos2.y,orginPos2.z)
            local orginPos3 = style1Binder.fireiconOldRtf.anchoredPosition
            style1Binder.fireiconOldRtf.anchoredPosition = Vector3.New(351.4,orginPos3.y,orginPos3.z)
        else
            local orginPos1 = style1Binder.num2Rtf.anchoredPosition
            style1Binder.num2Rtf.anchoredPosition = Vector3.New(74,orginPos1.y,orginPos1.z)
            local orginPos2 = style1Binder.num2NewRtf.anchoredPosition
            style1Binder.num2NewRtf.anchoredPosition = Vector3.New(74,orginPos2.y,orginPos2.z)
            local orginPos3 = style1Binder.fireiconOldRtf.anchoredPosition
            style1Binder.fireiconOldRtf.anchoredPosition = Vector3.New(279.5,orginPos3.y,orginPos3.z)
        end


        if new_data.count >= 100 then

             local orginPos1 = style1Binder.signedDayRtf.anchoredPosition
            style1Binder.signedDayRtf.anchoredPosition = Vector3.New(24.6,orginPos1.y,orginPos1.z)
            local orginPos2 = style1Binder.dayTxtRtf.anchoredPosition
            style1Binder.dayTxtRtf.anchoredPosition = Vector3.New(293.6,orginPos2.y,orginPos2.z)
            local orginPos3 = style1Binder.fireIconNewRtf.anchoredPosition
            style1Binder.fireIconNewRtf.anchoredPosition = Vector3.New(489,orginPos3.y,orginPos3.z)

        elseif new_data.count >= 10 then
            local orginPos1 = style1Binder.signedDayRtf.anchoredPosition
            style1Binder.signedDayRtf.anchoredPosition = Vector3.New(-113,orginPos1.y,orginPos1.z)
            local orginPos2 = style1Binder.dayTxtRtf.anchoredPosition
            style1Binder.dayTxtRtf.anchoredPosition = Vector3.New(163-5,orginPos2.y,orginPos2.z)
            local orginPos3 = style1Binder.fireIconNewRtf.anchoredPosition
            style1Binder.fireIconNewRtf.anchoredPosition = Vector3.New(351.4,orginPos3.y,orginPos3.z)

        else
            local orginPos1 = style1Binder.signedDayRtf.anchoredPosition
            style1Binder.signedDayRtf.anchoredPosition = Vector3.New(-189.4,orginPos1.y,orginPos1.z)
            local orginPos2 = style1Binder.dayTxtRtf.anchoredPosition
            style1Binder.dayTxtRtf.anchoredPosition = Vector3.New(79.60001,orginPos2.y,orginPos2.z)
            local orginPos3 = style1Binder.fireIconNewRtf.anchoredPosition
            style1Binder.fireIconNewRtf.anchoredPosition = Vector3.New(275,orginPos3.y,orginPos3.z)
        end
        SoundManager.PlayWithPath("mahjongstudy", "signed_n", SoundType.UI)
    end
    self.call_back = call_back
end

--订阅事件
function M:OnInitEvent()
    local style1Binder = self.style1Binder
    local style2Binder = self.style2Binder
    UITools.AddSelfClickHandle(self, style1Binder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, style2Binder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, style1Binder.photoBtn, self.OnClickPhoto)
    UITools.AddSelfClickHandle(self, style2Binder.photoBtn, self.OnClickPhoto)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
   
    if self.call_back then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()
   
end

function M:GetDigitAndRest(num)
    
    local strNum = tostring(num)
    local lastDigit = string.sub(strNum, -1)
    local restDigits = string.sub(strNum, 1, -2)
    if restDigits == "" then
        restDigits = ""
    end
    return lastDigit, restDigits
end


function M:OnClickClose()

end

function M:OnClickOk()
     self:Close()
end

function M:OnClickPhoto()
    CommonHelper.CaptureScreenshot()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    local style1Binder = self.style1Binder
    style1Binder.okTxt.text = i18NStr.COMMON_NAME_OK
    style1Binder.keepTxt.text = i18NStr.ai_study_academy_clockin_animation_days
    style1Binder.dayTxt.text = i18NStr.ai_study_academy_clockin_popup_days

    local style2Binder = self.style2Binder
    style2Binder.keepTxt.text = i18NStr.ai_study_academy_clockin_animation_days
    style2Binder.okTxt.text = i18NStr.COMMON_NAME_OK
    style2Binder.dayTxt.text = i18NStr.ai_study_academy_clockin_popup_days
    style2Binder.dayTxt2.text = i18NStr.ai_study_academy_clockin_popup_days

end

return M
