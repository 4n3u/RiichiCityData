--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local TimerTable      = require "Common.TimerTable"
local M               = class(UIViewBase)
local ShowTime        = 1

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder    = self.uiElemsBinder
    self.skillMahjongModel = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.timerTable        = nil 
end

function M:OnShow(call_back)
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        Event.Brocast(InternalEvt.skill_mahjong_attack_show_end)
        if call_back then
            call_back()
        end
        self:Close()
    end,ShowTime,1)
    self.skillMahjongModel:PlayAudioEffect("sound_danger")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M