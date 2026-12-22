--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/9 14:47:38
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
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    
end
---------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.tagName.text = i18NStr.Game_Name
end

return M
