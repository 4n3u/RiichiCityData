local M  = class()

local GreyColor  = Color.New(123 / 255 ,123 / 255,123 / 255,1)
local WhiteColor = Color.New(1,1,1,1)

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.transform            = go.transform
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.is_active            = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.item_eles            = {}
    self.cardTmpGo            = nil
    self.card_bg_id           = 14001
    self.card_face_id         = 26001
    self.card_flag_set        = {}
    self.cache_card_list      = {}
    self.handCmp              = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    for k,go in pairs(elemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.item_eles,ele)
    end
    self.cardTmpGo = elemsBinder.cardGo
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder


    local wan_list  = { 
        {
            count = 4,
            flag = 0x21
        },
        {
            count = 4,
            flag = 0x22 
        },
        {
            count = 4,
            flag = 0x23 
        },
        {
            count = 4,
            flag = 0x24 
        },
        {
            count = 3,
            flag = 0x25 
        },
        {
            count = 1,
            flag = 0x125 
        },
        {
            count = 4,
            flag = 0x26 
        },
        {
            count = 4,
            flag = 0x27 
        },
        {
            count = 4,
            flag = 0x28 
        },
        {
            count = 4,
            flag = 0x29 
        },
    }

    local tong_list = {
        {
            count = 4,
            flag = 0x01
        },
        {
            count = 4,
            flag = 0x02 
        },
        {
            count = 4,
            flag = 0x03 
        },
        {
            count = 4,
            flag = 0x04 
        },
        {
            count = 3,
            flag = 0x05 
        },
        {
            count = 1,
            flag = 0x105 
        },
        {
            count = 4,
            flag = 0x06 
        },
        {
            count = 4,
            flag = 0x07 
        },
        {
            count = 4,
            flag = 0x08 
        },
        {
            count = 4,
            flag = 0x09 
        },
    }


    local suo_list  = {

        {
            count = 4,
            flag = 0x11
        },
        {
            count = 4,
            flag = 0x12 
        },
        {
            count = 4,
            flag = 0x13 
        },
        {
            count = 4,
            flag = 0x14 
        },
        {
            count = 3,
            flag = 0x15 
        },
        {
            count = 1,
            flag = 0x115 
        },
        {
            count = 4,
            flag = 0x16 
        },
        {
            count = 4,
            flag = 0x17 
        },
        {
            count = 4,
            flag = 0x18 
        },
        {
            count = 4,
            flag = 0x19 
        },
    }


    local feng_list = {
        {
            count = 4,
            flag = 0x31 
        },
        {
            count = 4,
            flag = 0x41 
        },
        {
            count = 4,
            flag = 0x51 
        },
        {
            count = 4,
            flag = 0x61 
        },

        {
            count = 4,
            flag = 0x71 
        },
        {
            count = 4,
            flag = 0x81 
        },
        {
            count = 4,
            flag = 0x91 
        }, 
    }
    self:FillCards(wan_list, self.item_eles[1].layout)
    self:FillCards(tong_list,self.item_eles[2].layout)
    self:FillCards(suo_list, self.item_eles[3].layout)
    self:FillCards(feng_list,self.item_eles[4].layout)
    
    UITools.AddSelfClickHandle(self, elemsBinder.okBtn, self.OnClickOk)
end

function M:SetHandCmp(cmp)
    self.handCmp = cmp
end

function M:DoBackCards(cards)
    for k,v in pairs(cards or {}) do
       local data = self.card_flag_set[v.flag]
       data.data.count = data.data.count + 1
       data.ele.count.text =  data.data.count
       data.ele.cardBg.color = WhiteColor
    end
end

function M:FillCards(list,contianer)
    for k, item in pairs(list or {}) do
        local go = self:GetCardGo(contianer)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.count.text = item.count
        UIHelper.ShowCardFlag(go, item.flag, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)  
        UITools.AddSelfClickHandle(self, go, self.OnClickCard,item.flag)
        self.card_flag_set[item.flag] = {data = item,ele = ele}
    end
end

function M:OnClickOk()
    local cards = self.handCmp:GetInputCards()
    if #cards <= 0 then
        CommonHelper.ShowTips(i18NStr.ai_study_efficiency_calculator_enter)
        return
    end

    if self:CheckIs3n(#cards) then
        CommonHelper.ShowTips(i18NStr.ai_study_efficiency_calculator_outofrule) 
        return
    end
    local flags = {}
    for k,v in pairs(cards or {}) do
        table.insert(flags,v.flag)
    end
    self.mahjongStudyModel:mjEffectAnalyse(flags)
end

function M:CheckIs3n(num)
    if type(num) ~= "number" then
        return false
    end
    return num % 3 == 0
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickCard(go,flag)
    
    local item = self.card_flag_set[flag]
    if item.data.count <= 0 then
        CommonHelper.ShowTips(i18NStr.ai_study_efficiency_calculator_tilemax)
        return
    end
    if self.parent:GetCurHandCardNum() >= 14 then
        return
    end
    item.data.count = item.data.count - 1
    item.ele.count.text = item.data.count
    if item.data.count <= 0 then
        item.ele.cardBg.color = GreyColor
    else
        item.ele.cardBg.color = WhiteColor
    end
    Event.Brocast(InternalEvt.mahjong_px_select,flag)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetCardGo(contianer)

    local card = self.cache_card_list[1]
    if card == nil then
        local go = FunctionUtil.newObject(self.cardTmpGo, contianer)
        return go
    else
        table.remove(self.cache_card_list,1)
    end
    return card
end

function M:Destroy()

end

function M:UpdateLanguage()

    local elemsBinder = self.elemsBinder

    local names = {

        i18NStr.ai_study_efficiency_calculator_m,
        i18NStr.ai_study_efficiency_calculator_p,
        i18NStr.ai_study_efficiency_calculator_s,
        i18NStr.ai_study_efficiency_calculator_z
    }

    for k,ele in pairs(self.item_eles or {}) do
        ele.name.text = names[k]
    end
    
    elemsBinder.okTxt.text = i18NStr.ai_study_efficiency_calculator_calculate
end

return  M