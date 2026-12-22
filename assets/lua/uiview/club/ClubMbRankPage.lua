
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
    UITools.AddSelfClickHandleSafe(self,myBinder.head.gameObject,self.OnClickMyHead)
    Event.AddSelfListener(self, NetEvt.clubMemberRank, self.OnClubMemberRank)

end

function M:InitData()
    self.clubModel:clubMemberRank()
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
    item_info.elemsBinder = elemsBinder
    return item_info    
end

function M:OnUpdateClubItem(item_info, data, data_idx)    
    log("the data >>> %s",TableUtil.ToString(data))
    local elemsBinder = item_info.elemsBinder
    local member = data.member
    elemsBinder.activeVal.text = member.totalActivity
    elemsBinder.name.text = member.nickname
    elemsBinder.title.sprite =  self.uiResLoaderCmptCache:LoadTitle(member.titleID)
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
end

function M:OnClubMemberRank(data,req_data)
    local elemsBinder = self.elemsBinder
    if data == nil then
        return
    end
    log("the back data is %s",TableUtil.ToString(data))
    self.list_view:UpdateListData(data.items)
    elemsBinder.emptyNode:SetActive(#data.items <= 0)
    self:RefreshMyInfo(data.self)
end

function M:RefreshMyInfo(data)
    if data == nil then
        return
    end
    local member = data.member
    local myBinder = self.myBinder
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
    myBinder.activeVal.text = member.totalActivity
    myBinder.name.text = member.nickname
    myBinder.title.sprite =  self.uiResLoaderCmptCache:LoadTitle(member.titleID)
end

function M:OnClickHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local member = data.member
    UIHelper.ShowView(UIViewDef.PersonalPopup, member.userId)
end

function M:OnClickMyHead(go)
    UIHelper.ShowView(UIViewDef.PersonalPopup, self.my_user_id)
end

function M:UpdateLanguage()
    local headerBinder = self.headerBinder
    headerBinder.activteTxt.text = i18NStr.Club_Rank_Activity
    headerBinder.titleTxt.text   = i18NStr.title_title_name
    headerBinder.rankTxt.text    = i18NStr.Club_Rank_Tab_3
    headerBinder.playerTxt.text  = i18NStr.Club_Rank_Player
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M