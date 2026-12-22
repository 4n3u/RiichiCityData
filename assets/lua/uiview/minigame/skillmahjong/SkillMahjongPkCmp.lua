--ins Equip 
local M = class()
local MaxCount = 8

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.data                 = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()

end


function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:SetActive(flag)
    self.go:SetActive(false)
end

function M:OnClickSkillItem(go,idx)
    

end

function M:SetData(data)

    self.data = data
    
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder

end

return M
