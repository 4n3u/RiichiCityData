---@class AILogModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.aiPaiPuInfo = "aiPaiPuInfo"
NetEvt.aiPaiPuAnalysis = "aiPaiPuAnalysis"
NetEvt.aiPaiPuAnalysisOverview = "aiPaiPuAnalysisOverview"
NetEvt.aiPaiPuAnalysisDetail = "aiPaiPuAnalysisDetail"
NetEvt.studyHeartConfig = "studyHeartConfig"
NetEvt.paiPuAnalysis = "paiPuAnalysis"
NetEvt.paiPuAnalysisOverview = "paiPuAnalysisOverview"
NetEvt.paiPuAnalysisQuit = "paiPuAnalysisQuit"

local _instance
--初始化
function M:Init()
    _instance = self
    ---@type AIPaiPuAnalysisOverviewData
    self.aiLogResultInfo = nil
    ---@type table<number,boolean>
    self.aiPaiPuUsers = nil
    ---@type AIPaiPuAnalysisDetailData
    self.aiPaiPuAnalysisDetailData = nil

    self.isHideName = false
    self.matchLogResultInfo = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:GetIsHideName()
    return self.isHideName
end

function M:SetIsHideName(value)
    self.isHideName = value
end

--获得当前AI分析结果
---@return AIPaiPuAnalysisOverviewData
function M:GetAILogResultInfo()
    return self.aiLogResultInfo
end

function M:GetMatchLogResultInfo()
    return self.matchLogResultInfo
end


--获得当前AI详情
---@return AIPaiPuAnalysisDetailData
function M:GetCurAIPaiPuAnalysisDetailData()
    return self.aiPaiPuAnalysisDetailData
end

--获得当前AI分析过的用户
---@return table<number,boolean>
function M:GetCurAIPaiPuUsers()
    return self.aiPaiPuUsers or {}
end

function M:GetIsReCheck()
    return self.isReCheck
end

--
--获得当前AI分析的牌谱数据
---@return PaiPuAnalysisPlayersimpleInfo[]
function M:GetCurAIPaiPuPlayers()
    return self.aiPaiPuPlayers
end

--获得当前AI分析的所有数据
---@return
function M:GetCurAIPaiPuId()
    return self.aiPaiPuId
end

--获得AI牌谱配置信息
---@return StudyHeartConfig
function M:GetStudyHeartConfig()
    return self.aiPaiPuData
end

function M:GetStudyHeartLimit()
    ---@type StudyHeartConfig
    local studyHeartConfig =  self:GetStudyHeartConfig()
    if studyHeartConfig == nil then
        return 0
    end
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local remainTime = activityModel:GetVIPRemainTime()
    if remainTime > 0 then
        --有月卡返回月卡的最大数量
        return studyHeartConfig.vipDayLimit
    else
        --没有的话根据段位返回
        ---@type PlayerModel
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local maxStage = playerModel:GetMaxStageLevel()
        ---@type StudyHeartStageLevelConfig
        for i,studyHeartStageLevelConfig in pairs(studyHeartConfig.stageLevelLimit) do
            if studyHeartStageLevelConfig.to < 0 then
                if maxStage >= studyHeartStageLevelConfig.from then
                    return studyHeartStageLevelConfig.dayLimit,maxStage
                end
            end
            if maxStage >= studyHeartStageLevelConfig.from and maxStage <= studyHeartStageLevelConfig.to then
                return studyHeartStageLevelConfig.dayLimit,maxStage
            end
        end
    end
    return 0
end

function M:SetWatchUserId(userId)
    self.watchUserId = userId
end

function M:GetWatchUserId()
    return self.watchUserId
end

function M:SetResultJumpFun(fun)
    self.resultJumpFun = fun
end

function M:GetResultJumpFun()
    return self.resultJumpFun
end

function M:SetCacheLogInfo(info)
    self.cache_log_info = info
end

function M:GetCacheLogInfo()
    return self.cache_log_info
end

---@class AIPaiPuAnalysisHandInfoData
---@field handID string 手牌ID
---@field handPos number 手牌编号
---@field quanFeng number 圈风
---@field changCi number 场次
---@field benChangNum number 本场数
---@field dealerUserID number 庄家ID
---@field gameEndType GameEndType 游戏结束类型
---@field userGameEndType UserGameEndType 玩家游戏结束类型
---@field fuLouCount number 副露次数
---@field isExistLiZhi boolean 是否存在立直
---@field isExistTing boolean 是否存在听牌
---@field startPoints number 起始点数
---@field endPoints number 结束点数
---@field aiSameNum number AI 一致手数
---@field aiNotSameNum number AI 不一致手数


---@class AIPaiPuAnalysisPlayerData
---@field userID number 用户ID
---@field nickname string 昵称
---@field roleID number 角色ID
---@field skinID number 皮肤ID
---@field headTag number 头像图标
---@field profileFrameId number 头像框id
---@field headID number 个人头像id
---@field model number 形态
---@field startPoints number 开始的点数
---@field endPoints number 结束的点数
---@field rank number 排名
---@field stageLevel number 段位等级
---@field liZhiCount number 立直次数
---@field tingCount number 听牌次数
---@field huCount number 胡牌次数
---@field chongCount number 放铳次数
---@field handList AIPaiPuAnalysisHandInfoData[] 手牌信息


---@class AIPaiPuAnalysisOverviewData
---@field gamePlay number 游戏玩法
---@field playerCount number 玩家数量
---@field stageType number 场次类型
---@field round number 回合类型
---@field roomID string 房间ID
---@field userID number 用户ID
---@field aiStar number AI 评星数
---@field aiSameNum number AI 一致手数
---@field aiNotSameNum number AI 不一致手数
---@field gameCount number 总对局数
---@field liuJuCount number 流局数
---@field players AIPaiPuAnalysisPlayerData[] 玩家信息

---@class AIPaiPuAnalysisDetailData
---@field handList AIPaiPuAnalysisDetailHandInfo[] 房间ID

---@class AIPaiPuAnalysisEventActionInfo
---@field actionType ActionType 动作类型
---@field cards number[] 牌

---@class AIPaiPuAnalysisEventInfo
---@field eventPos number 事件位置
---@field eventType number 事件类型
---@field actionInfo AIPaiPuAnalysisEventActionInfo 动作信息
---@field actionList AIPaiPuAnalysisEventActionInfo[] 动作列表
---@field diffTingCount number 向听数


---@class AIPaiPuAnalysisUserEventInfo
---@field userID number 用户ID
---@field aiEventList AIPaiPuAnalysisEventInfo[] AI 事件列表

---@class AIPaiPuAnalysisDetailHandInfo
---@field handID string 手牌ID
---@field handPos number 手牌编号
---@field userEventList AIPaiPuAnalysisUserEventInfo[] AI 事件列表


--endregion--------------------------------------REQ---------------------------
--AI牌谱分析-获取AI牌谱信息
---@param roomID number 房间id
function M:aiPaiPuInfo(roomID)
    local data = {roomID = roomID}
    HttpUtil.MjGamePost("record/aiPaiPuInfo", data, RSP.aiPaiPuInfo)
end

function M:paiPuAnalysis(roomID)
    local data = {roomID = roomID}
    HttpUtil.MjGamePost("record/paiPuAnalysis", data, RSP.paiPuAnalysis,data)
end

function M:paiPuAnalysisOverview(roomID,keyValue)
    local data = {roomID = roomID,keyValue = keyValue}
    HttpUtil.MjGamePost("record/paiPuAnalysisOverview", data, RSP.paiPuAnalysisOverview,data)
end


--AI牌谱分析-分析AI牌谱
function M:aiPaiPuAnalysis(roomID,userID,isAll)
    local data = {roomID = roomID,userID = userID,isAll = isAll}
    HttpUtil.MjGamePost("record/aiPaiPuAnalysis", data, RSP.aiPaiPuAnalysis,data)
    csharp.PlayerPrefs.SetInt(PrefsKey.ailog_paipu_check_ .. roomID, userID)
end

--AI牌谱分析-AI牌谱数据总结页数据
function M:aiPaiPuAnalysisOverview(roomID,userID,is_summarize)
    local data = {roomID = roomID,userID = userID,is_summarize = is_summarize}
    HttpUtil.MjGamePost("record/aiPaiPuAnalysisOverview", data, RSP.aiPaiPuAnalysisOverview, data)
end

--AI牌谱分析-AI牌谱详细
function M:aiPaiPuAnalysisDetail(roomID,userID)
    local data = {roomID = roomID,userID = userID}
    HttpUtil.MjGamePost("record/aiPaiPuAnalysisDetail", data, RSP.aiPaiPuAnalysisDetail, data)
end

--AI牌谱获得求学之心配置
function M:studyHeartConfig()
    HttpUtil.MjGamePost("backpack/studyHeartConfig", nil, RSP.studyHeartConfig)
end

function M:paiPuAnalysisQuit(roomID)
    local data = {roomID = roomID}
    HttpUtil.MjGamePost("record/paiPuAnalysisQuit", data, RSP.paiPuAnalysisQuit, data)
end

--region-----------------------------------------RSP----------------------------

---@class PaiPuAnalysisPlayersimpleInfo
---@field userID number 用户ID
---@field nickname string 昵称
---@field endPoints number 结束的点数
---@field rank number 排名
---@field stageLevel number 段位等级

---@class StudyHeartConfig
---@field vipDayLimit number vip每日上限
---@field stageLevelLimit StudyHeartStageLevelConfig[] 段位等级上限

---@class StudyHeartStageLevelConfig
---@field from number 段位等级起始
---@field to number 段位等级结束
---@field dayLimit number 每日上限

function RSP.studyHeartConfig(data)
    local self = _instance
    ---@type StudyHeartConfig
    local aiPaiPuData = data.data
    self.aiPaiPuData = aiPaiPuData
    Event.Brocast(NetEvt.studyHeartConfig)
end

function RSP.aiPaiPuInfo(data,reward)
    local self = _instance
    local aiPaiPuUsers = {}
    for i,id in pairs(data.data.analyzedUsers) do
        aiPaiPuUsers[id] = true
    end
    self.aiPaiPuUsers = aiPaiPuUsers
    self.aiPaiPuPlayers = data.data.players
    self.aiPaiPuId = data.data.paiPuID
    self.isReCheck =  data.data.isReCheck
    Event.Brocast(NetEvt.aiPaiPuInfo)
end

function RSP.aiPaiPuAnalysis(data,req_data)
    local self = _instance
    Event.Brocast(NetEvt.aiPaiPuAnalysis, data.data,req_data)
end

function RSP.aiPaiPuAnalysisOverview(data,req_data)
    ---@type AILogModel
    local self = _instance

    ---@type AIPaiPuAnalysisOverviewData
    self.aiLogResultInfo = data.data
    Event.Brocast(NetEvt.aiPaiPuAnalysisOverview, data.data, req_data)
end

function RSP.aiPaiPuAnalysisDetail(data,req_data)
    ---@type AILogModel
    local self = _instance
    ---@type AIPaiPuAnalysisDetailData
    self.aiPaiPuAnalysisDetailData = data.data
    Event.Brocast(NetEvt.aiPaiPuAnalysisDetail, data.data, req_data)
end

function RSP.paiPuAnalysis(data,req_data)
    Event.Brocast(NetEvt.paiPuAnalysis, data.data,req_data)
end

function RSP.paiPuAnalysisOverview(data,req_data)

    local self = _instance
    self.matchLogResultInfo = data.data
    Event.Brocast(NetEvt.paiPuAnalysisOverview, data.data,req_data)
end

function RSP.paiPuAnalysisQuit(data,req_data)
    Event.Brocast(NetEvt.paiPuAnalysisQuit, data.data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M


