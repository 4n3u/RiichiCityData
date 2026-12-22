--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/18 11:17:27
    Comment: 
]]
local M = class()
NetEvt.cmd_user_red_dot = "cmd_user_red_dot"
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

--region-----------------------------------------REQ----------------------------

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

--endregion--------------------------------------RSP----------------------------
return M
