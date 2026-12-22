--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/1/25 11:17:27
    Comment: 
]]
---@class RedDotModel
local M = class()
NetEvt.cmd_user_red_dot = "cmd_user_red_dot"
InternalEvt.clear_red_dot = "clear_red_dot"
--网络消息
local RSP = {}

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
    self.redpoint_list = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetRedDotState(redPointId)
    if self.redpoint_list and self.redpoint_list[tostring(redPointId)] then
        return self.redpoint_list[tostring(redPointId)]
    end
    return false
end

function M:SetRedDot(redPointId,flag)

    if self.redpoint_list then
        self.redpoint_list[tostring(redPointId)] = flag
        Event.Brocast(NetEvt.cmd_user_red_dot,self.redpoint_list)
    end
end

function M:InitRedDots(data)
    self.redpoint_list = data.redsType
    Event.Brocast(NetEvt.cmd_user_red_dot,self.redpoint_list)
end


--region-----------------------------------------REQ----------------------------
function M:userRedDot()
    HttpUtil.MjGamePost("mixed_client/userRedDot", nil, RSP.userRedDot, nil)
end

function M:clearUserRedDot(typeList)
    local data = {typeList = typeList}
    HttpUtil.MjGamePost("mixed_client/clearUserRedDot", data, RSP.clearUserRedDot, data)
end
--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.userRedDot(ret_data,req_data)
    local data = ret_data.data
    if data then
        _instance:InitRedDots(data)
    end
end

function RSP.clearUserRedDot(ret_data,req_data)
    local data = ret_data.typeList
    if data then
        _instance:InitRedDots(data)
    end
end


--endregion--------------------------------------RSP----------------------------
return M
