--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 雀士成长，出场排行与新增雀士
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local M                    = class(ReportWeeklyPageBase)

function M:Init()
    self.item_eles,self.head_eles = {},{}
    for idx,go in ipairs(self.elemsBinder.items1) do
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.elemsBinder.headItem:SetActive(false)
    self:UpdateLanguage()
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetGrowthReportData()
    local ele = self.elemsBinder
    ele.content1.text = data and string.format(i18NStr.weekly_report_role_5,#data.newRoles) or ""
    ele.content2.text = data and string.format(i18NStr.weekly_report_role_6,string.format("%d",data.newDecorationCnt)) or ""
    self:RefreshUsageData(data and data.usageTop or {})
    self:RefreshNewRoleData(data and data.newRoles or {})
end

function M:RefreshUsageData(datas)
    --协议已按出场率排好名次，百分比66.67直接显示66.67%，不再乘100或重新排序。
    for idx,ele in ipairs(self.item_eles) do
        local data = datas[idx]
        ele.contentRoot:SetActive(data ~= nil)
        ele.emptyTxt.gameObject:SetActive(data == nil)
        ele.emptyTxt.text = i18NStr.RANK_EMPTY
        if data then
            ele.head.sprite = UIHelper.LoadBigHead(data.roleId,0,0,self.uiResLoaderCmptCache)
            ele.name.text = CommonHelper.GetRoleDefaultNickName(data.roleId,0,0)
            ele.rateVal1.text = string.format("%s%.2f%%",i18NStr.weekly_report_role_2,data.appearancePct)
            ele.rateVal2.text = string.format("%s%.2f%%",i18NStr.weekly_report_role_3,data.winPct)
        end
    end
end

function M:RefreshNewRoleData(datas)
    local ele = self.elemsBinder
    for idx,data in ipairs(datas) do
        local item = self.head_eles[idx]
        if not item then
            local go = FunctionUtil.newObject(ele.headItem,ele.content)
            item = CommonHelper.GetUIElemBinder(go)
            self.head_eles[idx] = item
        end
        item.go:SetActive(true)
        item.head.sprite = UIHelper.LoadHeadSimple(data.roleId,0,0,self.uiResLoaderCmptCache)
    end
    for idx = #datas + 1,#self.head_eles do
        self.head_eles[idx].go:SetActive(false)
    end
    ele.rolesEmptyTxt.text = i18NStr.weekly_report_role_21
    ele.rolesEmptyTxt.gameObject:SetActive(#datas == 0)
    ele.roleScroll.gameObject:SetActive(#datas > 0)
    ele.roleScroll:StopMovement()
    --固定三列；一行时使用视口高度居中，多行按实际行高扩展滚动区域。
    local rows = math.ceil(#datas / 3)
    local height = rows * ele.headGrid.cellSize.y + math.max(0,rows - 1) * ele.headGrid.spacing.y
    ele.content.sizeDelta = Vector2.New(ele.content.sizeDelta.x,math.max(ele.roleScroll.viewport.rect.height,height))
    csharp.Util.ForceRebuildLayoutImmediate(ele.content)
    ele.roleScroll.verticalNormalizedPosition = 1
end

function M:OnShow()
    self:RefreshData()
end

function M:OnDestroy()
    for _,ele in ipairs(self.head_eles) do
        FunctionUtil.destroy(ele.go)
    end
    self.item_eles,self.head_eles = nil,nil
end

function M:UpdateLanguage()
    local ele = self.elemsBinder
    ele.title1.text = i18NStr.weekly_report_role_1
    ele.title2.text = i18NStr.weekly_report_role_4
    ele.getTitle.text = i18NStr.weekly_report_role_19
    self:RefreshData()
end

return M
