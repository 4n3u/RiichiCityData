--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/19 12:26:35
    Comment: 队伍命名
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
end

function M:OnShow(origin_name,call_back)
    self.call_back = call_back
    self.uiElemsBinder.name_input.text = origin_name or ""

    if LocalizationUtil.GetLanguage() == LanguageType.English then
        self.uiElemsBinder.name_input.characterLimit = 20
    else
        self.uiElemsBinder.name_input.characterLimit = 14
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickConfirmBtn()
    local remark = self.uiElemsBinder.name_input.text
    if remark == "" then
        return
    end
    if self.call_back then
        self.call_back(remark,self)
    end
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.name_placeholder.text = i18NStr.CUSTOM_TEAM_MANAGE_NAME_EDIT_TIPS
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.title_txt.text = i18NStr.BUILD_ROLE_EDIT_EDIT_BTN
    uiElemsBinder.sub_title_txt.text = i18NStr.CUSTOM_TEAM_MANAGE_NAME_EDIT
end

return M
