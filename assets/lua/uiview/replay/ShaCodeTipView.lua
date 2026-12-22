
--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/3/21 16:21:06
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow()

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.linkBg,self.OnClickLink)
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

function M:OnClickLink()
    local url = "https://mahjong-jp.com/verify"
    csharp.Application.OpenURL(url)
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    self.uiElemsBinder.titleTxt.text = i18NStr.SHA_CODE_AND_PS
    uiElemsBinder.contentTitle1.text = i18NStr.SHA_DESC_TIP_1_TITLE
    uiElemsBinder.content1.text = i18NStr.SHA_DESC_TIP_1
    uiElemsBinder.linkText.text = i18NStr.SHA_WEB_TITLE
    uiElemsBinder.contentTitle2.text = i18NStr.SHA_DESC_TIP_2_TITLE
    uiElemsBinder.content2.text = i18NStr.SHA_DESC_TIP_2
    uiElemsBinder.contentTitle3.text = i18NStr.SHA_DESC_TIP_3_TITLE
    uiElemsBinder.content3.text = i18NStr.SHA_DESC_TIP_3
    uiElemsBinder.contentTitle4.text = i18NStr.SHA_DESC_TIP_4_TITLE
    uiElemsBinder.content4.text = i18NStr.SHA_DESC_TIP_4
end

return M
