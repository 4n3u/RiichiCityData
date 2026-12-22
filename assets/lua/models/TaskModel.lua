--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/24 12:22:23
    Comment: 任务
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.userTask = "userTask"
NetEvt.userTaskAward = "userTaskAward"
NetEvt.taskBoxAward = "taskBoxAward"
NetEvt.collectTaskAward = "collectTaskAward"
NetEvt.viewAction = "viewAction"
local _instance
--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetUserTaskData()
    return self.user_task_data
end

--[[
    判断是否有已经完成的任务，即等待领取奖励
]]
function M:HasFinishTask()
    if self.user_task_data == nil then
        return false
    end
    local dailyDetail = self.user_task_data.dailyDetail
    local has_daily_finish = false
    for k, v in ipairs(dailyDetail.tasks) do
        if v.status == EnumDefine.TaskStatus.Finish then
            has_daily_finish = true
            break
        end
    end


    local weeklyDetail = self.user_task_data.weeklyDetail
    local has_weekly_finish = false
    
    if weeklyDetail then
        for k, v in ipairs(weeklyDetail.tasks) do
            if v.status == EnumDefine.TaskStatus.Finish then
                has_weekly_finish = true
                break
            end
        end
    end

    local specialDetail = self.user_task_data.specialDetail
    local has_special_finish = false
    if specialDetail then
        local endTime = specialDetail.endTime or 0
        local curTime = CommonHelper.GetCurrSrvTime()
        if curTime <= endTime then
            for k, v in ipairs(specialDetail.tasks or {}) do
                if v.status == EnumDefine.TaskStatus.Finish then
                    has_special_finish = true
                    break
                end
            end
        end
    end

    local isHaveDailyActiveReward,isHaveWeeklyActiveReward = self:IsHaveActiveReward()
    return has_daily_finish or has_weekly_finish or has_special_finish or isHaveDailyActiveReward or isHaveWeeklyActiveReward , has_daily_finish, has_weekly_finish,has_special_finish, isHaveDailyActiveReward,isHaveWeeklyActiveReward
end

function M:IsHaveActiveReward()
    local daily_box_rw = false
    local weekly_box_rw = false
    local data = self:GetUserTaskData()
    for _, v in ipairs(data.dailyDetail.boxs) do
        if v.status == EnumDefine.TaskStatus.Finish then
            daily_box_rw = true
            break
        end
    end

    if data.weeklyDetail then
        for _, v in ipairs(data.weeklyDetail.boxs) do
            if v.status == EnumDefine.TaskStatus.Finish then
                weekly_box_rw =  true
                break
            end
        end
    end
  
    return daily_box_rw,weekly_box_rw
end

--region-----------------------------------------REQ----------------------------
function M:userTask(isOnlyRefershData)
    HttpUtil.MjGamePost("activity/userTask", nil, RSP.userTask, isOnlyRefershData)
end

function M:userTaskAward(taskId, type)
    local data = {taskId = taskId, type = type}
    HttpUtil.MjGamePost("activity/userTaskAward", data, RSP.userTaskAward, data)
end

function M:taskBoxAward(boxId,t_type)
    local data = {boxId = boxId,type = t_type}
    HttpUtil.MjGamePost("activity/taskBoxAward", data, RSP.taskBoxAward, data)
end

--TaskAction
function M:viewAction(actionId)
    local data = {actionId = actionId}
    HttpUtil.MjGamePost("activity/viewAction", data, RSP.viewAction, data)
end

function M:collectTaskAward(typeList)
    local data = {typeList = typeList}
    HttpUtil.MjGamePost("activity/collectTaskAward", data, RSP.collectTaskAward, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

local task_status_sort_num =
{
    [EnumDefine.TaskStatus.Finish] = 1,
    [EnumDefine.TaskStatus.Doing] = 2,
    [EnumDefine.TaskStatus.Todo] = 3,
    [EnumDefine.TaskStatus.Lock] = 4,
    [EnumDefine.TaskStatus.Received] = 5,
}
local function task_sort_fun(a, b)
    if a.status ~= b.status then
        return task_status_sort_num[a.status] < task_status_sort_num[b.status]
    else
       return a.taskId < b.taskId
    end
end

function RSP.userTask(ret_data, isOnlyRefershData)
    self = _instance
    if self ~= nil then
        self.user_task_data = ret_data.data
        if self.user_task_data.dailyDetail.tasks ~= nil then
            for k, v in ipairs(self.user_task_data.dailyDetail.tasks) do
                --把活跃度当做道具处理
                if v.activeNum ~= nil and v.activeNum > 0 then
                    table.insert(v.award, {itemId = 10016, count = v.activeNum})
                end
            end
        end
        if self.user_task_data.weeklyDetail then
            if self.user_task_data.weeklyDetail.tasks ~= nil then
                for k, v in ipairs(self.user_task_data.weeklyDetail.tasks) do
                    --把活跃度当做道具处理
                    if v.activeNum ~= nil and v.activeNum > 0 then
                        table.insert(v.award, {itemId = 10043, count = v.activeNum})
                    end
                end
            end
        end
    end
    if isOnlyRefershData == true then
        return
    end
    Event.Brocast(NetEvt.userTask, ret_data.data)
end

function RSP.userTaskAward(ret_data, req_data)
    Event.Brocast(NetEvt.userTaskAward, ret_data.awards, req_data)
end

function RSP.taskBoxAward(ret_data, req_data)
    Event.Brocast(NetEvt.taskBoxAward, ret_data.awards, req_data)
end

function RSP.viewAction(ret_data, req_data)
    Event.Brocast(NetEvt.viewAction, ret_data.data, req_data)
end

function RSP.collectTaskAward(ret_data, req_data)
    Event.Brocast(NetEvt.collectTaskAward, ret_data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
