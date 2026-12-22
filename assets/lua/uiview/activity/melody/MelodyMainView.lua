--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/3 11:21:05
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type MelodyModel
    self.melodyModel = GameModules.ModelMgr:GetModel(EModelType.MelodyModel)
end

function M:OnShow(activity_data)
    SoundManager.StopAudioByType(SoundType.Voice)
    self.melodyModel:SetActivityData(activity_data)
    self.melodyModel:anniversary2Interface()
    --self.timerTable = TimerTable.new()
    self:RefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.activityEndTimeTxt.text = string.format("%s: %s",i18NStr.ACTIVITY_END_TIME,DateUtil.FormatServerTime(activity_data.endTime))
    uiElemsBinder.exchangeEndTimeTxt.text = string.format("%s: %s",i18NStr.ACTIVITY_EX_TIME,DateUtil.FormatServerTime(activity_data.receiveEndTime))
    
    if not SoundManager.IsPlayActBgMusic("bgm_bang") then
        SoundManager.PlayWithPath("storyBgm", "bgm_bang", SoundType.back, true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyObj, self.OnClickCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.trainBtnObj, self.OnClickTrain)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bandProcurementObj, self.OnClickProcurement)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bandGoalObj, self.OnClickGoal)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtnObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtnObj, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.desBtnObj, self.OnClickDes)
    UITools.AddSelfClickHandle(self, uiElemsBinder.plotBtnObj, self.OnClickPlot)
    
    Event.AddSelfListener(self, InternalEvt.anniversary2Interface, self.RefreshData)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, InternalEvt.err_code_activity_end, self.OnErrCodeActivityEnd)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    GameHelper.PlayDefaultBGM()
    GameModules.ModelMgr:GetModel(EModelType.Activity):activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:OnErrCodeActivityEnd(req_data)
    if req_data and req_data.activityId == self.melodyModel:GetActivityData().activityId then
        self:Close()
        UIHelper.HideView(UIViewDef.MelodyTask)
        UIHelper.HideView(UIViewDef.MelodyPurchase)
        UIHelper.HideView(UIViewDef.Activity)
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
    end
end

function M:RefreshCurrency()
    local currencyNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.MelodyNote)
    self.uiElemsBinder.currencyTxt.text = currencyNum
end

function M:RefreshData(ret_data)
    self.data = ret_data.data
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.goalRedPointObj:SetActive(self.data.isTaskRed)
    uiElemsBinder.purchaseRedPointObj:SetActive(self.data.isStopRed)
    uiElemsBinder.musicRedPointObj:SetActive(self.data.isMusicGame)
    uiElemsBinder.gradeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Melody", "score_lvl_"..self.data.currentStage)
    uiElemsBinder.gradeImg:SetNativeSize()
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.MelodyNote], pos)
end

function M:OnClickTrain()
    UIHelper.ShowView(UIViewDef.MusicGameRewardProgress)
    CommonHelper.GameFlowLog("activity_2anniv_home_btn_mg_click")
end

function M:OnClickProcurement()
    UIHelper.ShowView(UIViewDef.MelodyPurchase)
    CommonHelper.GameFlowLog("activity_2anniv_home_btn_shop_click")
end

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("activity_2anniv_home_btn_back_click")
end

function M:OnClickGoal()
    UIHelper.ShowView(UIViewDef.MelodyTask)
    CommonHelper.GameFlowLog("activity_2anniv_home_btn_task_click")
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.MelodyRule, 1)
    CommonHelper.GameFlowLog("activity_2anniv_home_btn_rule_click")
end

function M:OnClickDes()
    UIHelper.ShowView(UIViewDef.MelodyHelp)
    CommonHelper.GameFlowLog("activity_2anniv_home_btn_info_click")
end

function M:OnClickPlot()
    UIHelper.ShowView(UIViewDef.MelodyReviewPlot, self.data.currentStage)
    CommonHelper.GameFlowLog("activity_2anniv_home_btn_story_click")
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
