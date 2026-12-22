--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/02/07 12:42:59
    Comment:      悠悠麻将
]]
---@class YouYouMahjongModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.unoGameConfig = "unoGameConfig"
NetEvt.unoGameSign   = "unoGameSign"
NetEvt.unoGameCancel = "unoGameCancel"

-- 活动
NetEvt.unoActivityInfo = "unoActivityInfo"
NetEvt.unoActivityTaskInfo = "unoActivityTaskInfo"
NetEvt.unoActivityExchangeInfo = "unoActivityExchangeInfo"
NetEvt.unoActivityExchange = "unoActivityExchange"
NetEvt.unoActivityReceiveTask = "unoActivityReceiveTask"
NetEvt.unoActivityRankAll = "unoActivityRankAll"

local ActivityID = 326001

local _instance

--初始化
function M:Init()
    _instance = self
    self.main_page_data = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetMainPageData()
    return self.main_page_data
end

function M:PlayAgain(player_count,round)
    --再来一局，需要先回到大厅
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil , nil, function()
        if self.main_page_data == nil then
            return
        end
        local find_data = nil
        for k,v in pairs(self.main_page_data or {}) do
            if v.playerCount == player_count and round == v.Round then
                find_data = v
                break
            end
        end
    
        if find_data == nil then
            return
        end

        local sig_id = "bvgn113gm5c5il7c48uno1"

        if player_count == 3 then
            sig_id = "bvgn113gm5c5il7c48uno31"
        end

        if player_count == 2 then
            sig_id = "bvgn113gm5c5il7c48uno22"
        end
        
        self:unoGameSign(sig_id)
    end)
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()

end

function M:IsTriggerGuide()
    local idx = csharp.PlayerPrefs.GetInt(PrefsKey.youyou_guide_state,0)
    return idx == 1
end

function M:SetTriggerGuideDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.youyou_guide_state,1)
end

--endregion--------------------------------------REQ---------------------------

function M:unoGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/unoGameConfig", data, RSP.unoGameConfig, data)
end

function M:unoGameSign(id)    
    local data = {id = id}
    HttpUtil.MjGamePost("lobbys/unoGameSign", data, RSP.unoGameSign, data)
end

function M:unoGameCancel(matchID,configID)
    local data = {matchID = matchID,configID = configID}
    HttpUtil.MjGamePost("lobbys/unoGameCancel", data, RSP.unoGameCancel, data)
end

function M:unoActivityInfo()
    local data = {activityId = ActivityID}
    HttpUtil.MjGamePost("activity/unoActivityInfo", data, RSP.unoActivityInfo, data)
end

function M:unoActivityTaskInfo()
    local data = {activityId = ActivityID}
    HttpUtil.MjGamePost("activity/unoActivityTaskInfo", data, RSP.unoActivityTaskInfo, data)
end

function M:unoActivityExchangeInfo()
    local data = {activityId = ActivityID}
    HttpUtil.MjGamePost("activity/unoActivityExchangeInfo", data, RSP.unoActivityExchangeInfo, data)
end

function M:unoActivityExchange(id, count)
    local data = {activityId = ActivityID, id = id, count = count}
    HttpUtil.MjGamePost("activity/unoActivityExchange", data, RSP.unoActivityExchange, data)
end

function M:unoActivityReceiveTask()
    local data = {activityId = ActivityID}
    HttpUtil.MjGamePost("activity/unoActivityReceiveTask", data, RSP.unoActivityReceiveTask, data)
end

function M:unoActivityRankAll()
    local data = {activityId = ActivityID}
    HttpUtil.MjGamePost("activity/unoActivityRankAll", data, RSP.unoActivityRankAll, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.unoGameConfig(ret_data,req_data)
    _instance.main_page_data = ret_data.data

    log("the back data is %s",TableUtil.ToString(ret_data.data))
end

function RSP.unoGameSign(ret_data,req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddYouYouMahjongMatch(ret_data.data.matchID, req_data.id)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus, true)
    end
    Event.Brocast(NetEvt.unoGameSign, ret_data.data, req_data)
end

function RSP.unoGameCancel(ret_data,req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancelYouYouMahjongMatch(req_data)
    Event.Brocast(NetEvt.unoGameCancel,ret_data,req_data)
end

function RSP.unoActivityInfo(ret_data,req_data)
    Event.Brocast(NetEvt.unoActivityInfo, ret_data.data, req_data)
end

function RSP.unoActivityTaskInfo(ret_data,req_data)
    Event.Brocast(NetEvt.unoActivityTaskInfo, ret_data.data, req_data)
end

function RSP.unoActivityExchangeInfo(ret_data,req_data)
    Event.Brocast(NetEvt.unoActivityExchangeInfo, ret_data.data, req_data)
end

function RSP.unoActivityExchange(ret_data,req_data)
    Event.Brocast(NetEvt.unoActivityExchange, ret_data.data, req_data)

    _instance:unoActivityExchangeInfo()
    _instance:unoActivityInfo()
end

function RSP.unoActivityReceiveTask(ret_data,req_data)
    CommonHelper.ShowReward(ret_data.data)
    Event.Brocast(NetEvt.unoActivityReceiveTask, ret_data.data, req_data)

    _instance:unoActivityTaskInfo()
    _instance:unoActivityInfo()
end

function RSP.unoActivityRankAll(ret_data,req_data)
    Event.Brocast(NetEvt.unoActivityRankAll, ret_data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M

