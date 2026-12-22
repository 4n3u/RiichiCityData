--[[
    Auto generated activity main view template.
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local activity_currency_item_id = EnumDefine.ItemID.LoveCareCoin
local activity_role_id = 10067
local activity_first_voice_id = 7001
local activity_first_voice_i18n = "sound_content_10067_7001"
local activity_bg_music = "bgm_event_nurse"

local role_sound_map = {
    [1] = "sound_content_10067_8005",
    [2] = "sound_content_10067_8001",
    [3] = "sound_content_10067_8007",
}

local role_sound_id_map = {
    [1] = 8005,
    [2] = 8001,
    [3] = 8007,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LoveCareMainViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field discountBtn UnityEngine.GameObject
---@field shopBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field taskBtnRed UnityEngine.GameObject
---@field shopBtnRed UnityEngine.GameObject
---@field discountBtnRed UnityEngine.GameObject
---@field msgContent UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type LoveCareMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type LoveCareModel
    self.loveCareModel = GameModules.ModelMgr:GetModel(EModelType.LoveCareModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    -- TODO: replace name.
    self.loveCareModel:nurseMonthActivityInfo()
    self:RefreshCurrency()
    self.showRoleId = activity_role_id
    self.curConentIndex = math.random(1, 3)
    self:CheckPlayMsg()
    self:PlayActBgMusic()
end

function M:PlayActBgMusic()
    if activity_bg_music and not SoundManager.IsPlayActBgMusic(activity_bg_music) then
        SoundManager.PlayActBgMusic(activity_bg_music)
    end
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.discountBtn, self.OnClickDiscountBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)
    Event.AddSelfListener(self, NetEvt.nurseMonthActivityInfo, self.OnMainInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnMainInfo()
    self:RefreshRed()
end

function M:RefreshRed()
    -- TODO: replace name.
    local mainInfo = self.loveCareModel:GetMainInfo()
    local uiElemsBinder = self.uiElemsBinder
    if mainInfo then
        if uiElemsBinder.discounBtnRed then
            uiElemsBinder.discounBtnRed:SetActive(mainInfo.redPointDiscount == true)
        end
        if uiElemsBinder.shopBtnRed then
            uiElemsBinder.shopBtnRed:SetActive(mainInfo.redPointExchange == true)
        end
        if uiElemsBinder.taskBtnRed then
            uiElemsBinder.taskBtnRed:SetActive(mainInfo.redPointTask == true)
        end
    end
end

function M:RefreshCurrency()
    if not activity_currency_item_id then
        return
    end
    local currNum = self.bagpackModel:GetItemNum(activity_currency_item_id)
    self.uiElemsBinder.currencyNum.text = FormatUtil.FormatAmout7(currNum)
end

function M:CheckPlayMsg()
    self:ShowMsgConent(activity_first_voice_id, activity_first_voice_i18n)
end

function M:ShowMsgConent(voiceId, conentStrs)
    if not self.showRoleId then
        return
    end
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = 0
    if voiceId then
        len = SoundManager.PlayWithRole(roleId, 0, 0, voiceId, SoundType.Voice)
    end

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = strConent and i18NStr[strConent] or nil
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    if self.timerTable and len > 0 then
        self.hide_msg_timer = self.timerTable:Append(function()
            self.uiElemsBinder.msgBg:SetActive(false)
        end, len, -1)
    end
    if conentStr ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = conentStr
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_Nurse_Yoo Sooeun_click_1")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnClickDiscountBtn()
    CommonHelper.GameFlowLog("activity_Nurse_lucky_display")
    UIHelper.ShowView(UIViewDef.LoveCareDiscount)
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_Nurse_store_display")
    UIHelper.ShowView(UIViewDef.LoveCareShop)
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_Nurse_task_display")
    UIHelper.ShowView(UIViewDef.LoveCareTask)
end

function M:OnClickCurrencyBtn(go)
    if not activity_currency_item_id then
        return
    end
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. activity_currency_item_id], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.LoveCareRule)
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

function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_nurse_time)
end

return M
