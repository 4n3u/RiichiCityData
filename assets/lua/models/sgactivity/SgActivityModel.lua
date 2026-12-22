---@class SgActivityModel
local M = class()
---@type SgActivityModel
local _instance
local json = require "cjson"

local ActivityId = 250001
local SgSignActivityId = 249001

NetEvt.sgSignPage = "sgSignPage"
NetEvt.sgSignAward = "sgSignAward"


local verifyKey = "FHpNeDQctxG5h3tjteUZ"

local arrayKey = {
    "cardList",
    "baoPaiList",
    "liBaoPaiList",
    "fangList",
}

--网络消息
local RSP = {}

--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
end

---@return SgSignPageData
function M:GetSgSignPageData()
    return self.sgSignPageData
end

function M:TryFixReqEmptyArrayData(key, data)
    local array = data[key]
    if array and #array <= 0 then
        data[key] = json.EMPTY_ARRAY
    end
end

function M:FixArrayJsonEncode(array)
    return array == json.EMPTY_ARRAY and "[]" or json.encode(array)
end

function M:CardListToJson(melds)

end


function M:CheckSgSignIsActivityEnd(type,isShowTips,isRefesh)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData =  activityModel:GetActivityData(EnumDefine.ActivityType.SgSign)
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


--region-----------------------------------------REQ----------------------------

function M:sgSignPage()
    local data = { activityId = SgSignActivityId }
    HttpUtil.MjGamePost("activity/sgSignPage", data, RSP.sgSignPage, data)
end

function M:sgSignAward(rewards,category)
    local reqData = {}
    reqData.rewards = rewards
    local data = { activityId = SgSignActivityId ,category = category}
    HttpUtil.MjGamePost("activity/sgSignAward", data, RSP.sgSignAward, reqData)
end


--endregion--------------------------------------REQ---------------------------

--region-----------------------------------------RSP----------------------------
---@class SgSignPageData
---@field startTime string 开始时间
---@field endTime string 结束时间
---@field signCount number 登录天数
---@field awards SgSignAwardData[] 奖励
---@field shareAwards Award[] 分享奖励
---@field shareAwardsReceived boolean 分享奖励是否已领取

---@class SgSignAwardData
---@field itemID number
---@field itemNum number
---@field id number
---@field status AwardStatus 0:不可领取 1:可以领取 2:已经领取

function RSP.sgSignPage(data, req_data)
    ---@type SgActivityModel
    local self = _instance
    self.sgSignPageData = data.data


    Event.Brocast(NetEvt.sgSignPage, data.data, req_data)
end

function RSP.sgSignAward(data, req_data)
    local rewards = req_data.rewards or {}
    if #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.sgSignAward, data.data)
end


--endregion--------------------------------------RSP----------------------------

return M