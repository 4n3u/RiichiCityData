local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIListView = require "UIView/Common/UIListView"
local PlayerHead = require "UIView/Common/PlayerHead"
local UIViewBase = require "Modules/UIView/UIViewBase"

--#ECC769
--#FAFAFA

local TabColors = {
    [1] = Color.New(245 / 255 ,245 / 255,245 / 255),
    [2] = Color.New(177 / 255,177 / 255,177 / 255),
}

local RankColors = {
    Self = Color.New(236 / 255, 199 / 255, 105 / 255),
    Other = Color.New(250 / 255, 250 / 255, 250 / 255),
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.rankTabs = MultiToggleComp.new(self.uiElemsBinder.tabs, 1, TabColors, self.OnTabChange, self)
    self.rankListView = UIListView.new(self.uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.playerHead = PlayerHead.new(self.uiElemsBinder.playerHead, self.uiResLoaderCmptCache)

    self.rankData = {}
end

function M:OnTabChange(idx)
    local data = self.rankData[idx]
    if data then
        self.rankListView:UpdateListData(data, true)
        return
    end

    if idx == 1 then
        self.ovModel:ovGameRank()
    elseif idx == 2 then
        self.ovModel:ovGameRankAll()
    end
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


    local isTop3 = data.rank <= 3

    elemsBinder.rankIcon.gameObject:SetActive(isTop3)
    elemsBinder.rankText.gameObject:SetActive(not isTop3)

    if isTop3 then
        elemsBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("OVFlappyBirdRank", "center_neirong_" .. data.rank)
    else
        elemsBinder.rankText.text = data.rank
    end

    UIHelper.SetCommNameTagShow(elemsBinder.nickName, self.uiResLoaderCmptCache, data.nickname, data.userTag or 0, EnumDefine.NameTagLayoutType.Mid)

    elemsBinder.scoreText.text = data.score

    local color = data.userId == self.playerModel:GetUserID() and RankColors.Self or RankColors.Other
    for i, v in ipairs(elemsBinder.texts) do
        v.color = color
    end

    local isLast = #self.rankListView.list_data == index
    elemsBinder.line:SetActive(not isLast)
end

function M:OnShow(data)
    self:OnTabChange(1)

    local userBaseData = self.playerModel:GetHomeUserBaseData(4)
    self.playerHead:SetDataByUserBaseData(userBaseData)
    UIHelper.SetCommNameTagShow(self.uiElemsBinder.nickName, self.uiResLoaderCmptCache, userBaseData.nickname, userBaseData.userTag, EnumDefine.NameTagLayoutType.Mid)
    CommonHelper.GameFlowLog("activity_ov_cpm_game_rank_display")
end

function M:RefreshSelfInfo(data)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.scoreText.text = data.score
    uiElemsBinder.moreText.text = string.format(i18NStr.act_ov_game_text_outranked, data.beyondRatio)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.ovGameRank, self.OnOVGameRank)
    Event.AddSelfListener(self, NetEvt.ovGameRankAll, self.OnOVGameRankAll)
end

function M:OnClickClose()
    self:Close()
end

function M:OnOVGameRank(data)
    self:CacheRankData(1, data.friendList)
    self:RefreshSelfInfo(data)
end

function M:OnOVGameRankAll(data)
    self:CacheRankData(2, data)
end

function M:CacheRankData(idx, data)
    self.rankData[idx] = data
    if self.rankTabs:GetSelectIdx() == idx then
        self:OnTabChange(idx)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    CommonHelper.GameFlowLog("activity_ov_cpm_game_rank_close")
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.rankTabs:UpdateName({i18NStr.act_ov_game_btn_rank_friend, i18NStr.act_ov_game_btn_rank_global})
end

return M