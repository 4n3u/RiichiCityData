--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/1 12:03:44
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
