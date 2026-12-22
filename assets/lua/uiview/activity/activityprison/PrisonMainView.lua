--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local role_sound_map = {
    [1] = "sound_content_10064_8001",
    [2] = "sound_content_10064_8005",
    [3] = "sound_content_10064_8006",
}

local role_sound_id_map = {
    [1] = 8001,
    [2] = 8005,
    [3] = 8006,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PrisonMainViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field shopBtn UnityEngine.GameObject
---@field disscountBtn UnityEngine.GameObject
---@field tips UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field taskBtnRed UnityEngine.GameObject
---@field shopBtnRed UnityEngine.GameObject
---@field discounBtnRed UnityEngine.GameObject
---@field msgContent UnityEngine.UI.Text
---@field tipsText UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text
---@field logoImg UnityEngine.UI.Image
---@field disscountBtnImg UnityEngine.UI.Image
---@field shopBtnImg UnityEngine.UI.Image
---@field taskBtnImg UnityEngine.UI.Image
---@field img UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type PrisonMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PrisonModel
    self.prisonModel = GameModules.ModelMgr:GetModel(EModelType.PrisonModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.prisonModel:prisonNightActivityInfo()
    self:RefreshCurrency()
    self.showRoleId = 10064
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
    self:PlayActBgMusic()
end

function M:PlayActBgMusic()
    local bg_name = "bgm_hall_eveil"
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
    --UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.disscountBtn, self.OnClickDiscounBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.prisonNightActivityInfo, self.OnMainInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnMainInfo()
    self:RefreshRed()
end

function M:RefreshRed()
    self.mainInfo = self.prisonModel:GetMainInfo()
    self.uiElemsBinder.discounBtnRed:SetActive(self.mainInfo.redPointDiscount)
    self.uiElemsBinder.shopBtnRed:SetActive(self.mainInfo.redPointExchange)
    self.uiElemsBinder.taskBtnRed:SetActive(self.mainInfo.redPointTask)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.PrisonCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:CheckPlayMsg()
    self:ShowMsgConent(7001,"sound_content_10064_7001")
end

function M:ShowMsgConent(voiceId,conentStrs)
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    local len =  SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = i18NStr[strConent]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, len, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end


function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_exotic_Ella_click_1")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end


function M:OnClickDiscounBtn()
    CommonHelper.GameFlowLog("activity_exotic_lucky_display")
    UIHelper.ShowView(UIViewDef.PrisonDiscount)
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_exotic_store_display")
    UIHelper.ShowView(UIViewDef.PrisonShop)
    if self.mainInfo.redPointExchange then
        self.timerTable:Append(function()
            self.prisonModel:prisonNightActivityInfo()
            self.activityModel:activityList()
        end,1,1)
    end
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_exotic_task_display")
    UIHelper.ShowView(UIViewDef.PrisonTask)
end

function M:OnClickAddBtn()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.PrisonCoin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.PrisonRule)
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
    --self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_ol_time)
end

return M

