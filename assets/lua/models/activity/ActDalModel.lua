--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2026/01/29 10:43:08
    Comment:     
]]
local M = class()
--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.linkSignPage = "linkSignPage"
NetEvt.linkSignAward  = "linkSignAward"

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
function M:linkSignPage(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/linkSignPage", data, RSP.linkSignPage, data)
end

function M:linkSignAward(activityId,id,category,rewards)
    
    local data = {activityId = activityId,id = id,category = category}
    local data2 = {activityId = activityId,id = id,category = category,rewards = rewards}
    HttpUtil.MjGamePost("activity/linkSignAward", data, RSP.linkSignAward, data2)
end

--endregion--------------------------------------RSP----------------------------

function RSP.linkSignPage(ret_data,req_data)
    _instance.sign_data = ret_data.data
    Event.Brocast(NetEvt.linkSignPage,ret_data.data,req_data)
end

function RSP.linkSignAward(ret_data,req_data)

    Event.Brocast(NetEvt.linkSignAward,ret_data.data,req_data,req_data.rewards)
end


return M


