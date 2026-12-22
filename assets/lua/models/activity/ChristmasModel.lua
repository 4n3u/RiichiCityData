--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/1 14:52:08
    Comment: 圣诞活动
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
--圣夜活动
NetEvt.xmasMainPageInfo = "xmasMainPageInfo"
NetEvt.xmasFukaseCoinGainConfig = "xmasFukaseCoinGainConfig"
NetEvt.xmasTriggerStory = "xmasTriggerStory"
NetEvt.xmasTaskProgress = "xmasTaskProgress"
NetEvt.xmasReceiveTaskAward = "xmasReceiveTaskAward"
NetEvt.xmasFloorInfo = "xmasFloorInfo"
NetEvt.xmasFloorAwardInfo = "xmasFloorAwardInfo"
NetEvt.xmasReceiveFloorAward = "xmasReceiveFloorAward"
NetEvt.xmasRollDice = "xmasRollDice"
NetEvt.xmasRandomSpinDetail = "xmasRandomSpinDetail"
NetEvt.xmasRandomQADetail = "xmasRandomQADetail"
NetEvt.xmasSpin = "xmasSpin"
NetEvt.xmasAnswer = "xmasAnswer"
NetEvt.xmasAlertSubmit = "xmasAlertSubmit"
NetEvt.xmasSpecialShopInfo = "xmasSpecialShopInfo"
NetEvt.xmasSpecialShopBuy = "xmasSpecialShopBuy"
NetEvt.xmasShopInfo = "xmasShopInfo"
NetEvt.xmasShopBuy = "xmasShopBuy"
NetEvt.xmasUnfinishedInfo = "xmasUnfinishedInfo"
NetEvt.xmasQuit = "xmasQuit"

--刷新主界面 贩卖机红点
InternalEvt.update_shop_reddot = "update_shop_reddot"

--枚举定义
EnumDefine.xmasFloorEvent =
{
    start      = 0, --起始
    award      = 1, --道具获得
    life       = 2, --体力补充
    move       = 3, --再次前进
    alert      = 4, --巡逻警备
    shop       = 5, --特别贩卖机
    randomSpin = 6, --随机事件 - 轮盘
    randomQA   = 7, --随机事件 - 问答
    finish     = 8, --结算
}

--[[
    规则弹框的定义
]]
EnumDefine.xmasRuleType = {
    Main = 0, --全部（主界面）
    Task = 1,-- 任务界面
    Shop = 2, --贩卖机
    Action = 3, --行动界面
}

local _instance
--初始化
function M:Init()
    _instance = self
    self.shop_reddot_info = {}
    self.shop_unlock_reddot = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetMainPageInfo()
    return self.mainpage_info
end

function M:GetFukaseCoinGainConfig()
    return self.fukase_coin_gain_config
end

function M:GetTaskProgress()
    return self.task_progress
end

function M:GetUnFinishInfo()
    return self.unfinished_info
end

function M:GetFloorInfo()
    return self.floor_info
end

function M:GetFloorAwardInfo()
    return self.floor_award
end

--[[
    楼层页签红点， 查看后消失
]]
function M:GetShopReddot()
    return self.shop_reddot_info
end

--[[
    楼层解锁后红点,查看后消失
]]
function M:SetShopUnlockReddot(floor, b)
    self.shop_unlock_reddot[floor] = b
end

function M:GetShopUnlockReddot()
    return self.shop_unlock_reddot
end

--[[
    商店入口是否需要红点
]]
function M:GetShopEntryReddot()
    --优先判断是否有解锁红点
    for _, is_reddot in pairs(self.shop_unlock_reddot) do
        if is_reddot then
            return true
        end
    end
    --还没有进入过
    if self.mainpage_info == nil then
        return
    end
    --服务器只根据条件满足兑换来判断显示红点
    if self.mainpage_info.shopRedPoint then
        --在判断每个页签是否查看过,查看过就不需要显示红点了
        if self.shop_info ~= nil then
            local shop_reddot_info = self.shop_reddot_info
            local is_all_check = true
            local fukaseCoins = self.mainpage_info.fukaseCoins
            for _, info in ipairs(self.shop_info) do
                if info.isOpen then
                    --是否存在能购买的是商品
                    local can_buy =  false
                    --次商店只能深渊币购买
                    for _, shop_data in ipairs(info.products) do
                        if shop_data.leftNum > 0 and fukaseCoins >= shop_data.payment.count then
                            can_buy = true
                            break
                        end
                    end
                    if can_buy and not shop_reddot_info[info.floor] then
                        is_all_check = false
                        break
                    end
                end
            end
            if is_all_check then
                return false
            end
        end
    end
    return self.mainpage_info.shopRedPoint
end

--[[
    主界面的红点
]]
function M:GetHallEntryReddot()
    local mainpage_info = self.mainpage_info
    if mainpage_info == nil then
        return
    end
    --任意一个有红点就显示红点
    if mainpage_info.taskRedPoint or mainpage_info.oprRedPoint then
        return true
    end
    --商店部分红点逻辑记录在客户端
    return self:GetShopEntryReddot()
end

function M:GetShopInfo()
    return self.shop_info
end

--region-----------------------------------------REQ----------------------------
--圣夜活动
function M:xmasMainPageInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasMainPageInfo", data, RSP.xmasMainPageInfo, data)
end

function M:xmasFukaseCoinGainConfig(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasFukaseCoinGainConfig", data, RSP.xmasFukaseCoinGainConfig, data)
end

--[[
    story:剧情编号
]]
function M:xmasTriggerStory(activityId, story)
    local data = {activityId = activityId, story = story}
    HttpUtil.MjGamePost("activity/xmasTriggerStory", data, RSP.xmasTriggerStory, data)
end

function M:xmasTaskProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasTaskProgress", data, RSP.xmasTaskProgress, data)
end

function M:xmasReceiveTaskAward(activityId, id)
    local data = {activityId = activityId, id = id}
    HttpUtil.MjGamePost("activity/xmasReceiveTaskAward", data, RSP.xmasReceiveTaskAward, data)
end

function M:xmasFloorInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasFloorInfo", data, RSP.xmasFloorInfo, data)
end

function M:xmasFloorAwardInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasFloorAwardInfo", data, RSP.xmasFloorAwardInfo, data)
end

function M:xmasReceiveFloorAward(activityId, floor)
    local data = {activityId = activityId, floor = floor}
    HttpUtil.MjGamePost("activity/xmasReceiveFloorAward", data, RSP.xmasReceiveFloorAward, data)
end

function M:xmasRollDice(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasRollDice", data, RSP.xmasRollDice, data)
end

--[[
    step:格子
]]
function M:xmasRandomSpinDetail(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasRandomSpinDetail", data, RSP.xmasRandomSpinDetail, data)
end

function M:xmasRandomQADetail(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasRandomQADetail", data, RSP.xmasRandomQADetail, data)
end

function M:xmasSpin(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasSpin", data, RSP.xmasSpin, data)
end

--[[
    answer:从1开始
]]
function M:xmasAnswer(activityId, answer)
    local data = {activityId = activityId, answer = answer}
    HttpUtil.MjGamePost("activity/xmasAnswer", data, RSP.xmasAnswer, data)
end

--[[
    challenge:是否挑战
]]
function M:xmasAlertSubmit(activityId, step, challenge)
    local data = {activityId = activityId, step = step, challenge = challenge}
    HttpUtil.MjGamePost("activity/xmasAlertSubmit", data, RSP.xmasAlertSubmit, data)
end

function M:xmasSpecialShopInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasSpecialShopInfo", data, RSP.xmasSpecialShopInfo, data)
end

function M:xmasSpecialShopBuy(activityId, id, num)
    local data = {activityId = activityId, id = id, num = num}
    HttpUtil.MjGamePost("activity/xmasSpecialShopBuy", data, RSP.xmasSpecialShopBuy, data)
end

function M:xmasShopInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasShopInfo", data, RSP.xmasShopInfo, data)
end

function M:xmasShopBuy(activityId, floor, id, num)
    local data = {activityId = activityId, floor = floor, id = id, num = num}
    HttpUtil.MjGamePost("activity/xmasShopBuy", data, RSP.xmasShopBuy, data)
end

function M:xmasUnfinishedInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasUnfinishedInfo", data, RSP.xmasUnfinishedInfo, data)
end

function M:xmasQuit(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasQuit", data, RSP.xmasQuit, data)
end
--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.xmasMainPageInfo(ret_data, req_data)
    if _instance ~= nil then
        _instance.mainpage_info = ret_data.data
    end
    Event.Brocast(NetEvt.xmasMainPageInfo, ret_data.data, req_data)
end

function RSP.xmasFukaseCoinGainConfig(ret_data, req_data)
    if _instance ~= nil then
        _instance.fukase_coin_gain_config = ret_data.data
    end
    Event.Brocast(NetEvt.xmasFukaseCoinGainConfig, ret_data.data, req_data)
end

function RSP.xmasTriggerStory(ret_data, req_data)
    Event.Brocast(NetEvt.xmasTriggerStory, ret_data.data, req_data)
end

function RSP.xmasTaskProgress(ret_data, req_data)
    if _instance ~= nil then
        _instance.task_progress = ret_data.data
    end
    Event.Brocast(NetEvt.xmasTaskProgress, ret_data.data, req_data)
end

function RSP.xmasReceiveTaskAward(ret_data, req_data)
    Event.Brocast(NetEvt.xmasReceiveTaskAward, ret_data.data, req_data)
end

function RSP.xmasFloorInfo(ret_data, req_data)
    if _instance ~= nil then
        _instance.floor_info = ret_data.data
    end
    Event.Brocast(NetEvt.xmasFloorInfo, ret_data.data, req_data)
end

function RSP.xmasFloorAwardInfo(ret_data, req_data)
    if _instance ~= nil then
        _instance.floor_award = ret_data.data
    end
    Event.Brocast(NetEvt.xmasFloorAwardInfo, ret_data.data, req_data)
end

function RSP.xmasReceiveFloorAward(ret_data, req_data)
    Event.Brocast(NetEvt.xmasReceiveFloorAward, ret_data.data, req_data)
end

function RSP.xmasRollDice(ret_data, req_data)
    Event.Brocast(NetEvt.xmasRollDice, ret_data.data, req_data)
end

function RSP.xmasRandomSpinDetail(ret_data, req_data)
    Event.Brocast(NetEvt.xmasRandomSpinDetail, ret_data.data, req_data)
end

function RSP.xmasRandomQADetail(ret_data, req_data)
    Event.Brocast(NetEvt.xmasRandomQADetail, ret_data.data, req_data)
end

function RSP.xmasSpin(ret_data, req_data)
    Event.Brocast(NetEvt.xmasSpin, ret_data.data, req_data)
end

function RSP.xmasAnswer(ret_data, req_data)
    Event.Brocast(NetEvt.xmasAnswer, ret_data.data, req_data)
end

function RSP.xmasAlertSubmit(ret_data, req_data)
    Event.Brocast(NetEvt.xmasAlertSubmit, ret_data.data, req_data)
end

function RSP.xmasSpecialShopInfo(ret_data, req_data)
    Event.Brocast(NetEvt.xmasSpecialShopInfo, ret_data.data, req_data)
end

function RSP.xmasSpecialShopBuy(ret_data, req_data)
    Event.Brocast(NetEvt.xmasSpecialShopBuy, ret_data.data, req_data)
end

function RSP.xmasShopInfo(ret_data, req_data)
    if _instance ~= nil then
        _instance.shop_info = ret_data.data
    end
    Event.Brocast(NetEvt.xmasShopInfo, ret_data.data, req_data)
end

function RSP.xmasShopBuy(ret_data, req_data)
    Event.Brocast(NetEvt.xmasShopBuy, ret_data.data, req_data)
end

function RSP.xmasUnfinishedInfo(ret_data, req_data)
    if _instance ~= nil then
        _instance.unfinished_info = ret_data.data
    end
    Event.Brocast(NetEvt.xmasUnfinishedInfo, ret_data.data, req_data)
end

function RSP.xmasQuit(ret_data, req_data)
    Event.Brocast(NetEvt.xmasQuit, ret_data.data, req_data)
end
--endregion--------------------------------------RSP----------------------------
return M
