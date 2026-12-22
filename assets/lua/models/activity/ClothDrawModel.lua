--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/04/23 10:43:08
    Comment:    独珍服饰店
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.clothDrawActivityInfo = "clothDrawActivityInfo"
InternalEvt.clothDrawUserDraw = "clothDrawUserDraw"

InternalEvt.Refersh_XH_TAB_RED = "Refersh_XH_TAB_RED"
InternalEvt.Refersh_YDX_TAB_RED = "Refersh_YDX_TAB_RED"

local _instance
--初始化
function M:Init()
    _instance = self
    self.cloth_info_datas = {  }
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetClothInfoData(activityType)
    if nil == activityType then
        return
    end
    return self.cloth_info_datas[activityType]
end

--endregion--------------------------------------REQ---------------------------
function M:clothDrawActivityInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/clothDrawActivityInfo", data, RSP.clothDrawActivityInfo, data)
end

function M:clothDrawUserDraw(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/clothDrawUserDraw", data, RSP.clothDrawUserDraw, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.clothDrawActivityInfo(ret_data,req_data)
    local data = ret_data.data
    local activityType = CommonHelper.ActivityIdToActivityType(req_data.activityId)
    _instance.cloth_info_datas[activityType] = data
    Event.Brocast(InternalEvt.clothDrawActivityInfo,data,req_data)
end

function RSP.clothDrawUserDraw(ret_data,req_data)
    Event.Brocast(InternalEvt.clothDrawUserDraw,ret_data.data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M


