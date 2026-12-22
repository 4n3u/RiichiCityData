--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local M              = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
end

function M:OnShow(msg,sprite,call_back)
    local uiElemsBinder       = self.uiElemsBinder
    uiElemsBinder.content.text = msg
    uiElemsBinder.icon.sprite = sprite
    uiElemsBinder.icon:SetNativeSize()
    self.call_back = call_back
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
end

return M
