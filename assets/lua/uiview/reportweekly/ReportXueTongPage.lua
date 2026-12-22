local ReportMatchPageBase = require "UIView/ReportWeekly/ReportMatchPageBase"
local CompareBarChartCmp  = require "UIView/ReportWeekly/CompareBarChartCmp"
local Config = require "UIView/ReportWeekly/ReportMatchDetailConfig"
local M                   = class(ReportMatchPageBase)

function M:Init()
    self.barChartCmp = CompareBarChartCmp.new(self.elemsBinder.barChartGo,self)
    self.barChartCmp:SetAnimationActive(false)
    self.item_eles = self:InitItems(self.elemsBinder.items)
    self.axis_y = self.elemsBinder.axisLabels[1].rectTransform.anchoredPosition.y
end

function M:OnShow()
    self.barChartCmp:SetActive(true)
    self:RefreshData()
    self.barChartCmp:SetAnimationActive(true)
end

function M:OnHide()
    self.barChartCmp:SetAnimationActive(false)
end

function M:SetBarChartData(datas)
    if self.is_destroyed then
        return false
    end
    return self.barChartCmp:SetData(datas)
end

function M:RefreshData()
    local ele,data = self.elemsBinder,self:GetData()
    ele.infoTitle1.text = i18NStr.weekly_report_rank_data_17
    ele.infoTitle2.text = i18NStr.weekly_report_rank_data_25
    ele.handQingTxt.text = i18NStr.weekly_report_rank_data_18
    ele.handZiTxt.text = i18NStr.weekly_report_rank_data_19
    local average = data and data.bloodline.avgStartShanten
    ele.sgTagName.text = average and (i18NStr.weekly_report_rank_data_75 .. string.format("%.2f",average)) or ""
    local fields,values = {},{}
    if data then
        for idx,id in ipairs(data.bloodlineItems) do
            fields[idx] = Config.Bloodline[id]
        end
        for idx,name in ipairs({"0","1","2","3","4Plus"}) do
            values[idx] = {id = idx,name = i18NStr["weekly_report_rank_data_" .. (19 + idx)],
                myValue = data.bloodline["dealerShanten" .. name .. "Pct"],
                averageValue = data.bloodline["childShanten" .. name .. "Pct"]}
        end
        self.barChartCmp:SetAxis(data.shantenAxisMax,1)
        local count = data.shantenAxisSegmentCnt
        local height = self.barChartCmp.container.rect.height
        for idx,text in ipairs(ele.axisLabels) do
            local show = idx <= count + 1
            text.gameObject:SetActive(show);
            if show then
                local y = height * (idx - 1) / count
                text.text = string.format("%d%%",(idx - 1) * data.shantenAxisStep)
                text.rectTransform.anchoredPosition = Vector2.New(text.rectTransform.anchoredPosition.x,self.axis_y + y)
            end
        end
    end
    self:RefreshItems(self.item_eles,fields,data and data.bloodline)
    self.barChartCmp:SetData(values)
end

function M:OnClose()
    self.barChartCmp:ResetAnimation()
    self.barChartCmp:Clear()
end

function M:OnDestroy()
    self.barChartCmp:Destroy()
    self.barChartCmp = nil
end

return M
