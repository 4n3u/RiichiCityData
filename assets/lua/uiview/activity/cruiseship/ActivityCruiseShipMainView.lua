--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/26 10:28:21
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local BubbleTime = 5
local StaticTime = 12
local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end
local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

local ActionType = {
    EnterMain = 1,
    ClickRole = 2,
    Static = 3,
    EnterTask = 4,
}

local ConditionType = {
    None = 0 ,
    HasRec = 1,
    CanRoll = 2
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.cruiseShipModel = GameModules.ModelMgr:GetModel(EModelType.CruiseShipModel)
    self.curTime = 0
    self.timerTable = nil
    self.activity_id = nil
    self.bubble_timer = nil
    self.static_timer = nil
    self.count_down_timer = nil
    self.is_activity_end = false
    self.refresh_ex_show = false
    self.is_enter = true
end

function M:OnShow(activity_data)

    if activity_data == nil then
        self:Close()
        return 
    end
    self.timerTable = TimerTable.new()
    self.showTable = TimerTable.new()
    self.curTime = activity_data.currentTime
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    self.cruiseShipModel:turnTableUser(self.activity_id)
    self:RefreshBaseInfo()
    self:PlayActBgMusic()
    if self.cruiseShipModel:PopStart() == false then
        UIHelper.ShowView(UIViewDef.ActivityCruiseShipStart)
        self.cruiseShipModel:DoneStart()
    else
        SoundManager.PlayWithPathByRole(EResType.Audios_cruiseship,"voice_hello",SoundType.RoleAct,10016)
    end
    if activity_data.currentTime >= activity_data.endTime then
        self.refresh_ex_show = true
        self.cruiseShipModel:SetIsExTime(true)
    end
    self.activityModel:activityList()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.luckBtn, self.OnClickLuck)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleGo, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBg, self.OnClickCurrency)
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, InternalEvt.turnTableUser, self.OnTurnTableUser)
    Event.AddSelfListener(self, InternalEvt.jumpToTurnTable, self.OnJumpToTurnTable)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:activityList()
    self:ReplayBgMusic()
end

--界面销毁
function M:OnDestroy()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.showTable ~= nil then
        self.showTable:Clear()
        self.showTable = nil
    end
    
    self:StopCountDownTimer()
    self:StopBubbleTimer()
    self:StopStaticTime()
end

-------------------------------------------------------------

function M:StopStaticTime()
    if self.static_timer then
        self.static_timer:Stop()
        self.static_timer = nil
    end
end

function M:StopBubbleTimer()
    if self.bubble_timer then
        self.bubble_timer:Stop()
        self.bubble_timer = nil
    end
end

function M:PlayStory(action)
    local progress = self.cruiseShipModel:GetCurProgress()
    local has_task_can_rec,can_roll = self.cruiseShipModel:GetCurConditionFlag()
    local condition = ConditionType.None
    if can_roll then
        condition = ConditionType.CanRoll
    end

    if has_task_can_rec then
        condition = ConditionType.HasRec
    end
    local cfgs = self.cruiseShipModel:GetActorSayConfig(progress,action,condition)
   
    --如果在任务，如果可转转盘 忽略    
    if cfgs then
        math.randomseed(tostring(os.time()):reverse():sub(1,6))
        local random_idx = math.random(1,#cfgs) 
        local cfg = cfgs[random_idx]
        if cfg then
            local uiElemsBinder = self.uiElemsBinder
            uiElemsBinder.bubbleTxt.text = i18NStr[cfg.key]
            uiElemsBinder.bubble:SetActive(true)
            uiElemsBinder.bubbleAnim:Update(0)
            self.bubble_timer = self.showTable:Append(function()
                uiElemsBinder.bubble:SetActive(false)
             
            end,BubbleTime,1)

            self.static_timer = self.showTable:Append(function()
                self:PlayStory(ActionType.Static)
            end,StaticTime,1)
        end
    end

end

function M:OnClickRole()
    self:StopBubbleTimer()
    self:StopStaticTime()
    self:PlayStory(ActionType.ClickRole)
end

function M:OnClickCurrency(go)
    local id = 10036
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTask()
    UIHelper.ShowView(UIViewDef.ActivityCruiseShipTask,self.activity_data)
    CommonHelper.GameFlowLog("activity_goldship_quests_click")
end

function M:OnClickLuck()
    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return
    end 
    UIHelper.ShowView(UIViewDef.ActivityCruiseShipTurntable,self.activity_data)
    CommonHelper.GameFlowLog("activity_goldship_wheel_click")
end

function M:OnClickHelp()
    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return
    end 
    UIHelper.ShowView(UIViewDef.ActivityCruiseShipTip,self.activity_data)
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:OnActivityList()
    local data = self.activityModel:GetAimActivity(self.activity_id)
    if data then
        self.activity_data = data
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:OnTurnTableUser()

    if self.is_enter then
       self:PlayStory(ActionType.EnterMain)
       self.is_enter = false
    end
    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = main_page_data.coinNum
    uiElemsBinder.taskRedPoint:SetActive(main_page_data.taskRed or false)
    uiElemsBinder.luckRedPoint:SetActive(main_page_data.turntableRed or false)
end

function M:OnJumpToTurnTable()
    self:OnClickLuck()
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activityModel:GetAimActivity(self.activity_id)
        if aim_act then
            self:StopCountDownTimer()
            self.curTime = aim_act.currentTime
            self.count_down_timer = self.timerTable:Append(function()
                self.curTime = self.curTime + 1
                if self.curTime >= aim_act.endTime and self.refresh_ex_show == false then
                    self.refresh_ex_show = true
                    --兑换期间
                    self.cruiseShipModel:SetIsExTime(true)
                end
                if self.curTime >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountDownTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:ShowActEndNotice()
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self:Close()
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local time_start = get_time_desc2(self.activity_data.startTime)
    local time_close = get_time_desc(self.activity_data.receiveEndTime)
    local time_end = get_time_desc(self.activity_data.endTime)
    uiElemsBinder.exTime.text = string.format("%s ~ %s",time_start,time_close)
    uiElemsBinder.timeStart.text = time_start
    uiElemsBinder.timeEnd.text = time_end
end

function M:ReplayBgMusic()
    GameHelper.PlayDefaultBGM()
end

function M:PlayActBgMusic()

   local bg_name = "bgm_event_goldShip"
   if not SoundManager.IsPlayActBgMusic(bg_name) then
       SoundManager.PlayWithPath(EResType.Audios_cruiseship, bg_name, SoundType.back, true)
   end  
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
