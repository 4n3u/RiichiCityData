local M  = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.transform            = go.transform
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.is_active            = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.cardGo               = nil
    self.cardBackGo           = nil
    self.cardHorGo            = nil
    self.spaceGo              = nil
    self.container2           = nil
    self.container            = nil
    self.cur_cards            = {}
    self.cache_nor_cards      = {}
    self.cache_hor_cards      = {}
    self.cache_bk_cards       = {}
    self.cache_space_gos      = {}
    self.gen_nor_cards        = {}
    self.use_nor_cards        = {}
    self.use_hor_cards        = {}
    self.use_bk_cards         = {}
    self.use_space_gos        = {}
    self.card_bg_id           = 14001
    self.card_face_id         = 26001
    self.freeContainer        = nil
    self.input_info           = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder  = self.elemsBinder
    self.cardGo        = elemsBinder.cardItem
    self.cardBackGo    = elemsBinder.cardBack
    self.cardHorGo     = elemsBinder.cardHorGo  
    self.container     = elemsBinder.layout   
    self.container2    = elemsBinder.layout2
    self.freeContainer = elemsBinder.free
    self.spaceGo       = elemsBinder.spaceGo
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.handCardDelBtn, self.OnClickHandCardDel)
end

function M:PushCard(flag)

   
    local item = {flag = flag,indexOfSet = #self.cur_cards}
    table.insert(self.cur_cards,item)
    local cardGo = self:GetOrCreateNorCardGo(self.container)
    local ele = CommonHelper.GetUIElemBinder(cardGo)
    ele.countBg:SetActive(false)
    table.insert(self.gen_nor_cards,cardGo)

    --重新排序，重新添加事件
    GameHelper.SortCards(self.cur_cards) 

    for k, v in ipairs(self.cur_cards or {}) do
        local aim_go = self.gen_nor_cards[k]
        UIHelper.ShowCardFlag(aim_go, v.flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id) 
        UITools.RemoveSelfClickHandle(self,aim_go) 
        UITools.AddSelfClickHandle(self, aim_go, self.OnRemoveCard,v.flag)
    end  
    self:UpdateHandCount()
end

function M:UpdateHandCount(num)
    
    local count = num or #self.cur_cards
    local elemsBinder = self.elemsBinder
    elemsBinder.handCardTitle.text = string.format(i18NStr.ai_study_efficiency_calculator_tilecount,count)
end

function M:ResetCache()
    
    for k,go in pairs(self.use_nor_cards or {}) do
        go.transform.parent = self.freeContainer
        go:SetActive(false)
        table.insert(self.cache_nor_cards,go)
    end
   

    for k,go in pairs(self.use_hor_cards or {}) do
        go.transform.parent = self.freeContainer
        go:SetActive(false)
        table.insert(self.cache_hor_cards,go)
    end

    for k,go in pairs(self.use_bk_cards or {}) do
        go.transform.parent = self.freeContainer
        go:SetActive(false)
        table.insert(self.cache_bk_cards,go)
    end

    for k,go in pairs(self.use_space_gos or {}) do
        go.transform.parent = self.freeContainer
        go:SetActive(false)
        table.insert(self.cache_space_gos,go)
    end

    self.use_nor_cards = {}
    self.use_hor_cards = {}
    self.use_bk_cards  = {}
    self.use_space_gos = {}
end

function M:SetInputInfo(input_info)

    if input_info == nil then
        return
    end

    --回收所有use
    self:ResetCache()

    local to_container = self.container2
    if input_info.fuLouList == nil then
        to_container = self.container
    end

    self.input_info = input_info
    --手牌
    local elemsBinder = self.elemsBinder
    elemsBinder.holder:SetActive(false)
    for k,flag in pairs(input_info.cards or {}) do
        local cardGo = self:GetOrCreateNorCardGo(to_container)
        local ele = CommonHelper.GetUIElemBinder(cardGo)
        ele.countBg:SetActive(false)
        UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)  
        table.insert(self.use_nor_cards,cardGo) 
    end

    local hand_flags2 = {}

    --附露
    for k, db in pairs(input_info.fuLouList or {}) do
        if db.actionType ==EMjActionType.ActionZuoChi then 
            --左吃
            local item1 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal,space = true}
            local item2 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal}
            local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
            table.insert(hand_flags2,item1)
            table.insert(hand_flags2,item2)
            table.insert(hand_flags2,item3)
       
        elseif db.actionType ==EMjActionType.ActionZhongChi then
            --中吃
            local item1 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal,space = true}
            local item2 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal}
            local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
            table.insert(hand_flags2,item1)
            table.insert(hand_flags2,item2)
            table.insert(hand_flags2,item3)
        elseif db.actionType ==EMjActionType.ActionYouChi then
            --右边
            local item1 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal,space = true}
            local item2 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal}
            local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
            table.insert(hand_flags2,item1)
            table.insert(hand_flags2,item2)
            table.insert(hand_flags2,item3)
        
        elseif db.actionType == EMjActionType.ActionPeng then
            --碰
            local item1 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal,space = true}
            local item2 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal}
            local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
            table.insert(hand_flags2,item1)
            table.insert(hand_flags2,item2)
            table.insert(hand_flags2,item3)

        elseif db.actionType == EMjActionType.ActionBuGang then
            local item1 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal,space = true}
            local item2 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal}
            local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
            local item4 = {flag = db.buGangPengCard,show_card_type = EnumDefine.CardShowType.Normal}
            table.insert(hand_flags2,item1)
            table.insert(hand_flags2,item2)
            table.insert(hand_flags2,item3)
            table.insert(hand_flags2,item4)
        elseif db.actionType == EMjActionType.ActionMingGang then
          
    
            local item1 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal,space = true}
            local item2 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal}
            local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
            local item4 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
            table.insert(hand_flags2,item1)
            table.insert(hand_flags2,item2)
            table.insert(hand_flags2,item3)
            table.insert(hand_flags2,item4)
        elseif db.actionType == EMjActionType.ActionAnGang then
            local temp_flags = {}        
            local chibao = {}
            --普通牌
            if db.card then
                if GameHelper.IsChiBaoPai(db.card) then
                    table.insert(chibao,db.card)
                else
                    table.insert(temp_flags,db.card)
                end
            end
            
            --赤宝牌
            for k,_flag in pairs(db.groupCards or {}) do
                if GameHelper.IsChiBaoPai(_flag) then
                    table.insert(chibao,_flag)
                else
                    table.insert(temp_flags,_flag)
                end
            end
            if #chibao == 0 then
                local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                local item2 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Normal}
                local item3 = {flag = temp_flags[3],show_card_type = EnumDefine.CardShowType.Normal}
                local item4 = {flag = temp_flags[4],show_card_type = EnumDefine.CardShowType.Back}
                table.insert(hand_flags2,item1)
                table.insert(hand_flags2,item2)
                table.insert(hand_flags2,item3)
                table.insert(hand_flags2,item4)
            elseif #chibao == 1 then
                local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                local item2 = {flag = chibao[1],    show_card_type = EnumDefine.CardShowType.Normal}
                local item3 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Normal}
                local item4 = {flag = temp_flags[3],show_card_type = EnumDefine.CardShowType.Back}
                table.insert(hand_flags2,item1)
                table.insert(hand_flags2,item2)
                table.insert(hand_flags2,item3)
                table.insert(hand_flags2,item4)
            elseif #chibao == 2 then
                local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                local item2 = {flag = chibao[1],    show_card_type = EnumDefine.CardShowType.Normal}
                local item3 = {flag = chibao[2],show_card_type = EnumDefine.CardShowType.Normal}
                local item4 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Back}
                table.insert(hand_flags2,item1)
                table.insert(hand_flags2,item2)
                table.insert(hand_flags2,item3)
                table.insert(hand_flags2,item4)
            end
        end
    end

    for k,v in pairs(hand_flags2 or {}) do
    
        if v.space then
           local go = self:GetOrCreateSpaceGo(to_container)
           table.insert(self.use_space_gos,go)
        end

        if v.show_card_type == EnumDefine.CardShowType.Normal then
            local cardGo = self:GetOrCreateNorCardGo(to_container)
            local ele =CommonHelper.GetUIElemBinder(cardGo)
            ele.countBg:SetActive(false)
            UIHelper.ShowCardFlag(cardGo, v.flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id) 
            table.insert(self.use_nor_cards,cardGo) 
        end

        if v.show_card_type == EnumDefine.CardShowType.Horizontal then
            local cardGo = self:GetOrCreateHorCardGo(to_container)
            -- UIHelper.ShowCardFlag(cardGo, v.flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)  
            self:SetCardFlag(cardGo,v.flag)
            table.insert(self.use_hor_cards,cardGo) 
        end

        if v.show_card_type == EnumDefine.CardShowType.Back then
            local cardGo = self:GetOrCreateBkCardGo(to_container)
            table.insert(self.use_bk_cards,cardGo) 
        end
    end
    self:UpdateHandCount(#hand_flags2 + #input_info.cards)
end

function M:SetCardFlag(go,flag)
    local cardBinder = CommonHelper.GetUIElemBinder(go)
    if GameHelper.IsBaiBan(flag) then
        cardBinder.cardFlag.gameObject:SetActive(false)
    else
        cardBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_26001"
        local tex  = GameHelper.GetTexNameByFlag(flag)
        cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
    end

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


function M:GetCurHandCardNum()
    return #self.cur_cards
end

function M:OnClickHandCardDel()
   
    local elemsBinder = self.elemsBinder
    elemsBinder.holder:SetActive(true)
    Event.Brocast(InternalEvt.mahjong_px_clean,self.cur_cards)

    for k,go in pairs(self.gen_nor_cards or {}) do
        go:SetActive(false)
        go.transform.parent = self.freeContainer
        table.insert(self.cache_nor_cards,go)
    end
    self:ResetCache()
    self.gen_nor_cards = {}
    self.cur_cards = {}
    self.input_info = nil
    self:UpdateHandCount()
end

function M:OnRemoveCard(_,flag)
    for k,v in ipairs(self.cur_cards or {}) do
        if v.flag == flag then
            table.remove(self.cur_cards,k)
            --重新排序，重新添加事件
            GameHelper.SortCards(self.cur_cards) 
            local cardGo = self.gen_nor_cards[k]
            table.remove(self.gen_nor_cards,k)
            cardGo:SetActive(false)
            cardGo.transform.parent = self.freeContainer
            table.insert(self.cache_nor_cards,cardGo)

            for idx,data in pairs(self.cur_cards or {}) do
               local aim_go = self.gen_nor_cards[idx]
               UIHelper.ShowCardFlag(aim_go, data.flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id) 
               UITools.RemoveSelfClickHandle(self,aim_go) 
               UITools.AddSelfClickHandle(self, aim_go, self.OnRemoveCard,data.flag)
            end
            Event.Brocast(InternalEvt.mahjong_px_clean,{{flag = flag}})
            break
        end
    end
    self:UpdateHandCount()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetInputCards()
    if self.input_info then
        return self.input_info
    end
    return self.cur_cards
end

function M:GetOrCreateNorCardGo(container)
    local cardGo = self.cache_nor_cards[1]
    if cardGo == nil then
        cardGo = FunctionUtil.newObject( self.cardGo,container)
    else
        table.remove(self.cache_nor_cards,1)
        cardGo.transform.parent = container
    end
    cardGo:SetActive(true)
    return cardGo
end

function M:GetOrCreateHorCardGo(container)
    
    local cardGo = self.cache_hor_cards[1]
    if cardGo == nil then
        cardGo = FunctionUtil.newObject(self.cardHorGo,container)
    else
        table.remove(self.cache_hor_cards,1)
        cardGo.transform.parent = container
    end
    cardGo:SetActive(true)
    return cardGo
end

function M:GetOrCreateBkCardGo(container)
    local cardGo = self.cache_bk_cards[1]
    if cardGo == nil then
        cardGo = FunctionUtil.newObject(self.cardBackGo,container)
    else
        table.remove(self.cache_bk_cards,1)
        cardGo.transform.parent = container
    end
    cardGo:SetActive(true)
    return cardGo
end

function M:GetOrCreateSpaceGo(container)

    local space_go = self.cache_space_gos[1]
    if space_go == nil then
        space_go = FunctionUtil.newObject(self.spaceGo,container)
    else
        table.remove(self.cache_space_gos,1)
        space_go.transform.parent = container
    end
    space_go:SetActive(true)
    return space_go
end

function M:Destroy()

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.handCardTitle.text = string.format(i18NStr.ai_study_efficiency_calculator_tilecount,0)
end

return  M