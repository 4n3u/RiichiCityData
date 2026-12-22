--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/7/17 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.comeBackModel =  GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = nil
    self.count_down_timer = nil
    self.activity_data = nil
    self.activity_id = nil
    self.cur_time = 0
    self.is_sys_end = false

    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow(activity_data)

    --这里确定播什么动画

    local play_state = self.comeBackModel:GetPlayMainAimState()
    local aim = "CBMP_common_Into"
    if play_state then
        aim = "CBMP_Special_Into"
        self.comeBackModel:SetPlayAimStateDone()
    end
    self.uiElemsBinder.animRoot:Play(aim)
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    self.cur_time = activity_data.currentTime
    self.timerTable = TimerTable.new()
    self:PlayActBgMusic()
    CommonHelper.GameFlowLog("back_main_display")
    self.activityModel:activityList()
    self.comeBackModel:returnPage()
    self:RegisterRed(RedEnumDefine.RedName.ComeBackReward,self.uiElemsBinder.checkInRed)
    self:RegisterRed(RedEnumDefine.RedName.ComeBackTeam,self.uiElemsBinder.taskRed)
    self:RegisterRed(RedEnumDefine.RedName.ComeBackTeamCheck,self.uiElemsBinder.giftBagRed)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cardBtn, self.OnClickCard)
    UITools.AddSelfClickHandle(self, uiElemsBinder.giftBagBtn, self.OnClickGiftBag)
    UITools.AddSelfClickHandle(self, uiElemsBinder.checkInBtn, self.OnClickCheckIn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.surveyBtn, self.OnClickSurveyBtn)
    --网络事件
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, InternalEvt.receiveReturnSignAward, self.OnReceiveReturnSignAward)
    Event.AddSelfListener(self, InternalEvt.receiveReturnAward, self.OnReceiveReturnAward)
    Event.AddSelfListener(self, InternalEvt.returnPage, self.OnReturnPage)
    Event.AddSelfListener(self, NetEvt.cmd_cross_day_auto_login, self.OnCmdCrossDayAutoLogin)
    Event.AddSelfListener(self, InternalEvt.returnSurveySubmit, self.OnSubmitSurvey)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopCountDownTimer()
    self:ReplayBgMusic()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("back_main_out_click")
    self:Close()
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil 
    end
end

function M:OnClickGiftBag()
    self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.ComeBackTeamCheck)
    --self.uiElemsBinder.giftBagRed:SetActive(false)
    CommonHelper.GameFlowLog("back_main_buy_click")
    UIHelper.ShowView(UIViewDef.ComeBackGiftBag)
end

function M:OnClickCard()
    CommonHelper.GameFlowLog("back_main_card_click")
    UIHelper.ShowView(UIViewDef.ComeBackCard,true)
end

function M:OnClickCheckIn()
    CommonHelper.GameFlowLog("back_main_sign_click")
    UIHelper.ShowView(UIViewDef.ComeBackCheckIn)
end

function M:OnClickTask()
    CommonHelper.GameFlowLog("back_main_task_click")
    UIHelper.ShowView(UIViewDef.ComeBackTask)
end

function M:OnClickSurveyBtn()
    CommonHelper.GameFlowLog("back_main_survey_click")

    local survey_data = self.comeBackModel:GetSurveyData()
    if survey_data.surveyStatus == 0 then
        CommonHelper.ShowTips(i18NStr.returning_qusetions_2)
        return
    end

    local data = {
        is_finish = survey_data.surveyStatus == 2,
        award = survey_data.surveyAwards,
        returnAt = self.comeBackModel.main_page_data.returnAt,
    }
    UIHelper.ShowView(UIViewDef.ComeBackSurvey, data)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ComeBackTip)
end

function M:ReplayBgMusic()
    GameHelper.PlayDefaultBGM()

end

function M:PlayActBgMusic()
   local bg_name = "bgm_activity_room"
   if not SoundManager.IsPlayActBgMusic(bg_name) then
       SoundManager.PlayWithPath(EResType.Audios_comeback, bg_name, SoundType.back, true)
   end  
end

function M:GetCurTime()
    return self.cur_time
end

------------------------------------------------------
function M:StartCountDown()
    self:StopCountDownTimer()
    local aim_act = self.activityModel:GetAimActivity(self.activity_id)
    self.cur_time = aim_act.currentTime
    local less_time1 = aim_act.receiveEndTime - self.cur_time
    local str1 = self:RefreshTimeStr(less_time1)
    self.uiElemsBinder.timeEnd.text = str1
    self.count_down_timer = self.timerTable:Append(function()
        self.cur_time = self.cur_time + 1
        local less_time = aim_act.receiveEndTime - self.cur_time
        local str = self:RefreshTimeStr(less_time)
        self.uiElemsBinder.timeEnd.text = str
        if self.cur_time >= aim_act.receiveEndTime + 2 then
            self.is_sys_end = true
            self:StopCountDownTimer()
            self:ShowSysEndNotice()

        end
    end,1,-1)
end

function M:RefreshTimeStr(less_time)

    local d,h,m = DateUtil.GetTimeStep(less_time)
    local str = ""
    if d > 0 then
        str = string.format(i18NStr.TIME_LEFT_D_H,d,h)
    elseif h > 0 then
        str =  string.format(i18NStr.TIME_LEFT_H_M,h,m)
    elseif m > 0 then
        str =  string.format(i18NStr.TIME_LEFT_M,m)
    else
        str =  string.format(i18NStr.TIME_LEFT_M,1)
    end
    return str
end

function M:ShowSysEndNotice()
    self.comeBackModel:SetIsEnd(true)
    if UIHelper.IsViewShow(UIViewDef.ComeBackCard) then
        UIHelper.HideView(UIViewDef.ComeBackCard)
    end
    if UIHelper.IsViewShow(UIViewDef.ComeBackTask) then
       UIHelper.HideView(UIViewDef.ComeBackTask)
    end

    if UIHelper.IsViewShow(UIViewDef.StoryInterpretation) then
        UIHelper.HideView(UIViewDef.StoryInterpretation)
    end

    if UIHelper.IsViewShow(UIViewDef.ComeBackCheckIn) then
       UIHelper.HideView(UIViewDef.ComeBackCheckIn)
    end

    if UIHelper.IsViewShow(UIViewDef.ComeBackGiftBag) then
        UIHelper.HideView(UIViewDef.ComeBackGiftBag)
    end

    if UIHelper.IsViewShow(UIViewDef.ComeBackGiftBagInfo) then
        UIHelper.HideView(UIViewDef.ComeBackGiftBagInfo)
    end

    if UIHelper.IsViewShow(UIViewDef.PcPay) then
        UIHelper.HideView(UIViewDef.PcPay)
    end

    CommonHelper.ShowTips(i18NStr.system_end)
    self:Close()
end

------------------------------------------------------
function M:OnReturnPage(data,req_data)
    local main_data = self.comeBackModel:GetMainPageData()
    if main_data == nil then
        return 
    end
    --[[local red_point_data = self.comeBackModel:GetRedPointData()
    --刷红点
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskRed:SetActive(red_point_data.taskRed)
    uiElemsBinder.cardRed:SetActive(false)
    uiElemsBinder.giftBagRed:SetActive(red_point_data.storeRed)
    uiElemsBinder.checkInRed:SetActive(red_point_data.signRed)
    uiElemsBinder.surveyRed:SetActive(red_point_data.surveyRed)]]
    local uiElemsBinder = self.uiElemsBinder
    local survey_data = self.comeBackModel:GetSurveyData()
    uiElemsBinder.surveyAwardTips.gameObject:SetActive(survey_data.surveyStatus ~= 2)

    local animName = survey_data.surveyStatus == 1 and "SurveyAwardTips" or "SurveyAwardTips_None"
    uiElemsBinder.surveyAwardTips:Play(animName)

    local surveyIsActive = survey_data.surveyStatus ~= 0
    uiElemsBinder.surveyBtnBg:SetActive(surveyIsActive)
    uiElemsBinder.surveyBtnGrayBg:SetActive(not surveyIsActive)
end

function M:OnSubmitSurvey(data, req_data)
    self.comeBackModel:returnPage()
end

function M:OnActivityList()
    local data = self.activityModel:GetAimActivity(self.activity_id)
    if data then
        self.activity_data = data
        self:StartCountDown()
    else
        self:ShowSysEndNotice()
    end
end

function M:OnCmdCrossDayAutoLogin()
    --跨天
    self.comeBackModel:returnPage()
end

function M:OnReceiveReturnSignAward()
    local uiElemsBinder = self.uiElemsBinder
    local check_red = false
    --uiElemsBinder.checkInRed:SetActive(check_red)
end

function M:OnReceiveReturnAward()
    local uiElemsBinder = self.uiElemsBinder
    local task_red = false
    --uiElemsBinder.taskRed:SetActive(task_red)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.endTxt.text = i18NStr.back_tips_time
    uiElemsBinder.taskName.text = i18NStr.back_title_task
    uiElemsBinder.cardName.text = i18NStr.back_title_card
    uiElemsBinder.giftBagName.text = i18NStr.back_title_gift
    uiElemsBinder.checkInName.text = i18NStr.back_title_check
    uiElemsBinder.surveyName.text = i18NStr.returning_qusetions_1
    uiElemsBinder.surveyGrayName.text = i18NStr.returning_qusetions_1
end

return M
