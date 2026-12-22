--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AILogAnalyzeViewBinder
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field text1 UnityEngine.UI.Text
---@field text2 UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type AILogAnalyzeViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type AILogModel
    self.AILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
end

function M:OnShow(roomID,selectUserId)
    self.timerTable = TimerTable.new()
    self.timerTable2 = TimerTable.new()
    self.timeCount = 3
    self.roomID = roomID
    self.selectUserId = selectUserId
    self.uiElemsBinder.text2.gameObject:SetActive(true)
    self.uiElemsBinder.exitBtn:SetActive(false)
    self.timerTable:Append(function()
        --ai_study_loading_text
        --self.uiElemsBinder.text2.text = string.format("预估时间：%s秒内",self.timeCount)
        self.timeCount = self.timeCount - 1
        if self.timeCount < 0 then
            self.timerTable:Clear()
            self.timerTable = nil
            self.uiElemsBinder.text2.gameObject:SetActive(false)
            self.uiElemsBinder.exitBtn:SetActive(true)
        end
    end,1,  self.timeCount + 1)
    self.timeAdd = 1
    self.timerTable2:Append(function()
        if self == nil or  self.timeAdd == nil then
            self.timerTable2:Clear()
        end
        local dianStr = ""
        for i=1,self.timeAdd do
            dianStr = dianStr .. "."
        end
        self.uiElemsBinder.text1.text = i18NStr.ai_study_loading .. dianStr
        self.timeAdd = self.timeAdd + 1
        if self.timeAdd > 3 then
            self.timeAdd = 1
        end
        end,0.5,-1,nil,nil,true)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self,  self.uiElemsBinder.exitBtn, self.OnClickExitBtn)
    Event.AddSelfListener(self, NetEvt.aiPaiPuAnalysisOverview, self.OnAiPaiPuAnalysisOver)
    Event.AddSelfListener(self, NetEvt.cmd_ai_paipu_analysis_result, self.OnAIPaiPuAnalysisOverview)
    Event.AddSelfListener(self, NetEvt.paiPuAnalysisOverview, self.OnPaiPuAnalysisOverview)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnAiPaiPuAnalysisOver()
    UIHelper.ShowView(UIViewDef.AILogSheet,self.selectUserId)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:Close()
end

function M:OnAIPaiPuAnalysisOverview(data)
    if data.analysisRoomAll then
        UIHelper.ShowView(UIViewDef.AILogCheck, self.roomID)
        self:Close()
    else
        self.AILogModel:aiPaiPuAnalysisOverview(self.roomID,self.selectUserId)
    end
end

function M:OnPaiPuAnalysisOverview()
    self:Close()
end

function M:OnClickClose()
    --self.uiElemsBinder.animator:Play("close_common")
    --self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickExitBtn()
    self.AILogModel:paiPuAnalysisQuit(self.roomID)
    self:Close()
end


function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.timerTable2 then
        self.timerTable2:Clear()
        self.timerTable2 = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
