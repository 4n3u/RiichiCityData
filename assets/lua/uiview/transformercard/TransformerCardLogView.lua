local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    self.logListView = SimpleListView.new(self.uiElemsBinder.logListView, self.uiElemsBinder.logItem, self.OnInitLogItem, self.OnUpdateLogItem, self)
end

--function M:OnInitLogItem(itemInfo, params, index)
--end

function M:OnUpdateLogItem(itemInfo, data, index)
    itemInfo.elemsBinder.contentText.text = data
end

function M:OnShow()
    self:UpdateLog()
end

function M:OnRefresh()
    self:UpdateLog()
end

function M:UpdateLog()
    local logStr = self:GetLogText(true)
    local logStrSplit = string.split(logStr, "<b>")
    local logs = {}
    for i, v in ipairs(logStrSplit) do
        if i ~= 1 or (i == 1 and string.find(v, "</b>")) then
            v = "<b>" .. v
        end
        table.insert(logs, v)
    end
    self.logListView:UpdateListData(logs)
    self.uiElemsBinder.scrollView.verticalNormalizedPosition = 0
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.copyBtn, self.OnCopyBtnClick)
end

function M:OnCopyBtnClick()
    csharp.NativeBridge.CopyTextToClipboard(self:GetLogText())
    CommonHelper.ShowTips("已复制到剪切板")
end

function M:GetLogText(format)
    local logs = self.transformerCardModel:GetLog()

    local logStr = ""
    for i, v in ipairs(logs) do
        if v.isTitle and format then
            logStr = logStr .. "<b>"
        end

        if v.isTitle and i ~=1 and not format then
            logStr = logStr .. "\n"
        end
        logStr = logStr .. v.log

        if format and logs[i+1] and not logs[i+1].isTitle then
            logStr = logStr .. "<size=10>\n\n</size>"
        else
            logStr = logStr .. "\n"
        end

        if v.isTitle and format then
            logStr = logStr .. "</b>"
        end
    end

    return logStr
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
