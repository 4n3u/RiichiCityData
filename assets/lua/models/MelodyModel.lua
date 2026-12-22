--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/3 11:21:05
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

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

--公用方法
--%@modle_public_fun

--region-----------------------------------------REQ----------------------------

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

--endregion--------------------------------------RSP----------------------------
return M
