--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local componentIdToIndex =
{
    [EnumDefine.CarteComponentType.Component1] = 1,
    [EnumDefine.CarteComponentType.Component2] = 2,
    [EnumDefine.CarteComponentType.Component3] = 3,
    [EnumDefine.CarteComponentType.Component4] = 4,
    [EnumDefine.CarteComponentType.Component5] = 5,
    [EnumDefine.CarteComponentType.Component6] = 6,
    [EnumDefine.CarteComponentType.Component7] = 7,
    [EnumDefine.CarteComponentType.Component8] = 8,
    [EnumDefine.CarteComponentType.Component9] = 9,
    [EnumDefine.CarteComponentType.Component10] = 10,
}

local function U(bytes)
    return string.char(unpack(bytes))
end

local DMM_NG_WORDS = {
    "panko",
    U({227,131,145,227,131,179,231,178,137}),
    U({233,186,181,229,140,133,231,178,137}),
    U({233,157,162,229,140,133,231,178,137}),
    "blind",
    U({229,164,177,230,152,142}),
    U({228,184,141,230,186,128}),
    U({228,184,141,230,187,191}),
    U({228,184,141,230,187,161,230,132,143}),
    U({228,184,141,230,186,128,230,132,143}),
    "olympic",
    "olympics",
    U({227,130,170,227,131,170,227,131,179,227,131,148,227,131,131,227,130,175}),
    U({229,165,167,233,129,139}),
    U({229,165,165,232,191,144}),
    "worldcup",
    "world cup",
    U({227,131,175,227,131,188,227,131,171,227,131,137,227,130,171,227,131,131,227,131,151}),
    U({228,184,150,231,149,140,230,157,175}),
    "nazi",
    "nazism",
    "neo-nazi",
    "neonazi",
    U({227,131,138,227,131,129}),
    U({227,131,141,227,130,170,227,131,138,227,131,129}),
    U({231,180,141,231,178,185}),
    U({231,186,179,231,178,185}),
    "quran",
    "koran",
    U({227,130,179,227,131,188,227,131,169,227,131,179}),
    U({227,130,175,227,131,171,227,130,162,227,131,188,227,131,179}),
    U({229,143,164,232,152,173,231,182,147}),
    U({229,143,164,229,133,176,231,187,143}),
    "hitler",
    U({227,131,146,227,131,136,227,131,169,227,131,188}),
    U({229,184,140,231,137,185,229,139,146}),
    U({227,131,143,227,131,188,227,130,177,227,131,179,227,130,175,227,131,173,227,130,164,227,131,132}),
    U({229,141,144}),
    "swastika",
    "bestiality",
    U({231,141,163,229,167,166}),
    U({231,141,184,228,186,164}),
    U({229,133,189,228,186,164}),
    U({229,143,176,230,185,190,230,148,191,229,186,156}),
    U({229,143,176,231,129,163,230,148,191,229,186,156}),
    U({227,129,159,227,129,132,227,130,143,227,130,147,227,129,155,227,129,132,227,129,181}),
}

local function HasDMMNGWord(content)
    if AppInfo.Channel ~= ChannelName.dmm or content == nil then
        return false
    end

    local text = string.lower(tostring(content))
    local compactText = string.gsub(text, "%s+", "")
    for _, word in ipairs(DMM_NG_WORDS) do
        local lowerWord = string.lower(word)
        if string.find(text, lowerWord, 1, true) ~= nil or string.find(compactText, string.gsub(lowerWord, "%s+", ""), 1, true) ~= nil then
            return true
        end
    end
    return false
end

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PersonalCarteEditorViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field okBtn UnityEngine.GameObject
---@field inputField UnityEngine.UI.InputField
---@field titleText UnityEngine.UI.Text
---@field desText UnityEngine.UI.Text
---@field ok_txt UnityEngine.UI.Text
---@field errorTips UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type PersonalCarteEditorViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(carteComponentType)
    CommonHelper.GameFlowLog("profile_card_base_edit_say_inedit",carteComponentType)
    self.uiElemsBinder.titleText.text =i18NStr["namecard_module_edit_title_"..carteComponentType]
    self.uiElemsBinder.desText.text =i18NStr["namecard_module_edit_des_"..carteComponentType]
    self.uiElemsBinder.inputField.placeholder.text = ""
    self.curUserIntroCard = self.playerModel:GetCurUserIntroCard()
    self.uiElemsBinder.inputField.text = self.curUserIntroCard.components[componentIdToIndex[carteComponentType]].text
    self.carteComponentType = carteComponentType
    self.uiElemsBinder.errorTips.gameObject:SetActive(false)
    local limitNum = 0
    if carteComponentType == EnumDefine.CarteComponentType.Component10 then
        --[[if LocalizationUtil.GetLanguage() == LanguageType.English then
            limitNum = 120
        else
            limitNum = 60
        end]]
        limitNum = 55
    else
        --[[if LocalizationUtil.GetLanguage() == LanguageType.English then
            limitNum = 40
        else
            limitNum = 20
        end]]
        limitNum = 35
    end
    self.uiElemsBinder.inputField.characterLimit = limitNum
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)

    Event.AddSelfListener(self, NetEvt.sensitiveWordCheck, self.OnSensitiveWordCheck)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnSensitiveWordCheck(success, data, req_data)
    if not success then
        if data and data.code then
            self.uiElemsBinder.errorTips.gameObject:SetActive(true)
            self.uiElemsBinder.errorTips.text = i18NStr["error_code_"..data.code]
        end
        return
    end
    Event.Brocast(InternalEvt.changeWordSucess,self.carteComponentType,req_data.content)
    self:Close()
end

function M:OnClickOk()
    --[[local limitNum = 0
    local limitStr
    if self.carteComponentType == EnumDefine.CarteComponentType.Component10 then
        limitNum = 120
        limitStr = i18NStr.namecard_module_tips_characters
    else
        limitNum = 40
        limitStr = i18NStr.namecard_module_tips_characters
    end]]
    local change_str = self.uiElemsBinder.inputField.text
    --去掉名字前後空格
    if change_str ~= nil then
        change_str = FormatUtil.Trim(change_str)
    end
    if change_str == nil or change_str == "" then
        CommonHelper.ShowTips(i18NStr["namecard_module_edit_des_"..self.carteComponentType])
        return
    end
    --[[if self:GetStrByte(change_str) > limitNum then
        CommonHelper.ShowTips(limitStr)
        return
    end]]
    if HasDMMNGWord(change_str) then
        self.uiElemsBinder.errorTips.gameObject:SetActive(true)
        self.uiElemsBinder.errorTips.text = i18NStr.error_code_116
        return
    end
    self.playerModel:sensitiveWordCheck(change_str)
end

--计算实际上Byte是错误的
function M:GetStrByte(str1)
    local count = 0
    local i = 1
    while true do
        local c = string.sub(str1,i,i)
        local b = string.byte(c)
        if b > 128 then
            i = i + 3
            count = count + 2
        else
            i = i + 1
            count = count + 1
        end
        if i > #str1 then
            break
        end
    end
    return count
end

function M:OnClose()
    CommonHelper.GameFlowLog("profile_card_base_edit_say_outedit",self.carteComponentType)
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end
return M
