--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class ActivityWorkPlaceModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.workplaceInfo = "workplaceInfo"
NetEvt.workplaceTasks = "workplaceTasks"
NetEvt.workplaceStore = "workplaceStore"
NetEvt.workplaceReceiveTask = "workplaceReceiveTask"
NetEvt.workplaceStoreExchange = "workplaceStoreExchange"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 312001
end

--清理
function M:Release()
    _instance = nil
end

--公用方法

---@return WorkplaceInfoData
function M:GetWorkplaceInfo()
    return self.workplaceInfoData
end

function M:GetWorkplaceStore()
    return self.shopDatas
end

function M:GetWorkplaceTasks()
    return self.taskDatas
end

---@class WorkplaceInfoData
---@field startTime number
---@field endTime number
---@field receiveStartTime number
---@field receiveEndTime number
---@field taskRedPoint boolean
---@field exchangeRedPoint boolean
---@field discountRedPoint boolean


--region-----------------------------------------REQ----------------------------
function M:workplaceInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/workplaceInfo", data, RSP.workplaceInfo, data)
end

function M:workplaceStore()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/workplaceStore", data, RSP.workplaceStore, data)
end

function M:workplaceTasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/workplaceTasks", data, RSP.workplaceTasks, data)
end

function M:workplaceStoreExchange(id,count,product)
    local data = {activityId = self.activityId,id = id,count = count}
    local req_data = {activityId = self.activityId,id = id,count = count,product= product}
    HttpUtil.MjGamePost("activity/workplaceStoreExchange", data, RSP.workplaceStoreExchange, req_data)
end

function M:workplaceReceiveTask()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/workplaceReceiveTask", data, RSP.workplaceReceiveTask, data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.workplaceInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.workplaceInfoData = data
    Event.Brocast(NetEvt.workplaceInfo,data,req_data)
end


function RSP.workplaceStore(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.shopDatas = data
    Event.Brocast(NetEvt.workplaceStore,data,req_data)
end

function RSP.workplaceTasks(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.workplaceTasks,ret_data.data,req_data)
end

function RSP.workplaceStoreExchange(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    local exchangeInfo = req_data.product
    local exchangeNum = req_data.count or 1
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
    Event.Brocast(NetEvt.workplaceStoreExchange,data,req_data)
end

function RSP.workplaceReceiveTask(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:workplaceInfo()
    Event.Brocast(NetEvt.workplaceReceiveTask,data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
