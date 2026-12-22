--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        :
    Comment:
]]
---@class FuriousSprintModel
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.furiousSprintInfo = "furiousSprintInfo"
NetEvt.furiousSprintReceiveAward = "furiousSprintReceiveAward"
NetEvt.furiousSprintShopBuy = "furiousSprintShopBuy"

local _instance
--初始化
function M:Init()
    _instance = self
    self.main_page_data = {}
    self.currency_data = nil
    self.redppoint_data = nil
    self.is_login_redpoint = true
end

--清理
function M:Release()
    _instance = nil
    self.main_page_data = {}
    self.currency_data = nil
    self.redppoint_data = nil
end

--公用方法
--%@modle_public_fun

function M:GetMainPageData(tag)
    return self.main_page_data[tag]
end

function M:CleanMainPageData()
    self.main_page_data = {}
end

function M:GetRedPointData()
    return self.redppoint_data
end

function M:GetCurrencyData()
    return self.currency_data
end

function M:GetIsLoginRedPoint()
    return self.is_login_redpoint
end

function M:SetIsLoginRedPoint(flag)
    self.is_login_redpoint = flag
end


function M:GetActivityRedState(activityRed)
    local finalRed = activityRed
    --[[local redData = self:GetRedPointData()
    if activityRed and redData and not redData.taskRed and not redData.aimRed and redData.shopRed and not self:GetIsLoginRedPoint() then
        finalRed = false
    end]]
    return finalRed
end

--endregion--------------------------------------REQ---------------------------
function M:furiousSprintInfo(activityId)
    local data = { activityId = activityId}
    HttpUtil.MjGamePost("activity/furiousSprintInfo", data, RSP.furiousSprintInfo, data)
end

function M:furiousSprintCumulativeTask(activityId)
    local data = { activityId = activityId}
    HttpUtil.MjGamePost("activity/furiousSprintCumulativeTask", data, RSP.furiousSprintCumulativeTask, data)
end

function M:furiousSprintShopInfo(activityId)
    local data = { activityId = activityId}
    HttpUtil.MjGamePost("activity/furiousSprintShopInfo", data, RSP.furiousSprintShopInfo, data)
end

function M:furiousSprintReceiveAward(activityId, taskIds, taskType)
    local data = { activityId = activityId,ids = taskIds,category = taskType}
    HttpUtil.MjGamePost("activity/furiousSprintReceiveAward", data, RSP.furiousSprintReceiveAward, data)
end

function M:furiousSprintShopBuy(activityId, id, num)
    local data = { activityId = activityId,id = id,num = num}
    HttpUtil.MjGamePost("activity/furiousSprintShopBuy", data, RSP.furiousSprintShopBuy, data)
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.ActivityFuriousSprint)
    UIHelper.HideView(UIViewDef.ActivityFuriousSprintRule)
end

--region-----------------------------------------RSP----------------------------
function RSP.furiousSprintInfo(ret_data,req_data)
    ---@type FuriousSprintModel
    local self = _instance
    self.currency_data = {
        flagNum = ret_data.data.flagNum,
        tireNum = ret_data.data.tireNum,
    }
    self.redppoint_data = {
        shopRed = ret_data.data.shopRed,
        taskRed = ret_data.data.dailyTaskRed,
        aimRed = ret_data.data.cumulativeTaskRed
    }

    for k,v in pairs(ret_data.data.dailyProgress or {}) do
        v.netidx = k
    end
    self.main_page_data[1] = ret_data.data
    Event.Brocast(NetEvt.furiousSprintInfo, ret_data.data, 1)
end

function RSP.furiousSprintCumulativeTask(ret_data,req_data)
    ---@type FuriousSprintModel
    local self = _instance
    local taskData = {}
    taskData.cumulativeProgress = ret_data.data
    for k,v in pairs(taskData.cumulativeProgress or {}) do
        v.netidx = k
    end
    self.main_page_data[2] = taskData
    Event.Brocast(NetEvt.furiousSprintInfo, taskData, 2)
end

function RSP.furiousSprintShopInfo(ret_data,req_data)
    ---@type FuriousSprintModel
    local self = _instance
    self.main_page_data[3] = ret_data.data
    Event.Brocast(NetEvt.furiousSprintInfo, ret_data.data, 3)
end

function RSP.furiousSprintReceiveAward(ret_data, req_data)
    Event.Brocast(NetEvt.furiousSprintReceiveAward, ret_data, req_data)
end

function RSP.furiousSprintShopBuy(ret_data, req_data)
    Event.Brocast(NetEvt.furiousSprintShopBuy, ret_data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
