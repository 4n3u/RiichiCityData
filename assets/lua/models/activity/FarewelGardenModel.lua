--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class FarewelGardenModel
local M = class()

--缃戠粶娑堟伅
local RSP = {}

--本模块使用的事件定义
NetEvt.dbhtActivityInfo        = "dbhtActivityInfo"
NetEvt.dbhtTaskInfo            = "dbhtTaskInfo"
NetEvt.dbhtReceiveTask         = "dbhtReceiveTask"
NetEvt.dbhtExchangeInfo        = "dbhtExchangeInfo"
NetEvt.dbhtExchange            = "dbhtExchange"
NetEvt.dbhtStory               = "dbhtStory"
NetEvt.dbhtDoneStory           = "dbhtDoneStory"
NetEvt.dbhtGameInfo            = "dbhtGameInfo"
NetEvt.dbhtReceiveGameProgress = "dbhtReceiveGameProgress"


InternalEvt.dalActivityRefershRed = "dalActivityRefershRed"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 472001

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

    self.gameInfoData = nil
end

--娓呯悊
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
    UIHelper.HideView(UIViewDef.FarewelGardenMain)
    UIHelper.HideView(UIViewDef.FarewelGardenRule)

end


function M:PlayActBgMusic()
    local bg_name = "bgm_hall_salon"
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

function M:GetGameInfoData()
    return self.gameInfoData
end

--region-----------------------------------------REQ----------------------------
function M:dbhtActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dbhtActivityInfo", data, RSP.dbhtActivityInfo, data)
end

function M:dbhtTaskInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dbhtTaskInfo", data, RSP.dbhtTaskInfo, data)
end

function M:dbhtReceiveTask(category)
    local data = {activityId = self.activityId, category = category}
    HttpUtil.MjGamePost("activity/dbhtReceiveTask", data, RSP.dbhtReceiveTask, data)
end

function M:dbhtExchangeInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dbhtExchangeInfo", data, RSP.dbhtExchangeInfo, data)
end

function M:dbhtExchange(id, count, product)
    local data = {activityId = self.activityId, id = id, num = count}
    local req_data = {activityId = self.activityId, id = id, num = count, product= product}
    HttpUtil.MjGamePost("activity/dbhtExchange", data, RSP.dbhtExchange, req_data)
end

function M:dbhtStory()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dbhtStory", data, RSP.dbhtStory, data)
end

function M:dbhtDoneStory(story)
    local data = {activityId = self.activityId, story = story}
    HttpUtil.MjGamePost("activity/dbhtDoneStory", data, RSP.dbhtDoneStory, data)
end

function M:dbhtGameInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/dbhtGameInfo", data, RSP.dbhtGameInfo, data)
end

function M:dbhtReceiveGameProgress(id,category,awards)
    local data = {activityId = self.activityId,id = id,category = category,awards = awards}
    HttpUtil.MjGamePost("activity/dbhtReceiveGameProgress", data, RSP.dbhtReceiveGameProgress, data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.dbhtActivityInfo(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.dbhtActivityInfo,data,req_data)
end

function RSP.dbhtTaskInfo(ret_data,req_data)
    ---@type GHLycorisModel
    local self = _instance
    local data = ret_data.data --cumulativeProgress dailyProgress
    self.taskDatas = data
    Event.Brocast(NetEvt.dbhtTaskInfo,self.taskDatas,req_data)
end

function RSP.dbhtReceiveTask(ret_data,req_data)
    ---@type FarewelGardenModel
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:dbhtActivityInfo()
    Event.Brocast(NetEvt.dbhtReceiveTask,data,req_data)
end

function RSP.dbhtExchangeInfo(ret_data,req_data)
    ---@type FarewelGardenModel
    local self = _instance
    local data = ret_data.data.products
    self.storeDatas = data
    Event.Brocast(NetEvt.dbhtExchangeInfo,data,req_data)
end

function RSP.dbhtExchange(ret_data,req_data)
    ---@type FarewelGardenModel
    local self = _instance
    local data = ret_data.data
    local exchangeInfo = req_data.product
    local exchangeNum = req_data.num or 1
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
    Event.Brocast(NetEvt.dbhtExchange,data,req_data)
end

function RSP.dbhtStory(ret_data,req_data)
    ---@type FarewelGardenModel
    local self = _instance
    local data = ret_data.list
    self.plotDatas = data
    Event.Brocast(NetEvt.dbhtStory,data,req_data)
end

function RSP.dbhtDoneStory(ret_data,req_data)
    ---@type FarewelGardenModel
    local self = _instance
    local data = ret_data.data
    self:dbhtActivityInfo()
    ---@type Award[]
    local rewards = data or {}
    CommonHelper.ShowReward(rewards)
    Event.Brocast(NetEvt.dbhtDoneStory,data,req_data)
end

function RSP.dbhtGameInfo(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    self.gameInfoData = data
    Event.Brocast(NetEvt.dbhtGameInfo,data,req_data)
end

function RSP.dbhtReceiveGameProgress(ret_data,req_data)
    local self = _instance
    local data = ret_data.data
    Event.Brocast(NetEvt.dbhtReceiveGameProgress,data,req_data)
end

--endregion--------------------------------------RSP----------------------------


return M
