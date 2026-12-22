--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local sliderLength = 1100
local sliderUnit = 107
local sliderOffset = 12
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class BartendingGameViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field stopIcon UnityEngine.GameObject
---@field startIcon UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field sureArea UnityEngine.RectTransform
---@field sureFlag UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type BartendingGameViewBinder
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

    self.isPc = csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer or csharp.Application.isEditor or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer
    if self.isPc then
        UpdateBeat:Add(self.OnUpdate, self)
    end
end

function M:OnShow(wineId)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.cupAnimator:Play("cupIconAnim",0,0)
    self:RefreshCurrency()
    self.wineId = wineId
    if self.wineId == 0 then
        local radomMap = {{3,5},{5,7},{7,9}}
        local radom = math.random(1,3)
        local radomList = radomMap[radom]
        self.startTime = radomList[1]
        self.endTime = radomList[2]
    else
        local bartending_config = Configuration.bartending_config
        local wineConfig = bartending_config[self.wineId]
        self.startTime = wineConfig.start_time
        self.endTime = wineConfig.end_time
        CommonHelper.GameFlowLog("activity_bunny_Unlock_click",self.wineId)
    end
    self.curFlagPosX = 10---25
    self.uiElemsBinder.sureFlag.anchoredPosition = cache_vec3:Set(self.curFlagPosX, 0, 0)
    self.uiElemsBinder.sureArea.sizeDelta = cache_vec3:Set(sliderUnit*2 + sliderOffset, 104, 0)
    self.startPos = 8 + 111*self.startTime
    self.endPos = 8 + 111*self.endTime
    self.uiElemsBinder.sureArea.anchoredPosition = cache_vec3:Set(self.startPos, -7.8, 0)
    self.speedValue = 12
    self.timerTable:Append(function()
        self.curFlagPosX = self.curFlagPosX + self.speedValue
        if self.curFlagPosX >= 1105 then
            self.uiElemsBinder.sureFlag.anchoredPosition = cache_vec3:Set(1105, 0, 0)
            self.speedValue = -self.speedValue
        elseif self.curFlagPosX <= 10 then
            self.uiElemsBinder.sureFlag.anchoredPosition = cache_vec3:Set(10, 0, 0)
            self.speedValue = -self.speedValue
        else
            self.uiElemsBinder.sureFlag.anchoredPosition = cache_vec3:Set(self.curFlagPosX, 0, 0)
        end
    end,0.02,-1)

end


function M:OnUpdate()
    if csharp.Input.GetKeyDown(csharp.KeyCode.Space) then
        self:OnBartendResult()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStartBtn)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnBartendResult()
    self.uiElemsBinder.cupAnimator:Play("cupIconDefault",0,0)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.curFlagPosX >= self.startPos and self.curFlagPosX <= self.endPos then
        if self.wineId == 0 then
            UIHelper.ShowView(UIViewDef.BartendingReward)
        else
            UIHelper.ShowView(UIViewDef.BartendingReward,self.wineId)
        end
    else
        UIHelper.ShowView(UIViewDef.BartendingReward)
    end
    self.BartendingModel:bunnyGirlWineTasks()
end

function M:OnClickStartBtn()
    self:OnBartendResult()
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.BartendCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.BartendCoin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.BartendingRule)
end

function M:OnClickTipBtn()
    CommonHelper.GameFlowLog("activity_bunny_info_display")
    UIHelper.ShowView(UIViewDef.BartendingGuide)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    if self.isPc then
        UpdateBeat:Remove(self.OnUpdate, self)
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
