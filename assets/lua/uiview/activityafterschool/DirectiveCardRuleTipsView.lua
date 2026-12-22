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
---@class DirectiveCardRuleTipsViewBinder
---@field mask UnityEngine.GameObject
---@field leftBtn UnityEngine.GameObject
---@field rightBtn UnityEngine.GameObject
---@field titleText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DirectiveCardRuleTipsViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.ruleBinders = {}
    for i,go in pairs(uiElemsBinder.ruleGoList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        self.ruleBinders[i] = binder
    end
    self.curRuleIndex = 1
end

function M:OnShow()
    self.curRuleIndex = 1
    self:ShowCurGo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.leftBtn,self.OnClickLeftBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rightBtn,self.OnClickRightBtn)

    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:ShowCurGo()
    for i,go in pairs(self.uiElemsBinder.ruleGoList) do
        go:SetActive(i == self.curRuleIndex)
    end
    self.uiElemsBinder.titleText.text = string.format(i18NStr.command_card_guide_title,self.curRuleIndex)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickLeftBtn()
    self.curRuleIndex = self.curRuleIndex - 1
    if self.curRuleIndex < 1 then
        self.curRuleIndex = 9
    end
    self:ShowCurGo()
end

function M:OnClickRightBtn()
    self.curRuleIndex = self.curRuleIndex + 1
    if self.curRuleIndex > 9 then
        self.curRuleIndex = 1
    end
    self:ShowCurGo()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    for i,binders in pairs(self.ruleBinders) do
        LocalizationUtil.UpdateUILanguage(binders)
    end
end

return M
