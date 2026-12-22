--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2026/7/31 14:26:42
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.kdzyActivityInfo      = "kdzyActivityInfo"
NetEvt.kdzyTaskInfo          = "kdzyTaskInfo"
NetEvt.kdzyExchangeInfo      = "kdzyExchangeInfo"
NetEvt.kdzyExchange          = "kdzyExchange"
NetEvt.kdzyReceiveTask       = "kdzyReceiveTask"
NetEvt.kdzyGameRank          = "kdzyGameRank"
NetEvt.kdzyGameRankAll       = "kdzyGameRankAll"
NetEvt.kdzyGameProgressAward = "kdzyGameProgressAward"
NetEvt.kdzyGameProgressInfo  = "kdzyGameProgressAward"
local _instance
--初始化
function M:Init()
    _instance                = self
    self.main_page_data = nil
    self.task_data = nil
    self.shop_data = nil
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

function M:GetTaskData()
    return self.task_data
end

function M:GetShopData()
    return self.shop_data
end

--region-----------------------------------------REQ----------------------------

function M:kdzyActivityInfo(activityId)
    activityId = activityId or 485001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/kdzyActivityInfo", data, RSP.kdzyActivityInfo, data)
end

function M:kdzyTaskInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/kdzyTaskInfo", data, RSP.kdzyTaskInfo, data)
end

function M:kdzyExchangeInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/kdzyExchangeInfo", data, RSP.kdzyExchangeInfo, data)
end

function M:kdzyExchange(activityId,id,num)
    local data = {activityId = activityId,id = id,num = num}
    HttpUtil.MjGamePost("activity/kdzyExchange", data, RSP.kdzyExchange, data)
end

function M:kdzyReceiveTask(activityId,id)
    local data = {activityId = activityId,id = id}
    HttpUtil.MjGamePost("activity/kdzyReceiveTask", data, RSP.kdzyReceiveTask, data)
end

function M:kdzyGameRank(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/kdzyGameRank", data, RSP.kdzyGameRank, data)
end

function M:kdzyGameRankAll(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/kdzyGameRankAll", data, RSP.kdzyGameRankAll, data)
end

function M:kdzyGameProgressAward(activityId,id,categate)
    local data = {activityId = activityId,id = id,categate = categate}
    HttpUtil.MjGamePost("activity/kdzyGameProgressAward", data, RSP.kdzyGameProgressAward, data)
end


function M:kdzyGameProgressInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/kdzyGameProgressInfo", data, RSP.kdzyGameProgressInfo, data)
end

--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.kdzyActivityInfo(ret_data,req_data)
    _instance.main_page_data = ret_data.data
    Event.Brocast(NetEvt.kdzyActivityInfo,ret_data.data,req_data)
end

function RSP.kdzyTaskInfo(ret_data,req_data)
    _instance.task_data = ret_data.data
    Event.Brocast(NetEvt.kdzyTaskInfo,ret_data.data,req_data)
end

function RSP.kdzyExchangeInfo(ret_data,req_data)
    _instance.shop_data = ret_data.data
    Event.Brocast(NetEvt.kdzyExchangeInfo,ret_data.data,req_data)
end

function RSP.kdzyExchange(ret_data,req_data)
    Event.Brocast(NetEvt.kdzyExchange,ret_data.data,req_data)
end

function RSP.kdzyReceiveTask(ret_data,req_data)
    Event.Brocast(NetEvt.kdzyReceiveTask,ret_data.data,req_data)
end

function RSP.kdzyGameRank(ret_data,req_data)
    Event.Brocast(NetEvt.kdzyGameRank,ret_data.data,req_data)
end

function RSP.kdzyGameRankAll(ret_data,req_data)
    Event.Brocast(NetEvt.kdzyGameRankAll,ret_data.data,req_data)
end

function RSP.kdzyGameProgressAward(ret_data,req_data)
    Event.Brocast(NetEvt.kdzyGameProgressAward,ret_data.data,req_data)
end

function RSP.kdzyGameProgressInfo(ret_data,req_data)
    Event.Brocast(NetEvt.kdzyGameProgressInfo,ret_data.data,req_data)
end



--endregion--------------------------------------RSP----------------------------
return M
