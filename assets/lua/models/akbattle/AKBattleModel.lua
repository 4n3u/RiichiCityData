---@class AKBattleModel
local M = class()

---@type AKBattleModel
local _instance

--网络消息
local RSP = {}

NetEvt.eastWestBattleInfo = "eastWestBattleInfo"
NetEvt.eastWestBattleChoose = "eastWestBattleChoose"
NetEvt.eastWestBattleRank = "eastWestBattleRank"
NetEvt.eastWestBattleReceive = "eastWestBattleReceive"

local ActivityId = 284001

--初始化
function M:Init()
    _instance = self

    self.activityInfo = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:GetActivityInfo()
    return self.activityInfo
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.AKBattleMain)
    UIHelper.HideView(UIViewDef.AKBattleRanking)
    UIHelper.HideView(UIViewDef.AKBattleShare)
end

--region-----------------------------------------REQ----------------------------
function M:eastWestBattleInfo()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/eastWestBattleInfo", data, RSP.eastWestBattleInfo, data)
end

function M:eastWestBattleChoose(team)
    local data = {activityId = ActivityId, team = team}
    HttpUtil.MjGamePost("activity/eastWestBattleChoose", data, RSP.eastWestBattleChoose, data)
end

function M:eastWestBattleRank(team)
    local data = {activityId = ActivityId, team = team}
    HttpUtil.MjGamePost("activity/eastWestBattleRank", data, RSP.eastWestBattleRank, data)
end

function M:eastWestBattleReceive()
    local data = {activityId = ActivityId}
    HttpUtil.MjGamePost("activity/eastWestBattleReceive", data, RSP.eastWestBattleReceive, data)
end
--endregion--------------------------------------REQ---------------------------

--region-----------------------------------------RSP----------------------------
function RSP.eastWestBattleInfo(ret_data, req_data)
    local self = _instance
    self.activityInfo = ret_data.data
    Event.Brocast(NetEvt.eastWestBattleInfo, ret_data.data, req_data)
end

function RSP.eastWestBattleChoose(ret_data, req_data)
    Event.Brocast(NetEvt.eastWestBattleChoose, ret_data.data, req_data)
end

function RSP.eastWestBattleRank(ret_data, req_data)
    Event.Brocast(NetEvt.eastWestBattleRank, ret_data.data, req_data)
end

function RSP.eastWestBattleReceive(ret_data, req_data)
    Event.Brocast(NetEvt.eastWestBattleReceive, ret_data.data, req_data)
end
--endregion--------------------------------------RSP----------------------------

return M