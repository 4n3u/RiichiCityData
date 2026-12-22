local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.cardGo = elemsBinder.cardItem
end

function M:SetData(idx,data)

    local elemsBinder = self.elemsBinder
    elemsBinder.headerName.text = string.format(i18NStr.ai_study_efficiency_practice_rightanswer,data.question.diffTing)
    local answerChoice = data.question.answerChoice
    for k,flag in pairs(answerChoice or {}) do
        local go = self:GetCardGo(elemsBinder.tingCardLayout)
        local ele = self:SetCard(go,flag)
        go.transform.localScale = Vector3.New(0.6,0.6,0.6)
        ele.countBg:SetActive(false)
    end

    local f_list = data.question.discards
    for k,v in pairs(f_list or {}) do
        local go = self:GetItemGo()
        self:FillItemContent(go,v)
    end
end

function M:FillItemContent(go,data)
    --填充数据进去
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.name1.text = i18NStr.ai_study_efficiency_calculator_discard
    ele.name2.text = i18NStr.ai_study_efficiency_calculator_effectivetiles_sum
    ele.name3.text = i18NStr.ai_study_efficiency_calculator_effectivetiles_type
    ele.val1.text = data.jingNum
    ele.val2.text = data.jingKind

    local cardBinder = ele.cardItem
    local cardOutEle = self:SetCard(ele.cardItem,data.outCard)
    cardOutEle.countBg:SetActive(false)

    local card_list = {}
    for flag,num in pairs(data.jingCard or {}) do          
        local item = {flag = tonumber(flag),num = num,indexOfSet = 1}
        table.insert(card_list,item)
    end

    GameHelper.SortCards(card_list)

    for _,item in pairs(card_list or {}) do
        local go = self:GetCardGo(ele.content)
        local cardEle = self:SetCard(go,item.flag)
        cardEle.count.text = item.num
    end
end

function M:SetCard(go,flag)
    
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
    return cardBinder    
end

function M:GetItemGo()
    local elemsBinder = self.elemsBinder
    local go = FunctionUtil.newObject(elemsBinder.item, elemsBinder.content)
    return go
end

function M:GetCardGo(container)
    local elemsBinder = self.elemsBinder
    local go = FunctionUtil.newObject(self.cardGo, container)
    return go
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.subName.text = i18NStr.ai_study_efficiency_calculator_analysis
end


return M

