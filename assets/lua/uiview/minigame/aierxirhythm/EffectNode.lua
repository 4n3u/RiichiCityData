
local TimerTable = require "Common/TimerTable"
local M          = class()

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.timerTable  = TimerTable.new()
    self.can_play    = true
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
end

function M:Play(comboNum)
    local elemsBinder = self.elemsBinder
    if comboNum then
        elemsBinder.comboNum.text = comboNum
    end
    self.go:SetActive(false)
    self.go:SetActive(true)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable = nil
end

return M