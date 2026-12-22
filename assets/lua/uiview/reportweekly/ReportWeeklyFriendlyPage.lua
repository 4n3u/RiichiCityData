--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 好友高光
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local FriendlyConfig       = require "UIView/ReportWeekly/ReportWeeklyFriendlyConfig"
local M                    = class(ReportWeeklyPageBase)

function M:Init()
    self.item_eles = {}
    for idx,go in ipairs(self.elemsBinder.items) do
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self:RefreshData()
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetFriendReportData()
    self.has_data = data ~= nil and #data.items > 0
    --服务端已完成好友、条目和顺序的选取，不从当前好友列表重算或替换昵称。
    for idx,ele in ipairs(self.item_eles) do
        local item = data and data.items[idx]
        ele.go:SetActive(self.has_data)
        ele.titleBg:SetActive(item ~= nil)
        ele.content.gameObject:SetActive(item ~= nil)
        ele.dora.gameObject:SetActive(item ~= nil)
        ele.empty:SetActive(item == nil)
        ele.emptyTxt.text = i18NStr.weekly_report_friend_highlight_des_1
        if item then
            local config = FriendlyConfig[item.ruleId]
            local count = config.countField and item[config.countField]
            local content_key = config.contentKey
            if config.multiContentKey and count > 1 then
                content_key = config.multiContentKey
            end
            ele.title.text = i18NStr[config.titleKey]
            ele.content.text = string.format(i18NStr[content_key],item.nickname,count and string.format("%.0f",count))
        else
            ele.title.text,ele.content.text = "",""
        end
    end
end

function M:OnShow()
    self:RefreshData()
end

function M:OnDestroy()
    self.item_eles = nil
end

function M:UpdateLanguage()
    self:RefreshData()
end

return M
