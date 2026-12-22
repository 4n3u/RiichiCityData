--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/8/4 10:43:08
    Comment:    聯動活動
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.tenHouInfo = "tenHouInfo"
InternalEvt.tenHouLevelInfo = "tenHouLevelInfo"
InternalEvt.tenHouDecodeTaskInfo = "tenHouDecodeTaskInfo"
InternalEvt.tenHouSupplyTaskInfo = "tenHouSupplyTaskInfo"
InternalEvt.tenHouReceiveTaskAward = "tenHouReceiveTaskAward"
InternalEvt.tenHouGameInfo = "tenHouGameInfo"
InternalEvt.tenHouGameRank = "tenHouGameRank"
InternalEvt.twoPlayerSign = "twoPlayerSign"

local _instance
--初始化
function M:Init()
    _instance = self
    self.main_page_data = nil  --主界面数据
    self.task_data = nil       --任务数据
    self.intelligence_data = nil
    self.supply_data = nil
    self.game_data = nil
    self.friend_rank_data = nil
    self.server_rank_data = nil
    self.is_act_ext = false
    self.is_act_end = false
    self.can_sign_flag = true
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetMainPageData()
    return self.main_page_data
end

function M:GetTaskData(category)
    return self.task_data
end

function M:GetIntelligenceData()

    return self.intelligence_data
end

function M:GetSupplyData()
    return self.supply_data
end

function M:GetGameData()
    return self.game_data
end

function M:GetFriendRankData()
    return self.friend_rank_data
end

function M:SetServerRankData(data)

    self.server_rank_data = data
end

function M:GetServerRankData()

   return self.server_rank_data
end

function M:SetIsExTime(flag)
    self.is_act_ext = flag
end

function M:GetIsExTime()
    return self.is_act_ext
end

function M:GetIsActEnd()
    return self.is_act_end
end

function M:SetIsActEnd(is_act_end)
    self.is_act_end = is_act_end
end

function M:GetIsPlayOpenAim()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.lycoris_recoil_open_aim, 0)
    return i == 1
end

function M:SetPlayOpenAimDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.lycoris_recoil_open_aim, 1)
end

function M:GetIsViewGame()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.lycoris_recoil_mini_game, 0)
    return i == 1
end

function M:SetIsViewGame()
    csharp.PlayerPrefs.SetInt(PrefsKey.lycoris_recoil_mini_game, 1)
end

function M:GetIsFirstEnterRoom()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.lycoris_recoil_first_room, 0)
    return i == 0
end

function M:SetIsEnterRoomDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.lycoris_recoil_first_room, 1)

end

function M:SetCanSign(flag)
    self.can_sign_flag = flag
end

function M:GetCanSign()
    return self.can_sign_flag
end

--endregion--------------------------------------REQ---------------------------

function M:tenHouInfo(activityId)

    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/tenHouInfo", data, RSP.tenHouInfo, data)
end

function M:tenHouLevelInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/tenHouLevelInfo", data, RSP.tenHouLevelInfo, data)
end

function M:tenHouDecodeTaskInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/tenHouDecodeTaskInfo", data, RSP.tenHouDecodeTaskInfo, data)
end

function M:tenHouSupplyTaskInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/tenHouSupplyTaskInfo", data, RSP.tenHouSupplyTaskInfo, data)
end

-- category: 1 联络任务 2 情报解码 3 积分补给 4 小游戏进度奖励
function M:tenHouReceiveTaskAward(activityId,id,category)
    local data = {activityId = activityId,id = id,category = category}
    HttpUtil.MjGamePost("activity/tenHouReceiveTaskAward", data, RSP.tenHouReceiveTaskAward, data)
end

function M:tenHouGameInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/tenHouGameInfo", data, RSP.tenHouGameInfo, data)
end

function M:tenHouGameRank(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/tenHouGameRank", data, RSP.tenHouGameRank, data)
end

function M:twoPlayerSign()
    local data = nil
    self.can_sign_flag = false
    HttpUtil.MjGamePost("lobbys/twoPlayerSign", data, RSP.twoPlayerSign, data,true)
end


--region-----------------------------------------RSP----------------------------

function RSP.tenHouInfo(ret_data,req_data)

    _instance.main_page_data = ret_data.data
    Event.Brocast(InternalEvt.tenHouInfo,ret_data.data,req_data)    
end

function RSP.tenHouLevelInfo(ret_data,req_data)
    _instance.task_data = ret_data.data
    Event.Brocast(InternalEvt.tenHouLevelInfo,ret_data.data,req_data)    
end

function RSP.tenHouDecodeTaskInfo(ret_data,req_data)
    _instance.intelligence_data = ret_data.data
    Event.Brocast(InternalEvt.tenHouDecodeTaskInfo,ret_data.data,req_data)    
end

function RSP.tenHouSupplyTaskInfo(ret_data,req_data)
    _instance.supply_data = ret_data.data
    Event.Brocast(InternalEvt.tenHouSupplyTaskInfo,ret_data.data,req_data)    
end

function RSP.tenHouReceiveTaskAward(ret_data,req_data)

    local rewards = {}
    if req_data.category == 1 then
        --联络任务
        local aim_idx = nil
        for k,v in pairs(_instance.task_data.progressList or {}) do
            if v and v.progress and v.progress.id == req_data.id then
                v.progress.status = EnumDefine.TaskStatus.Received
                rewards = v.progress.award
                aim_idx = k
                --新任务
                break
            end
        end

        if ret_data.data and #ret_data.data > 0 and aim_idx then
            _instance.task_data.progressList[aim_idx] = ret_data.data[1]
        end
        
    elseif req_data.category == 2 then
        --情报解码
        for k,v in pairs(_instance.intelligence_data or {}) do
            if v.id == req_data.id then
                v.status = EnumDefine.TaskStatus.Received
                rewards = v.award
                break
            end
        end
    elseif req_data.category == 3 then
        --积分补给
        for k,v in pairs(_instance.supply_data or {}) do
            if v.id == req_data.id then
                v.status = EnumDefine.TaskStatus.Received
                rewards = v.award
                break
            end
        end
    elseif req_data.category == 4 then
        -- 小游戏进度奖励
        for k,v in pairs(_instance.game_data.progressList or {}) do
            if v.id == req_data.id then
                v.status = EnumDefine.TaskStatus.Received
                rewards = v.award
                break
            end
        end
    end

    local show_rewards = {}
    for _,v in pairs(rewards or {}) do
        local item = {itemId = v.itemId,num = v.count,category = v.category}
        table.insert(show_rewards,item)
    end
    Event.Brocast(InternalEvt.tenHouReceiveTaskAward,ret_data.data,req_data,show_rewards)    
end

function RSP.tenHouGameInfo(ret_data,req_data)

    _instance.game_data = ret_data.data
    Event.Brocast(InternalEvt.tenHouGameInfo,ret_data.data,req_data)    
end

function RSP.tenHouGameRank(ret_data,req_data)
    _instance.friend_rank_data = ret_data.data
    Event.Brocast(InternalEvt.tenHouGameRank,ret_data.data,req_data)    
end

function RSP.twoPlayerSign(ret_data,req_data)

    if GameModules.CheckHttpCode(ret_data,true) then
        Event.Brocast(InternalEvt.twoPlayerSign,ret_data.data,req_data)    
    end
    _instance.can_sign_flag = true
end

--endregion--------------------------------------RSP----------------------------
return M
