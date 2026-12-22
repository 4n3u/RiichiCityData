--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/4/22 14:47:37
    Comment     : 不间断讨论开始
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    self.in_story = nil
end

function M:OnShow(in_story)

    self.in_story = in_story
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if not self.in_story then
        Event.Brocast(InternalEvt.discuss_game_rule_close)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title_txt.text = i18NStr.DR_ACTIVITY_GAMERULE_TITLE
    uiElemsBinder.contentTxt.text = i18NStr.DR_ACTIVITY_GAMERULE_TEXT
end

return M
