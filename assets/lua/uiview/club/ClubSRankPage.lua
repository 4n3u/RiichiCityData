
local M           = class()
local UIListView  = require "UIView/Common/UIListView"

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
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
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
    UITools.AddSelfClickHandleSafe(self,myBinder.go,self.OnClickMyClub)
    Event.AddSelfListener(self, NetEvt.clubSeasonClubRank, self.OnClubSeasonClubRank)
end

function M:InitData()
    self.clubModel:clubSeasonClubRank()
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
    UITools.AddSelfClickHandleSafe(self,elemsBinder.go,self.OnClickClub,item_info)
    return item_info    
end

function M:OnUpdateClubItem(item_info, data, data_idx)    
    local elemsBinder = item_info.elemsBinder
    local club_data = data.club
    elemsBinder.clubName.text = club_data.name
    elemsBinder.scoreVal.text = data.score
    elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(club_data.badgeId)
    elemsBinder.leaderName.text = club_data.presidentNickname
    elemsBinder.clubLV.text = string.format("LV.%s",club_data.level)
    elemsBinder.member.text = string.format("%s/%s",club_data.memberCount,club_data.memberLimit)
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
end

function M:OnClubSeasonClubRank(_,req_data)
    local elemsBinder = self.elemsBinder
    local data = self.clubModel:GetClubSeasonRankData()
    if data == nil then
        return
    end
    self.list_view:UpdateListData(data.items)
    elemsBinder.emptyNode:SetActive(#data.items <= 0)
    self:RefreshMyInfo(data.myClub)
end

function M:RefreshMyInfo(data)
    local myBinder = self.myBinder
    local my_club_data = data.club
    if my_club_data == nil then
        return
    end
    
    if my_club_data.clubId <= 0 then
        --没有社团
        myBinder.go:SetActive(false)
        myBinder.listViewRtf.anchoredPosition = Vector2.New(-2,-28)
        myBinder.listViewRtf.sizeDelta = Vector2.New(1490,820)
    else
        --有社团
        myBinder.go:SetActive(true)
        myBinder.listViewRtf.anchoredPosition = Vector2.New(-2,40)
        myBinder.listViewRtf.sizeDelta = Vector2.New(1490,682)

        if data.rank <= 3 and data.rank > 0 then
            local rank_icon_name = string.format("rank_%s",data.rank)
            myBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubRank",rank_icon_name)
            myBinder.rankIcon.gameObject:SetActive(true)
            myBinder.rankBg.gameObject:SetActive(false)
        else
            myBinder.rankIcon.gameObject:SetActive(false)
            myBinder.rankBg.gameObject:SetActive(true)
            if data.rank <= 0 then
                myBinder.rank.text = i18NStr.RANK_UNRANKING
                myBinder.rank.fontSize = 30
            else
                if data.rank > 1000 then
                    myBinder.rank.text = "1000+"
                else
                    myBinder.rank.text = data.rank
                end
                myBinder.rank.fontSize = 50
            end
        end
        myBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(my_club_data.badgeId)
        myBinder.clubName.text = my_club_data.name
        myBinder.clubLV.text = string.format("LV.%s",my_club_data.level)
        myBinder.leaderName.text = my_club_data.presidentNickname
        myBinder.member.text = string.format("%s/%s",my_club_data.memberCount,my_club_data.memberLimit)

        log("the data is %s",TableUtil.ToString(data))
        myBinder.scoreVal.text = data.score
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
    UIHelper.ShowView(UIViewDef.ClubPopMbInfo,data.club.clubId)
end

function M:OnClickMyClub(go,item_info)
    local my_club_data = self.clubModel:GetMyClubData()
    if my_club_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ClubPopMbInfo,my_club_data.clubId)
end

function M:OnClickSort()


end

function M:OnClickSortArrow()
    
    
end

function M:OnClickMyHead(go)
    UIHelper.ShowView(UIViewDef.PersonalPopup, self.my_user_id)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    local headerBinder = self.headerBinder
    headerBinder.titleTxt.text   = i18NStr.Club_Position_1
    headerBinder.rankTxt.text    = i18NStr.Club_Rank_Tab_3
    headerBinder.playerTxt.text  = i18NStr.Club_Join_Show_List_Name_1
    headerBinder.memberTxt.text = i18NStr.Club_Sheet_Tab3
    headerBinder.scoreTxt.text = i18NStr.Club_Season1_PT_Select_1
    elemsBinder.emptyTxt.text  = i18NStr.PERSONAL_DATA_EMPTY
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M