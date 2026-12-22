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

local role_sound_map = {
    [1] = "sound_content_10044_8005",
    [2] = "sound_content_10044_8006",
    [3] = "sound_content_10044_8007",
}

local role_sound_id_map = {
    [1] = 8005,
    [2] = 8006,
    [3] = 8007,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityWorkPlaceMainViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field discounBtn UnityEngine.GameObject
---@field shopBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field timeText UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field discounBtnImg UnityEngine.UI.Image
---@field shopBtnImg UnityEngine.UI.Image
---@field taskBtnImage UnityEngine.UI.Image
---@field logo_chs UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type ActivityWorkPlaceMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityWorkPlaceModel
    self.activityWorkPlaceModel = GameModules.ModelMgr:GetModel(EModelType.ActivityWorkPlaceModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.activityWorkPlaceModel:workplaceInfo()
    self:RefreshCurrency()
    self.showRoleId = 10044
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
    self:PlayActBgMusic()
end

function M:PlayActBgMusic()
    local bg_name = "bgm_event_ol"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.discounBtn, self.OnClickDiscounBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.workplaceInfo, self.OnWorkplaceInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnWorkplaceInfo()
    self:RefreshRed()
end

function M:RefreshRed()
    self.workplaceInfo = self.activityWorkPlaceModel:GetWorkplaceInfo()
    self.uiElemsBinder.discounBtnRed:SetActive(self.workplaceInfo.discountRedPoint)
    self.uiElemsBinder.shopBtnRed:SetActive(self.workplaceInfo.exchangeRedPoint)
    self.uiElemsBinder.taskBtnRed:SetActive(self.workplaceInfo.taskRedPoint)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.WorkPlace)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:CheckPlayMsg()
    self:ShowMsgConent(8001,"sound_content_10044_8001")
end

function M:ShowMsgConent(voiceId,conentStrs)
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = i18NStr[strConent]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, 5, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end


function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_ol_Lorelei_click_1")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end


function M:OnClickDiscounBtn()
    CommonHelper.GameFlowLog("activity_ol_lucky_display")
    UIHelper.ShowView(UIViewDef.ActivityWorkPlaceDiscount)
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_ol_store_display")
    UIHelper.ShowView(UIViewDef.ActivityWorkPlaceShop)
    if self.workplaceInfo.exchangeRedPoint then
        self.timerTable:Append(function()
            self.activityWorkPlaceModel:workplaceInfo()
            self.activityModel:activityList()
        end,1,1)
    end
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_ol_task_display")
    UIHelper.ShowView(UIViewDef.ActivityWorkPlaceTask)
end

function M:OnClickAddBtn()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.WorkPlace], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.ActivityWorkPlaceRule)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_ol_time)
end

return M
