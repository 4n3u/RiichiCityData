--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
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
---@class HallDiyDesignGuideGameViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject

function M:OnBindVariable()
    ---@type HallDiyDesignGuideGameViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.curGuideStep = 1
    --ele.mask:SquareExecute(ele.mask.gameObject, guide_target.gameObject, self.viewCanvas.gameObject)
    self:RefershGuide()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.eventMask,self.OnClickEventMask)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.eventMask1,self.OnClickEventMask)
    UITools.AddSelfClickHandle(self,uiElemsBinder.stepGoList[6],self.OnClickEnterDesign)
    UITools.AddSelfClickHandle(self,uiElemsBinder.nextBtn,self.OnClickNextBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.skipBtn,self.OnClickSkipBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershGuide()
    if self.curGuideStep > 13 then
        self:OnExitDesign()
        return
    end
    if self.curGuideStep == 1 or self.curGuideStep == 7 then
        SoundManager.Play("guide_show", SoundType.UI)
    end
    self.uiElemsBinder.nextBtn:SetActive(not (self.curGuideStep == 5 or self.curGuideStep == 6))
    self.uiElemsBinder.skipBtn:SetActive(self.curGuideStep >= 7)
    for i,go in pairs(self.uiElemsBinder.stepGoList) do
        go:SetActive(self.curGuideStep == i)
    end
    if self.curGuideStep == 1 or self.curGuideStep == 7 then
        self.uiElemsBinder.eventMask1:SetActive(true)
        self.uiElemsBinder.mask.gameObject:SetActive(false)
        return
    end
    self.uiElemsBinder.eventMask1:SetActive(false)
    self.uiElemsBinder.mask.gameObject:SetActive(true)
    local activeStepGo = self.uiElemsBinder.stepGoList[self.curGuideStep]
    self.uiElemsBinder.mask:SquareExecute(self.uiElemsBinder.mask.gameObject, activeStepGo.gameObject, self.viewCanvas.gameObject)
end

function M:OnExitDesign()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.AdjustPos,0)
    self:Close()
end

function M:OnClickNextBtn()
    self:OnClickEventMask()
end

function M:OnClickSkipBtn()
    self:OnExitDesign()
end

function M:OnClickEnterDesign()
    self.curGuideStep = self.curGuideStep + 1
    self:RefershGuide()
    Event.Brocast(InternalEvt.open_first_design)
end

function M:OnClickEventMask()
    if self.curGuideStep >= 13 then
        self:OnExitDesign()
        return
    end
    if self.curGuideStep == 6 then
        return
    end
    self.curGuideStep = self.curGuideStep + 1
    self:RefershGuide()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
