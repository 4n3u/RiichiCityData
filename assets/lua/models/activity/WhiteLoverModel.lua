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
NetEvt.fantasyAdvInfo = "fantasyAdvInfo"
NetEvt.fantasyAdvTriggerStory = "fantasyAdvTriggerStory"
NetEvt.fantasyAdvFight = "fantasyAdvFight"
NetEvt.fantasyAdvReceiveLevelAward = "fantasyAdvReceiveLevelAward"
NetEvt.fantasyAdvTaskProgress = "fantasyAdvTaskProgress"
NetEvt.fantasyAdvReceiveTaskAward = "fantasyAdvReceiveTaskAward"

--剧情配置
local story_config = {
    [1] = "story_800601",
    [2] = "story_800602",
    [3] = "story_800603",
    [4] = "story_800604",
    [5] = "story_800605",
    [6] = "story_800606",
    [7] = "story_800607",
    [8] = "story_800608",
    [9] = "story_800609",
}

local _instance
--初始化
function M:Init()
    _instance = self
    self.main_page_data = nil  --主界面数据
    self.task_data = {}       --任务数据
    self.level_data = nil      --关卡数据
    self.is_ex_time = false    --是否是兑换期间
    self.team_data = nil       --队伍数据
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
    return self.task_data[category]
end

function M:GetLevelData()
    return self.level_data
end

function M:GetTeamData()
    return self.team_data
end

function M:GetCurLevelData()

    if self.main_page_data and self.level_data then
        return self.level_data[self.main_page_data.level]
    end
    return nil
end

function M:SetIsExTime(flag)
    self.is_ex_time = flag
end

function M:GetIsExTime()
    return self.is_ex_time
end

function M:GetStoryConfig()
    return story_config
end

function M:GetStoryByIdx(aim_idx)
    for idx,v in ipairs(story_config or {}) do
        if idx == aim_idx then

            local cfg = Configuration.GetStoryConfig(v)
            return cfg
        end
    end
end

--endregion--------------------------------------REQ---------------------------

function M:fantasyAdvInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/fantasyAdvInfo", data, RSP.fantasyAdvInfo, data)
end

function M:fantasyAdvTriggerStory(activityId,level)
    local data = {activityId = activityId,level = level}
    HttpUtil.MjGamePost("activity/fantasyAdvTriggerStory", data, RSP.fantasyAdvTriggerStory, data)
end

function M:fantasyAdvFight(activityId,level)
    local data = {activityId = activityId,level = level}
    HttpUtil.MjGamePost("activity/fantasyAdvFight", data, RSP.fantasyAdvFight, data)
end

function M:fantasyAdvReceiveLevelAward(activityId,level)
    local data = {activityId = activityId,level = level}
    HttpUtil.MjGamePost("activity/fantasyAdvReceiveLevelAward", data, RSP.fantasyAdvReceiveLevelAward, data)
end

function M:fantasyAdvTaskProgress(activityId,category)
    local data = {activityId = activityId,category = category}
    HttpUtil.MjGamePost("activity/fantasyAdvTaskProgress", data, RSP.fantasyAdvTaskProgress, data)
end

function M:fantasyAdvReceiveTaskAward(activityId,id,category)
    local data = {activityId = activityId,id = id,category = category}
    HttpUtil.MjGamePost("activity/fantasyAdvReceiveTaskAward", data, RSP.fantasyAdvReceiveTaskAward, data)
end

function M:DoneFirstEnter()
    csharp.PlayerPrefs.SetInt(PrefsKey.white_lover_first_enter,1)
end

function M:GetIsFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.white_lover_first_enter,0)
    return state == 0
end


--region-----------------------------------------RSP----------------------------

function RSP.fantasyAdvInfo(data,req_data)
    _instance.main_page_data = data.data 
    if data.data then
        _instance.level_data = data.data.levelList
        _instance.team_data = data.data.roleIdList
    end
    Event.Brocast(NetEvt.fantasyAdvInfo, data, req_data) 
end

function RSP.fantasyAdvTriggerStory(data,req_data)
    Event.Brocast(NetEvt.fantasyAdvTriggerStory, data, req_data) 
end

function RSP.fantasyAdvFight(data,req_data)

    Event.Brocast(NetEvt.fantasyAdvFight, data.data, req_data) 
end

function RSP.fantasyAdvReceiveLevelAward(data,req_data)
    
    Event.Brocast(NetEvt.fantasyAdvReceiveLevelAward, data, req_data) 
end

function RSP.fantasyAdvTaskProgress(data,req_data)
    if req_data then
        for k,v in pairs( data.data or {}) do
            v.netidx = k
        end
        _instance.task_data[req_data.category] = data.data
    end
    Event.Brocast(NetEvt.fantasyAdvTaskProgress, data.data, req_data) 
end

function RSP.fantasyAdvReceiveTaskAward(data,req_data)

   Event.Brocast(NetEvt.fantasyAdvReceiveTaskAward, data.data, req_data) 
end

--endregion--------------------------------------RSP----------------------------
return M
