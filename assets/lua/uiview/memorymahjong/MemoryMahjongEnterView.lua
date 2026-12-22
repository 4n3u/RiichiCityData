--[[
    %@des
]]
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
---@class MemoryMahjongEnterViewBinder
---@field mask UnityEngine.GameObject
---@field bg UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field rankBtn UnityEngine.GameObject
---@field startBtn UnityEngine.GameObject
---@field roomBtn UnityEngine.GameObject
---@field awardTip UnityEngine.GameObject
---@field currencyBg UnityEngine.GameObject
---@field currencyBgTipsBtn UnityEngine.GameObject
---@field helpBtn UnityEngine.GameObject
---@field score UnityEngine.UI.Text
---@field progress UnityEngine.UI.Text
---@field currecnyNum UnityEngine.UI.Text
---@field startTxt UnityEngine.UI.Text
---@field tipsText2 UnityEngine.UI.Text
---@field peopleNumText UnityEngine.UI.Text
---@field matchTimeText UnityEngine.UI.Text
---@field fill UnityEngine.UI.Image
---@field rayCastMask CanvasRaycastFilterEx
---@field goods table

function M:OnBindVariable()
    ---@type MemoryMahjongEnterViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type MemoryMahjongModel
    self.kDModel         = GameModules.ModelMgr:GetModel(EModelType.KDModel)
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.awardEle = CommonHelper.GetUIElemBinder(self.uiElemsBinder.awardTip)
    self.goods = {}
    for idx, go in ipairs(self.uiElemsBinder.goods or {}) do
        self.goods[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.awardEle.go:SetActive(false)
    self.waitStartAfterInfo = false
    self.closeAfterCancel = false
end

function M:OnShow()
    self.memoryModel:kdzyGameProgressInfo()
    self.memoryModel:memoryGameInfo()
    self:RefreshStartState()
    self:RefreshCurrency()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewKDGame)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.rankBtn, self.OnClickRank)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.startBtn, self.OnClickStart)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.roomBtn, self.OnClickRoom)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickCurrencyTipBtn)
    for idx, ele in ipairs(self.goods or {}) do
        UITools.AddSelfClickHandleSafe(self, ele.go, self.OnClickGoods, idx)
    end

    uiElemsBinder.rayCastMask.onPointEvent = function()
        if self.awardEle.go.activeSelf then
            self.awardEle.go:SetActive(false)
        end
    end

    Event.AddSelfListener(self, NetEvt.memoryMahjongProgressInfo, self.OnProgressInfo)
    Event.AddSelfListener(self, NetEvt.memoryMahjongProgressAward, self.OnProgressAward)
    Event.AddSelfListener(self, NetEvt.memoryMahjongGameInfo, self.OnMemoryGameInfo)
    Event.AddSelfListener(self, NetEvt.memoryMahjongGameSign, self.OnMemoryGameSign)
    Event.AddSelfListener(self, NetEvt.memoryMahjongGameCancel, self.OnMemoryGameCancel)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, InternalEvt.cancelAllMatch, self.OnMemoryGameCancel)

    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.waitStartAfterInfo = false
    self.closeAfterCancel = false
    self.kDModel:kdzyActivityInfo(self.activity_id)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.KDActCoin)
    self.uiElemsBinder.currecnyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnClickClose()
    if self.awardEle.go.activeSelf then
        self.awardEle.go:SetActive(false)
        return
    end

    if self.memoryModel:IsMatching() then
        -- 退出入口仅挂起匹配；取消报名统一由 MatchingStatusView 的关闭按钮执行。
        UIHelper.ShowView(UIViewDef.MatchingStatus, true)
        self:Close()
        return
    end
    self:Close()
end

function M:OnClickRoom()
    UIHelper.ShowView(UIViewDef.MemoryMahjongCreate)
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.MemoryMahjongRank)
end

function M:OnClickHelp()
    CommonHelper.GameFlowLog("activity_kakegurui_rule_click")
    UIHelper.ShowView(UIViewDef.MemoryMahjongRule)
end

function M:OnClickTip()
    CommonHelper.GameFlowLog("activity_kakegurui_guide_click")
    UIHelper.ShowView(UIViewDef.MemoryMahjongGuide)
end

function M:OnClickCurrencyTipBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.KDActCoin], pos)
end

function M:OnClickStart()
    if self.memoryModel:IsMatching() then
        self.memoryModel:memoryGameCancel()
        return
    end
    CommonHelper.GameFlowLog("activity_kakegurui_start_click")
    self.waitStartAfterInfo = true
    self.memoryModel:memoryGameInfo()
end

function M:OnClickGoods(go, idx)
    local data = self.memoryModel:GetProgressInfoData()
    local awardData = data and data.progressList and data.progressList[idx]
    if awardData == nil then
        return
    end

    if awardData.status == EnumDefine.TaskStatus.Finish then
        self.memoryModel:kdzyGameProgressAward(awardData.id, 0)
        return
    end

    local award = awardData.awardList and awardData.awardList[1]
    local cfg = award and Configuration.item_config[award.itemId]
    if cfg == nil then
        return
    end

    local awardEle = self.awardEle
    awardEle.go.transform.position = go.transform.position
    awardEle.go:SetActive(true)
    awardEle.tipsText2.text = tostring(awardData.rate or 0) .. "%"

    local goodsEle = CommonHelper.GetUIElemBinder(awardEle.goodsItem)
    if cfg.type == EnumDefine.ItemType.AvatarFrame then
        local scale = Vector3.New(0.7, 0.7, 0.7)
        CommonHelper.SetAvatarFrame(award.itemId, goodsEle.avatarFrame.transform, nil, scale)
        goodsEle.numTxt.text = ""
    else
        goodsEle.icon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
        goodsEle.icon:SetNativeSize()
        goodsEle.numTxt.text = tostring(award.count or 0)
    end

    goodsEle.icon.gameObject:SetActive(cfg.type ~= EnumDefine.ItemType.AvatarFrame)
    goodsEle.avatarFrame.gameObject:SetActive(cfg.type == EnumDefine.ItemType.AvatarFrame)

    if cfg.frame == nil or cfg.frame == "" then
        goodsEle.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
    else
        goodsEle.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg.frame)
    end
end

function M:OnProgressInfo(data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.score.text = tostring(data.score or 0)

    local progressList = data.progressList or {}
    local maxTimes = progressList[#progressList] and progressList[#progressList].awardTimes or 1
    local progressRatio = math.min(1, (data.allTimes or 0) / maxTimes)
    -- 进度百分比保留一位小数但不四舍五入，避免 24.999% 被显示成 25.0%。
    local progressPercent = math.floor(progressRatio * 1000) / 10
    uiElemsBinder.progress.text = string.format("%.1f%%", progressPercent)
    uiElemsBinder.fill.fillAmount = progressRatio

    for idx, ele in ipairs(self.goods or {}) do
        local item = progressList[idx]
        local status = item and item.status
        ele.normal:SetActive(status ~= EnumDefine.TaskStatus.Finish and status ~= EnumDefine.TaskStatus.Received)
        ele.finish:SetActive(status == EnumDefine.TaskStatus.Finish)
        ele.rewarded:SetActive(status == EnumDefine.TaskStatus.Received)
        ele.redPoint:SetActive(status == EnumDefine.TaskStatus.Finish)
        ele.spark_FX:SetActive(status == EnumDefine.TaskStatus.Finish)
    end
end

function M:OnProgressAward(data, req_data, rewards)
    self.awardEle.go:SetActive(false)
    self.memoryModel:kdzyGameProgressInfo()
    if rewards then
        CommonHelper.ShowReward(rewards)
    end
end

function M:RefreshStartState()
    local isMatching = self.memoryModel:IsMatching()
    -- 匹配时长统一由 MatchingStatusView 展示，入口不再维护独立计时。
    if self.uiElemsBinder.matchTimeText then
        self.uiElemsBinder.matchTimeText.gameObject:SetActive(false)
    end

    if isMatching then
        self.uiElemsBinder.startTxt.text = i18NStr.act_kakegurui_event_mg_game_match
    else
        self.uiElemsBinder.startTxt.text = i18NStr.act_kakegurui_event_mg_game_start
    end
end

function M:OnMemoryGameInfo(data, req_data)
    self:RefreshStartState()
    self.uiElemsBinder.peopleNumText.text = tostring(data and data.playerNum or 0)
    if self.waitStartAfterInfo then
        self.waitStartAfterInfo = false
        self.memoryModel:memoryGameSign(data and data.inGame == true)
    end
end

function M:OnMemoryGameSign(data, req_data)
    self.memoryModel:memoryGameInfo()
end

function M:OnMemoryGameCancel()
    self.memoryModel:memoryGameInfo()
    if self.closeAfterCancel then
        self.closeAfterCancel = false
        self:Close()
    end
end

function M:OnLoginBack()
    self.memoryModel:SetMatching(false)
    self.memoryModel:memoryGameInfo()
end

return M
