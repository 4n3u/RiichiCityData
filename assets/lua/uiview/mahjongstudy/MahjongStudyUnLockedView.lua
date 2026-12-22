--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = nil
    self.unlocks = nil
    self.show_idx = 1
end

function M:OnShow(unlocks)
    local uiElemsBinder = self.uiElemsBinder
    self.unlocks = unlocks
    self.timerTable = TimerTable.new()
    local first = unlocks[self.show_idx]
    if first then
        self:ShowUnLock(first)
    else
        self:Close()
    end
end

function M:ShowUnLock(id)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.unLockedNode:SetActive(true)
    local unlock_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyEvaluate","righttop_unlocktips_bookicon_0"..id)
    local unlock_name = i18NStr["ai_study_academy_exercise_module"..id]
    uiElemsBinder.unlockedTxt.text = string.format(i18NStr.ai_study_academy_exercise_unlock,unlock_name)
    SoundManager.PlayWithPath("mahjongstudy", "cp_unlock", SoundType.UI)
    uiElemsBinder.bookIcon.sprite = unlock_spr
    self.timerTable:Append(function ()
        uiElemsBinder.unLockedNode:SetActive(false)
        self.show_idx = self.show_idx + 1
        local id = self.unlocks[self.show_idx]
        if id then
           self:ShowUnLock(id)
        else
            uiElemsBinder.unLockedNode:SetActive(false)
            self:Close()
        end
    end,3,1)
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
    local uiElemsBinder  = self.uiElemsBinder

end

return M
