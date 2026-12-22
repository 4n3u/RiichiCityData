
local M            = class()
local TimerTable   = require "Common/TimerTable"
local UIListView   = require "UIView/Common/UIListView"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local ColorSelect  = Color.New(58 / 255, 191 / 255, 230 / 255, 1)
local ColorNormal  = Color.New(45 / 255, 107 / 255, 152 / 255, 1)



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
local lanCode2Key = {

    ["ja"]    = "日本語",
    ["ko"]    = "한국어",
    ["en"]    = "English",
    ["zh-hk"] = "繁體中文",
    ["zh"]    = "简体中文"
}

local Mode2Key = {
    [0] = "TOURNAMENT_JOIN_TYPE_1",
    [1] = "Club_Join_Rank_limit_2",
    [2] = "Club_Join_Rank_limit_3"
}

local JoinLimitType = {
    None = 0,
    Any = 1,
    All = 2,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.list_view            = nil
    self.rankToggle           = nil
    self.appToggle            = nil
    self.page_idx             = 0
    self.select_club_data     = nil
    self.my_user_id           = nil
    self.timerTable           = nil
    self.search_delay_timer   = nil
    self.tags_eles            = {}
    self.cache_req_data       = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.list_view = UIListView.new(elemsBinder.listView, self.OnInitClubItem, self.OnUpdateClubItem, self)
    self.list_view:AddDragLoad(self.OnDragLoad, nil, self.OnDragToEnd)
    self.rankToggle = UIToggleComp.new(elemsBinder.rankToggle,false,nil,function (is_select)
        self:OnRankToggle(is_select)
    end)
    self.appToggle = UIToggleComp.new(elemsBinder.appToggle,false,nil,function (is_select)
        self:OnAppToggle(is_select)
    end)

    for k,go in pairs(elemsBinder.tags or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tags_eles,ele)
    end
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.joinBtn, self.OnClickJoin)
    UITools.AddSelfClickHandle(self, elemsBinder.searchBtn, self.OnClickSearch)
    UITools.AddSelfClickHandle(self,elemsBinder.cleanBtn,self.OnClickClean)
    Event.AddSelfListener(self, NetEvt.clubList, self.OnClubList)
    Event.AddSelfListener(self, NetEvt.clubAction, self.OnClubAction)
    UITools.AddInputValueChange(elemsBinder.searchInput.gameObject,function(value)
        self:OnInputChange(elemsBinder.searchInput,elemsBinder.cleanBtn)
    end)
end

function M:InitData()
    local joinFree = self.appToggle:IsSelect() and 1 or 2
    local is_rank = self.rankToggle:IsSelect()
    self.clubModel:clubList(self.page_idx,joinFree == 1,is_rank)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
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

function M:OnClickJoin()
    local msg = string.format(i18NStr.Club_Invite_Confirm_1,self.select_club_data.name)
    CommonHelper.ShowConfirm(msg,function ()
        self.clubModel:clubAction(ClubAction.Apply,self.my_user_id,self.select_club_data.clubId,self.select_club_data.name,self.select_club_data.badgeId)
    end)
end

function M:OnClickSearch()
    local elemsBinder = self.elemsBinder
    local content = elemsBinder.searchInput.text
    self.page_idx = 0
    if content == "" then
        local joinFree = self.appToggle:IsSelect() and 1 or 2
        local is_rank = self.rankToggle:IsSelect()
        self.clubModel:clubList(self.page_idx,joinFree == 1,is_rank,nil,true)
    else
        local joinFree = self.appToggle:IsSelect() and 1 or 2
        local is_rank = self.rankToggle:IsSelect()
        self.clubModel:clubList(self.page_idx,joinFree == 1,is_rank,content,true)
    end
end

function M:OnClickClean()
    local elemsBinder = self.elemsBinder
    elemsBinder.searchInput.text = ""
end

function M:OnRankToggle(is_select)
    local elemsBinder = self.elemsBinder
    local content = elemsBinder.searchInput.text
    local joinFree = self.appToggle:IsSelect() and 1 or 2
    self.page_idx = 0
    self.clubModel:clubList(self.page_idx,joinFree == 1,is_select,content,true)
end

function M:OnAppToggle(is_select)
    local elemsBinder = self.elemsBinder
    local content = elemsBinder.searchInput.text
    local joinFree = is_select and 1 or 2
    local is_rank = self.rankToggle:IsSelect()
    self.page_idx = 0
    self.clubModel:clubList(self.page_idx,joinFree == 1,is_rank,content,true)
end


function M:OnDragLoad()
    local elemsBinder = self.elemsBinder
    local data,req_data = self.clubModel:GetClubListData()
    if data == nil then
        elemsBinder.dropRefresh:SetActive(false)
        return
    end
    local hasMore = data.hasMore
    if hasMore and req_data then
        --下一页
        self.clubModel:clubList(req_data.page + 1,req_data.joinFree,req_data.stageMatch,req_data.content,req_data.search)
    end
    elemsBinder.dropRefresh:SetActive(false)
end

function M:OnDragToEnd()
    local elemsBinder = self.elemsBinder
    elemsBinder.dropRefresh:SetActive(true)
end

function M:OnInitClubItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickClubItem,item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickClubIcon,item_info)
    
    return item_info
end

function M:OnUpdateClubItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = data.name
    elemsBinder.joinVal.text = data.joinType == 1 and i18NStr.Club_Join_Way_1 or i18NStr.Club_Join_Way_2
    elemsBinder.member.text =  string.format("%s/<color=#34739f>%s</color>",data.memberCount,data.memberLimit)
    elemsBinder.activeVal.text = data.totalActivity
    elemsBinder.level.text = string.format("LV.%s",data.level)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.badgeId)
    if self.select_club_data and self.select_club_data.clubId == data.clubId then
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.select:SetActive(false)
    end
    if data.hasApplied then
        elemsBinder.stateTxt.text = i18NStr.Club_Join_Button_End 
        elemsBinder.stateBg.gameObject:SetActive(true)
    else
        elemsBinder.stateBg.gameObject:SetActive(false)
    end
end

function M:OnClickClubItem(go,item_info)
    local data = item_info.data
    self.select_club_data = data
    self.list_view:ReloadDatas()
    self:RefreshClubInfo()
end

function M:OnClickClubIcon(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ClubPopMbInfo,data.clubId)
end

function M:OnClubList(_,req_data)
    local elemsBinder = self.elemsBinder
    local data = self.clubModel:GetClubListData()
    if data == nil then
        return
    end

    if not self:IsActive() then
        return
    end

    if self.select_club_data == nil then
        self.select_club_data = data.list[1]
    else
        local has_in = false
        for k,v in pairs(data.list or {}) do
            if self.select_club_data.clubId == v.clubId then
                has_in = true
                break
            end
        end
        if not has_in then
            self.select_club_data = data.list[1]
        end

        --如果条件改变，选中第一个
        if self.cache_req_data then
            if self.cache_req_data.joinFree ~= req_data.joinFree or self.cache_req_data.stageMatch ~= req_data.stageMatch or self.cache_req_data.content ~= req_data.content then
                self.select_club_data = data.list[1]     
            end
        end
    end
    
    self.cache_req_data = req_data
    if req_data and req_data.page then
        self.page_idx = req_data.page
    end
    self.join_list_data = data.list
    self.list_view:UpdateListData(data.list)
    elemsBinder.emptyNode:SetActive(#data.list <= 0)

    if req_data.search then
        elemsBinder.emptyTxt.text = i18NStr.Club_Join_Error_1 
    else
        elemsBinder.emptyTxt.text = i18NStr.Club_Join_Empty_Show
    end

    self:RefreshClubInfo()
end

function M:OnClubAction(data,req_data)
    if req_data.action == ClubAction.Apply then
        --直接返回true
        if data.joined then
            UIHelper.ShowView(UIViewDef.ClubWelcome,req_data.name,req_data.badgeId)
            Event.Brocast(InternalEvt.club_page_dismiss)
        
        else
            CommonHelper.ShowTips(i18NStr.Club_Join_Sucess)
        end
        self:OnClickSearch()
        self:RefreshClubInfo()
        self.list_view:ReloadDatas()
    end
end

function M:RefreshClubInfo()
    local elemsBinder = self.elemsBinder
    local data = self.select_club_data
    if data == nil then
        --置空
        elemsBinder.notEmpty:SetActive(false)
        return
    end
    elemsBinder.notEmpty:SetActive(true)
    if data.hasApplied then
        elemsBinder.joinBtn:SetActive(false)
    else
        elemsBinder.joinBtn:SetActive(true)
    end
  
    elemsBinder.clubName.text = data.name
    if data.declaration == "" then
        elemsBinder.clubDesc.text = i18NStr.Club_Des_Null 
    else
        elemsBinder.clubDesc.text = data.declaration
    end

    elemsBinder.lanVal.text = lanCode2Key[data.language]
    elemsBinder.lvVal.text = data.clubId
    elemsBinder.ldVal.text = data.presidentNickname
    elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.badgeId)
    elemsBinder.clubIcon.gameObject:SetActive(true)
    if elemsBinder.clubBg then
        elemsBinder.clubBg:SetActive(true)  
    end
    self.clubModel:SortTags(data.tags)
    for k, ele in pairs(self.tags_eles or {}) do  
        local tag_data = data.tags[k]
        if tag_data == nil then
            ele.go:SetActive(false)
        else
            ele.go:SetActive(true)
            ele.tagName.text = i18NStr["Club_Tags_"..tag_data]
        end
    end
    local key = Mode2Key[data.joinLimit.mode]
    elemsBinder.rkVal.text = i18NStr[key]

    if  data.joinLimit.mode == JoinLimitType.None then
        elemsBinder.rankInfo:SetActive(false)
    else
        elemsBinder.rankInfo:SetActive(true)
        local spr4 = self.uiResLoaderCmptCache:LoadRankedIcon(data.joinLimit.stage4, 4,false)
        local spr3 = self.uiResLoaderCmptCache:LoadRankedIcon(data.joinLimit.stage3, 3,false)
        local sprtw = self.uiResLoaderCmptCache:LoadRankedIcon(data.joinLimit.stageTw, 4,true)
        elemsBinder.icon1.sprite = spr4
        elemsBinder.icon2.sprite = spr3
        elemsBinder.icon3.sprite = sprtw
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.joinBtnTxt.text              = i18NStr.Club_Join_Button
    elemsBinder.ldTxt.text                   = i18NStr.Club_Position_1
    elemsBinder.lvTxt.text                   = i18NStr.Club_Info_ID
    elemsBinder.rkTxt.text                   = i18NStr.Club_Rank_limit
    elemsBinder.lanTxt.text                  = i18NStr.Club_Language_Use
    elemsBinder.rankReqTxt.text              = i18NStr.Club_Join_Check_2
    elemsBinder.appTxt.text                  = i18NStr.Club_Join_Check_1
    elemsBinder.actTxt.text                  = i18NStr.Club_Join_Show_List_Name_3
    elemsBinder.joinTxt.text                 = i18NStr.Club_Join_Show_List_Name_4
    elemsBinder.memberTxt.text               = i18NStr.Club_Join_Show_List_Name_2
    elemsBinder.nameTxt.text                 = i18NStr.Club_Join_Show_List_Name_1
    elemsBinder.searchInput.placeholder.text = i18NStr.Club_Join_Search
    elemsBinder.emptyTxt.text                = i18NStr.Club_Join_Empty_Show
    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        elemsBinder.rank1.text                   = "4P"
        elemsBinder.rank2.text                   = "/3P"
    else
        elemsBinder.rank1.text                   = i18NStr.PLAY_NAME_4
        elemsBinder.rank2.text                   = "/"..i18NStr.PLAY_NAME_3
    end
    elemsBinder.rank3.text                   = "/"..i18NStr.PLAY_NAME_7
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