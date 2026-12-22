--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/23 16:41:16
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow(ok_callback)
    self.ok_callback = ok_callback
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOK)
    UITools.AddSelfClickHandle(self,uiElemsBinder.noBtn,self.OnClickNO)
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
    if self.ok_callback then
        self:ok_callback()
    end
    self:Close()
end

function M:OnClickNO()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.noTxt.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.content.text = i18NStr.ACT_BATTLE_QUIT_TIPS
end

return M
