--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/3/7 18:07:38
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self:RefershView()
end

function M:OnShow(select_index)
    self.select_idx = select_index or 1

end

function M:RefershView()

end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    log("OnTabChange %s",idx)
    self.select_idx = idx

    for i = 1,#self.uiElemsBinder.panels do
        if idx ~= i then
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    self.uiElemsBinder.panels[idx]:SetActive(true)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
