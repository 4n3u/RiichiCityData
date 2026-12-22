--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/03/14 15:27:31
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow()
    

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
    
end

--界面销毁
function M:OnDestroy()

end
-------------------------------------------------------

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleTxt.text = i18NStr.MAIL_RULE_TITLE
    uiElemsBinder.contentTitle1.text = i18NStr.MAIL_RULE_TEXT_1
    uiElemsBinder.content1.text = i18NStr.MAIL_RULE_TEXT_2
    uiElemsBinder.contentTitle2.text = i18NStr.MAIL_RULE_TEXT_3
    uiElemsBinder.content2.text = i18NStr.MAIL_RULE_TEXT_4
    uiElemsBinder.okText.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.cancelText.text = i18NStr.COMMON_NAME_QUXIAO
end


return M
