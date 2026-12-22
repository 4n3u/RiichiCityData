--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/04/23 10:43:08
    Comment:     诊断
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.webShareMarkJump  = "webShareMarkJump"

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

--endregion--------------------------------------REQ---------------------------

function M:webShareMarkJump(activityID)

    local data = {activityID = activityID}
    HttpUtil.MjGamePost("activity/webShareMarkJump", data, RSP.webShareMarkJump, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.webShareMarkJump(data,req_data)
    Event.Brocast(InternalEvt.webShareMarkJump, data.token, req_data) 
 end


--endregion--------------------------------------RSP----------------------------
return M


