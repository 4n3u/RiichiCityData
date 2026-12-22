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
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView.Common.UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"

local M = class(UIViewBase)
local tag_color = {
    [1] = Color.New(1, 1, 1, 1),
    [2] = Color.New(0.6901961, 0.6901961, 0.6901961, 1),
}
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRMiniGameRankingViewBinder
---@field closebuttonObj UnityEngine.GameObject
---@field scoreTitleTxt UnityEngine.UI.Text
---@field frameRTran UnityEngine.RectTransform
---@field avatarImg UnityEngine.UI.Image
---@field roleNameTxt UnityEngine.UI.Text
---@field timeTxt UnityEngine.UI.Text
---@field rankPercentTxt UnityEngine.UI.Text
---@field tipsTxt UnityEngine.UI.Text
---@field rankItemObj UnityEngine.GameObject
---@field list UnityEngine.UI.ListView
---@field titleTxt UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type DRMiniGameRankingViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type DRLinkageModel
    self.drModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)

end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.detailRankList = UIListView.new(self.uiElemsBinder.list, self.OnInitDetailRank, self.OnUpdateDetailRank, self)
    self.tab_list = MultiToggleComp.new(self.uiElemsBinder.toggles, 1, tag_color, self.OnSelectTab, self)
    self.curShowRankType = 1;

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.drModel:drGameRank();
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    self.uiElemsBinder.roleNameTxt.text = user_base_data.nickname
    local frame_id = user_base_data.profileFrameID;
    CommonHelper.SetAvatarFrame(frame_id,self.uiElemsBinder.frameRTran,nil,Vector3.New(1,1,1));
    self.uiElemsBinder.avatarImg.sprite = UIHelper.LoadHeadSimple(user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closebuttonObj, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.drGameRank, self.OnDrGameRank)
    Event.AddSelfListener(self, NetEvt.drGameRankAll, self.OnDrGameRankAll)
end

function M:OnDrGameRank()
    self:ShowRank();
end

function M:OnDrGameRankAll()
    self:ShowRank();
end

function M:ShowRank()
    local list = self.drModel.drGameRankData.friendList;
    if self.curShowRankType == 2 then
        list = self.drModel.drGameRankAllData;
    end
    self.detailRankList:UpdateListData(list,true);
    self.uiElemsBinder.timeTxt.text = self.drModel.drGameRankData.score;
    self.uiElemsBinder.tipsTxt.text = string.format(i18NStr.STAR_GAME_STAT,"<color=#eb439a>"..self.drModel.drGameRankData.beyondRatio .. "%</color>");
end

function M:OnSelectTab(idx)
    self.curShowRankType = idx;
    if self.curShowRankType == 2 and self.drModel.drGameRankAllData == nil then
        self.drModel:drGameRankAll();
    else
        self:ShowRank()
    end
end

function M:OnClickSimpleHead(go,item_info)
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userId,3);
end

function M:OnInitDetailRank(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickSimpleHead, item_info)
    return item_info
end

---@class DRMusicGameRankItemBinder
---@field bgImg UnityEngine.UI.Image
---@field sprecialRankImg UnityEngine.UI.Image
---@field rankTxt UnityEngine.UI.Text
---@field nickNameTxt UnityEngine.UI.Text
---@field scoreTxt UnityEngine.UI.Text

---@param data DRcommonGameRankItem
function M:OnUpdateDetailRank(item_info, data, data_idx)
    ---@type DRMusicGameRankItemBinder
    local elemsBinder = item_info.elemsBinder
    if data.rank <= 3 then
        elemsBinder.rankTxt.gameObject:SetActive(false)
        elemsBinder.sprecialRankImg.gameObject:SetActive(true)
        local rankRes = "rank_"..data.rank
        elemsBinder.sprecialRankImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameRank",rankRes)
        elemsBinder.sprecialRankImg:SetNativeSize()
        local rankBg = "center_ranking_bg_"..data.rank;
        if data.rank == 3 then
            rankBg = "center_ranking_bg_2";
        end
        elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRMiniGameRanking",rankBg)
    else
        elemsBinder.rankTxt.gameObject:SetActive(true)
        elemsBinder.sprecialRankImg.gameObject:SetActive(false)
        elemsBinder.rankTxt.text = data.rank;
        elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRMiniGameRanking","center_ranking_bg_3");
    end
    elemsBinder.scoreTxt.text = data.score;
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local userID = self.playerModel:GetUserID();
    if userID == data.userId then
        local user_base_data = self.playerModel:GetHomeUserBaseData(4)
        elemsBinder.nickNameTxt.text = user_base_data.nickname
        elemsBinder.nickNameTxt.color = Color.New(0.9215686,0.2627451,0.6039216,1)
        elemsBinder.scoreTxt.color = Color.New(0.9215686,0.2627451,0.6039216,1)
    else
        elemsBinder.nickNameTxt.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
        elemsBinder.nickNameTxt.color = Color.New(0.2941177,0.2941177,0.2941177,1)
        elemsBinder.scoreTxt.color = Color.New(0.2941177,0.2941177,0.2941177,1)
    end
end

function M:OnClickClose()
    self:Close();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.drModel.drGameRankData = nil;
    self.drModel.drGameRankAllData = nil;
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
