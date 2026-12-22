--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/08/14 10:43:08
    Comment:    寿司小游戏
]]
local M = class()
--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.jdSignPage = "jdSignPage"
NetEvt.jdSignAward  = "jdSignAward"

local _instance
--初始化
function M:Init()
    _instance = self
    self.sign_data = nil
end
--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetSignData()
    return self.sign_data
end


--endregion--------------------------------------REQ---------------------------
function M:jdSignPage(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/jdSignPage", data, RSP.jdSignPage, data)
end

function M:jdSignAward(activityId,id,category,rewards)
    
    local data = {activityId = activityId,id = id,category = category}
    local data2 = {activityId = activityId,id = id,category = category,rewards = rewards}
    HttpUtil.MjGamePost("activity/jdSignAward", data, RSP.jdSignAward, data2)
end

--endregion--------------------------------------RSP----------------------------

function RSP.jdSignPage(ret_data,req_data)
    _instance.sign_data = ret_data.data
    Event.Brocast(NetEvt.jdSignPage,ret_data.data,req_data)
end

function RSP.jdSignAward(ret_data,req_data)

    Event.Brocast(NetEvt.jdSignAward,ret_data.data,req_data,req_data.rewards)
end


return M


