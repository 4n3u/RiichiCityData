--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/08
    Comment     : 16张周报详情：胡牌/放枪分布和其他数据。
]]
local ReportMatchPageBase = require "UIView/ReportWeekly/ReportMatchPageBase"
local Config = require "UIView/ReportWeekly/ReportTaiDetailConfig"
local M = class(ReportMatchPageBase)

function M:Init()
    self.distribution_eles = self:InitItems(self.elemsBinder.dataItems)
    self.other_eles = self:InitItems(self.elemsBinder.dataItems2)
end

function M:RefreshData()
    local data = self:GetData()

    log("the back data is %s",TableUtil.ToString(data))
    local sixteen = data and data.sixteen
    self.elemsBinder.infoTitle1.text = i18NStr[Config.DistributionTitleKey]
    self.elemsBinder.infoTitle2.text = i18NStr[Config.OtherTitleKey]
    self:RefreshItems(self.distribution_eles,Config.Distribution,sixteen)
    self:RefreshItems(self.other_eles,Config.Other,sixteen)
end

function M:GetTipContent(tip_key)
    return i18NStr[Config.Tips.More[tip_key]]
end

return M
