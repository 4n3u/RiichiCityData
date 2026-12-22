--ins TimeNode 
local M = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.total_width          = 452
    self.self_width           = 18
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

function M:SetActive(flag)
    self.go:SetActive(false)
end

function M:SetPrecent(precent)
    local offset_x = self.total_width * precent - self.self_width / 2
    self.transform.localPosition = Vector2.New(offset_x,0,0)
end

function M:Destroy() 

end

return M
