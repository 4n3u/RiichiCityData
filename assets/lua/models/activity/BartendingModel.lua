--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class BartendingModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.bunnyGirlActivity = "bunnyGirlActivity"
NetEvt.bunnyGirlTasks = "bunnyGirlTasks"
NetEvt.bunnyGirlReceiveTasks = "bunnyGirlReceiveTasks"
NetEvt.bunnyGirlWineTasks = "bunnyGirlWineTasks"
NetEvt.bunnyGirlReceiveWineTask = "bunnyGirlReceiveWineTask"
NetEvt.bunnyGirlRefreshWineTasks = "bunnyGirlRefreshWineTasks"
NetEvt.bunnyGirlStore = "bunnyGirlStore"
NetEvt.bunnyGirlExchange = "bunnyGirlExchange"
NetEvt.bunnyGirlBartending = "bunnyGirlBartending"
NetEvt.bunnyGirlUserStories = "bunnyGirlUserStories"
NetEvt.bunnyGirlUserWineCabinet = "bunnyGirlUserWineCabinet"
NetEvt.bunnyGirlViewStory = "bunnyGirlViewStory"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 352001

    ---@type CommonActivityInfoData
    self.mainInfoData = nil
    ---@type ActivityStoreExchangeData[]
    self.miningShopData = nil
    ---@type BunnyGirlWineData[]
    self.bunnyGirlWineDatas = nil
    ---@type BunnyGirlWineTasksData
    self.bunnyGirlWineTasksData = nil
    ---@type TaskProgressData[]
    self.taskDatas = nil
    ---@type BunnyGirlWineData[]
    self.bunnyGirlUserStorieDatas = nil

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

---@return ActivityStoreExchangeData[]
function M:GetShopData()
    return self.miningShopData
end

---@return BunnyGirlWineData[]
function M:GetBunnyGirlWineDatas()
    return self.bunnyGirlWineDatas
end

---@return BunnyGirlWineTasksData
function M:GetBunnyGirlWineTaskDatas()
    return self.bunnyGirlWineTasksData
end

---@return TaskProgressData[]
function M:GetTaskDatas()
    return self.taskDatas
end

---@return BunnyGirlWineData[]
function M:GetBunnyGirlUserStories()
    return self.bunnyGirlUserStorieDatas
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
    if id then
        return "story_"..id
    end
end

---@class CommonActivityInfoData
---@field activityId number
---@field startTime number
---@field endTime number
---@field receiveEndTime number
---@field redPointTask boolean 普通任务页红点
---@field redPointSpecialTask boolean 活动任务页红点
---@field redPointExchange boolean 兑换页红点
---@field redPointGame boolean 游戏红点
---@field redPointDiscount boolean 折扣活动红点
---@field isPop boolean 第一次强弹

---@class BunnyGirlWineTasksData
---@field refreshCnt number 刷新次数
---@field receiveCnt number 接待次数
---@field data BunnyGirlWineTaskData[]

---@class BunnyGirlWineTaskData
---@field id number 任务id
---@field storyId number 剧情ID
---@field chapterId number 章节id
---@field level number 任务等级
---@field roleId number 角色id
---@field unlockId number 解锁酒类id
---@field isFinished boolean 是否已完成
---@field isCanDo boolean 是否能够做

---@class BunnyGirlWineData
---@field id number
---@field isUnlock boolean 是否解锁

---@class ActivityStoreExchangeData
---@field product Award 商品
---@field payment Award 支付方式
---@field limit number 购买限制
---@field times number 剩余购买次数
---@field id number 商品id

--region-----------------------------------------REQ----------------------------
--活动信息
function M:bunnyGirlActivity()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/bunnyGirlActivity", data, RSP.bunnyGirlActivity, data)
end

--任务信息
function M:bunnyGirlTasks(category)
    local data = {activityId = self.activityId,category = category}
    HttpUtil.MjGamePost("activity/bunnyGirlTasks", data, RSP.bunnyGirlTasks, data)
end

--领取任务奖励
function M:bunnyGirlReceiveTasks(category,award)
    local data = {activityId = self.activityId,category = category}
    HttpUtil.MjGamePost("activity/bunnyGirlReceiveTasks", data, RSP.bunnyGirlReceiveTasks, award)
end

--调酒任务
function M:bunnyGirlWineTasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/bunnyGirlWineTasks", data, RSP.bunnyGirlWineTasks, data)
end

--完成调酒任务
function M:bunnyGirlReceiveWineTask(roleId)
    local data = {activityId = self.activityId,roleId = roleId}
    HttpUtil.MjGamePost("activity/bunnyGirlReceiveWineTask", data, RSP.bunnyGirlReceiveWineTask, data)
end

--刷新调酒任务
function M:bunnyGirlRefreshWineTasks()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/bunnyGirlRefreshWineTasks", data, RSP.bunnyGirlRefreshWineTasks, data)
end

--商店信息
function M:bunnyGirlStore(index)
    local data = {activityId = self.activityId,index = index}
    HttpUtil.MjGamePost("activity/bunnyGirlStore", data, RSP.bunnyGirlStore, data)
end

--兑换
function M:bunnyGirlExchange(id,count,product)
    local data = {activityId = self.activityId,id = id,count = count}
    local req_data = {activityId = self.activityId,id = id,num = count,product= product}
    HttpUtil.MjGamePost("activity/bunnyGirlExchange", data, RSP.bunnyGirlExchange, req_data)
end

--调制酒
function M:bunnyGirlBartending(baseId,otherIds)
    local data = {activityId = self.activityId,baseId = baseId,otherIds = otherIds}
    HttpUtil.MjGamePost("activity/bunnyGirlBartending", data, RSP.bunnyGirlBartending, data)
end

--查看用户酒柜子
function M:bunnyGirlUserWineCabinet()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/bunnyGirlUserWineCabinet", data, RSP.bunnyGirlUserWineCabinet, data)
end

--用户解锁剧情列表
function M:bunnyGirlUserStories()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/bunnyGirlUserStories", data, RSP.bunnyGirlUserStories, data)
end

--查看剧情
function M:bunnyGirlViewStory(storyId,storyDoneType,isRefershView)
    local data = {activityId = self.activityId,storyId = storyId,storyDoneType = storyDoneType}

    local req_data = {isRefershView = isRefershView}
    HttpUtil.MjGamePost("activity/bunnyGirlViewStory", data, RSP.bunnyGirlViewStory, req_data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.bunnyGirlActivity(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    local data = ret_data.data
    self.mainInfoData = data
    Event.Brocast(NetEvt.bunnyGirlActivity,data,req_data)
end

function RSP.bunnyGirlTasks(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    local data = ret_data.data
    self.taskDatas = data
    Event.Brocast(NetEvt.bunnyGirlTasks,ret_data.data,req_data)
end

function RSP.bunnyGirlReceiveTasks(ret_data,award)
    ---@type BartendingModel
    local self = _instance
    local data = ret_data.data
    ---@type Award[]
    local rewards = data
    local newRewards = {}
    for i,reward in ipairs(rewards or {}) do
        if reward.category ~= EnumDefine.Category.Title then
            table.insert(newRewards,reward)
        end
    end
    if newRewards and #newRewards > 0 then
        CommonHelper.ShowReward(newRewards)
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:bunnyGirlActivity()
    Event.Brocast(NetEvt.bunnyGirlReceiveTasks,data)
end


function RSP.bunnyGirlExchange(ret_data,req_data)
    ---@type BartendingModel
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

    Event.Brocast(NetEvt.bunnyGirlExchange,data,req_data)
end

function RSP.bunnyGirlStore(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    ---@type ActivityStoreExchangeData
    local data = ret_data.data
    self.miningShopData = data
    Event.Brocast(NetEvt.bunnyGirlStore)
end

function RSP.bunnyGirlWineTasks(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    ---@type BunnyGirlWineTasksData
    local data = ret_data.data
    self.bunnyGirlWineTasksData = data

    Event.Brocast(NetEvt.bunnyGirlWineTasks,data,req_data)
end

function RSP.bunnyGirlReceiveWineTask(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    local data = ret_data
    Event.Brocast(NetEvt.bunnyGirlReceiveWineTask,data,req_data)
    self:bunnyGirlActivity()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function RSP.bunnyGirlRefreshWineTasks(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    ---@type BunnyGirlWineTasksData
    local data = ret_data.data
    self.bunnyGirlWineTasksData = data
    Event.Brocast(NetEvt.bunnyGirlRefreshWineTasks,data,req_data)
end


function RSP.bunnyGirlBartending(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    ---@type number
    local data = ret_data.data
    Event.Brocast(NetEvt.bunnyGirlBartending,data,req_data)
end

function RSP.bunnyGirlUserWineCabinet(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    ---@type BunnyGirlWineData[]
    local data = ret_data.data
    self.bunnyGirlWineDatas = data
    Event.Brocast(NetEvt.bunnyGirlUserWineCabinet,data,req_data)
end

function RSP.bunnyGirlUserStories(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    ---@type BunnyGirlWineData[]
    local data = ret_data.data
    self.bunnyGirlUserStorieDatas = data
    Event.Brocast(NetEvt.bunnyGirlUserStories,data,req_data)
end

function RSP.bunnyGirlViewStory(ret_data,req_data)
    ---@type BartendingModel
    local self = _instance
    if req_data and req_data.isRefershView then
        self:bunnyGirlWineTasks()
    end
    Event.Brocast(NetEvt.bunnyGirlViewStory)
end
--endregion--------------------------------------RSP----------------------------
return M
