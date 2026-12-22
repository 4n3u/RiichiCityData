--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/22 19:18:27
    Comment: 修改昵称界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(roleID, skinID, model)
    self.roleID = roleID
    self.skinID = skinID
    self.model = model
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function()
        if self.uiElemsBinder.inputField.isFocused then
            self.uiElemsBinder.inputField.placeholder.text = ""
        else
            self.uiElemsBinder.inputField.placeholder.text = i18NStr.CHARACTER_RENAME_POPUP_DEFULT
        end
    end,0.3,-1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickSure)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chongzhiBtn, self.OnClickChongzhiBtn)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.changeRoleRemark, self.OnChangeRoleRemark)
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

function M:OnClickChongzhiBtn()
    self.uiElemsBinder.inputField.text = self:GetDefaultNickName()
end

function M:OnClickSure()
    local nickname_str = self.uiElemsBinder.inputField.text

    if nickname_str == nil or nickname_str == "" then
        CommonHelper.ShowTips(i18NStr.CHARACTER_RENAME_POPUP_TOAST_EMPTY)
        return
    end
    --如果是重置过的，就表示显示默认名字
    if nickname_str == self:GetDefaultNickName() then
        nickname_str = ""
    end

    --去掉名字前後空格
    if nickname_str ~= nil then
        nickname_str = FormatUtil.Trim(nickname_str)
    end
    local maxLen = 16
    --[[if LocalizationUtil.GetLanguage() == LanguageType.English then
        maxLen = 8
    else
        maxLen = 16
    end]]
    if self:GetStrByte(nickname_str) > maxLen then
        CommonHelper.ShowTips(i18NStr.CHARACTER_RENAME_POPUP_TOAST_LIMIT)
        return
    end
    nickname_str = LuaUtil.ReplaceSpaceComplete(nickname_str)
    GameModules.ModelMgr:GetModel(EModelType.Player):changeRoleRemark(self.roleID,nickname_str,self.skinID or 0)
end

function M:OnChangeRoleRemark(success, data, req_data)
    if not success then
        if data and data.code then
            self.uiElemsBinder.inputField.text = ""
            self.uiElemsBinder.errorTips.gameObject:SetActive(true)
            self.uiElemsBinder.errorTips.text = i18NStr["error_code_"..data.code]
        end
        return
    end
    CommonHelper.ShowTips(i18NStr.CHARACTER_RENAME_POPUP_TOAST_SUCCESS)
    self:Close()
end

function M:GetDefaultNickName()
    return CommonHelper.GetRoleDefaultNickName(self.roleID, self.skinID, self.model)
end

--计算实际上Byte是错误的
function M:GetStrByte(str1)
    local count = 0
    local i = 1
    if str1 == nil or str1 == "" then
        return count
    end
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


function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title_txt.text = i18NStr.CHARACTER_RENAME_POPUP_TITLE
    uiElemsBinder.sureText.text  =  i18NStr.CHARACTER_RENAME_POPUP_BTN_SAVE
    uiElemsBinder.chongZhiText.text  = i18NStr.CHARACTER_RENAME_POPUP_BTN_RESET
    uiElemsBinder.inputField.placeholder.text = i18NStr.CHARACTER_RENAME_POPUP_DEFULT
    uiElemsBinder.desText.text = i18NStr.CHARACTER_RENAME_POPUP_TEXT
end

return M
