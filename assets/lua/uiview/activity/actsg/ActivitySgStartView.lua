--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"

local M = class(UIViewBase)
local AutoCloseTime = 3

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.call_back = nil
    self.timerTable = nil
end

function M:OnShow(call_back)
    self.call_back = call_back
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        self:OnCloseSelf()
    end,AutoCloseTime,1)
    SoundManager.PlayWithPath("actsg", "se_event_start", SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnCloseSelf()
    self:Close()
    if self.call_back then
        self.call_back()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M