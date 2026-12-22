--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/26 10:28:27
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local TaskStatus = EnumDefine.TaskStatus

local BubbleTime = 5
local StaticTime = 12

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

local get_time_hours = function(timestamp)
    if timestamp == nil then
        return "null"
    end
    return os.date("%H:%M", timestamp)
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.cruiseShipModel = GameModules.ModelMgr:GetModel(EModelType.CruiseShipModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.task_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.activity_data = nil
    self.activity_id = nil
    self.static_timer = nil
    self.bubble_timer = nil
    self.timerTable = nil
end

function M:OnShow(activity_data)
    if activity_data then
        self.activity_id = activity_data.activityId
    end
    self.activity_data = activity_data
    self.timerTable = TimerTable.new()
    self.cruiseShipModel:turnTableUser(self.activity_id)
    self:PlayStory(ActionType.EnterTask)
    self:OnUpdateTaskInfo()
    self:OnTurnTableUser()
    SoundManager.PlayWithPathByRole(EResType.Audios_cruiseship,"voice_huanying",SoundType.RoleAct,10016)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleGo, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBg, self.OnClickCurrency)
    Event.AddSelfListener(self, InternalEvt.turnTableReceiveAward, self.OnTurnTableReceiveAward)
    Event.AddSelfListener(self, InternalEvt.turnTableUser, self.OnTurnTableUser)
    Event.AddSelfListener(self, InternalEvt.updateTaskInfo, self.OnUpdateTaskInfo)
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
    self:StopStaticTime()
    self:StopBubbleTimer()
end

--界面销毁
function M:OnDestroy()
    
end

----------------------------------------------------------------------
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

            self.bubble_timer = self.timerTable:Append(function()
                uiElemsBinder.bubble:SetActive(false)
            end,BubbleTime,1)

            self.static_timer = self.timerTable:Append(function()
                self:PlayStory(ActionType.Static)
            end,StaticTime,1)
        end
    end
end


function M:OnClickClose()
    self:Close()
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.ActivityCruiseShipTip,self.activity_data)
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

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.rewards[1], self.OnClickGoodsItem, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    local color_format = task_status == TaskStatus.Todo and "<color=#90826c>%s/%s</color>" or "<color=#61503c>%s/%s</color>" 
    local color_format2 = task_status == TaskStatus.Todo and "<color=#c9b697>%s</color>" or  "<color=#61503c>%s</color>"
    if i18NStr["ACTIVITY_ACTION_"..data.action] then
        local task_name = string.format(i18NStr["ACTIVITY_ACTION_"..data.action], data.awardTimes)
        elemsBinder.taskName.text = string.format(color_format2,task_name)
    end
    elemsBinder.bg1:SetActive(task_status == TaskStatus.Finish or task_status == TaskStatus.Received)
    elemsBinder.bg2:SetActive(task_status == TaskStatus.Todo)
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.receiveBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo and data.action ~= 2000)
    elemsBinder.fill.fillAmount = data.times / data.awardTimes
    elemsBinder.progressTxt.text = string.format(color_format,data.times,data.awardTimes)
    local awards = data.award
    --奖励
    if elemsBinder.rewards then
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.rewards[1])
        local award = awards[1]
        local itemId = award.itemId
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            ele.numTxt.text = award.count
        end
    end
end

function M:OnClickTaskJump(go,item_info)

    local is_end = self.cruiseShipModel:GetIsExTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end
    local data = item_info.data
    if data == nil then
        return
    end
    local action = data.action
    if action == 2005 then
        UIHelper.ShowView(UIViewDef.Matching, false, 4)
    elseif action == 2030 then
        self:Close()
        Event.Brocast(InternalEvt.jumpToTurnTable) 
    elseif action == 203 then
        UIHelper.ShowView(UIViewDef.Matching, false, 4)
    end
end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.cruiseShipModel:turnTableReceiveAward(self.activity_id,data.id)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local id = data.award[1].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnTurnTableUser()

    local main_page_data = self.cruiseShipModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = main_page_data.coinNum
end

function M:OnUpdateTaskInfo()

    local task_data = self.cruiseShipModel:GetTaskData()
    if task_data == nil then
        return
    end
    local task_list_data = task_data.dailyProgress 
    if task_list_data == nil then
        return 
    end
    task_list_data = self:SortTask(task_list_data)
    self.task_list_view:UpdateListData(task_list_data)
    --更新更新时间显示
    local time_str = get_time_hours(task_data.taskFlushAt)
    self.uiElemsBinder.timeTip.text = string.format(i18NStr.act_goldship_tips_task_renew,time_str) 
end

function M:OnTurnTableReceiveAward(data,req_data)
    local task_id = req_data.taskId
    local task_data = self.cruiseShipModel:GetTaskData()
    if task_data then
        local aim_task = nil
        for k,v in pairs(task_data.dailyProgress or {}) do
            if v and v.id == task_id then
                aim_task = v
                break
            end
        end

        if aim_task then
            local awards = {}
            for _, award_data in ipairs(aim_task.award) do
                awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            end
            CommonHelper.ShowReward(awards)
        end
    end
end

function M:SortTask(task_list_data)

    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then
            return a.netidx < b.netidx
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then           
            return a.netidx < b.netidx
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.netidx < b.netidx
        end
    end)
    return task_list_data
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local task_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.taskItem)
    LocalizationUtil.UpdateUILanguage(task_ele)
end

return M
