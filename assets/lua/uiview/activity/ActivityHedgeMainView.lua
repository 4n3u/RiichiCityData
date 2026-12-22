--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/18 18:47:18
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

local function get_time_str(timestamp)
    return os.date("%Y/%m/%d", timestamp)
end

local function get_less_day(time)
    -- body
    if time <= 0 then
        return 0,0
    end
    local day = math.floor(time / (24 * 60 * 60))
    local hour = math.floor(time  / (60 * 60))
    if hour <= 0 then
        hour = 1
    end
    return day,hour
end

function M:ctor()
end

function M:OnInit(viewGo)
    
end

-- hedge_type 跳转的活动类型
function M:OnShow(activity_data,hedge_type)
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    local uiElemsBinder = self.uiElemsBinder
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)  
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activityTaskView = self:CreateChildView(nil, UISubViewDef.ActivityHedgeTask, uiElemsBinder.taskContent)
    self.activityShopView = self:CreateChildView(nil, UISubViewDef.ActivityHedgeShop, uiElemsBinder.shopContent)
    self.activityLuckView = self:CreateChildView(nil, UISubViewDef.ActivityHedgeLuck, uiElemsBinder.luckContent)
    self.openSequence = {} --打开记录
    self.bagpackModel:userItemList()
    --self.activityModel:userGameProgress(activity_data.activityId)
    self.activityModel:userDrawProgress(activity_data.activityId)
    self.activityModel:gameActivityInfo(activity_data.activityId);
    self:RefreshActivityTimeShow()
    self:RefreshLeftNum()
    ---红点
    self.taskRedPoint = false
    self.exRedPoint = false
    self.drawRedPoint = false
    --再一次请求数据！！！
    self.activityModel:activityList()
    self.addTimer = nil
    self.is_activity_end = false
    self.refresh_ex_show = false
    self:RefreshPoster()
    self:PlayActMusic();
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.hallBtn,self.OnClickHall)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipsBtn,self.OnClickTips)
    
    UITools.AddSelfClickHandle(self,uiElemsBinder.taskBtn,self.OnClickTask)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.luckBtn,self.OnClickLuck)
    Event.AddSelfListener(self, NetEvt.userGameProgress, self.OnUserGameProgress)
    Event.AddSelfListener(self, NetEvt.userDrawProgress, self.OnUserGameProgress)
    Event.AddSelfListener(self, NetEvt.gameActivityInfo, self.RefreshRedPoint)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)

    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.refreshDraw, self.OnUserGameProgress)
end

function M:OnUserItemList(data, req_data)
    self:RefreshLeftNum()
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
    if self.addTimer ~= nil then
        self.addTimer:Stop()
        self.addTimer = nil
    end
    GameHelper.PlayDefaultBGM()
    self.activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:GetActivityData()

    return self.activity_data
end

--点击关闭界面
function M:OnClickClose()

    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.taskContent.activeSelf then
        uiElemsBinder.taskContent:SetActive(false)
        return
    end

    if uiElemsBinder.shopContent.activeSelf then
        uiElemsBinder.shopContent:SetActive(false)
        return 
    end

    if uiElemsBinder.luckContent.activeSelf then
        uiElemsBinder.luckContent:SetActive(false)
        return
    end
    self:Close()
end

--返回大厅
function M:OnClickHall()

    local actwinShow = GameModules.UIMgr:IsViewShow(UIViewDef.Activity)
    if actwinShow then
        GameModules.UIMgr:CloseView(UIViewDef.Activity.viewName)
    end
    self:Close()
end

function M:OnClickTips()

    UIHelper.ShowView(UIViewDef.ActivityHedgeTip,self.activity_data)
end

function M:OnClickTask()
    CommonHelper.GameFlowLog("activity_SecretTravel_task_display")
    if self.is_activity_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self:Close()
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    if not self.activityTaskView.IsShow then
        self.activityTaskView:Show(self.activity_data)
    else
        uiElemsBinder.taskContent:SetActive(true)
    end
    uiElemsBinder.shopContent:SetActive(false)
    uiElemsBinder.luckContent:SetActive(false)
end

function M:OnClickShop()
    CommonHelper.GameFlowLog("activity_SecretTravel_store_display")
    if self.is_activity_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self:Close()
        return 
    end

    local uiElemsBinder = self.uiElemsBinder
    if not self.activityShopView.IsShow then
     
        self.activityShopView:Show(self.activity_data)
    else
        uiElemsBinder.shopContent:SetActive(true)
    end
    uiElemsBinder.taskContent:SetActive(false)
    uiElemsBinder.luckContent:SetActive(false)

    --登录查看红点
    if self.activityModel:GetRedPointSee() == false and self.exRedPoint then
        --查看后不在显示
        log("1111")
        self.activityModel:SetRedPointSee(true)
        uiElemsBinder.shopRedPoint:SetActive(false)        
        local send = not( self.taskRedPoint or self.drawRedPoint)
        self.activityModel:SetHedgeActivityRedPoint(false,send) 
    end
end

function M:OnClickLuck()
    CommonHelper.GameFlowLog("activity_SecretTravel_lucky_display")
    if self.is_activity_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self:Close()
        return 
    end

    local uiElemsBinder = self.uiElemsBinder
    if not self.activityLuckView.IsShow then
        self.activityLuckView:Show()
    else
        uiElemsBinder.luckContent:SetActive(true)
    end
    uiElemsBinder.taskContent:SetActive(false)
    uiElemsBinder.shopContent:SetActive(false)
end

--刷新红点
function M:RefreshRedPoint(data)

    --------------------任务红点
    --local game_progress_data = self.activityModel:GetGameProgressData()
    --if game_progress_data == nil then
    --    return
    --end

    --local task_progress = game_progress_data.cumulativeProgress
    local taskPoint = data.taskRedPoint;
    --for k,v in pairs(task_progress or {}) do
    --    if v.status == EnumDefine.TaskStatus.Finish then
    --        taskPoint = true
    --        break
    --    end
    --end
    self.uiElemsBinder.taskRedPoint:SetActive(taskPoint)
    --------------------兑换红
    --local exchange_progress = game_progress_data.exchangeList
    --local exchange_list = self.activity_data.gameActivity.exchangeList
    local exPoint = data.exchangeRedPoint;
    --for k,item in ipairs(exchange_list) do
    --
    --    local progress_data = exchange_progress[k]
    --    if item.netIdx then
    --        progress_data = exchange_progress[item.netIdx]
    --    end
    --    local hasNum = self.bagpackModel:GetItemNum(item.originItemId)
    --
    --    if hasNum >= item.originItemNum and not (progress_data.dailyTimes >= progress_data.maxDailyTimes or progress_data.times >= progress_data.maxTimes)  then
    --        exPoint = true
    --        break
    --    end
    --end

    if self.activityModel:GetRedPointSee() == true then
        exPoint = false
    end
    
    self.uiElemsBinder.shopRedPoint:SetActive(exPoint)
    --------------------抽卡红点
    local drawPoint = data.discountRedPoint;
    --local draw_progress_data = self.activityModel:GetDrawProgressData()
    --if draw_progress_data then
    --    if draw_progress_data.canDraw then
    --        drawPoint = true
    --    end
    --end

    self.taskRedPoint = taskPoint
    self.exRedPoint = exPoint
    self.drawRedPoint = drawPoint
    self.uiElemsBinder.luckRedPoint:SetActive(drawPoint)
    Event.Brocast(InternalEvt.activity_redpoint, taskPoint, exPoint,drawPoint)
end

function M:OnUserGameProgress()
    --刷新任务红点
   --self:RefreshRedPoint()
   self:RefreshLeftNum()
end

function M:RefreshActivityTimeShow(curTime)

    local activityEntime = self.activity_data.endTime
    local activtyStarttime = self.activity_data.startTime
    local receiveStartTime = self.activity_data.receiveStartTime
    local receiveEndTime = self.activity_data.receiveEndTime

    --是否是兑换时间
    local is_received_time = self.activity_data.currentTime >= self.activity_data.endTime 
    -- log("self.activity_data.endTime %s",get_time_str(self.activity_data.endTime))
    -- log("self.activity_data.currentTime %s",get_time_str(self.activity_data.currentTime))
    local entime = activityEntime
    local starttime = activtyStarttime
    local currentTime = curTime or self.activity_data.currentTime
    local title = i18NStr.ACTIVITY_END_TIME
    if is_received_time then
        entime = receiveEndTime
        starttime = receiveStartTime
        title = i18NStr.ACTIVITY_EX_TIME
    end
    -- log("entime - starttime = %s",currentTime + 60 * 60 * 5  - currentTime)
    local less_day,less_hour = get_less_day(entime  - currentTime)
    -- log("the less day is %s",tostring(less_hour))
    if less_day and less_day >= 1 then
        self.uiElemsBinder.activityEndTimeTxt.text = string.format(i18NStr.ACTIVITY_LEFT_DAY,less_day)
    else
        self.uiElemsBinder.activityEndTimeTxt.text = string.format(i18NStr.ACTIVITY_LEFT_HOURS,less_hour)
    end
    self.uiElemsBinder.exchangeTimeTxt.text = string.format("%s：%s",title,get_time_str(entime))
end

function M:RefreshLeftNum()
    --local progress_data = self.activityModel:GetGameProgressData()
    --if progress_data then
    --    local leftNum = progress_data.leftNum
    --    self.uiElemsBinder.numTxt.text = string.format("x%s",leftNum)
    --end
    local has_num = self.bagpackModel:GetItemNum(10070)
    self.uiElemsBinder.numTxt.text = string.format("%s",has_num)
end

function M:OnActivityList(data,req_data)

    self.activity_data = self.activityModel:GetHedgeActivity()
    if self.activity_data == nil then
        self:Close()
        return
    end

    self:RefreshActivityTimeShow()
    
    if self.addTimer then
        self.addTimer:Stop()
        self.addTimer = nil
    end
    self.curTime = self.activity_data.currentTime
    self.addTimer = self.timerTable:Append(function()
        self.curTime = self.curTime + 1
        if self.curTime >= self.activity_data.endTime and self.refresh_ex_show == false then
            self:RefreshActivityTimeShow(self.curTime)
            self.refresh_ex_show = true
        end
        if self.curTime >= self.activity_data.receiveEndTime then
            self.is_activity_end = true
            self.addTimer:Stop()
        end
    end,1,-1)
end

function M:GetCurTime()

    return self.curTime
end

function M:IsActivityEnd()
    return self.is_activity_end
end

function M:RefreshPoster()
    if self.activity_data == nil then
        return
    end
    local curTime = self.activity_data.currentTime
    local startTime = self.activity_data.startTime
    local lesstime = curTime - startTime
    local day,hours = get_less_day(lesstime)
    if day and day >= 10 then
        self.uiElemsBinder.poster2:SetActive(true)
        self.uiElemsBinder.poster:SetActive(false)
    end
end

function M:PlayActMusic()
    local bg_name = "bg_hedge_secret"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.activityInfoDescTxt.text = i18NStr.ACTIVITY_EXT_TIP
    uiElemsBinder.limitTxt.text = i18NStr.ACTIVITY_LESS_COUNT
end




return M
