--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/3/24 10:42:10
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local MaxTeamNum = 50
local json = require "cjson"

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.role_list_view = SimpleListView.new(uiElemsBinder.contentRtf, uiElemsBinder.userItem, self.OnInitUserItem, self.OnUpdateUserItem, self)
    self.team_role_list_view = SimpleListView.new(uiElemsBinder.contentTeam,uiElemsBinder.teamUserItem , self.OnInitTeamUserItem, self.OnUpdateTeamUserItem, self)
    self.search_delay_timer = nil
    self.search_table_timer = nil
    self.select_user_idx = nil
    self.all_user_list = nil
    self.user_datas = nil
    self.cur_select_team_idx = 1
    self.team_datas = {}
    self.playerCount = 4
    self.matchID = nil
    self.is_from_plan = false --是否是从方案选择的
    self.cur_plan_id = nil --当前方案id
    self.is_editor = false
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchID = cur_enter_build_data.matchID
    self.matchModel:selfIdentityInfo(self.matchID)
    self.playerCount = cur_enter_build_data.matchInfo.playerCount
    self.matchModel:readSelfTeamConfig(self.matchID)
    self:RefreshTeams()
end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.playerCount = cur_enter_build_data.matchInfo.playerCount
    self.matchModel:selfIdentityInfo(self.matchID)
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.userRemoveBtn, self.OnClickUserRomve)
    UITools.AddSelfClickHandle(self, uiElemsBinder.userInviteBtn, self.OnClickUserInvite)
    UITools.AddSelfClickHandle(self, uiElemsBinder.saveBtn, self.OnClickSave)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lelfArrowBtn, self.OnClickLeftArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrowBtn, self.OnClickRightArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.editBtn, self.OnClickEdit)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editorTeamNameBtn,self.OnClickEditorTeamName)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cleanBtn, self.OnClickClean)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cleanBtn1, self.OnClickClean1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cleanBtn2, self.OnClickClean2)

    UITools.AddInputValueChange(uiElemsBinder.searchInput.gameObject,function(value)
        uiElemsBinder.cleanBtn1:SetActive(uiElemsBinder.searchInput.text ~= "")
        if self.search_delay_timer ~= nil then
            self.search_delay_timer:Stop()
            self.search_delay_timer = nil
        end
        self.search_delay_timer = self.timerTable:Append(function()
            local arg = uiElemsBinder.searchInput.text
            self:SearchUser(arg)
        end,0.8,1)
    end)

    UITools.AddInputValueChange(uiElemsBinder.tableInput.gameObject,function(value)
        uiElemsBinder.cleanBtn2:SetActive(uiElemsBinder.tableInput.text ~= "")
        if self.search_table_timer ~= nil then
            self.search_table_timer:Stop()
            self.search_table_timer = nil
        end
        self.search_table_timer = self.timerTable:Append(function()
            local arg = uiElemsBinder.tableInput.text
            self:SearchTeam(arg)
        end,0.8,1)
    end)
    
    Event.AddSelfListener(self, NetEvt.selfIdentityInfo, self.OnSelfIdentityInfo)
    Event.AddSelfListener(self, NetEvt.readSelfTeamConfig, self.OnReadSelfTeamConfig)
    Event.AddSelfListener(self, NetEvt.addSelfTeamConfig, self.OnAddSelfTeamConfig)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.search_delay_timer then
        self.search_delay_timer:Stop()
        self.search_delay_timer = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.search_table_timer then
        self.search_table_timer:Stop()
        self.search_table_timer = nil
    end
end

--界面销毁
function M:OnDestroy()


end

function M:OnInitUserItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.userItem)
    UITools.AddSelfClickHandle(self, elemsBinder.userItem, self.OnClickUserItem, item_info)
end

function M:OnUpdateUserItem(item_info, data, data_idx, idx)
    local elemsBinder = item_info.elemsBinder
    local is_search = data_idx ==  self.select_user_idx 
    elemsBinder.roleName.text = data.nickname
    elemsBinder.select:SetActive(is_search)
    local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
    elemsBinder.state.gameObject:SetActive(false)
    elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew",icon_name)
    elemsBinder.roleIcon:SetNativeSize()
end

function M:OnInitTeamUserItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.deleteBtn, self.OnClickTeamDeleteItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.addBtn, self.OnClickTeamAddItem, item_info)
end

function M:OnUpdateTeamUserItem(item_info, data, data_idx, idx)
    local elemsBinder = item_info.elemsBinder
    if data.userID == nil then
        elemsBinder.userNode:SetActive(false)
        elemsBinder.addBtn:SetActive(true)
    else
        elemsBinder.userNode:SetActive(true)
        elemsBinder.addBtn:SetActive(false)
        elemsBinder.userName.text = data.nickname
    end

    if data_idx == 1 then
        elemsBinder.teamOrder.text = i18NStr.CUSTOM_TEAM_MANAGE_CAPTIAN
    else
        elemsBinder.teamOrder.text = i18NStr.CUSTOM_TEAM_MANAGE_MEMBER..(data_idx - 1)
    end
    if data_idx == self.team_role_list_view.dataCount then
        elemsBinder.tipTxt.gameObject:SetActive(true)
        elemsBinder.tipTxt.text = i18NStr.CUSTOM_TEAM_MANAGE_SEAT_TIPS
    else
        elemsBinder.tipTxt.gameObject:SetActive(false)
    end

    local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
    elemsBinder.state.gameObject:SetActive(false)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew",icon_name)
    elemsBinder.icon:SetNativeSize()
end

function M:OnClickTeamDeleteItem(_,item_info)
    --删除队伍
    local data_idx = item_info.data_idx
    local cur_team = self:GetOrCreateTeam(self.cur_select_team_idx)
    local cur_user = cur_team.userList[data_idx]
    if cur_user then
        local data = {
            userID = cur_user.userID,
            nickname = cur_user.nickname,
            identity = cur_user.identity,
        }
        --放回
        table.insert(self.user_datas,data)
        self.role_list_view:UpdateListData(self.user_datas)
        self.uiElemsBinder.roleNum.text = #self.user_datas

        --清空
        cur_user.userID = nil
        cur_user.nickname = nil
        cur_user.identity = nil
        self.is_editor = true

        if data_idx > 5 then
            --把位置也删了
            table.remove(cur_team.userList,data_idx)
        end

        local has_empty = false
        for k,v in pairs(cur_team.userList or {}) do
            if v.userID == nil then
                has_empty = true
                break
            end
        end
        --补一个
        if not has_empty then
            local item = {
                userID = nil,
                nickname = nil
            }
            table.insert(cur_team.userList,item)
        end
    end
    self:RefreshTeams()
end

function M:OnClickTeamAddItem(_,item_info)
    local user = self:GetCurSelectUserAndRemove()
    local data_idx = item_info.data_idx
    if user then
        --放进去
        local cur_team = self:GetOrCreateTeam(self.cur_select_team_idx)
        local cur_user = cur_team.userList[data_idx]
        cur_user.userID = user.userID
        cur_user.nickname = user.nickname
        cur_user.identity = user.identity
        self:CleanCurSelect()
        self.is_editor = true
        local has_empty = false
        for k,v in pairs(cur_team.userList or {}) do
            if v.userID == nil then
                has_empty = true
                break
            end
        end
        if not has_empty and #cur_team.userList <= 49 then
            --补位置
            --添加一个空位置
            local item = {
                userID = nil,
                nickname = nil
            }
            table.insert(cur_team.userList,item)
        end
    end

    self:RefreshTeams()
end

function M:OnClickUserItem(_,item_info)
    local data_idx = item_info.data_idx
    self.select_user_idx = data_idx 
    self.role_list_view:ReloadDatas()
end

function M:GetCurSelectUserAndRemove()
    local idx = self.select_user_idx
    if idx and self.user_datas then  
        local item = self.user_datas[idx] 
        table.remove(self.user_datas,idx)
        self.role_list_view:UpdateListData(self.user_datas)
        self.uiElemsBinder.roleNum.text = #self.user_datas
        return item
    end
    return nil
end

function M:CleanCurSelect()
    self.select_user_idx = nil
    self.role_list_view:ReloadDatas()
end

function M:SearchUser(id_or_nick_name)

    local id_or_nick_name = id_or_nick_name
    local cur_user_datas = self.user_datas
    local find_idx = nil
    for idx,v in pairs(cur_user_datas or {}) do
        if v.nickname == id_or_nick_name or tostring(v.userID) == id_or_nick_name then
            find_idx = idx
            break
        end
    end

    if find_idx then
        self.select_user_idx = find_idx
        self.role_list_view:ScrollTo(find_idx)
    else
        self.select_user_idx = nil
    end
    self.role_list_view:ReloadDatas()
        
end

function M:SearchTeam(id_or_nick_name)

    local tb_idx = nil 
    for k,tb in pairs(self.team_datas or {}) do
        for _,user in pairs(tb.userList or {}) do
            if tostring(user.userID) == id_or_nick_name or user.nickname == id_or_nick_name then
                tb_idx = k
                break
            end
        end
    end
    --滚动到这个桌子上
    if tb_idx then
        self.cur_select_team_idx = tb_idx
        self:RefreshTeams()
    end
end

function M:OnClickUserRomve()
    UIHelper.ShowView(UIViewDef.BuildRoleEdit, 2)
end

function M:OnClickUserInvite()
    UIHelper.ShowView(UIViewDef.BuildRoleEdit, 3)
end

function M:OnClickSave()

    --验证数据
    local pass = true
    local list = {}
    for k,v in pairs(self.team_datas or {}) do
        local team_item = {name = "",userList = {}}
        team_item.name = v.name
        local has_leader = true
        local has_some_one = false
        for _,u in ipairs(v.userList or {}) do
            if _ == 1 then
                if u.userID == nil then
                    has_leader = false
                end
            end
            if u.userID ~= nil then
                has_some_one = true
                table.insert(team_item.userList,u)
            end
        end
        if has_some_one then
            if not has_leader then
                pass = false
                break
            end
        end

        if #team_item.userList > 0 then
            table.insert(list,team_item)
        end
    end

    if not pass then
        CommonHelper.ShowTips(i18NStr.CUSTOM_TEAM_MANAGE_ERROR)
        return
    end

    if #list <= 0  then
        list = json.EMPTY_ARRAY
    end
    --二次确认
    local tip = i18NStr.CUSTOM_TEAM_MANAGE_SAVE_TIPS
    CommonHelper.ShowConfirm(tip, function()
         self.matchModel:addSelfTeamConfig(self.matchID,list)
    end)
end

function M:OnClickLeftArrow()
    if  self.cur_select_team_idx <= 1 then
        return 
    end
    self.cur_select_team_idx = self.cur_select_team_idx - 1
    self:RefreshTeams()
end

function M:OnClickRightArrow()
    if self.cur_select_team_idx >= MaxTeamNum then
        return
    end
    self.cur_select_team_idx = self.cur_select_team_idx + 1
    self:RefreshTeams()
end

function M:OnClickClean1()
    self.uiElemsBinder.searchInput.text = ""

end

function M:OnClickClean2()
    self.uiElemsBinder.tableInput.text = ""

end


function M:OnClickClean()
    self.cur_select_team_idx = 1
    self.uiElemsBinder.tableInput.text = ""
    self.team_datas = {}
    self:UpdateRoleList()
    self:RefreshTeams()
end

function M:OnClickEdit()
    UIHelper.ShowView(UIViewDef.BuildRoleEdit, 1)
end

function M:OnClickEditorTeamName()
    local cur_team = self:GetOrCreateTeam(self.cur_select_team_idx)
    UIHelper.ShowView(UIViewDef.TournamentTeamNameEditor,cur_team.name,function (team_name,hander)
        --[[local len = utf8.len(team_name)
        if len > 14 then
            CommonHelper.ShowTips(i18NStr.CUSTOM_TEAM_MANAGE_NAME_ERROR)
            return
        end]]
        cur_team.name = team_name
        self:RefreshTeams()
        hander:OnClickClose()
    end)
end

function M:OnSelfIdentityInfo()
    self:UpdateRoleList()
end

function M:OnReadSelfTeamConfig(data,req_data)
    self.cur_select_team_idx = 1

    --补充
    for k,v in pairs(data.teamList or {}) do
        if #v.userList >= 5 and #v.userList < MaxTeamNum then
            local item = {
                userID = nil,
                nickname = nil,
                identity = nil
            }
            table.insert(v.userList,item)
        elseif #v.userList < 5 then
            for i = #v.userList ,5 do

                local item = {
                    userID = nil,
                    nickname = nil,
                    identity = nil
                }
                table.insert(v.userList,item)
            end
        end
    end

    self.team_datas = data.teamList
    self:RefreshTeams()
    self:UpdateRoleList()
end

function M:OnAddSelfTeamConfig()
    CommonHelper.ShowTips(i18NStr.CUSTOM_MATCH_PLAN_SAVE_TIPS)
end

function M:OnUpdateSelfTableConfig(data,req_data)
    self.is_editor = false
end

function M:OnAddSelfTableConfig(data,req_data)
    if req_data then
        self.cur_plan_name = req_data.name
        self.cur_plan_id = data
        self:RefreshTeams()
    end
    self.is_editor = false
end

function M:GetOrCreateTeam(team_idx)
    local aim = self.team_datas[team_idx]
    if aim then
        return aim
    end
    local team_name = (i18NStr.BUILD_RANK_TAB_7 or "")..team_idx
    local one_team = {userList = {},name = team_name}
    for i = 1,5 do
        local user = {
            userID = nil,
            nickname = nil,
        }
        table.insert(one_team.userList,user)
    end
    table.insert(self.team_datas,one_team)
    return one_team
end

function M:RefreshTeams()
    local uiElemsBinder = self.uiElemsBinder
    local cur_teams = self:GetOrCreateTeam(self.cur_select_team_idx)
    if self.cur_select_team_idx <= 1 then
        uiElemsBinder.lelfArrowBtn:SetActive(false)
    else
        uiElemsBinder.lelfArrowBtn:SetActive(true)
    end

    if self.cur_select_team_idx >= MaxTeamNum then
        uiElemsBinder.rightArrowBtn:SetActive(false)
    else
        uiElemsBinder.rightArrowBtn:SetActive(true)
    end

    self.team_role_list_view:UpdateListData(cur_teams.userList)
    uiElemsBinder.teamName.text = cur_teams.name

    local count = 0
    for k,v in pairs(self.team_datas or {}) do
        for _,tb in pairs(v.userList or {}) do
            if tb.userID ~= nil then
                count = count + 1
            end
        end
    end
    uiElemsBinder.planRoleNum.text = count

end

function M:UpdateRoleList()
    local identity_list = self.matchModel:GetBuildIdentityDataList()
    local uiElemsBinder = self.uiElemsBinder
    --邀请的人
    if identity_list then
        local user_datas = identity_list[1] or {}
        self.all_user_list = user_datas
        --已经入桌的人忽略
        self.user_datas = {}
        for _,data in pairs(user_datas or {} ) do
            local in_tb = self:CheckInTable(data.userID)
            if not in_tb then
                table.insert(self.user_datas,data)
            end
        end
        self.role_list_view:UpdateListData( self.user_datas )
        uiElemsBinder.roleNum.text = #self.user_datas

        --如果有玩家被删除了
        for k,tb in pairs(self.team_datas or {}) do
            for _,user in pairs(tb.userList or {}) do
              local in_user = self:CheckInUserList(user.userID)
              if not in_user then
                 user.userID = nil
                 user.nickname = nil
              end
            end
        end
        self:RefreshTeams()
    end
end

function M:CheckInUserList(userID)
    for _,user in pairs(self.all_user_list or {}) do
        if user.userID == userID then
            return true
        end
    end
    return false
end

function M:CheckInTable(userID)
    for k,tb in pairs(self.team_datas or {}) do
        for _,user in pairs(tb.userList or {}) do
            if user.userID == userID then
                return true
            end
        end
    end
    return false
end

function M:GetCurTeamConfig()
    local cfg = {}
    for k,tb in pairs(self.team_datas or {}) do
        local save_users = {}
        for _,user in pairs(tb.userList or {}) do
            if user.userID ~= 0 and user.userID ~= nil then
                --没有收到恢复的时间，则从暂停开始前5分钟开始播放
                table.insert(save_users,user)
            end
        end
        if #save_users > 0 then
            local tb_cfg = {userList = save_users}
            table.insert(cfg,tb_cfg)
        end
     end
    return cfg
end

function M:UpdateLanguage()
  local uiElemsBinder = self.uiElemsBinder
  uiElemsBinder.saveTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SAVE_BTN
  uiElemsBinder.title_name.text = i18NStr.BUILD_ROLE_MGR_TITLE_1
  uiElemsBinder.cleanTxt.text = i18NStr.BUILD_MANAGE_PREFAB_NAME_4
  uiElemsBinder.tableTitleName.text = i18NStr.CUSTOM_TEAM_MANAGE_NAME
  uiElemsBinder.mgrTxt.text = i18NStr.BUILD_ROLE_EDIT_TITLE_3
  uiElemsBinder.blackTxt.text = i18NStr.BUILD_ROLE_EDIT_TITLE_2
  uiElemsBinder.saveTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SAVE_BTN
  uiElemsBinder.placeholder1.text = i18NStr.CUSTOM_MATCH_SEARCH_PLAYER
  uiElemsBinder.placeholder2.text = i18NStr.CUSTOM_MATCH_SEARCH_PLAYER
end

return M