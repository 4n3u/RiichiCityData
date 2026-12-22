local TimerTable = require "Common/TimerTable"
local InfoComp   = require "UIView/MahjongStudy/PlayerInfo"
local M          = class()

local PkState = {
    NotFinish     = 0, --未完成
    CorrectAnswer = 1, --回答正确
    WrongAnswer   = 2, --回答错误
    TimeOut       = 3, --超时
}

local ColorNormal = Color.New(172 / 255,227 / 255,251 / 255,1)
local ColorDanger = Color.New(255 / 255,216 / 255,62 / 255,1)


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.timerTable           = nil
    self.infoLeft             = nil
    self.infoRight            = nil
    self.is_me                = false
    self.countDownTimer       = nil
    self.less_time            = 0 --剩余时间
    self.state                = PkState.NotFinish
    self.data                 = nil
    self.asId                 = nil
    self.is_offline           = false -- 是否掉线
    self.maxCount             = 0
    self:InitEvent()
    self:Init()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.timerTable = TimerTable.new()
    elemsBinder.score.text = ""
    elemsBinder.progressVal.text = ""
    elemsBinder.countDown.text = ""
    elemsBinder.name.text  = ""
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:SetData(data,is_me)
    local elemsBinder = self.elemsBinder
    self.data = data
    self.is_me = is_me
    local user_info = data.info
    elemsBinder.name.text = user_info.nickname
    elemsBinder.head.sprite = UIHelper.LoadCustomHead(user_info.headID,user_info.roleID, user_info.skinID, user_info.model,self.uiResLoaderCmptCache);
    CommonHelper.SetAvatarFrame(user_info.profileFrameID,elemsBinder.avatar)
    --分数-头像
    self:UpdatePkState(data)
end

function M:GetUserId()
    return self.data.info.userID
end

function M:SetMaxCount(count)
    self.maxCount = count
end

--刷新pk数据
function M:UpdatePkInfo(data)
    local elemsBinder = self.elemsBinder
    elemsBinder.score.text = data.score
    if data.result ~= nil then
        if data.result == 2 then --答错 
            self:SetAnswerState(PkState.WrongAnswer)
        elseif data.result == 1 then --答对
            self:SetAnswerState(PkState.CorrectAnswer)
        end
    end
end

--刷新pk状态
function M:UpdatePkState(data)
    local elemsBinder = self.elemsBinder
    elemsBinder.score.text = data.score
    if data.status == 3 then  --挂机
        self.is_offline = true
    elseif data.status == 2 then --退出
        self.is_offline = true
    else
        self.is_offline = false    
    end
    elemsBinder.offlineBg:SetActive(self.is_offline)
    if self.is_offline then
        self:SetAnswerState(PkState.TimeOut)
    end
end

function M:StartCountDown(all_time)
    self.less_time = all_time
    self:StopCountDown()
    self.countDownTimer = self.timerTable:Append(function ()
        self.less_time = self.less_time - 1
        self:UpdateTimeDisplay()
        if self.less_time <= 0 then
            Event.Brocast(InternalEvt.mahjong_pk_answer_timeout)
        end

        if self.less_time ==  5 then
            local _,_ ,id = SoundManager.PlayWithPath("mahjongstudy", "countdown", SoundType.UI)
            self.asId  = id
        end
    end,1,all_time)
    self:UpdateTimeDisplay()
end

function M:SetProgress(cur)
    local elemsBinder = self.elemsBinder
    elemsBinder.progressVal.text = string.format("%s/%s",cur,self.maxCount)
end

function M:UpdateTimeDisplay()
    local elemsBinder = self.elemsBinder
    if self.less_time <= 5 then
        elemsBinder.outLine:SetActive(true)
        elemsBinder.countDown.color = ColorDanger
    else
        elemsBinder.outLine:SetActive(false)
        elemsBinder.countDown.color = ColorNormal
    end
    elemsBinder.countDown.text = DateUtil.FormatServerTime5(self.less_time)
end

function M:SetCountDownActive(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.timeBg.gameObject:SetActive(flag)
end

function M:SetProgressActive(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.progressBg.gameObject:SetActive(flag)
end


function M:GetLessTime()
    return self.less_time
end

function M:StopCountDown()    
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
        if self.asId then
            SoundManager.StopAudioById(self.asId)
            self.asId = nil
        end
    end
end

function M:SetAnswerState(state)

    self.state = state
    local elemsBinder = self.elemsBinder
    local state_bg_name = ""
    if state == PkState.NotFinish then
        state_bg_name = "top_play_01_frame_nor"
    elseif state == PkState.CorrectAnswer then
        state_bg_name = "top_play_02_frame_right"
        elemsBinder.animator:Play("")
        elemsBinder.animator:Play("Score_correctAnim")
    elseif state == PkState.WrongAnswer then
        state_bg_name = "top_play_02_frame_wrong"
        elemsBinder.animator:Play("")
        elemsBinder.animator:Play("Score_wrongAnim")
    elseif state == PkState.TimeOut then
        state_bg_name = "top_play_01_frame_pass"
    end
    elemsBinder.stateBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestPk",state_bg_name)
end

function M:SetOffLine(flag)
    local elemsBinder = self.elemsBinder

end

function M:GetPkState()
    return self.state
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDown()
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

return M