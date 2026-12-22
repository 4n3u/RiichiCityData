--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local TimerTable  = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M          = class(UIViewBase)

local PlayGameState    = EnumDefine.PlayGameState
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

local ShowType = {
    Apply = 1, --申请
    Invite = 2,--邀请
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.friendModel          = GameModules.ModelMgr:GetModel(EModelType.Friend)
    self.list_view = UIListView.new(uiElemsBinder.listView, self.OnInitMemberItem, self.OnUpdateMemberItem, self)
    self.show_type          = 1
    self.onLineSpr          = nil
    self.offLineSpr         = nil
    self.agree_some_body    = false
    self.timerTable         = nil
    self.search_delay_timer = nil
end

--1 申请 2邀请
function M:OnShow(show_type)
    local uiElemsBinder = self.uiElemsBinder
    self.show_type = show_type
    if self.show_type == ShowType.Apply then
        uiElemsBinder.titleTxt.text = i18NStr.Club_Member_Apply
        self.clubModel:clubApplyList()
        uiElemsBinder.searchInput.gameObject:SetActive(false)
        uiElemsBinder.emptyTxt.text = i18NStr.Club_Apply_Tips_4
        uiElemsBinder.listViewRtf.sizeDelta = Vector3(1496.4, 693.0495, 0)
        uiElemsBinder.keepNode:SetActive(true)
    else
        uiElemsBinder.titleTxt.text = i18NStr.Club_Member_Invite
        self.clubModel:clubInviteSearch()
        uiElemsBinder.searchInput.gameObject:SetActive(true)
        uiElemsBinder.emptyTxt.text = i18NStr.Club_Join_Error_2
        uiElemsBinder.listViewRtf.sizeDelta = Vector3(1496.4, 759.7, 0)
        uiElemsBinder.keepNode:SetActive(false)
    end
    self.onLineSpr =  self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_di_zx")
    self.offLineSpr =  self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_di_lx")
    self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.searchBtn, self.OnClickSearch)
    UITools.AddSelfClickHandle(self,uiElemsBinder.cleanBtn,self.OnClickClean)
    UITools.AddInputValueChange(uiElemsBinder.searchInput.gameObject,function(value)
        self:OnInputChange(uiElemsBinder.searchInput,uiElemsBinder.cleanBtn)
    end)

    Event.AddSelfListener(self, NetEvt.clubApplyList, self.OnClubApplyList)
    Event.AddSelfListener(self, InternalEvt.friendList, self.OnFriendList)
    Event.AddSelfListener(self, NetEvt.clubAction, self.OnClubAction)
    Event.AddSelfListener(self, NetEvt.clubInviteSearch, self.OnClubInviteSearch)
    Event.AddSelfListener(self, InternalEvt.club_other_ctrl, self.OnClubOtherCtrl)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    self:StopSearchTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.agree_some_body then
        Event.Brocast(InternalEvt.club_agree_some_body)
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickSearch()
    local uiElemsBinder = self.uiElemsBinder
    local msg = uiElemsBinder.searchInput.text
    if msg == "" then
        self.clubModel:clubInviteSearch()
    else
        self.clubModel:clubInviteSearch(msg)
    end
end

function M:OnClickClean()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.searchInput.text = ""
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitMemberItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.agreeBtn, self.OnClickAgree, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.inviteBtn, self.OnClickInvite, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.rejectBtn, self.OnClickReject, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.head.gameObject, self.OnClickHead, item_info)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateMemberItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder

    elemsBinder.agreeBtn:SetActive(self.show_type == ShowType.Apply)
    elemsBinder.inviteBtn:SetActive(self.show_type == ShowType.Invite)
    elemsBinder.rejectBtn:SetActive(self.show_type == ShowType.Apply)
    elemsBinder.name.text = data.nickname
    elemsBinder.rank4Txt.text = i18NStr.Club_Member_List_3
    elemsBinder.rank3Txt.text = i18NStr.Club_Member_List_4
    elemsBinder.rankTaiTxt.text = i18NStr.Club_Member_List_5
    elemsBinder.aldTxt.text = i18NStr.Club_Manage_Invite_Finsh
    elemsBinder.inviteTxt.text = i18NStr.Club_Manage_Invite
    if self.show_type == ShowType.Invite then
        local elemsBinder = item_info.elemsBinder
        elemsBinder.name.text = data.nickname
        UIHelper.LoadRankedIcon(elemsBinder.icon4,data.fourLevel, 4,self.uiResLoaderCmptCache)
        UIHelper.LoadRankedIcon(elemsBinder.icon3,data.threeLevel, 3,self.uiResLoaderCmptCache)
        UIHelper.LoadRankedIcon(elemsBinder.iconTw,data.twLevel or 1, 4,self.uiResLoaderCmptCache,true)
        elemsBinder.title.sprite = self.uiResLoaderCmptCache:LoadTitle(data.titleID)
        CommonHelper.SetAvatarFrame(data.profileFrameID, elemsBinder.avatar.transform)

        if data.statusTime then
            local cur_state = data.currentStatus
            if cur_state == EnumDefine.PlayGameState.OffLine then
                elemsBinder.tagTxt.text = i18NStr.FR_STATE_3
                elemsBinder.tagBg.sprite = self.offLineSpr
                elemsBinder.stateTxt.text = DateUtil.GetTimeOffset(data.statusTime)
            else
                elemsBinder.tagTxt.text = i18NStr.FR_ONLINE
                elemsBinder.tagBg.sprite = self.onLineSpr
                elemsBinder.stateTxt.text = ""
            end
        else
            local offset = CommonHelper.GetCurrSrvTime() - (data.loginOutAt or 0)
            if data.online then 
                elemsBinder.tagBg.sprite = self.onLineSpr
                elemsBinder.tagTxt.text = i18NStr.FR_ONLINE
                elemsBinder.stateTxt.text = ""
            else
                elemsBinder.tagBg.sprite = self.offLineSpr
                elemsBinder.tagTxt.text = i18NStr.FR_STATE_3
                elemsBinder.stateTxt.text = DateUtil.GetTimeOffset(offset)
            end
        end
        elemsBinder.inviteAldBtn:SetActive(data.invited == true)
        elemsBinder.inviteBtn:SetActive(not data.invited)
        elemsBinder.head.sprite  = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    else
        local offset = CommonHelper.GetCurrSrvTime() - data.applyTime
        elemsBinder.tagBg.sprite = self.onLineSpr
        elemsBinder.rejectTxt.text = i18NStr.Club_Invite_Tips_3
        elemsBinder.agreeTxt.text = i18NStr.Club_Invite_Tips_4
        elemsBinder.stateTxt.text = DateUtil.GetTimeOffset(offset)
        elemsBinder.tagTxt.text = i18NStr.FR_REQ_TIME 
        elemsBinder.head.sprite  = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
        UIHelper.LoadRankedIcon(elemsBinder.icon4,data.fourLevel, 4,self.uiResLoaderCmptCache)
        UIHelper.LoadRankedIcon(elemsBinder.icon3,data.threeLevel, 3,self.uiResLoaderCmptCache)
        UIHelper.LoadRankedIcon(elemsBinder.iconTw,data.twLevel or 1 , 4,self.uiResLoaderCmptCache,true)
        CommonHelper.LoadTitle(elemsBinder.title, data.titleID, self.uiResLoaderCmptCache)
        CommonHelper.SetAvatarFrame(data.profileFrameID, elemsBinder.avatar.transform) 
    end
end

function M:OnClickAgree(go,item_info)

    local data = item_info.data
    if data == nil then
        return
    end
    local my_club_data = self.clubModel:GetMyClubData()
    if my_club_data == nil then
        return
    end
    local targetId = data.userId
    local clubId = my_club_data.clubId
    self.clubModel:clubAction(ClubAction.AgreeApply,targetId,clubId)
end

function M:OnClickReject(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local my_club_data = self.clubModel:GetMyClubData()
    if my_club_data == nil then
        return
    end
    local targetId = data.userId
    local clubId =  my_club_data.clubId
    self.clubModel:clubAction(ClubAction.RejectApply,targetId,clubId)
end

function M:OnClickInvite(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local my_club_data = self.clubModel:GetMyClubData()
    if my_club_data == nil then
        return
    end
    local targetId = nil
    local clubId = my_club_data.clubId
    if data.observeGamePlay then
        --来自好友的数据
        targetId = data.userID
    else
        targetId = data.userId
    end
    self.clubModel:clubAction(ClubAction.Invite,targetId,clubId)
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

function M:OnClubApplyList(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    self:SortQList(data.list)
    self.list_view:UpdateListData(data.list)
    uiElemsBinder.emptyNode:SetActive(#data.list <= 0)
    local content = i18NStr.Club_Apply_Tips_7 or "%s/%s"
    uiElemsBinder.keepTxt.text = string.format(content,#data.list,data.applyLimit)
end

function M:OnClubInviteSearch(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    self:SortSList(data)
    self.list_view:UpdateListData(data)
    uiElemsBinder.emptyNode:SetActive(#data <= 0)
    if req_data.content == nil or req_data.content == "" then
        uiElemsBinder.emptyTxt.text = i18NStr.Club_Join_Error_2
    else
        uiElemsBinder.emptyTxt.text = i18NStr.FR_FIND_EMPTY
    end
end

function M:OnClubOtherCtrl()
    if self.show_type == ShowType.Apply then
        self.clubModel:clubApplyList()
    end
end

function M:OnFriendList(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    self:SortFList(data.friendList)
    self.list_view:UpdateListData(data.friendList)
    uiElemsBinder.emptyNode:SetActive(#data.friendList <= 0)
end

function M:OnClubAction(data,req_data)
    if req_data.action == ClubAction.RejectApply then
        CommonHelper.ShowTips(i18NStr.Club_Apply_Tips_2)
        self.clubModel:clubApplyList()
    end

    if req_data.action == ClubAction.AgreeApply then
        CommonHelper.ShowTips(i18NStr.Club_Apply_Pass)
        self.clubModel:clubApplyList()
        self.clubModel:clubMyInfo()
        self.agree_some_body = true
    end
    
    if req_data.action == ClubAction.Invite then
        CommonHelper.ShowTips(i18NStr.Club_Manage_Invite_Sent)
        self.list_view:ReloadDatas()
    end
end
    
function M:SortFList(list)

    table.sort(list,function(a,b)
        local state_a = a.currentStatus
        local state_b = b.currentStatus
        if state_a == PlayGameState.Leisure then
            if state_b == PlayGameState.OffLine then
                return true
            elseif state_b == PlayGameState.Playing then
                return true
            elseif state_b == PlayGameState.Leisure then

                if a.createTime > b.createTime then
                    return false
                elseif a.createTime < b.createTime then
                    return true
                else
                    return a.userID > b.userID
                end
            end
        elseif state_a == PlayGameState.Playing then
            if state_b == PlayGameState.OffLine then
                return true
            elseif state_b == PlayGameState.Playing then
                return a.statusTime < b.statusTime
            elseif state_b == PlayGameState.Leisure then
                return false
            end
        elseif state_a == PlayGameState.OffLine then
            if state_b == PlayGameState.OffLine then
                return a.statusTime < b.statusTime
            elseif state_b == PlayGameState.Playing then
                return false
            elseif state_b == PlayGameState.Leisure then
                return false
            end
        end
    end)
end

function M:SortSList(list)

    table.sort(list,function(a,b)
        local state_a = a.online
        local state_b = b.online
        local offset_a = CommonHelper.GetCurrSrvTime() - a.loginOutAt
        local offset_b = CommonHelper.GetCurrSrvTime() - b.loginOutAt
        if state_a == true then
            if state_b == false then
                return true
            else
                if offset_a > offset_b then
                    return false
                elseif offset_a < offset_b then
                    return true
                else
                    return false
                end
            end
        elseif state_a == false then
            if state_b == false then
                return offset_b > offset_a
            else
                return false
            end
        end
    end)
end

function M:SortQList(list)
    table.sort(list,function(a,b)
        local offset_a = CommonHelper.GetCurrSrvTime() - a.applyTime
        local offset_b = CommonHelper.GetCurrSrvTime() - b.applyTime
        return offset_a < offset_b
    end)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.searchInput.placeholder.text = i18NStr.FR_INPUT_TIP

end

return M

