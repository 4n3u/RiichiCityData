--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIListView = require "UIView/Common/UIListView";
local UIViewBase = require "Modules/UIView/UIViewBase"
local modeRes = {"EASY","NORMAL","HARD"}
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MuseDashRankViewBinder
---@field listView UnityEngine.UI.ListView
---@field closeButton UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field empty__1_ UnityEngine.GameObject
---@field selfPlayer UnityEngine.GameObject
---@field emptyDesc UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type MuseDashRankViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type MuseDashModel
    self.museDashModel = GameModules.ModelMgr:GetModel(EModelType.MuseDashModel)
    self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitRankItem, self.OnUpdateRankItem, self);
    self.selfBinderPlayer =  CommonHelper.GetUIElemBinder(self.uiElemsBinder.selfPlayer);
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(musicId,mode)
    self.musicId = musicId;
    self.mode = mode;
    self.uiElemsBinder.selfPlayer:SetActive(false)
    if self.museDashModel:GetRanks(musicId,mode) then
        self:OnShowDalGameMusicRankAll();
    else
        self.museDashModel:DalGameMusicRankAll(musicId,mode);
    end
    self.uiElemsBinder.title.text =string.format(i18NStr.act_dal_event_mg_rank_title,i18NStr["act_dal_event_mg_song_name_"..self.musicId],modeRes[self.mode])
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.dalGameMusicRankAll, self.OnShowDalGameMusicRankAll)
end

function M:OnClickClose()
    self:Close();
end

function M:OnShowDalGameMusicRankAll()
    local list = self.museDashModel:GetRanks(self.musicId,self.mode)
    self.listView:UpdateListData(list.items)
    self:ShowSelfInfo();
    self.uiElemsBinder.empty:SetActive(#list.items == 0);
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    --  print("OnInitRankItem");
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemInfo, item_info)
    return item_info
end

function M:OnClickItemInfo(go,item_info)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    if item_info.data.userID == userID then
        --return;
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4,nil);
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    ---@type commonGameRankItemV2
    local selfRank = data;
    local elemsBinder = item_info.elemsBinder
    if selfRank.rank > 0 then
        if selfRank.rank <= 3 then
            elemsBinder.specialRankObj:SetActive(true);
            elemsBinder.rankObj:SetActive(false);
            elemsBinder.realRank:SetActive(false);
            elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashRank", "rank_"..selfRank.rank);
            elemsBinder.specialRank:SetNativeSize();
        else
            elemsBinder.specialRankObj:SetActive(false);
            elemsBinder.realRank:SetActive(true);
            elemsBinder.rankObj:SetActive(false);
            elemsBinder.realRank_txt.text = selfRank.rank;
        end
    else--未上榜
        elemsBinder.specialRankObj:SetActive(false);
        elemsBinder.realRank:SetActive(false);
        elemsBinder.rankObj:SetActive(true);
        elemsBinder.rank.text = i18NStr.RANK_UNRANKING;
    end
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    if selfRank.userID == userID then
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashRank", "rank_myself");
        --elemsBinder.self:SetActive(true);
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local user_base_data = playerModel:GetHomeUserBaseData(4)
        elemsBinder.name_txt.text = csharp.Util.GetLimitText(elemsBinder.name_txt,user_base_data.nickname,321, "...")
        local frame_id = user_base_data.profileFrameID;
        CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
        elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
    else
        local bgRes = "rank_frame_normal"
        if selfRank.rank <= 3 then
            bgRes = "rank_frame_"..selfRank.rank;
        end
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashRank", bgRes)
        local show_nick_name = selfRank.nickName;--CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,selfRank)
        elemsBinder.name_txt.text = csharp.Util.GetLimitText(elemsBinder.name_txt,show_nick_name,321, "...")
        elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(selfRank.headId, selfRank.roleId, selfRank.skinId,selfRank.model, self.uiResLoaderCmptCache);
        local frame_id = selfRank.frameId;
        CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
    end
    CommonHelper.LoadTitle(elemsBinder.title, selfRank.titleId, self.uiResLoaderCmptCache)
    elemsBinder.rVal.text = selfRank.score;
    --print("selfRank.achievement ",selfRank.achievement);
    if selfRank.achievement > 0 then
        elemsBinder.playLv.gameObject:SetActive(true)
        elemsBinder.playLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashResult", self.museDashModel:GetConfigByPlayLv(selfRank.achievement))
        elemsBinder.playLv:SetNativeSize();
    else
        elemsBinder.playLv.gameObject:SetActive(false)
    end

    local config = self.museDashModel:GetConfigByRating(selfRank.rating+1);
    elemsBinder.resultLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashRank", "center_item1_icon_score_"..config.res)
    elemsBinder.resultLv:SetNativeSize();
end

function M:ShowSelfInfo()
    self.uiElemsBinder.selfPlayer:SetActive(true)
    ---@type commonGameRankItemV2
    local selfRank = self.museDashModel:GetRanks(self.musicId,self.mode).selfItem;
    local elemsBinder = self.selfBinderPlayer;
    if selfRank.rank > 0 then
        if selfRank.rank <= 3 then
            elemsBinder.specialRankObj:SetActive(true);
            elemsBinder.rankObj:SetActive(false);
            elemsBinder.realRank:SetActive(false);
            elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashRank", "rank_"..selfRank.rank);
            elemsBinder.specialRank:SetNativeSize();
        else
            elemsBinder.specialRankObj:SetActive(false);
            elemsBinder.rankObj:SetActive(false);
            elemsBinder.realRank:SetActive(true);
            elemsBinder.realRank_txt.text = selfRank.rank;
        end
        elemsBinder.playLv.gameObject:SetActive(true);
        elemsBinder.resultLv.gameObject:SetActive(true);
        if selfRank.achievement > 0 then
            elemsBinder.playLv.gameObject:SetActive(true);
            elemsBinder.playLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashResult", self.museDashModel:GetConfigByPlayLv(selfRank.achievement))
            elemsBinder.playLv:SetNativeSize();
        else
            elemsBinder.playLv.gameObject:SetActive(false);
        end
        local config = self.museDashModel:GetConfigByRating(selfRank.rating+1);
        elemsBinder.resultLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashRank", "center_item1_icon_score_"..config.res)
        elemsBinder.resultLv:SetNativeSize();
    else--未上榜
        elemsBinder.specialRankObj:SetActive(false);
        elemsBinder.realRank:SetActive(false);
        elemsBinder.playLv.gameObject:SetActive(false);
        elemsBinder.resultLv.gameObject:SetActive(false);
        elemsBinder.rankObj:SetActive(true);
        elemsBinder.rank.text = i18NStr.RANK_UNRANKING;
    end

    local show_nick_name = selfRank.nickName;
    elemsBinder.name_txt.text = csharp.Util.GetLimitText(elemsBinder.name_txt,show_nick_name,321, "...")
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(selfRank.headId, selfRank.roleId, selfRank.skinId,selfRank.model, self.uiResLoaderCmptCache);
    local frame_id = selfRank.frameId;
    CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
    CommonHelper.LoadTitle(elemsBinder.title, selfRank.titleId, self.uiResLoaderCmptCache)
    elemsBinder.rVal.text = selfRank.score;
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
