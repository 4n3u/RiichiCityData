--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/11/17 11:48:01
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.timerTable = nil
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        self:Close()
    end,2,1)
end

--订阅事件
function M:OnInitEvent()
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
