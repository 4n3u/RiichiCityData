--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class Anniversary4Model
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.anniversary4Activity = "anniversary4Activity"
NetEvt.anniversary4Tasks = "anniversary4Tasks"
NetEvt.anniversary4ReceiveTasks = "anniversary4ReceiveTasks"
NetEvt.anniversary4Store = "anniversary4Store"
NetEvt.anniversary4Exchange = "anniversary4Exchange"
NetEvt.anniversary4Stories = "anniversary4Stories"
NetEvt.anniversary4ReportStory = "anniversary4ReportStory"
NetEvt.anniversary4Ends = "anniversary4Ends"
NetEvt.anniversary4ReceiveEnds = "anniversary4ReceiveEnds"

InternalEvt.dalActivityRefershRed = "dalActivityRefershRed"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 401001

    ---@type MiningActivityData
    self.miningActivityData = nil

    ---@type GHActivityInfoData
    self.mainInfoData = nil

    ---@type miningActivityDoDigResultInfo
    self.miningActivityDoDigResultInfo = nil

    ---@type miningActivityLevelHistoryInfo[]
    self.miningActivityLevelHistoryInfos = nil

    ---@type TaskProgressData[]
    self.taskDatas = {}

    self.storeDatas = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法

---@return CommonActivityInfoData
function M:GetMainInfo()
    return self.mainInfoData
end

---@return
function M:GetStoreData()
    return self.storeDatas
end

---@return TaskProgressData[]
function M:GetTaskDatas()
    return self.taskDatas
end

function M:GetPlotDatas()
    return self.plotDatas
end

function M:GetPlotEndDatas()
    return self.plotEndDatas
end

--关闭所有相关界面
function M:CloseAllGHPanel()
    UIHelper.HideView(UIViewDef.Anniversary4Plot)
    UIHelper.HideView(UIViewDef.Anniversary4Main)
    UIHelper.HideView(UIViewDef.Anniversary4PlotList)
    UIHelper.HideView(UIViewDef.Anniversary4Rule)

end


function M:PlayActBgMusic()
    local bg_name = "bgm_event_4th"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end


function M:GetPlotLockIdCache()
    return self.lockPlotId
end

function M:SetPlotLockIdCache(lockPlotId)
    self.lockPlotId = lockPlotId
end


---@class DALActivityInfoDatas
---@field activityId number
---@field startTime number
---@field endTime number
---@field receiveEndTime number
---@field redPointTask boolean
---@field redPointGame boolean 游戏红点
---@field redPointMining boolean 开箱子红点
---@field isFirstView boolean
---@field levelList GHActivityLevelInfo[] GHActivityLevelInfo

---@class DALActivityDatas
---@field tipsItemLeft number 提示的物品剩余的数量（招募券）
---@field totalAwardNum number 一层总共的奖励数
---@field receivedAwards MiningActivityReceivedAward[] 该层已经打开的奖励
---@field bonus MiningActivityLevelAward 本层大奖
---@field canReset number 是否可以开启下一层
---@field costItemId number 开箱所需代币
---@field costItemNum number 开一次箱所需代币数量
---@field level number 当前层数

---@class DALActivityLevelInfos
---@field id number 关卡
---@field status number 关卡状态 0-未解锁，1-已解锁

---@class DALActivityReceivedAwards
---@field index number 箱子位置索引(从0开始)
---@field awards Award[] 实际奖励

---@class DALActivityLevelAwards
---@field awards Award[] 实际奖励
---@field received boolean 是否领取过

---@class DALActivityDoDigAwards
---@field index number 箱子位置索引(从0开始)
---@field awards Award[] 实际奖励
---@field isBonus boolean 是否是大奖

---@class DALActivityDoDigResultInfos
---@field awards miningActivityDoDigAward[] 开箱奖励
---@field canReset boolean
---@field tipsItemLeft number

---@class DALActivityLevelHistoryInfos
---@field level number 层数
---@field recycle number 是否为循环层
---@field levelAwards MiningActivityLevelAward[] 奖励

--region-----------------------------------------REQ----------------------------
function M:anniversary4Activity()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary4Activity", data, RSP.anniversary4Activity, data)
end

function M:anniversary4Tasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary4Tasks", data, RSP.anniversary4Tasks, data)
end

function M:anniversary4ReceiveTasks(id,category,awards)
    local data = {activityId = self.activityId,id = id,category = category,awards = awards}
    HttpUtil.MjGamePost("activity/anniversary4ReceiveTasks", data, RSP.anniversary4ReceiveTasks, data)
end

function M:anniversary4Store()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary4Store", data, RSP.anniversary4Store, data)
end

function M:anniversary4Exchange(id, count, product)
    local data = {activityId = self.activityId,id = id,count = count}
    local req_data = {activityId = self.activityId,id = id,count = count,product= product}
    HttpUtil.MjGamePost("activity/anniversary4Exchange", data, RSP.anniversary4Exchange, req_data)
end

function M:anniversary4Stories()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary4Stories", data, RSP.anniversary4Stories, data)
end

function M:anniversary4ReportStory(chapterId,endId)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    endId = endId or 0
    local orignVerify = string.format("%s_%s_%s_%s_%s",self.activityId,userID,chapterId,endId,"OADISNHY@2GY@RHZ")
    --local verifyCode = quizId.."_"..questionId.."_"..quizDay.."_quiz#20250221"
    local verify = csharp.Util.md5(orignVerify)
    --local verify = CommonHelper.GetEncryptStr(orignVerify)
    local data = {activityId = self.activityId,chapterId = chapterId,endId = endId,token = verify}
    HttpUtil.MjGamePost("activity/anniversary4ReportStory", data, RSP.anniversary4ReportStory, data)
end

function M:anniversary4Ends()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary4Ends", data, RSP.anniversary4Ends, data)
end

function M:anniversary4ReceiveEnds()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary4ReceiveEnds", data, RSP.anniversary4ReceiveEnds, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.anniversary4Activity(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.anniversary4Activity,data,req_data)
end

function RSP.anniversary4Tasks(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.anniversary4Tasks,ret_data.data,req_data)
end

function RSP.anniversary4ReceiveTasks(ret_data,req_data)
    ---@type Anniversary4Model
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:anniversary4Activity()
    Event.Brocast(NetEvt.anniversary4ReceiveTasks,data,req_data)
end

function RSP.anniversary4Store(ret_data,req_data)
    ---@type Anniversary4Model
    local self = _instance
    local data = ret_data.data
    self.storeDatas = data
    Event.Brocast(NetEvt.anniversary4Store,data,req_data)
end

function RSP.anniversary4Exchange(ret_data,req_data)
    ---@type Anniversary4Model
    local self = _instance
    local data = ret_data.data
    local exchangeInfo = req_data.product
    local exchangeNum = req_data.count or 1
    local rewards = {}
    ---@type Award
    local reward = {}
    reward.count = exchangeInfo.count * exchangeNum
    reward.itemId = exchangeInfo.itemId
    reward.category = exchangeInfo.category
    if reward.category ~= EnumDefine.Category.Title then
        table.insert(rewards,reward)
    end
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.anniversary4Exchange,data,req_data)
end

function RSP.anniversary4Stories(ret_data,req_data)
    ---@type Anniversary4Model
    local self = _instance
    local data = ret_data.data
    self.plotDatas = data.stories
    self.isFirstView = data.isFirstView
    Event.Brocast(NetEvt.anniversary4Stories,data,req_data)
end

function RSP.anniversary4ReportStory(ret_data,req_data)
    ---@type Anniversary4Model
    local self = _instance
    local data = ret_data.data
    self:anniversary4Activity()
    Event.Brocast(NetEvt.anniversary4ReportStory,data,req_data)
end

function RSP.anniversary4Ends(ret_data,req_data)
    ---@type Anniversary4Model
    local self = _instance
    local data = ret_data.data
    self.plotEndDatas = data
    Event.Brocast(NetEvt.anniversary4Ends,data,req_data)
end

function RSP.anniversary4ReceiveEnds(ret_data,req_data)
    ---@type Anniversary4Model
    local self = _instance
    local rewardData = ret_data.data
    if rewardData and #rewardData > 0 then
        CommonHelper.ShowReward(rewardData)
    end
    self:anniversary4Ends()
    self:anniversary4Activity()
    --Event.Brocast(NetEvt.anniversary4ReceiveEnds,data,req_data)
end

--endregion--------------------------------------RSP----------------------------


return M
