local SimpleListView = require "UIView/Common/SimpleListView"
local PlayerHead = require "UIView/Common/PlayerHead"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = TimerTable.new()

    ---@type YouYouMahjongModel
    self.youYouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    ---@type LobbyModel
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)

    self.guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    local uiElemsBinder = self.uiElemsBinder
    self.rankListView = SimpleListView.new(uiElemsBinder.rankListView, uiElemsBinder.rankItem, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.rankData = nil
end

function M:OnInitRankItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.playerHead = PlayerHead.new(elemsBinder.playerHead, self.uiResLoaderCmptCache)
end

function M:OnUpdateRankItem(itemInfo, data, index)
    itemInfo.playerHead:SetDataByUserBaseData(data)

    local rankIcon = itemInfo.elemsBinder.rankIcon
    local isTop3 = data.rank <= 3
    rankIcon.gameObject:SetActive(isTop3)
    if isTop3 then
        rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("YouYouMahjongMain", "rankings_icon_rank" .. data.rank)
    end
end

function M:OnShow(data)
    self.youYouMahjongModel:unoActivityInfo()
    self.youYouMahjongModel:unoActivityRankAll()

    self:OnCurrencyChange()
    self:RefreshMatchButtonState()

    CommonHelper.GameFlowLog("activity_chill_mahjong_display")

    self:FixEffectSize()
end

function M:RefreshMatchButtonState()
    local isMatching = self.lobbyModel:IsYouYouMahjongMatch()
    self.uiElemsBinder.startMatchButton.gameObject:SetActive(not isMatching)
    self.uiElemsBinder.stopMatchButton.gameObject:SetActive(isMatching)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpButton, self.OnHelpButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.guideBtn, self.OnClickGuide)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.taskButton, self.OnTaskButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.shopButton, self.OnShopButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.startMatchButton, self.OnStartMatchButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.stopMatchButton, self.OnStopMatchButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.rank, self.OnRankClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.currency, self.OnCurrencyClick)

    Event.AddSelfListener(self, NetEvt.unoActivityInfo, self.OnUnoActivityInfo)
    Event.AddSelfListener(self, NetEvt.unoActivityRankAll, self.OnUnoActivityRankAll)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.unoGameSign, self.OnUnoGameSign)
    Event.AddSelfListener(self, NetEvt.unoGameCancel, self.OnUnoGameCancel)

    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
end

function M:OnResolutionChange()
    self:FixEffectSize()
end

function M:FixEffectSize()
    self.timerTable:Append(function()
        local scale = self.uiElemsBinder.background.rect.width / 2778
        self.uiElemsBinder.fx_node1.localScale = Vector3.one * scale
    end, 0.1, 1)
end

function M:OnClickClose()
    self:Close()
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.YouYouMahjongRule)
    CommonHelper.GameFlowLog("activity_chill_mahjong_guide")
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.YouYouMahjongRankRule)
    CommonHelper.GameFlowLog("activity_chill_mahjong_rules")
end

function M:OnTaskButtonClick()
    UIHelper.ShowView(UIViewDef.YouYouMahjongTask)
    CommonHelper.GameFlowLog("activity_chill_mahjong_stats")
end

function M:OnClickGuide()
    self.youYouMahjongModel:SetTriggerGuideDone()
    self.guideModel:StartSpecialGuide(2065)
end

function M:OnShopButtonClick()
    UIHelper.ShowView(UIViewDef.YouYouMahjongShop)
    CommonHelper.GameFlowLog("activity_chill_mahjong_shop_click")
end

function M:OnStartMatchButtonClick()


    CommonHelper.GameFlowLog("activity_chill_mahjong_play")
    local is_trigger_guide = self.youYouMahjongModel:IsTriggerGuide()
    if not is_trigger_guide then
        self.youYouMahjongModel:SetTriggerGuideDone()
        self.guideModel:StartSpecialGuide(2064)
        return
    end
    self.youYouMahjongModel:unoGameSign("bvgn113gm5c5il7c48uno31")
end

function M:OnStopMatchButtonClick()
    local youYouMahjongMatchStatusData = self.lobbyModel:GetYouYouMahjongStatus()
    if youYouMahjongMatchStatusData and youYouMahjongMatchStatusData.is_matching then
        self.youYouMahjongModel:unoGameCancel(youYouMahjongMatchStatusData.matchID,youYouMahjongMatchStatusData.configID)
    end
end

function M:OnRankClick()
    UIHelper.ShowView(UIViewDef.YouYouMahjongRank, self.rankData)
    CommonHelper.GameFlowLog("activity_chill_mahjong_rank")
end

function M:OnCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.2

    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10089, pos)
end

function M:OnUnoActivityInfo(data)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.taskRedDot:SetActive(data.redPointTask)
    uiElemsBinder.shopRedDot:SetActive(data.redPointExchange)
end

function M:OnUnoActivityRankAll(data)
    self.rankData = data
    local rankData = {}
    for i = 1, 4 do
        rankData[i] = data.rankList[i]
    end
    self.rankListView:UpdateListData(rankData)
end

function M:OnCurrencyChange()
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.YouYouCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(cnt)
end

function M:OnUnoGameSign(data)
    self:RefreshMatchButtonState()
end

function M:OnUnoGameCancel(data)
    self:RefreshMatchButtonState()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self.activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.guideTxt.text = i18NStr.CHILL_MAHJONG_TUTORIAL
end

return M