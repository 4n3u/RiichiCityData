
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

function M:UpdateLanguage()
    local elemsBinder        = self.elemsBinder
end

function M:Destroy()

end

return M