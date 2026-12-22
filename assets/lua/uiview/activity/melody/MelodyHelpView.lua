--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/9 15:50:43
    Comment: 音律华章玩法说明界面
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
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtnObj, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self.uiElemsBinder.anim:Play("MelodyHelpPanel_close")
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
