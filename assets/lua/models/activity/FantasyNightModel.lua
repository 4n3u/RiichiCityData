--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class FantasyNightModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.secretNightActivityInfo = "secretNightActivityInfo"
NetEvt.secretNightTaskInfo = "secretNightTaskInfo"
NetEvt.secretNightExchangeInfo = "secretNightExchangeInfo"
NetEvt.secretNightReceiveTask = "secretNightReceiveTask"
NetEvt.secretNightExchange = "secretNightExchange"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 343001
end

--清理
function M:Release()
    _instance = nil
end

--公用方法

---@return FantasyNightInfoData
function M:GetMainInfo()
    return self.mainInfoData
end

function M:GetWorkplaceStore()
    return self.shopDatas
end

function M:GetWorkplaceTasks()
    return self.taskDatas
end

---@class FantasyNightInfoData
---@field activityId number
---@field startTime number
---@field endTime number
---@field receiveEndTime number
---@field redPointTask boolean
---@field redPointExchange boolean
---@field redPointDiscount boolean
---@field redPointGame boolean
---@field isPop boolean

--region-----------------------------------------REQ----------------------------
function M:secretNightActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/secretNightActivityInfo", data, RSP.secretNightActivityInfo, data)
end

function M:secretNightExchangeInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/secretNightExchangeInfo", data, RSP.secretNightExchangeInfo, data)
end

function M:secretNightTaskInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/secretNightTaskInfo", data, RSP.secretNightTaskInfo, data)
end

function M:secretNightExchange(id, count, product)
    local data = {activityId = self.activityId,id = id,num = count}
    local req_data = {activityId = self.activityId,id = id,num = count,product= product}
    HttpUtil.MjGamePost("activity/secretNightExchange", data, RSP.secretNightExchange, req_data)
end

function M:secretNightReceiveTask()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/secretNightReceiveTask", data, RSP.secretNightReceiveTask, data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.secretNightActivityInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.secretNightActivityInfo,data,req_data)
end


function RSP.secretNightExchangeInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data.products
    self.shopDatas = data
    Event.Brocast(NetEvt.secretNightExchangeInfo,data,req_data)
end

function RSP.secretNightTaskInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.secretNightTaskInfo,ret_data.data,req_data)
end

function RSP.secretNightExchange(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    local exchangeInfo = req_data.product
    local exchangeNum = req_data.num or 1
    local rewards = {}
    ---@type Award
    local reward = {}
    reward.count = exchangeInfo.count * exchangeNum
    reward.itemId = exchangeInfo.itemId
    reward.category = exchangeInfo.category
    if reward.category ~= EnumDefine.Category.Title then
        table.insert(rewards,reward)
    end
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.secretNightExchange,data,req_data)
end

function RSP.secretNightReceiveTask(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:secretNightActivityInfo()
    Event.Brocast(NetEvt.secretNightReceiveTask,data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
