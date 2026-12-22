--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/08/14 10:43:08
    Comment:    GH GameMatch报名
]]
local M = class()
--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.ghMatchActivityInfo = "ghMatchActivityInfo"
NetEvt.ghMatchActivitySign  = "ghMatchActivitySign"

local _instance
--初始化
function M:Init()
    _instance = self
    self.main_data = nil
end
--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetMainData()
    return self.main_data
end

--endregion--------------------------------------REQ---------------------------
function M:ghMatchActivityInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/ghMatchActivityInfo", data, RSP.ghMatchActivityInfo, data)
end

function M:ghMatchActivitySign(activityId,firstChoose,secondChoose,thirdChoose)
    local data = {activityId = activityId,firstChoose = firstChoose,secondChoose = secondChoose,thirdChoose = thirdChoose}
    HttpUtil.MjGamePost("activity/ghMatchActivitySign", data, RSP.ghMatchActivitySign, data)
end

--endregion--------------------------------------RSP----------------------------

function RSP.ghMatchActivityInfo(ret_data,req_data)
    _instance.main_data = ret_data.data
    Event.Brocast(NetEvt.ghMatchActivityInfo,ret_data.data,req_data)
end

function RSP.ghMatchActivitySign(ret_data,req_data)

    Event.Brocast(NetEvt.ghMatchActivitySign,ret_data.data,req_data)
end

return M


