--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class DALLycorisModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.dalActivityInfo = "dalActivityInfo"
NetEvt.dalTasks = "dalTasks"
NetEvt.dalReceiveTasks = "ghReceiveTask"
NetEvt.dalExchange = "dalExchange"
NetEvt.dalExchangeInfo = "dalExchangeInfo"


InternalEvt.dalActivityRefershRed = "dalActivityRefershRed"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 372001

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

---@return GHActivityInfoData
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

--关闭所有相关界面
function M:CloseAllGHPanel()
    UIHelper.HideView(UIViewDef.DALLinkageMain)
    UIHelper.HideView(UIViewDef.DALLinkageRule)
    UIHelper.HideView(UIViewDef.DALLinkageGuide)
    UIHelper.HideView(UIViewDef.DALLinkageTask)
    UIHelper.HideView(UIViewDef.DALLinkageShop)
end


function M:PlayActBgMusic()
    local bg_name = "bgm_event_dal"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

---@class DALActivityInfoData
---@field activityId number
---@field startTime number
---@field endTime number
---@field receiveEndTime number
---@field redPointTask boolean
---@field redPointGame boolean 游戏红点
---@field redPointMining boolean 开箱子红点
---@field isFirstView boolean
---@field levelList GHActivityLevelInfo[] GHActivityLevelInfo

---@class DALActivityData
---@field tipsItemLeft number 提示的物品剩余的数量（招募券）
---@field totalAwardNum number 一层总共的奖励数
---@field receivedAwards MiningActivityReceivedAward[] 该层已经打开的奖励
---@field bonus MiningActivityLevelAward 本层大奖
---@field canReset number 是否可以开启下一层
---@field costItemId number 开箱所需代币
---@field costItemNum number 开一次箱所需代币数量
---@field level number 当前层数

---@class DALActivityLevelInfo
---@field id number 关卡
---@field status number 关卡状态 0-未解锁，1-已解锁

---@class DALActivityReceivedAward
---@field index number 箱子位置索引(从0开始)
---@field awards Award[] 实际奖励

---@class DALActivityLevelAward
---@field awards Award[] 实际奖励
---@field received boolean 是否领取过

---@class DALActivityDoDigAward
---@field index number 箱子位置索引(从0开始)
---@field awards Award[] 实际奖励
---@field isBonus boolean 是否是大奖

---@class DALActivityDoDigResultInfo
---@field awards miningActivityDoDigAward[] 开箱奖励
---@field canReset boolean
---@field tipsItemLeft number

---@class DALActivityLevelHistoryInfo
---@field level number 层数
---@field recycle number 是否为循环层
---@field levelAwards MiningActivityLevelAward[] 奖励

--region-----------------------------------------REQ----------------------------
function M:dalActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dalActivityInfo", data, RSP.dalActivityInfo, data)
end

function M:dalTasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dalTasks", data, RSP.dalTasks, data)
end

function M:dalReceiveTasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dalReceiveTasks", data, RSP.dalReceiveTasks, data)
end

function M:dalExchangeInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dalExchangeInfo", data, RSP.dalExchangeInfo, data)
end

function M:dalExchange(id, count, product)
    local data = {activityId = self.activityId,id = id,count = count}
    local req_data = {activityId = self.activityId,id = id,count = count,product= product}
    HttpUtil.MjGamePost("activity/dalExchange", data, RSP.dalExchange, req_data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.dalActivityInfo(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.dalActivityInfo,data,req_data)
end

function RSP.dalTasks(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.dalTasks,ret_data.data,req_data)
end

function RSP.dalReceiveTasks(ret_data,req_data)
    ---@type DALLycorisModel
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:dalActivityInfo()
    self:dalTasks()
    Event.Brocast(NetEvt.dalReceiveTasks,data,req_data)
end

function RSP.dalExchangeInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.storeDatas = data
    Event.Brocast(NetEvt.dalExchangeInfo,data,req_data)
end

function RSP.dalExchange(ret_data,req_data)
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
    Event.Brocast(NetEvt.dalExchange,data,req_data)
end

--endregion--------------------------------------RSP----------------------------

function M:webShareMarkJump()
    local data = {activityID = 397001}
    HttpUtil.MjGamePost("activity/webShareMarkJump", data, RSP.webShareMarkJump, data)
end

function RSP.webShareMarkJump(data,req_data)
    Event.Brocast(InternalEvt.webShareMarkJump, data.token, req_data)
end

return M
