---@class SeventeenModel
local M = class()

---@type SeventeenModel
local _instance

--网络消息
local RSP = {}

NetEvt.seventeenGameConfig = "seventeenGameConfig"
NetEvt.seventeenGameSign = "seventeenGameSign"
NetEvt.seventeenGameCancel = "seventeenGameCancel"
NetEvt.readSeventeenGame = "readSeventeenGame"

--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
end

function M:CheckLeisureIsFirstEnter()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.SEVENTEEN_LEISURE_FIRST_ENTER,0)
    return state == 0
end

function M:SetLeisureFirstEnterDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.SEVENTEEN_LEISURE_FIRST_ENTER,1)
end

--region-----------------------------------------REQ----------------------------
function M:seventeenGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/seventeenGameConfig", data, RSP.seventeenGameConfig, data)
end

function M:seventeenGameSign(id, idx)
    local data = {id = id}
    local req_data = {id = id, idx = idx}
    HttpUtil.MjGamePost("lobbys/seventeenGameSign", data, RSP.seventeenGameSign, req_data)
end

function M:seventeenGameCancel(matchID, configID)
    local data = {matchID = matchID, configID = configID}
    HttpUtil.MjGamePost("lobbys/seventeenGameCancel", data, RSP.seventeenGameCancel, data)
end

function M:readSeventeenGame()
    local data = nil
    HttpUtil.MjGamePost("lobbys/readSeventeenGame", data, RSP.readSeventeenGame, data)
end
--endregion--------------------------------------REQ---------------------------


--region-----------------------------------------RSP----------------------------
function RSP.seventeenGameConfig(ret_data, req_data)
    Event.Brocast(NetEvt.seventeenGameConfig, ret_data.data, req_data)
end

function RSP.readSeventeenGame(ret_data, req_data)
    Event.Brocast(NetEvt.readSeventeenGame, ret_data.data, req_data)
end

function RSP.seventeenGameSign(ret_data, req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddSeventeenMatch(ret_data.data.matchID, req_data.idx, req_data.id)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    Event.Brocast(NetEvt.seventeenGameSign, ret_data.data, req_data)
end

function RSP.seventeenGameCancel(ret_data, req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancelSeventeenMatch(req_data)
    Event.Brocast(NetEvt.seventeenGameCancel, ret_data.data, req_data)
end
--endregion--------------------------------------RSP----------------------------

return M