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
---@class NewbieRoleGiveAwayRuleViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field text1 UnityEngine.UI.Text
---@field content1 UnityEngine.UI.Text
---@field text2 UnityEngine.UI.Text
---@field content2 UnityEngine.UI.Text
---@field text3 UnityEngine.UI.Text
---@field content3 UnityEngine.UI.Text
---@field title4 UnityEngine.UI.Text
---@field title5 UnityEngine.UI.Text
---@field title6 UnityEngine.UI.Text
---@field title7 UnityEngine.UI.Text
---@field title8 UnityEngine.UI.Text
---@field title9 UnityEngine.UI.Text
---@field title10 UnityEngine.UI.Text
---@field title11 UnityEngine.UI.Text
---@field content12 UnityEngine.UI.Text
---@field text13 UnityEngine.UI.Text
---@field content14 UnityEngine.UI.Text
---@field text15 UnityEngine.UI.Text
---@field content16 UnityEngine.UI.Text
---@field text17 UnityEngine.UI.Text
---@field content17 UnityEngine.UI.Text
---@field text18 UnityEngine.UI.Text
---@field content18 UnityEngine.UI.Text
---@field text19 UnityEngine.UI.Text
---@field content19 UnityEngine.UI.Text
---@field content20 UnityEngine.UI.Text
---@field east UnityEngine.UI.Text
---@field hanchan UnityEngine.UI.Text
---@field player1 UnityEngine.UI.Text
---@field player2 UnityEngine.UI.Text
---@field owlCoin UnityEngine.UI.Text
---@field voucherCoin UnityEngine.UI.Text
---@field saiZhi UnityEngine.UI.Text
---@field stage1 UnityEngine.UI.Text
---@field stage2 UnityEngine.UI.Text
---@field stage3 UnityEngine.UI.Text
---@field stage4 UnityEngine.UI.Text
---@field saiZhi1 UnityEngine.UI.Text
---@field saiZhi2 UnityEngine.UI.Text
---@field saiZhi3 UnityEngine.UI.Text
---@field saiZhi4 UnityEngine.UI.Text
---@field saiZhi3_1 UnityEngine.UI.Text
---@field stage3_1 UnityEngine.UI.Text
---@field stage3_2 UnityEngine.UI.Text
---@field stage3_3 UnityEngine.UI.Text
---@field stage3_4 UnityEngine.UI.Text
---@field stage3_5 UnityEngine.UI.Text
---@field stage3_6 UnityEngine.UI.Text
---@field stage3_7 UnityEngine.UI.Text
---@field saiZhi3_2 UnityEngine.UI.Text
---@field saiZhi3_3 UnityEngine.UI.Text
---@field fanLevelTitle UnityEngine.UI.Text
---@field fanChanceTitle UnityEngine.UI.Text
---@field getSCountTxt UnityEngine.UI.Text
---@field rankTypeTxt UnityEngine.UI.Text
---@field rankLevel1Txt UnityEngine.UI.Text
---@field rankLevel2Txt UnityEngine.UI.Text
---@field sLevel1Txt UnityEngine.UI.Text
---@field sLevel2Txt UnityEngine.UI.Text
---@field frameName1Txt UnityEngine.UI.Text
---@field frameName2Txt UnityEngine.UI.Text
---@field frameName3Txt UnityEngine.UI.Text
---@field frameName4Txt UnityEngine.UI.Text
---@field content10Txt UnityEngine.UI.Text
---@field scrollView UnityEngine.UI.ScrollRect
---@field frameName5 UnityEngine.UI.Text
---@field frameName6 UnityEngine.UI.Text
---@field sLevel3 UnityEngine.UI.Text
---@field sLevel4 UnityEngine.UI.Text
---@field frameName8 UnityEngine.UI.Text
---@field frameName7 UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type NewbieRoleGiveAwayRuleViewBinder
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
    self.uiElemsBinder.content1.text = DateUtil.TransLocalTimeByStr(i18NStr.freechar_rule_time_text)
    CommonHelper.GameFlowLog("kongchan_main_rule_popup")
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
end

function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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
