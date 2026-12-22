--[[
    Auto generated activity model template.
]]
---@class LoveCareModel
local M = class()

local RSP = {}

NetEvt.nurseMonthActivityInfo = "nurseMonthActivityInfo"
NetEvt.nurseMonthTaskInfo = "nurseMonthTaskInfo"
NetEvt.nurseMonthExchangeInfo = "nurseMonthExchangeInfo"
NetEvt.nurseMonthExchange = "nurseMonthExchange"
NetEvt.nurseMonthReceiveTask = "nurseMonthReceiveTask"

local _instance

function M:Init()
    _instance = self
    self.activityId = 488001
end

function M:Release()
    _instance = nil
end

function M:GetMainInfo()
    return self.mainInfoData
end

function M:GetStoreInfo()
    return self.shopDatas
end

function M:GetTaskInfo()
    return self.taskDatas
end

function M:nurseMonthActivityInfo()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/nurseMonthActivityInfo", data, RSP.nurseMonthActivityInfo, data)
end

function M:nurseMonthReceiveTask(award)
    local data = { activityId = self.activityId }
    local req_data = { activityId = self.activityId, award = award }
    HttpUtil.MjGamePost("activity/nurseMonthReceiveTask", data, RSP.nurseMonthReceiveTask, req_data)
end

function M:nurseMonthTaskInfo()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/nurseMonthTaskInfo", data, RSP.nurseMonthTaskInfo, data)
end

function M:nurseMonthExchange(id, count, product)
    local data = { activityId = self.activityId, id = id, num = count }
    local req_data = { activityId = self.activityId, id = id, num = count, product = product }
    HttpUtil.MjGamePost("activity/nurseMonthExchange", data, RSP.nurseMonthExchange, req_data)
end

function M:nurseMonthExchangeInfo()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/nurseMonthExchangeInfo", data, RSP.nurseMonthExchangeInfo, data)
end

function RSP.nurseMonthActivityInfo(ret_data, req_data)
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.nurseMonthActivityInfo, data, req_data)
end

function RSP.nurseMonthExchangeInfo(ret_data, req_data)
    local self = _instance
    local data = ret_data.data and ret_data.data.products or {}
    self.shopDatas = data
    Event.Brocast(NetEvt.nurseMonthExchangeInfo, data, req_data)
end

function RSP.nurseMonthTaskInfo(ret_data, req_data)
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.nurseMonthTaskInfo, data, req_data)
end

function RSP.nurseMonthExchange(ret_data, req_data)
    local self = _instance
    local data = ret_data.data
    local exchangeInfo = req_data.product
    local exchangeNum = req_data.num or 1
    local rewards = {}
    if exchangeInfo then
        ---@type Award
        local reward = {}
        reward.count = exchangeInfo.count * exchangeNum
        reward.itemId = exchangeInfo.itemId
        reward.category = exchangeInfo.category
        if reward.category ~= EnumDefine.Category.Title then
            table.insert(rewards, reward)
        end
    end
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.nurseMonthExchange, data, req_data)
end

function RSP.nurseMonthReceiveTask(ret_data, req_data)
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:nurseMonthActivityInfo()
    Event.Brocast(NetEvt.nurseMonthReceiveTask, data, req_data)
end

return M
