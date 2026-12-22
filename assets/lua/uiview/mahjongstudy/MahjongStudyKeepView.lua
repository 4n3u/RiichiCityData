--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

local SHOW_TIME = 1

local correct_cfg_1 = {
    [1] = "ai_study_academy_exercise_half_roll_1",
    [2] = "ai_study_academy_exercise_half_roll_2",
    [3] = "ai_study_academy_exercise_half_roll_3"
}

local correct_cfg_2 = {
    [1] = "ai_study_academy_exercise_full_roll_1",
    [2] = "ai_study_academy_exercise_full_roll_2",
    [3] = "ai_study_academy_exercise_full_roll_3"
}

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.correctBinder        = CommonHelper.GetUIElemBinder(uiElemsBinder.correctNode)
    self.mistakeBinder        = CommonHelper.GetUIElemBinder(uiElemsBinder.mistakeNode)
    self.timerTable           = nil
    self.state                = nil
    self.count                = 0
    self.call_back            = nil    
    self.full_done            = false
end

function M:OnShow(state,count,full_done,call_back)
    self.timerTable = TimerTable.new()
    self.state      = state
    self.count      = count
    self.full_done  = full_done
    self.call_back  = call_back
    self:RefreshDisplay(state,count)
end

--订阅事件
function M:OnInitEvent()
    local mistakeBinder = self.mistakeBinder
    UITools.AddSelfClickHandle(self, mistakeBinder.keepGoingBtn, self.OnClickClose)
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
    if self.call_back then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
end

function M:RefreshDisplay(state,count)
    self.correctBinder.go:SetActive(false)
    self.mistakeBinder.go:SetActive(false)
    if state == 1 then
        --连胜
        local correctBinder = self.correctBinder
        correctBinder.go:SetActive(true)
        local show_cfg = correct_cfg_1
        if self.full_done then
            show_cfg = correct_cfg_2
        end
        local rand_idx = math.random(1,#show_cfg)
        local msg = show_cfg[rand_idx]
        correctBinder.tipTxt.text = string.format(i18NStr[msg],count)
        self.timerTable:Append(function ()
            self:Close()
        end,SHOW_TIME,1)
    else
        local mistakeBinder = self.mistakeBinder
        mistakeBinder.go:SetActive(true)
    end
end

function M:UpdateLanguage()
    local mistakeBinder = self.mistakeBinder
    mistakeBinder.tipTxt.text = i18NStr.ai_study_academy_exercise_mistake_text
    mistakeBinder.keepTxt.text = i18NStr.t_continue
end

return M
