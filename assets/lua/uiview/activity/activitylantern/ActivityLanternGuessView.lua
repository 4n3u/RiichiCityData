--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityLanterngGuessViewBinder
---@field lanternGuessPanel UnityEngine.GameObject
---@field lanternGroupPanel UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject

function M:OnBindVariable()
    ---@type ActivityLanternViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---猜灯谜活动
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.preBtn, self.OnClickPreBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.backBtn, self.OnClickBackBtn)
    self.leftLanternBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.leftLantern)
    self.rightLanternBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rightLantern)
    self.quizItemBinders = {}
    for i,questionItem in pairs(self.uiElemsBinder.questionItemList) do
        self.quizItemBinders[i] = CommonHelper.GetUIElemBinder(questionItem)
        UITools.AddSelfClickHandle(self, self.quizItemBinders[i].normalBg, self.OnClickQuizItemBinder,i)
    end
    self.curQuizIndex = 1 --当前浏览的题目Index 回顾题目时用
    ---@type ActivityLanternModel
    self.activityLanternModel = GameModules.ModelMgr:GetModel(EModelType.ActivityLanternModel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.timerUpdateTable = TimerTable.new()
    self.curQuizIndex = 1
    self.activityLanternModel:lanternQuizInfo()
end

function M:OnRefresh()
    self.activityLanternModel:lanternQuizInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, self.leftLanternBinder.lanternClick, self.OnClickLanternClick,true)
    UITools.AddSelfClickHandle(self, self.rightLanternBinder.lanternClick, self.OnClickLanternClick)

    Event.AddSelfListener(self, NetEvt.lanternQuizInfo, self.OnLanternQuizInfo)
    Event.AddSelfListener(self, NetEvt.lanternStartQuiz, self.OnLanternStartQuiz)
    Event.AddSelfListener(self, NetEvt.lanternQuizSubmit, self.OnLanternQuizSubmit)

    Event.AddSelfListener(self, InternalEvt.Return_To_Main, self.OnReturnToMain)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

---猜灯谜活动
function M:OnLanternQuizInfo()
    self:UpdateView()
end

function M:OnLanternStartQuiz(data,req_data)
    local lanternQuizActivityInfo = self.activityLanternModel:GetLanternQuizActivityInfo()
    self.curQuizId = req_data.quizId
    if req_data.isBack then
        ---@type lanternStartQuizInfo
        local lanternStartQuizData = self.activityLanternModel:GetLanternStartQuizData()
        if lanternStartQuizData.answerList and self.activityLanternModel:GetLanternStartQuizCount() > 0 then
            self.curQuizIndex = self.activityLanternModel:GetLanternStartQuizCount()
        end
    end
    self.uiElemsBinder.mainView:SetActive(false)
    self.uiElemsBinder.topicView:SetActive(true)
    local descStr = lanternQuizActivityInfo.leftAwardTimes > 0 and i18NStr.LANTERN_RIDDLES_ROUND_REWARD or ""
    self.uiElemsBinder.topicTitleText.text = descStr
    for i,v in pairs(lanternQuizActivityInfo.quizList) do
        if v.quizId == self.curQuizId then
            ---@type lanternQuizInfo
            local lanternQuizInfo = v
            local timeStr = self:TransforTimeShow(lanternQuizInfo.startSecond,lanternQuizInfo.endSecond)
            --[[local startTimeStr = self:ConvertSecondsToHoursMinutes(lanternQuizInfo.startSecond)
            local endTimeStr = self:ConvertSecondsToHoursMinutes(lanternQuizInfo.endSecond)
            if lanternQuizInfo.endSecond < lanternQuizInfo.startSecond then
                timeStr = string.format(i18NStr.LANTERN_RIDDLES_ROUND_TIME_2,startTimeStr,endTimeStr)
            else
                timeStr = string.format(i18NStr.LANTERN_RIDDLES_ROUND_TIME_1,startTimeStr,endTimeStr)
            end]]
            self.uiElemsBinder.topicTimeText.text = timeStr
            break
        end
    end
    self:RefershQuiz()
end

function M:RefershQuiz()
    ---@type lanternStartQuizInfo
    local lanternStartQuizData = self.activityLanternModel:GetLanternStartQuizData()
    self:RefershQuizConent()
    if lanternStartQuizData.answerList and self.activityLanternModel:GetLanternStartQuizCount() > 0 then
        -- 答题完成
        self.uiElemsBinder.answerTimeText.gameObject:SetActive(false)
        self.uiElemsBinder.preBtn:SetActive(true)
        self.uiElemsBinder.backBtn:SetActive(true)
        self:RefershQuizBottomBtns()
    else
        -- 进行中答题中
        self.uiElemsBinder.answerTimeText.gameObject:SetActive(true)
        self.uiElemsBinder.answerTimeText.text = string.format(i18NStr.LANTERN_RIDDLES_CORRECT_ANSWERS,lanternStartQuizData.pass)
        self.uiElemsBinder.preBtn:SetActive(false)
        self.uiElemsBinder.backBtn:SetActive(false)
    end
end

function M:RefershQuizBottomBtns()
    local quizCount = self.activityLanternModel:GetLanternStartQuizCount()
    if self.curQuizIndex == 1 then
        self.uiElemsBinder.preBtnText.text = i18NStr.LANTERN_RIDDLES_BACK_TO_EVENT
        self.uiElemsBinder.backBtnText.text = i18NStr.LANTERN_RIDDLES_NEXT_QUESTION
    elseif self.curQuizIndex > 1 and self.curQuizIndex < quizCount then
        self.uiElemsBinder.preBtnText.text = i18NStr.LANTERN_RIDDLES_PREVIOUS_QUESTION
        self.uiElemsBinder.backBtnText.text = i18NStr.LANTERN_RIDDLES_NEXT_QUESTION
    elseif self.curQuizIndex == quizCount then
        self.uiElemsBinder.preBtnText.text = i18NStr.LANTERN_RIDDLES_PREVIOUS_QUESTION
        self.uiElemsBinder.backBtnText.text = i18NStr.LANTERN_RIDDLES_BACK_TO_EVENT
    end
end

function M:RefershQuizConent(anwserIndex)
    local lanternStartQuizData = self.activityLanternModel:GetLanternStartQuizData()
    ---@type lanternQuestionAnswer
    local answerData
    if lanternStartQuizData.answerList and #lanternStartQuizData.answerList > 0 then
        ---@type lanternQuestionAnswer
        answerData = lanternStartQuizData.answerList[self.curQuizIndex]
        anwserIndex = answerData.answer
    else
        local lantern_answer_config = Configuration.lantern_answer_config[lanternStartQuizData.questionId]
        local data = {}
        data.id = lanternStartQuizData.questionId
        data.answer = lantern_answer_config.answer
        answerData = data
    end

    self.uiElemsBinder.questionDescText.text = i18NStr["LANTERN_RIDDLES_QUESTION_"..answerData.id]
    for i=1,3 do
        local quizItemBinder = self.quizItemBinders[i]
        local conentStr = string.format("LANTERN_RIDDLES_ANSWER_%s_%s",i,answerData.id)
        quizItemBinder.optionsText.text = i18NStr[conentStr]
        if anwserIndex then
            quizItemBinder.selectBg:SetActive(anwserIndex == i)
            quizItemBinder.wrongFlag:SetActive(anwserIndex == i and answerData.answer ~= anwserIndex)
            quizItemBinder.rightFlag:SetActive(answerData.answer == i)
        else
            quizItemBinder.selectBg:SetActive(false)
            quizItemBinder.wrongFlag:SetActive(false)
            quizItemBinder.rightFlag:SetActive(false)
        end
    end
end

function M:OnClickPreBtn()
    if self.curQuizIndex == 1 then
        --回到首页
        self:UpdateGuessView()
    else
        self.curQuizIndex = self.curQuizIndex - 1
        if self.curQuizIndex <= 0 then
            self.curQuizIndex = self.activityLanternModel:GetLanternStartQuizCount()
        end
        self:RefershQuiz()
    end
end

function M:OnClickBackBtn()
    local lanternStartQuizCount = self.activityLanternModel:GetLanternStartQuizCount()
    if self.curQuizIndex == lanternStartQuizCount then
        --回到首页
        self:UpdateGuessView()
    else
        self.curQuizIndex = self.curQuizIndex + 1
        if self.curQuizIndex > lanternStartQuizCount then
            self.curQuizIndex = 1
        end
        self:RefershQuiz()
    end
end

function M:OnClickQuizItemBinder(go,index)
    if self.notAllowClick then
        return
    end
    --答完题，显示准确答案，禁止点击
    local lanternStartQuizData = self.activityLanternModel:GetLanternStartQuizData()
    if lanternStartQuizData.answerList and #lanternStartQuizData.answerList > 0 then
        return
    end
    CommonHelper.GameFlowLog("lantern_fair_riddles_qa_click",nil,index,lanternStartQuizData.questionId)
    ---@type lanternQuestionAnswer
    --local answerData = lanternStartQuizData.answerList[index]
    self.notAllowClick = true
    self:RefershQuizConent(index)
    self.timerTable:Append(function()
        self.notAllowClick = false
        self.activityLanternModel:lanternQuizSubmit(self.curQuizId,lanternStartQuizData.questionId,index,lanternStartQuizData.quizDay)
    end,1,1)
end

---@param data lanternQuizSubmitInfo
function M:OnLanternQuizSubmit(data,req_data)
    if req_data.isGetReward or data.isFinish then
        self.activityLanternModel:lanternQuizInfo()
        if not req_data.isGetReward and data.isFinish then
            CommonHelper.ShowTips(i18NStr.LANTERN_RIDDLES_TOAST_2)
        end
    else
        self.activityLanternModel:lanternStartQuiz(self.curQuizId)
    end
    --[[if data.isFinish then
        self.activityLanternModel:lanternStartQuiz(self.curQuizId)
    end]]
    ---@type lanternQuizSubmitInfo
    --local lanternQuizSubmitData = self.activityLanternModel:GetLanternQuizSubmitData()
    --lanternQuizSubmitData.isRight

end

--点击提交答案发现过期了
function M:OnReturnToMain()
    CommonHelper.ShowTips(i18NStr.LANTERN_RIDDLES_TOAST_3)
    --回到首页
    self.activityLanternModel:lanternQuizInfo()
end


function M:UpdateView()
    self:UpdateGuessView()
end

function M:UpdateGuessView()
    local activityInfo = self.activityLanternModel:GetLanternQuizActivityInfo()
    if activityInfo.redPoint then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
    end
    --nextStartTime
    local remainTime,isQuizing
    for i,quizListInfo in pairs(activityInfo.quizList)  do
        if quizListInfo.state == EnumDefine.LanternQuizState.NotStart then
            remainTime = CommonHelper.GetRemainTime(quizListInfo.nextStartTime)
        end
        if quizListInfo.state == EnumDefine.LanternQuizState.Quizing then
            isQuizing = true
        end
    end
    if not isQuizing and remainTime then
        if self.timerUpdateTable then
            self.timerUpdateTable:Clear()
        end
        self.timerUpdateTable:Append(function()
            self.activityLanternModel:lanternQuizInfo()
        end,remainTime,1)
    end

   --[[ self.uiElemsBinder.lanternGuessPanel:SetActive(true)
    self.uiElemsBinder.lanternGroupPanel:SetActive(false)]]

    local quizListData1 = activityInfo.quizList[1]
    local quizListData2 = activityInfo.quizList[2]
    ---@type lanternQuizInfo
    local answeringData
    if quizListData1.state == EnumDefine.LanternQuizState.Quizing then
        answeringData = quizListData1
    elseif quizListData2.state == EnumDefine.LanternQuizState.Quizing then
        answeringData = quizListData2
    end
    local isAnswering = quizListData1.state == EnumDefine.LanternQuizState.Quizing or quizListData2.state == EnumDefine.LanternQuizState.Quizing
    if isAnswering then
        --若正在答题，那么直接进入答题
        self.uiElemsBinder.mainView:SetActive(false)
        self.uiElemsBinder.topicView:SetActive(true)
        self.activityLanternModel:lanternStartQuiz(answeringData.quizId)
    else
        self.uiElemsBinder.mainView:SetActive(true)
        self.uiElemsBinder.topicView:SetActive(false)
        --加载主界面
        local time_desc = string.format(i18NStr.ACTIVITY_IMAGE_TIME,DateUtil.FormatServerTime3(activityInfo.startTime),DateUtil.FormatServerTime3(activityInfo.endTime))
        self.uiElemsBinder.activityTimeText.text = time_desc
        self.uiElemsBinder.limitText.text = string.format(i18NStr.LANTERN_RIDDLES_DAILY_REWARD_CHANCE,activityInfo.leftAwardTimes)
        self:UpdateGuessLantern(self.leftLanternBinder,quizListData1)
        self:UpdateGuessLantern(self.rightLanternBinder,quizListData2)
    end

end

function M:TransforTimeShow(startTime,endTime)
    local startDate = DateUtil.FormatUnixTime2Date(startTime)
    local endDate = DateUtil.FormatUnixTime2Date(endTime)
    local timeStr1 =  string.format("%s/%s %s:%s",startDate.month,startDate.day,startDate.hour,startDate.minute);
    local timeStr2 =  string.format("%s/%s %s:%s",endDate.month,endDate.day,endDate.hour,endDate.minute);
    return timeStr1 .. " - " .. timeStr2
end

function M:ConvertSecondsToHoursMinutes(seconds)
    local hour = math.floor(seconds / 3600)
    local minute = math.floor((seconds % 3600) / 60)
    -- 将格式化为两位数（如 0 → "00"）
    return string.format("%02d", hour)..":"..string.format("%02d", minute)
end

function M:UpdateGuessLantern(lanternBinder,data)
    ---@type lanternQuizInfo
    local lanternQuizInfo = data
    local timeStr
    if lanternQuizInfo.state == EnumDefine.LanternQuizState.End then
        timeStr = ""
    else
        timeStr = self:TransforTimeShow(lanternQuizInfo.startSecond,lanternQuizInfo.endSecond)
    end
   --[[ local startTimeStr = self:ConvertSecondsToHoursMinutes(lanternQuizInfo.startSecond)
    local endTimeStr = self:ConvertSecondsToHoursMinutes(lanternQuizInfo.endSecond)
    local timeStr
    if lanternQuizInfo.endSecond < lanternQuizInfo.startSecond then
        timeStr = string.format(i18NStr.LANTERN_RIDDLES_TIME_1,startTimeStr,endTimeStr)
    else
        timeStr = string.format("%s - %s",startTimeStr,endTimeStr)
    end]]
    lanternBinder.lightOpenText.text = timeStr
    lanternBinder.darkOpenText.text = timeStr

    local isShowLight = lanternQuizInfo.state > EnumDefine.LanternQuizState.NotStart
    lanternBinder.lightLanternGo:SetActive(isShowLight)
    lanternBinder.darkLanternGo:SetActive(not isShowLight)
    lanternBinder.lightOnFlag:SetActive(lanternQuizInfo.state == EnumDefine.LanternQuizState.Processing or lanternQuizInfo.state == EnumDefine.LanternQuizState.Quizing)
    lanternBinder.lightCompletedFlag:SetActive(lanternQuizInfo.state == EnumDefine.LanternQuizState.QuizEnd)
    lanternBinder.lightEndedFlag:SetActive(lanternQuizInfo.state == EnumDefine.LanternQuizState.End)

    if lanternQuizInfo.state == EnumDefine.LanternQuizState.NotStart then
        local remainOpenTime = CommonHelper.GetRemainTime(lanternQuizInfo.nextStartTime)
        local date = DateUtil.Sec2HMS(remainOpenTime)
        lanternBinder.darkLanternText.text = string.format(i18NStr.LANTERN_RIDDLES_STATE_3,date.hour,date.min)
    elseif lanternQuizInfo.state == EnumDefine.LanternQuizState.Processing then

    elseif lanternQuizInfo.state == EnumDefine.LanternQuizState.Quizing then

    elseif lanternQuizInfo.state == EnumDefine.LanternQuizState.QuizEnd then

    elseif lanternQuizInfo.state == EnumDefine.LanternQuizState.End then

    end


end

function M:UpdateGroupView()
    self.uiElemsBinder.lanternGuessPanel:SetActive(false)
    self.uiElemsBinder.lanternGroupPanel:SetActive(true)



end

function M:OnClickLanternClick(go,isLeft)
    CommonHelper.GameFlowLog("lantern_fair_riddles_round_click",isLeft and 1 or 2)
    local activityInfo = self.activityLanternModel:GetLanternQuizActivityInfo()
    local lanternQuizInfo = isLeft and activityInfo.quizList[1] or activityInfo.quizList[2]
    if lanternQuizInfo.state == EnumDefine.LanternQuizState.NotStart then
        CommonHelper.ShowTips(i18NStr.LANTERN_RIDDLES_TOAST_1)
    elseif lanternQuizInfo.state == EnumDefine.LanternQuizState.Processing or lanternQuizInfo.state == EnumDefine.LanternQuizState.Quizing then
        --进入
        self.activityLanternModel:lanternStartQuiz(lanternQuizInfo.quizId)
    elseif lanternQuizInfo.state == EnumDefine.LanternQuizState.QuizEnd then
        self.curQuizIndex = 1
        self.activityLanternModel:lanternStartQuiz(lanternQuizInfo.quizId,true)
    elseif lanternQuizInfo.state == EnumDefine.LanternQuizState.End then
        CommonHelper.ShowTips(i18NStr.LANTERN_RIDDLES_EVENT_END)
    end
end


function M:OnClickClose()
    self:Close()
end

function M:OnClickTips()
    --UIHelper.ShowView(UIViewDef.AnnualSummerRule)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.timerUpdateTable then
        self.timerUpdateTable:Clear()
        self.timerUpdateTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
