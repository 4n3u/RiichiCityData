--处理各种表现流程的class
local M = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self:Init()
    self:InitEvent()
end

function M:Init()
    
end

function M:InitEvent()

end

function M:Destroy()

end

return M
