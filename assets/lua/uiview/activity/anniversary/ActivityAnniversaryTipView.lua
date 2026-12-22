--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/12/23 10:28:38
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()

end

function M:OnInit(viewGo)
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.content.text = i18NStr.ACT_ANN_TIP_CT
    uiElemsBinder.title.text = i18NStr.ACT_ANN_RULE_TITLE
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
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

function M:OnClickClose()
    self:Close()
end


return M
