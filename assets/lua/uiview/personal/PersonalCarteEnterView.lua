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
---@class PersonalCarteEnterViewBinder
---@field carteClick UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject

function M:OnBindVariable()
    ---@type PersonalCarteEnterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.isClose = false
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.isClose = false
    self:OnCheckRed()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.carteClick,self.OnClickCarteClick)

    --[[UITools.AddSelfPointHandle(self, uiElemsBinder.carteClick, self.OnPointEventTaskBtnDown,1)
    UITools.AddSelfOnPointerEnterHandle(self, uiElemsBinder.carteClick, self.OnPointerEnter,1)
    UITools.AddSelfOnPointerExitHandle(self, uiElemsBinder.carteClick, self.OnPointerExit,1)
    UITools.AddSelfPointHandle(self, uiElemsBinder.lockClick, self.OnPointEventTaskBtnDown,2)
    UITools.AddSelfOnPointerEnterHandle(self, uiElemsBinder.lockClick, self.OnPointerEnter,2)
    UITools.AddSelfOnPointerExitHandle(self, uiElemsBinder.lockClick, self.OnPointerExit,2)]]

    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnCheckRed)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnPointerEnter(eventData,btnIndex)
    if nil == self.uiElemsBinder.btnEffList[btnIndex] then
        return
    end
    self.uiElemsBinder.btnEffList[btnIndex]:SetActive(true)
end

function M:OnPointerExit(eventData,btnIndex)
    if nil == self.uiElemsBinder.btnEffList[btnIndex] then
        return
    end
    self.uiElemsBinder.btnEffList[btnIndex]:SetActive(false)
end

function M:OnPointEventTaskBtnDown(is_down,btnIndex)
    if nil == self.uiElemsBinder.btnEffList[btnIndex] then
        return
    end
    if is_down then
        self.uiElemsBinder.btnEffList[btnIndex]:SetActive(true)
    else
        self.uiElemsBinder.btnEffList[btnIndex]:SetActive(false)
    end
end


function M:OnCheckRed()
    --local checkRed = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PersonalCarte)
    --self.uiElemsBinder.checkRed:SetActive(checkRed)
end

function M:OnClose()
end

function M:OnClickCarteClick()
    CommonHelper.GameFlowLog("profile_card_base_click")
    UIHelper.ShowView(UIViewDef.PersonalCarte)
end

function M:OnClickClose()
    if self.isClose then
        return
    end
    self.uiElemsBinder.animator:Play("PersonalCarteEnterPanel_out",0,0)
    self:DelayClose(0.6)
    self.isClose = true
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
