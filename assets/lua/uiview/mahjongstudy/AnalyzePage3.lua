local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:SetData(data)

    local elemsBinder = self.elemsBinder
    local container = elemsBinder.contentBg
    self.cardGo = elemsBinder.card
    self.smallCardGo = elemsBinder.smallCard
    self.spaceGo =  elemsBinder.spaceGo
    self.splitGo = elemsBinder.splitItem
    self.tingGo = elemsBinder.tingNode
    self.cardMiniGo = elemsBinder.cardMini
    
    local tingEle = CommonHelper.GetUIElemBinder(self.tingGo)
    tingEle.tingTxt.text = i18NStr.ai_study_mahjong_learning_explanation_division_2
    
    --手牌
    local xing_name = i18NStr.ai_study_mahjong_learning_explanation_tpye_normal

    if data.huType == 1 then
        xing_name = i18NStr.ai_study_mahjong_learning_explanation_type_kokushi
    end
    
    if  data.huType == 2 then
        xing_name = i18NStr.ai_study_mahjong_learning_explanation_type_chiitoi
    end

    elemsBinder.headerName.text = string.format(i18NStr.ai_study_mahjong_learning_explanation_tenpai,xing_name)
    local hand_cards = data.questionContent
    for k,list in pairs(hand_cards or {}) do
        for _,flag in pairs(list or {}) do
            local go = self:GetCardGo(container)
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
    end

    -- --二杯口
    -- local has_ebk = data.isHintErBeiKou
    -- if has_ebk then
    --     elemsBinder.ebkDesc.gameObject:SetActive(true)
    --     elemsBinder.ebkDesc.text = i18NStr.ai_study_mahjong_learning_explanation_ryanpeikou
    -- else
    --     elemsBinder.ebkDesc.gameObject:SetActive(false)
    --     elemsBinder.ebkDesc.text = ""
    -- end

    --听牌
    local tingCards = data.tingCards
    local container2 = elemsBinder.tingCardLayout
    for i = 1,#tingCards do
        local go = self:GetSmallCardGo(container2)
        local cardBinder = CommonHelper.GetUIElemBinder(go)
        local flag = tingCards[i]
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

    --听牌拆解
    
    if type(data.tingHandSplit) == "userdata" then
        data.tingHandSplit = {}
    end

    for k,v in pairs(data.tingHandSplit or {}) do
        for _,item in pairs(v or {}) do
            if type(item) == "userdata" then
                v[_] = {}
            end
        end
    end


    if data.tingHandSplit and  #data.tingHandSplit > 0 then
        local container5 = elemsBinder.content5
        container5.gameObject:SetActive(true)

        local splits = {}
        for k,v in pairs(data.tingHandSplit or {}) do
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
        
        for k,list in pairs(splits or {}) do
            local splite_go = self:GetSpliteGo(container5)
            local ele = CommonHelper.GetUIElemBinder(splite_go)
            for _,item in ipairs(list or {}) do
                if item.ting then
                    local go = self:GetTingGo(ele.content)
                    if LocalizationUtil.GetLanguage() == LanguageType.English then
                        local child = go.transform:GetChild(0)
                        if child then
                            child.localRotation =  Quaternion.Euler(0, 0, 90)
                        end
                    end
                else
                    local flag = item.flag
                    local go = self:GetMiniCardGo(ele.content)
                    local cardBinder = CommonHelper.GetUIElemBinder(go)
                    if GameHelper.IsBaiBan(flag) then
                        cardBinder.cardFlag.gameObject:SetActive(false)
                    else
                        cardBinder.cardFlag.gameObject:SetActive(true)
                        local path = EnumDefine.AtlasName.Cards.."/card_26001"
                        local tex  = GameHelper.GetTexNameByFlag(flag)
                        cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
                    end
                    if item.space then
                        self:GetSpaceGo(ele.content)
                    end
                end
            end
        end
    end
end

function M:GetCardGo(container)
    local aim_go = FunctionUtil.newObject(self.cardGo, container)
    return aim_go
end

function M:GetMiniCardGo(container)
    local aim_go = FunctionUtil.newObject(self.cardMiniGo, container)
    return aim_go
end


function M:GetSmallCardGo(container)
    local aim_go = FunctionUtil.newObject(self.smallCardGo, container)
    return aim_go
end

function M:GetSpaceGo(container)
    local aim_go = FunctionUtil.newObject(self.spaceGo, container)
    return aim_go
end

function M:GetSpliteGo(container)
    local aim_go = FunctionUtil.newObject(self.splitGo, container)
    return aim_go
end

function M:GetTingGo(container)
    local aim_go = FunctionUtil.newObject(self.tingGo, container)
    return aim_go
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.headerName.text = i18NStr.ai_study_mahjong_learning_explanation_pair
    elemsBinder.headerName2.text = i18NStr.ai_study_mahjong_learning_explanation_normal
    elemsBinder.headerName3.text = i18NStr.ai_study_mahjong_learning_explanation_chiitoi
    elemsBinder.headerName4.text = i18NStr.ai_study_mahjong_learning_explanation_kokushi
    elemsBinder.szName1.text = i18NStr.ai_study_mahjong_learning_explanation_normal_text1
    elemsBinder.szName2.text = i18NStr.ai_study_mahjong_learning_explanation_normal_text1
    elemsBinder.szName3.text = i18NStr.ai_study_mahjong_learning_explanation_normal_text1
    elemsBinder.kzName.text = i18NStr.ai_study_mahjong_learning_explanation_normal_text4
    elemsBinder.dzName.text = i18NStr.ai_study_mahjong_learning_explanation_normal_text5
    elemsBinder.name7.text = i18NStr.ai_study_mahjong_learning_explanation_chiitoi_text
    elemsBinder.nameg.text = i18NStr.ai_study_mahjong_learning_explanation_kokushi_text
    elemsBinder.ebkDesc.text = i18NStr.ai_study_mahjong_learning_explanation_chiitoi_tip
    elemsBinder.headerName5.text = i18NStr.ai_study_mahjong_learning_explanation_division_1
end



return M