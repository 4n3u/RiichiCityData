--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/18 11:08:34
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

    self.ok_cb = nil
    self.cancel_cb = nil

end

function M:OnShow(title,content,ok_cb,cancel_cb)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.askTxt.text = content
    uiElemsBinder.title.text = title
    self.ok_cb = ok_cb
    self.cancel_cb = cancel_cb
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOK)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOK()
    self:Close()
    if self.ok_cb then
        self.ok_cb()
    end
end

function M:OnClickCancel()
    self:Close()
    if self.cancel_cb then
        self.cancel_cb()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_NO
end

return M
