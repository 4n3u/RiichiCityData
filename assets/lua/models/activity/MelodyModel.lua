--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/4 18:40:58
    Comment:    二周年-音律华章
]]
---@class MelodyModel
local M = class()

--网络消息
local RSP = {}
local activityId = 212001

--此模块使用到的事件定义
InternalEvt.anniversary2Interface = "anniversary2Interface" --主界面
InternalEvt.anniversary2TaskList = "anniversary2TaskList" --二周年任务列表
InternalEvt.anniversary2Receive = "anniversary2Receive" --二周年领取奖励
InternalEvt.anniversary2ShopInfo = "anniversary2ShopInfo" --商品信息
InternalEvt.anniversary2ShopBuy = "anniversary2ShopBuy" --商品购买

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
end

function M:SetActivityData(data)
    self.activityData = data
end

function M:GetActivityData()
    return self.activityData
end

--是否兑换结束
function M:IsExchangeEnd()
    return CommonHelper.GetCurrSrvTime() >= self.activityData.receiveEndTime
end

--是否活动结束
function M:IsActivityEnd()
    return CommonHelper.GetCurrSrvTime() >= self.activityData.endTime
end

--region-----------------------------------------REQ----------------------------

function M:anniversary2Interface()
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary2Interface", nil, RSP.anniversary2Interface, data)
end

function M:anniversary2TaskList()
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary2TaskList", data, RSP.anniversary2TaskList, data)
end

function M:anniversary2Receive(taskItemData)
    taskItemData.activityId = activityId
    local data = {activityId = activityId, id = taskItemData.id}
    HttpUtil.MjGamePost("activity/anniversary2Receive", data, RSP.anniversary2Receive, taskItemData)
end

function M:anniversary2ShopInfo()
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary2ShopInfo", data, RSP.anniversary2ShopInfo, data)
end

function M:anniversary2ShopBuy(id, num)
    local data = {activityId = activityId, id = id, num = num}
    HttpUtil.MjGamePost("activity/anniversary2ShopBuy", data, RSP.anniversary2ShopBuy, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.anniversary2Interface(data, req_data)
    Event.Brocast(InternalEvt.anniversary2Interface, data, req_data)
end

function RSP.anniversary2TaskList(data, req_data)
    Event.Brocast(InternalEvt.anniversary2TaskList, data.data, req_data)
end

function RSP.anniversary2Receive(data, req_data)
    Event.Brocast(InternalEvt.anniversary2Receive, data.data, req_data)
end

function RSP.anniversary2ShopInfo(data, req_data)
    Event.Brocast(InternalEvt.anniversary2ShopInfo, data.data, req_data)
end

function RSP.anniversary2ShopBuy(data, req_data)
    _instance.task_data = data.data
    Event.Brocast(InternalEvt.anniversary2ShopBuy, req_data)
end

--endregion--------------------------------------RSP----------------------------

return M
