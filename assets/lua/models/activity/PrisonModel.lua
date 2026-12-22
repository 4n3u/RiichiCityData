--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class PrisonModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.prisonNightActivityInfo = "prisonNightActivityInfo"
NetEvt.prisonNightTaskInfo = "prisonNightTaskInfo"
NetEvt.prisonNightExchangeInfo = "prisonNightExchangeInfo"
NetEvt.prisonNightExchange = "prisonNightExchange"
NetEvt.prisonNightReceiveTask = "prisonNightReceiveTask"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 433001
end

--清理
function M:Release()
    _instance = nil
end

--公用方法

---@return PrisonNightInfoData
function M:GetMainInfo()
    return self.mainInfoData
end

function M:GetStoreInfo()
    return self.shopDatas
end

function M:GetTaskInfo()
    return self.taskDatas
end

---@class PrisonNightInfoData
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
function M:prisonNightActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/prisonNightActivityInfo", data, RSP.prisonNightActivityInfo, data)
end
--prisonNightReceiveTask
--prisonNightExchangeInfo

function M:prisonNightReceiveTask()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/prisonNightReceiveTask", data, RSP.prisonNightReceiveTask, data)
end

function M:prisonNightTaskInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/prisonNightTaskInfo", data, RSP.prisonNightTaskInfo, data)
end

function M:prisonNightExchange(id, count, product)
    local data = {activityId = self.activityId,id = id,num = count}
    local req_data = {activityId = self.activityId,id = id,num = count,product= product}
    HttpUtil.MjGamePost("activity/prisonNightExchange", data, RSP.prisonNightExchange, req_data)
end

function M:prisonNightExchangeInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/prisonNightExchangeInfo", data, RSP.prisonNightExchangeInfo, data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.prisonNightActivityInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.prisonNightActivityInfo,data,req_data)
end

function RSP.prisonNightExchangeInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data.products
    self.shopDatas = data
    Event.Brocast(NetEvt.prisonNightExchangeInfo,data,req_data)
end

function RSP.prisonNightTaskInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.prisonNightTaskInfo,ret_data.data,req_data)
end

function RSP.prisonNightExchange(ret_data,req_data)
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
    Event.Brocast(NetEvt.prisonNightExchange,data,req_data)
end

function RSP.prisonNightReceiveTask(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:prisonNightActivityInfo()
    Event.Brocast(NetEvt.prisonNightReceiveTask,data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
