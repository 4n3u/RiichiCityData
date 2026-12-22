
local M           = class()
local UIListView  = require "UIView/Common/UIListView"

local ClubAction = {
    Invite       = 1,   -- 邀请玩家入团（targetId=被邀请玩家）
    Kick         = 2,   -- 请离社员（targetId=被请离成员）
    Transfer     = 3,   -- 转让社长（targetId=新社长）
    Quit         = 4,   -- 退出社团
    Disband      = 5,   -- 解散社团
    AcceptInvite = 6,   -- 接受社团邀请（clubId=目标社团）
    RejectInvite = 7,   -- 拒绝社团邀请（clubId=目标社团）
    Apply        = 8,   -- 申请加入/自由加入（clubId=目标社团）
    AgreeApply   = 9,   -- 处理入团申请-同意（targetId=申请人）
    RejectApply  = 10,  -- 处理入团申请-拒绝（targetId=申请人）
    Recruit      = 11,  -- 成员招募；直接入团
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.list_view            = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.list_view = UIListView.new(elemsBinder.listView, self.OnInitClubItem, self.OnUpdateClubItem, self)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    Event.AddSelfListener(self, NetEvt.clubAction, self.OnClubAction)
    Event.AddSelfListener(self, NetEvt.clubMatchSearch, self.OnClubMatchSearch)
end

function M:InitData()

    self.clubModel:clubMatchSearch()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
end


function M:OnInitClubItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.inviteBtn, self.OnClickInvite, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.head.gameObject, self.OnClickHead, item_info)
    return item_info
end

function M:OnUpdateClubItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = data.nickname
    elemsBinder.inviteTxt.text = i18NStr.Club_Manage_Invite
    elemsBinder.aldTxt.text = i18NStr.Club_Manage_Invite_Finsh

    elemsBinder.rank4Txt.text =  i18NStr.Club_Member_List_3
    elemsBinder.rank3Txt.text =  i18NStr.Club_Member_List_4
    elemsBinder.rankTaiTxt.text =  i18NStr.Club_Member_List_5

    UIHelper.LoadRankedIcon(elemsBinder.icon4,data.fourLevel, 4,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.icon3,data.threeLevel, 3,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.iconTw,data.twLevel or 1, 4,self.uiResLoaderCmptCache,true)
    elemsBinder.title.sprite = self.uiResLoaderCmptCache:LoadTitle(data.titleID)
    elemsBinder.head.sprite  = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.profileFrameID, elemsBinder.avatar.transform)
    elemsBinder.inviteAldBtn:SetActive(data.invited)
    elemsBinder.inviteBtn:SetActive(not data.invited)

end

function M:OnClickInvite(go,item_info)
    local data = item_info.data
    local my_club_data = self.clubModel:GetMyClubData()
    if my_club_data == nil then
        return
    end
    local targetId = data.userId
    local clubId = my_club_data.clubId
    self.clubModel:clubAction(ClubAction.Recruit,targetId,clubId)
end

function M:OnClickHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
end

function M:OnClubAction(data,req_data)
    if req_data.action == ClubAction.Invite or req_data.action == ClubAction.Recruit then
        CommonHelper.ShowTips(i18NStr.Club_Manage_Invite_Sent)
        self.list_view:ReloadDatas()
    end
end

function M:OnClubMatchSearch(_,req_data)
    local elemsBinder        = self.elemsBinder
    local data = self.clubModel:GetMatchListData()
    elemsBinder.emptyNode:SetActive(#data <= 0)
    self.list_view:UpdateListData(data)
end


function M:UpdateLanguage()
    local elemsBinder        = self.elemsBinder
    elemsBinder.emptyTxt.text = i18NStr.Club_Manage_Null_2
    
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M