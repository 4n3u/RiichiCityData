local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local CommLeisureRankShow      = require "UIView/Common/CommLeisureRankShow"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type SeventeenModel
    self.seventeenModel = GameModules.ModelMgr:GetModel(EModelType.SeventeenModel)
    ---@type LobbyModel
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.commLeisureRankShow  = CommLeisureRankShow.new(self.uiElemsBinder.commLeisureRankShow,EnumDefine.LeisureModelType.Seventeen,self,self.uiResLoaderCmptCache)

    self.timerTable = TimerTable.new()

    self.isMatching = false
    self.isWaiting = false
    self.gameConfig = nil
end

function M:OnShow(data)
    self:OnRefreshCoin()

    self:CheckStartMatchingState()
    self.seventeenModel:readSeventeenGame()
    self.seventeenModel:seventeenGameConfig()

    self.onlineCntTimer = self.timerTable:Append(function()
        self.seventeenModel:readSeventeenGame()
    end, 10, -1)

    if self.seventeenModel:CheckLeisureIsFirstEnter() then
        UIHelper.ShowView(UIViewDef.SeventeenGuide)
        self.seventeenModel:SetLeisureFirstEnterDone()
    end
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
            self.seventeenModel:seventeenGameSign(self.gameConfig.id, 1)
        end
    else
        self.isWaiting = false
    end
end

function M:StopMatching()
    local statusData = self.lobbyModel:GetSeventeenStatus()
    local data = statusData and statusData[1]
    if data and data.is_matching then
        self.isWaiting = true
        self.seventeenModel:seventeenGameCancel(data.matchID, data.configID)
    else
        self.isWaiting = false
    end
end

function M:CheckStartMatchingState()
    local statusData = self.lobbyModel:GetSeventeenStatus()
    local data = statusData and statusData[1]
    if data and data.is_matching then
        self:InnerStartMatchingState()
    else
        self:InnerStopMatching()
    end
end

function M:InnerStartMatchingState()
    self.isWaiting = false
    self.isMatching = true

    self.uiElemsBinder.matchingText.text = i18NStr.Casual_Game_Matching
    --self.uiElemsBinder.cancelIcon:SetActive(true)
end

function M:InnerStopMatching()
    self.isWaiting = false
    self.isMatching = false

    self.uiElemsBinder.matchingText.text = i18NStr.Casual_Game_Seventeen_Steps_Button
    --self.uiElemsBinder.cancelIcon:SetActive(false)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.lobbyBtn, self.OnLobbyBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.ruleTipsBtn, self.OnRuleTipsBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.guideBtn, self.OnGuideBtnClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.coinBg, self.OnCoinBgClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.coinAddBtn, self.OnCoinAddBtnClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.rewardButton, self.OnAwardBtnClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.matchingBtn, self.OnMatchingBtnClick)

    Event.AddSelfListener(self, NetEvt.seventeenGameConfig, self.OnSeventeenGameConfig)
    Event.AddSelfListener(self, NetEvt.readSeventeenGame, self.OnReadSeventeenGame)
    Event.AddSelfListener(self, NetEvt.seventeenGameSign, self.OnSeventeenGameSign)
    Event.AddSelfListener(self, NetEvt.seventeenGameCancel, self.OnSeventeenGameCancel)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnRefreshCoin)

    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

function M:OnClickClose()
    self:Close()
end

function M:OnLobbyBtnClick()
    self:Close()
    UIHelper.HideView(UIViewDef.LeisureGames)
end

function M:OnRuleTipsBtnClick()
    UIHelper.ShowView(UIViewDef.SeventeenRule)
end

function M:OnGuideBtnClick()
    UIHelper.ShowView(UIViewDef.SeventeenGuide)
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
    UIHelper.ShowView(UIViewDef.LeisureSeventeenAward, self.gameConfig)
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

function M:OnSeventeenGameConfig(data)
    self.gameConfig = data[1]
end

function M:OnReadSeventeenGame(data)
    if data and data[1] then
        self.uiElemsBinder.cntText.text = data[1].onlineNum
    end
end

function M:OnSeventeenGameSign(data)
    self:InnerStartMatchingState()
    self.seventeenModel:readSeventeenGame()
end

function M:OnSeventeenGameCancel(data)
    self:InnerStopMatching()
    self.seventeenModel:readSeventeenGame()
end

function M:OnRefreshCoin()
    local coinNum = self.bagpackModel:GetCoinNum()
    self.uiElemsBinder.coinText.text = FormatUtil.FormatAmout7(coinNum)
end

function M:OnLoginBack()
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus)
        self:CheckStartMatchingState()
    end
    self.lobbyModel:ResetMatchingStatus()
    self:InnerStopMatching()
    self.seventeenModel:readSeventeenGame()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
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
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
    if self.isMatching then
        self.uiElemsBinder.matchingText.text = i18NStr.Casual_Game_Matching
    else
        self.uiElemsBinder.matchingText.text = i18NStr.Casual_Game_Seventeen_Steps_Button
    end
end

return M