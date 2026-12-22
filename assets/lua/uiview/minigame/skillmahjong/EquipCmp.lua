--ins Equip 
local M = class()
local MaxCount = 8

function M:ctor(go,uiResLoaderCmptCache,parent,in_pop_page)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.item_cmps            = {}
    self.tempGo               = self.elemsBinder.skillItem
    self.container            = self.elemsBinder.container
    self.limit_num            = 0
    self.datas                = nil
    self.skill_eles           = {}
    self.in_pop_page          = in_pop_page
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    for i = 1,MaxCount do
        local go = FunctionUtil.newObject(self.tempGo,  self.container)
        local ele = CommonHelper.GetUIElemBinder(go)
        go:SetActive(false)
        table.insert(self.skill_eles,ele)
    end
end


function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for k,ele in pairs(self.skill_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickSkillItem,k)
    end
end

function M:SetActive(flag)
    self.go:SetActive(false)
end

function M:OnClickSkillItem(go,idx)
    local data = self.datas[idx]
    if data == nil then
        return
    end
    if self.in_pop_page then
        Event.Brocast(InternalEvt.skill_item_ctrl_in_pop_page,0,data.id,data.skillId,data.dValue,data.coins,data.sellCoins)
    else
        UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,0,data.id,data.skillId,3,nil,data.dValue,data.sellCoins)
    end
end

function M:SetDatas(datas,limit_num)
    self.limit_num = limit_num
    self.datas = datas
    for i = 1,MaxCount do
        local ele = self.skill_eles[i]
        local data = self.datas[i]
        if data then
            ele.go:SetActive(true)
            ele.notEmpty:SetActive(true)
            ele.empty:SetActive(false)
            local cfg = Configuration.skill_mahjong_config[data.skillId]
            if cfg then
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(data.skillId)
                ele.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongMapFrame(cfg.rarity)
            end        
        else

            if i > limit_num then
                ele.go:SetActive(false)
            else
                ele.go:SetActive(true)
                ele.notEmpty:SetActive(false)
                ele.empty:SetActive(true)
            end
        end
    end
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder

end

return M
