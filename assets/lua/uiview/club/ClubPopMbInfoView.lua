--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M          = class(UIViewBase)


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

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.list_view = UIListView.new(uiElemsBinder.listView, self.OnInitMemberItem, self.OnUpdateMemberItem, self)
    self.club_id = nil
    self.pos_tags_sprite = {}
    self.pos_tags_sprite[1] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_1")
    self.pos_tags_sprite[2] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_2")
    self.pos_tags_sprite[3] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_3")
    self.pos_tags_sprite[4] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_4")
end

--1 clubId
function M:OnShow(clubId)
    self.club_id = clubId
    self.clubModel:clubMemberOverview(clubId)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.clubMemberOverview, self.OnClubMemberOverview)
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

function M:OnClubMemberOverview(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    if data == nil then
        return
    end
    log("the back data is %s",TableUtil.ToString(data))
    self.list_view:UpdateListData(data.list)
    uiElemsBinder.emptyNode:SetActive(#data.list <= 0)
end

function M:OnInitMemberItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.head.gameObject, self.OnClickHead, item_info)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateMemberItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = data.nickname
    elemsBinder.rank4Txt.text = i18NStr.Club_Member_List_3
    elemsBinder.rank3Txt.text = i18NStr.Club_Member_List_4
    elemsBinder.rankTaiTxt.text = i18NStr.Club_Member_List_5

    UIHelper.LoadRankedIcon(elemsBinder.icon4,data.fourLevel, 4,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.icon3,data.threeLevel, 3,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.iconTw,data.twLevel or 1, 4,self.uiResLoaderCmptCache,true)    
    elemsBinder.title.sprite = self.uiResLoaderCmptCache:LoadTitle(data.titleID)
    elemsBinder.head.sprite  = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.profileFrameID, elemsBinder.avatar.transform)
    local role_key = Role2Key[data.role]
    elemsBinder.roleName.text = i18NStr[role_key]
    elemsBinder.roleBg.sprite = self.pos_tags_sprite[data.role]
end

function M:OnClickHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    if data.observeGamePlay then
        UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID)
    else
        UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.Club_Member_List
     
end

return M

