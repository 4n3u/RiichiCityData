--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/01 17:27:18
    Comment:      智雀学院验证
]]
local TimerTable   = require "Common/TimerTable"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local QAItemVerify = require "UIView/MahjongStudy/QAItemVerify"
local M            = class(UIViewBase)

local BtnState = {
    Disable = 0,
    Check   = 1,
    Next    = 2,
    Error   = 3,
    Empty   = 4,
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    local itemGo              = uiElemsBinder.qAItemEX
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.timerTable           = TimerTable.new()
    self.countDown            = 30
    self.countDownTimer       = nil
    self.rective_time         = 0
    self.can_req_next         = false
    self.qAItemVerify         = QAItemVerify.new(itemGo,self.uiResLoaderCmptCache,self)
    self.qAItemVerify:SetActive(false)
    self.qa_data              = nil
    self.callback             = nil
    self.objId                = nil
end


function M:OnShow(callback,type)
    local uiElemsBinder = self.uiElemsBinder
    self.qa_data = nil 
    self.callback = callback
    self.type = type
    self.mahjongStudyModel:mjCheatingGetQuestion(nil,type)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self,NetEvt.mjCheatingGetQuestion,self.OnMjCheatingGetQuestion)
    Event.AddSelfListener(self,NetEvt.mjCheatingAnswerQuestion,self.OnMjCheatingAnswerQuestion)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.mahjongStudyModel:mjPracticeHome()
end

function M:OnTimeOut()
    self.countDown = 30
    if self.can_req_next then
        self.uiElemsBinder.title.text = i18NStr.ai_study_verification_fail_1
        self.mahjongStudyModel:mjCheatingGetQuestion(nil,self.type)
    else
        UIHelper.ShowView(UIViewDef.CommonPopupConfirm,i18NStr.PROMPT_TITLE,i18NStr.ai_study_verification_fail_2)
        self:OnClickClose()
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnMjCheatingGetQuestion(data,req_data)

    local question_data = data.question
    if question_data == nil then
        return
    end
    local qa_data = {
        practiceID      = 0,
        progress        = nil,
        question        = question_data,
        result          = nil,
        questionID      = question_data.questionID,
        isComplete      = false,
        isStageComplete = false
    }
    self.objId = data.objId
    self.can_req_next = data.hasNext
    self.qAItemVerify:RefreshBtns(BtnState.Disable)
    self.qAItemVerify:SetData(qa_data)
    self.qAItemVerify:SetActive(true)
 
    --倒计时
    self:StopCountDownTimer()
    self.countDown = 30
    self.uiElemsBinder.countDown.text = string.format(i18NStr.ai_study_verification_text_2,self.countDown)
    self.countDownTimer = self.timerTable:Append(function ()
        self.countDown = self.countDown - 1
        self.uiElemsBinder.countDown.text = string.format(i18NStr.ai_study_verification_text_2,self.countDown)
            if self.countDown <= 0 then
                self:OnTimeOut()
            end
    end,1,30)
end

function M:OnMjCheatingAnswerQuestion(data,req_data)

    self:StopCountDownTimer()
    local is_fail = data == 2
    local is_ok = data == 1
    if is_ok then
        CommonHelper.ShowTips(i18NStr.ai_study_verification_success_1)
        self.callback()
        self:OnClickClose()
        return
    end
    if is_fail then
        if self.can_req_next then
            self.uiElemsBinder.title.text = i18NStr.ai_study_verification_fail_1
            self.mahjongStudyModel:mjCheatingGetQuestion(nil,self.type)
        else
            UIHelper.ShowView(UIViewDef.CommonPopupConfirm,i18NStr.PROMPT_TITLE,i18NStr.ai_study_verification_fail_2)
            self:OnClickClose()
        end
    end
end

function M:OnClickCheck()
    if self.objId == nil then
        return
    end
    local id = self.qAItemVerify:GetQuestionID()
    local select = self.qAItemVerify:GetSelect()
    self.mahjongStudyModel:mjCheatingAnswerQuestion(self.objId,id,select)
end

function M:RefreshBtnByOptionsCount(select_type,count)
    
    local qa_type = self.qAItemVerify:GetQuestionType()
    if select_type == 2 and qa_type ~= 10 then
        if count <= 0 then
            self.qAItemVerify:RefreshBtns(BtnState.Disable)
        else
            self.qAItemVerify:RefreshBtns(BtnState.Check)
        end
    else
        if count <= 0 then
            self.qAItemVerify:RefreshBtns(BtnState.Disable)
        else
            self.qAItemVerify:RefreshBtns(BtnState.Check)
        end
    end
end

function M:SendMatchDone()
    local id = self.qAItemVerify:GetQuestionID()
    local select = self.qAItemVerify:GetMatched()
    local practiceID = self.qAItemVerify:GetPracticeID()
    local cost_time = os.time() - self.rective_time
    self.mahjongStudyModel:mjPracticeAnswer(practiceID,id,select,cost_time)
end

function M:MatchErr()
    self.qAItemVerify:RefreshBtns(BtnState.Error)
end

function M:MatchSuccess()
    self.qAItemVerify:RefreshBtns(BtnState.Disable)
end

function M:OnClickNext()
    
end

function M:StopCountDownTimer()
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

--界面销毁
function M:OnDestroy()
    self.qAItemVerify:Destroy()
    self.qAItemVerify = nil

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self:StopCountDownTimer()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ai_study_verification_text_1
    uiElemsBinder.countDown.text = string.format(i18NStr.ai_study_verification_text_2,self.countDown)
end


return M
