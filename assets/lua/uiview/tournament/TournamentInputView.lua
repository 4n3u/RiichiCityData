--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/2/10 12:26:35
    Comment:     自建赛输入
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.call_back = nil
end

function M:OnShow(title,content,placeholder,model,default_val,call_back)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title_txt.text = content
    uiElemsBinder.winTitle.text = title
    uiElemsBinder.copyBtn:SetActive(model == 1)
    uiElemsBinder.confirmBtn:SetActive(model ~= 1)
    uiElemsBinder.name_input.text = default_val
    uiElemsBinder.name_input.placeholder.text = placeholder or ""
    self.call_back = call_back
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.copyBtn, self.OnClickCopy)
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

function M:OnClickConfirmBtn()
    local code = self.uiElemsBinder.name_input.text
    if self.call_back then
        self.call_back(code)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickCopy()
    local msg = self.uiElemsBinder.name_input.text
    csharp.NativeBridge.CopyTextToClipboard(msg)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
end

return M
