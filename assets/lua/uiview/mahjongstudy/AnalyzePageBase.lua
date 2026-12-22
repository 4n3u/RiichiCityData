
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.data = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    

end

function M:InitEvent()    
    

end

function M:SetData(data)

    
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:UpdateLanguage()
    
end

return M