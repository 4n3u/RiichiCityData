local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.cardGo               = elemsBinder.card
    self.spaceGo              = elemsBinder.space
    self.container            = elemsBinder.content
    self.fanGo                = elemsBinder.contentGo


    self.card_list = {}
    self.space_list = {}
end

function M:InitEvent()    
    local elemsBinder = self.elemsBinder
    elemsBinder.tip.fnOnHrefClick = function(funName,paramStr)
        UIHelper.ShowView(UIViewDef.MahjongGlossary,91)
    end
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder
    local other_yis = {}

    if type(data.fangList) == "userdata" then
        data.fangList = {}
    end
    
    for k,v in pairs(data.fangList or {}) do
        local fan_id = tonumber(k)
        local cfg = Configuration.mahjong_study_fan_config[fan_id]
        local aim_go = FunctionUtil.newObject(self.fanGo, self.container)
        aim_go:SetActive(true)
        local pageBinder = CommonHelper.GetUIElemBinder(aim_go)
        pageBinder.headerName.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..cfg.id]
        pageBinder.desc.text = i18NStr[cfg.desc]
        pageBinder.tags[1]:SetActive(true)
        local tag_name = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,cfg.fan_num)
        if cfg.fan_num >= 26 then
            tag_name = i18NStr.ai_study_mahjong_learning_explanation_fan_26
        elseif cfg.fan_num >= 13 then
            tag_name = i18NStr.ai_study_mahjong_learning_explanation_fan_13
        end
        pageBinder.tagName1.text = tag_name
        
        local tag2 = pageBinder.tags[2]
        if cfg.men_qing == 1 then
            tag2:SetActive(true)
            pageBinder.tagName2.text = i18NStr.ai_study_mahjong_learning_explanation_fan_closedonly
        else
            tag2:SetActive(false)
        end

        local tag3 = pageBinder.tags[3]
        if cfg.shi_xia == 1 then
            tag3:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(tag3)
            pageBinder.tagName3.text = i18NStr.ai_study_mahjong_learning_explanation_fan_shixia
        else
            tag3:SetActive(false)
        end

        if cfg.image ~= "" then
            local sprite = LocalizationUtil.GetLanSprite(cfg.image,"MahjongStudyAnalyze", self.uiResLoaderCmptCache)
            pageBinder.poster.gameObject:SetActive(true)
            pageBinder.poster.sprite = sprite
            pageBinder.poster:SetNativeSize()
        elseif cfg.cards ~= "" then
            self:SetCardsShow(pageBinder.cardsLayout,cfg.cards)
            pageBinder.poster.gameObject:SetActive(false)
        end
    end

end

function M:OnClickContent()


end

function M:SetCardsShow(container,cards_str)
    
    local length = #cards_str
    for i = 1, length, 2 do
       local str = string.sub(cards_str, i, i+1)
       if str == "[]" then
           --显示空格
           self:GetOrCreateCardSpace(container)
       elseif str == "??" then
           --显示牌背
           local go = self:GetOrCreateCard(container)
           local cardBinder = CommonHelper.GetUIElemBinder(go)
           local card_bg_res = "back_" .. 14001
           local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
           cardBinder.cardBg.sprite = cardBg
           cardBinder.cardFlag.gameObject:SetActive(false)
       else
           --显示牌
           local go = self:GetOrCreateCard(container)
           local cardBinder = CommonHelper.GetUIElemBinder(go)
           local flag = GameHelper.ConvertSimpleNameToFlag(str)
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
end

function M:GetOrCreateCard(container)
    local aim_go = FunctionUtil.newObject(self.cardGo, container)
    table.insert(self.card_list,aim_go)
   return aim_go
end

function M:GetOrCreateCardSpace(container)
   local aim_go = FunctionUtil.newObject(self.spaceGo, container)
   table.insert(self.space_list,aim_go)
   return aim_go
end


function M:UpdateLanguage()

    local elemsBinder = self.elemsBinder
    elemsBinder.tip.text = i18NStr.ai_study_mahjong_learning_explanation_fu_divide_tips_1
    
end

return M