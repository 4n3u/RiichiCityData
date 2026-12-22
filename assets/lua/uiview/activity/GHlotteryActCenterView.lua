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
---@class GHlotteryActCenterViewBinder
---@field joinButton UnityEngine.GameObject
---@field sureButton UnityEngine.GameObject
---@field timeState1 UnityEngine.GameObject
---@field timeState2 UnityEngine.GameObject

function M:OnBindVariable()
    ---@type GHlotteryActCenterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type GHLycorisModel
    self.ghModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.activityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.GHDrawAward)
    self.showType = self.activityData.showType
    if self.showType == 0 then
        self.uiElemsBinder.joinButton:SetActive(false)
        self.uiElemsBinder.sureButton:SetActive(true)
        self.uiElemsBinder.timeState1:SetActive(true)
        self.uiElemsBinder.timeState2:SetActive(false)
        local signNum = self.activityData.showValue
        self.uiElemsBinder.signText.text = string.format(i18NStr.act_gh_draw_count,signNum)
        for i,v in pairs(self.uiElemsBinder.itemSelectList) do
            if i == 1 then
                v:SetActive(signNum >= 1)
            elseif i == 2 then
                v:SetActive(signNum >= 3)
            elseif i == 3 then
                v:SetActive(signNum >= 5)
            elseif i == 4 then
                v:SetActive(signNum >= 7)
            end
        end
    elseif self.showType == 1 then
        self.uiElemsBinder.joinButton:SetActive(true)
        self.uiElemsBinder.sureButton:SetActive(false)
        self.uiElemsBinder.timeState2:SetActive(true)
        self.uiElemsBinder.timeState1:SetActive(false)
        self.uiElemsBinder.timeStateText.text = i18NStr.act_gh_draw_end
    end
    self.uiElemsBinder.itemDesc1.text = string.format(i18NStr.act_gh_draw_days,1)
    self.uiElemsBinder.itemDesc2.text = string.format(i18NStr.act_gh_draw_days,3)
    self.uiElemsBinder.itemDesc3.text = string.format(i18NStr.act_gh_draw_days,5)
    self.uiElemsBinder.itemDesc4.text = string.format(i18NStr.act_gh_draw_days,7)

    self.uiElemsBinder.itemName1.text = string.format(i18NStr.act_gh_draw_event,1)
    self.uiElemsBinder.itemName2.text = string.format(i18NStr.act_gh_draw_event,2)
    self.uiElemsBinder.itemName3.text = string.format(i18NStr.act_gh_draw_event,3)
    self.uiElemsBinder.itemName4.text = string.format(i18NStr.act_gh_draw_event,4)

    CommonHelper.GameFlowLog("activity_gh_draw_display")
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.joinButton, self.OnJoinButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.sureButton, self.OnSureButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.ruleBtn, self.OnRuleButtonClick)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.CommonPopupRegular, i18NStr.act_gh_draw_rule_title, i18NStr.act_gh_draw_rule_text)
end

function M:OnJoinButtonClick()
    local url = "https://www.riichicitystore.com/lucky-draw"
    CommonHelper.OpenURL(url)

    CommonHelper.GameFlowLog("activity_gh_draw_check_click")
end

function M:OnSureButtonClick()
    local url = "https://www.riichicitystore.com/lucky-draw"
    CommonHelper.OpenURL(url)

    CommonHelper.GameFlowLog("activity_gh_draw_go_click")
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
