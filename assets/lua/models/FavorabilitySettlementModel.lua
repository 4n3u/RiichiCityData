---@class FavorabilitySettlementModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.mahjongTimeActivityInfox = "mahjongTimeActivityInfo"
NetEvt.mahjongTimeTaskInfox = "mahjongTimeTaskInfo"

InternalEvt.hide_taskRedxxs = "hide_taskRedxx"
InternalEvt.Force_Update_FeelValue = "Force_Update_FeelValue"
local _instance
--初始化
function M:Init()
    _instance = self
    --self.last_live_id = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:SetIsNeedPop(value)
    self.isNeedPop = value
end

function M:GetIsNeedPop()
    return self.isNeedPop
end

---@param data FavorabilityData
function M:SetFeelValueData(data)
    self.favorabilitySettlementData = data
end

---@return FavorabilityData
function M:GetFeelValueData()
    return self.favorabilitySettlementData
end

function M:CheckPopFavorability(handler,againHandler,isAgain,againPrice)
    if self:GetIsNeedPop() then
        self:SetIsNeedPop(false)
        local param = self:GetFeelValueData()
        param.oneMoreHandler = againHandler
        param.isShowOneMore = isAgain
        param.againPrice = againPrice
        UIHelper.ShowView(UIViewDef.FavorabilitySettlement,param,handler)
        return true
    else
       return false
    end
end

function M:PopFavorabilityPanel(again_handler,back_handler)
    self:SetIsNeedPop(false)
    local param = self:GetFeelValueData()
    param.oneMoreHandler = again_handler
    param.isShowOneMore = true
    UIHelper.ShowView(UIViewDef.FavorabilitySettlement,param,back_handler)
end

function M:GMSetParam(param)
    self:SetIsNeedPop(true)
    local param = {}
    param.roleId = self:GetKey("roleId")
    param.skinId = self:GetKey("skinId")
    param.model =  self:GetKey("model")
    param.preValue = self:GetKey("preValue")
    param.nowValue = self:GetKey("nowValue")
    param.changeValue = self:GetKey("changeValue")
    param.preOathValue = self:GetKey("preOathValue")
    param.nowOathValue = self:GetKey("nowOathValue")
    param.changeOathValue = self:GetKey("changeOathValue")
    param.preExpValue = self:GetKey("preExpValue")
    param.nowExpValue =  self:GetKey("nowExpValue")
    param.maxExpValue = self:GetKey("maxExpValue")
    param.changeExpValue = self:GetKey("changeExpValue")
    param.preCultivateStatus = self:GetKey("preCultivateStatus")
    param.nowCultivateStatus = self:GetKey("nowCultivateStatus")
    param.nowGiftScore = self:GetKey("nowGiftScore")
    param.preGiftScore = self:GetKey("preGiftScore")
    param.changeGiftScore = self:GetKey("changeGiftScore")
    param.curGiftScoreMax = self:GetKey("curGiftScoreMax")
    param.giftNum = self:GetKey("giftNum")
    self:SetFeelValueData(param)
end

function M:GetKey(key)
    return csharp.CryptoPrefs.GetInt("gmTest"..key, 0)
end


--[[

---@return MahjongTimeActivityInfo
function M:GetMahjongTimeActivityInfoData()
    return self.mahjongTimeActivityInfoData
end

---@return MahjongTimeTaskInfo
function M:GetMahjongTimeTaskInfoData()
    return self.mahjongTimeTaskInfoDatas
end

---@return MahjongStoreItemInfo
function M:GetMahjongStoreItemInfoDatas()
    return self.mahjongStoreItemInfoDatas
end

--检测活动红点信息
function M:GetAfterSchoolRed()
    local data = self:GetMahjongTimeActivityInfoData()
    local isHaveRed = false
    if data and (data.redPointTask or data.redPointExchange) then
        isHaveRed = true
    end
    return isHaveRed
end

function M:PlayClickAudio()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
end

function M:PlayEffAudio()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_hammer", SoundType.UIBg)
end

function M:Update()
    --GM 自测
    ]]
--[[if csharp.Input.GetKey(csharp.KeyCode.Y) then
        UIHelper.ShowView(UIViewDef.GMTest)
    end]]--[[

end

---@class FavorabilitySettlementInfoss
---@field redPointTask boolean 任务页红点
---@field redPointExchange boolean 兑换页红点
---@field receiveEndTime number 结束领取时间
---@field endTime number 结束时间 (战斗分数统计结束时间)
---@field startTime number 活动开始时间
---@field activityId number 活动ID

---@class FavorabilitySettlementInfoss
---@field action ActivityAction 任务
---@field times number 当前完成次数
---@field awardTimes number 领取奖励所需次数
---@field status TaskStatus 任务状态
---@field award Award 奖励
---@field id number 任务id

---@class FavorabilitySettlementInfoss
---@field product Award 商品
---@field payment Award 支付物品
---@field exchangeMaxTime number 个人兑换最大数量
---@field exchangeTime number 个人已兑换数量
---@field id number id

--region-----------------------------------------REQ----------------------------

--主页信息
function M:mahjongTimeActivityInfo(activityId)
    activityId = activityId or 221001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/mahjongTimeActivityInfo", data, RSP.mahjongTimeActivityInfo, data)
end

--每日任务进度
function M:mahjongTimeTaskInfo(activityId)
    activityId = activityId or 221001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/mahjongTimeTaskInfo", data, RSP.mahjongTimeTaskInfo, data)
end

--兑换页信息
function M:mahjongTimeExchangeInfo(activityId)
    activityId = activityId or 221001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/mahjongTimeExchangeInfo", data, RSP.mahjongTimeExchangeInfo, data)
end

--兑换物品
function M:mahjongTimeExchange(id,count,product,activityId)
    activityId = activityId or 221001
    local data = {activityId = activityId,id = id,count = count}
    product.count = product.count * count
    HttpUtil.MjGamePost("activity/mahjongTimeExchange", data, RSP.mahjongTimeExchange, product)
end

--领取任务奖励
function M:mahjongTimeReceiveTask(id,award,activityId)
    activityId = activityId or 221001
    local data = {activityId = activityId,id = id}
    local reqData = {award = award}
    HttpUtil.MjGamePost("activity/mahjongTimeReceiveTask", data, RSP.mahjongTimeReceiveTask, reqData)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.mahjongTimeActivityInfo(data,req_data)
    ---@type AfterSchoolModel
    local self = _instance
    ---@type MahjongTimeActivityInfo
    self.mahjongTimeActivityInfoData = data.data
    Event.Brocast(NetEvt.mahjongTimeActivityInfo, data.data, req_data)
end

function RSP.mahjongTimeTaskInfo(data,req_data)
    ---@type AfterSchoolModel
    local self = _instance
    ---@type MahjongTimeTaskInfo[]
    self.mahjongTimeTaskInfoDatas = data.data
    Event.Brocast(NetEvt.mahjongTimeTaskInfo, data.data, req_data)
end

function RSP.mahjongTimeExchangeInfo(data,req_data)
    ---@type AfterSchoolModel
    local self = _instance
    ---@type MahjongStoreItemInfo[]
    self.mahjongStoreItemInfoDatas = data.data
    Event.Brocast(NetEvt.mahjongTimeExchangeInfo, data.data, req_data)
end

function RSP.mahjongTimeExchange(data,req_data)
    ---@type AfterSchoolModel
    local self = _instance
    CommonHelper.ShowReward({[1] = {itemID = req_data.itemId, num = req_data.count}},function()

    end)
    Event.Brocast(NetEvt.mahjongTimeExchange, data.data, req_data)
end

function RSP.mahjongTimeReceiveTask(data,req_data)
    ---@type AfterSchoolModel
    local self = _instance
    --领取任务奖励成功  显示奖励
    CommonHelper.ShowReward({[1] = {itemID = req_data.award.itemId, num = req_data.award.count}})
    Event.Brocast(NetEvt.mahjongTimeReceiveTask, data.data, req_data)
end
]]

--endregion--------------------------------------RSP----------------------------
return M