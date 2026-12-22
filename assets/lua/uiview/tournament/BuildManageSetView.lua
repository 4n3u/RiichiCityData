--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/14 11:24:24
    Comment: 自建賽管理，指定界面
    palying:标识在分配的状态
    waiting:标识待分配的状态
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local BuildManageRandomView = require "UIView/Tournament/BuildManageRandomView"
local TimerTable = require "Common/TimerTable"
local M = class(BuildManageRandomView)

local img_gray_color =  Color.New(1, 1, 1, 0.7)
local img_normal_color =  Color.New(1, 1, 1, 1)
local txt_normal_color = Color.New(20 / 255, 22 / 255, 88 / 255, 1)
local txt_green_color = Color.New(14/ 255, 190 / 255, 118 / 255, 1)
local txt_gray_color = Color.New(161 / 255, 171 / 255, 194 / 255, 1)

local pos_idx_2_sprite_name = {
    [1] = "pos_east",
    [2] = "pos_south",
    [3] = "pos_west",
    [4] = "pos_north",
}
local cache_table_info_2_user
local cache_math_id

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.super.OnInit(self, viewGo)
    self.bef_select = nil
    self.timerTable2 = nil
    self.can_notice = true
    self.grayMat = uiElemsBinder.grayImg.material
end

function M:OnShow()
    self.super.OnShow(self)
    self.select_user_idx = 1
    self.reqAddCpu = false;
    self.timerTable2 = TimerTable.new()
    local playingBinder = self.playingBinder
    local page1Binder = CommonHelper.GetUIElemBinder(playingBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(playingBinder.page2)
    if self.playerCount == 3 then
        page1Binder.user_list[3]:SetActive(true)
        page2Binder.user_list[3]:SetActive(true)
        page1Binder.user_list[4]:SetActive(false)
        page2Binder.user_list[4]:SetActive(false)
    end

    if self.playerCount == 2 then
        page1Binder.user_list[3]:SetActive(false)
        page2Binder.user_list[3]:SetActive(false)
        page1Binder.user_list[4]:SetActive(false)
        page2Binder.user_list[4]:SetActive(false)
    end

    if self.playerCount == 4 then
        page1Binder.user_list[3]:SetActive(true)
        page2Binder.user_list[3]:SetActive(true)
        page1Binder.user_list[4]:SetActive(true)
        page2Binder.user_list[4]:SetActive(true)
    end

    self:OnGetSelfManageInfo()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if cur_enter_build_data ~= nil then
        local playerCount = cur_enter_build_data.matchInfo.playerCount
        if cur_enter_build_data.matchInfo.fightType == 1 or cur_enter_build_data.matchInfo.fightType == 2 then
            self.uiElemsBinder.autoAllBtn.gameObject:SetActive(true);
        else
            self.uiElemsBinder.autoAllBtn.gameObject:SetActive(true);
        end
    end

     --随机配对
    if cur_enter_build_data.matchInfo.matchRulesType == 1 then
        self.uiElemsBinder.exportBtn.gameObject:SetActive(false)
    else
        self.uiElemsBinder.exportBtn.gameObject:SetActive(true)
    end
end


function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local playerCount = cur_enter_build_data.matchInfo.playerCount
    if cur_enter_build_data.matchInfo.fightType == 1 or cur_enter_build_data.matchInfo.fightType == 2 then
        self.uiElemsBinder.autoAllBtn.gameObject:SetActive(true);
      
    else
        self.uiElemsBinder.autoAllBtn.gameObject:SetActive(true);
    end

    --随机配对
    if cur_enter_build_data.matchInfo.matchRulesType == 1 then
        self.uiElemsBinder.exportBtn.gameObject:SetActive(false)
    else
        self.uiElemsBinder.exportBtn.gameObject:SetActive(true)
    end
    
    if playerCount ~= self.playerCount then
        local playingBinder = self.playingBinder
        local page1Binder = CommonHelper.GetUIElemBinder(playingBinder.page1)
        local page2Binder = CommonHelper.GetUIElemBinder(playingBinder.page2)

        if playerCount == 3 then
            page1Binder.user_list[3]:SetActive(true)
            page2Binder.user_list[3]:SetActive(true)
            page1Binder.user_list[4]:SetActive(false)
            page2Binder.user_list[4]:SetActive(false)
        end

        if playerCount == 2 then
            page1Binder.user_list[3]:SetActive(false)
            page2Binder.user_list[3]:SetActive(false)
            page1Binder.user_list[4]:SetActive(false)
            page2Binder.user_list[4]:SetActive(false)
        end

        if playerCount == 4 then
            page1Binder.user_list[3]:SetActive(true)
            page2Binder.user_list[3]:SetActive(true)
            page1Binder.user_list[4]:SetActive(true)
            page2Binder.user_list[4]:SetActive(true)
        end

        self.playerCount = playerCount
        self.table_info_2_user = nil
        cache_table_info_2_user = nil
        cache_math_id = nil
        self:OnGetSelfManageInfo()
    end
end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.startAllBtn, self.OnClickStartAllBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.clearAllBtn, self.OnClickClearAllBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.autoAllBtn, self.OnClickAutoAllBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.exportBtn, self.OnClickExportBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.noticeAllBtn, self.OnClickNoticeAll)

    local playingBinder = self.playingBinder
    local page1Binder = CommonHelper.GetUIElemBinder(playingBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(playingBinder.page2)

    for k,go in pairs(page1Binder.user_list) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local imgGo = ele.posImg.gameObject
        UITools.AddSelfClickHandle(self, imgGo, self.OnClickPos,1)
    end

    for k,go in pairs(page2Binder.user_list) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local imgGo = ele.posImg.gameObject
        UITools.AddSelfClickHandle(self, imgGo, self.OnClickPos,2)
    end

    UITools.AddSelfButtonClick(self, page1Binder.randomBtn, self.OnClickRandomBtn, 1)
    UITools.AddSelfButtonClick(self, page1Binder.autoBtn, self.OnClickAutoBtn, 1)
    UITools.AddSelfButtonClick(self, page1Binder.playBtn, self.OnClickPlayBtn, 1)
    UITools.AddSelfButtonClick(self, page1Binder.pTBtn, self.OnClickPTBtn, 1)
    UITools.AddSelfButtonClick(self, page1Binder.cpuBtn, self.OnClickCpuBtn, 1)
    UITools.AddSelfButtonClick(self, page1Binder.noticeBtn, self.OnClickNotice, 1)

    UITools.AddSelfButtonClick(self, page2Binder.randomBtn, self.OnClickRandomBtn, 2)
    UITools.AddSelfButtonClick(self, page2Binder.autoBtn, self.OnClickAutoBtn, 2)
    UITools.AddSelfButtonClick(self, page2Binder.playBtn, self.OnClickPlayBtn, 2)
    UITools.AddSelfButtonClick(self, page2Binder.pTBtn, self.OnClickPTBtn, 2)
    UITools.AddSelfButtonClick(self, page2Binder.cpuBtn, self.OnClickCpuBtn, 2)
    UITools.AddSelfButtonClick(self, page2Binder.noticeBtn, self.OnClickNotice, 2)

    Event.AddSelfListener(self, NetEvt.allocateSelfUser, self.OnAllocateSelfUser)
    Event.AddSelfListener(self, NetEvt.addClientRobot, self.OnAddClientRobot)
    Event.AddSelfListener(self, NetEvt.getSelfTableConfig, self.OnGetSelfTableConfig)
    Event.AddSelfListener(self, NetEvt.selfRemindPrepare,self.OnSelfRemindPrepare)

end

--取消订阅时间
function M:OnUnInitEvent()
    self.super.OnUnInitEvent(self)
end

function M:OnClose()
    cache_table_info_2_user = self.table_info_2_user
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    cache_math_id = cur_enter_build_data.matchID
    self.table_info_2_user = nil
    self.super.OnClose(self)

    if self.timerTable2 then
        self.timerTable2:Clear()
        self.timerTable2 = nil
    end

end

--界面销毁
function M:OnDestroy()
    self.super.OnDestroy(self)
end

function M:OnClickPlayingLeftArrow()
    if self.playing_page_idx <= 1 then
        return
    end
    self.playing_page_idx = self.playing_page_idx - 1
    if self.playing_page_idx <= 1 then
        self.playingBinder.leftArrow.gameObject:SetActive(false)
    end
    self:UpdatePlayingPage()
end

function M:OnClickPlayingRightArrow()
    self.playingBinder.leftArrow.gameObject:SetActive(true)
    self.playing_page_idx = self.playing_page_idx + 1
    self:UpdatePlayingPage()
end

function M:OnClickStartAllBtn()
   -- self:StartAllTable();
    for table_idx, __ in pairs(self.table_info_2_user) do
        self:StartTable(table_idx)
    end
end

function M:OnClickClearAllBtn()
    self.table_info_2_user = nil
    cache_table_info_2_user = nil
    self:OnGetSelfManageInfo()
end

function M:OnClickExportBtn( ... )
    UIHelper.ShowView(UIViewDef.TournamentCustomPlan,function(id)
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        local matchId = cur_enter_build_data.matchID;
        self.matchModel:getSelfTableConfig(matchId,id,2)
    end)
end

function M:OnClickNoticeAll()
    --通知所有未准备的玩家准备
    if not self.can_notice then
        CommonHelper.ShowTips(i18NStr.CUSTOM_MATCH_PREPARE_TOAST_COOLDOWN)
        return
    end
    self.can_notice = false
    self.uiElemsBinder.noticeAllImg.material = self.grayMat
    self.uiElemsBinder.noticeAllTxt.color = Color.New(1,1,1,1)

    local cur_enter_build_data = self.matchModel:GetCurBuildData()

    local userIds = {}
    for k,v in pairs(self.table_info_2_user or {}) do
        for _,item in pairs(v.user_list or {}) do
            table.insert(userIds,item.userID)
        end
    end

    if #userIds <= 0 then
        userIds = nil
    end

    self.timerTable2:Append(function ()
        self.can_notice = true
        self.uiElemsBinder.noticeAllImg.material = nil
        self.uiElemsBinder.noticeAllTxt.color = Color.New(24 / 255,60 / 255,99 / 255,1)
    end,10,1)


    self.matchModel:selfRemindPrepare( cur_enter_build_data.matchID,userIds)
    CommonHelper.ShowTips(i18NStr.CUSTOM_MATCH_PREPARE_SUCCESS)
end

function M:OnClickAutoAllBtn()
    --查看还有多少桌未补全的
    local playing_count = self:GetPlayingCount()
    local total_count = playing_count + #self.waiting_user
    local max_table_num = math.floor(total_count / self.playerCount)
    if total_count % self.playerCount ~= 0 then
        max_table_num = max_table_num + 1
    end
    local cur_table_num = #self.table_info_2_user
    if cur_table_num < max_table_num then
        for i = cur_table_num + 1, max_table_num do
            self:GetTableInfo(i)
        end
    end
    for table_idx, __ in pairs(self.table_info_2_user) do
        self:AutoTable(table_idx)
    end
    self:UpdateAllData()
end

function M:OnClickRandomBtn(_, idx)
    local pageBinder = CommonHelper.GetUIElemBinder(self.playingBinder["page"..idx])
    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    local table_info = self.table_info_2_user[table_idx]
    table_info.is_random = not table_info.is_random
    self:UpdateRandomBtn(idx)
end

function M:OnClickAutoBtn(_, idx)
    --自动填充
    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    self:AutoTable(table_idx)
    self:UpdateAllData()
end

function M:OnClickPlayBtn(_, idx)
    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    if not self:StartTable(table_idx) then
        --tips
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_MANAGE_START_TABLE_ERROR)
    end
end

function M:OnClickPTBtn(_, idx)
    --检查人数书否满了
    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    local table_info = self.table_info_2_user[table_idx]
    local player_count = 0
    for _, __ in pairs(table_info.user_list) do
        player_count = player_count + 1
    end
    if player_count < self.playerCount then
        CommonHelper.ShowTips(i18NStr.BUILD_SET_PT_ERROR)
        return
    end
    UIHelper.ShowView(UIViewDef.BuildScoreSet, table_info.user_list, table_info.init_scores, function(scores)
        table_info.init_scores = scores
    end)
end

function M:OnClickCpuBtn(_, idx)
    if self.reqAddCpu == false then
        local table_idx = (self.playing_page_idx - 1) * 2 + idx
        local table_info = self.table_info_2_user[table_idx]
        local count = 0;
        local cpuCount = 0;
        for k,v in pairs(table_info.user_list) do--存在key 不连续的问题
            count = count + 1;
            if v.isCpu then
                cpuCount = cpuCount + 1;
            end
        end

        if table_info.user_list == nil or count < self.playerCount then
            if cpuCount < self.playerCount-1 then
                self.reqAddCpu = true;
                self.matchModel:addClientRobot(idx);
            else
                CommonHelper.ShowTips(i18NStr.CUSTOM_MATCH_START_FAIL_CPU)
            end
        end 
    end
end

function M:OnClickPos(_,idx)
    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    local table_info = self.table_info_2_user[table_idx]
    table_info.is_random = not table_info.is_random
    self:RefreshPosInfo(idx)
end

function M:RefreshPosInfo(idx)
    
    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    local table_info = self.table_info_2_user[table_idx]
    local playingBinder = self.playingBinder
    local page1Binder = CommonHelper.GetUIElemBinder(playingBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(playingBinder.page2)
    local binder = nil
    if idx == 1 then
        binder = page1Binder
    else
        binder = page2Binder
    end

    local rd_spr = nil
    if table_info.is_random then
        rd_spr = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, "pos_random")
    end
    local pos_2_win = {
        [1] = "pos_east",
        [2] = "pos_south",
        [3] = "pos_west",
        [4] = "pos_north",
    }
    for k,go in pairs(binder.user_list) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local img = ele.posImg
        if rd_spr then
            img.sprite = rd_spr
        else
            local spr_name = pos_2_win[k]
            local spr = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, spr_name)
            img.sprite = spr
        end
    end
end

function M:OnClickNotice(_,idx)

    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    local table_info = self.table_info_2_user[table_idx]
    local cur_time = os.time() 
    local old_time = table_info.notice_time or 0
    if cur_time - old_time >= 10 then
        local all_ready = false
        if all_ready then
            CommonHelper.ShowTips("当前桌没有用户可以提醒")
            return
        end
        table_info.notice_time = cur_time
    else
        CommonHelper.ShowTips("冷却中")
    end    
end

function M:OnAddClientRobot( data, req_data )
    self.reqAddCpu = false;
    local table_idx = (self.playing_page_idx - 1) * 2 + req_data.table_idx
    local table_info = self.table_info_2_user[table_idx]
    local user = data;
    user.isCpu = true;
    user.nickname = CommonHelper.GetCPUName(user.roleID,true)
    if table_info ~= nil then
        if table_info.user_list == nil then
            table_info.user_list = {};
        end
        local isAdd = false;
        local addIdx = 0;
        for i=1,self.playerCount do
            if table_info.user_list[i] == nil then
                addIdx = i;
                break;
            end
        end
        if addIdx > 0 then
            table_info.user_list[addIdx] = user;
        end
        self:UpdateAllData()
    end
end

function M:OnClickAddPlayingUser(go, page_idx, idx)
    if self.select_user_idx ~= nil then
        local table_idx = (self.playing_page_idx - 1) * 2 + page_idx
        local table_info = self.table_info_2_user[table_idx]

        local user = self.waiting_user[self.select_user_idx]
        table.remove(self.waiting_user, self.select_user_idx)

        table_info.user_list[idx] = user

        self.select_user_idx = nil
        self:UpdateAllData()
        if self.bef_select then
            self.bef_select:SetActive(false)
        end
    end
end

--[[
    在分配中的删掉直接 放到待分配列表里面
]]
function M:OnClickDeletePlayingUser(go, page_idx, idx)
    local table_idx = (self.playing_page_idx - 1) * 2 + page_idx
    local table_info = self.table_info_2_user[table_idx]

    local user = table_info.user_list[idx]
    if user ~= nil then
        table_info.user_list[idx] = nil
        if user.isCpu ~= true then
            table.insert(self.waiting_user, user)
            self:SortWaitingUser()
        end
        self:UpdateAllData()
    end
end

function M:OnClickWaitingUserItem(go, page_idx, idx,binder)
    local cur_idx = self:GetWaitingDataIdx(page_idx, idx)
    self.select_user_idx = cur_idx
    self:UpdatePage(self.waiting_page_idx, self.waitingBinder, self.waiting_user, 2)

    if self.bef_select then
        self.bef_select:SetActive(false)
    end
    if binder then
        self.bef_select = binder.select
        binder.select:SetActive(true)
    end
end

function M:OnUpdateUserItem(elemsBinder, data, data_idx, pos_idx, playing_is_gray)
    self.super.OnUpdateUserItem(self, elemsBinder, data, data_idx, pos_idx, playing_is_gray)

    if elemsBinder.selectBg ~= nil then
        elemsBinder.selectBg:SetActive(self.select_user_idx == data_idx)
    end
end

function M:UpdatePage(page_idx, elemsBinder, datas, pos_idx)
    self.super.UpdatePage(self, page_idx, elemsBinder, datas, pos_idx)
end

function M:UpdatePlayingPage()
    local elemsBinder = self.playingBinder
    local page_idx = self.playing_page_idx

    local table_idx1 = (page_idx - 1) * 2 + 1
    local table_idx2 = (page_idx - 1) * 2 + 2

    local table_info1 = self:GetTableInfo(table_idx1)
    local table_info2 = self:GetTableInfo(table_idx2)

    local page1Binder = CommonHelper.GetUIElemBinder(elemsBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(elemsBinder.page2)
    page1Binder.tableName.text = string.format(i18NStr.TOURNAMENT_MANAGE_TABLE,  table_idx1)
    page2Binder.tableName.text = string.format(i18NStr.TOURNAMENT_MANAGE_TABLE, table_idx2)

    for _, go in ipairs(page1Binder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        local data = table_info1.user_list[_]
        if data == nil then
            binder.emptyRoot:SetActive(true)
            binder.userRoot:SetActive(false)
        else
            binder.emptyRoot:SetActive(false)
            binder.userRoot:SetActive(true)
            self:OnUpdateUserItem(binder, data, _, 1, true)
        end
    end

    for _, go in ipairs(page2Binder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        local data = table_info2.user_list[_]
        if data == nil then
            binder.emptyRoot:SetActive(true)
            binder.userRoot:SetActive(false)
        else
            binder.emptyRoot:SetActive(false)
            binder.userRoot:SetActive(true)
            self:OnUpdateUserItem(binder, data, _, 1, true)
        end
    end

    self:UpdateRandomBtn(1)
    self:UpdateRandomBtn(2)
    self:RefreshPosInfo(1)
    self:RefreshPosInfo(2)
end

function M:UpdateRandomBtn(idx)
    local pageBinder = CommonHelper.GetUIElemBinder(self.playingBinder["page"..idx])
    local table_idx = (self.playing_page_idx - 1) * 2 + idx
    local table_info = self.table_info_2_user[table_idx]

    local sprite_name = "pos_random"
    if table_info.is_random then
        sprite_name = "pos_random"
    end
    pageBinder.randomImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, sprite_name)

    for _, go in ipairs(pageBinder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        local sprite_name = "pos_random"
        if table_info.is_random then
            sprite_name = "pos_random"
        else
            sprite_name = pos_idx_2_sprite_name[_]
        end
        binder.posImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, sprite_name)
    end
end

function M:GetPlayingCount()
    local playing_count = 0
    for _, table_info in ipairs(self.table_info_2_user) do
        for i = 1, self.playerCount do
            if table_info.user_list[i] ~= nil then
                playing_count = playing_count + 1
            end
        end
    end
    return playing_count
end

function M:GetTableInfo(table_idx)
    local table_info = self.table_info_2_user[table_idx]
    if table_info == nil then
        local init_scores = {}
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        for i = 1, self.playerCount do
            init_scores[i] = cur_enter_build_data.matchInfo.initialPoints
        end
        table_info = {
            user_list = {},
            is_random = true,
            init_scores = init_scores
        }
        self.table_info_2_user[table_idx] = table_info
    end
        
    return table_info
end

function M:UpdateAllData()
    self:UpdatePlayingPage()
    self:UpdatePage(self.waiting_page_idx, self.waitingBinder, self.waiting_user, 2)
    local playing_count = self:GetPlayingCount()
    self.playingBinder.player_num.text = string.format("%s", playing_count)
    self.waitingBinder.player_num.text = string.format("%s", #self.waiting_user)
end

local waiting_user_sort_status = {
    [EnumDefine.SelfBuildStatus.Ready] = 1,
    [EnumDefine.SelfBuildStatus.Playing] = 4,
    [EnumDefine.SelfBuildStatus.Enter] = 2,
    [EnumDefine.SelfBuildStatus.NotEnter] = 3,
}
local function sort_waiting_user(user_a, user_b)
    local a = waiting_user_sort_status[user_a.status]
    local b = waiting_user_sort_status[user_b.status]
    if a < b then
        return true
    else
        return false
    end
end

function M:SortWaitingUser()
    if #self.waiting_user > 0 then
        table.sort(self.waiting_user, sort_waiting_user)
    end
end

--[[
    自动填充
]]
function M:AutoTable(table_idx)
    local table_info = self.table_info_2_user[table_idx]
    if #self.waiting_user <= 0 then
        return
    end
    local readyUsers = {};
    local deleteUsers = {};
    for k,v in pairs(self.waiting_user) do
        if v.status == EnumDefine.SelfBuildStatus.Ready then
            table.insert(readyUsers,v);
        end
    end

    if #readyUsers <= 0 then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_MANAGE_AUTO_ERROR)
        return
    end

    for i = 1, self.playerCount do
        local user = table_info.user_list[i]
        if #readyUsers <= 0 then

            break;
        end
        if user == nil then
            local index = math.random(1,#readyUsers)
            user = readyUsers[index]
            if user.status == EnumDefine.SelfBuildStatus.Ready then
                table.remove(readyUsers, index)
                table.insert(deleteUsers,user);
                table_info.user_list[i] = user
            end
        end
    end
    for k,v in pairs(deleteUsers) do
        for _index,usr in pairs(self.waiting_user) do
            if usr == v then
                print("deleteUsers ",usr.userID);
                table.remove(self.waiting_user,_index);
                break;
            end
        end
    end
end

function M:StartTable(table_idx)
    local table_info = self.table_info_2_user[table_idx]
    local user_ids = {}
    for _, user in pairs(table_info.user_list) do
        if user ~= nil then
            table.insert(user_ids, user.userID)
        end
    end
    if #user_ids < self.playerCount then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_MANAGE_START_TABLE_ERROR_1)
        return false
    end
    local init_scores = table_info.init_scores
    if table_info.is_random then
        --随机打乱一下顺序
        local idxs = {}
        init_scores = {}
        for i = 1, self.playerCount do
            idxs[i] = i
        end
        local random_ids = {}
        for i = 1, self.playerCount - 1 do
            local r = math.random(1, #idxs)
            local idx = idxs[r]
            random_ids[i] = user_ids[idx]
            table.remove(idxs, r)
            init_scores[i] = table_info.init_scores[idx]
        end
        random_ids[self.playerCount] = user_ids[idxs[1]]
        init_scores[self.playerCount] = table_info.init_scores[idxs[1]]
        user_ids = random_ids
    end
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:allocateSelfUser(user_ids, cur_enter_build_data.matchID, table_idx, init_scores)
    return true
end

function M:StartAllTable( ... )
    local allUserList = {};
    local allScoreList = {};
    for k,table_info in pairs(self.table_info_2_user) do
        local user_ids = {}
        for _, user in pairs(table_info.user_list) do
            if user ~= nil then
                table.insert(user_ids, user.userID)
            end
        end
        if #user_ids >= self.playerCount then
            local init_scores = table_info.init_scores
            if table_info.is_random then
                --随机打乱一下顺序
                local idxs = {}
                init_scores = {}
                for i = 1, self.playerCount do
                    idxs[i] = i
                end
                local random_ids = {}
                for i = 1, self.playerCount - 1 do
                    local r = math.random(1, #idxs)
                    local idx = idxs[r]
                    random_ids[i] = user_ids[idx]
                    table.remove(idxs, r)
                    init_scores[i] = table_info.init_scores[idx]
                end
                random_ids[self.playerCount] = user_ids[idxs[1]]
                init_scores[self.playerCount] = table_info.init_scores[idxs[1]]
                user_ids = random_ids
            end
            for _k,v in pairs(user_ids) do
                table.insert(allUserList,v)
            end
            for _k,v in pairs(init_scores) do
                table.insert(allScoreList,v)
            end
        end
    end
    if #allUserList > 0 then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:allocateSelfUser(allUserList, cur_enter_build_data.matchID, 0, allScoreList)
    end
end

function M:OnGetSelfManageInfo()
    local user_data = self.matchModel:GetCurBuildUserData()
    if user_data == nil then
        --清空prefab上默认数据
        user_data = {}
        return
    end
    -- user_data = {}
    -- for i = 1, 100 do
    --     local status = math.random(EnumDefine.SelfBuildStatus.Ready, EnumDefine.SelfBuildStatus.NotEnter)
    --     table.insert(user_data, {nickname = "nickname" .. i, userID = i, status = status})
    -- end
    --已分配：所有已经分配的用户，按分配顺序展示
    --待分配：所有受邀请用户+所有入室并可以准备的用户（包括对局中用户），已准备用户靠前展示
    local waiting_user = {}
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if self.table_info_2_user == nil and cache_table_info_2_user ~= nil then
        if cache_math_id == cur_enter_build_data.matchID then
            self.table_info_2_user = cache_table_info_2_user
        end
    end
    
    if self.table_info_2_user == nil then
        self.table_info_2_user = {}
        for _, user in ipairs(user_data) do
            table.insert(waiting_user, user)
        end
    else
        local userid_dic = {}
        for _, user in ipairs(user_data) do
            userid_dic[user.userID] = user
        end
        local table_userid_dic = {}
        for _, table_info in pairs(self.table_info_2_user) do
            for __, user in pairs(table_info.user_list) do
                if user ~= nil then
                    local refresh_user = userid_dic[user.userID]
                    if refresh_user == nil and user.isCpu ~= true then
                         --不存在了设置为空
                        table_info.user_list[__] = nil
                    else
                        --更新user
                        if user.isCpu ~= true then
                            table_info.user_list[__] = refresh_user
                            table_userid_dic[user.userID] = refresh_user
                        else
                            table_info.user_list[__] = user
                            table_userid_dic[user.userID] = user
                        end
                        
                    end
                end
            end
        end
        for _, user in ipairs(user_data) do
            if table_userid_dic[user.userID] == nil then
                table.insert(waiting_user, user)
            end
        end
    end
    
    self.waiting_user = waiting_user
    self:SortWaitingUser()
    self:UpdateAllData()
end

function M:OnKickSelfUser(data, req_data)
    for _, user in ipairs(self.waiting_user) do
        if user.userID == req_data.userID then
            table.remove(self.waiting_user, _)
            break
        end
    end
    self:UpdateAllData()
end

function M:OnAllocateSelfUser(data, req_data, code)
    --local cur_enter_build_data = self.matchModel:GetCurBuildData()
    --self.matchModel:getSelfManageInfo(cur_enter_build_data.matchID)
    if code ~= 0 then
        if code == 318 or code == 109 then--用户已注销
            local tip =  string.format(i18NStr.CUSTOM_MATCH_START_FAIL_ACCOUNT_1, req_data.table_idx)
            CommonHelper.ShowTips(tip)
            self.uiElemsBinder.errorTips.text = ""
        elseif code == 302 or code == 317 then --用户未在邀请名单
            local tip = string.format(i18NStr.CUSTOM_MATCH_START_FAIL_REMOVE_1, req_data.table_idx)
            CommonHelper.ShowTips(tip)
            self.uiElemsBinder.errorTips.text = ""
        elseif code == 211 or code == 206 then--自建赛未开始
            local tip = string.format(i18NStr["error_code_"..code])
            CommonHelper.ShowTips(tip)
            self.uiElemsBinder.errorTips.text = ""
        else
            local tip = string.format(i18NStr.TOURNAMENT_MANAGE_TABLE_USER_NOT_READY, req_data.table_idx)
            CommonHelper.ShowTips(tip)
            self.uiElemsBinder.errorTips.text = ""
        end
    else
        if req_data.table_idx ~= nil then
            --去掉
            local table_info = self.table_info_2_user[req_data.table_idx]
            if table_info ~= nil then
                self.table_info_2_user[req_data.table_idx] = nil
                for _, user in ipairs(table_info.user_list) do
                    user.status = EnumDefine.SelfBuildStatus.Playing
                    table.insert(self.waiting_user, user)
                end
            end
            self:SortWaitingUser()
            self:UpdateAllData()
        end
    end
end

function M:OnGetSelfTableConfig(data,req_data)
    if data and self:IsShowed() and req_data.importWay == 2 then
        --需要处理一下这个数据
        self.table_info_2_user = {};
        local user_data = self.matchModel:GetCurBuildUserData()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        if user_data == nil then
            user_data = {};
        end
        local userid_dic = {};
        local table_userid_dic = {};
        for _, user in ipairs(user_data) do
            userid_dic[user.userID] = user
        end
        for k,tb in pairs( data.tableConfigs or {}) do
            local userConfigs = {}
            self.table_info_2_user[k] = {user_list={},init_scores={},is_random=true};
            for _,user in pairs(tb.userConfigs or {}) do
                if userid_dic[user.userID] ~= nil then
                    userConfigs[user.order] = userid_dic[user.userID]
                    if user.position == 0 then
                        self.table_info_2_user[k].is_random = true;
                    else
                        self.table_info_2_user[k].is_random = false;
                    end
                    self.table_info_2_user[k].init_scores[user.order] = user.points
                end
                table_userid_dic[user.userID] = user;
            end
            -- tb.userConfigs = userConfigs
            self.table_info_2_user[k].user_list = userConfigs;
            for i=1,self.playerCount do
                if self.table_info_2_user[k].init_scores[i] == nil then
                    self.table_info_2_user[k].init_scores[i] = cur_enter_build_data.matchInfo.initialPoints
                end
            end
        end
        self.waiting_user = {};
        for _, user in ipairs(user_data) do
            if table_userid_dic[user.userID] == nil then
                table.insert(self.waiting_user, user)
            end
        end
        self:UpdateAllData()
    end
end

function M:OnSelfRemindPrepare(data,req_data)
    
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.playingBinder.titleName.text = i18NStr.TOURNAMENT_MANAGE_TITLE_ASSIGNED
    self.waitingBinder.titleName.text = i18NStr.TOURNAMENT_MANAGE_TITLE_WAIT_ASSIGN
end

return M
