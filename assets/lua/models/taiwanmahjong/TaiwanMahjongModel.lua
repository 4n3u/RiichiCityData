--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/10/22 12:42:59
    Comment:      台麻
]]

local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.taiwanGameConfig = "taiwanGameConfig"
NetEvt.taiwanGameSign = "taiwanGameSign"
NetEvt.taiwanGameCancel = "taiwanGameCancel"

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


function M:SetCache(root_idx,sub_idx)
    local obj = {
        root_idx = root_idx,
        sub_idx = sub_idx
    }
    local str = Json.encode(obj)
    csharp.PlayerPrefs.SetString(PrefsKey.taiwan_mahjong_rule_cache,str)
end

function M:GetCache()
    local str = csharp.PlayerPrefs.GetString(PrefsKey.taiwan_mahjong_rule_cache, "")
    if str == "" then
        return 1,1
    end
    local tb = Json.decode(str)
    return tb.root_idx,tb.sub_idx
end


--公用方法
--%@modle_public_fun

function M:GetMainPageData()
    return self.main_page_data
end

--endregion--------------------------------------REQ---------------------------

function M:taiwanGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/taiwanGameConfig", data, RSP.taiwanGameConfig, data)
end

function M:taiwanGameSign(id,idx)
    local data = {id = id}
    local req_data = {id = id,idx = idx}
    HttpUtil.MjGamePost("lobbys/taiwanGameSign", data, RSP.taiwanGameSign, req_data)
end

function M:taiwanGameCancel(matchID,configID)
    local data = {matchID = matchID,configID = configID}
    HttpUtil.MjGamePost("lobbys/taiwanGameCancel", data, RSP.taiwanGameCancel, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.taiwanGameConfig(ret_data,req_data)
    _instance.main_page_data = ret_data.data
    Event.Brocast(NetEvt.taiwanGameConfig, ret_data.data, req_data)
end

function RSP.taiwanGameSign(ret_data,req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddTaiwanMahjongMatch(ret_data.data,req_data.idx,req_data.id)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    Event.Brocast(NetEvt.taiwanGameSign, ret_data.data, req_data)
end

function RSP.taiwanGameCancel(ret_data,req_data)
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancleTaiwanMahjongMatch(req_data)
    Event.Brocast(NetEvt.taiwanGameCancel, ret_data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M

