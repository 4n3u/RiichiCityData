local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local CommLeisureRankShow      = require "UIView/Common/CommLeisureRankShow"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type LobbyModel
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.commLeisureRankShow  = CommLeisureRankShow.new(uiElemsBinder.commLeisureRankShow,EnumDefine.LeisureModelType.Command,self,self.uiResLoaderCmptCache)
    self.timerTable = TimerTable.new()
    self.isMatching = false
    self.isWaiting = false
    self.gameConfig = nil
end

function M:OnShow(data)
    self:OnRefreshCoin()
    --self:InnerStopMatching()
    self:CheckStartMatchingState()
    self.lobbyModel:readCommandGame()
    self.lobbyModel:commandGameConfig()
    UIHelper.ShowView(UIViewDef.MatchingStatus)
    self.onlineCntTimer = self.timerTable:Append(function()
        self.lobbyModel:readCommandGame()
    end, 10, -1)
end

function M:StartMatching()
    if self.gameConfig then
        local cur_coin = self.bagpackModel:GetCoinNum()
        if cur_coin < self.gameConfig.chargeItemNum then
            self.isWaiting = false
            CommonHelper.ShowMessageBoxBtn2(i18NStr.MATCHING_COIN_LACK_TITLE, nil, function()
                self:OnCoinAddBtnClick()
            end, i18NStr.COMMON_NAME_QUXIAO, i18NStr.COMMON_NAME_OK)
        else
            self.isWaiting = true
            self.lobbyModel:commandGameSign(self.gameConfig.id)
        end
    else
        self.isWaiting = false
    end
end

function M:StopMatching()
    local data = GameModules.ModelMgr:GetModel(EModelType.Broadcast):GetOfficeMatchingChangeData()
    if data then
        self.isWaiting = true
        self.lobbyModel:commandGameCancel(data.matchID,data.configID)
    else
        self.isWaiting = false
    end
end

function M:CheckStartMatchingState()
    local commandGameMatchStatusData = self.lobbyModel:GetCommandGameStatus() or {}
    if commandGameMatchStatusData and commandGameMatchStatusData.is_matching then
        self:InnerStartMatchingState()
    else
        self:InnerStopMatching()
    end
end

function M:InnerStartMatchingState()
    self.isWaiting = false
    self.isMatching = true
    self.matchingTime = 0
    self:UpdateMatchTime()
    self.uiElemsBinder.cancelIcon:SetActive(true)
    --[[self.matchingTimer = self.timerTable:Append(function()
        self.matchingTime = self.matchingTime + 1
        self:UpdateMatchTime()
    end, 1, -1)]]
end

function M:InnerStopMatching()
    self.isWaiting = false
    self.isMatching = false
    if self.matchingTimer then
        self.matchingTimer:Stop()
        self.matchingTimer = nil
    end
    self.uiElemsBinder.matchingText.text = i18NStr.Casual_Game_Command_Button
    self.uiElemsBinder.cancelIcon:SetActive(false)
end

function M:UpdateMatchTime()
    self.uiElemsBinder.matchingText.text = i18NStr.Casual_Game_Matching
    --self.uiElemsBinder.matchingText.text = DateUtil.FormatTime2HMS(self.matchingTime)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.lobbyBtn, self.OnLobbyBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.ruleTipsBtn, self.OnRuleTipsBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.guideBtn, self.OnGuideBtnClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.coinBg, self.OnCoinBgClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.coinAddBtn, self.OnCoinAddBtnClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.awardBtn, self.OnAwardBtnClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.matchingBtn, self.OnMatchingBtnClick)

    Event.AddSelfListener(self, NetEvt.userItemList, self.OnRefreshCoin)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnRefreshCoin)
    Event.AddSelfListener(self, NetEvt.readCommandGame, self.OnReadCommandGame)
    Event.AddSelfListener(self, NetEvt.commandGameSign, self.OnCommandGameSign)
    Event.AddSelfListener(self, NetEvt.commandGameCancel, self.OnCommandGameCancel)
    Event.AddSelfListener(self, NetEvt.commandGameConfig, self.OnCommandGameConfig)

    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.LeisureGames)
    self:Close()
    --[[if self.isMatching or (self.isWaiting and not self.isMatching) then
        CommonHelper.ShowConfirm(i18NStr.Casual_Game_Command_Exit_Tips,function()
            self:StopMatching()
            UIHelper.ShowView(UIViewDef.LeisureGames)
            self:Close()
        end)
    else
        UIHelper.ShowView(UIViewDef.LeisureGames)
        self:Close()
    end]]
end

function M:OnLobbyBtnClick()
    self:Close()
    UIHelper.HideView(UIViewDef.LeisureGames)
   --[[ if self.isMatching or (self.isWaiting and not self.isMatching) then
        CommonHelper.ShowConfirm(i18NStr.Casual_Game_Command_Exit_Tips,function()
            self:StopMatching()
            self:Close()
            UIHelper.HideView(UIViewDef.LeisureGames)
        end)
    else
        self:Close()
        UIHelper.HideView(UIViewDef.LeisureGames)
    end]]
end

function M:OnRuleTipsBtnClick()
    UIHelper.ShowView(UIViewDef.LeisureDirectiveCardRule)
end

function M:OnGuideBtnClick()
    UIHelper.ShowView(UIViewDef.DirectiveCardRuleTips)
end

function M:OnCoinBgClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.OwlCoin], pos)
end

function M:OnCoinAddBtnClick()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
end

function M:OnAwardBtnClick()
    if not self.gameConfig then
        return
    end
    UIHelper.ShowView(UIViewDef.LeisureDirectiveWarAward, self.gameConfig)
end

function M:OnMatchingBtnClick()
    if not self.gameConfig or self.isWaiting then
        return
    end

    if self.isMatching then
        self:StopMatching()
    else
        self:StartMatching()
    end
end

function M:OnRefreshCoin()
    local coinNum = self.bagpackModel:GetCoinNum()
    self.uiElemsBinder.coinText.text = FormatUtil.FormatAmout7(coinNum)
end

function M:OnReadCommandGame(data, req_data)
    if data and data[1] then
        self.uiElemsBinder.cntText.text = data[1].onlineNum
    end
end

function M:OnCommandGameSign()
    self:InnerStartMatchingState()
    self.lobbyModel:readCommandGame()
end

function M:OnCommandGameCancel()
    self:InnerStopMatching()
    self.lobbyModel:readCommandGame()
end

function M:OnCommandGameConfig(data, req_data)
    self.gameConfig = data
end

function M:OnLoginBack()
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus)
        self:CheckStartMatchingState()
    end
    self.lobbyModel:ResetMatchingStatus()
    self:InnerStopMatching()
    self.lobbyModel:readCommandGame()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.matchingTimer then
        self.matchingTimer:Stop()
        self.matchingTimer = nil
    end

    if self.onlineCntTimer then
        self.onlineCntTimer:Stop()
        self.onlineCntTimer = nil
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.commLeisureRankShow then
        self.commLeisureRankShow:Destroy()
        self.commLeisureRankShow = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
