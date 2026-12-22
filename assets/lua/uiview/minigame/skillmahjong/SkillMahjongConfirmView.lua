--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local M               = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.ok_callback = nil
    self.cancel_callback = nil
end

function M:OnShow(content,ok_callback,cancel_callback)
    local uiElemsBinder = self.uiElemsBinder
    self.ok_callback = ok_callback
    self.cancel_callback = cancel_callback
    uiElemsBinder.content.text = content
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickCancel()
    if self.cancel_callback then
        self.cancel_callback()
    end
    self:OnClickClose()
end

function M:OnClickOk()
    if self.ok_callback then
        self.ok_callback()
    end
    self:OnClickClose()
end

function M:OnClose()


end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
    uiElemsBinder.okTxt.text     = i18NStr.act_4anniv_game_btn_016
    uiElemsBinder.title.text     = i18NStr.PROMPT_TITLE
end


return M