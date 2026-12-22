--ins HandCardCmp
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.container            = self.elemsBinder.layout
    self.skillGo              = self.elemsBinder.skillItem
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
    self.go:SetActive(false)
end

function M:SetHandSkill(skill_list)
    for k,item in pairs(skill_list or {}) do
        local skillGo = FunctionUtil.newObject(self.skillGo, self.container)
        skillGo:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(skillGo)
        if item.empty then
            ele.notEmpty:SetActive(false)
            ele.empty:SetActive(true)
        else   
            ele.notEmpty:SetActive(true)
            ele.empty:SetActive(false)
            local cfg = Configuration.skill_mahjong_config[item.skill_id]
            if cfg then
                ele.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(item.skill_id)
            end
            UITools.AddSelfClickHandle(self, skillGo, self.OnClickSkillItem,item)
        end
    end
end

function M:OnClickSkillItem(go,item)
    UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,0,0,item.skill_id,0,nil,item.dValue,item.coins)
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
end

return M
