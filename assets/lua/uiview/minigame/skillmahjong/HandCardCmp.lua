--ins HandCardCmp
local M          = class()
local cache_vec3 = Vector3.New(0, 0, 0)
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.container            = self.elemsBinder.layout
    self.cardGo               = self.elemsBinder.cardItem
    self.spaceGo              = self.elemsBinder.spaceItem
    self.coverGo              = self.elemsBinder.coverItem
    self.card_bg_id           = 14001
    self.card_face_id         = 26001
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.card_bg_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack)
    self.card_face_id =self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:SetActive(flag)
    self.go:SetActive(false)
end

function M:SetHandCard(card_list)

    local scale = 1
    if #card_list >= 16 then
        scale = 0.8
    end

    for k,item in pairs(card_list or {}) do

        if item.space then
            local spaceGo = FunctionUtil.newObject(self.spaceGo, self.container)
            spaceGo:SetActive(true)
            spaceGo.transform.localScale = cache_vec3:Set(scale,scale,scale)
        end

        if item.show_card_type == EnumDefine.CardShowType.Back then
            local coverGo = FunctionUtil.newObject(self.coverGo,self.container)
            coverGo:SetActive(true)
            self:SetCardBack(coverGo)
            coverGo.transform.localScale = cache_vec3:Set(scale,scale,scale)
        else
            local cardGo = FunctionUtil.newObject(self.cardGo, self.container)
            cardGo:SetActive(true)
            self:SetCardFlag(cardGo,item.flag)
            cardGo.transform.localScale = cache_vec3:Set(scale,scale,scale)
        end 
    end
end

function M:SetCardBack(go)
    local cardBinder = CommonHelper.GetUIElemBinder(go)
    local card_bg_res = "back_" .. self.card_bg_id
    local path = EnumDefine.AtlasName.CardsBg
    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
    cardBinder.cardBg.sprite = cardBg
    cardBinder.cardFlag.gameObject:SetActive(false)
    cardBinder.cardWG.gameObject:SetActive(false)
end

function M:SetCardFlag(go,flag)
    local cardBinder = CommonHelper.GetUIElemBinder(go)
    if GameHelper.IsBaiBan(flag) then
        cardBinder.cardFlag.gameObject:SetActive(false)
    else
        cardBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_"..self.card_face_id
        local tex  = GameHelper.GetTexNameByFlag(flag)
        cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
    end

    local path = EnumDefine.AtlasName.CardsBg
    local card_bg_res = "back_white_" .. self.card_bg_id
    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
    cardBinder.cardBg.sprite = cardBg

    if GameParam.ShowMjTileWG then
        local sprite_name = GameHelper.GetTexWGNameByFlag(flag)
        if sprite_name then
            cardBinder.cardWG.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
            cardBinder.cardWG.gameObject:SetActive(true)
        end
    else
        cardBinder.cardWG.gameObject:SetActive(false)
    end
end



function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
end

return M
