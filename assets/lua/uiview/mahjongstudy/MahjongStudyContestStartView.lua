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
    self.timerTable  = nil
    self.max_time = 3
end

function M:OnShow(max_count,moduleId)
    local uiElemsBinder       = self.uiElemsBinder
    uiElemsBinder.content.text = i18NStr["ai_study_academy_pk_element_"..moduleId]
    uiElemsBinder.condition.text = string.format(i18NStr.ai_study_academy_pk_pk_questionnumber,max_count)
    uiElemsBinder.totalQA.text = ""
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        self.timerTable:Append(function ()
            if self.max_time >= 4 then
                uiElemsBinder.node1:SetActive(false)
                uiElemsBinder.go:SetActive(true)
                uiElemsBinder.countDown.gameObject:SetActive(false)
            else
                uiElemsBinder.node1:SetActive(false)
                uiElemsBinder.countDown.gameObject:SetActive(false)
                uiElemsBinder.countDown.gameObject:SetActive(true)
                uiElemsBinder.countDown.text = self.max_time
            end
            self.max_time = self.max_time - 1
        end,0.8,4)
        SoundManager.PlayWithPath("mahjongstudy", "ready_go", SoundType.UI)
    end,2,1)
    SoundManager.PlayWithPath("mahjongstudy", "start_open", SoundType.UI)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    
    Event.AddSelfListener(self,InternalEvt.mahjong_pk_close_start,self.OnMahjongPkCloseStart)
    
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnMahjongPkCloseStart()
    
    self.uiElemsBinder.aniamtor:Play("MSCS_Close")
    self:DelayClose(0.25)
end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.bubbleContent.text = i18NStr.ai_study_academy_pk_pk_firstrightbonus
end

return M
