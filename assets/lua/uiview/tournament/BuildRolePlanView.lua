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
local json = require "cjson"

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.role_list_view = SimpleListView.new(uiElemsBinder.contentRtf, uiElemsBinder.userItem, self.OnInitUserItem, self.OnUpdateUserItem, self, idx)
    self.search_delay_timer = nil
    self.search_table_timer = nil
    self.select_user_idx = nil
    self.all_user_list = nil
    self.user_datas = nil
    self.cur_select_table_idx = 1
    self.table_datas = {}
    self.playerCount = 4
    self.matchID = nil
    self.is_from_plan = false --是否是从方案选择的
    self.cur_plan_name = "" --方案名
    self.cur_plan_id = nil --当前方案id
    self.is_editor = false
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchID = cur_enter_build_data.matchID
    self.matchModel:selfIdentityInfo(self.matchID)
    self.playerCount = cur_enter_build_data.matchInfo.playerCount
    self:RefreshTable()
end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local oldPlayerCount =  self.playerCount
    self.playerCount = cur_enter_build_data.matchInfo.playerCount
    local start_point = self:GetStartPoint()
    if oldPlayerCount > self.playerCount then
        --人数减少
        for k,tb in pairs(self.table_datas or {}) do
            local count = #tb.userConfigs
            for i = count,self.playerCount + 1,-1 do
                table.remove(tb.userConfigs,i)
            end
        end
    else
        --人数增多
        for k,tb in pairs(self.table_datas or {}) do
            local count = #tb.userConfigs
            for i = count,self.playerCount + 1 do 
                local user = {  
                    userID = nil,
                    nickname = nil,
                    points = start_point,
                    position = 0,
                    order = i,
                }
                table.insert(tb.userConfigs,user)
            end
        end

    end


    self.matchModel:selfIdentityInfo(self.matchID)
    self:RefreshTable()
end

function M:GetStartPoint()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if cur_enter_build_data and cur_enter_build_data.matchInfo then
        return cur_enter_build_data.matchInfo.initialPoints
    end
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.userRemoveBtn, self.OnClickUserRomve)
    UITools.AddSelfClickHandle(self, uiElemsBinder.userInviteBtn, self.OnClickUserInvite)
    UITools.AddSelfClickHandle(self, uiElemsBinder.selectBtn, self.OnClickSelect)
    UITools.AddSelfClickHandle(self, uiElemsBinder.saveAsBtn, self.OnClickSaveAs)
    UITools.AddSelfClickHandle(self, uiElemsBinder.saveBtn, self.OnClickSave)
    UITools.AddSelfClickHandle(self, uiElemsBinder.randomBtn, self.OnClickRandom)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lelfArrowBtn, self.OnClickLeftArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrowBtn, self.OnClickRightArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startPointChangeBtn, self.OnClickStartPointChange)
    UITools.AddSelfClickHandle(self, uiElemsBinder.editBtn, self.OnClickEdit)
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
            self:SearchTable(arg)
        end,0.8,1)
    end)

    for idx,item in pairs(uiElemsBinder.table_user_list or {}) do
        local ele = CommonHelper.GetUIElemBinder(item)
        UITools.AddSelfClickHandle(self, ele.addBtn, self.OnClickTableUserAdd,idx)
        UITools.AddSelfClickHandle(self, ele.deleteBtn, self.OnClickTableUserDelete,idx)
        UITools.AddSelfClickHandle(self, ele.allocationBtn, self.OnClickTableUserAllocation,idx)
    end
    Event.AddSelfListener(self, NetEvt.selfIdentityInfo, self.OnSelfIdentityInfo)
    Event.AddSelfListener(self, NetEvt.getSelfTableConfig, self.OnGetSelfTableConfig)
    Event.AddSelfListener(self, NetEvt.updateSelfTableConfig, self.OnUpdateSelfTableConfig)
    Event.AddSelfListener(self, NetEvt.addSelfTableConfig, self.OnAddSelfTableConfig)
    Event.AddSelfListener(self, NetEvt.delSelfTableConfig, self.OnDelSelfTableConfig)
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
    local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
    elemsBinder.roleName.text = data.nickname
    elemsBinder.select:SetActive(is_search)
    elemsBinder.state.gameObject:SetActive(false)
    elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew",icon_name)
    elemsBinder.roleIcon:SetNativeSize()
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
    local identity_list = self.matchModel:GetBuildIdentityDataList()
    if identity_list then
        local cur_user_datas = identity_list[1]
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
end

function M:SearchTable(id_or_nick_name)

    local tb_idx = nil 
    for k,tb in pairs(self.table_datas or {}) do
        for _,user in pairs(tb.userConfigs or {}) do
            if tostring(user.userID) == id_or_nick_name or user.nickname == id_or_nick_name then
                tb_idx = k
                break
            end
        end
    end

    --滚动到这个桌子上
    if tb_idx then
        self.cur_select_table_idx = tb_idx
        self:RefreshTable()
    end
end

function M:OnClickUserRomve()
    UIHelper.ShowView(UIViewDef.BuildRoleEdit, 2)
end

function M:OnClickUserInvite()
    UIHelper.ShowView(UIViewDef.BuildRoleEdit, 3)
end

function M:OnClickSelect()

    UIHelper.ShowView(UIViewDef.TournamentCustomPlan,function(id)
        if self.cur_plan_id ~= id then
            self.cur_plan_id = id
            self.matchModel:getSelfTableConfig(self.matchID,id,1)
        end
    end)
end

function M:OnClickSaveAs()
    local cfg = self:GetCurTableConfig()
    UIHelper.ShowView(UIViewDef.TournamentCreatePlan,self.matchID,cfg)
end

function M:OnClickSave()

    if self.cur_plan_id  then
        --更新方案
        local cfg = self:GetCurTableConfig()
        self.matchModel:updateSelfTableConfig(self.matchID,self.cur_plan_id,cfg,self.cur_plan_name)
    else
        local cfg = self:GetCurTableConfig()
        UIHelper.ShowView(UIViewDef.TournamentCreatePlan,self.matchID,cfg)
    end
end

function M:OnClickRandom()
    if self.user_datas == nil then
        return
    end
    --随机补齐
    --加入到桌子中去
    local start_point = self:GetStartPoint()
    for i = 1,#self.user_datas do
        local has_insert = false
        local user = self:PopRandomUser()
        for _, tb in pairs(self.table_datas or {}) do
            for idx,tb_users in pairs(tb.userConfigs or {}) do
                if tb_users.userID == nil then
                    tb_users.userID = user.userID
                    tb_users.nickname = user.nickname
                    tb_users.points = start_point
                    has_insert = true
                    break
                end
            end
            if has_insert then
                break
            end
        end
        local tb_count = #self.table_datas
        --创建一个新桌子
        if has_insert == false then
            self:GetOrCreateTable(tb_count + 1)
            local tb = self.table_datas[tb_count + 1]
            for idx,tb_users in pairs(tb.userConfigs or {}) do
                if tb_users.userID == nil then
                    tb_users.userID = user.userID
                    tb_users.nickname = user.nickname
                    tb_users.points = start_point
                    break
                end
            end
        end
    end
    self.user_datas = {}
    self.role_list_view:UpdateListData(self.user_datas)
    self.uiElemsBinder.roleNum.text = #self.user_datas
    self:RefreshTable()
    self.is_editor = true
end

function M:PopRandomUser()
    local random_index = math.random(1,#self.user_datas)
    local aim_user = self.user_datas[random_index]
    table.remove(self.user_datas,random_index)
    return aim_user
end


function M:OnClickLeftArrow()
    if  self.cur_select_table_idx <= 1 then
        return 
    end
    self.cur_select_table_idx = self.cur_select_table_idx - 1
    self:RefreshTable()
end

function M:OnClickRightArrow()
    self.cur_select_table_idx = self.cur_select_table_idx + 1
    self:RefreshTable()
end

function M:OnClickStartPointChange()
    
    local cur_table = self:GetOrCreateTable(self.cur_select_table_idx)    
    if cur_table then
        local user_list = {}
        local init_scores = {}
        local player_count = 0
        for k,user in pairs(cur_table.userConfigs or {}) do
            if user.userID ~= nil then
                player_count = player_count + 1
                table.insert(user_list,user)
                table.insert(init_scores,user.points)
            end
        end

        if player_count < self.playerCount then
            CommonHelper.ShowTips(i18NStr.BUILD_SET_PT_ERROR)
            return
        end
        UIHelper.ShowView(UIViewDef.BuildScoreSet, user_list , init_scores, function(scores)
            for idx,score in pairs(scores) do
                local user = cur_table.userConfigs[idx]
                user.points = score
            end
            self.is_editor = true
            self:RefreshTable()
            CommonHelper.ShowTips(i18NStr.ROOM_RULE_CHANGE_SUCCESS)
        end)
    end
end

function M:OnClickClean1()
    self.uiElemsBinder.searchInput.text = ""

end

function M:OnClickClean2()
    self.uiElemsBinder.tableInput.text = ""

end

function M:OnClickClean()
    self.uiElemsBinder.tableInput.text = ""
    self.table_datas = {}
    self:UpdateRoleList()
end

function M:OnClickEdit()
    UIHelper.ShowView(UIViewDef.BuildRoleEdit, 1)
end

function M:OnClickTableUserAdd(_,idx)
    local user = self:GetCurSelectUserAndRemove()
    if user then
        --放进去
        local start_point = self:GetStartPoint()
        local cur_table = self:GetOrCreateTable(self.cur_select_table_idx)
        local cur_data = cur_table.userConfigs[idx] 
        cur_data.userID = user.userID
        cur_data.nickname = user.nickname
        cur_data.points = start_point
        cur_data.order = idx
        cur_data.identity = user.identity
        self:RefreshTable()
        self:CleanCurSelect()
        self.is_editor = true
    end
end

function M:OnClickTableUserDelete(_,idx)

    local cur_table = self:GetOrCreateTable(self.cur_select_table_idx)
    local cur_data = cur_table.userConfigs[idx]
    local data = {
        userID = cur_data.userID,
        nickname = cur_data.nickname,
        identity = cur_data.identity,
    }
    self.is_editor = true
    table.insert(self.user_datas,data)
    self.role_list_view:UpdateListData(self.user_datas)

    self.uiElemsBinder.roleNum.text = #self.user_datas

    cur_data.userID = nil
    cur_data.nickname = nil
    self:RefreshTable()
end

function M:OnClickTableUserAllocation(_,idx)

    local the_table = self:GetOrCreateTable(self.cur_select_table_idx)
    local fist_user = the_table.userConfigs[1]
    if fist_user.position == 0 then
        --切换到非随机
        for k,user in pairs(the_table.userConfigs or {}) do
            user.position = k
        end
    else
        for k,user in pairs(the_table.userConfigs or {}) do
           user.position = 0
        end
    end    
    self.is_editor = true
    self:RefreshTable()
end

function M:OnSelfIdentityInfo()

    self:UpdateRoleList()
end

function M:OnGetSelfTableConfig(data,req_data)

    local data = TableUtil.CloneTable(data)
    local start_point = self:GetStartPoint()
    if data and req_data.importWay == 1 then
        --需要处理一下这个数据
        for k,tb in pairs( data.tableConfigs or {}) do
            local userConfigs = {}
            local aim_position = 0
            for _,user in pairs(tb.userConfigs or {}) do
                userConfigs[user.order] = user
                aim_position = user.position 
            end
            --制作占位数据
            for i = 1,self.playerCount do
                if userConfigs[i] == nil then
                    userConfigs[i] = {  
                        userID = nil,
                        nickname = nil,
                        points = start_point,
                        identity = nil,
                        order = i,
                        position = aim_position == 0 and 0 or i,
                    }
                end
            end

            tb.userConfigs = userConfigs
        end

        self.table_datas = data.tableConfigs
        self.cur_plan_name = data.name
        self:UpdateRoleList()
    end
end

function M:OnUpdateSelfTableConfig(data,req_data)
    self.is_editor = false
end

function M:OnAddSelfTableConfig(data,req_data)
    if req_data then
        self.cur_plan_name = req_data.name
        self.cur_plan_id = data
        self:RefreshTable()
    end
    self.is_editor = false
end

function M:OnDelSelfTableConfig(data,req_data)
    --当前的方案被删除了
    if req_data and req_data.configID == self.cur_plan_id then
        self.cur_plan_name = nil
        self.cur_plan_id = nil
        self:RefreshTable()
    end
end

function M:GetOrCreateTable(table_idx)

    local start_point = self:GetStartPoint()
    local aim = self.table_datas[table_idx]
    if aim then
        return aim
    end

    local one_table = {userConfigs = {}}
    for i = 1,self.playerCount do
        local user = {  
            userID = nil,
            nickname = nil,
            points = start_point,
            position = 0,
            order = i,
        }
        table.insert(one_table.userConfigs,user)
    end
    table.insert(self.table_datas,one_table)
    return one_table
end

function M:RefreshTable()

    local uiElemsBinder = self.uiElemsBinder
    local cur_table = self:GetOrCreateTable(self.cur_select_table_idx)

    for idx,go in pairs(uiElemsBinder.table_user_list or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local data = cur_table.userConfigs[idx]
        if data == nil or data.userID == nil then
            ele.userNode:SetActive(false)
            ele.addBtn:SetActive(true)
            ele.random:SetActive(true)
            ele.normal:SetActive(false)
            ele.state.gameObject:SetActive(false)
        else
            local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
            ele.addBtn:SetActive(false)
            ele.userNode:SetActive(true)
            ele.userName.text = data.nickname
            ele.startScore.text = data.points
            ele.select:SetActive(false)
            ele.random:SetActive(data.position == 0)
            ele.normal:SetActive(data.position ~= 0)
            ele.state.gameObject:SetActive(false)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew",icon_name)
            ele.icon:SetNativeSize()
        end
    end
    
    uiElemsBinder.table_user_list[3]:SetActive(self.playerCount >= 3)
    uiElemsBinder.table_user_list[4]:SetActive(self.playerCount >= 4)

    local show_name = (self.cur_plan_name == "" or self.cur_plan_name == nil) and i18NStr.CUSTOM_MATCH_PLAN_NOSAVE or self.cur_plan_name 
    uiElemsBinder.curPlanName.text = string.format("%s<color=#ffffff>%s</color>",i18NStr.CUSTOM_MATCH_PLAN_CURRENT,show_name)
   
    if LocalizationUtil.GetLanguage() == LanguageType.English  then
        uiElemsBinder.tableName.text = string.format("Table %s",self.cur_select_table_idx)
    else
        uiElemsBinder.tableName.text = string.format("%s%s",self.cur_select_table_idx,i18NStr.TOURNAMENT_RESULT_ZHUO_NAME)
    end

    if self.cur_select_table_idx <= 1 then
        uiElemsBinder.lelfArrowBtn:SetActive(false)
    else
        uiElemsBinder.lelfArrowBtn:SetActive(true)
    end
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
        for k,tb in pairs(self.table_datas or {}) do
            for _,user in pairs(tb.userConfigs or {}) do
              local in_user = self:CheckInUserList(user.userID)
              if not in_user then
                 user.userID = nil
                 user.nickname = nil
              end
            end
        end
        self:RefreshTable()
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

    for k,tb in pairs(self.table_datas or {}) do
        for _,user in pairs(tb.userConfigs or {}) do
            if user.userID == userID then
                return true
            end
        end
    end
    return false
end

function M:GetCurTableConfig()
    local cfg = {}
    for k,tb in pairs(self.table_datas or {}) do
        local save_users = {}
        for _,user in pairs(tb.userConfigs or {}) do
            if user.userID ~= 0 and user.userID ~= nil then
                --没有收到恢复的时间，则从暂停开始前5分钟开始播放
                table.insert(save_users,user)
            end
        end
        if #save_users > 0 then
            local tb_cfg = {userConfigs = save_users}
            table.insert(cfg,tb_cfg)
        end
     end
     if #cfg <= 0 then
        cfg = json.EMPTY_ARRAY
     end
    return cfg
end

function M:UpdateLanguage()
  local uiElemsBinder = self.uiElemsBinder
  uiElemsBinder.eidtBtnTxt.text = i18NStr.BUILD_ROLE_EDIT_EDIT_BTN
  uiElemsBinder.randomTxt.text = i18NStr.CUSTOM_MATCH_PLAN_RANDOMFILL
  uiElemsBinder.selectTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_BTN
  uiElemsBinder.saveAsTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SAVEAS_BTN
  uiElemsBinder.saveTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SAVE_BTN
  uiElemsBinder.startPointChangeTxt.text = i18NStr.CUSTOM_MATCH_PLAN_STARTPT
  uiElemsBinder.tableTitleName.text = i18NStr.CUSTOM_MATCH_PLAN_TITLE
  uiElemsBinder.tableTitleName.text = i18NStr.CUSTOM_MATCH_PLAN_TITLE
  uiElemsBinder.title_name.text = i18NStr.BUILD_ROLE_MGR_TITLE_1
  uiElemsBinder.cleanTxt.text = i18NStr.BUILD_MANAGE_PREFAB_NAME_4
  uiElemsBinder.placeholder1.text = i18NStr.CUSTOM_MATCH_SEARCH_PLAYER
  uiElemsBinder.placeholder2.text = i18NStr.CUSTOM_MATCH_SEARCH_PLAYER
end

return M
