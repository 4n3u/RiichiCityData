local M = class()

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()

end

function M:InitEvent()

end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetValue(val)
    local elemsBinder = self.elemsBinder
    elemsBinder.val.text = val
end

function M:UpdateLanguage()

end

function M:Destroy()

end


return M