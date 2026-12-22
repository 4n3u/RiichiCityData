--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2026/02/03 12:10:08
    Comment: xiangting tip
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow(pos)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.root.position = pos
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.eventReaycastFilter.onPointEvent = function()
        self:Close()
    end
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.desc.text = i18NStr.ai_study_shanten_des_text_2
    uiElemsBinder.title.text = i18NStr.ai_study_shanten_des_text_1
end

return M
