--血流麻将 胡牌记录
local M = class()

function M:ctor(go,uiResLoaderCmptCache,card_bg_id,card_face_id,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.card_bg_id           = card_bg_id or 14001
    self.card_face_id         = card_face_id or 26001
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.eles                 = {}
    self.cards                = {}
    self.is_expand            = false
    self.hu_list            = {}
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

function M:Refresh(hu_list,use_anim)
    
    self.hu_list = hu_list
    local elemsBinder = self.elemsBinder
    local cards = {}
    for k,v in ipairs(hu_list or {}) do
        local item = {flag = v.flag,num = v.num}
        table.insert(cards,item)
    end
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
                self:UpdateCardItem(ele,data)
            end
            if not use_anim then
                elemsBinder.layout.sizeDelta = Vector3.New(40 * (#cards + 1) + 10,75,0)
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
                self:UpdateCardItem(ele,data)
            end

            local offset = 0
            if max_count > 4 then
                offset  = 1
            end
            if not use_anim then
                elemsBinder.layout.sizeDelta = Vector3.New(40 * (max_count + offset) + 10,75,0)
            end
        end
    else
        self.go:SetActive(false)
    end
end


function M:HasShowData()
    return #self.hu_list>0
end

function M:UpdateCardItem(elemsBinder, data)
    local elemsBinder = elemsBinder
    if GameHelper.IsBaiBan(data.flag) then
        elemsBinder.flag.gameObject:SetActive(false)
    else
        elemsBinder.flag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_"..self.card_face_id
        elemsBinder.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(data.flag))
    end
    elemsBinder.numIdx.text = data.num
end

function M:OnClickMore()
    self.is_expand = not self.is_expand
    local elemsBinder = self.elemsBinder
    elemsBinder.icon:SetActive(not self.is_expand)
    elemsBinder.icon2:SetActive(self.is_expand)
    self:Refresh(self.hu_list,true)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
end


function M:UpdateLanguage()
   local elemsBinder = self.elemsBinder
   elemsBinder.huTxt.text = i18NStr.Fury_Waves_Match_Ron_Display
end

function M:Destroy()


end

return M