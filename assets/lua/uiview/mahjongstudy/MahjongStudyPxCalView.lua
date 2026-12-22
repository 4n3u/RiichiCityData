--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/04/14 17:27:18
    Comment:      牌效练习
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local HandCardNode   = require "UIView/MahjongStudy/HandCardNode"
local SelectCardNode = require "UIView/MahjongStudy/SelectCardNode"
local CalResultNode  = require "UIView/MahjongStudy/CalResultNode"
local TingResultNode = require "UIView/MahjongStudy/TingResultNode"
local HeResultNode   = require "UIView/MahjongStudy/HeResultNode"
local M              = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.handCardNode         = HandCardNode.new(uiElemsBinder.handCardNode,self.uiResLoaderCmptCache,self)
    self.selectCardNode       = SelectCardNode.new(uiElemsBinder.selectCardNode,self.uiResLoaderCmptCache,self)
    self.calResultNode        = CalResultNode.new(uiElemsBinder.calResultNode,self.uiResLoaderCmptCache,self)
    self.tingResultNode       = TingResultNode.new(uiElemsBinder.tingResultNode,self.uiResLoaderCmptCache,self)
    self.selectCardNode:SetHandCmp(self.handCardNode)

end

function M:OnShow(input_info)
    local uiElemsBinder = self.uiElemsBinder
    self.handCardNode:SetActive(true)
    self.selectCardNode:SetActive(true)
    self.calResultNode:SetActive(false)
    self.tingResultNode:SetActive(false)
    if input_info then
        self.handCardNode:SetInputInfo(input_info)
        self.mahjongStudyModel:mjEffectAnalyse(input_info.cards,input_info.fuLouList)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.createTipsBtn, self.OnClickTip)
    Event.AddSelfListener(self,InternalEvt.mahjong_px_select,self.OnMahjongPxSelect)
    Event.AddSelfListener(self,InternalEvt.mahjong_px_clean,self.OnMahjongPxClean)  
    Event.AddSelfListener(self,InternalEvt.mahjong_px_anlying,self.OnMahjongPxAnlying)      
    Event.AddSelfListener(self,NetEvt.mjEffectAnalyse,self.OnMjEffectAnalyse)     
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.handCardNode:Destroy()
    self.selectCardNode:Destroy()
    self.calResultNode:Destroy()
    self.tingResultNode:Destroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTip(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.ai_study_efficiency_calculator_tips, go.transform.position)
end

--界面销毁
function M:OnDestroy()

end

function M:OnMahjongPxSelect(flag)
    self.handCardNode:PushCard(flag)
end

function M:OnMahjongPxClean(flags)
    local uiElemsBinder = self.uiElemsBinder
    self.selectCardNode:DoBackCards(flags)
    self.selectCardNode:SetActive(true)
    self.calResultNode:SetActive(false)
    self.tingResultNode:SetActive(false)
    uiElemsBinder.analyzingNode:SetActive(false)
end

function M:OnMahjongPxAnlying()
    local uiElemsBinder = self.uiElemsBinder
    self.selectCardNode:SetActive(false)
    self.calResultNode:SetActive(false)
    self.tingResultNode:SetActive(false)
    uiElemsBinder.analyzingNode:SetActive(true)
end

function M:OnMjEffectAnalyse(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.analyzingNode:SetActive(false)
    self.selectCardNode:SetActive(false)
    local is_he_pai = false
    local is_ting_card = false
    local tags = {}
    if data.diffTing > 0 then
        table.insert(tags,{name = string.format(i18NStr.ai_study_efficiency_calculator_shanten,data.diffTing)})
    end

    if data.diffTing == -1 then
        --和牌
        is_he_pai = true
        table.insert(tags,{name = i18NStr.ai_study_efficiency_calculator_win}) 
    elseif  data.diffTing == 0 then
        is_ting_card = true
        table.insert(tags,{name = i18NStr.ai_study_efficiency_calculator_tenpai}) 
    end
    local card_count = #req_data.cards
    local is_3n_2 = self:Check3nPlus2(card_count)

    if is_3n_2 then
        --未听牌
        self.calResultNode:SetActive(true)
        self.calResultNode:PushList(data.discards,true,is_ting_card,is_he_pai)
        self.calResultNode:PushTags(tags)
    else
        if is_ting_card then
            --3n+1 听牌
            self.tingResultNode:SetActive(true)
            self.tingResultNode:ReSetCacheCards()
            self.tingResultNode:PushTags(tags)
            self.tingResultNode:PushTingCards(data.tings)
            self.tingResultNode:PushTingsItems(data.tings)
        else
            -- 3n+1 未听牌
            self.calResultNode:SetActive(true)
            self.calResultNode:PushList(data.tings,false,is_ting_card,is_he_pai)
            self.calResultNode:PushTags(tags)
        end
    end
end

function M:GetCurHandCardNum()
    return self.handCardNode:GetCurHandCardNum()
end

function M:Check3nPlus2(x)
    if type(x) ~= "number" then
        return false, nil
    end
    local temp = x - 2
    if temp >= 0 and temp % 3 == 0 then
        return true, temp / 3
    end
    return false, nil
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title_txt.text = i18NStr.ai_study_efficiency_calculator
    uiElemsBinder.analyzingTxt.text = i18NStr.ai_study_efficiency_calculator_calculating
end

return M
