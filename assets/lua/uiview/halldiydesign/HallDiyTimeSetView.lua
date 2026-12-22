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
---@class HallDiyTimeSetViewBinder
---@field mask UnityEngine.GameObject
---@field title_txt UnityEngine.UI.Text
---@field closeBtn UnityEngine.GameObject
---@field okBtn UnityEngine.GameObject
---@field ok_txt UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type HallDiyTimeSetViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
end

function M:OnShow()
    local value = self.hallDiyDesignModel:GetCurEditorTimeSetValue()
    if value then
        self.curSelectIndex = value + 1
    else
        self.curSelectIndex = 1
    end
    self:RefershSelectView()
end

function M:RefershSelectView()
    for k,go in pairs(self.uiElemsBinder.itemSelectList) do
        go:SetActive(k==self.curSelectIndex)
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)
    for k,go in pairs(self.uiElemsBinder.itemClickList) do
        UITools.AddSelfClickHandle(self, go, self.OnClickItem,k)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickItem(go,index)
    self.curSelectIndex = index
    self:RefershSelectView()
end

function M:OnClickOkBtn()
    local timeState = self.curSelectIndex - 1
    self.hallDiyDesignModel:SetCurEditorTimeSetValue(timeState)
    Event.Brocast(InternalEvt.refersh_time_set)
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    Event.Brocast(InternalEvt.OnChangeHallBgInfo,homeData,timeState)
    self:OnClickClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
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
