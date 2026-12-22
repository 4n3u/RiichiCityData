local M  = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.transform            = go.transform
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.is_active            = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.cardTmpGo            = nil
    self.tagTmp               = nil
    self.item_container       = nil
    self.tag_container        = nil
    self.free_container       = nil
    self.itemTmpGo            = nil
    self.tingTmp              = nil
    self.spaceTmp             = nil
    self.cache_tag_list       = {}
    self.cache_item_list      = {}
    self.cache_card_list      = {}
    self.cache_ting_list      = {}
    self.cache_space_list     = {}
    self.use_space_list       = {}
    self.use_ting_list        = {}
    self.card_bg_id           = 14001
    self.card_face_id         = 26001
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder   = self.elemsBinder
    self.cardTmpGo      = elemsBinder.cardGo
    self.tagTmp         = elemsBinder.tagItem
    self.tag_container  = elemsBinder.layout
    self.free_container = elemsBinder.free
    self.item_container = elemsBinder.layout3
    self.tingTmp        = elemsBinder.tingNode
    self.spaceTmp       = elemsBinder.spaceGo
    self.itemTmpGo      = elemsBinder.item
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:ReSetCacheCards()

    for k,go in pairs(self.use_card_list or {}) do
        go:SetActive(false)
        go.transform.parent = self.free_container
        table.insert(self.cache_card_list,go)
    end
    self.use_card_list = {}

    for k,go in pairs(self.cache_item_list or {}) do
        go:SetActive(false)
    end


    for k,go in pairs(self.use_ting_list or {}) do
        go:SetActive(false)
        go.transform.parent = self.free_container
        table.insert(self.cache_ting_list,go)
    end

    self.use_ting_list = {}

    for k, go in pairs(self.use_space_list or {}) do
        go:SetActive(false)
        go.transform.parent = self.free_container
        table.insert(self.cache_space_list,go)
    end
    self.use_space_list = {}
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

function M:GetOrCreateTag(idx)

    local tag_go = self.cache_tag_list[idx]
    if tag_go == nil then
        tag_go = FunctionUtil.newObject(self.tagTmp,self.tag_container)
        table.insert(self.cache_tag_list,tag_go)
    end
    return tag_go
end

function M:PushTingCards(list)


    local ChiBaoPai = {
        [0x105] = 5,
        [0x115] = 21,
        [0x125] = 37,
    }
    
    local elemsBinder = self.elemsBinder
    local cards = {}
    local huType = 0
    local kv_list = {}
    --红五处理
    for k,v in pairs(list or {}) do
        for flag,_ in pairs(v.jingCard or {}) do
            
            local tr_flag = ChiBaoPai[tonumber(flag)]
            if tr_flag then
                if kv_list[tr_flag] == nil then
                    kv_list[tr_flag] = true
                    local item = {flag = tr_flag,num = 0,indexOfSet = 1}
                    table.insert(cards,item)
                end
            else
                local item = {flag = tonumber(flag),num = 0,indexOfSet = 1}
                table.insert(cards,item)
            end        
        end
        huType = v.huType
    end

    GameHelper.SortCards(cards) 

    local scale = 1
    if #cards >= 8 then
        scale = 0.6
    end

    for _, item in pairs(cards or {}) do
        local card_go = self:GetOrCreateCardGo(elemsBinder.layout2)
        card_go:SetActive(true)
        table.insert(self.use_card_list,card_go)
        UIHelper.ShowCardFlag(card_go,item.flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
        local ele = CommonHelper.GetUIElemBinder(card_go)
        card_go.transform.localScale = Vector3.New(scale,scale,scale)
        ele.countBg:SetActive(false)
    end

    local xing_name = i18NStr.ai_study_mahjong_learning_explanation_tpye_normal
    if huType == 1 then
        xing_name = i18NStr.ai_study_mahjong_learning_explanation_type_kokushi
    end
    if  huType == 2 then
        xing_name = i18NStr.ai_study_mahjong_learning_explanation_type_chiitoi
    end
    elemsBinder.resultName.text = string.format(i18NStr.ai_study_efficiency_calculator_handshape,xing_name) 
end

function M:PushTingsItems(tings)

    local idx = 0
    for _,item in pairs(tings or {}) do
 
        local splits = self:DealSplit(item.tingHandSplit)
        for k,list in pairs(splits or {}) do
            idx = idx + 1
            local item_go = self:GetOrCreateItem(idx)
            item_go:SetActive(true)
            local content = item_go.transform
    
            for _,item in ipairs(list or {}) do
                if item.ting then
                   local go =  self:GetOrCreateTing(content)
                   go:SetActive(true)
                   if LocalizationUtil.GetLanguage() == LanguageType.English then
                    local child = go.transform:GetChild(0)
                    if child then
                        child.localRotation = Quaternion.Euler(0, 0, 90)
                    end
                end

                   table.insert(self.use_ting_list,go)
                else
                    local flag = item.flag
                    local go = self:GetOrCreateCardGo(content)
                    local ele = CommonHelper.GetUIElemBinder(go)
                    go:SetActive(true)
                    go.transform.localScale = Vector3.New(1,1,1)
                    ele.countBg:SetActive(false)
                    table.insert(self.use_card_list,go)
                    UIHelper.ShowCardFlag(go,item.flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
                    if item.space then
                        local go = self:GetOrCreateSpaceGo(content)
                        go:SetActive(true)
                        table.insert(self.use_space_list,go)
                    end
                end
            end
        end
    end
end

function M:DealSplit(tingHandSplit)
    
    local splits = {}
    for k,v in pairs(tingHandSplit or {}) do
        local list = {}

        for k,flag in ipairs(v.queTouCards or {}) do
            local item = {flag = flag,card_show = EnumDefine.CardShowType.Normal,space = #v.queTouCards == k}
            table.insert(list,item)
        end

        for _,tb in ipairs(v.mianZiList or {}) do
            for k, flag in ipairs(tb or {}) do
                local item = {flag = flag,card_show = EnumDefine.CardShowType.Normal,space = #tb == k}
                table.insert(list,item)
            end
        end

        for k,flag in ipairs(v.waitCards or {}) do
            local item = {flag = flag,card_show = EnumDefine.CardShowType.Normal,space = #v.waitCards == k}
            table.insert(list,item)
        end

        --加入一个听
        local item = {ting = true}
        table.insert(list,item)
        for k, flag in ipairs(v.tingCard or {}) do
            local item = {flag = flag,card_show = EnumDefine.CardShowType.Normal,space = false}
            table.insert(list,item)
        end
        table.insert(splits,list)
    end
    return splits
end

function M:GetOrCreateSpaceGo(container)
    local space_go = self.cache_space_list[1]
    if space_go == nil then
        space_go =  FunctionUtil.newObject(self.spaceTmp,container)
    else
        space_go.transform.parent = container
        table.remove(self.cache_space_list,1)
    end
    return space_go
end

function M:GetOrCreateCardGo(container)
    local card_go = self.cache_card_list[1]
    if card_go == nil then
        card_go = FunctionUtil.newObject(self.cardTmpGo,container)
    else
        card_go.transform.parent = container
        table.remove(self.cache_card_list,1)
    end
    return card_go
end

function M:GetOrCreateItem(idx)
    local item_go = self.cache_item_list[idx]
    if item_go == nil then
        item_go = FunctionUtil.newObject(self.itemTmpGo,self.item_container)
        table.insert(self.cache_item_list,item_go)
    end
    return item_go
end

function M:GetOrCreateTing(container)
    local ting_go = self.cache_ting_list[1]
    if ting_go == nil then
        ting_go = FunctionUtil.newObject(self.tingTmp,container)
    else
        ting_go.transform.parent = container
        table.remove(self.cache_ting_list,1)
    end
    return ting_go
end


function M:Destroy()

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title.text = i18NStr.ai_study_efficiency_calculator_output
    elemsBinder.tingTxt.text = i18NStr.ai_study_efficiency_calculator_wait
end

return  M