local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIListView = require "UIView/Common/UIListView"
local PlayerHead = require "UIView/Common/PlayerHead"

local GameTypeConf = {
    [1] = {
        gameType = EnumDefine.GamePlayType.AK2P,
        gameTypeLan = "act_ak_2p_match",
    },
    [2] = {
        gameType = EnumDefine.GamePlayType.Friend,
        gameTypeLan = "act_ak_2p_friend",
    },
}

local TabClolors = {
    Color.New(239/255, 234/255, 224/255, 1),
    Color.New(177/255, 177/255, 177/255, 1),
}

local RankItemBgConf = {
    [1] = "center_ranking_1_list_1",
    [2] = "center_ranking_2_list_2",
    [3] = "center_ranking_2_list_2",
    [4] = "center_ranking_4_list_3",
}

local RankIconConf = {
    [1] = "common_ranking_1",
    [2] = "common_ranking_2",
    [3] = "common_ranking_3",
}

local RankItemColors = {
    Other = Color.New(57/255, 36/255, 31/255, 1),
    Self = Color.New(163/255, 64/255, 79/255, 1),
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.rankTabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, TabClolors, self.OnTabChange, self)
    self.rankListView = UIListView.new(uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.playerHead = PlayerHead.new(uiElemsBinder.playerHead, self.uiResLoaderCmptCache)

    self.rankInfoCache = {}
    self.playerInfoCache = {}

    self.curGameTypeIndex = nil

    self.curGameType = nil
    self.curRankGameType = nil
    self.curGameTag = nil
end

function M:OnTabChange(index)
    self:RefreshInfo()
end

function M:OnInitRankItem(itemGo)
    local itemInfo = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    itemInfo.elemsBinder = elemsBinder
    itemInfo.itemGo = itemGo

    UITools.AddSelfClickHandleSafe(self, itemGo, self.OnRankItemClick, itemInfo)

    return itemInfo
end

function M:OnRankItemClick(go, itemInfo)
    local data = itemInfo.data
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
end

function M:OnUpdateRankItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local bgImgName = RankItemBgConf[data.rank] or RankItemBgConf[#RankItemBgConf]
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AK2PRank", bgImgName)

    local rankIconName = RankIconConf[data.rank]
    elemsBinder.rankIcon.gameObject:SetActive(rankIconName ~= nil)
    elemsBinder.rankText.gameObject:SetActive(rankIconName == nil)
    if rankIconName then
        elemsBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonPopup, rankIconName)
    else
        elemsBinder.rankText.text = data.rank
    end

    UIHelper.SetCommNameTagShow(elemsBinder.nickName, self.uiResLoaderCmptCache, data.nickname, data.userTag or 0, EnumDefine.NameTagLayoutType.Mid)

    elemsBinder.attackCntText.text = data.attackTimes
    elemsBinder.guardCntText.text = data.defenseTimes
    elemsBinder.scoreText.text = data.score

    local color = data.userId == self.playerModel:GetUserID() and RankItemColors.Self or RankItemColors.Other
    for i, v in ipairs(elemsBinder.texts) do
        v.color = color
    end
end

function M:OnShow(data)
    self:GameTypeSwitch(1)
    self:RefreshInfo()

    local userBaseData = self.playerModel:GetHomeUserBaseData(4)
    self.playerHead:SetDataByUserBaseData(userBaseData)
    UIHelper.SetCommNameTagShow(self.uiElemsBinder.nickName, self.uiResLoaderCmptCache, userBaseData.nickname, userBaseData.userTag, EnumDefine.NameTagLayoutType.Mid)
end

function M:GameTypeSwitch(index, isRefreshInfo)
    if index > #GameTypeConf then
        index = 1
    end
    self.curGameTypeIndex = index
    local conf = GameTypeConf[index]
    self.uiElemsBinder.gameTypeText.text = i18NStr[conf.gameTypeLan]

    if isRefreshInfo then
        self:RefreshInfo()
    end
end

function M:RefreshInfo()
    local conf = GameTypeConf[self.curGameTypeIndex]
    local gameType = conf.gameType
    local gameTag = self.rankTabs:GetSelectIdx()

    local playerInfo = self:GetPlayerInfo(gameType)
    if not playerInfo then
        self.ak2pModel:akGameUserTotalInfo(gameType)
    else
        self:RefreshPlayerInfo(gameType)
    end

    local rankInfo = self:GetRankInfo(gameType, gameTag)
    if not rankInfo then
        self.ak2pModel:akGameRank(gameType, gameTag)
    else
        self:RefreshRank(gameType, gameTag)
    end
end

function M:RefreshPlayerInfo(gameType)
    if self.curGameType == gameType then
        return
    end

    self.curGameType = gameType
    local playerInfo = self:GetPlayerInfo(gameType)

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.attackRatioText.text = string.format(i18NStr.act_ak_2p_stats_myself, playerInfo.attackTimes, self:FixRatioValue(playerInfo.attackWinRatio))
    uiElemsBinder.guardRatioText.text = string.format(i18NStr.act_ak_2p_stats_myself, playerInfo.defenseTimes, self:FixRatioValue(playerInfo.defenseWinRatio))

    uiElemsBinder.winTimeText.text = playerInfo.winTimes
    uiElemsBinder.maxPointText.text = playerInfo.maxPoints
    uiElemsBinder.guessSuccessText.text = playerInfo.guessSuccessTimes

    uiElemsBinder.winTimeBeyondText.text = string.format(i18NStr.act_ak_2p_over, self:FixRatioValue(playerInfo.winTimesBeyondRatio))
    uiElemsBinder.maxPointBeyondText.text = string.format(i18NStr.act_ak_2p_over, self:FixRatioValue(playerInfo.maxPointsBeyondRatio))
    uiElemsBinder.guessSuccessBeyondText.text = string.format(i18NStr.act_ak_2p_over, self:FixRatioValue(playerInfo.guessSuccessBeyondRatio))
end

function M:FixRatioValue(value)
    if value > 0 and value < 1 then
        value = 1
    else
        value = math.floor(value)
    end
    return value
end

function M:RefreshRank(gameType, gameTag)
    if self.curRankGameType == gameType and self.curGameTag == gameTag then
        return
    end

    self.curRankGameType = gameType
    self.curGameTag = gameTag
    local rankInfo = self:GetRankInfo(gameType, gameTag)
    self.rankListView:UpdateListData(rankInfo)
end

function M:GetRankInfo(gameType, rankTag)
    return self.rankInfoCache[gameType] and self.rankInfoCache[gameType][rankTag]
end

function M:GetPlayerInfo(gameType)
    return self.playerInfoCache[gameType]
end

function M:CacheRankInfo(gameType, rankTag, rankInfo)
    if not self.rankInfoCache[gameType] then
        self.rankInfoCache[gameType] = {}
    end
    self.rankInfoCache[gameType][rankTag] = rankInfo

    local conf = GameTypeConf[self.curGameTypeIndex]
    if conf.gameType == gameType and self.rankTabs:GetSelectIdx() == rankTag then
        self:RefreshRank(gameType, rankTag)
    end
end

function M:CachePlayerInfo(gameType, playerInfo)
    self.playerInfoCache[gameType] = playerInfo

    local conf = GameTypeConf[self.curGameTypeIndex]
    if conf.gameType == gameType then
        self:RefreshPlayerInfo(gameType)
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.gameTypeSwitchBtn, self.OnGameTypeSwitchBtnClick)

    Event.AddSelfListener(self, NetEvt.akGameUserTotalInfo, self.OnAKGameUserTotalInfo)
    Event.AddSelfListener(self, NetEvt.akGameRank, self.OnAKGameRank)
end

function M:OnClickClose()
    self:Close()
end

function M:OnGameTypeSwitchBtnClick()
    self:GameTypeSwitch(self.curGameTypeIndex + 1, true)
end

function M:OnAKGameUserTotalInfo(data, reqData)
    self:CachePlayerInfo(reqData.gameplay, data)
end

function M:OnAKGameRank(data, reqData)
    self:CacheRankInfo(reqData.gameplay, reqData.rankTag, data)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.rankTabs:UpdateName({i18NStr.act_ak_2p_stats_1, i18NStr.act_ak_2p_stats_2, i18NStr.act_ak_2p_stats_3})
end

return M