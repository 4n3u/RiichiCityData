
local M           = class()
local UIListView  = require "UIView/Common/UIListView"
local TimerTable  = require "Common/TimerTable"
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

local ClubRole = {
    President     = 1, -- 社长
    VicePresident = 2, -- 副社长
    Admin         = 3, -- 管理
    Member        = 4, -- 普通社员
}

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
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.list_view            = nil
    self.headerBinder         = nil
    self.myBinder             = nil
    self.cur_sort_idx         = 0
    self.ctrlBinder           = nil
    self.cur_sort_down        = true --降序
    self.cur_ctrl_data        = nil
    self.timerTable           = nil
    self.cur_club_id          = nil    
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
    self.timerTable = TimerTable.new()
    local my_club_data = self.clubModel:GetMyClubData()
    self.cur_club_id = my_club_data.clubId
    self.ctrlBinder = CommonHelper.GetUIElemBinder(elemsBinder.ctrlNode)
    self.list_view = UIListView.new(elemsBinder.listView, self.OnInitClubItem, self.OnUpdateClubItem, self)
    self:RefreshCtrlBtn()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    local myBinder = self.myBinder
    UITools.AddSelfClickHandleSafe(self,elemsBinder.sortBtn,self.OnClickSort)
    UITools.AddSelfClickHandleSafe(self,elemsBinder.sortArrowBtn,self.OnClickSortArrow)
    UITools.AddSelfClickHandleSafe(self,myBinder.head.gameObject,self.OnClickMyHead)


    
    local ctrlBinder = self.ctrlBinder
    UITools.AddSelfClickHandle(self, ctrlBinder.transBtn, self.OnClickTrans)
    UITools.AddSelfClickHandle(self, ctrlBinder.leaveBtn, self.OnClickLeave)
    UITools.AddSelfClickHandle(self, ctrlBinder.adjustBtn, self.OnClickAdjust)
    UITools.AddSelfClickHandle(self, ctrlBinder.makeBtn, self.OnClickMake)
    Event.AddSelfListener(self, NetEvt.clubMyInfo, self.OnClubMyInfo)
    Event.AddSelfListener(self, NetEvt.clubSetRole, self.OnClubSetRole)
    Event.AddSelfListener(self, NetEvt.clubAction, self.OnClubAction)
    Event.AddSelfListener(self, NetEvt.clubSeasonMemberRank, self.OnClubSeasonMemberRank)
    Event.AddSelfListener(self, InternalEvt.club_mask_event_trigger, self.OnClubMaskEventTrigger)
end

function M:InitData()
    self.clubModel:clubSeasonMemberRank(self.cur_sort_idx)
end



function M:RefreshCtrlBtn()
    local elemsBinder = self.elemsBinder
    local ctrlBinder = self.ctrlBinder
    local my_club_data = self.clubModel:GetMyClubData()
    local my_role = my_club_data.myRole

    if my_role == ClubRole.President then
        --社长
        --控制
        ctrlBinder.transBtn:SetActive(true)
        ctrlBinder.leaveBtn:SetActive(true)
        ctrlBinder.adjustBtn:SetActive(true)
        ctrlBinder.makeBtn:SetActive(true)
    end 

    if my_role == ClubRole.VicePresident or my_role == ClubRole.Admin then
        --副社长
        --控制
        ctrlBinder.transBtn:SetActive(false)
        ctrlBinder.leaveBtn:SetActive(true)
        ctrlBinder.adjustBtn:SetActive(true)
        ctrlBinder.makeBtn:SetActive(true)
    end

    if  my_role == ClubRole.Admin then--
        --管理
        --控制
        ctrlBinder.transBtn:SetActive(false)
        ctrlBinder.leaveBtn:SetActive(true)
        ctrlBinder.adjustBtn:SetActive(false)
        ctrlBinder.makeBtn:SetActive(true)
    end
    if my_role == ClubRole.Member then
        --成员
        --控制
        ctrlBinder.transBtn:SetActive(false)
        ctrlBinder.leaveBtn:SetActive(false)
        ctrlBinder.adjustBtn:SetActive(false)
        ctrlBinder.makeBtn:SetActive(true)      
    end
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
    UITools.AddSelfClickHandleSafe(self, elemsBinder.ctrlBtn, self.OnClickCtrlItem, item_info)
    item_info.elemsBinder = elemsBinder
    return item_info    
end

function M:OnUpdateClubItem(item_info, data, data_idx)   
    local elemsBinder = item_info.elemsBinder
    local member = data.member
    --对自己没有ctrl按钮
    elemsBinder.ctrlBtn:SetActive(self.my_user_id ~= member.userId)
    local my_club_data = self.clubModel:GetMyClubData()
    --如果我是成员对方又是我的朋友，没有控制按钮
    if my_club_data.myRole == ClubRole.Member and member.isFriend then
        elemsBinder.ctrlBtn:SetActive(false)
    end
    
    if my_club_data.myRole >= member.role and member.isFriend then
        --职位比我大，且是朋友，没有操作
        elemsBinder.ctrlBtn:SetActive(false) 
    end

    elemsBinder.activeVal.text = data.score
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

function M:OnClubSeasonMemberRank(_,req_data)
    local elemsBinder = self.elemsBinder
    local data = self.clubModel:GetClubSeasonMbData()
    if data == nil then
        return
    end
    self:ClientSortList(data.items)
    self.list_view:UpdateListData(data.items)
    elemsBinder.emptyNode:SetActive(#data.items <= 0)
    self:RefreshMyInfo(data.self,#data.items)
end

function M:OnClubMaskEventTrigger()
    if self.ctrlBinder.go.activeSelf then
        self.timerTable:Append(function ()
            self.ctrlBinder.go:SetActive(false)
        end,0.2,1)
    end    
end


function M:OnClubMyInfo()
    self:RefreshCtrlBtn()
end

function M:OnClubAction(data,req_data)
    if not self:IsActive() then
        return
    end

    local elemsBinder = self.elemsBinder
    if req_data.action == ClubAction.Kick then
        --请离
        local data = self.clubModel:GetClubSeasonMbData()
        if data == nil then
            return
        end
        CommonHelper.ShowTips(i18NStr.Club_Member_Finsh_1)
        self.list_view:UpdateListData(data.items)
        elemsBinder.emptyNode:SetActive(#data.items <= 0)
    end

    if req_data.action == ClubAction.Transfer then
        CommonHelper.ShowTips(i18NStr.Club_Member_Sucess_1)
        self:RefreshCtrlBtn()
        self.list_view:ReloadDatas()
    end
end

function M:OnClubSetRole(data,req_data)
    if not self:IsActive() then
        return
    end
    if not UIHelper.IsViewShow(UIViewDef.ClubMgr) then
        CommonHelper.ShowTips(i18NStr.Club_Manage_Finsh_1)
    end
    self.list_view:ReloadDatas()
end

function M:RefreshMyInfo(data,count)
    if data == nil then
        return
    end
    if count <= 0 then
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
    myBinder.activeVal.text = data.score
    myBinder.name.text = member.nickname
    myBinder.title.sprite =  self.uiResLoaderCmptCache:LoadTitle(member.titleID)

end

function M:OnClickCtrlItem(go,item_info)
    local ctrlBinder = self.ctrlBinder
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    ctrlBinder.go.transform.position = pos
    local origin_pos = ctrlBinder.rtf.anchoredPosition
   
    local is_active = ctrlBinder.go.activeSelf
    local data = item_info.data
    local member = data.member

    ctrlBinder.go:SetActive(not is_active)
    self.cur_ctrl_data = member

    if data.isFriend then
        ctrlBinder.makeBtn:SetActive(false)
    else
        ctrlBinder.makeBtn:SetActive(true)
    end

    local my_club_data = self.clubModel:GetMyClubData()
    local my_role = my_club_data.myRole
    if my_role >= member.role then
        --如果我的职位比他小
        ctrlBinder.leaveBtn:SetActive(false)
        ctrlBinder.adjustBtn:SetActive(false)
    else
        --我的职位比他大
        if my_role < ClubRole.Admin then
            ctrlBinder.leaveBtn:SetActive(true)
            ctrlBinder.adjustBtn:SetActive(true)
        elseif my_role == ClubRole.Admin then
            ctrlBinder.leaveBtn:SetActive(true)
            ctrlBinder.adjustBtn:SetActive(false)
        else
            ctrlBinder.leaveBtn:SetActive(false)
            ctrlBinder.adjustBtn:SetActive(false)
        end
    end

    local flip_y = false
    --y轴位置够不够
    csharp.Util.ForceRebuildLayoutImmediate(ctrlBinder.bgRtf)
    csharp.Util.ForceRebuildLayoutImmediate(self.elemsBinder.maskRtf)
    self.total_height = self.elemsBinder.maskRtf.rect.height / 2
    
    local h = ctrlBinder.bgRtf.rect.height
    if  origin_pos.y < 0 and math.abs(origin_pos.y) + h > self.total_height then
        flip_y = true
    end
    ctrlBinder.bg1:SetActive(not flip_y)
    ctrlBinder.bg2:SetActive(flip_y)
    if flip_y then
        origin_pos.y = origin_pos.y + h + 60
        ctrlBinder.rtf.anchoredPosition = origin_pos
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

function M:OnClickSort()
    UIHelper.ShowView(UIViewDef.ClubSortFilter,self.cur_sort_idx,function (idx)
        if idx ~= self.cur_sort_idx then
            self.cur_sort_idx = idx  
            self.clubModel:clubSeasonMemberRank(self.cur_sort_idx)
            self:RefreshSortName()
        end
    end)
end

function M:RefreshSortName()
    local elemsBinder = self.elemsBinder
    local key = sort_2_name[self.cur_sort_idx] or ""
    elemsBinder.sortTxt.text = i18NStr[key]
    local spr_name = self.cur_sort_down and "center_icon3" or "center_icon2"
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber",spr_name)
end

function M:OnClickSortArrow()
    self.cur_sort_down = not self.cur_sort_down
    self:RefreshSortName()
    local data = self.clubModel:GetClubSeasonMbData()
    if data == nil then
        return
    end
    self:ClientSortList(data.items)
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


function M:OnClickMyHead(go)
    UIHelper.ShowView(UIViewDef.PersonalPopup, self.my_user_id)
end


function M:OnClickTrans()
    --转让
    local targetId = self.cur_ctrl_data.userId
    local msg = string.format(i18NStr.Club_Member_Confirm_3,self.cur_ctrl_data.nickname)
    CommonHelper.ShowConfirm(msg,function ()
        self.clubModel:clubAction(ClubAction.Transfer,targetId,self.cur_club_id)
    end)
end

function M:OnClickLeave()
    --请离
    local targetId = self.cur_ctrl_data.userId
    local msg = string.format(i18NStr.Club_Member_Confirm_2,self.cur_ctrl_data.nickname)
    CommonHelper.ShowConfirm(msg,function ()
        self.clubModel:clubAction(ClubAction.Kick,targetId,self.cur_club_id)
    end)
end

function M:OnClickAdjust()
    UIHelper.ShowView(UIViewDef.ClubPosition,self.cur_ctrl_data,function (newRole)
        self.clubModel:clubSetRole(self.cur_ctrl_data.userId,newRole)
    end)
end

function M:OnClickMake()
    local friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend) 
    local my_user_base_data = self.playerModel:GetMyUserBaseData()
    local friendID = self.cur_ctrl_data.userId
    local show_nick_name = self.cur_ctrl_data.nickname
    friendModel:friendApply(friendID,nil,show_nick_name)
end


function M:UpdateLanguage()
    local headerBinder = self.headerBinder
    local elemsBinder = self.elemsBinder
    headerBinder.titleTxt.text   = i18NStr.title_title_name
    headerBinder.rankTxt.text    = i18NStr.Club_Rank_Tab_3
    headerBinder.playerTxt.text  = i18NStr.Club_Rank_Player
    elemsBinder.emptyTxt.text  = i18NStr.PERSONAL_DATA_EMPTY

    local ctrlBinder = self.ctrlBinder
    ctrlBinder.transTxt.text = i18NStr.Club_Member_Transfer
    ctrlBinder.leaveTxt.text = i18NStr.Club_Member_Leave
    ctrlBinder.adJustTxt.text = i18NStr.Club_Member_Adjust
    ctrlBinder.makeTxt.text = i18NStr.Club_Member_Add
end

function M:Destroy()
    Event.RemoveSelfListener(self)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M