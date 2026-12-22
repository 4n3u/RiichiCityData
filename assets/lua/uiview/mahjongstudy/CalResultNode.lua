local M  = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.transform            = go.transform
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.is_active            = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.cardTmpGo            = nil
    self.itemTmp              = nil
    self.tagTmp               = nil
    self.container            = nil
    self.tag_container        = nil
    self.free_container       = nil
    self.cache_tag_list       = {}
    self.cache_item_list      = {}
    self.cache_card_list      = {}
    self.card_bg_id           = 14001
    self.card_face_id         = 26001
    self.use_card_list        = {}
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.cardTmpGo = elemsBinder.cardGo
    self.container = elemsBinder.content
    self.itemTmpGo = elemsBinder.item
    self.tagTmp    = elemsBinder.tagItem
    self.tag_container = elemsBinder.layout
    self.free_container  = elemsBinder.free
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:OnClickOk()


end

function M:PushList(list,show_qie,is_ting_card,is_he_pai)
    
    for k,go in pairs(self.cache_item_list or {}) do
        go:SetActive(false)
    end

    --先回收缓存的牌list
    for k,go in pairs(self.use_card_list or {}) do
        go.transform.parent = self.free_container
        go:SetActive(false)
        table.insert(self.cache_card_list,go)
    end
    self.use_card_list = {}

    --和牌这里没得显示了
    if is_he_pai then
        return
    end

    for idx,v in pairs(list or {}) do
        local go = self:GetOrCreateItem(idx)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
     
        if is_ting_card then
            ele.jinZhangAll.text = i18NStr.ai_study_efficiency_calculator_waittiles_sum
            ele.jinZhangLei.text = i18NStr.ai_study_efficiency_calculator_waittiles_type
        else
            ele.jinZhangAll.text = i18NStr.ai_study_efficiency_calculator_effectivetiles_sum
            ele.jinZhangLei.text = i18NStr.ai_study_efficiency_calculator_effectivetiles_type
        end

        ele.jinCount.text = v.jingNum
        ele.zhongCount.text = v.jingKind or 0
        local container = ele.content

        --是否显示切牌
        if show_qie then
            ele.qieCard:SetActive(true)
            ele.qieTxt.text = i18NStr.ai_study_efficiency_calculator_discard
            UIHelper.ShowCardFlag(ele.qieCard, v.outCard, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id) 
        else
            ele.qieCard:SetActive(false)
            ele.qieTxt.text = ""
        end

        local card_list = {}
        for flag,num in pairs(v.jingCard or {}) do          
            local item = {flag = tonumber(flag),num = num,indexOfSet = 1}
            table.insert(card_list,item)
        end
        if #card_list > 0 then
            GameHelper.SortCards(card_list) 
        end
    
        for _,item in pairs(card_list or {}) do    
            local card_go = self:PushCard(item.flag,ele.content)
            local card_ele = CommonHelper.GetUIElemBinder(card_go)
            card_ele.count.text = item.num
        end
    end
end

function M:PushTags(tags)
    
    for k,go in pairs(self.cache_tag_list or {}) do
        go:SetActive(false)
    end

    for idx,v in pairs(tags or {}) do
        local tag_go = self:GetOrCreateTag(idx)
        tag_go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(tag_go)
        ele.tagName.text = v.name
    end
end


function M:PushCard(flag,contianer)
    local card_go = self:GetOrCreateCardGo(contianer)
    card_go:SetActive(true)
    table.insert(self.use_card_list,card_go)
    UIHelper.ShowCardFlag(card_go, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)  
    return card_go
end

function M:GetOrCreateCardGo(contianer)
    local card_go = self.cache_card_list[1]
    if card_go == nil then
        card_go = FunctionUtil.newObject(self.cardTmpGo,contianer)
    else
        card_go.transform.parent = contianer
        table.remove(self.cache_card_list,1)
    end
    return card_go
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetOrCreateItem(idx)
    local go = self.cache_item_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.itemTmpGo,self.container)
        table.insert(self.cache_item_list,go)
    end
    return go
end

function M:GetOrCreateTag(idx)
    local tag_go = self.cache_tag_list[idx]
    if tag_go == nil then
        tag_go = FunctionUtil.newObject(self.tagTmp,self.tag_container)
        table.insert(self.cache_tag_list,tag_go)
    end
    return tag_go
end

function M:Destroy()

end

function M:UpdateLanguage()

    local elemsBinder = self.elemsBinder
    elemsBinder.title.text = i18NStr.ai_study_efficiency_calculator_output
end

return  M