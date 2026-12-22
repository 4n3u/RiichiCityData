--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/5 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cardGo               = uiElemsBinder.card
    self.spaceGo              = uiElemsBinder.space
    self.container            = uiElemsBinder.cardsLayout
    self.tags                 = {}
    for k,go in pairs(uiElemsBinder.tags or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tags,ele)
    end
    self.card_list            = {}
    self.space_list           = {}
end

function M:OnShow(cfg)
    self:RefreshDisplay(cfg)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
end

function M:RefreshDisplay(cfg)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..cfg.id]
    uiElemsBinder.desc.text = i18NStr[cfg.desc]
    if cfg.image ~= "" then
        uiElemsBinder.poster.gameObject:SetActive(true)
        local sprite = LocalizationUtil.GetLanSprite(cfg.image,"MahjongStudyAnalyze", self.uiResLoaderCmptCache)
        uiElemsBinder.poster.sprite = sprite
        uiElemsBinder.poster:SetNativeSize()
    else
        self:SetCardsShow(cfg.cards)
        uiElemsBinder.poster.gameObject:SetActive(false)
    end

    self:RefreshLimitTag(cfg)
end

function M:SetCardsShow(cards_str)
    
    local card_idx = 0
    local length = #cards_str
    for i = 1, length, 2 do
       local str = string.sub(cards_str, i, i+1)
       if str == "[]" then
           --显示空格
           self:GetOrCreateCardSpace()
       elseif str == "??" then
           --显示牌背
           local go = self:GetOrCreateCard()
           local cardBinder = CommonHelper.GetUIElemBinder(go)
           local card_bg_res = "back_" .. 14001
           local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
           cardBinder.cardBg.sprite = cardBg
           cardBinder.cardFlag.gameObject:SetActive(false)
           card_idx = card_idx + 1
       else
           --显示牌
           local go = self:GetOrCreateCard()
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
           card_idx = card_idx + 1
       end
    end

    local uiElemsBinder = self.uiElemsBinder
    if card_idx > 14 then
        uiElemsBinder.cardsLayout.localScale = Vector3.New(0.8,0.8,0.8)
    end
end


function M:RefreshLimitTag(cfg)

    local tag1 = self.tags[1]
    if cfg.fan_num then
        tag1.go:SetActive(true)
        local tag_name = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,cfg.fan_num)
        if cfg.fan_num >= 26 then
            tag_name = i18NStr.ai_study_mahjong_learning_explanation_fan_26
        elseif cfg.fan_num >= 13 then
            tag_name = i18NStr.ai_study_mahjong_learning_explanation_fan_13
        end
        tag1.tagName.text = tag_name
    end

    local tag2 = self.tags[2]
    if cfg.men_qing == 1 then
        tag2.go:SetActive(true)
        tag2.tagName.text = i18NStr.ai_study_mahjong_learning_explanation_fan_closedonly
    else
        tag2.go:SetActive(false)
    end
    
    local tag3 = self.tags[3]
    if cfg.shi_xia == 1 then
        tag3.go:SetActive(true)
        tag3.tagName.text = i18NStr.ai_study_mahjong_learning_explanation_fan_shixia
    else
        tag3.go:SetActive(false)
    end

end

function M:GetOrCreateCard()
    local aim_go = FunctionUtil.newObject(self.cardGo, self.container)
    table.insert(self.card_list,aim_go)
   return aim_go
end

function M:GetOrCreateCardSpace()
   local aim_go = FunctionUtil.newObject(self.spaceGo, self.container)
   table.insert(self.space_list,aim_go)
   return aim_go
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
