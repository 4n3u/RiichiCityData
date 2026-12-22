--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/6/12 19:52:28
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
---@type UIViewBase
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type RankWeekYimanModel
    self.rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
    self.itemListBinder = {}
    for i,item in pairs(self.uiElemsBinder.likeList)do
        self.itemListBinder[i] = CommonHelper.GetUIElemBinder(item)
    end
end

---@param likeInfoList RankYiManLikeInfo[] 点赞详细
function M:OnShow(likeInfoList,videoId,listIndex)
    --self.timerTable = TimerTable.new()
    self.likeInfoList = likeInfoList
    self.videoId = videoId
    self.listIndex = listIndex
    self:UpdataListItems(likeInfoList)
    self:ForceRefreshLayer()
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.rankYiManLike, self.UpdataItemView)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    for index,binder in pairs(self.itemListBinder)do
        UITools.AddSelfClickHandle(self, binder.likeBtn, self.OnClickLikeImg,index)
    end
end

function M:OnClickLikeImg(go,index)
    local rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    local data = self.likeInfoList[index]
    local isCancelLiked
    if rankYiManInfo.likeContentID == data.contentID then
        isCancelLiked = true
    else
        isCancelLiked = false
    end
    self.curIndex = index
    self.rankWeekYimanModel:rankYiManLike(self.videoId,data.contentID,isCancelLiked,self.listIndex)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    for i,binder in pairs(self.itemListBinder)do
        Event.RemoveSelfListener(binder)
    end
end

function M:UpdataItemView(req_data)
    if req_data.cancel then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_LIKE_CANCEL)
    else
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_LIKE_SUCCESS)
        Event.Brocast(InternalEvt.playLikeEff,req_data.id)
    end
    self.rankWeekYimanModel:ChangeCurVideoLikeData(req_data.cancel,req_data.listIndex,self.curIndex)
    local infoList = self.rankWeekYimanModel:GetInfoListData()
    self.likeInfoList = infoList[self.listIndex].likeInfoList
    self:UpdataListItems(self.likeInfoList)
    self:Close()
end

---@param likeInfoList RankYiManLikeInfo[] 点赞详细
function M:UpdataListItems(likeInfoList)
    local rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    for i,likeInfo in pairs(likeInfoList)do
        local uiElemsBinder = self.itemListBinder[i]
        local likeContentData = self.rankWeekYimanModel:GetLikeContentData(likeInfo.contentID)
        uiElemsBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", likeContentData.emjImg)
        uiElemsBinder.roleNameImg.sprite = LocalizationUtil.GetLanSprite(likeContentData.titleImg, "LeaderBoardWeekRank", self.uiResLoaderCmptCache)
        uiElemsBinder.roleLikeDesText.text = i18NStr[likeContentData.likeDes]
        uiElemsBinder.roleImg:SetNativeSize()
        uiElemsBinder.roleNameImg:SetNativeSize()
        uiElemsBinder.likeNum.text = likeInfo.likeCnt
        uiElemsBinder.likeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", rankYiManInfo.likeContentID == likeInfo.contentID and "rankings_yiman_icon_dianzan5" or "rankings_yiman_icon_dianzan6")
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()
end

return M
