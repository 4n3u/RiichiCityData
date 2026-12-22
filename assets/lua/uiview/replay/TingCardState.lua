local M = class()

function M:ctor(go,uiResLoaderCmptCache,card_bg_id,card_face_id,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.card_bg_id = card_bg_id or 14001
    self.card_face_id = card_face_id or 26001
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.is_show = false
    self.eles = {}
    self.cards = {}
    self.is_expand = false
    self.game_mode = 0
    self.ting_list = {}
    self:Init()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    local card_bg_res = "back_white_" .. self.card_bg_id
    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
    for idx,v in pairs(elemsBinder.cards or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        ele.bg.sprite = cardBg
        self.eles[idx] = ele
    end

    UITools.AddSelfClickHandle(self, elemsBinder.cardMore, self.OnClickMore)
end

function M:SetGameMode(game_mode)
    self.game_mode = game_mode
    self:UpdateLanguage()
end

function M:Refresh(ting_list,tingNum_map)
    --left_num
    if ting_list and #ting_list >= 34 then
        ting_list = {{ting_card = GameHelper.GetUni()}}
    end

    --隐牌战
    if ting_list and #ting_list >= 27 and self.game_mode == EnumDefine.GameModeType.Hidden then
        ting_list = {{ting_card = GameHelper.GetUni()}}     
    end

    self.ting_list = ting_list
    self.tingNum_map = tingNum_map or self.tingNum_map
    local elemsBinder = self.elemsBinder
    local cards = {}
    for k,v in ipairs(ting_list or {}) do
        local item = {flag = v.ting_card,let_num = v.left_num}
        table.insert(cards,item)
    end
    --排序
    cards = self:SortCards(cards)
    self.cards = cards
    if #cards > 0 then
        if #cards > 4 then
            elemsBinder.cardMore:SetActive(true)
        else
            elemsBinder.cardMore:SetActive(false)
        end

        if self.is_expand then
            --已经展开,有多少个展示多少个
            UIHelper.HideLeftObj(elemsBinder.cardLayout, #cards)
            for idx,data in pairs(cards or {}) do
                local go = UIHelper.GetChildObj(elemsBinder.cardLayout, elemsBinder.card1, idx)
                local ele = CommonHelper.GetUIElemBinder(go)
                go:SetActive(true)
                self:UpdateCardItem(ele,data,self.tingNum_map)
            end
        else
            --最多展示4个
            local max_count = math.min(4,#cards)
            UIHelper.HideLeftObj(elemsBinder.cardLayout, max_count)
            for idx = 1,max_count do
                local go = UIHelper.GetChildObj(elemsBinder.cardLayout, elemsBinder.card1, idx)
                local ele = CommonHelper.GetUIElemBinder(go)
                local data = cards[idx]
                go:SetActive(true)
                self:UpdateCardItem(ele,data,self.tingNum_map)
            end
        end
        
        if self.is_show then
            self.go:SetActive(true)
        else
            self.go:SetActive(false)
        end
    else
        self.go:SetActive(false)
    end
end

function M:SortCards(tingList)
    

    local flags = {}
    for k,v in ipairs(tingList or {}) do
        local flag = v.flag
        local let_num = v.let_num
        table.insert(flags,{flag = flag,let_num = let_num,indexOfSet = k})
    end

    local sortMap = GameHelper.GetSortTable(1)
    table.sort(flags,function (a,b)
        local aValue = sortMap[a.flag]
        local bValue = sortMap[b.flag]
        if aValue > bValue then
            return false
        elseif aValue < bValue then
            return true
        else
            --相同按照索引排序
            if a.indexOfSet < b.indexOfSet then
                return true
            elseif a.indexOfSet > b.indexOfSet then
                return false
            else
                return false
            end
        end
    end)
    return flags
end

function M:HasShowData()
    return #self.ting_list > 0
end

function M:UpdateCardItem(elemsBinder, data,tingNum_map)
    tingNum_map = tingNum_map or {}
    local elemsBinder = elemsBinder
    if GameHelper.IsBaiBan(data.flag) then
        elemsBinder.flag.gameObject:SetActive(false)
        if elemsBinder.tingGo then
            elemsBinder.tingGo:SetActive(false)
        end
    else
        elemsBinder.flag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_"..self.card_face_id
        elemsBinder.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(data.flag))
    end
    if elemsBinder.tingGo then
        if self.game_mode == EnumDefine.GameModeType.Seventeen then
            elemsBinder.tingGo:SetActive(false)
        else
            elemsBinder.tingGo:SetActive(true)
            local realLeftNum = tingNum_map[data.flag] or 0
            elemsBinder.tingCardNumText.text = realLeftNum
            if data.flag == GameHelper.GetUni() then
                elemsBinder.tingGo:SetActive(false)
            end
        end
    end
end

function M:OnClickMore()
    self.is_expand = not self.is_expand
    local elemsBinder = self.elemsBinder
    elemsBinder.icon:SetActive(not self.is_expand)
    elemsBinder.icon2:SetActive(self.is_expand)
    self:Refresh(self.ting_list)    
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetIsShow(flag)
    self.is_show = flag
    if flag == false then
        self:SetActive(false)
    else
        if #self.cards > 0 then
            self:SetActive(true)
        else
            self:SetActive(false)
        end
    end
end

function M:UpdateLanguage()

    local elemsBinder = self.elemsBinder
   if self.game_mode == EnumDefine.GameModeType.TaiWan then
      elemsBinder.tingTxt.text = i18NStr.TAI_MAHJONG_LOG_WAIT
   else
      elemsBinder.tingTxt.text = i18NStr.GUIDE_MJ_TING
   end
end

function M:Destroy()


end

return M