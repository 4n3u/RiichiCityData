--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/2/2 15:37:19
    Comment: 信誉系统-局外惩罚弹窗
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
    self.leftTime = 1
end

function M:OnInit(viewGo)
    self.timerTable = TimerTable.new()
    ---@type CreditSystemModel
    self.is_tw = false
    self.creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
end

function M:OnShow(matchID, banUntil,is_tw)
    self.matchID = matchID
    self.banUntil = banUntil or 0
    self.is_tw = is_tw
    self.creditSystemModel:violationPage()
    local eventStr = UIHelper.CreateEventKey("time_out_popup");
    CommonHelper.GameFlowLog(eventStr);
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sureBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.logoutBtn, self.OnClickLogout)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tournamentBtn, self.OnClickTournament)
    UITools.AddSelfClickHandle(self, uiElemsBinder.oneRoundFightBtn, self.OnClickOneRoundFight)
    
    Event.AddSelfListener(self, InternalEvt.violationPage, self.violationPage)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.leftTime <= 0 and self.data.matchBanDuration == 0 then
        if self.data.honorLevel > 1 then
            self.creditSystemModel.canMatch = true
        end
        if self.data.honorLevel > 3 then
            self.creditSystemModel:clearViolation()            
        end
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:violationPage(data)
    self.data = data
    local uiElemsBinder = self.uiElemsBinder
    local violationTimeStr = DateUtil.FormatServerTime6(data.violationTime)
    local leftCount = data.levelRecoverCount - data.userRecoverCount
    local banDayNum = data.banDayNum or "--"
    if data.action == EnumDefine.ViolationAction.Cheat then
        self.content = string.format(i18NStr.reputation_text_006, violationTimeStr,banDayNum, "%s")
        uiElemsBinder.logoutBtn:SetActive(true)
    elseif data.action == EnumDefine.ViolationAction.PartnerCheat then
        self.content = string.format(i18NStr.reputation_text_007, violationTimeStr,banDayNum, "%s")
        uiElemsBinder.logoutBtn:SetActive(true)
    elseif data.honorLevel == 1 then
        self.content = string.format(i18NStr.reputation_text_010, leftCount)
        uiElemsBinder.level1BtnGroupObj:SetActive(true)
        uiElemsBinder.btnGroupObj:SetActive(false)
    elseif data.matchBanDuration > 0 then
        local actionStr = self.creditSystemModel:GetViolationActionDes(data.action)
        self.content = string.format(i18NStr.reputation_text_005, violationTimeStr, actionStr, actionStr, "%s", data.honorLevel, data.honorPoint)
    elseif data.honorLevel == 2 then
        self.isDelayQueue = true
        self.content = string.format(i18NStr.reputation_text_009, "%s", leftCount)
    elseif data.honorLevel == 3 then
        self.isDelayQueue = true
        self.content = string.format(i18NStr.reputation_text_008, "%s", leftCount)
    elseif data.warning or data.action ~= 0 then
        local actionStr = self.creditSystemModel:GetViolationActionDes(data.action)
        self.content = string.format(i18NStr.reputation_text_004, violationTimeStr, actionStr, actionStr)
        if data.action ~= 0 and data.warning == false then
            self.isDelayQueue = true
        end
    else
        logError('CreditSystem.violationPage数据异常：'..TableUtil.ToString(data))
        self:Close()
        return
    end
    self.leftTime = data.matchBanDuration
    if data.matchBanDuration > 0 or self.banUntil > 0 then
        if self.banUntil ~= 0 then
            data.matchBanDuration = self.banUntil - CommonHelper.GetCurrSrvTime()
            self.leftTime = data.matchBanDuration
        end
        self:SetActive(true)
        local day  = DateUtil.GetTimeStep(data.matchBanDuration)
        if day > 0 then
            self.content = string.format(self.content, day..i18NStr.act_lycoris_countdown_day)
        else
            self.targetTime = CommonHelper.GetCurrSrvTime() + data.matchBanDuration
            self:OnRefreshTime()
            self.timerTable:Append(self.OnRefreshTime, 1, -1, self)          
            return
        end
    elseif data.matchWaitingDuration > 0 then
        self:SetActive(true)
        self.targetTime = CommonHelper.GetCurrSrvTime() + data.matchWaitingDuration
        self:OnRefreshTime()
        self.timerTable:Append(self.OnRefreshTime, 1, -1, self)
        self:NotifyDelayQueue()
        return
    else
        if self.isDelayQueue then --延时排队完直接进入游戏
            local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
            if self.is_tw then
                lobbyModel:startTwStage(self.matchID)
            else
                lobbyModel:startStage(self.matchID)
            end
      
            self:Close()
            return
        end
        self:SetActive(true)
        self.content = string.format(self.content, '00:00:00')
    end
    uiElemsBinder.descText.text = self.content
end

function M:OnRefreshTime()
    self.leftTime = self.targetTime - CommonHelper.GetCurrSrvTime()
    if self.leftTime < 0 then
        self:Close()
        return
    end
    self.uiElemsBinder.descText.text = string.format(self.content, DateUtil.FormatTime2HMS(self.leftTime))
end

function M:NotifyDelayQueue()
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddDelayQueueStage(self.matchID, self.targetTime,self.is_tw)
    Event.Brocast(InternalEvt.creditDelayQueue, self.targetTime)
end

function M:SetActive(isActive)
    self.uiElemsBinder.animRootObj:SetActive(isActive)
    self.uiElemsBinder.mask:SetActive(isActive)
end

function M:OnClickClose()
    if CommonHelper.IsInGameScene() then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game ~= nil then
            game:SetTableHosting(false)
        end
        local eventStr = UIHelper.CreateEventKey("time_out_popup_return");
        CommonHelper.GameFlowLog(eventStr);
    end
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickLogout()
    self:Close()
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local login_data = sdkModel:GetLoginData()
    local contact_email = login_data.cancelContactEmail
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass then
        local content = DateUtil.TransDefaultTime(i18NStr.ACCOUNT_DELETE_STAT1,login_data.cancelEndAt)
        UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, i18NStr.COMMON_NAME_QUXIAO, nil, i18NStr.ACCOUNT_DELETE_CANCLE_BTN, nil, nil, function()
            GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccountApply()
        end)
    elseif login_data.user.status == EnumDefine.UserStatus.ApplyReject then
        local content = string.format(i18NStr.ACCOUNT_DELETE_STAT2, contact_email)
        UIHelper.ShowView(UIViewDef.CommonPopupConfirm, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, nil, i18NStr.COMMON_NAME_OK)
    else
        UIHelper.ShowView(UIViewDef.AccountDelete)
    end
end

--大会战
function M:OnClickTournament()
    self:Close()
    UIHelper.ShowView(UIViewDef.TournamentOffice)
end

--一局房
function M:OnClickOneRoundFight()
    self:Close()
    UIHelper.ShowView(UIViewDef.ActivityOneRoundFight)    
end

return M
