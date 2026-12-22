---@class DropMjGameModel
local M = class()
---@type DropMjGameModel
local _instance
local json = require "cjson"

local ActivityId = 248001

NetEvt.mjTetrisResult = "mjTetrisResult"
NetEvt.mjTetrisInfo = "mjTetrisInfo"
NetEvt.mjTetrisRank = "mjTetrisRank"
NetEvt.mjTetrisRankAll = "mjTetrisRankAll"
NetEvt.mjTetrisReceiveTaskAward = "mjTetrisReceiveTaskAward"
NetEvt.mjTetrisClear = "mjTetrisClear"

local verifyKey = "FHpNeDQctxG5h3tjteUZ"

local arrayKey = {
    "cardList",
    "baoPaiList",
    "liBaoPaiList",
    "fangList",
}

--网络消息
local RSP = {}

--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
end

function M:GetActivityInfoData()
    return self.dropMjGameInfoData
end

function M:TryFixReqEmptyArrayData(key, data)
    local array = data[key]
    if array and #array <= 0 then
        data[key] = json.EMPTY_ARRAY
    end
end

function M:FixArrayJsonEncode(array)
    return array == json.EMPTY_ARRAY and "[]" or json.encode(array)
end

function M:CardListToJson(melds)
    local str = "["
    for i, meld in ipairs(melds or {}) do
        str = str .. "["
        for j, v in ipairs(meld) do
            str = str .. string.format("{\"card\":%d,\"isBackup\":%s}", v.card, v.isBackup)
            if j ~= #meld then
                str = str .. ","
            end
        end
        str = str .. "]"
        if i ~= #melds then
            str = str .. ","
        end
    end
    str = str .. "]"
    return str
end

--region-----------------------------------------REQ----------------------------

function M:mjTetrisResult(gameType, isFinal, round, gameInfo)
    if gameInfo then

        for i, key in ipairs(arrayKey) do
            self:TryFixReqEmptyArrayData(key, gameInfo)
        end

        local cardListStr = self:CardListToJson(gameInfo.cardList)
        local baoPaiListStr = self:FixArrayJsonEncode(gameInfo.baoPaiList)
        local liBaoPaiListStr = self:FixArrayJsonEncode(gameInfo.liBaoPaiList)
        local fangListStr = self:FixArrayJsonEncode(gameInfo.fangList)

        local userId = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()

        local formatStr = "%s_%s_%s_%s_%s_%s_%s_%s_%s_%s_%s"
        local verifyStr = string.format(formatStr, userId, gameType, round, cardListStr, baoPaiListStr, liBaoPaiListStr, gameInfo.changFeng, gameInfo.menFeng, fangListStr, gameInfo.endlessCurData, verifyKey)

        gameInfo.verify = csharp.Util.md5(verifyStr)
    end

    local data = {
        gameType = gameType,
        isFinal = isFinal,
        gameNum = round,
        gameInfo = gameInfo ~= nil and { gameInfo } or json.EMPTY_ARRAY,
    }

    self.isSendingGameResult = true

    HttpUtil.MjGamePost("activity/mjTetrisResult", data, RSP.mjTetrisResult, data)
end

function M:mjTetrisInfo()
    local data = nil
    HttpUtil.MjGamePost("activity/mjTetrisInfo", data, RSP.mjTetrisInfo, data)
end

function M:mjTetrisRank(gameType)
    local data = { gameType = gameType }
    HttpUtil.MjGamePost("activity/mjTetrisRank", data, RSP.mjTetrisRank, data)
end

function M:mjTetrisRankAll(gameType)
    local data = { gameType = gameType }
    HttpUtil.MjGamePost("activity/mjTetrisRankAll", data, RSP.mjTetrisRankAll, data)
end

--function M:mjTetrisReceiveTaskAward(id)
--    local data = { activityId = ActivityId, id = id, category = 0 }
--    HttpUtil.MjGamePost("activity/mjTetrisReceiveTaskAward", data, RSP.mjTetrisReceiveTaskAward, data)
--end

function M:mjTetrisClear()
    local data = nil
    HttpUtil.MjGamePost("activity/mjTetrisClear", data, RSP.mjTetrisClear, data)
end

--endregion--------------------------------------REQ---------------------------

--region-----------------------------------------RSP----------------------------

function RSP.mjTetrisResult(data, req_data)
    _instance.isSendingGameResult = false

    Event.Brocast(NetEvt.mjTetrisResult, data, req_data)
end

function RSP.mjTetrisInfo(data, req_data)
    _instance.dropMjGameInfoData = data.data
    Event.Brocast(NetEvt.mjTetrisInfo, data.data)
end

function RSP.mjTetrisRank(data, req_data)
    Event.Brocast(NetEvt.mjTetrisRank, data.data, req_data)
end

function RSP.mjTetrisRankAll(data, req_data)
    Event.Brocast(NetEvt.mjTetrisRankAll, data.data, req_data)
end

--function RSP.mjTetrisReceiveTaskAward(data, req_data)
--    local self = _instance
--
--    ---@type Award[]
--    local rewards  = {}
--    for i, info in ipairs(self.dropMjGameInfoData.progressList) do
--        if info.id == req_data.id then
--            for j, v in ipairs(info.awardList) do
--                local reward = {}
--                reward.itemID = v.itemId
--                reward.num = v.count
--                table.insert(rewards,reward)
--            end
--            break
--        end
--    end
--
--    CommonHelper.ShowReward(rewards)
--
--    Event.Brocast(NetEvt.mjTetrisReceiveTaskAward, data.data)
--    _instance:mjTetrisInfo()
--end

function RSP.mjTetrisClear(data, req_data)
    Event.Brocast(NetEvt.mjTetrisClear, data)
end

--endregion--------------------------------------RSP----------------------------

return M