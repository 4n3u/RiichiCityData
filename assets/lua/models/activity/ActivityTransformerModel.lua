---@class ActivityTransformerModel
local M = class()


--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.transformerActivityInfo = "transformerActivityInfo"
NetEvt.transformerActivityExchangeInfo = "transformerActivityExchangeInfo"
NetEvt.transformerActivityProgressInfo = "transformerActivityProgressInfo"
NetEvt.transformerActivityReceiveProgress = "transformerActivityReceiveProgress"
NetEvt.transformerActivityExchange = "transformerActivityExchange"
NetEvt.transformerUserHandbook = "transformerUserHandbook"

InternalEvt.starActivitxx = "starActivityxx"
InternalEvt.starActivityMainPlayAnimatorxx = "starActivityMainPlayAnimatorxx"


---@type ActivityTransformerModel
local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 263001
end

--清理
function M:Release()
    _instance = nil
end

---@class TransformerActivityInfoData
---@field activityId number 活动ID
---@field startTime number 活动开始时间
---@field endTime boolean 结束时间 (战斗分数统计结束时间)
---@field receiveEndTime number 结束领取时间
---@field redPointExchange number 兑换页红点
---@field redPointProgress number 全服进度红点
---@field redPointHandbook number 图鉴红点
---@field isPop number 第一次强弹

---@class TransformerExchangeItemInfoData
---@field id number ID
---@field product Award 商品
---@field payment Award 支付物品
---@field exchangeMaxTime number 个人兑换最大数量
---@field exchangeTime number 个人已兑换数量
---@field refreshType number 刷新类型  0:不刷新  1:每日   2:每周   3:每月
---@field tag number 标签	0-常规，1-限定

---@class TransformerProgressInfoData
---@field allTimes number 当前全服进度次数
---@field progressList commonProgressInfo 进度状态


---@class TransformerHandbookInfoData
---@field id number
---@field type number
---@field unlock boolean

--取得当前活动信息.
---@return TransformerActivityInfoData
function M:GetTransformerActivityInfo()
    return self.transformerActivityInfoData
end

--取得当前活动商品信息
---@return TransformerExchangeItemInfoData
function M:GetTransformerExchangeItemInfoDatas()
    return self.transformerExchangeItemInfoDatas
end

--取得当前全服奖励信息
---@return TransformerProgressInfoData
function M:GetTransformerProgressInfoData()
    return self.transformerProgressInfoData
end

--取得芯片信息
---@return TransformerHandbookInfoData[]
function M:GetTransformerHandbookInfoData()
    return self.transformerHandbookInfoDatas
end


--活动主界面
function M:transformerActivityInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/transformerActivityInfo", data, RSP.transformerActivityInfo, data)
end

function RSP.transformerActivityInfo(data, req_data )
    ---@type ActivityTransformerModel
    local self = _instance
    ---@type TransformerActivityInfoData
    self.transformerActivityInfoData = data.data
    Event.Brocast(NetEvt.transformerActivityInfo, data.data, req_data)
end

--获取活动兑换商店信息
function M:transformerActivityExchangeInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/transformerActivityExchangeInfo", data, RSP.transformerActivityExchangeInfo, data)
end

function RSP.transformerActivityExchangeInfo(data, req_data )
    ---@type ActivityTransformerModel
    local self = _instance
    ---@type TransformerExchangeItemInfoData[]
    self.transformerExchangeItemInfoDatas = data.data
    Event.Brocast(NetEvt.transformerActivityExchangeInfo, data.data, req_data)
end


--获取活动全服奖励信息
function M:transformerActivityProgressInfo()
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/transformerActivityProgressInfo", data, RSP.transformerActivityProgressInfo, data)
end

function RSP.transformerActivityProgressInfo(data, req_data )
    ---@type ActivityTransformerModel
    local self = _instance
    ---@type TransformerProgressInfoData
    self.transformerProgressInfoData = data.data
    Event.Brocast(NetEvt.transformerActivityProgressInfo, data.data, req_data)
end

--领取全服奖励
function M:transformerActivityReceiveProgress(id,reward)
    local data = {activityId = self.activityId ,id = id}
    HttpUtil.MjGamePost("activity/transformerActivityReceiveProgress", data, RSP.transformerActivityReceiveProgress, reward)
end

function RSP.transformerActivityReceiveProgress(data, req_data)
    ---@type ActivityTransformerModel
    local self = _instance
    if req_data then
        CommonHelper.ShowReward(req_data)
    end
    self:transformerActivityInfo()
    Event.Brocast(NetEvt.transformerActivityReceiveProgress, data.data, req_data)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

--兑换物品
function M:transformerActivityExchange(id,count,rewards)
    local data = {activityId = self.activityId ,id = id,count = count}
    HttpUtil.MjGamePost("activity/transformerActivityExchange", data, RSP.transformerActivityExchange, rewards)
end

function RSP.transformerActivityExchange(data, req_data)
    ---@type ActivityTransformerModel
    local self = _instance
    if req_data then
        CommonHelper.ShowReward(req_data)
    end
    self:transformerActivityInfo()
    Event.Brocast(NetEvt.transformerActivityExchange, data.data, req_data)
end

--玩家图签信息
function M:transformerUserHandbook(TransformerHandbookType)
    local data = {type = TransformerHandbookType}
    HttpUtil.MjGamePost("lobbys/transformerUserHandbook", data, RSP.transformerUserHandbook,data)
end

function RSP.transformerUserHandbook(data, req_data)
    ---@type ActivityTransformerModel
    local self = _instance
    ---@type TransformerHandbookInfoData[]
    self.transformerHandbookInfoDatas = data.data
    Event.Brocast(NetEvt.transformerUserHandbook, data.data, req_data)
end


return M