--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/5 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local QAItem     = require "UIView/MahjongStudy/QAItem"
local PkInfoComp = require "UIView/MahjongStudy/PkInfoComp"
local UIListView = require "UIView/Common/UIListView"
local TimerTable = require "Common/TimerTable"
local QAListView = require "UIView/MahjongStudy/QAListView"

local M = class(UIViewBase)

local ModelType = {
    Pk = 1,
    Preview = 2
}

local QuestionModule = {
    All     = 0,
    RenShi  = 1,
    HePai   = 2,
    YiZhong = 3,
    FanShu  = 4,
    FuShu   = 5,
    DianShu = 6
}

local BtnState = {
    Disable  = 0,
    Check  = 1,
    Next  = 2,
    Error = 3,
    Empty = 4,
}

local PkState = {
    NotFinish     = 0, --未完成
    CorrectAnswer = 1, --回答正确
    WrongAnswer   = 2, --回答错误
    TimeOut       = 3
}

local PKAnswerStatus = {
    Unknow    = 0, -- 未知
    WaitNext  = 1, -- 等待下一题
    EnterNext = 2, -- 进入下一题
    WaitEnd   = 3, --等待结束
    EnterEnd  = 4, --结算
}

function M:ctor()


end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache  = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel     = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    local rect                 = uiElemsBinder.layout_banner_rtf.rect
    self.qa_list_view          = QAListView.new(uiElemsBinder.bannerNode,self.uiResLoaderCmptCache,rect.width,rect.height,self)
    self.my_user_id            = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.cur_ins               = nil
    self.timerTable            = nil
    self.timerTable2           = nil
    self.cur_idx               = 1 --当前page
    self.qa_datas              = {}
    self.ins_list              = {}
    self.is_test               = false --是否是水平测试
    self.rective_time          = os.time()
    self.is_error_show         = false
    self.insert_keep_data      = nil
    self.insert_error_data     = nil
    self.old_chapter_idx       = 1
    self.open_hide_show        = false
    self.pkLeft                = nil
    self.pkRight               = nil
    self.is_pk                 = false
    self.is_review             = false
    self.is_challenge_paixiao  = false
    self.is_study_paixiao      = false
    self.is_review_paixiao     = false
    self.matchId               = nil
    self.pk_question_idx       = 0 --当前的pk题目下标
    self.maxPreviewCount       = 0 --回顾的最大题目数量
    self.reconnect_answer_flag = false
    self.resCdTimer            = nil
    self.error_qa_idxs         = {}
    self.error_idx             = 0
    self.countDownTimer        = nil
    self.autoTimer             = nil
    self.px_total_time         = 0
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,0)
    self.show_args             = {}
end

function M:OnShow(is_test,is_continue,chapter_id,practiceID,guideID,is_pk,is_review,is_reconnect,is_study_paixiao,is_challenge_paixiao,is_review_paixiao)
    self.show_args            = {is_test = is_test,is_continue = is_continue,chapter_id = chapter_id,practiceID = practiceID,guideID = guideID,is_pk = is_pk,is_review = is_review,is_reconnect = is_reconnect}
    self.is_test              = is_test                                                                                                                                                                          --测试
    self.is_pk                = is_pk                                                                                                                                                                            --pk
    self.is_review            = is_review                                                                                                                                                                        --回顾
    self.is_study_paixiao     = is_study_paixiao
    self.is_challenge_paixiao = is_challenge_paixiao
    self.is_review_paixiao    = is_review_paixiao
    self.timerTable = TimerTable.new()
    self.timerTable2 = TimerTable.new()
    --这里要放出来初始化
    self.qa_list_view:InitQAIns()
    local uiElemsBinder = self.uiElemsBinder
    --重进确保can_send
    self.mahjongStudyModel:ResetSendNet()
    self.mahjongStudyModel:CleanLastAnswerData()
    self.mahjongStudyModel:CleanLastGuideAnswerData()
    self.mahjongStudyModel:CleanLastPxStudyAnswerData()
    self.mahjongStudyModel:CleanLastPxChallengeAnswerData()
    self.old_chapter_idx = self.mahjongStudyModel:GetLastUnLockModuleId() --當前的最新解鎖的章節

    if self.is_test then
        --测试模式
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
        uiElemsBinder.bg:SetActive(false)
        uiElemsBinder.helpBtn:SetActive(false)
        if is_continue then
            self.mahjongStudyModel:getMjPracticeGuideUndo(guideID)
        else
            self:OnMjPracticeGuideStart()
        end
    elseif self.is_pk then
        --pk模式
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
        uiElemsBinder.pkNode:SetActive(true)
        uiElemsBinder.helpBtn:SetActive(false)
        uiElemsBinder.bg:SetActive(false)
        uiElemsBinder.closeBtn:SetActive(false)
        uiElemsBinder.pkClose:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.pkNode)
        self.pkLeft = PkInfoComp.new(ele.pkLeftNode,self.uiResLoaderCmptCache,self)
        self.pkRight = PkInfoComp.new(ele.pkRightNode,self.uiResLoaderCmptCache,self)
        self.pkLeft:SetProgressActive(false)
        self.pkLeft:SetCountDownActive(true)
        self.pkRight:SetProgressActive(true)
        self.pkRight:SetCountDownActive(false)

        local pk_qa_data = self.mahjongStudyModel:GetPkQAData()
        if pk_qa_data == nil then
            return
        end
        local maxCount = self.mahjongStudyModel:GetPkQANum()
        local moduleId = self.mahjongStudyModel:GetPkModuleId()
        local users = pk_qa_data.users
        local other_user = nil
        local my_user = nil
        if users[1].info.userID == self.my_user_id then
            my_user = users[1]
            other_user = users[2]
        else
            my_user = users[2]
            other_user = users[1]
        end
        self.pkLeft:SetData(my_user,true)
        self.pkRight:SetData(other_user,false)
        self.pkRight:SetMaxCount(maxCount)
    
        if not is_reconnect then
            UIHelper.ShowView(UIViewDef.MahjongStudyContestStart,maxCount,moduleId)
        else
            --显示第一题
            self.reconnect_answer_flag = true
            self:OnMahjongPkCtrl(1,pk_qa_data.match.questionId,is_reconnect)
        end
        CommonHelper.UpdateDiscordState(EnumDefine.GamePlayType.MahjongStudy,3);
    elseif self.is_review then
        --回顾
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
        self.maxPreviewCount = self.mahjongStudyModel:GetPkQANum()
        uiElemsBinder.pkNode:SetActive(false)
        uiElemsBinder.bg:SetActive(false)
        uiElemsBinder.previewNode:SetActive(true)
        uiElemsBinder.progressNode:SetActive(true)
        uiElemsBinder.progressVal.text = string.format("%s/%s",self.cur_idx,self.maxPreviewCount)
        self:RefreshPreviewPage(self.cur_idx)
        self:RefreshPreBtn(self.cur_idx)
        self:RefreshErrorBtn()
    elseif self.is_study_paixiao then
        --自由练习牌效
        if is_continue then
            self.mahjongStudyModel:mjEffectPracticeUndo()
        else
            self:OnMjEffectPracticeStart()
        end
        CommonHelper.UpdateDiscordState(EnumDefine.GamePlayType.MahjongStudy,4);
    elseif self.is_challenge_paixiao then
        uiElemsBinder.challengeNode:SetActive(true)
        uiElemsBinder.timeNode:SetActive(true)
        uiElemsBinder.bgRtf.anchoredPosition = Vector3.New(330,2.5)
        if is_continue then

        else
            self.mahjongStudyModel:mjEffectDailyStart()
        end
        CommonHelper.UpdateDiscordState(EnumDefine.GamePlayType.MahjongStudy,4);

    elseif self.is_review_paixiao then
        --牌效挑战回顾
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
        self.maxPreviewCount = self.mahjongStudyModel:GetPxPvQANum()
        uiElemsBinder.bg:SetActive(false)
        uiElemsBinder.previewNode:SetActive(true)
        uiElemsBinder.progressNode:SetActive(true)
        uiElemsBinder.progressVal.text = string.format("%s/%s",self.cur_idx,self.maxPreviewCount)
        self:RefreshPreviewPage(self.cur_idx)
        self:RefreshPreBtn(self.cur_idx)
        self:RefreshErrorBtn()
        CommonHelper.UpdateDiscordState(EnumDefine.GamePlayType.MahjongStudy,4);
    else
        if is_continue then
            --继续
            self.mahjongStudyModel:getMjPracticeUndo(practiceID,self.show_args)
        else
            self.mahjongStudyModel:mjPracticeStart(chapter_id,self.show_args)
        end

        uiElemsBinder.bg:SetActive(true)
        uiElemsBinder.testNode:SetActive(false)
        uiElemsBinder.helpBtn:SetActive(true)
        self:RefreshProgress(nil)
        CommonHelper.UpdateDiscordState(EnumDefine.GamePlayType.MahjongStudy,1)
    end
    CommonHelper.GameFlowLog("aciton_academy_selftraining")
    -- close pv 

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.nextBtn, self.OnClickPreviewNext)
    UITools.AddSelfClickHandle(self, uiElemsBinder.previousBtn, self.OnClickPreviewPrevious)
    UITools.AddSelfClickHandle(self, uiElemsBinder.nextDoneBtn, self.OnClickNextDone)
    UITools.AddSelfClickHandle(self, uiElemsBinder.previousErrorBtn, self.OnClickPreviewError)
    UITools.AddSelfClickHandle(self, uiElemsBinder.nextErrorBtn, self.OnClickNextError)
    UITools.AddSelfClickHandle(self, uiElemsBinder.pkClose, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.previewTipBtn, self.OnClickPreviewTip)
    --other net event
    Event.AddSelfListener(self,NetEvt.getMjPracticeResult,self.OnGetMjPracticeResult)
    Event.AddSelfListener(self,NetEvt.getMjPracticeGuideUndo,self.OnGetMjPracticeGuideUndo)
    Event.AddSelfListener(self,NetEvt.mjPracticeGuideNext,self.OnMjPracticeGuideNext)
    Event.AddSelfListener(self,NetEvt.mjPracticeGuideAnswer,self.OnMjPracticeGuideAnswer)
    Event.AddSelfListener(self,NetEvt.mjPracticeGuideEnd,self.OnMjPracticeGuideEnd)
    Event.AddSelfListener(self,NetEvt.mjPracticeStart,self.OnMjPracticeStart)
    Event.AddSelfListener(self,NetEvt.getMjPracticeUndo,self.OnGetMjPracticeUndo)
    Event.AddSelfListener(self,NetEvt.mjPracticeAnswer,self.OnMjPracticeAnswer)
    Event.AddSelfListener(self,NetEvt.mjPracticeNext,self.OnMjPracticeNext)
    Event.AddSelfListener(self,NetEvt.mjPracticeEnd,self.OnMjPracticeEnd)
    Event.AddSelfListener(self,NetEvt.mjPracticeGuideStart, self.OnMjPracticeGuideStart)
    Event.AddSelfListener(self,NetEvt.mjPracticeBattleAnswer, self.OnMjPracticeBattleAnswer)
    Event.AddSelfListener(self,NetEvt.cmd_mj_practice_battle_user_change,self.OnCmdMjPracticeBattleUserChange)
    Event.AddSelfListener(self,NetEvt.mjPracticeBattleQuit,self.OnMjPracticeBattleQuit)
    Event.AddSelfListener(self,NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
    Event.AddSelfListener(self,NetEvt.mjEffectPracticeStart,self.OnMjEffectPracticeStart)
    Event.AddSelfListener(self,NetEvt.mjEffectPracticeUndo,self.OnMjEffectPracticeUndo)
    Event.AddSelfListener(self,NetEvt.mjEffectPracticeEnd,self.OnMjEffectPracticeEnd)
    Event.AddSelfListener(self,NetEvt.mjEffectPracticeAnswer,self.OnMjEffectPracticeAnswer)
    Event.AddSelfListener(self,NetEvt.mjEffectPracticeNext,self.OnMjEffectPracticeNext)
    Event.AddSelfListener(self,NetEvt.mjEffectDailyStart,self.OnMjEffectDailyStart)
    Event.AddSelfListener(self,NetEvt.mjEffectDailyAnswer,self.OnMjEffectDailyAnswer)
    Event.AddSelfListener(self,NetEvt.mjEffectDailyNext,self.OnMjEffectDailyNext)
    Event.AddSelfListener(self,NetEvt.mjEffectDailyEnd,self.OnMjEffectDailyEnd)
    Event.AddSelfListener(self,NetEvt.mjEffectDailyReview,self.OnMjEffectDailyReview)

    Event.AddSelfListener(self,InternalEvt.enter_friend_room_ready, self.OnEnterFriendRoomReady)
    Event.AddSelfListener(self,InternalEvt.mahjong_study_endkeep,self.OnMahjongStudyEndkeep)
    Event.AddSelfListener(self,InternalEvt.mahjong_pk_data_sync,self.OnMahjongPkDataSync)
    Event.AddSelfListener(self,InternalEvt.mahjong_pk_answer_timeout,self.OnMahjongPkAnswerTimeOut)
    Event.AddSelfListener(self,InternalEvt.mahjong_pk_ctrl,self.OnMahjongPkCtrl)
    Event.AddSelfListener(self,InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
    --网络恢复
    Event.AddSelfListener(self,InternalEvt.mahjong_tryagain, self.OnMahjongTryAGain)

    --Banner注册翻页事件
    self.qa_list_view:BindSwipeCallBack(function (idx,item_data,ins)    
        self:OnSwipCallBack(idx,item_data,ins)
    end)   

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    self:StopCountDownTimer()
    self:StopAutoTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.timerTable2 then
        self.timerTable2:Clear()
        self.timerTable2 = nil
    end
    for k,v in pairs(self.ins_list or {}) do
        v:Destroy()
    end

    if self.resCdTimer then
        self.resCdTimer:Stop()
        self.resCdTimer = nil
    end

end

--界面销毁
function M:OnDestroy()
    if self.pkLeft then
        self.pkLeft:Destroy()
    end
    if self.pkRight then
        self.pkRight:Destroy()
    end
end

function M:OnMahjongTryAGain(is_guide)
    --否则
    self:OnClickNext()
end

function M:OnClickClose()

    --每日牌效果训练
    if self.is_study_paixiao then
        local answer_data = self.mahjongStudyModel:GetLastPxStudyAnswerData()
        if answer_data then
            local is_complate = answer_data.isComplete
            if is_complate then
                self.mahjongStudyModel:mjEffectPracticeEnd(false)
                return
            end
        end

        local home_data = self.mahjongStudyModel:GetMainPageData()
        local sign_data = home_data.sign
        if sign_data == nil then
            return
        end

        local is_signed = sign_data.isSigned
        local msg = i18NStr.ai_study_academy_exit_popup_text1
        if is_signed then
            msg = i18NStr.ai_study_academy_exit_popup_text2
        end

        CommonHelper.ShowConfirm(msg,function ()
            --ok
            self.mahjongStudyModel:mjEffectPracticeEnd(true)
        end)
        return
    end

    if self.is_challenge_paixiao then

        local answer_data = self.mahjongStudyModel:GetLastPxChallengeAnswerData()
        if answer_data then
            local is_complate = answer_data.isComplete
            if is_complate then        
                self.mahjongStudyModel:mjEffectDailyEnd(false)
                return
            end
        end

        local msg = i18NStr.ai_study_efficiency_practice_exitconfirm
        CommonHelper.ShowConfirm(msg,function ()
            --ok
            self.mahjongStudyModel:mjEffectDailyEnd(true)
        end)
        return
    end

    --是否是水平测试
    if self.is_pk then
        local msg  = i18NStr.ai_study_academy_pk_pk_quit
        CommonHelper.ShowConfirm(msg,function ()
            --//结算
            self.mahjongStudyModel:mjPracticeBattleQuit(self.matchId)
        end)
        return
    end

    --是否是回顾
    if self.is_review then
        --清空pk数据
        Event.Brocast(InternalEvt.mahjong_pk_preview_done)
        self:Close()
        return
    end

    --牌效挑战回顾
    if self.is_review_paixiao then
        self:Close()
        return
    end

    
    if self.is_test then
        local answer_data = self.mahjongStudyModel:GetLastGuideAnswerData()
        if answer_data then
            local is_complate = answer_data.isComplete
            if is_complate then
                local msg = i18NStr.ai_study_academy_exit_popup_text4
                CommonHelper.ShowConfirm1(msg,function ()
                    UIHelper.ShowView(UIViewDef.MahjongStudyTestResult)
                    self:Close()
                end)
                return
            end
        end

        local msg = i18NStr.ai_study_academy_test_popup
        CommonHelper.ShowConfirm(msg,function ()
            --ok
            --结算成绩
            local guideID = self.cur_ins:GetPracticeID()
            local moduleID = self.cur_ins:GetModuleID()
            self.mahjongStudyModel:mjPracticeGuideEnd(guideID,moduleID)
        end)
    else
        local answer_data = self.mahjongStudyModel:GetLastAnswerData()
        if answer_data then
            if answer_data.isComplete then
                local msg = i18NStr.ai_study_academy_exit_popup_text3
                CommonHelper.ShowConfirm1(msg,function ()
                    local practiceID = answer_data.progress.practiceID
                    self.mahjongStudyModel:getMjPracticeResult(practiceID)
                end)
                return
            end
        end

        --是否签到
        local home_data = self.mahjongStudyModel:GetMainPageData()
        local sign_data = home_data.sign
        if sign_data == nil then
            return
        end
        local is_keep_win = sign_data.isSigned
        local msg = i18NStr.ai_study_academy_exit_popup_text2
        if not is_keep_win then
            msg = i18NStr.ai_study_academy_exit_popup_text1
        end
        CommonHelper.ShowConfirm(msg,function()
            --关闭界面
            Event.Brocast(InternalEvt.mahjong_qa_end_inprocess)
            self:Close()
        end)
    end
    CommonHelper.UpdateDiscordState();
end

function M:OnClickHelp()

    UIHelper.ShowView(UIViewDef.GameHelp,EnumDefine.HelpFromType.Other,true)
end

function M:OnClickTip()
    if self.cur_ins == nil then
        return
    end
    local qa_cfg = self.cur_ins:GetQACfg()
    local data = self.cur_ins:GetData()
    local analyze_idx = qa_cfg.analyze
    if qa_cfg.dynamicAnalyze then
        --判断手牌是否有役
        local truely_idx = data.answerChoice[1]
        if truely_idx == 1 then
           --答案是有役
           analyze_idx = 5
        end
    end

    if qa_cfg.fangAnalyze then
        local has_fang = false

        if type(data.fangList) == "userdata" then
            data.fangList = {}
        end
        
        for k,v in pairs(data.fangList or {}) do
            has_fang = true
            break
        end 
        if has_fang == false then
            analyze_idx = 4
        end
    end

    local answer_data = nil
    if self.is_study_paixiao then
        answer_data = self.mahjongStudyModel:GetLastPxStudyAnswerData()
    elseif self.is_review_paixiao then
        answer_data = self.mahjongStudyModel:GetPxPvQADataByIdx(self.cur_idx)
    end
    UIHelper.ShowView(UIViewDef.MahjongStudyAnalyze,analyze_idx,data,answer_data)
end

function M:IsPk()
    return self.is_pk
end

function M:IsPreview()
    return self.is_review or self.is_review_paixiao
end

function M:OnClickKnown()
    --下一题
   
    if self.is_test then
            local guideID = self.cur_ins:GetPracticeID()
            local moduleID = self.cur_ins:GetModuleID()
            local questionID = self.cur_ins:GetQuestionID()
            local answer_data = self.mahjongStudyModel:GetLastGuideAnswerData()
            if answer_data == nil then
                return 
            end

            if answer_data.isComplete then
                UIHelper.ShowView(UIViewDef.MahjongStudyTestResult)
                self:Close()
                return
            end
            if answer_data.canOpenHide and self.open_hide_show == false then
                UIHelper.ShowView(UIViewDef.MahjongStudyStinger,guideID,moduleID)
                self.open_hide_show = true
                return
            end
            self.mahjongStudyModel:mjPracticeGuideNext(guideID,moduleID,questionID) 
    elseif self.is_study_paixiao then              
            --牌效练习
            local answer_data = self.mahjongStudyModel:GetLastPxStudyAnswerData()
            if answer_data == nil then
                return 
            end

            if answer_data.isComplete then
                --答题完成
                local practiceID = answer_data.progress.practiceID
                self.mahjongStudyModel:mjEffectPracticeEnd(false)
                return
            end

            if self.insert_error_data then
                table.insert(self.qa_datas,self.insert_error_data)
                self.insert_error_data = nil
                self.qa_list_view:UpdateListData(self.qa_datas)
                self.qa_list_view:SmoothScrollTo(#self.qa_datas)
                return
            end

            local practiceID = self.cur_ins:GetPracticeID()
            local questionID = self.cur_ins:GetQuestionID()
            self.mahjongStudyModel:mjEffectPracticeNext(practiceID,questionID)

    elseif self.is_challenge_paixiao then
            self:StopAutoTimer()
            --超时
            if self.px_total_time <= 0 then
                --直接下一题
                local isComplete = self.cur_ins:GetIsComplate()
                if isComplete then
                    self.mahjongStudyModel:mjEffectDailyEnd(false)
                else
                    local practiceID = self.cur_ins:GetPracticeID()
                    local questionID = self.cur_ins:GetQuestionID()
                    self.mahjongStudyModel:mjEffectDailyNext(practiceID,questionID)
                end
               return
            end

            --牌效挑战
            local answer_data = self.mahjongStudyModel:GetLastPxChallengeAnswerData()
            if answer_data == nil then
                return 
            end

            if answer_data.isComplete then
                --答题完成
                local practiceID = answer_data.progress.practiceID
                self.mahjongStudyModel:mjEffectDailyEnd(false)
                return
            end

            if self.insert_error_data then
                table.insert(self.qa_datas,self.insert_error_data)
                self.insert_error_data = nil
                self.qa_list_view:UpdateListData(self.qa_datas)
                self.qa_list_view:SmoothScrollTo(#self.qa_datas)
                return
            end

            local practiceID = self.cur_ins:GetPracticeID()
            local questionID = self.cur_ins:GetQuestionID()
            self.mahjongStudyModel:mjEffectDailyNext(practiceID,questionID)
    else
       local is_match = self.cur_ins:IsMatch()
       if is_match then
          self.cur_ins:RefreshBtns(BtnState.Disable)
          self.cur_ins:RefreshMatch()
        else

            local answer_data = self.mahjongStudyModel:GetLastAnswerData()
            if answer_data == nil then
                return 
            end
            --錯題重連跳過
            if answer_data.isComplete then
                --答题完成
                local practiceID = answer_data.progress.practiceID
                self.mahjongStudyModel:getMjPracticeResult(practiceID)
                return
            else
                --错题重练
                if self.insert_error_data then
                    table.insert(self.qa_datas,self.insert_error_data)
                    self.insert_error_data = nil
                    self.qa_list_view:UpdateListData(self.qa_datas)
                    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
                    return
                end
                local practiceID = self.cur_ins:GetPracticeID()
                local questionID = self.cur_ins:GetQuestionID()
                self.mahjongStudyModel:mjPracticeNext(practiceID,questionID)
            end
        end
    end
end

function M:OnClickCheck()
    if self.cur_ins == nil then
        return
    end
    if self.is_test then
        local guideID = self.cur_ins:GetPracticeID()
        local moduleID = self.cur_ins:GetModuleID()
        local questionID = self.cur_ins:GetQuestionID()
        local select = self.cur_ins:GetSelect()
        if self.cur_ins:IsMatch() then
            self.cur_ins:CheckMatched()
        else
            local cost_time = os.time() - self.rective_time
            self.mahjongStudyModel:mjPracticeGuideAnswer(guideID,moduleID,questionID,select,cost_time)
        end
    elseif self.is_pk then
        --pk模式提交答案
        local id = self.cur_ins:GetQuestionID()
        local select = self.cur_ins:GetSelect()
        local cost_time = os.time() - self.rective_time
        self.mahjongStudyModel:mjPracticeBattleAnswer(self.matchId,id,select,cost_time)
    elseif self.is_study_paixiao then
        --牌效练习提交答案
        local p_id = self.cur_ins:GetPracticeID()
        local id = self.cur_ins:GetQuestionID()
        local select,select_flag = self.cur_ins:GetSelect()
        local cost_time = os.time() - self.rective_time
        self.mahjongStudyModel:mjEffectPracticeAnswer(p_id,id,select_flag,cost_time)
    elseif self.is_challenge_paixiao then
        --牌效挑战提交答案
        local p_id = self.cur_ins:GetPracticeID()
        local id = self.cur_ins:GetQuestionID()
        local select,select_flag = self.cur_ins:GetSelect()
        local cost_time = os.time() - self.rective_time
        self.mahjongStudyModel:mjEffectDailyAnswer(p_id,id,select_flag,cost_time)
    else
        local id = self.cur_ins:GetQuestionID()
        local select = self.cur_ins:GetSelect()
        local practiceID = self.cur_ins:GetPracticeID()
        if self.cur_ins:IsMatch() then
            self.cur_ins:CheckMatched()
        else
            local cost_time = os.time() - self.rective_time
            self.mahjongStudyModel:mjPracticeAnswer(practiceID,id,select,cost_time)
        end
    end  
end

function M:SendMatchDone()

    if self.cur_ins == nil then
        return
    end

    if self.is_test then
        local guideID = self.cur_ins:GetPracticeID()
        local moduleID = self.cur_ins:GetModuleID()
        local questionID = self.cur_ins:GetQuestionID()
        local select = self.cur_ins:GetMatched()
        local send = select
        local cost_time = os.time() - self.rective_time
        self.mahjongStudyModel:mjPracticeGuideAnswer(guideID,moduleID,questionID,send,cost_time)
    else
        local id = self.cur_ins:GetQuestionID()
        local select = self.cur_ins:GetMatched()
        local practiceID = self.cur_ins:GetPracticeID()
        local cost_time = os.time() - self.rective_time
        self.mahjongStudyModel:mjPracticeAnswer(practiceID,id,select,cost_time)
    end

    self.cur_ins:RefreshBtns(BtnState.Next)
end

function M:MatchErr()
    if self.is_test then
        --一个匹配错误整题错
        local guideID = self.cur_ins:GetPracticeID()
        local moduleID = self.cur_ins:GetModuleID()
        local questionID = self.cur_ins:GetQuestionID()
        local select = self.cur_ins:GetMatched()
        local send = {}
        for i = #select,1,-1 do
            table.insert(send,select[i])
        end
        local cost_time = os.time() - self.rective_time
        self.mahjongStudyModel:mjPracticeGuideAnswer(guideID,moduleID,questionID,send,cost_time)
    else
        self.cur_ins:RefreshBtns(BtnState.Error)
    end
end
function M:MatchSuccess()
    self.cur_ins:RefreshBtns(BtnState.Disable)
end

function M:OnClickNext()

    if self.is_test then
        --水平测试
        local answer_data = self.mahjongStudyModel:GetLastGuideAnswerData()
        if answer_data == nil then
            return 
        end
        local guideID = self.cur_ins:GetPracticeID()
        local moduleID = self.cur_ins:GetModuleID()
        if answer_data.canOpenHide then
            UIHelper.ShowView(UIViewDef.MahjongStudyStinger,guideID,moduleID)
            return
        end
        if answer_data.isComplete then
            UIHelper.ShowView(UIViewDef.MahjongStudyTestResult)
            self:Close()
            return
        end
        local questionID = self.cur_ins:GetQuestionID()
        self.mahjongStudyModel:mjPracticeGuideNext(guideID,moduleID,questionID)

    elseif self.is_study_paixiao then
   
        --牌效练习
        if self.insert_keep_data then
            table.insert(self.qa_datas,self.insert_keep_data)
            self.insert_keep_data = nil
            self.qa_list_view:UpdateListData(self.qa_datas)
            self.qa_list_view:SmoothScrollTo(#self.qa_datas)
            return
        end

        local answer_data = self.mahjongStudyModel:GetLastPxStudyAnswerData()
        if answer_data == nil then
            return 
        end


        if answer_data.isComplete then
            --答题完成
            local practiceID = answer_data.progress.practiceID
            self.mahjongStudyModel:mjEffectPracticeEnd(false)
            return
        end

        if self.insert_error_data then
            table.insert(self.qa_datas,self.insert_error_data)
            self.insert_error_data = nil
            self.qa_list_view:UpdateListData(self.qa_datas)
            self.qa_list_view:SmoothScrollTo(#self.qa_datas)
            return
        end

        local practiceID = self.cur_ins:GetPracticeID()
        local questionID = self.cur_ins:GetQuestionID()
        self.mahjongStudyModel:mjEffectPracticeNext(practiceID,questionID)

    elseif self.is_challenge_paixiao then
        --牌效挑战
        if self.insert_keep_data then
            table.insert(self.qa_datas,self.insert_keep_data)
            self.insert_keep_data = nil
            self.qa_list_view:UpdateListData(self.qa_datas)
            self.qa_list_view:SmoothScrollTo(#self.qa_datas)
            return
        end

        local answer_data = self.mahjongStudyModel:GetLastPxChallengeAnswerData()
        if answer_data == nil then
            return 
        end
    

        if answer_data.isComplete then
            --答题完成
            local practiceID = answer_data.progress.practiceID
            self.mahjongStudyModel:mjEffectDailyEnd(false)
            return
        end

        if self.insert_error_data then
            table.insert(self.qa_datas,self.insert_error_data)
            self.insert_error_data = nil
            self.qa_list_view:UpdateListData(self.qa_datas)
            self.qa_list_view:SmoothScrollTo(#self.qa_datas)
            return
        end

        local practiceID = self.cur_ins:GetPracticeID()
        local questionID = self.cur_ins:GetQuestionID()
        self.mahjongStudyModel:mjEffectDailyNext(practiceID,questionID)

    else
        --普通练习
        if self.insert_keep_data then
            table.insert(self.qa_datas,self.insert_keep_data)
            self.insert_keep_data = nil
            self.qa_list_view:UpdateListData(self.qa_datas)
            self.qa_list_view:SmoothScrollTo(#self.qa_datas)
            return
        end

        local answer_data = self.mahjongStudyModel:GetLastAnswerData()
        if answer_data == nil then
            return 
        end

        if answer_data.isComplete then
            --答题完成
            local practiceID = answer_data.progress.practiceID
            self.mahjongStudyModel:getMjPracticeResult(practiceID)
            return
        end

        if self.insert_error_data then
            table.insert(self.qa_datas,self.insert_error_data)
            self.insert_error_data = nil
            self.qa_list_view:UpdateListData(self.qa_datas)
            self.qa_list_view:SmoothScrollTo(#self.qa_datas)
            return
        end

        local practiceID = self.cur_ins:GetPracticeID()
        local questionID = self.cur_ins:GetQuestionID()
        self.mahjongStudyModel:mjPracticeNext(practiceID,questionID)
    end
end

function M:RefreshProgress(progress_data)
    local uiElemsBinder = self.uiElemsBinder
    if progress_data == nil then
        uiElemsBinder.fill.fillAmount = 0
        uiElemsBinder.iconRtf.anchoredPosition = Vector3.New(0,0,0)
        return
    end

    if self.is_study_paixiao or self.is_challenge_paixiao then
        --牌效练习
        local all_num = progress_data.questionCount
        local cur_num = progress_data.questionCount - progress_data.leftCount
        local present = cur_num / all_num
        uiElemsBinder.fill.fillAmount = present
        uiElemsBinder.iconRtf.anchoredPosition = Vector3.New(500 * present - 9,0,0)
    else
        local all_num = progress_data.questionNum
        local cur_num = progress_data.answerTimes
        local present = (cur_num + 1) / all_num
        uiElemsBinder.fill.fillAmount = present
        uiElemsBinder.iconRtf.anchoredPosition = Vector3.New(500 * present - 9,0,0)
    end
end

function M:OnSwipCallBack(idx,item_data,ins)
    local uiElemsBinder = self.uiElemsBinder
    if self.is_review then
        --回顾模式
        if ins then
            self.cur_ins = ins
            self.cur_idx = idx

            --这里要刷新error_idx
            for k, qa_idx in pairs(self.error_qa_idxs or {}) do
                if idx == qa_idx then
                    self.error_idx = k
                    break
                end
            end
            local id = self.cur_ins:GetQuestionID()
            local player_choice = self.mahjongStudyModel:GetPkChoiceById(id)
            local is_answer = true
            if #player_choice.choice <= 0 and (player_choice.result ~= 1 and player_choice.result ~= 2) then
                is_answer = false
            end
            self.cur_idx = idx
            uiElemsBinder.noAnswerNode:SetActive(not is_answer)
            self:RefreshPreBtn(self.cur_idx)
            self.cur_ins:SetPreviewQAResult(player_choice.result,player_choice.choice)
            self:RefreshErrorBtn()
        end

    elseif self.is_review_paixiao then
        if ins then
            self.cur_ins = ins
            self.cur_idx = idx

            --这里要刷新error_idx
            for k, qa_idx in pairs(self.error_qa_idxs or {}) do
                if idx == qa_idx then
                    self.error_idx = k
                    break
                end
            end
            local id = self.cur_ins:GetQuestionID()
            local player_choice = self.mahjongStudyModel:GetPxPvChoiceById(id)
            local is_answer = true
            if #player_choice.choice <= 0 and (player_choice.result ~= 1 and player_choice.result ~= 2) then
                is_answer = false
            end
            self.cur_idx = idx
            uiElemsBinder.noAnswerNode:SetActive(not is_answer)
            self:RefreshPreBtn(self.cur_idx)
            self.cur_ins:SetPreviewQAResult(player_choice.result,player_choice.choice)
            self:RefreshErrorBtn()
        end
    else
        if ins then
            self.cur_ins = ins
            self.cur_idx = idx
            local data = item_data
            --无关页面，
            if data.keep or data.error then
                return
            end
            local select_type = self.cur_ins:GetSelectType()
            self.cur_ins:RefreshBtns(BtnState.Disable)
            if data.progress then
                if self.is_test then
                    uiElemsBinder.errorNode:SetActive(false)
                else
                    if data.progress.stage == 2 then
                        uiElemsBinder.errorNode:SetActive(true)
                    else
                        uiElemsBinder.errorNode:SetActive(false)
                    end
                end
            else
                uiElemsBinder.errorNode:SetActive(false)
            end

            if self.reconnect_answer_flag then
                  --是否是斷線重連進來的，恢復答題信息
                 local anserInfo = self.mahjongStudyModel:GetReconnectPkAnserInfo()
                 if anserInfo then
                      --這裡設置玩家的選擇
                    if self.cur_ins:GetQuestionID() == anserInfo.questionId then
                        if #anserInfo.choice > 0 then
                            self.cur_ins:SetPlayerSelect(anserInfo.choice)
                        end
                        if anserInfo.result == 1 then
                            --打對了
                            self.pkLeft:SetAnswerState(1)
                            self.cur_ins:SetPkResult(true)
                            self.cur_ins:RefreshBtns(nil)
                        elseif anserInfo.result == 2 then
                            self.pkLeft:SetAnswerState(2)   
                            self.cur_ins:SetPkResult(false)
                            self.cur_ins:RefreshBtns(nil)
                        end
                    end
                 end
                 self.reconnect_answer_flag = false
            end
        end
    end   
end


function M:RefreshBtnByOptionsCount(select_type,count)
    local qa_type = self.cur_ins:GetQuestionType()
    if select_type == 2 and qa_type ~= 10 then
        if count <= 0 then
            self.cur_ins:RefreshBtns(BtnState.Disable)
        else
            self.cur_ins:RefreshBtns(BtnState.Check)
        end
    else
        if count <= 0 then
            self.cur_ins:RefreshBtns(BtnState.Disable)
        else
            self.cur_ins:RefreshBtns(BtnState.Check)
        end
    end
end



--水平测试答题开始
function M:OnMjPracticeGuideStart(data,req_data)

    local guide_start_data = self.mahjongStudyModel:GetGuideQAStartData()
    if guide_start_data == nil then
        return
    end
    local qa_data = {
        practiceID = guide_start_data.progress.guideID,
        moduleID = guide_start_data.progress.moduleID,
        progress = guide_start_data.progress,
        question = guide_start_data.question.question,
        result   = guide_start_data.question.result,
        questionID = guide_start_data.progress.questionID,
        isComplete = false,
        isStageComplete = false
    }
    if req_data and req_data.stage == 2 then
        self.rective_time = os.time()
    end
    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self:UpdateTestTag(guide_start_data.progress.stage)
end

function M:OnGetMjPracticeGuideUndo(data,req_data)
    if data == nil then
        return
    end

    local qa_data = {
        practiceID      = data.progress.guideID,
        moduleID        = data.progress.moduleID,
        progress        = data.progress,
        question        = data.question.question,
        result          = data.question.result,
        questionID      = data.progress.questionID,
        isComplete      = false,
        isStageComplete = false
    }

    self.rective_time = os.time()
    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self:UpdateTestTag(data.progress.stage)
end


--水平测试下一题
function M:OnMjPracticeGuideNext(data,req_data)
    if data == nil then
        return
    end
    local qa_data = {
        practiceID = data.progress.guideID,
        moduleID = data.progress.moduleID,
        progress = data.progress,
        question = data.question.question,
        result   = data.question.result,
        questionID = data.progress.questionID,
        isComplete = data.isComplete,
        isStageComplete = data.isStageComplete
    }

    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self.rective_time = os.time()
    self:UpdateTestTag(data.progress.stage)
end

function M:OnMjPracticeGuideEnd(data,req_data)
    if data == nil then
        return
    end

    if req_data.stinger then
        return
    end

    UIHelper.ShowView(UIViewDef.MahjongStudyTestResult)
    self:Close()
end

--开始
function M:OnMjPracticeStart(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local qa_start_data = self.mahjongStudyModel:GetQAStartData()
    if qa_start_data == nil then
        return
    end
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    --转换
    local qa_data = {
        practiceID = qa_start_data.progress.practiceID,
        progress = qa_start_data.progress,
        question = qa_start_data.question.question,
        result   = qa_start_data.question.result,
        questionID = qa_start_data.progress.questionID,
        isComplete = false,
        isStageComplete = false
    }
    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self.rective_time = os.time()
end

--重做
function M:OnGetMjPracticeUndo(data,req_data)

    local uiElemsBinder = self.uiElemsBinder
    if data == nil then
        return
    end
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    --重做如果最后一题已经是完成的状态，直接给结算
    if data.isComplete then
        --全部已完成
        local practiceID = data.progress.practiceID
        self.mahjongStudyModel:getMjPracticeResult(practiceID)
        return
    end

    local qa_data = {
        practiceID = data.progress.practiceID,
        progress = data.progress,
        question = data.result.question,
        result   = data.result.result,
        questionID = data.progress.questionID,
        isComplete = data.isComplete,
        isStageComplete = data.isStageComplete
    }

    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self:RefreshProgress(data.progress)
    self.rective_time = os.time()
end

--下一题
function M:OnMjPracticeNext(data,req_data)
    if data == nil then
        return
    end
    local qa_data = {
        practiceID = data.progress.practiceID,
        progress = data.progress,
        question = data.result.question,
        result   = data.result.result,
        questionID = data.progress.questionID,
        isComplete = data.isComplete,
        isStageComplete = data.isStageComplete
    }
    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self:RefreshProgress(data.progress)
    self.rective_time = os.time()
end

function M:OnMjPracticeEnd(data,req_data)
    if not req_data.open_new_chapter then
        self:Close()
    end
end


function M:OnMahjongStudyEndkeep()
    --水平测试结算
    local answer_data = self.mahjongStudyModel:GetLastGuideAnswerData()
    if answer_data then
        local is_complate = answer_data.isComplete
        if is_complate then
            UIHelper.ShowView(UIViewDef.MahjongStudyTestResult)
            self:Close()
            return
        end
    end
    local last_idx = #self.qa_datas
    local last_data = self.qa_datas[last_idx]
    local progress = last_data.progress
    local guideID = progress.guideID
    local moduleID = progress.moduleID 
    self.mahjongStudyModel:mjPracticeGuideEnd(guideID,moduleID)
end



function M:OnEnterFriendRoomReady()
    --被拉进友人房，中途退出判定
    if not self.is_test then
       --最后一题了，强制结束
        local answer_data = self.mahjongStudyModel:GetLastAnswerData()
        if answer_data then
            if answer_data.isComplete then
                local practiceID = answer_data.progress.practiceID
                self.mahjongStudyModel:getMjPracticeResult(practiceID)
                return
            end
        end
        Event.Brocast(InternalEvt.mahjong_qa_end_inprocess)
        self:Close()
    end
end

--回答练习
function M:OnMjPracticeAnswer(data,req_data)

    if data == nil then
        return
    end

    --判断问题是否正确
    local progress_data = data.progress
    local result_data = data.result

    if result_data.result == 1 then
        self.cur_ins:SetQAResult(true)
        self.cur_ins:RefreshBtns(BtnState.Next)
        if progress_data.stage ~= 2 and (progress_data.comp == progress_data.questionCount / 2 or progress_data.comp == progress_data.questionCount) then
             local full = progress_data.comp == progress_data.questionCount
             local keep_data = {
                keep = true,
                keep_count = progress_data.comp,
                full = full,
                practiceID = self.cur_ins:GetPracticeID(),
                question = {
                    questionID = self.cur_ins:GetQuestionID()
                },
                questionID = self.cur_ins:GetQuestionID()
            }
            self.insert_keep_data = keep_data
        end
        SoundManager.Play("newcaptain_right", SoundType.UI)
    else
        SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.UI)
        self.cur_ins:SetQAResult(false)
        self.cur_ins:RefreshBtns(BtnState.Error)
    end

    --阶段性完成
    if data.isStageComplete then
        local error_data = {
            error = true,
            practiceID = self.cur_ins:GetPracticeID(),
            question = {
                questionID = self.cur_ins:GetQuestionID()
            },
            questionID = self.cur_ins:GetQuestionID()
        }
        self.insert_error_data = error_data
    end

    --全部答完
    if data.isComplete then
       --最后一道题答完，修改文本表现
       self.cur_ins:SetLastQABtnName(i18NStr.ai_study_academy_exercise_last_1,i18NStr.ai_study_academy_exercise_last_1)
    end
end

--pk回答
function M:OnMjPracticeBattleAnswer(data,req_data)

    if data == nil then
        return
    end
    --停止倒计时
    -- self.pkLeft:StopCountDown()
    if data.result== 1 then
        self.cur_ins:SetPkResult(true)
        self.cur_ins:RefreshBtns(nil)
        SoundManager.Play("newcaptain_right", SoundType.UI)
    else
        self.cur_ins:SetPkResult(false)
        self.cur_ins:RefreshBtns(nil)
        SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.UI)
    end

    --下一题
    local question_data = data.nextQuestion
    
    if data.status == PKAnswerStatus.WaitNext then
        --等待下一题
        self.cur_ins:SetPkAnswerState(PKAnswerStatus.WaitNext)
    end

    if data.status == PKAnswerStatus.EnterNext then
        --直接进入下一题
        self.cur_ins:SetPkAnswerState(PKAnswerStatus.EnterNext)
    end

    if data.status == PKAnswerStatus.WaitEnd then
        --等待结算
        self.cur_ins:SetPkAnswerState(PKAnswerStatus.WaitEnd)
    end

    if data.status == PKAnswerStatus.EnterEnd then
        --直接结算
        self.cur_ins:SetPkAnswerState(PKAnswerStatus.EnterEnd)
    end
end

function M:OnMjEffectPracticeStart(data,req_data)

    local uiElemsBinder = self.uiElemsBinder
    local px_data = self.mahjongStudyModel:GetPxStudyData()
    if px_data == nil then
        return
    end
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    --转换
    local qa_data = {
        practiceID      = px_data.progress.practiceID,
        progress        = px_data.progress,
        question        = px_data.question,
        result          = px_data.question.result,
        questionID      = px_data.progress.questionID,
        isComplete      = false,
        isStageComplete = false
    }

    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self.rective_time = os.time()
end

function M:OnMjEffectPracticeUndo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local px_data = self.mahjongStudyModel:GetPxStudyData()
    if px_data == nil then
        return
    end
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    --转换
    local qa_data = {
        practiceID      = px_data.progress.practiceID,
        progress        = px_data.progress,
        question        = px_data.question,
        result          = px_data.question.result,
        questionID      = px_data.progress.questionID,
        isComplete      = false,
        isStageComplete = false
    }

    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self.rective_time = os.time()
    self:RefreshProgress(px_data.progress)
end

function M:OnMjEffectPracticeEnd(data,req_data)
    if req_data.discard then
        self:Close()
    else
        --不是中途完成.....
        UIHelper.ShowView(UIViewDef.MahjongStudyEvaluate,data,0,nil,true)
        Event.Brocast(InternalEvt.mahjong_qa_end_inprocess)
        self:Close()
    end
end

function M:OnMjEffectPracticeAnswer(data,req_data)

    if data == nil then
        return
    end
    --判断问题是否正确
    local progress_data = data.progress
    local result = data.result

    if result == 1 then
        self.cur_ins:SetQAResult(true,data.question.answerChoice)
        self.cur_ins:RefreshBtns(BtnState.Next)
        if progress_data.stage ~= 2 and (progress_data.comp == progress_data.questionCount / 2 or progress_data.comp == progress_data.questionCount) then
             local full = progress_data.comp == progress_data.questionCount
             local keep_data = {
                keep = true,
                keep_count = progress_data.comp,
                full = full,
                practiceID = self.cur_ins:GetPracticeID(),
                question = {
                    questionID = self.cur_ins:GetQuestionID()
                },
                questionID = self.cur_ins:GetQuestionID()
            }
            self.insert_keep_data = keep_data
        end
        SoundManager.Play("newcaptain_right", SoundType.UI)
    else
        SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.UI)
        self.cur_ins:SetQAResult(false,data.question.answerChoice)
        self.cur_ins:RefreshBtns(BtnState.Error)
    end

    --阶段性完成
    if data.isStageComplete then
        local error_data = {
            error = true,
            practiceID = self.cur_ins:GetPracticeID(),
            question = {
                questionID = self.cur_ins:GetQuestionID()
            },
            questionID = self.cur_ins:GetQuestionID()
        }
        self.insert_error_data = error_data
    end

    --全部答完
    if data.isComplete then
       --最后一道题答完，修改文本表现
       self.cur_ins:SetLastQABtnName(i18NStr.ai_study_academy_exercise_last_1,i18NStr.ai_study_academy_exercise_last_1)
    end
end

function M:OnMjEffectPracticeNext(data,req_data)


    if data == nil then
        return
    end
    
    local qa_data = {
        practiceID = data.progress.practiceID,
        progress = data.progress,
        question = data.question,
        result   = data.question.result,
        questionID = data.progress.questionID,
        isComplete = data.isComplete,
        isStageComplete = data.isStageComplete
    }

    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self:RefreshProgress(data.progress)
    self.rective_time = os.time()
end

function M:OnMjEffectDailyStart(_,req_data)

    local uiElemsBinder = self.uiElemsBinder
    local data = self.mahjongStudyModel:GetPxChallengeData()
    if data == nil then
        return
    end
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    local qa_data = {
        practiceID = data.progress.practiceID,
        progress = data.progress,
        question = data.question,
        result   = data.question.result,
        questionID = data.progress.questionID,
        isComplete = data.isComplete,
        isStageComplete = data.isStageComplete
    }
    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self:RefreshProgress(data.progress)
    self.rective_time = os.time()

    -- --开启倒计时了
    self:StopCountDownTimer()
    self.px_total_time = data.progress.endTime
    uiElemsBinder.timeTxt.text = DateUtil.FormatServerTime5(self.px_total_time)
    self.countDownTimer = self.timerTable:Append(function ()
           self.px_total_time = self.px_total_time - 1
           uiElemsBinder.timeTxt.text = DateUtil.FormatServerTime5(self.px_total_time)
           if self.px_total_time <= 0 then
              self:StopCountDownTimer()
              --设置超时
              self.cur_ins:SetQAResult(false)
              self.cur_ins:RefreshBtns(nil)
              local wait_txt = i18NStr.ai_study_efficiency_practice_wait_1
              --全部答完
              if data.isComplete then
                 --最后一道题答完，修改文本表现
                 wait_txt = i18NStr.ai_study_efficiency_practice_wait_2
              end
              self.cur_ins:SetPxAnswerState(false,wait_txt)
              self:StopAutoTimer()
              self.autoTimer = self.timerTable2:Append(function ()
                self:OnClickKnown()
              end,1,1)
           end
    end,1,-1)

end

function M:OnMjEffectDailyAnswer(data,req_data)
    if data == nil then
        return
    end
    self:StopCountDownTimer()
    --判断问题是否正确
    local is_true = false
    local result = data.result
    if result == 1 then
        self.cur_ins:SetQAResult(true)
        self.cur_ins:RefreshBtns(nil)
        SoundManager.Play("newcaptain_right", SoundType.UI)
        is_true = true
    else
        SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.UI)
        self.cur_ins:SetQAResult(false)
        self.cur_ins:RefreshBtns(nil)
    end
    self:RefreshProgress(data.progress)
    
    local wait_txt = i18NStr.ai_study_efficiency_practice_wait_1
    --全部答完
    if data.isComplete then
       --最后一道题答完，修改文本表现
       wait_txt = i18NStr.ai_study_efficiency_practice_wait_2
    end
    self.cur_ins:SetPxAnswerState(is_true,wait_txt)
    --自动下一题
    self:StopAutoTimer()
    self.autoTimer = self.timerTable2:Append(function ()
        self:OnClickNext()
    end,0.5,1)
end

function M:OnMjEffectDailyNext(data,req_data)

    local uiElemsBinder = self.uiElemsBinder
    if data == nil then
        return
    end
    local qa_data = {
        practiceID = data.progress.practiceID,
        progress = data.progress,
        question = data.question,
        result   = data.question.result,
        questionID = data.progress.questionID,
        isComplete = data.isComplete,
        isStageComplete = data.isStageComplete
    }

    table.insert(self.qa_datas,qa_data)
    self.qa_list_view:UpdateListData(self.qa_datas)
    self.qa_list_view:SmoothScrollTo(#self.qa_datas)
    self:RefreshProgress(data.progress)
    self.rective_time = os.time()

    -- --开启倒计时了
    self:StopCountDownTimer()
    self.px_total_time = data.progress.endTime
    uiElemsBinder.timeTxt.text = DateUtil.FormatServerTime5(self.px_total_time)
    self.countDownTimer = self.timerTable:Append(function ()
           self.px_total_time = self.px_total_time - 1
           uiElemsBinder.timeTxt.text = DateUtil.FormatServerTime5(self.px_total_time)
           if self.px_total_time <= 0 then
              self:StopCountDownTimer()
              self.cur_ins:SetQAResult(false)
              self.cur_ins:RefreshBtns(nil)
              local wait_txt = i18NStr.ai_study_efficiency_practice_wait_1
              --全部答完
              if data.isComplete then
                 --最后一道题答完，修改文本表现
                 wait_txt = i18NStr.ai_study_efficiency_practice_wait_2
              end
              self.cur_ins:SetPxAnswerState(false,wait_txt)
              self:StopAutoTimer()
              self.autoTimer = self.timerTable2:Append(function ()
                 self:OnClickKnown()
              end,1,1)
           end
    end,1,-1)

end

function M:OnMjEffectDailyEnd(data,req_data)
    if data == nil then
        return
    end
    local bg_name = "bgm_newcaptain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
    UIHelper.ShowView(UIViewDef.MahjongStudyEvaluate,data,0,nil,false,true)
    Event.Brocast(InternalEvt.mahjong_qa_end_inprocess)
    self:Close()
end

function M:OnMjEffectDailyReview(data,req_data)

    local uiElemsBinder = self.uiElemsBinder
    local px_pv_data = self.mahjongStudyModel:GetLastPxChallengePvData()
    if px_pv_data == nil then
        return
    end
    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
end

function M:OnMahjongPkDataSync()
    
    local left_id = self.pkLeft:GetUserId()
    local right_id = self.pkRight:GetUserId()

    local left_data = self.mahjongStudyModel:GetUserSyncPkData(left_id)
    local right_data = self.mahjongStudyModel:GetUserSyncPkData(right_id)

    if left_data then
        self.pkLeft:UpdatePkState(left_data)
    end
    
    if right_data then
        self.pkRight:UpdatePkState(right_data)
    end

    if left_data.status == 3 then
        --挂机
        local str = i18NStr.ai_study_academy_pk_rank_prolongedinactivity
        UIHelper.ShowView(UIViewDef.CreditSystemHangUpSmall,str,function()
            --消除挂机状态
            local is_end = self.mahjongStudyModel:GetIsPkEnd()
            if not is_end then
               self.mahjongStudyModel:mjPracticeBattleInterrupt(self.matchId)
            end
        end)
    end
end

--pk信息变更
function M:OnCmdMjPracticeBattleUserChange(data)
    local left_id = self.pkLeft:GetUserId()
    local right_id  = self.pkRight:GetUserId()
    local new_data = self.mahjongStudyModel:GetPkUserInfo(data.userId)
    if left_id == data.userId then
        self.pkLeft:UpdatePkInfo(new_data)
    else
        self.pkRight:UpdatePkInfo(new_data)
    end
end

function M:OnMjPracticeBattleQuit()
    local bg_name = "bgm_newcaptain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
    self:Close()
end

function M:OnLoginBack()
    if self.is_pk then
        local moduleId = self.mahjongStudyModel:GetPkModuleId()
        local id = self.mahjongStudyModel:GetCurMatchId()
        if id then
            self.mahjongStudyModel:mjPracticeBattleReconnectCheck(id,moduleId)  
        end
    end
end


function M:OnMahjongPkCtrl(signal,question_id)
    if signal == 1 then

        Event.Brocast(InternalEvt.mahjong_pk_close_start)
        ---->>>
        --加入题目
        local data =  self.mahjongStudyModel:GetPkQADataById(question_id)
        if data == nil then
            logError("下标越界")
            return
        end

        local qa_data = {
            practiceID      = nil,
            moduleID        = nil,
            progress        = nil,
            question        = data.question,
            result          = data.question.result,
            questionID      = data.question.questionID,
            isComplete      = false,
            isStageComplete = false,
        }
        table.insert(self.qa_datas,qa_data)
        self.qa_list_view:UpdateListData(self.qa_datas)
        self.qa_list_view:SmoothScrollTo(#self.qa_datas)

        local pass_time = 0
        if data.startTime ~= 0 then
            local net_time = CommonHelper.GetCurrSrvTime()
            pass_time = net_time - data.startTime
        end
        self.pkLeft:StartCountDown(data.limitTime - pass_time)
        self.pkRight:SetProgress(question_id)
        self.matchId = self.mahjongStudyModel:GetCurMatchId()
        self.pkLeft:SetAnswerState(0)
        self.pkRight:SetAnswerState(0)
        self.rective_time = os.time()
    elseif signal == 2 then
        --下一题
        local data =  self.mahjongStudyModel:GetPkQADataById(question_id)
        if data == nil then
            logError("下标越界")
            return
        end

        local qa_data = {
            practiceID      = nil,
            moduleID        = nil,
            progress        = nil,
            question        = data.question,
            result          = data.question.result,
            questionID      = data.question.questionID,
            isComplete      = false,
            isStageComplete = false
        }
        table.insert(self.qa_datas,qa_data)
        self.qa_list_view:UpdateListData(self.qa_datas)
        self.qa_list_view:SmoothScrollTo(#self.qa_datas)
        self.pkLeft:StartCountDown(data.limitTime - data.startTime)
        self.pkRight:SetProgress(question_id)
        self.pkLeft:SetAnswerState(0)
        self.pkRight:SetAnswerState(0)
        self.rective_time = os.time()
        self.mahjongStudyModel:ResetAllPkPlayerAnswerStatus()
    end
end

--屏幕分辨率改变
function M:OnResolutionChange()
    if self.resCdTimer then
        self.resCdTimer:Stop()
        self.resCdTimer = nil
    end
    local uiElemsBinder = self.uiElemsBinder
    self.resCdTimer = self.timerTable:Append(function ()
        local rect = uiElemsBinder.layout_banner_rtf.rect
        self.qa_list_view:SetResolution(rect.width,rect.height)
    end,0.2,1)
end

function M:OnMahjongPkAnswerTimeOut()
    if self.cur_ins then
        self.cur_ins:SetPkTimeOutState()
        self.cur_ins:RefreshBtns(nil)
    end
end

--水平测试答题
function M:OnMjPracticeGuideAnswer(data,req_data)
    if data == nil then
        return
    end

    local result_data = data.result
    if result_data.result == 1 then
        self.cur_ins:SetQAResult(true)
        self.cur_ins:RefreshBtns(BtnState.Next)
        SoundManager.Play("newcaptain_right", SoundType.UI)
    else
        SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.UI)
        self.cur_ins:SetQAResult(false)
        local is_match = self.cur_ins:IsMatch()
        if is_match then
            if self.cur_ins.has_match_error then
                self.cur_ins:RefreshBtns(BtnState.Error) 
            else
                self.cur_ins:RefreshBtns(BtnState.Next) 
            end
        else
            self.cur_ins:RefreshBtns(BtnState.Error)
        end    
    end

    if data.isComplete then
        self.cur_ins:SetLastQABtnName(i18NStr.ai_study_academy_exercise_last_2,i18NStr.ai_study_academy_exercise_last_2)
    end
end

--答题完成，获取评价
function M:OnGetMjPracticeResult(data,req_data)
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.MahjongStudyEvaluate,data,self.old_chapter_idx)
    Event.Brocast(InternalEvt.mahjong_qa_end_inprocess)
    self:Close()
end

function M:UpdateTestTag(stage)
    local uiElemsBinder = self.uiElemsBinder
    if stage == 1 then
        --测试题目
        uiElemsBinder.expNode:SetActive(false)
        uiElemsBinder.testNode:SetActive(true)
    else
        --隐藏题目
        uiElemsBinder.expNode:SetActive(true)
        uiElemsBinder.testNode:SetActive(false)
    end
end

function M:OnClickPreviewNext()
    --下一题
    local jump_idx = self.cur_idx + 1
    if jump_idx > self.maxPreviewCount then
        --显示结算
        jump_idx = 1
    end
    if self.qa_datas[jump_idx] then
        self.qa_list_view:SmoothScrollTo(jump_idx,true)
    end
end

function M:RefreshPreBtn(idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.nextDoneBtn:SetActive(false)
    uiElemsBinder.progressVal.text = string.format("%s/%s",idx,self.maxPreviewCount)
end

function M:RefreshErrorBtn()
    local uiElemsBinder = self.uiElemsBinder
    if #self.error_qa_idxs <= 0 or (#self.error_qa_idxs == 1 and self.error_qa_idxs[self.error_idx] == self.cur_idx) then
        local img1 = uiElemsBinder.nextErrorBtn:GetComponent("Image")
        img1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestPk","bottom_bluebutton_image2")
        img1.raycastTarget = false
        local img2 = uiElemsBinder.previousErrorBtn:GetComponent("Image")
        img2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestPk","bottom_bluebutton_image2")
        img2.raycastTarget = false
    else
        local img1 = uiElemsBinder.nextErrorBtn:GetComponent("Image")
        img1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestPk","bottom_bluebutton_image")
        img1.raycastTarget = true
        local img2 = uiElemsBinder.previousErrorBtn:GetComponent("Image")
        img2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestPk","bottom_bluebutton_image")
        img2.raycastTarget = true
    end
end

function M:OnClickPreviewPrevious()
    --上一题
    local jump_idx = self.cur_idx - 1
    if jump_idx <= 0 then
        jump_idx = self.maxPreviewCount
    end
    self.qa_list_view:SmoothScrollTo(jump_idx,false)
end

function M:OnClickNextDone()
    self:OnClickClose()
end

function M:OnClickPreviewError()
    local jump_idx = self.error_idx - 1
    if jump_idx <= 0 then
        jump_idx= #self.error_qa_idxs
    end
    local qa_idx = self.error_qa_idxs[jump_idx]
    self.qa_list_view:SmoothScrollTo(qa_idx,false)
end

function M:OnClickNextError()
    local jump_idx = self.error_idx + 1
    if jump_idx > #self.error_qa_idxs then
        jump_idx = 1
    end
    local qa_idx = self.error_qa_idxs[jump_idx]
    self.qa_list_view:SmoothScrollTo(qa_idx,true)
end

function M:RefreshPreviewPage(jump_idx)
   --加入题目s
   if self.is_review_paixiao then
    
        for idx = 1,self.maxPreviewCount do
            local data = self.mahjongStudyModel:GetPxPvQADataByIdx(idx)
            local qa_data = {
                practiceID = data.progress.practiceID,
                progress = data.progress,
                question = data.question,
                result   = data.question.result,
                questionID = data.progress.questionID,
                isComplete = data.isComplete,
                isStageComplete = data.isStageComplete
            }
            table.insert(self.qa_datas,qa_data)
            local player_choice = self.mahjongStudyModel:GetPxPvChoiceById(data.progress.questionID)
            local is_answer = true
            if #player_choice.choice <= 0 and (player_choice.result ~= 1 and player_choice.result ~= 2) then
                is_answer = false
            end
            
            if player_choice.result == 2 or is_answer == false  then
                table.insert(self.error_qa_idxs,idx)
            end
        end

   else
        for idx = 1,self.maxPreviewCount do
            local data =  self.mahjongStudyModel:GetPKQADataByIdx(idx)
            local qa_data = {
                practiceID      = nil,
                moduleID        = nil,
                progress        = nil,
                question        = data.question,
                result          = data.question.result,
                questionID      = data.question.questionID,
                isComplete      = false,
                isStageComplete = false
            }
            table.insert(self.qa_datas,qa_data)
            local player_choice = self.mahjongStudyModel:GetPkChoiceById(data.question.questionID)

            local is_answer = true
            if #player_choice.choice <= 0 and (player_choice.result ~= 1 and player_choice.result ~= 2) then
                is_answer = false
            end

            if player_choice.result == 2 or is_answer == false  then
                table.insert(self.error_qa_idxs,idx)
            end
        end
   end

   self.qa_list_view:UpdateListData(self.qa_datas)
   self.qa_list_view:SmoothScrollTo(jump_idx)
end

function M:OnClickPreviewTip()
    self:OnClickTip()
end

function M:StopCountDownTimer()
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

function M:StopAutoTimer()
    if self.autoTimer then
        self.autoTimer:Stop()
        self.autoTimer = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.helpTxt.text          = i18NStr.HELP
    uiElemsBinder.errorRep.text         = i18NStr.ai_study_mahjong_learning_question_wrong
    uiElemsBinder.expTxt.text           = i18NStr.ai_study_academy_test_1
    uiElemsBinder.expDes.text           = i18NStr.ai_study_academy_test_2
    uiElemsBinder.testTxt.text          = i18NStr.ai_study_academy_test
    uiElemsBinder.previousTxt.text      = i18NStr.ai_study_academy_pk_review_last
    uiElemsBinder.nextTxt.text          = i18NStr.ai_study_academy_pk_review_next
    uiElemsBinder.noAnswerTxt.text      = i18NStr.ai_study_academy_pk_review_noanswer
    uiElemsBinder.nextDoneTxt.text      = i18NStr.ai_study_academy_pk_review_yes
    uiElemsBinder.previousErrorTxt.text = i18NStr.ai_study_academy_pk_review_last_wrong
    uiElemsBinder.nextErrorTxt.text     = i18NStr.ai_study_academy_pk_review_next_wrong
    uiElemsBinder.challengeTxt.text     = i18NStr.ai_study_efficiency_practice_daily
    
    if self.pkLeft then
        self.pkLeft:UpdateLanguage()
    end

    if self.pkRight then
        self.pkRight:UpdateLanguage()
    end
end

return M
