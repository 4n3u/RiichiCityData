--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class GHLycorisModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.ghActivityInfo = "ghActivityInfo"
NetEvt.ghTaskInfo = "ghTaskInfo"
NetEvt.ghReceiveTask = "ghReceiveTask"
NetEvt.miningActivityInfo = "miningActivityInfo"
NetEvt.miningActivityDoDig = "miningActivityDoDig"
NetEvt.miningActivityDoDigAll = "miningActivityDoDigAll"
NetEvt.miningActivityDoReset = "miningActivityDoReset"
NetEvt.miningActivityHistory = "miningActivityHistory"
NetEvt.miningGetBigReward = "miningGetBigReward"

InternalEvt.ghActivityRefershRed = "ghActivityRefershRed"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 351001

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

    self.stroyIdMap = {
        [1] = 801501,
        [2] = 801502,
    }
end

--清理
function M:Release()
    _instance = nil
end

--公用方法

---@return GHActivityInfoData
function M:GetMainInfo()
    return self.mainInfoData
end

---@return MiningActivityData
function M:GetMiningActivityData()
    return self.miningActivityData
end

---@return miningActivityDoDigResultInfo
function M:GetMiningActivityDoDigResultInfo()
    return self.miningActivityDoDigResultInfo
end

---@return miningActivityLevelHistoryInfo[]
function M:GetMiningActivityLevelHistoryInfos()
    return self.miningActivityLevelHistoryInfos
end

---@return TaskProgressData[]
function M:GetTaskDatas()
    return self.taskDatas
end

--关闭所有风林火山相关界面
function M:CloseAllGHPanel()
    UIHelper.HideView(UIViewDef.GHLycorisRule)
    UIHelper.HideView(UIViewDef.GHLycorisBack)
    UIHelper.HideView(UIViewDef.GHLycorisGuide)
    UIHelper.HideView(UIViewDef.GHLycorisMain)
    UIHelper.HideView(UIViewDef.GHLycorisTask)
    UIHelper.HideView(UIViewDef.GHLycorisBlindBox)
    UIHelper.HideView(UIViewDef.GHLycorisBlindBoxPop)
end

function M:GetStroyNameById(id)
    if self.stroyIdMap[id] then
        return "story_"..self.stroyIdMap[id]
    end
end

function M:PlayActBgMusic()
    local bg_name = "bgm_hall_wedding"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

---@class GHActivityInfoData
---@field activityId number
---@field startTime number
---@field endTime number
---@field receiveEndTime number
---@field redPointTask boolean
---@field redPointGame boolean 游戏红点
---@field redPointMining boolean 开箱子红点
---@field isFirstView boolean
---@field levelList GHActivityLevelInfo[] GHActivityLevelInfo

---@class MiningActivityData
---@field tipsItemLeft number 提示的物品剩余的数量（招募券）
---@field totalAwardNum number 一层总共的奖励数
---@field receivedAwards MiningActivityReceivedAward[] 该层已经打开的奖励
---@field bonus MiningActivityLevelAward 本层大奖
---@field canReset number 是否可以开启下一层
---@field costItemId number 开箱所需代币
---@field costItemNum number 开一次箱所需代币数量
---@field level number 当前层数

---@class GHActivityLevelInfo
---@field id number 关卡
---@field status number 关卡状态 0-未解锁，1-已解锁

---@class MiningActivityReceivedAward
---@field index number 箱子位置索引(从0开始)
---@field awards Award[] 实际奖励

---@class MiningActivityLevelAward
---@field awards Award[] 实际奖励
---@field received boolean 是否领取过

---@class miningActivityDoDigAward
---@field index number 箱子位置索引(从0开始)
---@field awards Award[] 实际奖励
---@field isBonus boolean 是否是大奖

---@class miningActivityDoDigResultInfo
---@field awards miningActivityDoDigAward[] 开箱奖励
---@field canReset boolean
---@field tipsItemLeft number

---@class miningActivityLevelHistoryInfo
---@field level number 层数
---@field recycle number 是否为循环层
---@field levelAwards MiningActivityLevelAward[] 奖励

--region-----------------------------------------REQ----------------------------
function M:ghActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/ghActivityInfo", data, RSP.ghActivityInfo, data)
end

function M:ghTaskInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/ghTaskInfo", data, RSP.ghTaskInfo, data)
end

function M:ghReceiveTask(id)
    local data = {activityId = self.activityId,id = id}
    HttpUtil.MjGamePost("activity/ghReceiveTask", data, RSP.ghReceiveTask, data)
end

function M:miningActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/miningActivityInfo", data, RSP.miningActivityInfo, data)
end

function M:miningActivityDoDig(index)
    local data = {activityId = self.activityId,index = index}
    HttpUtil.MjGamePost("activity/miningActivityDoDig", data, RSP.miningActivityDoDig, data)
end

function M:miningActivityDoDigAll()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/miningActivityDoDigAll", data, RSP.miningActivityDoDigAll, data)
end

function M:miningActivityDoReset()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/miningActivityDoReset", data, RSP.miningActivityDoReset, data)
end

function M:miningActivityHistory()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/miningActivityHistory", data, RSP.miningActivityHistory, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.ghActivityInfo(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.ghActivityInfo,data,req_data)
end

function RSP.ghTaskInfo(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.ghTaskInfo,ret_data.data,req_data)
end

function RSP.ghReceiveTask(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:ghActivityInfo()
    self:ghTaskInfo()
    Event.Brocast(NetEvt.ghReceiveTask,data,req_data)
end


function RSP.miningActivityInfo(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    ---@type MiningActivityData
    local data = ret_data.data
    self.miningActivityData = data
    Event.Brocast(NetEvt.miningActivityInfo,data,req_data)
end

function RSP.miningActivityDoDig(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    ---@type miningActivityDoDigResultInfo
    local data = ret_data.data
    self.miningActivityDoDigResultInfo = data

    self.miningActivityData.canReset = data.canReset
    self.miningActivityData.tipsItemLeft = data.tipsItemLeft
    for i, reward in pairs(data.awards) do
        table.insert(self.miningActivityData.receivedAwards,reward)
    end

    local rewaradData = data.awards[1]
    local reward = rewaradData.awards[1]
    if reward.category == EnumDefine.Category.Title then
        reward = nil
    end
    if self.miningActivityData.level == 5 and data.isGetBigReward then
        local storyName = self:GetStroyNameById(2)
        if storyName then
            CommonHelper.PlayStoryByFileName(storyName,function()
                if reward then
                    CommonHelper.ShowReward(rewaradData.awards)
                end
                self:ghActivityInfo()
            end,true)
        end
    else
        if reward then
            CommonHelper.ShowReward(rewaradData.awards)
        end
    end
    Event.Brocast(NetEvt.miningActivityInfo)
    Event.Brocast(NetEvt.miningActivityDoDig,data,req_data)
    Event.Brocast(NetEvt.miningGetBigReward,data.isGetBigReward)
end

function RSP.miningActivityDoDigAll(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    ---@type miningActivityDoDigResultInfo
    local data = ret_data.data
    self.miningActivityDoDigResultInfo = data
    self.miningActivityData.canReset = data.canReset
    self.miningActivityData.tipsItemLeft = data.tipsItemLeft
    for i, reward in pairs(data.awards) do
        table.insert(self.miningActivityData.receivedAwards,reward)
    end
    local allRewards = {}
    local allRewardIndexs = {}
    for i, reward in pairs(data.awards) do
        for j, rewardItem in pairs(reward.awards) do
            if rewardItem.category ~= EnumDefine.Category.Title then
                table.insert(allRewards,rewardItem)
            end
        end
        allRewardIndexs[reward.index] = true
    end

    --[[if self.miningActivityData.level == 5 and data.isGetBigReward then
        local storyName = self:GetStroyNameById(2)
        if storyName then
            CommonHelper.PlayStoryByFileName(storyName,function()
                if #allRewards > 0 then
                    CommonHelper.ShowReward(allRewards)
                end
            end,true)
        end
    else
        if #allRewards > 0 then
            CommonHelper.ShowReward(allRewards)
        end
    end]]
    Event.Brocast(NetEvt.miningActivityDoDigAll,allRewardIndexs,allRewards)
    --Event.Brocast(NetEvt.miningGetBigReward,data.isGetBigReward)
end

function RSP.miningActivityDoReset(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    ---@type MiningActivityData
    local data = ret_data.data
    self.miningActivityData = data
    Event.Brocast(NetEvt.miningActivityDoReset,data,req_data)
end

function RSP.miningActivityHistory(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    ---@type miningActivityLevelHistoryInfo[]
    local data = ret_data.data
    self.miningActivityLevelHistoryInfos = data
    Event.Brocast(NetEvt.miningActivityHistory,data,req_data)
end

--endregion--------------------------------------RSP----------------------------

function M:webShareMarkJump()
    local data = {activityID = 368001}
    HttpUtil.MjGamePost("activity/webShareMarkJump", data, RSP.webShareMarkJump, data)
end

function RSP.webShareMarkJump(data,req_data)
    Event.Brocast(InternalEvt.webShareMarkJump, data.token, req_data)
end

return M
