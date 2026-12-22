local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
--血流麻将听牌
local padding = 10

function M:ctor(go,uiResLoaderCmptCache,parent,card_bg_id,card_face_id)
    self.go                   = go
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.container1           = self.elemsBinder.rtf1
    self.container2           = self.elemsBinder.rtf2
    self.container3           = self.elemsBinder.rtf3
    self.cardGo1              = self.elemsBinder.card1
    self.cardGo2              = self.elemsBinder.card2
    self.cardGo3              = self.elemsBinder.card3
    self.card_bg_id           = card_bg_id
    self.card_face_id         = card_face_id
    self.ting_list            = nil
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:SetActive(flag)
   
    self.go:SetActive(flag)
end

function M:SetTingList(ting_list)

    if #ting_list >= 34 then
        ting_list = {GameHelper.GetUni()}
    end
    
    self.ting_list = ting_list 
    if #ting_list <= 7 then
        for k,flag in pairs(ting_list or {}) do
            local go = self:CreateCardGo(self.cardGo1,self.container1)
            UIHelper.ShowCardFlag(go, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
        end
        self.container1.gameObject:SetActive(true)
        return
    end

    if #ting_list <= 16 then
        for k,flag in pairs(ting_list or {}) do
            local go = self:CreateCardGo(self.cardGo2,self.container2)
            UIHelper.ShowCardFlag(go, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
        end
        self.container2.gameObject:SetActive(true)
        return
    end

    if #ting_list > 16 then
        for k,flag in pairs(ting_list or {}) do
            local go = self:CreateCardGo(self.cardGo3,self.container3)
            UIHelper.ShowCardFlag(go, flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
        end
        self.container3.gameObject:SetActive(true)
        return
    end
end

function M:CreateCardGo(cardGo,container)
    local go = FunctionUtil.newObject(cardGo,container)
    go:SetActive(true)
    return go
end


function M:UpdateLanguage()
end

return M