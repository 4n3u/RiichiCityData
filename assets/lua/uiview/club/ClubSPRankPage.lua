
local M           = class()
local UIListView  = require "UIView/Common/UIListView"

local sort_2_name = {
    [0] = "Club_Season1_PT_Select_1",
    [1] = "Club_Season1_PT_Display_1",
    [2] = "Club_Season1_PT_Display_2"
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.list_view            = nil
    self.headerBinder         = nil
    self.myBinder             = nil
    self.cur_sort_idx         = 0
    self.sort_down            = 1
    self.cur_sort_down        = true --降序
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:RefreshSortName()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.headerBinder = CommonHelper.GetUIElemBinder(elemsBinder.header)
    self.myBinder = CommonHelper.GetUIElemBinder(elemsBinder.myNode)
    self.myBinder.go:SetActive(false)
    self.list_view = UIListView.new(elemsBinder.listView, self.OnInitClubItem, self.OnUpdateClubItem, self)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    local myBinder = self.myBinder
    UITools.AddSelfClickHandleSafe(self,elemsBinder.sortBtn,self.OnClickSort)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.sortArrowBtn,self.OnClickSortArrow)
    UITools.AddSelfClickHandleSafe(self,myBinder.head.gameObject,self.OnClickMyHead)
    UITools.AddSelfClickHandleSafe(self,myBinder.clubIcon.gameObject,self.OnClickMyClub)
    Event.AddSelfListener(self, NetEvt.clubSeasonUserRank, self.OnClubSeasonUserRank)
end

function M:InitData()
    self.clubModel:clubSeasonUserRank(self.cur_sort_idx)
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
    UITools.AddSelfClickHandleSafe(self,elemsBinder.head.gameObject,self.OnClickHead,item_info)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.clubIcon.gameObject,self.OnClickClub,item_info)
    item_info.elemsBinder = elemsBinder
    return item_info    
end

function M:OnUpdateClubItem(item_info, data, data_idx)

    log("the data is ?? %s",TableUtil.ToString(data))
    local elemsBinder = item_info.elemsBinder
    local member = data.member
    elemsBinder.activeVal.text = member.totalActivity
    elemsBinder.name.text = member.nickname
    elemsBinder.head.sprite  = UIHelper.LoadCustomHead(member.headID,member.roleID, member.skinID,member.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(member.profileFrameID, elemsBinder.avatar.transform)
    if data.rank <= 0 then
        elemsBinder.rankIcon.gameObject:SetActive(false)
        elemsBinder.rankBg.gameObject:SetActive(true)
        elemsBinder.rank.text = i18NStr.RANK_UNRANKING
    elseif data.rank <= 3 then
        local rank_icon_name = string.format("rank_%s",data.rank)
        elemsBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubRank",rank_icon_name)
        elemsBinder.rankIcon.gameObject:SetActive(true)
        elemsBinder.rankBg.gameObject:SetActive(false)
    else
        elemsBinder.rankIcon.gameObject:SetActive(false)
        elemsBinder.rankBg.gameObject:SetActive(true)
        elemsBinder.rank.text = data.rank
    end
    if data_idx % 2 == 0 then
        elemsBinder.bg2:SetActive(false)
        elemsBinder.bg1:SetActive(true)
    else
        elemsBinder.bg2:SetActive(true)
        elemsBinder.bg1:SetActive(false)
    end

    --显示所属社团
    elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.clubBadgeId)
    elemsBinder.clubName.text = data.clubName
    elemsBinder.activeVal.text = data.score

    if data.clubMedalId and data.clubMedalId > 0 then
        elemsBinder.clubMedal.gameObject:SetActive(true)
        elemsBinder.clubMedal.sprite = self.uiResLoaderCmptCache:LoadClubMedal(data.clubMedalId)
        elemsBinder.clubMedalName.text = CommonHelper.GetClubMedalName(data.clubMedalId)
    else
        elemsBinder.clubMedal.gameObject:SetActive(false)
    end

end

function M:OnClubSeasonUserRank(_,req_data)
    local elemsBinder = self.elemsBinder
    local data = self.clubModel:GetClubSeasonUserData()
    if data == nil then
        return
    end
    self:ClientSortList(data.items)
    self.list_view:UpdateListData(data.items)
    elemsBinder.emptyNode:SetActive(#data.items <= 0)
    self:RefreshMyInfo(data.self,#data.items)
end

function M:RefreshMyInfo(data,count)
    if data == nil then
        return
    end
    local member = data.member
    local myBinder = self.myBinder

    --赛季开始了没？
    if count <= 0 then 
        return
    end

    myBinder.go:SetActive(true)
    if data.rank <= 3 and data.rank > 0 then
        local rank_icon_name = string.format("rank_%s",data.rank)
        myBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubRank",rank_icon_name)
        myBinder.rankIcon.gameObject:SetActive(true)
        myBinder.rankBg.gameObject:SetActive(false)
    else
        myBinder.rankIcon.gameObject:SetActive(false)
        myBinder.rankBg.gameObject:SetActive(true)
        if data.rank > 100 or data.rank <= 0 then
            myBinder.rank.text = i18NStr.RANK_UNRANKING
            myBinder.rank.fontSize = 30
        else
            myBinder.rank.text = data.rank
            myBinder.rank.fontSize = 50
        end
    end
    myBinder.head.sprite  = UIHelper.LoadCustomHead(member.headID,member.roleID, member.skinID,member.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(member.profileFrameID, myBinder.avatar.transform) 
    myBinder.activeVal.text = data.score
    myBinder.name.text = member.nickname

    --显示所属社团
    myBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.clubBadgeId)
    myBinder.clubName.text = data.clubName

   
    if data.clubMedalId and data.clubMedalId > 0 then
        myBinder.clubMedal.gameObject:SetActive(true)
        myBinder.clubMedal.sprite = self.uiResLoaderCmptCache:LoadClubMedal(data.clubMedalId)
        myBinder.clubMedalName.text = CommonHelper.GetClubMedalName(data.clubMedalId)
    else
        myBinder.clubMedal.gameObject:SetActive(false)
    end

end

function M:OnClickHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local member = data.member
    UIHelper.ShowView(UIViewDef.PersonalPopup, member.userId)
end

function M:OnClickClub(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ClubPopMbInfo,data.clubId)
end

function M:OnClickSort()
    UIHelper.ShowView(UIViewDef.ClubSortFilter,self.cur_sort_idx,function (idx)
        if idx ~= self.cur_sort_idx then
            self.cur_sort_idx = idx  
            self.clubModel:clubSeasonUserRank(self.cur_sort_idx)
            self:RefreshSortName()
        end
    end)
end

function M:OnClickSortArrow()
    self.cur_sort_down = not self.cur_sort_down
    local data = self.clubModel:GetClubSeasonUserData()
    self:RefreshSortName()
    self:ClientSortList(data.items)
    if data == nil then
        return
    end
    self.list_view:UpdateListData(data.items)
end

function M:ClientSortList(list)
    if self.cur_sort_down then
        table.sort(list,function (a,b)
            return a.rank < b.rank
        end)
    else
        table.sort(list,function (a,b)
            return a.rank > b.rank
        end)
    end
end


function M:RefreshSortName()
    local elemsBinder = self.elemsBinder
    local key = sort_2_name[self.cur_sort_idx] or ""
    elemsBinder.sortTxt.text = i18NStr[key]
    local spr_name = self.cur_sort_down and "center_icon3" or "center_icon2"
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber",spr_name)
end

function M:OnClickMyHead(go)
    UIHelper.ShowView(UIViewDef.PersonalPopup, self.my_user_id)
end

function M:OnClickMyClub(go)

    local my_club_data = self.clubModel:GetMyClubData()
    if my_club_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ClubPopMbInfo,my_club_data.clubId)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    local headerBinder = self.headerBinder
    headerBinder.titleTxt.text   = i18NStr.Club_Join_Show_List_Name_1
    headerBinder.rankTxt.text    = i18NStr.Club_Rank_Tab_3
    headerBinder.playerTxt.text  = i18NStr.Club_Rank_Player
    elemsBinder.emptyTxt.text    = i18NStr.PERSONAL_DATA_EMPTY 

end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M