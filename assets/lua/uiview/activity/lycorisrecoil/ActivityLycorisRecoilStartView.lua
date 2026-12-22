--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)

    self.timerTable = nil
end

function M:OnShow(call_back)
    self.timerTable = TimerTable.new()

    self.timerTable:Append(function()
        call_back()
    end,8.1,1)
    self.timerTable:Append(function()
        self:Close()
    end,9,1)
end

--订阅事件
function M:OnInitEvent()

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

---------------------------------------------------------------------
function M:UpdateLanguage()

end

return M
