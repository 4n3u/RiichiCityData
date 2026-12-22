--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/04/06 10:43:08
    Comment:      樱花祭
]]
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.cherryUserInfo = "cherryUserInfo"
NetEvt.cherryReceiveAward = "cherryReceiveAward"
NetEvt.cherryMarketBuy = "cherryMarketBuy"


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

--endregion--------------------------------------REQ---------------------------

function M:cherryUserInfo(activityId,tag)
    local data = { activityId = activityId,tag = tag}
    HttpUtil.MjGamePost("activity/cherryUserInfo", data, RSP.cherryUserInfo, data)
end

function M:cherryReceiveAward(activityId,taskId,taskType)
    local data = { activityId = activityId,taskId = taskId,taskType = taskType}
    HttpUtil.MjGamePost("activity/cherryReceiveAward", data, RSP.cherryReceiveAward, data)
end

function M:cherryMarketBuy(activityId,id,num)
    local data = { activityId = activityId,id = id,num = num}
    HttpUtil.MjGamePost("activity/cherryMarketBuy", data, RSP.cherryMarketBuy, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.cherryUserInfo(ret_data,req_data)
    _instance.currency_data = {
        cherry = ret_data.result.activityItem10031Num,
        biscuit = ret_data.result.activityItem10032Num,
    }
    _instance.redppoint_data = {
        shopRed = ret_data.result.productRed,
        taskRed = ret_data.result.dailyTaskRed,
        aimRed = ret_data.result.cumulativeTaskRed
    }

    for k,v in pairs(ret_data.result.dailyProgress or {}) do
        v.netidx = k    
    end

    for k,v in pairs(ret_data.result.cumulativeProgress or {}) do
        v.netidx = k    
    end
    _instance.main_page_data[req_data.tag] = ret_data.result

    Event.Brocast(NetEvt.cherryUserInfo, ret_data.result, req_data)
end

function RSP.cherryReceiveAward(ret_data,req_data)
    Event.Brocast(NetEvt.cherryReceiveAward, ret_data, req_data)
end

function RSP.cherryMarketBuy(ret_data,req_data)
    Event.Brocast(NetEvt.cherryMarketBuy, ret_data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
