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
---@class CommSingleRuleViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field conentItem UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field content UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type CommSingleRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.conentDatas = {}
end

function M:OnShow(conentDatas,title)
    self.conentDatas = conentDatas or {}
    self.title = title
    self:InitData()
    self:RefershData()
end

function M:InitData()
    local conentNum = #self.conentDatas
    self.conentBinders = {}
    for i = 1, conentNum do
        local conentGo
        if i == 1 then
            conentGo = self.uiElemsBinder.conentItem
        else
            conentGo = FunctionUtil.newObject(self.uiElemsBinder.conentItem, self.uiElemsBinder.content)
        end
        conentGo:SetActive(true)
        local binder = CommonHelper.GetUIElemBinder(conentGo)
        table.insert(self.conentBinders,binder)
    end
end


function M:RefershData()
    self.uiElemsBinder.titleTxt.text = i18NStr[self.title]
    for i,data in pairs(self.conentDatas or {}) do
        local binder = self.conentBinders[i]
        binder.titleText.text = i18NStr[data.titleStr]
        binder.contentTxt.text = DateUtil.TransLocalTimeByStr(i18NStr[data.contentStr])
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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
    self:RefershData()
end

return M
