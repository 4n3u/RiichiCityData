local M          = class()
local DOTween    = csharp.DOTween

function M:ctor(go,parent,uiResLoaderCmptCache,root,free)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.is_active            = false
    self.rootContainer        = root
    self.freeContainer        = free
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:InitEvent()

end

function M:Init()
    local elemsBinder = self.elemsBinder 
end

function M:SetActive(flag)
    local elemsBinder = self.elemsBinder
    self.is_active = flag
    self.go:SetActive(flag)

    if flag then
        self.go.transform.parent = self.freeContainer
        self.go.transform.parent = self.rootContainer
    else
        self:OnHide()
    end
end

function M:OnHide()
    

end

function M:SetPageCanClose(flag)
    local elemsBinder = self.elemsBinder
    if elemsBinder.backBtn then
        elemsBinder.backBtn:SetActive(flag)
    end
    
end

function M:IsActive()
    return self.is_active
end

function M:OnClickBack()
    self:SetActive(false)
end


function M:UpdateLanguage()
    
end


function M:Destroy()

end

return M