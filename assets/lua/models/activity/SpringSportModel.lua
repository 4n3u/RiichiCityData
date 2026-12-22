---@class SpringSportModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.springSportActivityInfo = "springSportActivityInfo"
NetEvt.springSportTaskInfo = "springSportTaskInfo"
NetEvt.springSportStoreInfo = "springSportStoreInfo"
NetEvt.springSportExchange = "springSportExchange"
NetEvt.springSportReceiveTask = "springSportReceiveTask"


InternalEvt.Return_To_MainXXX = "Return_To_MaXXXin"

local _instance

local activityId = 301001
--初始化
function M:Init()
    _instance = self
    ---活动一
    ---@type springSportActivityInfo
    self.springSportActivityData = nil
    ---@type TaskProgress[]
    self.springSportTaskInfos = nil
    ---@type activityStoreExchangeInfo[]
    self.springSportShopInfos = nil
end

--清理
function M:Release()
    _instance = nil
end

--活动信息
---@return springSportActivityInfo
function M:GetSpringSportActivityInfo()
    return self.springSportActivityData
end

--任务信息
---@return TaskProgress[]
function M:GetSpringSportTaskInfos()
    return self.springSportTaskInfos
end

--商品信息
---@return activityStoreExchangeInfo[]
function M:GetActivityStoreExchangeInfo()
    return self.springSportShopInfos
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.SpringSportMain)
    UIHelper.HideView(UIViewDef.SpringSportRuleRule)
end


function M:CheckSelfActivityEnd()
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData = activityModel:GetActivityData(EnumDefine.ActivityType.SpringSport)
    if activityData == nil then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
        self:CloseAllPanel()
        CommonHelper.ShowTips(i18NStr.error_code_702)
        return true
    end
    local serverTime = CommonHelper.GetCurrSrvTime()
    local endTime = activityData.endTime
    if serverTime >= endTime then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
        self:CloseAllPanel()
        CommonHelper.ShowTips(i18NStr.error_code_702)
        return true
    end
    return false
end

function M:PlayActMusic()
    local bg_name = "bgm_event_sport"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

---@class springSportActivityInfo
---@field activityId number 活动id
---@field startTime number 开始时间
---@field endTime number 结束时间
---@field receiveEndTime number 活动结束时间
---@field redPointTask boolean 任务页红点
---@field redPointExchange boolean 兑换页红点
---@field isFirstView boolean 是否首次查看
---@field store activityStoreExchangeInfo[] 商店信息
---@field tasks TaskProgress[] 任务信息

---@class activityStoreExchangeInfo
---@field product Award 商品
---@field payment Award 支付方式
---@field limit number 购买限制
---@field times number 购买次数
---@field id number 商品id

--region-----------------------------------------REQ----------------------------
--获取活动信息
function M:springSportActivityInfo()
    local data = {activityId = activityId}
    local rspData = {activityId = activityId}
    HttpUtil.MjGamePost("activity/springSportActivityInfo", data, RSP.springSportActivityInfo, rspData)
end

--任务信息
function M:springSportTaskInfo()
    local data = {activityId = activityId}
    local rspData = {activityId = activityId}
    HttpUtil.MjGamePost("activity/springSportTaskInfo", data, RSP.springSportTaskInfo, rspData)
end

--商店信息
function M:springSportStoreInfo()
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/springSportStoreInfo", data, RSP.springSportStoreInfo, data)
end

--商品交换
function M:springSportExchange(id,count,product)
    local data = {activityId = activityId,id = id,count = count}
    local req_data = {activityId = activityId,id = id,count = count,product = product}
    HttpUtil.MjGamePost("activity/springSportExchange", data, RSP.springSportExchange, req_data)
end

--领取任务奖励
function M:springSportReceiveTask()
    local data = {activityId = activityId}
    local rspData = {activityId = activityId}
    HttpUtil.MjGamePost("activity/springSportReceiveTask", data, RSP.springSportReceiveTask, rspData)
end

function RSP.springSportActivityInfo(data,req_data)
    ---@type SpringSportModel
    local self = _instance
    ---@type springSportActivityInfo
    local info = data.data
    ---@type springSportActivityInfo
    self.springSportActivityData = info
    Event.Brocast(NetEvt.springSportActivityInfo, data.data, req_data)
end

function RSP.springSportTaskInfo(data,req_data)
    ---@type SpringSportModel
    local self = _instance
    ---@type TaskProgress[]
    local infos = data.data
    ---@type TaskProgress[]
    self.springSportTaskInfos = infos
    Event.Brocast(NetEvt.springSportTaskInfo, data.data, req_data)
end

function RSP.springSportStoreInfo(data,req_data)
    ---@type SpringSportModel
    local self = _instance
    ---@type activityStoreExchangeInfo[]
    local infos = data.data
    ---@type activityStoreExchangeInfo[]
    self.springSportShopInfos = infos
    Event.Brocast(NetEvt.springSportStoreInfo, data.data, req_data)
end

function RSP.springSportExchange(data,req_data)
    ---@type SpringSportModel
    local self = _instance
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
    Event.Brocast(NetEvt.springSportExchange, data.data, req_data)
end

function RSP.springSportReceiveTask(data,req_data)
    ---@type SpringSportModel
    local self = _instance
    ---@type Award[]
    local rewards = data.data
    CommonHelper.ShowReward(rewards)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    Event.Brocast(NetEvt.springSportReceiveTask, data.data, req_data)
end

--endregion--------------------------------------REQ----------------------------

return M