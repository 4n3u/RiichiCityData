--ins SkillInfoCmp 
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.is_select            = false
    self.id                   = nil
    self.net_id               = nil
    self.skillType            = 0
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickSkillInfoItem)
end

function M:OnClickSkillInfoItem()
    Event.Brocast(InternalEvt.skill_mahjong_select_skillcmp,self)    
end

function M:GetWorldPos()
    return self.transform.position
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetSelect(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.select:SetActive(flag)
    self.is_select = flag
end

function M:GetIsSelect()
    return self.is_select
end

function M:GetId()
    return self.id
end

function M:GetNetId()
    return self.net_id
end

function M:GetSkillType()
    return self.skillType
end

function M:SetData(id,net_id,skillType,dValue,coins)
    local elemsBinder = self.elemsBinder
    self.id        = id
    self.net_id    = net_id
    self.skillType = skillType
    local cfg = Configuration.skill_mahjong_config[self.id]
    if cfg then
        elemsBinder.name.text       = i18NStr["act_4anniv_game_skill_name"..id]
        elemsBinder.info.text       = skillType == 0 and i18NStr.act_4anniv_game_prop1_name or i18NStr.act_4anniv_game_prop2_name
        elemsBinder.effectDesc.text = self.skillMahjongModel:GetSkillDes(id,dValue)
        elemsBinder.cCount.text     = coins or 0
        elemsBinder.frame.sprite    = self.uiResLoaderCmptCache:LoadSkillMahjongBigFrame(cfg.rarity)
        elemsBinder.icon.sprite     = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(self.id)
    end
end

function M:GetFrameSpriteByName(spr_name)
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongGoods", spr_name) 
    return spr
end

function M:Destroy()

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.effectTxt.text  = i18NStr.act_4anniv_game_title_010
end

return M
