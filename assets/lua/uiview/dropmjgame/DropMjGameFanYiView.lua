local FanYiView = require "UIView/Set/FanYiView"
local M = class(FanYiView)

function M:OnTabChange(idx, pre_select_idx)
    self.cur_select_tab_idx = idx
    if pre_select_idx ~= nil then
        self.uiElemsBinder.panels[pre_select_idx]:SetActive(false)
    end
    self.uiElemsBinder.panels[idx]:SetActive(true)
    --self.uiElemsBinder.scrollView:SmoothScrollTo(1)
    self.uiElemsBinder.scrollView.verticalNormalizedPosition = 1
    --local log_ev = log_event[idx]
    --if log_ev then
    --    CommonHelper.GameFlowLog(log_ev)
    --end
end

return M