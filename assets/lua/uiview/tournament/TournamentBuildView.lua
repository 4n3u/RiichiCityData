--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/27 20:33:39
    Comment: 自建賽主界面
]]
local UIToggleComp = require "UIView/Common/UIToggleComp"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local multi_toggle_colors = {
    [1] = Color.New(39 / 255, 76 / 255, 117 / 255),
    [2] = Color.New(1, 1, 1),
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.origin_root = nil
    self.is_active_plan = false
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, multi_toggle_colors, self.OnTabChange, self)
end

function M:OnInitChildView()
    
    self.mainPageView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildMainPage,
        self.uiElemsBinder.page_roots[1]
    )
    self.watchView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildWatch,
        self.uiElemsBinder.page_roots[2]
    )
    self.logView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildLog,
        self.uiElemsBinder.page_roots[3]
    )
    self.manageView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildManage,
        self.uiElemsBinder.page_roots[4]
    )

    self.buildRoleManageView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildRoleManage,
        self.uiElemsBinder.page_roots[5]
    )

    self.rolePlanView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildRolePlan,
        self.uiElemsBinder.rolePlanPanel
    )

    self.teamView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildTeamPlan,
        self.uiElemsBinder.page_roots[7]
    )

    self.teamRankView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildTeamRank,
        self.uiElemsBinder.page_roots[8]
    )

    self.rankView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.BuildRank,
        self.uiElemsBinder.page_roots[9]
    )

    self.child_views = {}
    self.child_views[1] = self.mainPageView
    self.child_views[2] = self.watchView
    self.child_views[3] = self.logView
    self.child_views[4] = self.manageView
    self.child_views[5] = self.buildRoleManageView
    self.child_views[6] = self.rolePlanView
    self.child_views[7] = self.teamView
    self.child_views[8] = self.teamRankView
    self.child_views[9] = self.rankView
  
    --这里做切换
    -- 邀请制 && 指定顺序
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local cur_enter_build_data = matchModel:GetCurBuildData()
    local matchInfo = cur_enter_build_data.matchInfo  
end

function M:OnShow(select_tab_idx,viewDef,viewParam,isJump)
    self.isJump = isJump
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    if select_tab_idx == nil then
        select_tab_idx = 1
    end
    self.viewDef = viewDef;
    self.viewParam = viewParam;
    self:OnTabChange(select_tab_idx)
    self.tab_comp:SetSelect(select_tab_idx)
    local uiElemsBinder = self.uiElemsBinder
    local cur_enter_build_data = matchModel:GetCurBuildData()
    if cur_enter_build_data ~= nil then
        self:UpdateBuildData(cur_enter_build_data)
    end
    self.is_leave_match = nil
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.copy_btn, self.OnClickCopyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.follow_btn, self.OnClickFollow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.un_follow_btn, self.OnClickUnFollow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.setBtn, self.OnClickSet)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickTip)

    Event.AddSelfListener(self, NetEvt.collectSelfBuild, self.OnCollectSelfBuild)
    Event.AddSelfListener(self, NetEvt.resetSelfMatch, self.OnResetSelfMatch)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.cmd_kick_out_self, self.OnCMDKickOutSelf)

    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)
    Event.AddSelfListener(self, NetEvt.cmd_self_del_inform,self.OnCmdSelfDelInform)
    Event.AddSelfListener(self, NetEvt.delSelfBuild,self.OnDelSelfBuild)


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.select_tab_idx = nil
    if not self.is_leave_match then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:leaveSelfBuild(cur_enter_build_data.matchID)
        self.is_leave_match = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    if self.rolePlanView then
        --编辑未保存
       if self.rolePlanView.is_editor and self.is_active_plan then
            CommonHelper.ShowConfirm(i18NStr.CUSTOM_MATCH_PLAN_QUIT_CHECK,function()
                self:Close()
                if self.viewDef == nil then
                    UIHelper.ShowView(UIViewDef.TournamentBuildHall)
                else
                    UIHelper.ShowView(self.viewDef,self.viewParam)
                end
            end)
       else
            self:Close()
           if self.isJump then
               self.isJump = nil
               return
           end
            if self.viewDef == nil then
                UIHelper.ShowView(UIViewDef.TournamentBuildHall)
            else
                UIHelper.ShowView(self.viewDef,self.viewParam)
            end
       end
    else
        self:Close()
    end
end

function M:UpdateBuildData(cur_enter_build_data)
    local uiElemsBinder = self.uiElemsBinder
    if cur_enter_build_data ~= nil then
        uiElemsBinder.title_txt.text = cur_enter_build_data.matchInfo.name
        uiElemsBinder.id_txt.text = string.format("ID: %s", cur_enter_build_data.matchID)
        self:UpdateCollectState()
        local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
        local is_owner = my_user_id == cur_enter_build_data.ownerID
        local isAdmin = cur_enter_build_data.isAdmin or is_owner
        local matchInfo = cur_enter_build_data.matchInfo

        --隱藏管理選項卡
        uiElemsBinder.tab_list[4]:SetActive(isAdmin)
        --人员管理选项卡
        uiElemsBinder.tab_list[5]:SetActive(isAdmin)

        if matchInfo.fightType == 2 then
            uiElemsBinder.tab_list[5]:SetActive(false)
            uiElemsBinder.tab_list[7]:SetActive(isAdmin)
            uiElemsBinder.tab_list[8]:SetActive(true)
        else
            uiElemsBinder.tab_list[7]:SetActive(false)
            uiElemsBinder.tab_list[8]:SetActive(false)
        end

        if isAdmin and matchInfo.matchRulesType == EnumDefine.MatchRulesType.Assign then
            self.uiElemsBinder.tab_list[6]:SetActive(true)
            self.is_active_plan = true
         else
            self.is_active_plan = false
            self.uiElemsBinder.tab_list[6]:SetActive(false)
        end
    end
end

function M:OnTabChange(idx, pre_idx)
    if self.select_tab_idx ~= nil then
        self.uiElemsBinder.page_roots[self.select_tab_idx]:SetActive(false)
    end
    self.select_tab_idx = idx
    self.uiElemsBinder.page_roots[idx]:SetActive(true)
    self.child_views[idx]:Show()
    self.uiElemsBinder.exportBtn:SetActive(idx == 9)
end

function M:OnClickCopyBtn()
    local cur_enter_build_data = GameModules.ModelMgr:GetModel(EModelType.Match):GetCurBuildData()
    csharp.NativeBridge.CopyTextToClipboard(cur_enter_build_data.matchID)
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
end

function M:OnClickFollow()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:collectSelfBuild(cur_enter_build_data.matchID, false)
end

function M:OnClickUnFollow()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:collectSelfBuild(cur_enter_build_data.matchID, true)
end

function M:OnClickSet()
    UIHelper.ShowView(UIViewDef.GameSet)
end

function M:OnClickTip()

    local datas = self.matchModel:GetRuleInfo()
    UIHelper.ShowView(UIViewDef.CommonDisplayRule,datas)
end


function M:OnCollectSelfBuild(matchID, req_data)
    self:UpdateCollectState()
end

function M:OnResetSelfMatch()
    --self.watchView:Hide()
    --self.logView:Hide()
    --self.rankView:Hide()
end

function M:UpdateCollectState()
    local uiElemsBinder = self.uiElemsBinder
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    uiElemsBinder.follow_btn:SetActive(not cur_enter_build_data.isCollect)
    uiElemsBinder.un_follow_btn:SetActive(cur_enter_build_data.isCollect)
    if cur_enter_build_data.isCollect then
        uiElemsBinder.follow_name.text = i18NStr.TOURNAMENT_BUILD_FOLLOWED
    else
        uiElemsBinder.follow_name.text = i18NStr.TOURNAMENT_BUILD_FOLLOW
    end
end

function M:OnCMDEnterRoom()
    self.is_leave_match = true
end

function M:OnCMDKickOutSelf()
    self.is_leave_match = true
    self.matchModel.isKickout = true;
    self:Close()
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_BE_KICKED_TIPS)
end

function M:OnGetRoomData(data, req_data)
    --不退出房间
    self.is_leave_match = true
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    if req_data.isObserve then
        --观战
        replayModel:SetIsWatching(true)
        --ignoreLoading
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.TournamentBuild
        cur_room_data.options.viewParams = 2
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options, self.watchView.select_player_uid)
    else
       --logError("req error ? %s", TableUtil.ToString(req_data))
        --牌谱
        replayModel:SetIsWatching(false)
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.TournamentBuild
        cur_room_data.options.viewParams = 3
        --如果有分析对象，以分析对象为主视角
        local analyze_user_id = req_data.analyze_user_id
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options,analyze_user_id)
    end
end

function M:OnEnterSelfBuild()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if cur_enter_build_data ~= nil then
        self:UpdateBuildData(cur_enter_build_data)
    end
end

function M:UpdateTabSprite()
    for i,v in pairs(self.uiElemsBinder.tab_list) do
        local elemsBinder = CommonHelper.GetUIElemBinder(v)
        --是否进行了偏移
        if self.is_cut_out then
            elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
        else
            elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
        end
        elemsBinder.select_img:SetNativeSize()
    end
end

--删除信息
function M:OnCmdSelfDelInform(data)
    self.matchModel:PopDelTip()
    self:CloseAllAboutWin()
end

function M:OnDelSelfBuild(data,req_data)
    self:CloseAllAboutWin()
end

--关闭所有相关的界面
function M:CloseAllAboutWin()
    UIHelper.HideView(UIViewDef.TournamentBuild)
    UIHelper.HideView(UIViewDef.TournamentCreate)
    UIHelper.HideView(UIViewDef.TournamentCreatePlan)
    UIHelper.HideView(UIViewDef.TournamentInfo)
    UIHelper.HideView(UIViewDef.TournamentInput)
    UIHelper.HideView(UIViewDef.TournamentSort)
    UIHelper.ShowView(UIViewDef.TournamentBuildHall)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.TOURNAMENT_NAME_1
    local names = {
        i18NStr.TOURNAMENT_BUILD_TAB_1,
        i18NStr.TOURNAMENT_BUILD_TAB_2,
        i18NStr.TOURNAMENT_BUILD_TAB_3,
        i18NStr.TOURNAMENT_BUILD_TAB_7,
        i18NStr.TOURNAMENT_BUILD_TAB_6,
        i18NStr.TOURNAMENT_BUILD_TAB_8,
        i18NStr.TOURNAMENT_BUILD_TAB_6,
        i18NStr.TOURNAMENT_BUILD_TAB_9,
        i18NStr.TOURNAMENT_BUILD_TAB_10,}
    self.tab_comp:UpdateName(names)
    self:UpdateTabSprite()
end

return M
