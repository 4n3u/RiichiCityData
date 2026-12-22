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
    [1] = "sound_content_10050_8005",
    [2] = "sound_content_10050_8006",
    [3] = "sound_content_10050_8007",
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
---@class BartendingMainViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field shopBtn UnityEngine.GameObject
---@field gameBtn UnityEngine.GameObject
---@field tips UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field taskBtnRed UnityEngine.GameObject
---@field shopBtnRed UnityEngine.GameObject
---@field gameBtnRed UnityEngine.GameObject
---@field msgContent UnityEngine.UI.Text
---@field tipsText UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text
---@field logoImg UnityEngine.UI.Image
---@field taskBtnTxtImg UnityEngine.UI.Image
---@field shopBtnTxtImg UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type BartendingMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BartendingModel
    self.BartendingModel = GameModules.ModelMgr:GetModel(EModelType.BartendingModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.BartendingModel:bunnyGirlActivity()
    self:RefreshCurrency()
    self.showRoleId = 10050
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
    self:PlayActBgMusic()
end

function M:PlayActBgMusic()
    local bg_name = "bgm_hall_bar"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickBackBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.bunnyGirlActivity, self.OnMainInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end


function M:CheckPlayMsg()
    self:ShowMsgConent(8001,"sound_content_10050_8001")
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
    CommonHelper.GameFlowLog("activity_bunny_Choi Hyorin_click_1")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_bunny_store_display")
    self.mainInfo = self.BartendingModel:GetMainInfo()
    if self.mainInfo.redPointExchange then
        UIHelper.ShowView(UIViewDef.BartendingShop,true)
    else
        UIHelper.ShowView(UIViewDef.BartendingShop)
    end
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_bunny_task_display")
    UIHelper.ShowView(UIViewDef.BartendingTask)
end

function M:OnClickGameBtn()
    CommonHelper.GameFlowLog("activity_bunny_wine_display")
    UIHelper.ShowView(UIViewDef.BartendingGameMain)
    --[[--
    local sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    sushiGameModel:InitCfg()
    UIHelper.ShowView(UIViewDef.SuShiGameEnter)]]
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.BartendCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnMainInfo()
    self.mainInfo = self.BartendingModel:GetMainInfo()
    if self.mainInfo.isPop then
        self.mainInfo.isPop = false
        self:OnClickTipBtn()
        --[[local storyListDatas = self.mainInfo.levelList
        local data = storyListDatas[1]
        local storyName = self.BartendingModel:GetStroyNameById(data.id)
        if storyName then
            CommonHelper.PlayStoryByFileName(storyName,function()
                --4.重新打开界面
                --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
            end,true)
        end]]
    end

    self:RefreshRed()
end

function M:RefreshRed()
    self.mainInfo = self.BartendingModel:GetMainInfo()
    self.uiElemsBinder.gameBtnRed:SetActive(self.mainInfo.redPointGame)
    self.uiElemsBinder.taskBtnRed:SetActive(self.mainInfo.redPointTask or self.mainInfo.redPointSpecialTask)
    self.uiElemsBinder.shopBtnRed:SetActive(self.mainInfo.redPointExchange)
end


function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.BartendCoin], pos)
end


function M:OnClickTipBtn()
    CommonHelper.GameFlowLog("activity_bunny_info_display")
    UIHelper.ShowView(UIViewDef.BartendingGuide)
end

function M:OnClickBackBtn()
    CommonHelper.GameFlowLog("activity_bunny_story_display")
    UIHelper.ShowView(UIViewDef.BartendingBack)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.BartendingRule)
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
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_bunny_time)
end

return M
