--璀璨天梯对决界面
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local vs1Comp = require("UIView/ResplendentLadder/Comps/ResplendentLadderMatch1VSComp")
local vs2Comp = require("UIView/ResplendentLadder/Comps/ResplendentLadderMatch2VSComp")
local vsPersonComp = require("UIView/ResplendentLadder/Comps/ResplendentLadderMatchPersonVSComp")
local M = class(UIViewBase)

local LAN_CODES = {
    [LanguageType.Japanese]           = "jp",
    [LanguageType.ChineseSimplified]  = "chs",
    [LanguageType.ChineseTraditional] = "cn",
    [LanguageType.English]            = "en",
    [LanguageType.Korean]             = "ko",
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self:BindComp()
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self:RefreshUI()
    self.resplendentLadderModel:dazzlingPkInfo()
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.scheduleButton, self.OnClickSchedule)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.historyButton, self.OnClickHistory)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.giftBtn, self.OnClickGiftBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ticketBtn, self.OnClickTicketBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.rank1Btn, self.OnClickRank1Btn)

    Event.AddSelfListener(self, NetEvt.dazzlingPkInfo, self.OnPkInfoReply)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    for index, value in ipairs(self.vs1Comps) do
        value:Close()
    end
    for index, value in ipairs(self.vs2Comps) do
        value:Close()
    end
    for index, value in ipairs(self.vsPersonComps) do
        value:Close()
    end
    self.isReqed = false
end

function M:OnDestroy()
    for index, value in ipairs(self.vs1Comps) do
        value:Destory()
    end
    for index, value in ipairs(self.vs2Comps) do
        value:Destory()
    end
    for index, value in ipairs(self.vsPersonComps) do
        value:Destory()
    end
    self.vs1Comps = nil
    self.vs2Comps = nil
    self.vsPersonComps = nil
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    for index, value in ipairs(self.vs1Comps) do
        value:UpdateLanguage()
    end
    for index, value in ipairs(self.vs2Comps) do
        value:UpdateLanguage()
    end
    for index, value in ipairs(self.vsPersonComps) do
        value:UpdateLanguage()
    end
end

function M:BindComp()
    self.vs1Comps = {}
    for i=1, #self.uiElemsBinder.stage1VSItems do
        self.vs1Comps[i] = vs1Comp.new()
        self.vs1Comps[i]:Init(self.uiElemsBinder.stage1VSItems[i], self.uiResLoaderCmptCache)
    end

    self.vs2Comps = {}
    for i=1, #self.uiElemsBinder.stage2VSItems do
        self.vs2Comps[i] = vs2Comp.new()
        self.vs2Comps[i]:Init(self.uiElemsBinder.stage2VSItems[i], self.uiResLoaderCmptCache)
    end

    self.vsPersonComps = {}
    for i=1, #self.uiElemsBinder.stagePersonVSItems do
        self.vsPersonComps[i] = vsPersonComp.new()
        self.vsPersonComps[i]:Init(self.uiElemsBinder.stagePersonVSItems[i], self.uiResLoaderCmptCache, self.resplendentLadderModel)
    end
end

function M:OnClickClose()
    self:Close()
end
--赛程
function M:OnClickSchedule()
    UIHelper.ShowView(UIViewDef.ResplendentLadderMatchSchedule)
end
--往期回顾
function M:OnClickHistory()
    UIHelper.ShowView(UIViewDef.ResplendentLadderMatchResult)
end

function M:OnClickGiftBtn()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end
    local pos = self.uiElemsBinder.giftBtn.transform.position

    if self.is_1v1Stage then
        UIHelper.ShowView(UIViewDef.RTDirectTips, string.format(i18NStr.DAZZLING_DREAMS_POPUP_INFO1, pkInfo.award.win), pos)
    elseif self.is_2v2Stage then
        UIHelper.ShowView(UIViewDef.RTDirectTips, string.format(i18NStr.DAZZLING_DREAMS_POPUP_INFO2, pkInfo.award.win, pkInfo.award.lose), pos)
    end
end

function M:OnClickTicketBtn()
    local pos = self.uiElemsBinder.ticketBtn.transform.position
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.DAZZLING_DREAMS_ALLSTAR_TIP1, pos)
end

function M:OnClickRank1Btn()
    local pos = self.uiElemsBinder.rank1Btn.transform.position
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.DAZZLING_DREAMS_SOLO_COUNT_DOWN_TIP3, pos)
end

function M:RefreshUI()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end

    local uiBinder = self.uiElemsBinder
    
    self.is_previewStage = pkInfo.stage == 0
    self.is_1v1Stage = pkInfo.stage == 1
    self.is_2v2Stage = pkInfo.stage == 2
    self.is_personStage = pkInfo.stage == 3
    self.is_endStage = pkInfo.stage == 4

    uiBinder.previewRoot:SetActive(self.is_previewStage)
    uiBinder.stage1VSRoot:SetActive(self.is_1v1Stage)
    uiBinder.stage2VSRoot:SetActive(self.is_2v2Stage)
    uiBinder.personVSRoot:SetActive(self.is_personStage)

    uiBinder.giftBtn:SetActive(self.is_1v1Stage or self.is_2v2Stage)
    uiBinder.rank1Btn:SetActive(self.is_1v1Stage)
    uiBinder.tipText.gameObject:SetActive(self.is_personStage)

    uiBinder.currencyText.text = pkInfo.coStarTicket

    if self.countDownTimer ~= nil then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
    self.countDownTimer = self.timerTable:Append(function()
        self:ShowActivityDownTime()
    end,1,-1,nil,false,true)

    if self.is_previewStage then
        local lan = LAN_CODES[LocalizationUtil.GetLanguage()] or "jp"
        local spriteName = "center_stage0_title_image_"..lan
        self.uiElemsBinder.title_preview.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ResplendentLadderMatch", spriteName)
        self.uiElemsBinder.title_preview:SetNativeSize()
    elseif self.is_1v1Stage then
        self:Show1v1Stage()
    elseif self.is_2v2Stage then
        self:Show2v2Stage()
    elseif self.is_personStage then
        self:ShowPersonStage()
    end
end

function M:Show1v1Stage()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end
    
    for i=1, math.min(#pkInfo.matches, #self.vs1Comps) do
        self.vs1Comps[i]:ShowUI(pkInfo.matches[i])
    end
    local day = pkInfo.stageDay
    local lan = LAN_CODES[LocalizationUtil.GetLanguage()] or "jp"
    local spriteName = "center_stage1_title_image_"..lan..day
    self.uiElemsBinder.title_stage1VS.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ResplendentLadderMatch", spriteName)
    self.uiElemsBinder.title_stage1VS:SetNativeSize()
end

function M:Show2v2Stage()
     local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end

    for i=1, math.min(#pkInfo.matches, #self.vs2Comps) do
        self.vs2Comps[i]:ShowUI(pkInfo.matches[i])
    end

    local day = pkInfo.stageDay
    local lan = LAN_CODES[LocalizationUtil.GetLanguage()] or "jp"
    local spriteName = "center_stage2_title_image_"..lan..day
    self.uiElemsBinder.title_stage2VS.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ResplendentLadderMatch", spriteName)
    self.uiElemsBinder.title_stage2VS:SetNativeSize()
end

function M:ShowPersonStage()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end

    local totalScore = 0
    for i=1, #pkInfo.coStarRank do
        totalScore = totalScore + pkInfo.coStarRank[i].value
    end

    for i=1, math.min(#pkInfo.coStarRank, #self.vsPersonComps) do
        self.vsPersonComps[i]:ShowUI(pkInfo.coStarRank[i], totalScore)
    end

    local lan = LAN_CODES[LocalizationUtil.GetLanguage()] or "jp"
    local spriteName = "center_stage3_title_image_"..lan
    self.uiElemsBinder.title_stagePerson.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ResplendentLadderMatch", spriteName)
    self.uiElemsBinder.title_stagePerson:SetNativeSize()
end

--倒计时
function M:ShowActivityDownTime()
    if self.is_previewStage then
         local pkInfo = self.resplendentLadderModel:GetPkInfo()
        if pkInfo == nil then
            return
        end
        local remainTime = CommonHelper.GetRemainTime(pkInfo.startTime)
        self.uiElemsBinder.time.text = i18NStr.DAZZLING_DREAMS_COUNT_DOWN_TIME_1..DateUtil.FormateLeftTime3(remainTime)
        if remainTime == 0 then
            self:ReqPkInfo()
        end
    else
        --倒计时到当前比赛日结束
        local pkInfo = self.resplendentLadderModel:GetPkInfo()
        if pkInfo == nil then
            return
        end
        local remainTime = CommonHelper.GetRemainTime(pkInfo.endTime)
        if remainTime == 0 then
            self:ReqPkInfo()
        end
        self.uiElemsBinder.time.text = i18NStr.DAZZLING_DREAMS_COUNT_DOWN_TIME_2..DateUtil.FormateLeftTime3(remainTime)
    end

end

function M:ReqPkInfo()
    if self.isReqed then
        return
    end
    self.isReqed = true
    self.resplendentLadderModel:dazzlingPkInfo()
end

function M:OnPkInfoReply()
    self:RefreshUI()
end

return M