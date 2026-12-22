--KJ联动
local M = class()

--define
NetEvt.kjActivityInfo = "kjActivityInfo"
NetEvt.kjTaskInfo = "kjTaskInfo"
NetEvt.kjReceiveTask = "kjReceiveTask"
NetEvt.kjExchangeInfo = "kjExchangeInfo"
NetEvt.kjExchange = "kjExchange"
NetEvt.kjGameInfo = "kjGameInfo"

--活动类型
local fallback_activity_Id = 495001
M.fallback_activity_Id = fallback_activity_Id

--网络消息
local RSP = {}

local _instance

function M:Init()
    _instance = self
end

function M:Release()
    _instance = nil
end

-------------------------分割线-------------------------

function M:Request_KJActivityInfo(activity_Id)
    activity_Id = activity_Id or fallback_activity_Id
    local data = {activityId = activity_Id}
    HttpUtil.MjGamePost("activity/kjActivityInfo", data, RSP.Reply_KJActivityInfo, data)
end

function M:Request_KJTaskInfo(activity_Id)
    activity_Id = activity_Id or fallback_activity_Id
    local data = {activityId = activity_Id}
    HttpUtil.MjGamePost("activity/kjTaskInfo", data, RSP.Reply_KJTaskInfo, data)
end

function M:Request_KJReward(activity_Id, task_id, category)
    activity_Id = activity_Id or fallback_activity_Id
    local data = {activityId = activity_Id, id = task_id, category = category}
    HttpUtil.MjGamePost("activity/kjReceiveTask", data, RSP.Reply_KJReward, data)
end

function M:Request_KJExchangeInfo(activity_Id)
    activity_Id = activity_Id or fallback_activity_Id
    local data = {activityId = activity_Id}
    HttpUtil.MjGamePost("activity/kjExchangeInfo", data, RSP.Reply_KJExchangeInfo, data)
end

function M:Request_KJExchange(activity_Id, itemId, num)
    activity_Id = activity_Id or fallback_activity_Id
    local data = {activityId = activity_Id, id = itemId, num = num}
    HttpUtil.MjGamePost("activity/kjExchange", data, RSP.Reply_KJExchange, data)
end

function M:Request_KJGameInfo(activity_Id)
    activity_Id = activity_Id or fallback_activity_Id
    local data = {activityId = activity_Id}
    HttpUtil.MjGamePost("activity/kjGameInfo", data, RSP.Reply_KJGameInfo, data)
end

-------------------------分割线-------------------------
--活动信息
function RSP.Reply_KJActivityInfo(ret_data, req_data)
    Event.Brocast(NetEvt.kjActivityInfo, ret_data.data, req_data)
end

--任务信息
function RSP.Reply_KJTaskInfo(ret_data, req_data)
    Event.Brocast(NetEvt.kjTaskInfo, ret_data.data, req_data)
end

--领取奖励
function RSP.Reply_KJReward(ret_data, req_data)
    Event.Brocast(NetEvt.kjReceiveTask, ret_data.data, req_data)
end

--兑换信息
function RSP.Reply_KJExchangeInfo(ret_data, req_data)
    _instance.shop_data = ret_data.data
    Event.Brocast(NetEvt.kjExchangeInfo, ret_data.data, req_data)
end

--兑换奖励
function RSP.Reply_KJExchange(ret_data, req_data)
    Event.Brocast(NetEvt.kjExchange, ret_data.data, req_data)
end

--游戏信息
function RSP.Reply_KJGameInfo(ret_data, req_data)
    Event.Brocast(NetEvt.kjGameInfo, ret_data.data, req_data)
end

-----------------------外部接口-----------------------

function M:GetShopData()
    return self.shop_data
end

-----------------------外部接口 end-------------------

return M
