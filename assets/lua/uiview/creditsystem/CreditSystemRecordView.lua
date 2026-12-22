--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/30 15:33:59
    Comment: 信誉系统记录界面
]]
local UIListView = require "UIView.Common.UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)


local HonorActionStr = {
    [0] = 'reputation_change_reason_001',
    [1] = 'reputation_change_reason_002',
    [2] = 'reputation_change_reason_002',
    [3] = 'reputation_change_reason_004',
    [4] = 'reputation_change_reason_003',
}

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type CreditSystemModel
    self.creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    self.creditListView = UIListView.new(self.uiElemsBinder.listView1, self.OnInitCreditItem, self.OnUpdateCreditItem, self)
    self.reportListView = UIListView.new(self.uiElemsBinder.listView2, self.OnInitReportItem, self.OnUpdateReportItem, self)
end

function M:OnShow(isReport, dataList)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr[isReport and "reputation_report_001" or "reputation_title_003"]
    print(self.uiElemsBinder.creditChangeView, self.uiElemsBinder.creditReportView, isReport)
    self.uiElemsBinder.creditChangeView:SetActive(not isReport)
    self.uiElemsBinder.creditReportView:SetActive(isReport)
    if isReport then
        self.reportListView:UpdateListData(dataList)
    else
        self.creditListView:UpdateListData(dataList)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitCreditItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateCreditItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.bg:SetActive(data_idx % 2 == 0)
    elemsBinder.timeText.text = DateUtil.FormatServerTime3(itemData.createAt)
    local isUp = itemData.afterLevel > itemData.beforeLevel
    local colorStr = (isUp and '<color=#4ADBFF>' or '<color=#FF0000>')..'%s</color>'
    elemsBinder.changeText.text = string.format(colorStr, isUp and i18NStr.reputation_change_up or i18NStr.reputation_change_down)
    elemsBinder.changeLevelText.text = string.format(colorStr, itemData.afterLevel)
    elemsBinder.resonText.text = string.format(colorStr, i18NStr[HonorActionStr[itemData.action]])
end

function M:OnInitReportItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateReportItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.bg:SetActive(data_idx % 2 == 0)
    elemsBinder.timeText.text = DateUtil.FormatServerTime3(itemData.createAt)
    elemsBinder.reportTypeTxt.text = self.creditSystemModel:GetViolationActionDes(itemData.action)
    elemsBinder.resultLineObj:SetActive(not itemData.handle)
    if itemData.handle then
        elemsBinder.passTxt.text = i18NStr.reputation_report_result_002
        if itemData.banDays > 0 then --封号x天
            elemsBinder.resultTxt.text = string.format(i18NStr.reputation_report_result_004, itemData.banDays)
        elseif itemData.levelDown then --信誉评价降低
            elemsBinder.resultTxt.text = i18NStr.reputation_report_result_005
        elseif itemData.rename then --强制改名
            elemsBinder.resultTxt.text = i18NStr.reputation_report_result_006
        elseif itemData.warning then --警告
            elemsBinder.resultTxt.text = i18NStr.reputation_report_result_007
        else --暂未发现违规行为
            elemsBinder.resultTxt.text = i18NStr.reputation_report_result_003
        end
    else
        elemsBinder.passTxt.text = i18NStr.reputation_report_result_001
        elemsBinder.resultTxt.text = ''
    end
end

return M
