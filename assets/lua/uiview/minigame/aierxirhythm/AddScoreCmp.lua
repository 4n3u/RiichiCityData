
local TimerTable = require "Common/TimerTable"
local M          = class()

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.timerTable  = TimerTable.new()
    self.countTimer  = nil
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
end

function M:Play(score)
    local elemsBinder = self.elemsBinder
    self.go:SetActive(false)
    self.go:SetActive(true)
    if score then
        elemsBinder.addScore.text = "+"..score
    end
end

function M:StopTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()

    self:StopTimer()
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable = nil

end

return M