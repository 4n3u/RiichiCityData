local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ActivityCyberpunkMainView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

local act_item_id = 10074

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkMainViewBinder
---@field mask UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field watchBtn UnityEngine.GameObject
---@field helpBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field gameBtn UnityEngine.GameObject
---@field currencyTipBtn UnityEngine.GameObject
---@field currencyBg UnityEngine.GameObject
---@field gameRedPoint UnityEngine.GameObject
---@field ruleTipPanel UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field actTime UnityEngine.UI.Text
---@field taskBtnClick UnityEngine.GameObject
---@field shopBtnClick UnityEngine.GameObject
---@field taskBtnRed UnityEngine.GameObject
---@field shopBtnRed UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityCyberpunkMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit()
    local uiElemsBinder = self.uiElemsBinder
    ---@type CyberpunkModel
    self.cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.cyberpunkMainCurrencyView = self:CreateChildView(uiElemsBinder.activityCyberpunkMainCurrency.transform.parent, UISubViewDef.ActivityCyberpunkMainCurrency, uiElemsBinder.activityCyberpunkMainCurrency)
    self.cyberpunkMainCurrencyView:SetItemId(self.cyberpunkModel:GetActItemId())
    self.cyberpunkMainCurrencyView:Show()
    self.cyberpunkMainBtnsView = self:CreateChildView(uiElemsBinder.activityCyberpunkMainBtns.transform.parent, UISubViewDef.ActivityCyberpunkMainBtnsView, uiElemsBinder.activityCyberpunkMainBtns)
    self.cyberpunkMainBtnsView:SetCloseFunc(function()
        self:OnClickClose()
    end)
    self.cyberpunkMainBtnsView:Show()
end

function M:OnShow(activityData)
    self.cyberpunkModel:cyberActivityInfo()
    self.uiElemsBinder.actTime.text = DateUtil.FormatServerTime(activityData.receiveEndTime)
    self:PlayMusic()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGame)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtnClick, self.OnClickTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtnClick, self.OnClickShop)

    Event.AddSelfListener(self, NetEvt.cyberActivityInfo, self.OnCyberActivityInfo)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    GameHelper.PlayDefaultBGM()
end

function M:OnDestroy()

end

--region 注册事件

function M:OnClickClose()
    if self.cyberpunkMainCurrencyView:IsOpenTip() then
        self.cyberpunkMainCurrencyView:CloseTip()
        return
    end
    self:Close()
end

function M:OnClickGame()
    CommonHelper.GameFlowLog("activity_pixel_entrance_click")
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkGameEnter)
end

function M:OnClickTask()
    CommonHelper.GameFlowLog("activity_pixel_quests_click")
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkTask)
end

function M:OnClickShop()
    CommonHelper.GameFlowLog("activity_pixel_store_click")
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkShop)
end

--endregion

--region 网络事件

function M:OnCyberActivityInfo()
    self.cyberpunkInfoData = self.cyberpunkModel:GetCyberpunkInfoData()
    if self.cyberpunkInfoData.isPop then
        self:PlayStory()
    end
    self.cyberpunkMainBtnsView.uiElemsBinder.watchBtn.gameObject:SetActive(not self.cyberpunkInfoData.isPop)
    self.uiElemsBinder.taskBtnRed:SetActive(self.cyberpunkInfoData.redPointTask)
    self.uiElemsBinder.shopBtnRed:SetActive(self.cyberpunkInfoData.redPointExchange)
    self.uiElemsBinder.gameRedPoint:SetActive(self.cyberpunkInfoData.redPointGame)
end

--endregion

function M:PlayStory()
    CommonHelper.PlayStoryByFileName("story_800901", function()
        self:PlayMusic()
        self.cyberpunkMainBtnsView.uiElemsBinder.watchBtn.gameObject:SetActive(true)
        UIHelper.ShowView(UIViewDef.ActivityCyberpunkGuide)
    end, true)
end

function M:PlayMusic()
    local bg_name = EnumDefine.SoundName.CyberpunkBgm
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M