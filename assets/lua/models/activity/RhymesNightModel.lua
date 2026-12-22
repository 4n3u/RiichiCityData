--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class RhymesNightModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.nightRhymesActivity = "nightRhymesActivity"
NetEvt.nightRhymesTasks = "nightRhymesTasks"
NetEvt.nightRhymesReceiveTasks = "nightRhymesReceiveTasks"
NetEvt.nightRhymesStore = "nightRhymesStore"
NetEvt.nightRhymesExchange = "nightRhymesExchange"


local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 363001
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
---@class RhymesNightInfoData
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
function M:nightRhymesActivity()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/nightRhymesActivity", data, RSP.nightRhymesActivity, data)
end

function M:nightRhymesStore()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/nightRhymesStore", data, RSP.nightRhymesStore, data)
end

function M:nightRhymesTasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/nightRhymesTasks", data, RSP.nightRhymesTasks, data)
end

function M:nightRhymesExchange(id, count, product)
    local data = {activityId = self.activityId,id = id,count = count}
    local req_data = {activityId = self.activityId,id = id,count = count,product= product}
    HttpUtil.MjGamePost("activity/nightRhymesExchange", data, RSP.nightRhymesExchange, req_data)
end

function M:nightRhymesReceiveTasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/nightRhymesReceiveTasks", data, RSP.nightRhymesReceiveTasks, data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.nightRhymesActivity(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.nightRhymesActivity,data,req_data)
end

function RSP.nightRhymesStore(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.shopDatas = data
    Event.Brocast(NetEvt.nightRhymesStore,data,req_data)
end

function RSP.nightRhymesTasks(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.nightRhymesTasks,ret_data.data,req_data)
end

function RSP.nightRhymesExchange(ret_data,req_data)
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
    Event.Brocast(NetEvt.nightRhymesExchange,data,req_data)
end

function RSP.nightRhymesReceiveTasks(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:nightRhymesActivity()
    Event.Brocast(NetEvt.nightRhymesReceiveTasks,data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
