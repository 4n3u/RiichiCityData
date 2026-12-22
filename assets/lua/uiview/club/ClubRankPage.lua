
local M           = class()
local UIListView  = require "UIView/Common/UIListView"

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.myBinder             = nil
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.list_view            = nil
    self.headerBinder         = nil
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
    Event.AddSelfListener(self,NetEvt.clubRankList,self.OnClubRankList)
end

function M:InitData()
    self.clubModel:clubRankList()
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
    elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(club_data.badgeId)
    elemsBinder.clubName.text = club_data.name
    elemsBinder.clubLV.text = string.format("LV.%s",club_data.level)
    elemsBinder.leaderName.text = club_data.presidentNickname
    elemsBinder.activeVal.text = club_data.totalActivity
    elemsBinder.member.text = string.format("<color=#04cae1>%s</color>/%s",club_data.memberCount,club_data.memberLimit)
    elemsBinder.joinType.text = club_data.joinType == 1 and i18NStr.Club_Join_Way_1 or i18NStr.Club_Join_Way_2
    if data.rank <= 0 then
        elemsBinder.rankIcon.gameObject:SetActive(false)
        elemsBinder.rankBg.gameObject:SetActive(true)
        elemsBinder.rank.text = i18NStr.RANK_UNRANKING
    elseif  data.rank <= 3 then
        local rank_icon_name = string.format("rank_%s",data.rank)
        elemsBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubRank",rank_icon_name)
        elemsBinder.rankIcon.gameObject:SetActive(true)
        elemsBinder.rankBg.gameObject:SetActive(false)
    else
        elemsBinder.rankIcon.gameObject:SetActive(false)
        elemsBinder.rankBg.gameObject:SetActive(true)
        elemsBinder.rank.text = data.rank
    end

    elemsBinder.bg:SetActive(data_idx % 2 ~= 0)
end

function M:OnClubRankList(data,req_data)
    if data == nil then
        return
    end
    self:RefreshMyInfo(data.myClub)
    local elemsBinder = self.elemsBinder
    self.list_view:UpdateListData(data.items)
    elemsBinder.emptyNode:SetActive(#data.items <= 0)
end

function M:OnClickClub(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ClubPopMbInfo,data.club.clubId)
end

function M:OnClickMyClub(go)
    local my_club_data = self.clubModel:GetMyClubData()
    if my_club_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ClubPopMbInfo,my_club_data.clubId)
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
        myBinder.activeVal.text = my_club_data.totalActivity
        myBinder.member.text = string.format("<color=#04cae1>%s</color>/%s",my_club_data.memberCount,my_club_data.memberLimit)
        myBinder.joinType.text = my_club_data.joinType == 1 and i18NStr.Club_Join_Way_1 or i18NStr.Club_Join_Way_2
    end
end


function M:UpdateLanguage()
    local headerBinder = self.headerBinder
    local elemsBinder = self.elemsBinder
    headerBinder.activteTxt.text = i18NStr.Club_Rank_Activity
    headerBinder.memberTxt.text  = i18NStr.Club_Join_Show_List_Name_2  
    headerBinder.titleTxt.text   = i18NStr.Club_Position_1
    headerBinder.rankTxt.text    = i18NStr.Club_Rank_Tab_3
    headerBinder.playerTxt.text  = i18NStr.Club_Join_Show_List_Name_1
    headerBinder.joinText.text   = i18NStr.Club_Join_Show_List_Name_4
    elemsBinder.emptyTxt.text = i18NStr.Club_Join_Empty_Show
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M