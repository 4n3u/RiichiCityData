--[[
    Copyright(c) HappyWoods
    Creator     : shoule
    Date        : 2021/10/22 19:18:27
    Comment: 修改签名界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class ChangeSignatureView
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(str)
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function()
        if self.uiElemsBinder.inputField.isFocused then
            self.uiElemsBinder.inputField.placeholder.text = ""
        else
            self.uiElemsBinder.inputField.placeholder.text = i18NStr.PERSONAL_RENEWAL_GREETING_CONTENT
        end
    end,0.3,-1)
    self.uiElemsBinder.errorTips.gameObject:SetActive(false)
    if str and str ~= "" and str ~= i18NStr.PERSONAL_RENEWAL_GREETING_CONTENT then
        self.uiElemsBinder.inputField.text = str
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.updateSign, self.OnUpdateSignature)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local signatureName_str = self.uiElemsBinder.inputField.text
    --去掉名字前後空格
    if signatureName_str ~= nil then
        signatureName_str = FormatUtil.Trim(signatureName_str)
    end

    if signatureName_str == nil then
        signatureName_str = ""
    end

    --if self:GetStrByte(signatureName_str) > 60 then
    --local len = utf8.len(signatureName_str)
    --if len > 60 then
    local maxLen
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        maxLen = 56
    else
        maxLen = 90
    end
    if signatureName_str ~= "" and self:GetStrByte(signatureName_str) > maxLen then
        CommonHelper.ShowTips(i18NStr.PERSONAL_RENEWAL_GREETING_ERROR)
        return
    end

    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:updateSign(signatureName_str)
end

function M:OnUpdateSignature(success, data, signStr)
    if not success then
        if data and data.code then
            self.uiElemsBinder.errorTips.gameObject:SetActive(true)
            self.uiElemsBinder.errorTips.text = i18NStr["error_code_"..data.code]
        end
        return
    end
    CommonHelper.ShowTips(i18NStr.PERSONAL_RENEWAL_EDIT_GREETING_SUCCESS)
    self:Close()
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
            count = count + 3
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


function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title_txt.text = i18NStr.PERSONAL_RENEWAL_EDIT_GREETING
    uiElemsBinder.ok_txt.text  = i18NStr.CHANGENAME_BTN_OK
    uiElemsBinder.inputField.placeholder.text = i18NStr.PERSONAL_RENEWAL_GREETING_CONTENT
    uiElemsBinder.desText.text = i18NStr.PROFILE_EDIT_AISATSU_DEFAULT
end

return M
