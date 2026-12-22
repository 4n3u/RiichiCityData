--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/02/20 10:43:08
    Comment:      白色情人节
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义

InternalEvt.turnTableUser = "turnTableUser"
InternalEvt.turnTableReceiveAward = "turnTableReceiveAward"
InternalEvt.spinTurnTable = "spinTurnTable"
InternalEvt.updateTurnTable = "updateTurnTable" --更新轉盤
InternalEvt.updateTaskInfo = "updateTaskInfo"
InternalEvt.jumpToTurnTable = "jumpToTurnTable"

local _instance
--初始化
function M:Init()
    _instance = self
    self.is_ex_time = false
    self.main_page_data = nil
    self.task_data = nil
    self.round_data = nil
    self.last_round_result = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:PopStart()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.cruise_ship_start,0)
    return state == 1
end

function M:DoneStart()
    csharp.PlayerPrefs.SetInt(PrefsKey.cruise_ship_start,1)
end

--获取当前的时期 前期 1 中期2 后期 3 结束 4
function M:GetCurProgress()

    if self.round_data == nil then
        return
    end
    local doing_card_num = self.round_data.cardNum 
    local all_done = self.round_data.cardNum >= 5
    if all_done then
        return 4
    end
    if doing_card_num <= 1 then
        return 1
    elseif doing_card_num <= 3 then
        return 2
    elseif doing_card_num <= 4 then
        return 3
    end
end

function M:GetCurConditionFlag()
    
    if self.main_page_data == nil then
        return false
    end
    local has_task_rec = self.main_page_data.taskRed
    local has_can_roll = self.main_page_data.turntableRed
    return has_task_rec,has_can_roll
end

function M:GetActorSayConfig(progress,action,condition)
    local key = string.format("%s%s%s",progress,action,condition)
    local configs = Configuration.actorsay_config[key]
    return configs
end

function M:SetIsExTime(flag)
    self.is_ex_time = flag
end

function M:GetIsExTime()
    return self.is_ex_time
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetTaskData()
    return self.task_data
end

function M:GetRoundData()
    return self.round_data
end

function M:GetLastRoundResult()
    return self.last_round_result
end

function M:GetGridGetData()
    return self.round_data.stamps
end

function M:ReSetAllNewGet()
    for k,v in pairs(self.round_data.stamps or {}) do
        v.new_get = false
    end
end

function M:ChangePage()
    local data = self.last_round_result
    if self.round_data then
        if  #data.newTurnTableAwards > 0 then
            self.round_data.turnTableAwards = data.newTurnTableAwards
            self.round_data.cardNum = self.round_data.cardNum + 1
            for k, v in pairs(self.round_data.stamps or {}) do
                v.get = false
                v.new_get = false
            end
        end
    end
end

function M:SetLineReward(idxs)

    local round_data = self.round_data
    local show_rewards = round_data.bingoAwards or {}
    for k,idx in pairs(idxs or {}) do
        show_rewards[idx].received = true
    end
end

--endregion--------------------------------------REQ---------------------------

function M:turnTableUser(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/turnTableUser", data, RSP.turnTableUser, data)
end

function M:turnTableReceiveAward(activityId,taskId)
    local data = {activityId = activityId,taskId = taskId}
    HttpUtil.MjGamePost("activity/turnTableReceiveAward", data, RSP.turnTableReceiveAward, data)
end

function M:spinTurnTable(activityId,keep)
    local data = {activityId = activityId,keep = keep}
    HttpUtil.MjGamePost("activity/spinTurnTable", data, RSP.spinTurnTable, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.turnTableUser(ret_data,req_data)
    local data = ret_data.data
   
    if data then
        --这里拆了
        _instance.main_page_data = {
            taskRed = data.taskRed,
            turntableRed = data.turntableRed,
            coinNum = data.coinNum
        }
        _instance.task_data = {
            dailyProgress = data.dailyProgress,
            taskFlushAt = data.taskFlushAt
        }
        --生產netidx
        for idx, v in pairs(_instance.task_data.dailyProgress or {}) do
            v.netidx = idx
        end
        _instance.round_data = data.bingoTurnTable
        ---重新组合
       local stamps = {}
        for k,v in ipairs(data.bingoTurnTable.stamps or {}) do
            local item = { get = v,new_get = false}
            table.insert(stamps,item)
        end
        _instance.round_data.stamps = stamps
        Event.Brocast(InternalEvt.turnTableUser,data, req_data) 
        Event.Brocast(InternalEvt.updateTaskInfo,_instance.task_data, req_data) 
    end
end

function RSP.turnTableReceiveAward(ret_data,req_data)
    local data = ret_data.data
    if data then
        if data.turntableRed ~= nil  then
            _instance.main_page_data.turntableRed = data.turntableRed
        end
        if data.taskRed ~= nil then
            _instance.main_page_data.taskRed = data.taskRed
        end
        if data.coinNum then
            _instance.main_page_data.coinNum = data.coinNum
        end
        Event.Brocast(InternalEvt.turnTableUser,data, req_data) 
    end

    for k,v in pairs(_instance.task_data.dailyProgress or {}) do
        if v and v.id == req_data.taskId then
            v.status = EnumDefine.TaskStatus.Received
            break
        end
    end
    Event.Brocast(InternalEvt.updateTaskInfo,_instance.task_data)    
    Event.Brocast(InternalEvt.turnTableReceiveAward,ret_data.data, req_data) 
end

function RSP.spinTurnTable(ret_data,req_data)
    local data = ret_data.data
    if data then
        _instance.last_round_result = data
        --刷新new_get 
        for k,idx in pairs(data.turnTableNum or {} ) do
            if _instance.round_data and _instance.round_data.stamps then
                if _instance.round_data.stamps[idx].get == false then
                    _instance.round_data.stamps[idx].get = true
                    _instance.round_data.stamps[idx].new_get = true
                end
            end
        end

        --更新剩余次数
        if _instance.round_data then
            _instance.round_data.cycleTurntableCount = data.cycleTurntableCount
        end

        if _instance.main_page_data then
            _instance.main_page_data.coinNum = data.coinNum
            _instance.main_page_data.turntableRed = data.turntableRed
            _instance.main_page_data.taskRed = data.taskRed
            Event.Brocast(InternalEvt.turnTableUser,_instance.main_page_data, req_data) 
        end

        Event.Brocast(InternalEvt.spinTurnTable,data, req_data) 
    end
end


--endregion--------------------------------------RSP----------------------------
return M
