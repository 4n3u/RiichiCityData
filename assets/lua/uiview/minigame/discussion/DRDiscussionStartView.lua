--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/4/22 14:47:37
    Comment     : 不间断讨论开始
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:OnInit(viewGo)

    self.timerTable = nil
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        Event.Brocast(InternalEvt.discuss_game_ready_close)
        self:Close()
    end,1.3,1)
end
--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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

function M:OnClickMask()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
