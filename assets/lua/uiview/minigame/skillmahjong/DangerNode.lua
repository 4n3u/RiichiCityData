--ins DangerNode 
local M = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.total_width          = 452
    self.self_width           = 27
    self.precent              = 0
    self.time                 = 0
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:SetTime(time)
    self.time = time
end

function M:GetTime()
    return self.time
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetPrecent(precent)
    self.precent = precent
    local offset_x = self.total_width * precent - self.self_width / 2
    self.transform.localPosition = Vector2.New(offset_x,0,0)
end

function M:GetPrecent()
    return self.precent
end

function M:GetLocalPos()
    return self.transform.localPosition
end


function M:Destroy() 

end

return M
