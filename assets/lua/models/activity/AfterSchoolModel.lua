---@class AfterSchoolModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.mahjongTimeActivityInfo = "mahjongTimeActivityInfo"
NetEvt.mahjongTimeTaskInfo = "mahjongTimeTaskInfo"
NetEvt.mahjongTimeExchangeInfo = "mahjongTimeExchangeInfo"
NetEvt.mahjongTimeExchange = "mahjongTimeExchange"
NetEvt.mahjongTimeReceiveTask = "mahjongTimeReceiveTask"

InternalEvt.hide_taskRedxx = "hide_taskRedxx"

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

function M:CheckAfterSchoolIsActivityEnd(type,isShowTips,isRefesh)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData =  activityModel:GetActivityData(EnumDefine.ActivityType.AfterSchool)
    local endTime
    local serverTime = CommonHelper.GetCurrSrvTime()
    if activityData then
        if type == 1 then
            endTime = activityData.endTime
        elseif type == 2 then
            endTime = activityData.receiveEndTime
        end
        if serverTime > endTime then
            if isShowTips then
                CommonHelper.ShowTips(i18NStr.error_code_702)
            end
            if isRefesh then
                --self:CloseAllFLHSPanel()
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                activityModel:activityList()
            end
            return true
        else
            return false
        end
    else
        if isShowTips then
            CommonHelper.ShowTips(i18NStr.error_code_702)
        end
        if isRefesh then
            --self:CloseAllFLHSPanel()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            activityModel:activityList()
        end
        return true
    end
end

function M:PlayActMusic()
    local bg_name = "bgm_event_afterSchool"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_halloween, bg_name, SoundType.back, true)
    end
end

--[[function M:Update()
    --GM 自测
    if csharp.Input.GetKey(csharp.KeyCode.Y) then
        csharp.PlayerPrefs.SetInt("newxxxx",0)
    end
end]]

---@class MahjongTimeActivityInfo
---@field redPointTask boolean 任务页红点
---@field redPointExchange boolean 兑换页红点
---@field receiveEndTime number 结束领取时间
---@field endTime number 结束时间 (战斗分数统计结束时间)
---@field startTime number 活动开始时间
---@field activityId number 活动ID

---@class MahjongTimeTaskInfo
---@field action ActivityAction 任务
---@field times number 当前完成次数
---@field awardTimes number 领取奖励所需次数
---@field status TaskStatus 任务状态
---@field award Award 奖励
---@field id number 任务id

---@class MahjongStoreItemInfo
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
    local title_cfg = Configuration.title_config[req_data.itemId]
    if title_cfg == nil then
        CommonHelper.ShowReward({[1] = {itemID = req_data.itemId, num = req_data.count}},function()

        end)
    end
    Event.Brocast(NetEvt.mahjongTimeExchange, data.data, req_data)
end

function RSP.mahjongTimeReceiveTask(data,req_data)
    ---@type AfterSchoolModel
    local self = _instance
    --领取任务奖励成功  显示奖励
    CommonHelper.ShowReward({[1] = {itemID = req_data.award.itemId, num = req_data.award.count}})
    Event.Brocast(NetEvt.mahjongTimeReceiveTask, data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M