--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView.Common.UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGameRankViewBinder
---@field closeObj UnityEngine.GameObject
---@field totalInfoTxt UnityEngine.UI.Text
---@field scoreTitleTxt UnityEngine.UI.Text
---@field avatarImg UnityEngine.UI.Image
---@field frameRTran UnityEngine.RectTransform
---@field nickNameTxt UnityEngine.UI.Text
---@field scoreTxt UnityEngine.UI.Text
---@field musicNameTxt UnityEngine.UI.Text
---@field list UnityEngine.UI.ListView
function M:OnBindVariable()
    ---@type MusicGameRankViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.detailRankList = UIListView.new(self.uiElemsBinder.list, self.OnInitDetailRank, self.OnUpdateDetailRank, self)
    self.tab_list = MultiToggleComp.new(self.uiElemsBinder.toggles, 1, nil, self.OnSelectTab, self)
    ---@type MusicGameModel
    self.MusicModel =  GameModules.ModelMgr:GetModel(EModelType.MusicGameModel)
    self.curShowRankType = 1;

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    --local user_base_data = playerModel:GetHomeUserBaseData(4)
    --elemsBinder.nickName.text = user_base_data.nickname
    --local frame_id = user_base_data.profileFrameID;
    --CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.6,0.6,0.6));
    --elemsBinder.avator.sprite = UIHelper.LoadHeadSimple(user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
end

function M:ShowRank()
    local list = self.MusicModel.musicRankInfo[self.musicID][self.model].friendList;
    if self.curShowRankType == 2 then
        list = self.MusicModel.allServerMusicRankInfo[self.musicID][self.model];
    end
    self.detailRankList:UpdateListData(list);
    self.uiElemsBinder.scoreTxt.text = self.MusicModel.musicRankInfo[self.musicID][self.model].score;
    self.uiElemsBinder.totalInfoTxt.text = string.format(i18NStr.STAR_GAME_STAT,"<color=#eb439a>"..self.MusicModel.musicRankInfo[self.musicID][self.model].beyondRatio .. "%</color>");
    local models ={i18NStr.act_2naaiv_mg_btn_easy,i18NStr.act_2naaiv_mg_btn_hard};
    self.uiElemsBinder.musicNameTxt.text = i18NStr["act_2anniv_mg_song_name_"..self.musicID].."-"..models[self.model];
end

function M:OnSelectTab(idx)
    self.curShowRankType = idx;
    if self.curShowRankType == 2 and (self.MusicModel.allServerMusicRankInfo[self.musicID] == nil or self.MusicModel.allServerMusicRankInfo[self.musicID][self.model] ==nil)then
        self.MusicModel:musicGameRankAll(self.musicID,self.model);
    else
        self:ShowRank()
    end
end

function M:OnClickSimpleHead(go,item_info)
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,3);
end

function M:OnInitDetailRank(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickSimpleHead, item_info)
    return item_info
end

---@class MusicGameRankItemBinder
---@field bgImg UnityEngine.UI.Image
---@field sprecialRankImg UnityEngine.UI.Image
---@field rankTxt UnityEngine.UI.Text
---@field nickNameTxt UnityEngine.UI.Text
---@field scoreTxt UnityEngine.UI.Text

---@param data musicGameRankItem
function M:OnUpdateDetailRank(item_info, data, data_idx)
    ---@type MusicGameRankItemBinder
    local elemsBinder = item_info.elemsBinder
    if data.rank <= 3 then
        elemsBinder.rankTxt.gameObject:SetActive(false)
        elemsBinder.sprecialRankImg.gameObject:SetActive(true)
        local rankRes = "rank_"..data.rank
        elemsBinder.sprecialRankImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameRank",rankRes)
        elemsBinder.sprecialRankImg:SetNativeSize()
        elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameRank","Bg_"..data.rank)
    else
        elemsBinder.rankTxt.gameObject:SetActive(true)
        elemsBinder.sprecialRankImg.gameObject:SetActive(false)
        elemsBinder.rankTxt.text = data.rank;
        elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameRank","Bg_3");
    end
    elemsBinder.scoreTxt.text = data.score;
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local userID = self.playerModel:GetUserID();
    if userID == data.userID then
        local user_base_data = self.playerModel:GetHomeUserBaseData(4)
        elemsBinder.nickNameTxt.text = user_base_data.nickname
        elemsBinder.nickNameTxt.color = Color.New(0.9215686,0.2627451,0.6039216,1)
        elemsBinder.scoreTxt.color = Color.New(0.9215686,0.2627451,0.6039216,1)
    else
        elemsBinder.nickNameTxt.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
        elemsBinder.nickNameTxt.color = Color.New(0.1411765,0.1372549,0.2470588,1)
        elemsBinder.scoreTxt.color = Color.New(0.1411765,0.1372549,0.2470588,1)
    end
end

function M:OnMusicGameRank()
    self:ShowRank();
end

function M:OnShow(musicID,mode)
    self.musicID = musicID;
    self.model = mode;
    self.curShowRankType = 1;
    --self.timerTable = TimerTable.new()
    self.MusicModel:musicGameRank(self.musicID,self.model);
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    self.uiElemsBinder.nickNameTxt.text = user_base_data.nickname
    local frame_id = user_base_data.profileFrameID;
    CommonHelper.SetAvatarFrame(frame_id,self.uiElemsBinder.frameRTran,nil,Vector3.New(1,1,1));
    self.uiElemsBinder.avatarImg.sprite = UIHelper.LoadHeadSimple(user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.musicGameRank, self.OnMusicGameRank)
    Event.AddSelfListener(self, NetEvt.musicGameRankAll, self.OnMusicGameRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self.MusicModel:ClearRank();
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()
end

return M
