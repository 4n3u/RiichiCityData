---@class NormalSignModel
local M = class()

---@class commonSignPage
---@field startTime number
---@field endTime number
---@field signCount number
---@field awardCount number
---@field awards commonSignAward[]

---@class commonSignAward
---@field itemID number
---@field itemNum number
---@field status @0:不可领取 1:可以领取 2:已经领取
---@field id number


--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.commonSignPage = "commonSignPage"
NetEvt.commonSignAward = "commonSignAward"

--InternalEvt.xx = "xx"

local _instance
--初始化
function M:Init()
    _instance = self
    self.activityId = 268003
    ---@type commonSignPage
    self.signPageData = nil

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

--清理
function M:Release()
    _instance = nil
end

--region-----------------------------------------公共方法------------------------

function M:GetSignPageData()
    return self.signPageData
end

function M:OnActivityEnd()
    self.activityModel:activityList()
    UIHelper.HideView(UIViewDef.ActivityNormalSign)
end

--endregion--------------------------------------公共方法------------------------

--region-----------------------------------------REQ----------------------------

function M:commonSignPage()
    self.activityModel:activityList()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/commonSignPage", data, RSP.commonSignPage, data)
end

function M:commonSignAward()
    local data = { activityId = self.activityId }
    local awards = {}
    local canReceive = false
    for k, v in ipairs(self.signPageData.awards) do
        if v.status == EnumDefine.AwardStatus.CanReceive then
            table.insert(awards, { itemID = v.itemID, num = v.itemNum, category = 0 })
            canReceive = true
        end
    end
    if canReceive then
        local reqData = { activityId = self.activityId, awards = awards }
        HttpUtil.MjGamePost("activity/commonSignAward", data, RSP.commonSignAward, reqData)
    end
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.commonSignPage(ret_data, req_data)
    _instance.signPageData = ret_data.data
    Event.Brocast(NetEvt.commonSignPage, ret_data.data, req_data)
end

function RSP.commonSignAward(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    if #req_data.awards > 0 then
        CommonHelper.ShowReward(req_data.awards)
    end
    Event.Brocast(NetEvt.commonSignAward, ret_data.data, req_data)
    _instance:commonSignPage()
end

--endregion--------------------------------------RSP----------------------------

return M