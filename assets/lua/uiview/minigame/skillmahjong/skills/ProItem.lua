--ins ProItem 
local M = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
    self:InitEvent()
end

function M:Init()

end

function M:InitEvent()

end

function M:SetActive(flag)
    self.go:SetActive(false)
end

function M:SetName(name)
    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = name
end

function M:SetScore(score)
    local elemsBinder = self.elemsBinder
    elemsBinder.score.text = score
end

function M:SetNewTag(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.newTag:SetActive(flag)
end

function M:Destroy() 

end

return M
