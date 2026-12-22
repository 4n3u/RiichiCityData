--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class WenDaoActModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.wdhcActivityInfo = "wdhcActivityInfo"
NetEvt.wdhcTaskInfo = "wdhcTaskInfo"
NetEvt.wdhcExchangeInfo = "wdhcExchangeInfo"
NetEvt.wdhcExchange = "wdhcExchange"
NetEvt.wdhcReceiveTask = "wdhcReceiveTask"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 457001
end

--清理
function M:Release()
    _instance = nil
end

--公用方法

---@return WenDaoActInfoData
function M:GetMainInfo()
    return self.mainInfoData
end

function M:GetStoreInfo()
    return self.shopDatas
end

function M:GetTaskInfo()
    return self.taskDatas
end

---@class WenDaoActInfoData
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
function M:wdhcActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/wdhcActivityInfo", data, RSP.wdhcActivityInfo, data)
end

function M:wdhcReceiveTask()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/wdhcReceiveTask", data, RSP.wdhcReceiveTask, data)
end

function M:wdhcTaskInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/wdhcTaskInfo", data, RSP.wdhcTaskInfo, data)
end

function M:wdhcExchange(id, count, product)
    local data = {activityId = self.activityId,id = id,num = count}
    local req_data = {activityId = self.activityId,id = id,num = count,product= product}
    HttpUtil.MjGamePost("activity/wdhcExchange", data, RSP.wdhcExchange, req_data)
end

function M:wdhcExchangeInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/wdhcExchangeInfo", data, RSP.wdhcExchangeInfo, data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.wdhcActivityInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.wdhcActivityInfo,data,req_data)
end

function RSP.wdhcExchangeInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data.products
    self.shopDatas = data
    Event.Brocast(NetEvt.wdhcExchangeInfo,data,req_data)
end

function RSP.wdhcTaskInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.wdhcTaskInfo,ret_data.data,req_data)
end

function RSP.wdhcExchange(ret_data,req_data)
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
    Event.Brocast(NetEvt.wdhcExchange,data,req_data)
end

function RSP.wdhcReceiveTask(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:wdhcActivityInfo()
    Event.Brocast(NetEvt.wdhcReceiveTask,data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
