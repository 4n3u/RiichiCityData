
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
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.ctrlBinder           = nil
    self.list_view            = nil
    self.cur_ctrl_data        = nil
    self.timerTable           = nil
    self.pos_tags_sprite      = {}
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.upSpr                = nil
    self.downSpr              = nil
    self.notSpr               = nil
    self.cur_club_id          = nil    
    self.onLineSpr            = nil
    self.offLineSpr           = nil
    self.select_idx           = 0
    self.total_height         = 0
    self.sortSprList          = {}
    self.sort_2_flag          = {
        [1] = false,
        [2] = false,
        [3] = false,
        [4] = false,
        [5] = false,
        [6] = false,
    }
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    local my_club_data = self.clubModel:GetMyClubData()
    self.ctrlBinder = CommonHelper.GetUIElemBinder(elemsBinder.ctrlNode)
    self.list_view = UIListView.new(elemsBinder.listView, self.OnInitMemberItem, self.OnUpdateMemberItem, self)
    self.pos_tags_sprite[1] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_1")
    self.pos_tags_sprite[2] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_2")
    self.pos_tags_sprite[3] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_3")
    self.pos_tags_sprite[4] = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_zw_4")
    self.timerTable = TimerTable.new()
    self.cur_club_id = my_club_data.clubId
    self.upSpr   = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_icon2")
    self.downSpr = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_icon3")
    self.notSpr  = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_icon1")
    self.onLineSpr =  self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_di_zx")
    self.offLineSpr =  self.uiResLoaderCmptCache:LoadAtlasSpr("ClubMenber","center_piyolist_item1_di_lx")
    self.sortSprList = {
        elemsBinder.fourSort,
        elemsBinder.threeSort,
        elemsBinder.taiSort,
        elemsBinder.weekSort,
        elemsBinder.totalSort,
        elemsBinder.memberSort,
    }
  
    self.parent:RegisterRed(RedEnumDefine.RedName.ClubApplyBtn,elemsBinder.applyReddot)
    self:RefreshCtrlBtn()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.applyBtn, self.OnClickApply)
    UITools.AddSelfClickHandle(self, elemsBinder.logBtn, self.OnClickLog)
    UITools.AddSelfClickHandle(self, elemsBinder.mgrBtn, self.OnClickMgr)
    UITools.AddSelfClickHandle(self, elemsBinder.memberBtn, self.OnClickMember)
    UITools.AddSelfClickHandle(self, elemsBinder.exitBtn, self.OnClickExit)
    UITools.AddSelfClickHandle(self, elemsBinder.disbandBtn, self.OnClickDisBand)
    

    UITools.AddSelfClickHandle(self, elemsBinder.fourTxt.gameObject, self.OnClickSort,1)
    UITools.AddSelfClickHandle(self, elemsBinder.threeTxt.gameObject, self.OnClickSort,2)
    UITools.AddSelfClickHandle(self, elemsBinder.taiTxt.gameObject, self.OnClickSort,3)
    UITools.AddSelfClickHandle(self, elemsBinder.weekTxt.gameObject, self.OnClickSort,4)
    UITools.AddSelfClickHandle(self, elemsBinder.totalText.gameObject, self.OnClickSort,5)
    UITools.AddSelfClickHandle(self, elemsBinder.memberTxt.gameObject, self.OnClickSort,6)

    local ctrlBinder = self.ctrlBinder
    UITools.AddSelfClickHandle(self, ctrlBinder.transBtn, self.OnClickTrans)
    UITools.AddSelfClickHandle(self, ctrlBinder.leaveBtn, self.OnClickLeave)
    UITools.AddSelfClickHandle(self, ctrlBinder.adjustBtn, self.OnClickAdjust)
    UITools.AddSelfClickHandle(self, ctrlBinder.makeBtn, self.OnClickMake)

    Event.AddSelfListener(self, InternalEvt.club_mask_event_trigger, self.OnClubMaskEventTrigger)
    Event.AddSelfListener(self, InternalEvt.club_transfer_ledder,self.OnClubTransferLedder)
    Event.AddSelfListener(self, InternalEvt.club_agree_some_body,self.OnClubAgreeSomeBody)
    Event.AddSelfListener(self, NetEvt.clubMemberList, self.OnClubMemberList)
    Event.AddSelfListener(self, NetEvt.clubAction, self.OnClubAction)
    Event.AddSelfListener(self, NetEvt.clubSetRole, self.OnClubSetRole)
    Event.AddSelfListener(self, NetEvt.clubMyInfo, self.OnClubMyInfo)
    Event.AddSelfListener(self, NetEvt.cmd_club_notify, self.OnCmdClubNotify)
end

function M:RefreshCtrlBtn()
    local elemsBinder = self.elemsBinder
    local ctrlBinder = self.ctrlBinder
    local my_club_data = self.clubModel:GetMyClubData()
    local my_role = my_club_data.myRole

    if my_role == ClubRole.President then
        --社长
        elemsBinder.mgrBtn:SetActive(true)
        elemsBinder.applyBtn:SetActive(true)
        elemsBinder.disbandBtn:SetActive(true)
        elemsBinder.memberBtn:SetActive(true)
        elemsBinder.exitBtn:SetActive(false)
        --控制
        ctrlBinder.transBtn:SetActive(true)
        ctrlBinder.leaveBtn:SetActive(true)
        ctrlBinder.adjustBtn:SetActive(true)
        ctrlBinder.makeBtn:SetActive(true)
    end 

    if my_role == ClubRole.VicePresident or my_role == ClubRole.Admin then
        --副社长
        elemsBinder.mgrBtn:SetActive(true)
        elemsBinder.applyBtn:SetActive(true)
        elemsBinder.disbandBtn:SetActive(false)
        elemsBinder.memberBtn:SetActive(true)
        elemsBinder.exitBtn:SetActive(true)
        --控制
        ctrlBinder.transBtn:SetActive(false)
        ctrlBinder.leaveBtn:SetActive(true)
        ctrlBinder.adjustBtn:SetActive(true)
        ctrlBinder.makeBtn:SetActive(true)
    end

    if  my_role == ClubRole.Admin then--
        --管理
        elemsBinder.exitBtn:SetActive(true)
        elemsBinder.mgrBtn:SetActive(true)
        elemsBinder.applyBtn:SetActive(true)
        elemsBinder.disbandBtn:SetActive(false)
        elemsBinder.memberBtn:SetActive(true)
        --控制
        ctrlBinder.transBtn:SetActive(false)
        ctrlBinder.leaveBtn:SetActive(true)
        ctrlBinder.adjustBtn:SetActive(false)
        ctrlBinder.makeBtn:SetActive(true)
    end


    if my_role == ClubRole.Member then
        --成员
        elemsBinder.exitBtn:SetActive(true)
        elemsBinder.mgrBtn:SetActive(false)
        elemsBinder.applyBtn:SetActive(false)
        elemsBinder.disbandBtn:SetActive(false)
        elemsBinder.memberBtn:SetActive(true)

        --控制
        ctrlBinder.transBtn:SetActive(false)
        ctrlBinder.leaveBtn:SetActive(false)
        ctrlBinder.adjustBtn:SetActive(false)
        ctrlBinder.makeBtn:SetActive(true)      
    end

end

function M:InitData()
    local flag = self.sort_2_flag[self.select_idx]
    if flag == nil then
        flag = false
    end
    self.clubModel:clubMemberList(self.select_idx,flag)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    if flag then
        self:InitData()
    end
end

function M:OnClickSort(go,idx)
    self.sort_2_flag[idx] = not self.sort_2_flag[idx]

    if idx == 6 and self.sort_2_flag[idx] == false then
        self.clubModel:clubMemberList(0,false)
    else
        self.clubModel:clubMemberList(idx,self.sort_2_flag[idx])
    end

    self.select_idx = idx
    for k,spr in pairs(self.sortSprList or {}) do
        if k == idx then
            if self.sort_2_flag[idx] then
                spr.sprite = self.upSpr
            else
                spr.sprite = self.downSpr
            end
        else
            spr.sprite = self.notSpr
        end
    end
end

function M:IsActive()
    return self.go.activeSelf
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

function M:OnClubMaskEventTrigger()
    if self.ctrlBinder.go.activeSelf then
        self.timerTable:Append(function ()
            self.ctrlBinder.go:SetActive(false)
        end,0.2,1)
    end    
end

function M:OnClubTransferLedder()
    if self:IsActive() then
        self:InitData()
    end
end

function M:OnClubAgreeSomeBody()
    if self:IsActive() then
        self:InitData()
    end
end

function M:OnClickApply()
    UIHelper.ShowView(UIViewDef.ClubReq,1)
end

function M:OnClickLog()
    UIHelper.ShowView(UIViewDef.ClubLog)
end

function M:OnClickMgr()
    UIHelper.ShowView(UIViewDef.ClubMgr)
end

function M:OnClickMember()
    UIHelper.ShowView(UIViewDef.ClubReq,2)
end

function M:OnClickExit()

    local msg = i18NStr.Club_Member_Confirm_4
    CommonHelper.ShowConfirm(msg,function ()
        self.clubModel:clubAction(ClubAction.Quit)
    end)
end

function M:OnClickDisBand()
    local msg = i18NStr.Club_Member_Confirm_5
    CommonHelper.ShowConfirm(msg,function ()
        self.clubModel:clubAction(ClubAction.Disband)
    end)
end


function M:OnInitMemberItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.ctrlBtn, self.OnClickCtrlItem, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.head.gameObject, self.OnClickHead, item_info)
    return item_info
end

function M:OnUpdateMemberItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.leaderName.text = data.nickname
    elemsBinder.activeVal.text = data.weeklyActivity
    elemsBinder.totalVal.text = data.totalActivity
    local role_key = Role2Key[data.role]
    elemsBinder.roleName.text = i18NStr[role_key]
    elemsBinder.roleBg.sprite = self.pos_tags_sprite[data.role]
    elemsBinder.head.sprite  = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.profileFrameID, elemsBinder.avatar.transform) 

    UIHelper.LoadRankedIcon(elemsBinder.icon4,data.fourLevel, 4,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.icon3,data.threeLevel, 3,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.iconTw,data.twLevel, 4,self.uiResLoaderCmptCache,true)

    if data.online then
        elemsBinder.stageBg.sprite = self.onLineSpr
        elemsBinder.stateTxt.text = i18NStr.FR_ONLINE
        elemsBinder.onLineTxt.text = ""
    else
        elemsBinder.stageBg.sprite = self.offLineSpr
        elemsBinder.stateTxt.text = i18NStr.FR_STATE_3
        local offset = os.time() - data.loginOutAt
        elemsBinder.onLineTxt.text = DateUtil.GetTimeOffset(offset)
    end

    --对自己没有ctrl按钮
    elemsBinder.ctrlBtn:SetActive(self.my_user_id ~= data.userId)
    local my_club_data = self.clubModel:GetMyClubData()
    --如果我是成员对方又是我的朋友，没有控制按钮
    if my_club_data.myRole == ClubRole.Member and data.isFriend then
        elemsBinder.ctrlBtn:SetActive(false)
    end

    if my_club_data.myRole >= data.role and data.isFriend then
        --职位比我大，且是朋友，没有操作
        elemsBinder.ctrlBtn:SetActive(false) 
    end

    if data_idx % 2 == 0 then
        elemsBinder.bg1:SetActive(true)
        elemsBinder.bg2:SetActive(false)
        elemsBinder.bg3:SetActive(false)
    else
        elemsBinder.bg1:SetActive(false)
        elemsBinder.bg3:SetActive(false)
        elemsBinder.bg2:SetActive(true)
    end

    --自己
    if self.my_user_id == data.userId then
        elemsBinder.bg1:SetActive(false)
        elemsBinder.bg2:SetActive(false)
        elemsBinder.bg3:SetActive(true)
    end

end

function M:OnClickCtrlItem(go,item_info)
    local ctrlBinder = self.ctrlBinder
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    ctrlBinder.go.transform.position = pos
    local origin_pos = ctrlBinder.rtf.anchoredPosition
   
    local is_active = ctrlBinder.go.activeSelf
    local data = item_info.data
    ctrlBinder.go:SetActive(not is_active)
    self.cur_ctrl_data = data
    if data.isFriend then
        ctrlBinder.makeBtn:SetActive(false)
    else
        ctrlBinder.makeBtn:SetActive(true)
    end
    local my_club_data = self.clubModel:GetMyClubData()
    local my_role = my_club_data.myRole
    if my_role >= data.role then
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
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
end

function M:OnClubMemberList(_,req_data)
    local elemsBinder = self.elemsBinder
    local data = self.clubModel:GetMemberData()
    if data == nil then
        return
    end
    self.list_view:UpdateListData(data.list)
    elemsBinder.emptyNode:SetActive(#data.list <= 0)
end

function M:OnClubAction(data,req_data)

    if not self:IsActive() then
        return
    end
    local elemsBinder = self.elemsBinder
    if req_data.action == ClubAction.Quit then
        --退出社团
        CommonHelper.ShowTips(i18NStr.Club_Member_Sucess_2)
        Event.Brocast(InternalEvt.club_page_dismiss)
    end

    if req_data.action == ClubAction.Disband then
        --解散社团
        Event.Brocast(InternalEvt.club_page_dismiss)
    end

    if req_data.action == ClubAction.Kick then
        --请离
        local data = self.clubModel:GetMemberData()
        if data == nil then
            return
        end
        CommonHelper.ShowTips(i18NStr.Club_Member_Finsh_1)
        self.list_view:UpdateListData(data.list)
        elemsBinder.emptyNode:SetActive(#data.list <= 0)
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

function M:OnClubMyInfo()
    self:RefreshCtrlBtn()
end

function M:OnCmdClubNotify(data)
    if self:IsActive() then
        if data.type == 5 then
            --职位变更
            self:InitData()
        end
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.applyTxt.text = i18NStr.Club_Member_Apply
    elemsBinder.mgrTxt.text = i18NStr.Club_Member_Manage
    elemsBinder.logTxt.text = i18NStr.Club_Log
    elemsBinder.memberTxt2.text = i18NStr.Club_Member_Invite
    elemsBinder.exitTxt.text = i18NStr.Club_Member_Quit
    elemsBinder.disbandTxt.text = i18NStr.Club_Member_Dissolve
    --header
    elemsBinder.totalText.text = i18NStr.Club_Member_List_2
    elemsBinder.weekTxt.text = i18NStr.Club_Member_List_1
    elemsBinder.taiTxt.text = i18NStr.Club_Member_List_5
    elemsBinder.threeTxt.text = i18NStr.Club_Member_List_4
    elemsBinder.fourTxt.text = i18NStr.Club_Member_List_3
    elemsBinder.memberTxt.text = i18NStr.Club_Rank_Player

    local ctrlBinder = self.ctrlBinder
    ctrlBinder.transTxt.text = i18NStr.Club_Member_Transfer
    ctrlBinder.leaveTxt.text = i18NStr.Club_Member_Leave
    ctrlBinder.adJustTxt.text = i18NStr.Club_Member_Adjust
    ctrlBinder.makeTxt.text = i18NStr.Club_Member_Add

    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        elemsBinder.totalText.fontSize = 27
        elemsBinder.weekTxt.fontSize = 27
        elemsBinder.taiTxt.fontSize = 27
        elemsBinder.threeTxt.fontSize = 27
        elemsBinder.fourTxt.fontSize = 27
        elemsBinder.memberTxt.fontSize = 27
    else
        elemsBinder.totalText.fontSize = 29
        elemsBinder.weekTxt.fontSize = 29
        elemsBinder.taiTxt.fontSize = 29
        elemsBinder.threeTxt.fontSize = 29
        elemsBinder.fourTxt.fontSize = 29
        elemsBinder.memberTxt.fontSize = 29
    end



end

function M:Destroy()
    Event.RemoveSelfListener(self)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M