local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ActivityCyberpunkGameEnterView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkGameEnterViewBinder
---@field mask UnityEngine.GameObject
---@field bg UnityEngine.GameObject
---@field rankBtn UnityEngine.GameObject
---@field startBtn UnityEngine.GameObject
---@field awardTip UnityEngine.GameObject
---@field score UnityEngine.UI.Text
---@field pgSlider UnityEngine.UI.Slider
---@field rayCastMask CanvasRaycastFilterEx
---@field activityCyberpunkMainCurrency UnityEngine.GameObject
---@field activityCyberpunkMainBtns UnityEngine.GameObject

function M:OnBindVariable()
    ---@type ActivityCyberpunkGameEnterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder

    ---@type CyberpunkModel
    self.cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.awardEle = CommonHelper.GetUIElemBinder(uiElemsBinder.awardTip)

    self.goods = {}
    for idx, go in pairs(uiElemsBinder.goods or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.goods[idx] = ele
    end

    self.cyberpunkMainCurrencyView = self:CreateChildView(uiElemsBinder.activityCyberpunkMainCurrency.transform.parent, UISubViewDef.ActivityCyberpunkMainCurrency, uiElemsBinder.activityCyberpunkMainCurrency)
    self.cyberpunkMainCurrencyView:SetItemId(self.cyberpunkModel:GetActItemId())
    self.cyberpunkMainCurrencyView:Show()
    self.cyberpunkMainBtnsView = self:CreateChildView(uiElemsBinder.activityCyberpunkMainBtns.transform.parent, UISubViewDef.ActivityCyberpunkMainBtnsView, uiElemsBinder.activityCyberpunkMainBtns)
    self.cyberpunkMainBtnsView:SetCloseFunc(function()
        self:OnClickClose()
    end)
    self.cyberpunkMainBtnsView.uiElemsBinder.watchBtn:SetActive(false)
    self.cyberpunkMainBtnsView:Show()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.rankBtn, self.OnClickRank)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart)

    for idx, ele in pairs(self.goods or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickGoods, idx)
    end

    uiElemsBinder.rayCastMask.onPointEvent = function()

        if self.awardEle.go.activeSelf  then
            self.awardEle.go:SetActive(false)
        end
    end

    Event.AddSelfListener(self, NetEvt.cyberGameInfo, self.OnUpdateGameInfo)
    Event.AddSelfListener(self, NetEvt.cyberReceiveGameProgressAward, self.OnCyberReceiveGameProgressAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cyberpunkModel:cyberActivityInfo()
    if self.isClickClose then
        return
    end
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--region 注册事件

function M:OnClickClose()
    if self.cyberpunkMainCurrencyView:IsOpenTip() then
        self.cyberpunkMainCurrencyView:CloseTip()
        return
    end
    if self.awardEle.go.activeSelf  then
        self.awardEle.go:SetActive(false)
        return
    end

    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetAimActivityByType(EnumDefine.ActivityType.Cyberpunk)
    if activity_data then
        self.isClickClose = true
        UIHelper.ShowView(UIViewDef.ActivityCyberpunkMain,activity_data)
    end
    self:Close()
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkRank)
end

function M:OnClickStart()
    CommonHelper.GameFlowLog("activity_pixel_start_click")
    UIHelper.ShowView(UIViewDef.PacManGame)
end

function M:OnClickGoods(go, idx)
    local gameInfoData = self.cyberpunkModel:GetGameInfoData()
    if gameInfoData == nil then
        return
    end
    local progressList = gameInfoData.progressList
    local award_data = progressList[idx]
    if award_data == nil then
        return
    end

    --是否可以领取
    local status = award_data.status
    if status == EnumDefine.TaskStatus.Finish then
        self.cyberpunkModel:cyberReceiveGameProgressAward(award_data.id, 0)
        return
    end

    local award = award_data.awardList[1]
    if award == nil then
        return
    end

    local cfg = Configuration.item_config[award.itemId]
    if cfg then
        local awardEle = self.awardEle
        awardEle.go.transform.position = go.transform.position
        awardEle.go:SetActive(true)
        local elemsBinder = CommonHelper.GetUIElemBinder(awardEle.goodsItem)
        if cfg.type == EnumDefine.ItemType.AvatarFrame then
            if elemsBinder.avatarFrame ~= nil then
                local scale = Vector3.New(0.7, 0.7, 0.7)
                CommonHelper.SetAvatarFrame(award.itemId, elemsBinder.avatarFrame.transform, nil, scale)
            end
            elemsBinder.numTxt.text = ""
        else
            elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
            elemsBinder.icon:SetNativeSize()
            elemsBinder.numTxt.text = award.count
        end
        elemsBinder.icon.gameObject:SetActive(cfg.type ~= EnumDefine.ItemType.AvatarFrame)
        elemsBinder.avatarFrame.gameObject:SetActive(cfg.type == EnumDefine.ItemType.AvatarFrame)

        if cfg.frame == nil or cfg.frame == "" then
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
        else
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg.frame)
        end
        awardEle.pgText.text = award_data.rate .. "%"
    end
end

--endregion

--region 网络事件

---@param data CyberGameInfo
function M:OnUpdateGameInfo()
    local gameInfoData = self.cyberpunkModel:GetGameInfoData()
    if gameInfoData == nil then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.score.text = gameInfoData.score

    local progressList = gameInfoData.progressList
    local macTimes = progressList[#progressList].awardTimes
    local curTimes = gameInfoData.allTimes
    uiElemsBinder.pgSlider.value = curTimes / macTimes

    for idx, ele in pairs(self.goods or {}) do
        local item = progressList[idx]
        ele.open:SetActive(item.status == EnumDefine.TaskStatus.Received)
        ele.close:SetActive(item.status ~= EnumDefine.TaskStatus.Received)
        ele.redPoint:SetActive(item.status == EnumDefine.TaskStatus.Finish)
    end
end

function M:OnCyberReceiveGameProgressAward(data, req_data, rewards)
    self:OnUpdateGameInfo()
    if rewards then
        CommonHelper.ShowReward(rewards)
    end
end

--endregion

function M:OnShow()
    self.isClickClose = false
    self.cyberpunkModel:cyberGameInfo()
    local bg_name = EnumDefine.SoundName.CyberpunkBgm
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

return M
