--ins BaoCard
local M          = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.bagPackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.flag                 = nil
    self.card_bg_id           = 14001
    self.card_face_id         = 0
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.card_bg_id   = self.bagPackModel:GetEquipID(EnumDefine.ItemType.CardBack) 
    self.card_face_id  = self.bagPackModel:GetEquipID(EnumDefine.ItemType.CardFace)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:ShowFlag(is_show,flag)
    if is_show then
        self.flag = flag
        UIHelper.ShowCardFlag(self.go,flag,self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
    else
        local elemsBinder = self.elemsBinder
        self.flag = nil
        local card_bg_res = "back_" .. self.card_bg_id
        elemsBinder.cardFlag.gameObject:SetActive(false)
        elemsBinder.cardWG.gameObject:SetActive(false)
        elemsBinder.cardBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
    end
end

function M:SetWgActive(flag)
    local elemsBinder = self.elemsBinder
    if self.flag then
        elemsBinder.cardWG.gameObject:SetActive(flag)
    end
end


function M:GetFlag()
    return self.flag
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy() 

end

return M
