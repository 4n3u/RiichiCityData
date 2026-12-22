
local M           = class()
local UIListView  = require "UIView/Common/UIListView"
local UIToggleComp = require "UIView.Common.UIToggleComp"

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
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.settingModel         = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    self.list_view            = nil
    self.inviteToggle         = nil
    self.my_user_id           = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.list_view = UIListView.new(elemsBinder.listView, self.OnInitClubItem, self.OnUpdateClubItem, self)
    local not_invite  = self.settingModel:GetClubInviteSetting()
    self.inviteToggle = UIToggleComp.new(elemsBinder.appToggle,not_invite,nil,function (is_select)
        self:SetInviteSetting(is_select)
    end)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    Event.AddSelfListener(self, NetEvt.clubInviteList, self.OnClubInviteList)
    Event.AddSelfListener(self, NetEvt.clubAction, self.OnClubAction)
    Event.AddSelfListener(self, NetEvt.updateClubSetting,self.OnUpdateClubSetting)
    Event.AddSelfListener(self, InternalEvt.club_other_ctrl,self.OnClubOtherCtrl)
end

function M:InitData()
    self.clubModel:clubInviteList()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    if flag then
        self:InitData()
    end
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnInitClubItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.agreeBtn, self.OnClickAgree,item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.rejectBtn, self.OnClickReject,item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickHead,item_info)
    return item_info    
end

function M:OnUpdateClubItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder 
    elemsBinder.inviteName.text = data.inviterNickname
    elemsBinder.inviteTxt.text = i18NStr.Club_Invite_Tips_1
    elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.badgeId)
    elemsBinder.clubIdVal.text = string.format("ID: %s",data.clubId)
    elemsBinder.memberTxt.text = i18NStr.Club_Join_Show_List_Name_2
    elemsBinder.memberVal.text = string.format("%s/%s",data.memberCount,data.memberLimit)
    elemsBinder.lvTxt.text = i18NStr.Club_Level
    elemsBinder.lvVal.text = data.level
    elemsBinder.clubActive.text = i18NStr.Club_Join_Show_List_Name_3
    elemsBinder.clubActiveVal.text = data.totalActivity
    elemsBinder.applyTxt.text = i18NStr.Club_Invite_Tips_2
    elemsBinder.applyVal.text = data.needApply and i18NStr.COMMON_NAME_YES or i18NStr.COMMON_NAME_NO
    if data.declaration == "" then
        elemsBinder.contentTxt.text = i18NStr.Club_Des_Null 
    else
        elemsBinder.contentTxt.text = data.declaration
    end
   
    elemsBinder.clubNameVal.text = data.name
    elemsBinder.agreeText.text = i18NStr.Club_Invite_Tips_4
    elemsBinder.rejectTxt.text = i18NStr.Club_Invite_Tips_3
    elemsBinder.head.sprite =  UIHelper.LoadCustomHead(data.inviterHeadID,data.inviterRoleID, data.inviterSkinID, data.inviterModel, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.inviterProfileFrameID,elemsBinder.avatar.transform)
end

function M:OnClickHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end

    UIHelper.ShowView(UIViewDef.PersonalPopup, data.inviterId)
end

function M:OnClickAgree(go,item_info)
    
    local data = item_info.data
    local msg = string.format(i18NStr.Club_Invite_Confirm_1,data.name)
    local clubId = data.clubId

 
    CommonHelper.ShowConfirm(msg,function ()
        self.clubModel:clubAction(ClubAction.AcceptInvite,data.inviterId,clubId,data.name,data.badgeId)
    end)
end

function M:SetInviteSetting(is_select)
    self.settingModel:updateClubSetting(is_select)
end

function M:OnClickReject(go,item_info)
    local data = item_info.data
    local clubId = data.clubId
    self.clubModel:clubAction(ClubAction.RejectInvite,data.inviterId,clubId)
end

function M:OnClubInviteList(data,req_data)
    local elemsBinder = self.elemsBinder
    local elemsBinder = self.elemsBinder
    local elemsBinder = self.elemsBinder
    self.list_view:UpdateListData(data.list)
    elemsBinder.emptyNode:SetActive(#data.list <= 0) 
end

function M:OnClubAction(data,req_data)
    if req_data.action == ClubAction.AcceptInvite or req_data.action == ClubAction.RejectInvite then
        self:InitData()
        if req_data.action == ClubAction.AcceptInvite then
            --直接返回true
            if data.joined then
                UIHelper.ShowView(UIViewDef.ClubWelcome,req_data.name,req_data.badgeId)
                Event.Brocast(InternalEvt.club_page_dismiss)
            else
                CommonHelper.ShowTips(i18NStr.Club_Invite_Confirm_2)
            end
        end
    end
end

function M:OnUpdateClubSetting(data,req_data)
    log("set back data %s",TableUtil.ToString(data))
end

function M:OnClubOtherCtrl()
    self:InitData()
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.inviteTipTxt.text = i18NStr.Club_Invite_Check_1
    elemsBinder.emptyTxt.text = i18NStr.Club_Invite_Null
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M