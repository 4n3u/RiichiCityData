local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AKBattleModel
    self.akBattleModel = GameModules.ModelMgr:GetModel(EModelType.AKBattleModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.rankListView = UIListView.new(self.uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.selfRankItem = CommonHelper.GetUIElemBinder(self.uiElemsBinder.selfRankItem)

    self.rankInfoCache = {}
    self.curTeam = nil
    self.activityInfo = nil
end

function M:OnInitRankItem(itemGo)
    local itemInfo = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    itemInfo.elemsBinder = elemsBinder

    UITools.AddSelfClickHandleSafe(self, itemGo, self.OnRankItemClick, itemInfo)

    return itemInfo
end

function M:OnRankItemClick(go, itemInfo)
    local data = itemInfo.data
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID)
end

function M:OnUpdateRankItem(itemInfo, data, index)
    local bgIndex = index % 2 == 0 and 1 or 2
    itemInfo.elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AKBattleRanking", "RankItemBg" .. bgIndex)
    self:InnerUpdateRankItem(itemInfo.elemsBinder, data)
end

function M:InnerUpdateRankItem(elemsBinder, data)
    elemsBinder.specialRank.gameObject:SetActive(data.rank > 0 and data.rank <= 3)
    elemsBinder.rankText.gameObject:SetActive(data.rank <= 0 or data.rank > 3)
    if data.rank > 100 and data.beyondRatio then
        elemsBinder.rankText.text = string.format(i18NStr.ACTIVITY_RIVALRY_REWARD_RANK_2, data.beyondRatio)
    elseif data.rank == 0 then
        elemsBinder.rankText.text = i18NStr.RANK_UNRANKING
    elseif data.rank <= 3 then
        elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank" .. data.rank)
        elemsBinder.specialRank:SetNativeSize()
    else
        elemsBinder.rankText.text = data.rank
    end

    elemsBinder.avatar.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId, data.model, self.uiResLoaderCmptCache)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache, data.nickName, data.userTag, EnumDefine.NameTagLayoutType.Left)
    elemsBinder.ptText.text = self:GetScore(data.score)
end

function M:GetScore(score)
    local scoreStr = tostring(score)
    if #scoreStr > 7 then
        return scoreStr:sub(1, -4) .. "K"
    else
        return scoreStr
    end
end

function M:OnShow()
    self.activityInfo = self.akBattleModel:GetActivityInfo()
    self:SwitchTeam(self.activityInfo.team)
end

function M:SwitchTeam(team)
    local uiElemsBinder = self.uiElemsBinder
    self.curTeam = team

    if self.rankInfoCache[team] then
        self:UpdateRankInfo()
    else
        self.akBattleModel:eastWestBattleRank(team)
    end

    local isEast = self.curTeam == EnumDefine.EastWestBattleTeam.East
    uiElemsBinder.redNameImg:SetActive(isEast)
    uiElemsBinder.blueNameImg:SetActive(not isEast)
    uiElemsBinder.eastRoot:SetActive(isEast)
    uiElemsBinder.westRoot:SetActive(not isEast)
end

function M:UpdateRankInfo()
    local uiElemsBinder = self.uiElemsBinder

    local rankInfo = self.rankInfoCache[self.curTeam]

    uiElemsBinder.ptText.text = self:GetScore(rankInfo.teamScore) .. " PT"
    self.rankListView:UpdateListData(rankInfo.rankList)

    local isSelf = self.curTeam == self.activityInfo.team
    local isEmpty = #rankInfo.rankList <= 0
    local isShowSelf = isSelf and not isEmpty
    uiElemsBinder.selfRankItem:SetActive(isShowSelf)
    uiElemsBinder.empty:SetActive(isEmpty)

    local listViewHeight = isShowSelf and 655 or 824
    uiElemsBinder.rankListView.transform.sizeDelta = Vector2.New(928, listViewHeight)

    if isShowSelf then
        local playerData = self.playerModel:GetMyUserBaseData()
        local selfRankData = {
            nickName = playerData.nickname,
            userId = playerData.userID,
            userTag = playerData.userTag,
            rank = rankInfo.rank,
            score = rankInfo.score,
            beyondRatio = rankInfo.beyondRatio,
            roleId = playerData.roleID,
            skinId = playerData.skinID,
            model = playerData.model
        }
        self:InnerUpdateRankItem(self.selfRankItem, selfRankData)
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.homeButton, self.OnHomeButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.switchButton, self.OnSwitchButtonClick)

    Event.AddSelfListener(self, NetEvt.eastWestBattleRank, self.OnEastWestBattleRank)
end

function M:OnClickClose()
    self:Close()
end

function M:OnHomeButtonClick()
    self.akBattleModel:CloseAllPanel()
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.AKBattleRule)
end

function M:OnSwitchButtonClick()
    self.uiElemsBinder.rootAnimator:Play("AKBattleRankingPanel_Switch", 0, 0)
    self:SwitchTeam(self.curTeam == EnumDefine.EastWestBattleTeam.East and EnumDefine.EastWestBattleTeam.West or EnumDefine.EastWestBattleTeam.East)
end

function M:OnEastWestBattleRank(data, reqData)
    self.rankInfoCache[reqData.team] = data
    if self.curTeam == reqData.team then
        self:UpdateRankInfo()
    end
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
end

return M