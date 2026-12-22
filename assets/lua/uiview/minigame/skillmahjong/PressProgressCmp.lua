local M = class()

function M:ctor(go,parent)
    self.go     = go
    self.parent = parent
    self:Init()
    self:InitEvent()
end

function M:Init()

end

function M:InitEvent()
    
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

return M