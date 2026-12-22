--朋友圈

local M          = class()
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()

end

function M:InitEvent()
    
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder
    self.data = data

end



function M:UpdateLanguage()

end

function M:Destroy()

end



return M