--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/26
    Comment     : 周报Ms结束界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local function FormatHitTimes(times)
    if times == nil then
        return "--"
    end
    if times < 100000000 then
        return string.format("%.0f",times)
    end
    local divisor,suffix = 1000000,"M"
    if times >= 100000000000 then
        divisor,suffix = 1000000000,"B"
    end
    --先截断到两位小数，再去掉末尾的0，不进行四舍五入。
    local value = math.floor(times / (divisor / 100)) / 100
    local number = string.format("%.2f",value):gsub("0+$",""):gsub("%.$","")
    return number .. suffix
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.first_time = false
    self.is_show = false
    self.is_destroyed = false
    uiElemsBinder.titleBg1:SetActive(false)
    uiElemsBinder.titleBg2:SetActive(false)
    uiElemsBinder.titleBg3:SetActive(false)
end

function M:OnShow(role_idx,times,first_time)
    local uiElemsBinder = self.uiElemsBinder
    self.is_show = true
    self.role_idx = (role_idx == 2 or role_idx == 3) and role_idx or 1
    role_idx = self.role_idx
    self.first_time = first_time == true
    uiElemsBinder.titleBg1:SetActive(false)
    uiElemsBinder.titleBg2:SetActive(false)
    uiElemsBinder.titleBg3:SetActive(false)
    local spr_name = ""
    if role_idx == 1 then
        --jk
        uiElemsBinder.titleBg1:SetActive(true)
        spr_name = "center_image_role_1"
    elseif role_idx == 2 then
        --女仆
        uiElemsBinder.titleBg2:SetActive(true)
        spr_name = "center_image_role_2"
    else
        uiElemsBinder.titleBg3:SetActive(true)
        spr_name = "center_image_role_3"
    end
    uiElemsBinder.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyMsEnd",spr_name)
    uiElemsBinder.rolePoster:SetNativeSize()
    uiElemsBinder.hitTimes.text = FormatHitTimes(times)

    self:UpdateLanguage()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.againBtn,self.OnClickAgain)
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    if not self.is_show or self.is_destroyed then
        return
    end
    self.is_show = false
    self:Close()
end

function M:OnClickAgain()
    if not self.is_show or self.is_destroyed then
        return
    end
    local role_idx = self.role_idx
    self:Close()
    UIHelper.ShowView(UIViewDef.ReportWeeklyMsGame,role_idx)
end

function M:OnClose()
    self.is_show = false
end

function M:OnDestroy()
    self.is_show = false
    self.is_destroyed = true
    self.uiResLoaderCmptCache = nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.againTxt.text = i18NStr.TOURNAMENT_RESULT_ONE_MORE_TIME
    uiElemsBinder.content.text = i18NStr.weekly_report_canan_game_10
    uiElemsBinder.timesTxt.text = i18NStr.weekly_report_canan_game_10_num
    uiElemsBinder.bubbleContent.text = self.first_time and
        (i18NStr.weekly_report_canan_game_12 .. "\n" .. i18NStr.weekly_report_canan_game_13) or i18NStr.weekly_report_canan_game_13
    for idx = 1,3 do
        UITools.FindText(uiElemsBinder["titleBg" .. idx],"Title" .. idx).text = i18NStr["weekly_report_canan_game_" .. (6 + idx)]
    end
    local lan = LocalizationUtil.GetLanguage()
    local font_size1 = lan == LanguageType.Japanese and 90 or 118
    local font_size2 = lan == LanguageType.Japanese and 63 or 83
    
    uiElemsBinder.hitTimes.fontSize = font_size1
    uiElemsBinder.timesTxt.fontSize = font_size2

end

return M
