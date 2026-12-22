--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(58/255, 58/255, 58/255, 1),
    Color.New(180/255, 180/255, 180/255, 1),
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    self.rank_view = UIListView.new(uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.rank_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.my_user_id = self.playerModel:GetUserID()
    self.select_tab_idx = 1
    self.get_friend_flag = false
    self.get_server_flag = false
end

function M:OnShow(activity_id)
    self:RefreshbaseInfo()
    self:OnTabChange(1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.anniversary3GameRank, self.OnAnniversary3GameRank)
    Event.AddSelfListener(self, NetEvt.anniversary3GameRankAll, self.OnAnniversary3GameRankAll)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnTabChange(idx,pre_idx)
    self.select_tab_idx = idx
    if idx == 1 then
        if self.get_friend_flag then
            self.rank_view:UpdateListData(self.friendListData)
        else
            self.dreamFoxModel:anniversary3GameRank()
            self.get_friend_flag = true
        end
    else
        if self.get_server_flag then
            self.rank_view:UpdateListData(self.allRankListData)
        else
            self.dreamFoxModel:anniversary3GameRankAll()
            self.get_server_flag = true
        end
    end
end
---------------------------------------------------------------------

function M:RefreshbaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local skin_id = self.playerModel:GetUseSkinID()
    local role_id = self.playerModel:GetCurRoleID()
    local model = self.playerModel:GetUseModel()
    local nick_name = self.playerModel:GetNickName()
    local frame_id = user_base_data.profileFrameID
    uiElemsBinder.head.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
    local playerName = nick_name or ""
    UIHelper.SetCommNameTagShow(uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Mid)
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.avatar.transform)
end

function M:OnAnniversary3GameRank(data,req_data)
    
    local game_rank_data = self.dreamFoxModel:GetFriendRankData()
    if game_rank_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.score.text = game_rank_data.score
    uiElemsBinder.rank.text = string.format(i18NStr.activity_3anniv_game_tip_008,game_rank_data.beyondRatio)
    self.friendListData = game_rank_data.friendList
    self.rank_view:UpdateListData(game_rank_data.friendList)
end

function M:OnAnniversary3GameRankAll(data,req_data)

    local server_rank_data = self.dreamFoxModel:GetServerRankData()
    if server_rank_data == nil then
        return
    end
    self.allRankListData = server_rank_data
    self.rank_view:UpdateListData(server_rank_data)
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local color_format = "%s"
    if data.userId == self.my_user_id then
        color_format = "<color=#ffd086>%s</color>"
    end
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,data)
    local playerName = string.format(color_format,show_nick_name)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Mid)
    elemsBinder.score.text = string.format(color_format,data.score) 
    elemsBinder.icon1:SetActive(data.rank == 1)
    elemsBinder.icon2:SetActive(data.rank == 2)
    elemsBinder.icon3:SetActive(data.rank == 3)
    local rank = data.rank >= 4 and data.rank or ""
    elemsBinder.rankTxt.text = string.format(color_format,rank)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.sg_activity_text_rank
    uiElemsBinder.nameScoreTxt.text = i18NStr.sg_activity_text_my_score
    self.rank_tabs:UpdateName({i18NStr.activity_3anniv_game_btn_001,i18NStr.activity_3anniv_game_btn_002})
end

return M
