---@class CyberpunkModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.cyberActivityInfo = "cyberActivityInfo"
NetEvt.cyberTaskInfo = "cyberTaskInfo"
NetEvt.cyberExchangeInfo = "cyberExchangeInfo"
NetEvt.cyberExchange = "cyberExchange"
NetEvt.cyberReceiveTask = "cyberReceiveTask"
NetEvt.cyberGameInfo = "cyberGameInfo"
NetEvt.cyberGameRank = "cyberGameRank"
NetEvt.cyberGameRankAll = "cyberGameRankAll"
NetEvt.cyberGameResult = "cyberGameResult"
NetEvt.cyberReceiveGameProgressAward = "cyberReceiveGameProgressAward"

local verifyKey = "OADISNHY@2GY@RHZ"

--InternalEvt.xx = "xx"

---@type CyberpunkModel
local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 267001
    self.actItemId = 10077
    ---@type CyberpunkInfo
    self.cyberpunkInfoData = nil
    ---@type CyberpunkStoreItemInfo[]
    self.cyberpunkShopDatas = {}
    ---@type CyberpunkTaskInfo[]
    self.cyberpunkTaskDatas = {}
    ---@type CyberGameInfo
    self.gameInfoData = nil
    self.gameRankData = nil
    self.gameRankAllData = nil

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

--清理
function M:Release()
    _instance = nil
end

--region-----------------------------------------公共方法------------------------

function M:GetActItemId()
    return self.actItemId
end

function M:GetCyberpunkInfoData()
    return self.cyberpunkInfoData
end

function M:GetCyberpunkShopDatas()
    return self.cyberpunkShopDatas
end

function M:GetCyberpunkTaskDatas()
    return self.cyberpunkTaskDatas
end

function M:GetGameInfoData()
    return self.gameInfoData
end

function M:GetGameRankData()
    return self.gameRankData
end

function M:GetGameRankAllData()
    return self.gameRankAllData
end

function M:OnActivityEnd()
    self.activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    if UIHelper.IsViewShow(UIViewDef.PacManGame) then
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil, nil, function()
            CommonHelper.ShowTips(i18NStr.error_code_702)
            GameHelper.PlayDefaultBGM()
        end)
    else
        UIHelper.HideView(UIViewDef.ActivityCyberpunkTask)
        UIHelper.HideView(UIViewDef.ActivityCyberpunkShop)
        UIHelper.HideView(UIViewDef.ActivityCyberpunkRule)
        UIHelper.HideView(UIViewDef.ActivityCyberpunkGuide)
        UIHelper.HideView(UIViewDef.ActivityCyberpunkRank)
        UIHelper.HideView(UIViewDef.ActivityCyberpunkGameEnd)
        UIHelper.HideView(UIViewDef.ActivityCyberpunkGameEnter)
        UIHelper.HideView(UIViewDef.ActivityCyberpunkMain)
    end
end

--endregion--------------------------------------公共方法------------------------

--region-----------------------------------------REQ----------------------------

---获取活动信息
function M:cyberActivityInfo()
    self.activityModel:activityList()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/cyberActivityInfo", data, RSP.cyberActivityInfo, data)
end

---任务页信息
function M:cyberTaskInfo()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/cyberTaskInfo", data, RSP.cyberTaskInfo, data)
end

---兑换页信息
function M:cyberExchangeInfo()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/cyberExchangeInfo", data, RSP.cyberExchangeInfo, data)
end

---兑换物品
function M:cyberExchange(id, count, rewardData)
    local data = { activityId = self.activityId, id = id, count = count }
    HttpUtil.MjGamePost("activity/cyberExchange", data, RSP.cyberExchange, rewardData)
end

---领取任务奖励
function M:cyberReceiveTask()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/cyberReceiveTask", data, RSP.cyberReceiveTask, data)
end

---小游戏信息
function M:cyberGameInfo()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/cyberGameInfo", data, RSP.cyberGameInfo, data)
end

---小游戏好友排行榜
function M:cyberGameRank()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/cyberGameRank", data, RSP.cyberGameRank, data)
end

---小游戏全服排行榜
function M:cyberGameRankAll()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/cyberGameRankAll", data, RSP.cyberGameRankAll, data)
end

---小游戏结算
function M:cyberGameResult(score, scoreTimesList, hp, deadTimes, time, mapId, level, usePropTimes, propCnt)
    local userId = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local scoreTimesListStr = ""
    for i, v in ipairs(scoreTimesList) do
        if i < #scoreTimesList then
            scoreTimesListStr = scoreTimesListStr .. v .. ","
        else
            scoreTimesListStr = scoreTimesListStr .. v
        end
    end

    local formatStr = "%s_%s_%s_%s_%s_%s_%s_%s_%s_%s_%s_%s"
    local verifyStr = string.format(formatStr, userId, self.activityId, score, scoreTimesListStr, hp, deadTimes, time, mapId, level, usePropTimes, propCnt, verifyKey)

    local verify = csharp.Util.md5(verifyStr)

    local data = {
        activityId = self.activityId,
        score = score,
        scoreTimesList = scoreTimesList,
        hp = hp,
        deadTimes = deadTimes,
        time = time,
        mapId = mapId,
        level = level,
        usePropTimes = usePropTimes,
        propCnt = propCnt,
        verify = verify,
    }
    HttpUtil.MjGamePost("activity/cyberGameResult", data, RSP.cyberGameResult, data, true)
end

---小游戏进度奖励
function M:cyberReceiveGameProgressAward(id, category)
    local data = { activityId = self.activityId, id = id, category = category }
    HttpUtil.MjGamePost("activity/cyberReceiveGameProgressAward", data, RSP.cyberReceiveGameProgressAward, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

---获取活动信息
function RSP.cyberActivityInfo(ret_data, req_data)
    _instance.cyberpunkInfoData = ret_data.data
    Event.Brocast(NetEvt.cyberActivityInfo, ret_data.data, req_data)
end

---任务页信息
function RSP.cyberTaskInfo(ret_data, req_data)
    _instance.cyberpunkTaskDatas = ret_data.data
    Event.Brocast(NetEvt.cyberTaskInfo, ret_data.data, req_data)
end

---兑换页信息
function RSP.cyberExchangeInfo(ret_data, req_data)
    _instance.cyberpunkShopDatas = ret_data.data
    Event.Brocast(NetEvt.cyberExchangeInfo, ret_data.data, req_data)
end

---兑换物品
function RSP.cyberExchange(ret_data, rewardData)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    CommonHelper.ShowReward(rewardData)
    Event.Brocast(NetEvt.cyberExchange, ret_data.data, rewardData)
    _instance:cyberActivityInfo()
end

---领取任务奖励
function RSP.cyberReceiveTask(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    CommonHelper.ShowReward(ret_data.data)
    Event.Brocast(NetEvt.cyberReceiveTask, ret_data.data, req_data)
    _instance:cyberActivityInfo()
end

---小游戏信息
function RSP.cyberGameInfo(ret_data, req_data)
    _instance.gameInfoData = ret_data.data
    Event.Brocast(NetEvt.cyberGameInfo, ret_data.data, req_data)
end

---小游戏好友排行榜
function RSP.cyberGameRank(ret_data, req_data)
    _instance.gameRankData = ret_data.data
    Event.Brocast(NetEvt.cyberGameRank, ret_data.data, req_data)
end

---小游戏全服排行榜
function RSP.cyberGameRankAll(ret_data, req_data)
    _instance.gameRankAllData = ret_data.data
    Event.Brocast(NetEvt.cyberGameRankAll, ret_data.data, req_data)
end

---小游戏结算
function RSP.cyberGameResult(ret_data, req_data)
    Event.Brocast(NetEvt.cyberGameResult, ret_data, req_data)
end

---小游戏进度奖励
function RSP.cyberReceiveGameProgressAward(ret_data, req_data)
    local game_data = _instance:GetGameInfoData()
    local awards = nil
    local task_id = req_data.id
    local progressList = game_data.progressList
    for k, v in pairs(progressList or {}) do
        if v.id == task_id then
            v.status = EnumDefine.TaskStatus.Received
            awards = {}
            for _, award_data in ipairs(v.awardList) do
                awards[_] = { itemID = award_data.itemId, num = award_data.count, category = award_data.category }
            end
            break
        end
    end
    Event.Brocast(NetEvt.cyberReceiveGameProgressAward, ret_data.data, req_data, awards)
    _instance:cyberActivityInfo()
end

--endregion--------------------------------------RSP----------------------------

return M