--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/31 11:58:14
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
local M = class(UIViewBase)

local InitVector = Vector3.New(1, 1, 1)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.btnBinder = {}
    for i,go in pairs(self.uiElemsBinder.clickBtnList) do
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        self.btnBinder[i] = elemsBinder
    end

    ---@type EXTeamPageData
    self.eXTeamPageData = nil
    ---@type EXTeamUserData
    self.userData = nil
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow(returnType)
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.levelLayoutGo:SetActive(false)
    self.starActivityModel:eXTeamPage()
    self:PlayActMusic()
    if returnType then
        --返回牌谱的，打开决胜大会，然后牌谱界面
        if returnType == 1 then
            UIHelper.ShowView(UIViewDef.StarActivityMainMeeting,3)
        elseif returnType == 2 then
            UIHelper.ShowView(UIViewDef.StarActivityMainMeeting,2)
        elseif returnType == 3 then
            UIHelper.ShowView(UIViewDef.StarActivityMainMeeting)
        end
    end
end

function M:PlayActMusic()
    local bg_name = "bg_flhs"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.expBtn, self.OnClickExpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rankBtn, self.OnClickRankBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.matchBtn, self.OnClickMatchBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardBtn, self.OnClickRewardBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rankClickGo, self.OnClickDuanRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.raceBtn, self.OnClickRaceBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelpBtn)

    Event.AddSelfListener(self, NetEvt.eXTeamPage, self.eXTeamPage)
    Event.AddSelfListener(self, NetEvt.eXTeamDailyAward, self.eXTeamDailyAward)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, InternalEvt.starActivityMainPlayAnimator, self.OnPlayEnterAnimator)

    for btnIndex,go in pairs(uiElemsBinder.clickBtnList) do
        UITools.AddSelfPointHandle(self, go, self.OnPointEventTaskBtnDown,btnIndex)
        UITools.AddSelfOnPointerEnterHandle(self, go, self.OnPointerEnter,btnIndex)
        UITools.AddSelfOnPointerExitHandle(self, go, self.OnPointerExit,btnIndex)
    end

   -- UITools.AddSelfLongPressHandle(self, self.uiElemsBinder.leftDownBtn.gameObject, self.OnLongPressLeftDown)
end

function M:OnPlayEnterAnimator()
    self.uiElemsBinder.animator:Play("StarActivityPanel",0,0)
end

---@param data EXTeamPageData
function M:eXTeamPage(data,req_data)
    ---@type EXTeamPageData
    self.eXTeamPageData = self.starActivityModel:GetEXTeamPageData()
    self.userData = self.eXTeamPageData.user
    self:RefershView()
end

---@param data AwardData[]
function M:eXTeamDailyAward(data,req_data)
    local data = self.starActivityModel:GetEXTeamPageData()
    data.dailyAwardRed = false
    self.uiElemsBinder.rewardBtn:SetActive(false)
    self.eXTeamPageData = data
end

function M:RefershView()
    self.uiElemsBinder.levelLayoutGo:SetActive(true)
    self.uiElemsBinder.nameImg.sprite = LocalizationUtil.GetLanSprite(self.starActivityModel:GetZiImgPath(self.userData.title), "StarActivity", self.uiResLoaderCmptCache)
    self.uiElemsBinder.nameImg:SetNativeSize()
    self.uiElemsBinder.rankImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", self.starActivityModel:GetLevelImgStrByTitle(self.userData.title))
    self.uiElemsBinder.stageProgressTxt.text = self.userData.exp .. "/" .. self.userData.levelExp
    self.uiElemsBinder.exLvText.text = "Lv." .. self.userData.level
    local precent = self.userData.exp / self.userData.levelExp
    self.uiElemsBinder.stageProgress.fillAmount = precent
    self:OnExpNumChange()
    if self.eXTeamPageData.dailyAwardRed then
        self.uiElemsBinder.rewardBtn:SetActive(true)
    else
        self.uiElemsBinder.rewardBtn:SetActive(false)
    end
    if self.eXTeamPageData.taskRed then
        self.uiElemsBinder.taskBtnReddot:SetActive(true)
    else
        self.uiElemsBinder.taskBtnReddot:SetActive(false)
    end
    if self.eXTeamPageData.matchRed then
        self.uiElemsBinder.matchReddot:SetActive(true)
    else
        self.uiElemsBinder.matchReddot:SetActive(false)
    end
    if self.eXTeamPageData.storeRed then
        self.uiElemsBinder.shopBtnRed:SetActive(true)
    else
        self.uiElemsBinder.shopBtnRed:SetActive(false)
    end
    if self.eXTeamPageData.giftRed then
        self.uiElemsBinder.helpBtnRed:SetActive(true)
    else
        self.uiElemsBinder.helpBtnRed:SetActive(false)
    end
    if self.eXTeamPageData.guessRed then
        self.uiElemsBinder.raceBtnRed:SetActive(true)
    else
        self.uiElemsBinder.raceBtnRed:SetActive(false)
    end
    self:RefershBtnEndState()
end

function M:RefershBtnEndState()
    local isShowMask = self.starActivityModel:CheckIsActivityEnd(1,false)
    self.uiElemsBinder.taskMask:SetActive(isShowMask)
    self.uiElemsBinder.rankMask:SetActive(isShowMask)
    self.uiElemsBinder.raceMask:SetActive(isShowMask)
end

function M:OnExpNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FLHSHelp)
    self.uiElemsBinder.expText.text = FormatUtil.FormatAmout7(expTextNum)
end

function M:OnPointerEnter(eventData,btnIndex)
    if nil == self.btnBinder[btnIndex] then
        return
    end
    self.btnBinder[btnIndex].btnGo.transform.localScale = InitVector * Mathf.Lerp(1, 0.8, 0.2)
end

function M:OnPointerExit(eventData,btnIndex)
    if nil == self.btnBinder[btnIndex] then
        return
    end
    self.btnBinder[btnIndex].btnGo.transform.localScale = InitVector * Mathf.Lerp(1, 1, 0.2)
end

function M:OnPointEventTaskBtnDown(is_down,btnIndex)
    if nil == self.btnBinder[btnIndex] then
        return
    end
    if is_down then
        self.btnBinder[btnIndex].btnGo.transform.localScale = InitVector * 0.8
    else
        self.btnBinder[btnIndex].btnGo.transform.localScale = InitVector * 1
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTaskBtn()
    local isTaskEnd = self.starActivityModel:CheckIsActivityEnd(1,true)
    if isTaskEnd then
        return
    end
    CommonHelper.GameFlowLog("activity_furinkazan_tasks_click")
    UIHelper.ShowView(UIViewDef.StarActivityTask)
end

function M:OnClickRankBtn()
    local isRankEnd = self.starActivityModel:CheckIsActivityEnd(1,true)
    if isRankEnd then
        return
    end
    CommonHelper.GameFlowLog("activity_furinkazan_rankings_click")
    UIHelper.ShowView(UIViewDef.StarActivityRankMain)
end

function M:OnClickExpBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10502], pos)
end

function M:OnClickMatchBtn()
    --[[if true then
        return
    end]]
    CommonHelper.GameFlowLog("activity_furinkazan_tournament_click")
    self.uiElemsBinder.matchReddot:SetActive(false)
    UIHelper.ShowView(UIViewDef.StarActivityMainMeeting)
end

function M:OnClickHelpBtn()
    CommonHelper.GameFlowLog("activity_furinkazan_gifting")
    UIHelper.ShowView(UIViewDef.StarActivityTeam)
end

function M:OnClickRaceBtn()
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true)
    if isRaceEnd then
        return
    end
    CommonHelper.GameFlowLog("activity_furinkazan_schedule_click")
    UIHelper.ShowView(UIViewDef.StarActivityRace)
    self.uiElemsBinder.raceBtnRed:SetActive(false)
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_furinkazan_store_click")
    self.uiElemsBinder.shopBtnRed:SetActive(false)
    UIHelper.ShowView(UIViewDef.StarActivityShop)
end

function M:OnClickRewardBtn()
    CommonHelper.GameFlowLog("activity_furinkazan_daily_rewards_click")
    self.starActivityModel:eXTeamDailyAward()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickDuanRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityRule,1)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityRule,2)
end


function M:OnClose()
    GameHelper.PlayDefaultBGM()
end


--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
