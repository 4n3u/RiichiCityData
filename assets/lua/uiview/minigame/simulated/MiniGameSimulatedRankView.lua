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
    Color.New(255/255, 237/255, 125/255, 1),
    Color.New(254/255, 249/255, 254/255, 1),
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.friend_rank_view = UIListView.new(uiElemsBinder.rankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.server_rank_view = UIListView.new(uiElemsBinder.serverRankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.rank_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.my_user_id = self.playerModel:GetUserID()
    self.is_req_server = false
end

function M:OnShow()
    self:RefreshbaseInfo()
    self:OnGameSimsRank()
    self:OnGameSimsRankAll()
    self.simulatedModel:gameSimsRank()
    self:OnTabChange(1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.gameSimsRank, self.OnGameSimsRank)
    Event.AddSelfListener(self, InternalEvt.gameSimsRankAll, self.OnGameSimsRankAll)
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
    self.uiElemsBinder.animator:Play("MiniGameSimulatedRankPanel_close")
    self:DelayClose(0.2)
end

function M:OnTabChange(idx,pre_idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.friendNode:SetActive(idx == 1)
    uiElemsBinder.serverNode:SetActive(idx == 2)
    if idx == 2 then
        if self.is_req_server == false then
            self.simulatedModel:gameSimsRankAll()
            self.is_req_server = true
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
    uiElemsBinder.myName.text = nick_name or ""
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.avatar.transform)
end

function M:OnGameSimsRank(data,req_data)
    local rank_data = self.simulatedModel:GetFriendRankData()
    if rank_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local radio = string.format("<color=#d15c7a>%s</color>",rank_data.beyondRatio.."%")
    uiElemsBinder.exceedTxt.text = string.format(i18NStr.act_xmas2023_game_tip_002,radio)
    uiElemsBinder.score.text = rank_data.score
    local uiElemsBinder = self.uiElemsBinder
    self.friend_rank_view:UpdateListData(rank_data.friendList)
    uiElemsBinder.emptyNode:SetActive(#rank_data.friendList <= 0 )
end

function M:OnGameSimsRankAll(data,req_data)
    local server_rank_data = self.simulatedModel:GetServerRankData()
    if server_rank_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    self.server_rank_view:UpdateListData(server_rank_data)
    uiElemsBinder.serverEmptyNode:SetActive(#server_rank_data <= 0 )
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
        color_format = "<color=#dd4b82>%s</color>"
    end
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,data)
    elemsBinder.name.text = string.format(color_format,show_nick_name) 
    elemsBinder.score.text = data.score
    elemsBinder.icon1:SetActive(data.rank == 1)
    elemsBinder.icon2:SetActive(data.rank == 2)
    elemsBinder.icon3:SetActive(data.rank == 3)
    elemsBinder.bg1:SetActive(data.rank == 1)
    elemsBinder.bg2:SetActive(data.rank == 2 or data.rank == 3)
    elemsBinder.bg3:SetActive(data.rank >= 4)
    local rank = data.rank >= 4 and data.rank or ""
    elemsBinder.rankNum.text = string.format(color_format,rank)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.myTitle.text = i18NStr.act_xmas2023_game_title_002
    uiElemsBinder.title.text = i18NStr.act_xmas2023_game_rank_title
    uiElemsBinder.emptyTxt.text = i18NStr.RANK_EMPTY
    uiElemsBinder.svrEmptyTxt.text = i18NStr.RANK_EMPTY
    self.rank_tabs:UpdateName({i18NStr.act_xmas2023_game_title_003,i18NStr.act_xmas2023_game_title_004})
end

return M
