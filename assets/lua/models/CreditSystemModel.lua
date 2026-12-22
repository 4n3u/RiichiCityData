--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/29 15:19:16
    Comment: 信誉系统
]]
---@class CreditSystemModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.honorPage = "honorPage" --荣誉主界面
InternalEvt.recordList = "recordList" --记录列表
InternalEvt.honorTaskAward = "honorTaskAward" --信誉奖励
InternalEvt.reportUser = "reportUser" --举报用户
InternalEvt.violationPage = "violationPage" --违规弹窗信息
InternalEvt.clearViolation = "clearViolation" --清除违规警告
InternalEvt.stopViolation = "stopViolation" --停止延时排队
InternalEvt.creditDelayQueue = "creditDelayQueue" --延长排除时间
InternalEvt.clearWarning = "clearWarning" --取消警告弹窗

local _instance
--初始化
function M:Init()
    _instance = self
    self.isViolation = false
end

--清理
function M:Release()
    _instance = nil
end

function M:SetData(isViolation, hasRedDot)
    self:SetViolation(isViolation)
    self:SetRedDot(hasRedDot)
end

function M:SetUserHonorData(data)
    self.userHonorData = data
    self.canMatch = nil
    if data then
        self.isViolation = data.level <= 3 or data.onHook
        self:SetUserHonorWarningData(EnumDefine.MatchBanType.CreditSystemWarning,data.netWarning)
    end
end

function M:SetUserHonorWarningData(type,value)
    self.warningDataMap = self.warningDataMap or {}
    if type then
        self.warningDataMap[type] = value
    end
end

function M:GetUserHonorWarningData(type)
    self.warningDataMap = self.warningDataMap or {}
    return self.warningDataMap[type]
end

function M:GetUserHonorData()
    return self.userHonorData
end

function M:SetRedDot(val)
    self.hasRedDot = val
end

function M:HasRedDot()
    return self.hasRedDot
end

--设置违规状态
function M:SetViolation(value)
    self.isViolation = value
end

--是否有违规行为
function M:IsViolation()
    return self.isViolation
end

function M:CanMatch()
    return not self.isViolation or self.canMatch
end

--根据规则行为获取对应的语言描述
function M:GetViolationActionDes(action)    
    local ViolationActionStr = {
        [EnumDefine.ViolationAction.Cheat] = 'reputation_report_reason_004',
        [EnumDefine.ViolationAction.PartnerCheat] = 'reputation_report_reason_003',
        [EnumDefine.ViolationAction.OffendName] = 'reputation_report_reason_002',
        [EnumDefine.ViolationAction.OnHookOrQuit] = 'reputation_report_reason_001',
        [EnumDefine.ViolationAction.Other] = 'reputation_report_reason_005',
        [EnumDefine.ViolationAction.TableInfo] = 'reputation_report_reason_009',
    }
    return i18NStr[ViolationActionStr[action]]
end


--公用方法
--%@modle_public_fun

--region-----------------------------------------REQ----------------------------

function M:honorPage()
    HttpUtil.MjGamePost("users/honorPage", nil, RSP.honorPage)
end

function M:honorFlow()
    HttpUtil.MjGamePost("users/honorFlow", nil, RSP.honorFlow)
end

function M:honorTaskAward(idx, taskId)
    local data = {taskId = taskId, idx = idx}
    HttpUtil.MjGamePost("users/honorTaskAward", data, RSP.honorTaskAward, data)
end

function M:checkReport(data)
    HttpUtil.MjGamePost("users/checkReport", data, RSP.checkReport, data)
end

function M:reportUser(data)
    HttpUtil.MjGamePost("users/reportUser", data, RSP.reportUser)
end

function M:reportFlow()
    HttpUtil.MjGamePost("users/reportFlow", nil, RSP.reportFlow)
end

function M:violationPage()
    HttpUtil.MjGamePost("users/violationPage", nil, RSP.violationPage)
end

function M:clearViolation()
    HttpUtil.MjGamePost("users/clearViolation", nil, RSP.clearViolation)
end

function M:stopViolation()
    HttpUtil.MjGamePost("users/stopViolation", nil, RSP.stopViolation)
end

function M:clearWarning(type)
    local data = {type = type}
    HttpUtil.MjGamePost("users/clearWarning", data, RSP.clearWarning,data)
end
--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.clearWarning(rsp_data)
    Event.Brocast(InternalEvt.clearWarning, rsp_data.data)
end

function RSP.honorPage(rsp_data)
    Event.Brocast(InternalEvt.honorPage, rsp_data.data)
end

function RSP.honorFlow(rsp_data)
    Event.Brocast(InternalEvt.recordList, rsp_data.data.list, false)
end

function RSP.honorTaskAward(rsp_data, req_data)
    Event.Brocast(InternalEvt.honorTaskAward, req_data,rsp_data)
end

function RSP.checkReport(data, req_data)
    if data and data.exist then --已举报提示
        CommonHelper.ShowTips(i18NStr.reputation_tips_report)
        return
    end
    UIHelper.ShowView(UIViewDef.CreditReportPlayer, req_data)
end

function RSP.reportUser(data)
    if not GameModules.CheckHttpCode(data, false) then
        if data.code and data.code == 160 then
            CommonHelper.ShowTips(i18NStr.reputation_tips_toplimit)
        end
        return
    end
    Event.Brocast(InternalEvt.reportUser)
end

function RSP.reportFlow(rsp_data)
    Event.Brocast(InternalEvt.recordList, rsp_data.data.list, true)
end

function RSP.violationPage(data)
    Event.Brocast(InternalEvt.violationPage, data.data)
end

function RSP.clearViolation(data)
    _instance:SetViolation(false)
end

function RSP.stopViolation(data)
    
end

--endregion--------------------------------------RSP----------------------------

return M
