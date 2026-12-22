--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.roleCollectActivityInfo = "roleCollectActivityInfo"
NetEvt.roleCollectActivityReceive = "roleCollectActivityReceive"

local _instance
--初始化
function M:Init()
    _instance = self
    self.main_page_data = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetMainPageData()
    return self.main_page_data
end


--region-----------------------------------------REQ----------------------------
function M:roleCollectActivityInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/roleCollectActivityInfo", data, RSP.roleCollectActivityInfo, data)
end

function M:roleCollectActivityReceive(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/roleCollectActivityReceive", data, RSP.roleCollectActivityReceive, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.roleCollectActivityInfo(ret_data,req_data)
    local data = ret_data.data
    _instance.main_page_data = data
    Event.Brocast(NetEvt.roleCollectActivityInfo,data,req_data)
end

function RSP.roleCollectActivityReceive(ret_data,req_data)
    if _instance.main_page_data then
        _instance.main_page_data.state = 2
    end
    Event.Brocast(NetEvt.roleCollectActivityReceive,ret_data.data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
