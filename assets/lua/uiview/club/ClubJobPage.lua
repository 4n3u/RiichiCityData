
local M           = class()
local UIListView  = require "UIView/Common/UIListView"
local TimerTable  = require "Common/TimerTable"

local ClubRole = {
    President     = 1, -- 社长
    VicePresident = 2, -- 副社长
    Admin         = 3, -- 管理
    Member        = 4, -- 普通社员
}

local Role2Key = {
    [ClubRole.President]     = "Club_Position_1",
    [ClubRole.VicePresident] = "Club_Position_2",
    [ClubRole.Admin]         = "Club_Position_3",
    [ClubRole.Member]        = "Club_Position_4"
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.list_view            = nil
    self.pos_tags_sprite      = {}
    self.timerTable           = nil
    self.search_delay_timer   = nil
    self.my_club_data         = nil
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.list_view = UIListView.new(elemsBinder.listView, self.OnInitClubItem, self.OnUpdateClubItem, self)
    self.pos_tags_sprite[1] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_1")
    self.pos_tags_sprite[2] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_2")
    self.pos_tags_sprite[3] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_3")
    self.pos_tags_sprite[4] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_4")
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.searchBtn, self.OnClickSearch)
    UITools.AddSelfClickHandle(self, elemsBinder.cleanBtn, self.OnClickClean)
    Event.AddSelfListener(self, NetEvt.clubAction, self.OnClubAction)
    Event.AddSelfListener(self, NetEvt.clubSetRole, self.OnClubSetRole)
    Event.AddSelfListener(self, NetEvt.clubMemberRole, self.OnClubMemberRole)
    Event.AddSelfListener(self, InternalEvt.club_other_ctrl, self.OnClubOtherCtrl)
    
    UITools.AddInputValueChange(elemsBinder.searchInput.gameObject,function(value)
        self:OnInputChange(elemsBinder.searchInput,elemsBinder.cleanBtn)
    end)
end

function M:InitData()
    self.clubModel:clubMemberRole()
    self.my_club_data = self.clubModel:GetMyClubData()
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
    local role_key = Role2Key[data.role]
    elemsBinder.inviteTxt.text = i18NStr.Club_Member_Adjust
    elemsBinder.tagName.text = i18NStr[role_key]
    elemsBinder.tagBg.sprite = self.pos_tags_sprite[data.role]
    elemsBinder.title.sprite = self.uiResLoaderCmptCache:LoadTitle(data.titleID)
    elemsBinder.head.sprite  = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)

    elemsBinder.rank4Txt.text =  i18NStr.Club_Member_List_3
    elemsBinder.rank3Txt.text =  i18NStr.Club_Member_List_4
    elemsBinder.rankTaiTxt.text =  i18NStr.Club_Member_List_5

    if self.my_user_id == data.useId or data.role <= self.my_club_data.myRole then
        elemsBinder.inviteBtn:SetActive(false)
    else
        elemsBinder.inviteBtn:SetActive(true)
    end

    UIHelper.LoadRankedIcon(elemsBinder.icon4,data.fourLevel, 4,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.icon3,data.threeLevel, 3,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.iconTw,data.twLevel, 4,self.uiResLoaderCmptCache,true)
    CommonHelper.SetAvatarFrame(data.profileFrameID, elemsBinder.avatar.transform)
end

function M:OnClubMemberRole(_,req_data)
    local data = self.clubModel:GetMemberRoleData()
    if data == nil then
        return
    end
    local elemsBinder        = self.elemsBinder
    log("the back data is %s",TableUtil.ToString(data))
    self.list_view:UpdateListData(data.list)
    elemsBinder.emptyNode:SetActive(#data.list <= 0)
    local role_data = data.roles
    log("the role_data is %s",TableUtil.ToString(role_data))
    elemsBinder.ldVal1.text = string.format("%s/%s",role_data[1].num , role_data[1].mex)
    elemsBinder.ldVal2.text = string.format("%s/%s",role_data[2].num , role_data[2].mex)
    elemsBinder.ldVal3.text = string.format("%s/%s",role_data[3].num , role_data[3].mex)
end

function M:OnClubOtherCtrl()
    self:InitData()
end

function M:OnClickInvite(go,item_info)
    local data = item_info.data
    local targetId = data.userId
    log("the back data is %s",TableUtil.ToString(data))
    UIHelper.ShowView(UIViewDef.ClubPosition,data,function (new_job)
        self.clubModel:clubSetRole(targetId,new_job)
    end)
end


function M:OnClickHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
end

function M:OnClickClean()
    local elemsBinder = self.elemsBinder
    elemsBinder.searchInput.text = ""
end

function M:OnClickSearch()
    local elemsBinder = self.elemsBinder
    local msg = elemsBinder.searchInput.text
    self.clubModel:clubMemberRole(msg)
end


function M:StopSearchTimer()
    if self.search_delay_timer then
        self.search_delay_timer:Stop()
        self.search_delay_timer = nil
    end
end



function M:OnInputChange(input,cleanBtn)
    self:StopSearchTimer()
    local arg = input.text
    cleanBtn:SetActive(arg ~= "")
    self.search_delay_timer = self.timerTable:Append(function()
        self:OnClickSearch()
    end,0.8,1)
end

function M:OnClubAction(data,req_data)

end

function M:OnClubSetRole(data,req_data)
    if req_data.role == 1 then
        --转让了社长
        CommonHelper.ShowTips(i18NStr.Club_Member_Sucess_1)
        Event.Brocast(InternalEvt.club_transfer_ledder)
    else
        CommonHelper.ShowTips(i18NStr.Club_Manage_Finsh_1)
    end
    self:InitData()
    self.list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local elemsBinder        = self.elemsBinder
    elemsBinder.ldName1.text = i18NStr.Club_Position_1
    elemsBinder.ldName2.text = i18NStr.Club_Position_2
    elemsBinder.ldName3.text = i18NStr.Club_Position_3
    elemsBinder.searchInput.placeholder.text = i18NStr.FR_INPUT_TIP
    elemsBinder.emptyTxt.text = i18NStr.Club_Manage_No_Results
end

function M:Destroy()
    self:StopSearchTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    Event.RemoveSelfListener(self)
end

return M