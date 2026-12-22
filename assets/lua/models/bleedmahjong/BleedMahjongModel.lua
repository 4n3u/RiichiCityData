--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/06/17 12:42:59
    Comment:      血流玩法
]]
---@class BleedMahjongModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.bleedingGameConfig           = "bleedingGameConfig"
NetEvt.readBleedingGame             = "readBleedingGame"
NetEvt.bleedingGameSign             = "bleedingGameSign"
NetEvt.bleedingGameCancel           = "bleedingGameCancel"
NetEvt.bleedingGameTaskProgress     = "bleedingGameTaskProgress"
NetEvt.bleedingGameReceiveTaskAward = "bleedingGameReceiveTaskAward"
NetEvt.bleedingGameRank             = "bleedingGameRank"

local _instance

--初始化
function M:Init()
    _instance           = self
    self.main_page_data = nil
    self.cfg_data       = nil
    self.task_data      = nil
    self.rank_data      = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:IsBleedPop()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.bleed_game_pop,0)
    return state == 0
end

function M:DoneBleedPop()
    csharp.PlayerPrefs.SetInt(PrefsKey.bleed_game_pop,1)
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetTaskData()
    return self.task_data
end

function M:GetIsFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.bleed_game_enter,0)
    return state == 0
end

function M:EnterDone()
   csharp.PlayerPrefs.SetInt(PrefsKey.bleed_game_enter,1)
end

function M:GetRankData(rank_type)
    return self.rank_data[rank_type]
end

function M:CleanRankData()
    self.rank_data = {}
end

--endregion--------------------------------------REQ---------------------------

function M:bleedingGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/bleedingGameConfig", data, RSP.bleedingGameConfig, data)
end

function M:readBleedingGame()
    local data = nil
    HttpUtil.MjGamePost("lobbys/readBleedingGame", data, RSP.readBleedingGame, data)
end

function M:bleedingGameSign(id,idx,chang_ci)
    local data = {id = id,idx = idx}
    local data2 = {id = id,idx = idx,chang_ci = chang_ci}
    HttpUtil.MjGamePost("lobbys/bleedingGameSign", data, RSP.bleedingGameSign, data2)
end

function M:bleedingGameCancel(matchID,configID,chang_ci)
    local data = {matchID = matchID,configID = configID}
    local data2 = {matchID = matchID,configID = configID,chang_ci = chang_ci}
    HttpUtil.MjGamePost("lobbys/bleedingGameCancel", data, RSP.bleedingGameCancel, data2)
end

function M:bleedingGameTaskProgress(activityId)
    
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/bleedingGameTaskProgress", data, RSP.bleedingGameTaskProgress, data)
end

function M:bleedingGameReceiveTaskAward(activityId,id,category)

    local data = {activityId = activityId,id = id,category = category}
    HttpUtil.MjGamePost("activity/bleedingGameReceiveTaskAward", data, RSP.bleedingGameReceiveTaskAward, data)
end

function M:bleedingGameRank(rankType)
    local data = {rankType = rankType - 1}
    HttpUtil.MjGamePost("lobbys/bleedingGameRank", data, RSP.bleedingGameRank, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.bleedingGameConfig(ret_data,req_data)
    _instance.main_page_data = ret_data.data
    Event.Brocast(NetEvt.bleedingGameConfig,ret_data.data,req_data)
end

function RSP.readBleedingGame(ret_data,req_data)
    Event.Brocast(NetEvt.readBleedingGame,ret_data.data,req_data)
end

function RSP.bleedingGameSign(ret_data,req_data)

    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddBleedMahjongMatch(ret_data.data.matchID, req_data.id,req_data.idx,req_data.chang_ci)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus, true)
    end
    Event.Brocast(NetEvt.bleedingGameSign,ret_data.data,req_data)  
end

function RSP.bleedingGameCancel(ret_data,req_data)

    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancelBleedMahjongMatch(req_data)
    Event.Brocast(NetEvt.bleedingGameCancel,ret_data.data,req_data)  
end

function RSP.bleedingGameTaskProgress(ret_data,req_data)
    _instance.task_data = ret_data.data
    Event.Brocast(NetEvt.bleedingGameTaskProgress,ret_data.data,req_data)  
end

function RSP.bleedingGameReceiveTaskAward(ret_data,req_data)
    local rewards = {}
    for k,item in pairs(ret_data.data or {} ) do
        local item = { itemId = item.itemId,num = item.count,category = item.category }
        table.insert(rewards,item)
    end
    Event.Brocast(NetEvt.bleedingGameReceiveTaskAward,ret_data.data,req_data,rewards)  
end

function RSP.bleedingGameRank(ret_data,req_data)
    
    local rank_type = req_data.rankType + 1
    _instance.rank_data[rank_type]= ret_data.data
    Event.Brocast(NetEvt.bleedingGameRank,ret_data.data,req_data)  
end

--endregion--------------------------------------RSP----------------------------
return M

