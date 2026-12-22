local M  = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.transform            = go.transform
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.is_active            = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title.text = "分析结果"
end

return  M