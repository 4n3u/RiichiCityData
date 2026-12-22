--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.timerTable           = nil
    self.speed                = self.skillMahjongModel:GetCacheSpeed()
end

function M:OnShow()
    self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    Event.AddSelfListener(self, InternalEvt.on_skillmahjong_animtion, self.OnSkillMahjongAnimtion)
    Event.AddSelfListener(self, InternalEvt.skill_mahjong_set_speed,self.OnSkillMahjongSetSpeed)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    
end

function M:OnSkillMahjongAnimtion(action_type,seat_idx)
    local uiElemsBinder = self.uiElemsBinder
    local aim_go = nil
    if action_type == 5 then
        --自摸
        local go = uiElemsBinder.actionZiMoRoots[seat_idx]
        go:SetActive(false)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.animator.speed =  self.speed
        aim_go = go
    end

    if action_type == 6 then
        --吃糊
        local go = uiElemsBinder.actionHuRoots[seat_idx]
        go:SetActive(false)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.animator.speed =  self.speed
        aim_go = go
    end

    self.timerTable:Append(function ()
        if aim_go then
            aim_go:SetActive(false) 
        end
    end,3 * (1 / self.speed),1)
end

function M:OnSkillMahjongSetSpeed(speed)
    self.speed = speed
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
end



return M
