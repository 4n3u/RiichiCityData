--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 一番趣事
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local FunnyStoryConfig    = require "UIView/ReportWeekly/ReportWeeklyFunnyStoryConfig"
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
    local data = self.reportWeeklyModel:GetAnecdoteReportData()
    local lan = LocalizationUtil.GetLanguage()
    --三条内容、顺序和人数均由服务端选定，本地不随机或按展示条件重新过滤。
    for idx,ele in ipairs(self.item_eles) do
        local item = data and data.items[idx]
        ele.titleBg:SetActive(item ~= nil)
        ele.content.gameObject:SetActive(item ~= nil)
        ele.dora.gameObject:SetActive(item ~= nil)
        ele.empty:SetActive(item == nil)
        ele.emptyTxt.text = i18NStr.weekly_report_active_no_data
        local font_size = lan == LanguageType.English and 38 or 44
        if item then
            local config = FunnyStoryConfig[item.ruleId]
            ele.title.text = i18NStr[config.titleKey]
            ele.title.fontSize = font_size
            ele.content.text = string.format(i18NStr[config.contentKey],item.userPct or 0)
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
