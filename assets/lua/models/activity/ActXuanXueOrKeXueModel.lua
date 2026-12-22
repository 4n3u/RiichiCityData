--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2026/07/20 14:26:42
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.campBattleInfo   = "campBattleInfo"
NetEvt.campBattleRank   = "campBattleRank"
NetEvt.campBattleChoose = "campBattleChoose"

local _instance
--初始化
function M:Init()
    _instance        = self
    self.page_info  = nil
    self.rank_data = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetPageInfo()
    return self.page_info
end

function M:GetRankData(rankType)
    return self.rank_data[rankType]
end

--region-----------------------------------------REQ----------------------------

function M:campBattleInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/campBattleInfo", data, RSP.campBattleInfo, data)
end


function M:campBattleChoose(activityId,team)
    local data = {activityId = activityId,team = team}
    HttpUtil.MjGamePost("activity/campBattleChoose", data, RSP.campBattleChoose, data)
end

function M:campBattleRank(activityId,team)

        local data = {activityId = activityId,team = team}
    HttpUtil.MjGamePost("activity/campBattleRank", data, RSP.campBattleRank, data)
end

function M:CleanRankData()
    self.rank_data = {}
end

--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.campBattleInfo(ret_data,req_data)
    _instance.page_info = ret_data.data
    Event.Brocast(NetEvt.campBattleInfo,ret_data.data,req_data)
end

function RSP.campBattleChoose(ret_data,req_data)
    Event.Brocast(NetEvt.campBattleChoose,ret_data.data,req_data)
end

function RSP.campBattleRank(ret_data,req_data)
    _instance.rank_data[req_data.team] = ret_data.data
    Event.Brocast(NetEvt.campBattleRank,ret_data.data,req_data)
end
--endregion--------------------------------------RSP----------------------------
return M
