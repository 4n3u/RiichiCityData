--ins ShopRootCmp
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.tempGo               = self.elemsBinder.shopItem
    self.container            = self.elemsBinder.content
    self.shop_list            = nil
    self.go_list              = {}
    self.select_idx           = 0
    self.item_eles            = {}
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.refreshBtn, self.OnClickRefresh)
end

function M:Refresh()
    local elemsBinder = self.elemsBinder
    self.item_eles = {}
    local list = self.skillMahjongModel:GetShopList()
    self.shop_list = {}
    for k,v in pairs(list or {}) do
        local item = {id = v.id,type = v.category,skill_id = v.itemId,cost = v.cost,canBuy = v.canBuy,dValue = v.dValue or "",coins = v.cost,sellCoins = v.cost}
        table.insert(self.shop_list,item)
    end

    for k,go in pairs(self.go_list or {}) do
        go:SetActive(false)
        UITools.RemoveSelfClickHandle(self, go)
    end

    for k,item in pairs(self.shop_list or {}) do
        local go = self:GetOrCreateGoItem(k)
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.item_eles,ele)
        local cfg = Configuration.skill_mahjong_config[item.skill_id]
        if cfg and item.canBuy then
            ele.normalNode:SetActive(true)
            ele.outNode:SetActive(false)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(item.skill_id)
            ele.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)
            ele.cost.text = item.cost
        else
            ele.normalNode:SetActive(false)
            ele.outNode:SetActive(true)
        end

        if k == self.select_idx then
            ele.select:SetActive(true)
        else
            ele.select:SetActive(false)
        end
        UITools.AddSelfClickHandle(self, go, self.OnClickShopItem, k)
    end

    local refresh_count = self.skillMahjongModel:GetShopRefreshCost()
    elemsBinder.cost.text = refresh_count
end

function M:SetSelect(idx)
    self.select_idx  = idx
    for k,v in pairs(self.item_eles or {}) do
        if  k == self.select_idx then
            v.select:SetActive(true)
        else
            v.select:SetActive(false)
        end
    end
end

function M:GetOrCreateGoItem(idx)
    local go = self.go_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tempGo, self.container)
        self.go_list[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnClickShopItem(go,idx)
    local data = self.shop_list[idx]
    if data == nil then
        return
    end
    
    if data.canBuy == false then
        return
    end

    self:SetSelect(idx)
    Event.Brocast(InternalEvt.skill_mahjong_shop_select,2,data)
end

function M:OnClickRefresh(go)
    local saveId = self.skillMahjongModel:GetSaveId()
    local has_count = self.skillMahjongModel:GetCoinCount()
    local refresh_count = self.skillMahjongModel:GetShopRefreshCost()
    if has_count < refresh_count then
        CommonHelper.ShowTips(i18NStr.error_code_371) 
        return
    end
    self.skillMahjongModel:balatroGameShopRefresh(saveId)
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder

end

return M
