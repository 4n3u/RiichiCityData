--ins PackRootCmp
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.container1           = self.elemsBinder.gridLayout1
    self.container2           = self.elemsBinder.gridLayout2
    self.tempGo               = self.elemsBinder.gridItem
    self.go_list              = {
        [1] = {},
        [2] = {}
    }
    self.show_skill_list      = {}
    self.show_prop_list       = {}
    self.select_skill_id      = 0
    self.skill_eles           = {}
    self.prop_eles            = {}
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    self.show_skill_list = {}
    self.show_prop_list = {}
    local elemsBinder = self.elemsBinder
    local skill_limit =  self.skillMahjongModel:GetSkillLimit()
    local prop_limit =  self.skillMahjongModel:GetPropLimit()
    for i = 1,skill_limit do
        local item = {type = 0,id = 0,skill_id = 0,dValue = ""}
        table.insert(self.show_skill_list,item)
    end

    for i = 1,prop_limit do
        local item = {type = 1,id = 0,skill_id = 0,dValue = ""}
        table.insert(self.show_prop_list,item)
    end

    for k, go  in pairs(self.go_list[1] or {}) do
        go:SetActive(false)
    end

    for k, go  in pairs(self.go_list[2] or {}) do
        go:SetActive(false)
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder    
    UITools.AddSelfClickHandle(self, elemsBinder.currency.gameObject, self.OnClickCurrency)
    
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_4anniv_game_propst_001, pos)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Refresh()
    local elemsBinder = self.elemsBinder
    local coin_count = self.skillMahjongModel:GetCoinCount()
    elemsBinder.currency.text = coin_count
    for k,go in pairs(self.go_list[1] or {}) do
        UITools.RemoveSelfClickHandle(self, go)
    end

    for k,go in pairs(self.go_list[2] or {}) do
        UITools.RemoveSelfClickHandle(self, go)
    end

    self.skill_eles = {}
    self.prop_eles  = {}

    local skill_list  = self.skillMahjongModel:GetSkillList()
    local prop_list  = self.skillMahjongModel:GetPropList()

    local skill_limit = self.skillMahjongModel:GetSkillLimit()
    for i = 1,skill_limit do
        local cur_item = self.show_skill_list[i]
        local data_item = skill_list[i]
        if data_item then
            cur_item.id = data_item.id
            cur_item.skill_id = data_item.skillId
            cur_item.type = 0
            cur_item.dValue = data_item.dValue
            cur_item.coins = data_item.coins
            cur_item.sellCoins = data_item.sellCoins
        else
            cur_item.id = 0
            cur_item.skill_id = 0
            cur_item.type = 0
        end
    end
    local prop_limit = self.skillMahjongModel:GetPropLimit()
    for i = 1,prop_limit do
        local cur_item = self.show_prop_list[i]
        local data_item = prop_list[i]
        if data_item then
            cur_item.id = data_item.id
            cur_item.skill_id = data_item.itemId
            cur_item.type = 1
            cur_item.dValue = data_item.dValue
            cur_item.coins = data_item.coins
            cur_item.sellCoins = data_item.sellCoins
        else
            cur_item.id = 0
            cur_item.skill_id = 0
            cur_item.type = 0
        end
    end

    for k,v in pairs(self.show_skill_list or {}) do
        local go =  self:GetOrCreateItemGo(1,k,self.container1)
        local ele = CommonHelper.GetUIElemBinder(go)
        if v.skill_id > 0 then
            ele.empty:SetActive(false)
            ele.notEmpty:SetActive(true)
            local cfg = Configuration.skill_mahjong_config[v.skill_id]
            if cfg then
                ele.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(v.skill_id)
            end
        else
            ele.empty:SetActive(true)
            ele.notEmpty:SetActive(false)
        end
        go:SetActive(true)
        table.insert(self.skill_eles,ele)
        UITools.AddSelfClickHandle(self, go, self.OnClickPackItem,0,v)
    end

    for k,v in pairs(self.show_prop_list or {}) do
        local go =  self:GetOrCreateItemGo(2,k,self.container2)
        local ele = CommonHelper.GetUIElemBinder(go)
        if v.skill_id > 0 then
            ele.empty:SetActive(false)
            ele.notEmpty:SetActive(true)
            local cfg = Configuration.skill_mahjong_config[v.skill_id]
            if cfg then
                ele.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(v.skill_id)
            end
        else
            ele.empty:SetActive(true)
            ele.notEmpty:SetActive(false)
        end
        go:SetActive(true)
        table.insert(self.prop_eles,ele)
        UITools.AddSelfClickHandle(self, go, self.OnClickPackItem,1,v)
    end
end

function M:GetOrCreateItemGo(type,idx,contianer)
    local go = self.go_list[type][idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tempGo,contianer)
        self.go_list[type][idx] = go
    else
        go.transform.parent = contianer
    end
    go:SetActive(true)
    return go
end

function M:OnClickPackItem(go,type,data)
    if data.skill_id > 0 then
        Event.Brocast(InternalEvt.skill_mahjong_shop_select,1,data)
    else
        Event.Brocast(InternalEvt.skill_mahjong_shop_select,1,nil)
    end
    self:SetSelect(data.skill_id,type)
end

function M:SetSelect(id,type)
    self.select_type = type
    self.select_skill_id = id
    if self.select_type == 0 then
        for k,ele in pairs(self.prop_eles or {}) do
            ele.select:SetActive(false)
        end
        for k,ele in pairs(self.skill_eles or {}) do
        
            local data= self.show_skill_list[k]
            if data.skill_id == self.select_skill_id then
                ele.select:SetActive(true)
            else
                ele.select:SetActive(false)
            end
        end
    else
        for k,ele in pairs(self.skill_eles or {}) do
            ele.select:SetActive(false)
        end
        for k,ele in pairs(self.prop_eles or {}) do
            local data= self.show_prop_list[k]
            if data.skill_id == self.select_skill_id then
                ele.select:SetActive(true)
            else
                ele.select:SetActive(false)
            end
        end
    end
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title.text = i18NStr.act_4anniv_game_btn_014
    elemsBinder.headerName1.text = i18NStr.act_4anniv_game_prop1_name
    elemsBinder.headerName2.text = i18NStr.act_4anniv_game_prop2_name
end

return M
