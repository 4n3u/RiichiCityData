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
---@class BackPackGuideViewBinder
---@field mask UnityEngine.GameObject
---@field clickGo UnityEngine.GameObject
---@field contentText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type BackPackGuideViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
end

function M:OnShow()
    SoundManager.Play("guide_show", SoundType.UI)
    self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.BackpackGuide})
    self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.BackpackGuide,false)
    self.uiElemsBinder.mask:SquareExecute(self.uiElemsBinder.mask.gameObject, self.uiElemsBinder.pointRect, self.viewCanvas.gameObject)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.clickGo, self.OnClickPoint)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.nextBtn,self.OnClickNextBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickPoint()
    Event.Brocast(InternalEvt.on_bagpack_guide_click)
    self:Close()
end

function M:OnClickNextBtn()
    self:OnClickPoint()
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
