--[[
    KJH5活动中心页
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local KJH5_ACTIVITY_ID = 507001
local REWARD_TITLE_ID = 13038     --称号
local REWARD_CARD_BACK_ID = 14364 --牌背

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActCenterKJH5ViewBinder
---@field goButton UnityEngine.GameObject
---@field goButton2 UnityEngine.GameObject
---@field goButtonRed UnityEngine.GameObject
---@field activityTimeText1 UnityEngine.UI.Text
---@field activityTimeText2 UnityEngine.UI.Text
---@field itemList table

function M:OnBindVariable()
    ---@type ActCenterKJH5ViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow(activityData)
    --CommonHelper.GameFlowLog("activity_kj_h5_display")
    self.activityData = activityData or self.activityModel:GetActivityData(EnumDefine.ActivityType.KJLycorisH5)
    self:RefreshTime()
    self:RefreshButton()
    if self.uiElemsBinder.goButtonRed then
        self:RegisterRed(RedEnumDefine.RedName.KJLycorisH5Check, self.uiElemsBinder.goButtonRed)
    end
end

--答题期 startTime~endTime，公示期 endTime~receiveEndTime
function M:IsAnswerPeriod()
    if self.activityData == nil then
        return true
    end
    return CommonHelper.GetCurrSrvTime() < self.activityData.endTime
end

function M:RefreshTime()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.activityTimeText1.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kj_h5_quiz_time2)
    uiElemsBinder.activityTimeText2.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kj_h5_result_time2)
end

function M:RefreshButton()
    local isAnswer = self:IsAnswerPeriod()
    self.uiElemsBinder.goButton:SetActive(isAnswer)
    self.uiElemsBinder.goButton2:SetActive(not isAnswer)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.goButton, self.OnGoButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.goButton2, self.OnGoButtonClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.itemList[1], self.OnClickTitleItem)
    UITools.AddSelfClickHandle(self, uiElemsBinder.itemList[2], self.OnClickCardBackItem)

    Event.AddSelfListener(self, NetEvt.kjH5Jump, self.OnKJH5Jump)
end

--前往挑战/前往揭晓
function M:OnGoButtonClick()
    --CommonHelper.GameFlowLog("activity_kj_h5_go_click")
    local lang = LocalizationUtil.GetLanguageCode()
    self.activityModel:kjH5Jump(KJH5_ACTIVITY_ID,lang)
    self:ClearGoButtonRed()
end

function M:ClearGoButtonRed()
    local redCfg = self.redTreeModel:GetActivityTabCheckRedMap()[EnumDefine.ActivityType.KJLycorisH5]
    if redCfg == nil then
        return
    end
    CommonHelper.SetLocalNewTagState(redCfg.client_cache_key, redCfg.notActiveValue)
    self.redTreeModel:TryClearRedByName(redCfg.nodeName)
end

function M:OnKJH5Jump(token)
    CommonHelper.OpenURL(token)
end

function M:OnClickTitleItem(go)
    CommonHelper.ShowItemTips(go, REWARD_TITLE_ID, EnumDefine.Category.Title)
end

function M:OnClickCardBackItem(go)
    CommonHelper.ShowItemTips(go, REWARD_CARD_BACK_ID, EnumDefine.Category.Item)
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
    self:RefreshTime()
end

return M
