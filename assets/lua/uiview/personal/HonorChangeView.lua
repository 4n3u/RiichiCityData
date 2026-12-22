--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/2/23 11:53:29
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local M = class(UIViewBase)

local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(1, 1, 1),
}
local cache_vec3 = Vector3.New(0, 0, 0)

---@class HonorEditorType
local HonorEditorType = {}
HonorEditorType.CenterBigCard = 1 --最近大牌
HonorEditorType.Customization = 2 --自定义


function M:ctor()
end

function M:OnInit(viewGo)
    ---@type HonorEditorType 当前选中的标签
    self.curSelectTab = nil
    ---@type number 自定义牌局选项Index
    self.customizationIndex = nil
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type HighLightHu
    self.curHighLightHuData = nil
    ---@type HighLightHu[]
    self.userHighLightHuList = nil
    ---@type number
    self.userHightLightHuSelectIndex = 1
    ---@type HighLightHu
    self.curUserHightLightHuData = nil
    ---@type HighLightHu
    self.curCusUserHightLightHuData = nil
    ---@type number
    self.userHighLightHuListCount = nil

    self.cache_hand_cards = nil
    self.using_hand_cards = nil
    self.using_hand_space = nil
    self.cache_hand_space = nil
    self.editorToggle = MultiToggleComp.new(self.uiElemsBinder.tapList, 1, tab_clolors, self.OnEditorTypeChange, self)
end

function M:OnShow()
    self.curSelectTab = HonorEditorType.CenterBigCard
    self.editorToggle:SetSelect(self.curSelectTab)
    self:OnEditorTypeChange(self.curSelectTab)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.okbtn,self.OnClickOkBtn)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.canclebtn,self.OnClickCancleBtn)

    UITools.AddSelfButtonClick(self,self.uiElemsBinder.winRaceUpBtn,self.OnWinRaceUpBtnClick)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.cardNumUpBtn,self.OnCardNumUpBtnClick)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.winRaceRightBtn,self.OnWinRaceRightBtnClick)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.winRaceLeftBtn,self.OnWinRaceLeftBtnClick)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.copyRaceBtn,self.OnCopyRaceBtnClick)
    Event.AddSelfListener(self, NetEvt.getPaipuUserGames, self.OnGetPaipuUserGames)
    Event.AddSelfListener(self, NetEvt.getSystemHighLightHu, self.OnGetSystemHighLightHu)
--
    --Event.AddSelfListener(self, NetEvt.getPaipuUserGames, self.OnGetPaipuUserGames) winRaceUpBtn winRaceLeftBtn winRaceRightBtn cardNumUpBtn
end

function M:OnGetSystemHighLightHu(highLightHuData)
    self.curUserHightLightHuData = highLightHuData
    self:OnEditorTypeChange(self.curSelectTab)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cache_hand_cards = nil
    self.using_hand_cards = nil
    self.using_hand_space = nil
    self.cache_hand_space = nil
    self.curHighLightHuData = nil
    self.userHighLightHuList = nil
end

--界面销毁
function M:OnDestroy()
end

--region 事件方法
function M:OnCardNumUpBtnClick()
    self:SendUpdateInfo(self.uiElemsBinder.cardNumInputField.text)
end

function M:OnWinRaceUpBtnClick()
    self:UpdateCustomizationInfo()
end

function M:OnWinRaceRightBtnClick()
    if not self.userHighLightHuListCount or self.userHighLightHuListCount <= 0 then
        return
    end
    self.userHightLightHuSelectIndex = self.userHightLightHuSelectIndex + 1
    if self.userHightLightHuSelectIndex > self.userHighLightHuListCount then
        self.userHightLightHuSelectIndex = 1
    end
    self.curCusUserHightLightHuData = self.userHighLightHuList[self.userHightLightHuSelectIndex]
    self:UpdateCardText()
end

function M:OnCopyRaceBtnClick()
    local paipuId = self.uiElemsBinder.curChooseText.text
    csharp.NativeBridge.CopyTextToClipboard(paipuId)
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
end

function M:OnWinRaceLeftBtnClick()
    if not self.userHighLightHuListCount or self.userHighLightHuListCount <= 0 then
        return
    end
    self.userHightLightHuSelectIndex = self.userHightLightHuSelectIndex - 1
    if self.userHightLightHuSelectIndex <= 0 then
        self.userHightLightHuSelectIndex = self.userHighLightHuListCount
    end
    self.curCusUserHightLightHuData = self.userHighLightHuList[self.userHightLightHuSelectIndex]
    self:UpdateCardText()
end

---牌谱提交回调
function M:OnGetPaipuUserGames(data,req_data)
    if data.code and data.code > 0 then
--[[        if data.code == 11 then
            CommonHelper.ShowTips(i18NStr.PERSONAL_RENEWAL_EDIT_HIGHLIGHT_ERROR1)
        else
            CommonHelper.ShowTips(i18NStr.PERSONAL_RENEWAL_EDIT_HIGHLIGHT_ERROR2)
        end]]
        return
    end
    self.userHighLightHuList = data.list
    self.userHighLightHuListCount = #self.userHighLightHuList
    if self.userHighLightHuListCount <= 0 then
        self:ShowPaipu(false)
        self.uiElemsBinder.winRaceName.text = ""
        CommonHelper.ShowTips(i18NStr.PERSONAL_RENEWAL_EDIT_HIGHLIGHT_ERROR2)
    else
        self.userHightLightHuSelectIndex = 1
        self.curCusUserHightLightHuData = self.userHighLightHuList[self.userHightLightHuSelectIndex]
        self:UpdateCustomizationInfo(self.curCusUserHightLightHuData)
    end

    log("the back data is %s",TableUtil.ToString(data))
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOkBtn()
    self:Close()
    if self.curSelectTab == HonorEditorType.Customization then
        if self.curCusUserHightLightHuData and self.curCusUserHightLightHuData.handId ~= ""  then
            self:SendSaveInfo(self.curCusUserHightLightHuData.handId,self.curCusUserHightLightHuData,true)
        end
    elseif self.curSelectTab == HonorEditorType.CenterBigCard then
        if self.curUserHightLightHuData and self.curUserHightLightHuData.handId ~= "" then
            self:SendSaveInfo(self.curUserHightLightHuData.handId,self.curUserHightLightHuData,false)
        end
    end
end

function M:OnClickCancleBtn()
    self:Close()
end

function M:OnEditorTypeChange(idx)
    self.curSelectTab = idx
    self.uiElemsBinder.recentShow:SetActive(idx == HonorEditorType.CenterBigCard)
    self.uiElemsBinder.customizationShow:SetActive(idx == HonorEditorType.Customization)
    if idx == HonorEditorType.CenterBigCard then
        if self.curUserHightLightHuData then
            self:UpdateCenterBigInfo()
        else
            self:SendUpdateCenterInfo()
        end
    elseif idx == HonorEditorType.Customization then
        if self.curCusUserHightLightHuData and self.curCusUserHightLightHuData.paipuId and self.curCusUserHightLightHuData.paipuId ~= "" then
            self:UpdateCustomizationInfo()
        else
            if self.curUserHightLightHuData == nil or  self.curUserHightLightHuData.paipuId == "" then
                self:UpdateCustomizationInfo()
            else
                self:SendUpdateInfo(self.curUserHightLightHuData.paipuId)
            end
        end
    end
end

--endregion

function M:UpdateCenterBigInfo(curUserHightLightHuData)
    curUserHightLightHuData = curUserHightLightHuData or self.curUserHightLightHuData
    if not curUserHightLightHuData then
        self:ShowPaipu(false)
        self.uiElemsBinder.raceText.text = ""
        self.uiElemsBinder.curChooseText.text = ""
        return
    end
    self:UpdateCardInfo(curUserHightLightHuData)

    local add_suffix = ""
    if curUserHightLightHuData.initWindSite then        
        add_suffix = string.format("@%s",curUserHightLightHuData.initWindSite)
    end
    self.uiElemsBinder.curChooseText.text = curUserHightLightHuData.paipuId..add_suffix
    local roundIdx = GameHelper.GetRoundIdx(curUserHightLightHuData.quanFeng, curUserHightLightHuData.changCi)
    if roundIdx == nil or roundIdx < 0 then
        self.uiElemsBinder.raceText.text = ""
    else
        local splitter = self:GetRaceTextSplitter()
        self.uiElemsBinder.raceText.text = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx].." "..curUserHightLightHuData.benChangShu..splitter..i18NStr.GAME_COMMON_BENCHANG
    end
end

function M:UpdateCustomizationInfo(curUserHightLightHuData)
    curUserHightLightHuData = curUserHightLightHuData or self.curCusUserHightLightHuData
    if not curUserHightLightHuData then
        self:ShowPaipu(false)
        self.uiElemsBinder.cardNumInputField.text = ""
        self.uiElemsBinder.winRaceName.text = ""
        self.uiElemsBinder.cardNumInputField.placeholder.text = i18NStr.PERSONAL_RENEWAL_EDIT_HIGHLIGHT_PAIFUURL
        return
    end
    self:UpdateCardInfo(curUserHightLightHuData)
    self.uiElemsBinder.cardNumInputField.text = curUserHightLightHuData.paipuId
    self:UpdateCardText()
end

function M:GetRaceTextSplitter()
    local splitter = nil
    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        splitter = " "
    else
        splitter = ""
    end
    return splitter
end

function M:UpdateCardText()
    local is_tw = self.curCusUserHightLightHuData.gameMode == EnumDefine.GameModeType.TaiWan or self.curCusUserHightLightHuData.gamePlay == EnumDefine.GamePlayType.TaiWanRank or self.curCusUserHightLightHuData.gamePlay == EnumDefine.GamePlayType.LeisureTaiWan
    local roundIdx = GameHelper.GetRoundIdx(self.curCusUserHightLightHuData.quanFeng, self.curCusUserHightLightHuData.changCi)
    if is_tw then
        local game_str = i18NStr["TAI_MAHJONG_GAME_START_"..roundIdx]
        local ben_str = string.format(i18NStr.TAI_MAHJONG_GAME_DEALER, self.curCusUserHightLightHuData.benChangShu)
        self.uiElemsBinder.winRaceName.text = game_str.." "..ben_str
    else
        local roundStr = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx] or "error"
        local splitter = self:GetRaceTextSplitter()
        self.uiElemsBinder.winRaceName.text = roundStr.." "..self.curCusUserHightLightHuData.benChangShu..splitter..i18NStr.GAME_COMMON_BENCHANG
    end
end


function M:ShowPaipu(isShow)
    --self.uiElemsBinder.paiShow:SetActive(isShow)
    --self.uiElemsBinder.noPaiText:SetActive(not isShow)
end

---@param highLightHuData HighLightHu
function M:UpdateCardInfo(highLightHuData)
    local uiElemsBinder = self.uiElemsBinder
    if highLightHuData == nil then
        return
    end

    for k,v in pairs(highLightHuData.fangList or {}) do
        if v == EMjFangType.fangTypeQiQiangYi or  v == EMjFangType.fangTypeBaXianGuoHai then
            highLightHuData.maxHuHandCards = {0xa1,0xa3,0xa5,0xa7,0xa9,0xab,0xad,0xaf}
            highLightHuData.maxHuFuLouList = {}
            highLightHuData.maxHuCard = -1
            break
        end
    end



    self:ShowPaipu(true)
    self.uiElemsBinder.honorText.text = self:GetPaiPuName(highLightHuData.maxHuFang,highLightHuData.fangList,highLightHuData.maxHuBashPoints,highLightHuData.isExistYiMan,highLightHuData.gamePlay,highLightHuData.gameMode)
    --手牌信息
    if self.using_hand_cards ~= nil then
        UIHelper.RecycleObj(self.cache_hand_cards, self.using_hand_cards)
        UIHelper.RecycleObj(self.cache_hand_space, self.using_hand_space)
        UIHelper.HideLeftObjByCache(self.cache_hand_cards)
        UIHelper.HideLeftObjByCache(self.cache_hand_space)
    end
    --最大胡牌手牌
    local maxHuHandCards = highLightHuData.maxHuHandCards
    local max_hu_card_num = 0
    if not FunctionUtil.IsLuaNil(maxHuHandCards) and #maxHuHandCards > 0 then
        GameHelper.SortHands(maxHuHandCards)
        --先显示手牌，然后显示附露， 在显示胡的牌，中间的加一个Space间隔
        local cardIdx = 0
        local is_skip_hu = false --自摸的时候需要去掉手牌上的hu的牌
        local is_tianhu = FunctionUtil.IsLuaNil(highLightHuData.maxHuCard) or highLightHuData.maxHuCard == 0
        local maxHuCard = highLightHuData.maxHuCard
        local hands_len = #maxHuHandCards
        for _, flag in ipairs(maxHuHandCards) do
            if is_tianhu and _ == hands_len then
                --天胡
                maxHuCard = flag
            elseif flag == highLightHuData.maxHuCard and not is_skip_hu then
                is_skip_hu = true
            else
                cardIdx = cardIdx + 1
                self:ShowHandCard(uiElemsBinder, cardIdx, flag)
                max_hu_card_num = max_hu_card_num + 1
            end
        end
        cardIdx = cardIdx + 1
        self:ShowHandCardSpace(uiElemsBinder, cardIdx)
        --附露
        local maxHuFuLouList = highLightHuData.maxHuFuLouList
        if not FunctionUtil.IsLuaNil(maxHuFuLouList)  then
            for _, fu_lou_info in ipairs(maxHuFuLouList) do
                if GameHelper.IsActionChi(fu_lou_info.actionType) then
                    GameHelper.SortHands(fu_lou_info.groupCards)
                end
                if GameHelper.IsActionGang(fu_lou_info.actionType) and #fu_lou_info.groupCards < 4 then
                    if fu_lou_info.actionType == EMjActionType.ActionBuGang then
                        if #fu_lou_info.groupCards <= 2 then
                            table.insert(fu_lou_info.groupCards, fu_lou_info.buGangPengCard)
                        end
                    end
                    table.insert(fu_lou_info.groupCards, fu_lou_info.card)
                end

                if fu_lou_info.actionType == EMjActionType.ActionPeng and #fu_lou_info.groupCards < 3 then
                    table.insert(fu_lou_info.groupCards, fu_lou_info.card)
                end
                if GameHelper.IsActionChi(fu_lou_info.actionType) and #fu_lou_info.groupCards < 3 then
                    table.insert(fu_lou_info.groupCards, fu_lou_info.card)
                    GameHelper.SortHands(fu_lou_info.groupCards)
                end
            end
            GameHelper.SortFuLouList(maxHuFuLouList)
            for _, fu_lou_info in ipairs(maxHuFuLouList) do
                --暗杠红色在中间
                if fu_lou_info.actionType == EMjActionType.ActionAnGang then
                    for __, flag in ipairs(fu_lou_info.groupCards) do
                        if GameHelper.IsChiBaoPai(flag) and (__ ~= 2 or __ ~= 3) then
                            local swap_card = fu_lou_info.groupCards[2]
                            fu_lou_info.groupCards[2] = flag
                            fu_lou_info.groupCards[__] = swap_card
                            break
                        end
                    end
                end
                for __, flag in ipairs(fu_lou_info.groupCards) do
                    cardIdx = cardIdx + 1
                    local is_cover = fu_lou_info.actionType == EMjActionType.ActionAnGang and (__ == 1 or __ == 4)
                    self:ShowHandCard(uiElemsBinder, cardIdx, flag, false, is_cover)
                    max_hu_card_num = max_hu_card_num + 1
                end
            end
        end

        cardIdx = cardIdx + 1
        self:ShowHandCardSpace(uiElemsBinder, cardIdx)
        --胡牌
        if maxHuCard > 0 then
            cardIdx = cardIdx + 1
            self:ShowHandCard(uiElemsBinder, cardIdx, maxHuCard, true)
            max_hu_card_num = max_hu_card_num + 1   
        end
    end

    --根据麻将子数量控制缩放
    local cardScale,cardAnchoredPosition
    if max_hu_card_num <= 13 then
        cardScale = 0.56
    elseif max_hu_card_num <= 14 then
        cardScale = 0.5
    elseif max_hu_card_num <= 15 then
        cardScale = 0.47
    elseif max_hu_card_num <= 16 then
        cardScale = 0.44
    elseif max_hu_card_num <= 17 then
        cardScale = 0.41
    else
        cardScale = 0.4
    end
    uiElemsBinder.handsRoot.localScale = Vector3.New(cardScale, cardScale, cardScale)
end

function M:ShowHandCard(uiElemsBinder, idx, flag, is_hu_card, is_cover)
    local cardGo, cache_tab, using_tab = UIHelper.GetChildObjByCache(uiElemsBinder.handsRoot, uiElemsBinder.cardBg, idx, self.cache_hand_cards, self.using_hand_cards)
    local elemsBinder = UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache)
    if self.cache_hand_cards == nil then
        self.cache_hand_cards = cache_tab
        self.using_hand_cards = using_tab
    end
    elemsBinder.selectBg:SetActive(is_hu_card)
    if is_hu_card then
        cardGo.transform.localScale = cache_vec3:Set(1.1, 1.1, 1.1)
    else
        cardGo.transform.localScale = cache_vec3:Set(1, 1, 1)
    end
    if is_cover then
        UIHelper.ShowCardBack(cardGo, self.uiResLoaderCmptCache)
    end
end

function M:ShowHandCardSpace(uiElemsBinder, idx)
    local cardSpace, cache_tab, using_tab = UIHelper.GetChildObjByCache(uiElemsBinder.handsRoot, uiElemsBinder.cardSpace, idx, self.cache_hand_space, self.using_hand_space)
    if self.cache_hand_space == nil then
        self.cache_hand_space = cache_tab
        self.using_hand_space = using_tab
    end
end

function M:GetPaiPuName(maxHuFang,fangList,maxHuBashPoints,isExistYiMan,gamePlay,gameMode)

    if gamePlay == EnumDefine.GamePlayType.TaiWanRank or  gamePlay == EnumDefine.GamePlayType.LeisureTaiWan  or gameMode == EnumDefine.GameModeType.TaiWan then
        return string.format(i18NStr.TAI_MAHJONG_GAME_TAI,maxHuFang)
    end

    if isExistYiMan == false and maxHuFang >= 13 then    ---特殊，累计役满
        return i18NStr.PERSONAL_RENEWAL_HANDS_15
    end
    local yimanNum = math.modf(maxHuFang / 13)

    --如果是役满，显示番名
    if yimanNum == 1 then
        if not fangList or #fangList <= 0 then
            return ""
        end
        local i18Str1 = i18NStr.PERSONAL_RENEWAL_HANDS_5..": "
        local resultStr = ""
        for i,fan_type in pairs(fangList)do
            if i == #fangList then
                resultStr = resultStr .. i18NStr["GAME_FANG_NAME_" .. fan_type]
            else
                resultStr = resultStr .. i18NStr["GAME_FANG_NAME_" .. fan_type] .. ": "
            end
        end
        return i18Str1..resultStr
        --如果是非役满，只显示XXX番
    elseif yimanNum == 0 then
        return self:GetFanName(maxHuFang,maxHuBashPoints)
    else
        return self:GetYimanFanName(yimanNum)
    end
end

function M:GetYimanFanName(num)
    if num == 2 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_10
    elseif num == 3 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_11
    elseif num == 4 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_12
    elseif num == 5 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_13
    elseif num == 6 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_14
    elseif num == 7 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_16
    elseif num == 8 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_17
    end
    return ""
end

function M:GetFanName(num,maxHuBashPoints)
    local resultStr = ""
    if num == 1 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_6 --1飜
    elseif num == 2 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_7 --2飜
    elseif num == 3 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_8 --3飜
    elseif num == 4 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_9 --4飜
    end
    if num >= 5 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_1 --滿貫
        --6-7跳满
        if num >= 6 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_2 --跳滿
        end
        --倍满
        if num >= 8 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_3 --倍滿
        end
        --三倍满
        if num >= 11 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_4 --三倍滿
        end
    else
        if maxHuBashPoints >= 2000 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_1 --滿貫
        end
    end
    return resultStr
end

function M:SendSaveInfo(handId,hightLightHudata,isCustom)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:updateCareerHighLight(handId,isCustom,hightLightHudata)
end

function M:SendUpdateInfo(paipuId)
    if not paipuId or paipuId == "" then
        return
    end
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:getPaipuUserGames(paipuId)
end

function M:SendUpdateCenterInfo()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:getSystemHighLightHu()
end


function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
