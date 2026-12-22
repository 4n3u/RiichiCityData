--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/14 11:23:17
    Comment: 自建賽管理，隨機界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local img_gray_color =  Color.New(213 / 255,222 / 255, 232 / 255, 1)
local img_normal_color =  Color.New(1, 1, 1, 1)
local txt_normal_color = Color.New(20 / 255, 22 / 255, 88 / 255, 1)
local txt_green_color = Color.New(14/ 255, 190 / 255, 118 / 255, 0.7)
local txt_gray_color = Color.New(161 / 255, 171 / 255, 194 / 255, 1)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.playingBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.playingNode)
    self.waitingBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.waitingNode)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.playerCount = cur_enter_build_data.matchInfo.playerCount
    self.playing_page_idx = 1
    self.waiting_page_idx = 1
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.my_user_id = my_user_id
    self:OnGetSelfManageInfo()
    self:UpdateRefreshBtn(true)
    self.timerTable:Append(self.OnMinuteTimer, 15, -1, self)
end

function M:OnMinuteTimer( ... )
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if cur_enter_build_data ~= nil then
        self.matchModel:getSelfManageInfo(cur_enter_build_data.matchID)
    end
end

function M:OnRefresh()
    
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.refreshBtn, self.OnClickRefreshBtn)

    local playingBinder = self.playingBinder
    local page1Binder = CommonHelper.GetUIElemBinder(playingBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(playingBinder.page2)
    UITools.AddSelfButtonClick(self, playingBinder.leftArrow, self.OnClickPlayingLeftArrow)
    UITools.AddSelfButtonClick(self, playingBinder.rightArrow, self.OnClickPlayingRightArrow)
    for idx, go in ipairs(page1Binder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfButtonClick(self, binder.deleteBtn, self.OnClickDeletePlayingUser, 1, idx)
        if binder.addBg ~= nil then
            UITools.AddSelfButtonClick(self, binder.addBg, self.OnClickAddPlayingUser, 1, idx)
        end
        
    end
    for idx, go in ipairs(page2Binder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfButtonClick(self, binder.deleteBtn, self.OnClickDeletePlayingUser, 2, idx)
        if binder.addBg ~= nil then
            UITools.AddSelfButtonClick(self, binder.addBg, self.OnClickAddPlayingUser, 2, idx)
        end
    end

    local waitingBinder = self.waitingBinder
    local page1Binder = CommonHelper.GetUIElemBinder(waitingBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(waitingBinder.page2)
    local page3Binder =  CommonHelper.GetUIElemBinder(waitingBinder.page3)
    UITools.AddSelfButtonClick(self, waitingBinder.leftArrow, self.OnClickWaitingLeftArrow)
    UITools.AddSelfButtonClick(self, waitingBinder.rightArrow, self.OnClickWaitingRightArrow)
    for idx, go in ipairs(page1Binder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfButtonClick(self, binder.deleteBtn, self.OnClickDeleteWaitingUser, 1, idx)
        UITools.AddSelfClickHandle(self, go, self.OnClickWaitingUserItem, 1, idx,binder)
    end
    for idx, go in ipairs(page2Binder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfButtonClick(self, binder.deleteBtn, self.OnClickDeleteWaitingUser, 2, idx)
        UITools.AddSelfClickHandle(self, go, self.OnClickWaitingUserItem, 2, idx,binder)
    end

    for idx, go in ipairs(page3Binder.user_list) do
        local binder = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfButtonClick(self, binder.deleteBtn, self.OnClickDeleteWaitingUser, 3, idx)
        UITools.AddSelfClickHandle(self, go, self.OnClickWaitingUserItem, 3, idx,binder)
    end
    Event.AddSelfListener(self, NetEvt.getSelfManageInfo, self.OnGetSelfManageInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    UITools.RemoveSelfClickHandle(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickRefreshBtn()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:getSelfManageInfo(cur_enter_build_data.matchID)
    self:UpdateRefreshBtn(false)
    self.timerTable:Append(function()
        self:UpdateRefreshBtn(true)
    end, 3, 1)
    
end

function M:OnClickPlayingLeftArrow()

    if self.playing_page_idx <= 1 then
        return
    end
    
    self.playing_page_idx = self.playing_page_idx - 1
    if self.playing_page_idx <= 1 then
        self.playingBinder.leftArrow.gameObject:SetActive(false)
    end
    self:UpdatePage(self.playing_page_idx, self.playingBinder, self.playing_user, 1)
end

function M:OnClickPlayingRightArrow()
    self.playingBinder.leftArrow.gameObject:SetActive(true)
    self.playing_page_idx = self.playing_page_idx + 1
    self:UpdatePage(self.playing_page_idx, self.playingBinder, self.playing_user, 1)
end

function M:OnClickWaitingLeftArrow()
    if self.waiting_page_idx <= 1 then
        return
    end
    self.waiting_page_idx = self.waiting_page_idx - 1
    if self.waiting_page_idx <= 1 then
        self.waitingBinder.leftArrow.gameObject:SetActive(false)
    end
    self:UpdatePage(self.waiting_page_idx, self.waitingBinder, self.waiting_user, 2)
end

function M:OnClickWaitingRightArrow()
    self.waitingBinder.leftArrow.gameObject:SetActive(true)
    self.waiting_page_idx = self.waiting_page_idx + 1
    self:UpdatePage(self.waiting_page_idx, self.waitingBinder, self.waiting_user, 2)
end

function M:OnClickDeletePlayingUser(go, page_idx, idx)
    local cur_idx = self:GetDataIdx(self.playing_page_idx, self.playingBinder, page_idx, idx)
    local user = self.playing_user[cur_idx]
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.BUILD_MANAGE_KICK_TITLE, function()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:kickSelfUser(user.userID, cur_enter_build_data.matchID)
    end, nil, nil, i18NStr.COMMON_NAME_QUEREN, i18NStr.COMMON_NAME_QUXIAO)
end

function M:OnClickAddPlayingUser(go, page_idx, idx)

end

function M:OnClickDeleteWaitingUser(go, page_idx, idx)
    local cur_idx = self:GetWaitingDataIdx(page_idx, idx)
    local user = self.waiting_user[cur_idx]
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.BUILD_MANAGE_KICK_TITLE, function()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:kickSelfUser(user.userID, cur_enter_build_data.matchID)
    end, nil, nil, i18NStr.COMMON_NAME_QUEREN, i18NStr.COMMON_NAME_QUXIAO)
end

function M:OnClickWaitingUserItem(go, page_idx, idx,binder)

end

function M:GetDataIdx(cur_idx, elemsBinder, page_idx, idx)
    local page1Binder = CommonHelper.GetUIElemBinder(elemsBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(elemsBinder.page2)
    local page1_count = #page1Binder.user_list
    local page2_count = #page2Binder.user_list
    local page3_count = #page2Binder.user_list
    local page_count = page1_count + page2_count + page3_count

    local pre_count = (cur_idx - 1) * page_count
    local cur_idx = pre_count + idx
    if page_idx == 2 then
        cur_idx = pre_count + page1_count + idx
    end
    if page_idx == 3 then
        cur_idx = pre_count + page1_count + page2_count + idx
    end
    return cur_idx
end

function M:GetWaitingDataIdx(page_idx, idx)
    return self:GetDataIdx(self.waiting_page_idx, self.waitingBinder, page_idx, idx)
end

--[[
    pos_idx: 1 上面
    2:下面UI
]]
function M:OnUpdateUserItem(elemsBinder, data, data_idx, pos_idx, playing_is_gray)
    elemsBinder.roleName.text = data.nickname

    --进入未准备
    if data.status == EnumDefine.SelfBuildStatus.Enter then
        elemsBinder.bg.color = img_normal_color
        elemsBinder.deleteImg.color = img_gray_color

        elemsBinder.state.gameObject:SetActive(true)
        elemsBinder.state.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "icon_green")

        if data.isCpu then
            elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "cpu_icon")
        else
            local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
            elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, icon_name)
        end
        elemsBinder.roleIcon:SetNativeSize();
    elseif data.status == EnumDefine.SelfBuildStatus.NotEnter then
        --邀请 但未进入
        elemsBinder.bg.color = img_gray_color
        elemsBinder.deleteImg.color = img_gray_color
        elemsBinder.state.gameObject:SetActive(false)
        
        if data.isCpu then
            elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "cpu_icon")
        else
            local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
            elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, icon_name)
        end
        elemsBinder.roleIcon:SetNativeSize();
    else
        elemsBinder.bg.color = img_normal_color
        elemsBinder.deleteImg.color = img_normal_color

        if data.isCpu then
            elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "cpu_icon")
        else
            local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
            elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, icon_name)
        end
        elemsBinder.roleIcon:SetNativeSize()

        elemsBinder.state.gameObject:SetActive(true)
        if data.status == EnumDefine.SelfBuildStatus.Playing then
            elemsBinder.state.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "icon_business")
        else

            elemsBinder.state.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "icon_green_ok")
        end


        if pos_idx == 2 or playing_is_gray then
            if data.status == EnumDefine.SelfBuildStatus.Playing then
                --指定顺序界面时候 待分配里面 游戏中玩家置灰
                elemsBinder.bg.color = img_normal_color
                elemsBinder.deleteImg.color = img_normal_color
                elemsBinder.state.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "icon_business")
                if data.isCpu then
                    elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew", "cpu_icon")
                else
                    local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
                    elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentRoleMgr, icon_name)
                end
                elemsBinder.roleIcon:SetNativeSize();
            end
        end
    end

    if pos_idx == 2 then
        elemsBinder.deleteBtn.gameObject:SetActive(data.userID ~= self.my_user_id)
    end
    elemsBinder.state:SetNativeSize()
end

function M:UpdatePage(page_idx, elemsBinder, datas, pos_idx)
    local page1Binder = CommonHelper.GetUIElemBinder(elemsBinder.page1)
    local page2Binder = CommonHelper.GetUIElemBinder(elemsBinder.page2)
    local page1_count = #page1Binder.user_list
    local page2_count = #page2Binder.user_list
    local page3_count = 0 
    local page3Binder = nil
    if pos_idx == 2 then
        page3Binder = CommonHelper.GetUIElemBinder(elemsBinder.page3)
        page3_count = #page3Binder.user_list
    end

    if pos_idx == 1 then
        if page1Binder.name then
            page1Binder.name.text = string.format(i18NStr.TOURNAMENT_MANAGE_TABLE,page_idx * 2-1)
        end
        if page2Binder.name then
            page2Binder.name.text = string.format(i18NStr.TOURNAMENT_MANAGE_TABLE,page_idx * 2)
        end
    end

    local page_count = page1_count + page2_count + page3_count
    local pre_count = (page_idx - 1) * page_count

    --page1
    for i = 1, page1_count do
        local data_idx = pre_count + i
        local data = datas[data_idx]
        local go = page1Binder.user_list[i]
        if data == nil then
            go:SetActive(false)
        else
            go:SetActive(true)
            self:OnUpdateUserItem(CommonHelper.GetUIElemBinder(go), data, data_idx, pos_idx)
        end
    end

    --page2
    for i = 1, page2_count do
        local data_idx = pre_count + page1_count + i
        local data = datas[data_idx]
        local go = page2Binder.user_list[i]
        if data == nil then
            go:SetActive(false)
        else
            go:SetActive(true)
            self:OnUpdateUserItem(CommonHelper.GetUIElemBinder(go), data, data_idx, pos_idx)
        end
    end

    --page3 
    if pos_idx == 2 then
        for i = 1, page3_count do
            local data_idx = pre_count + page1_count + page2_count + i
            local data = datas[data_idx]
            local go = page3Binder.user_list[i]
            if data == nil then
                go:SetActive(false)
            else
                go:SetActive(true)
                self:OnUpdateUserItem(CommonHelper.GetUIElemBinder(go), data, data_idx, pos_idx)
            end
        end
    end
   

    
    if (#datas - pre_count) <= page_count then
        if elemsBinder.rightArrow ~= nil then
            elemsBinder.rightArrow.gameObject:SetActive(false)
        end
    else
        if elemsBinder.rightArrow ~= nil then
            elemsBinder.rightArrow.gameObject:SetActive(true)
        end
    end
end

function M:UpdateRefreshBtn(is_enable)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.unRefreshBtn.gameObject:SetActive(not is_enable)
    uiElemsBinder.refreshBtn.gameObject:SetActive(is_enable)
end

function M:OnGetSelfManageInfo()
    local user_data = self.matchModel:GetCurBuildUserData()
    if user_data == nil then
        --清空默认数据
        user_data = {}
    end
    -- for i = 1, 100 do
    --     table.insert(user_data, {nickname = "nickname" .. i})
    -- end
    local playingBinder = self.playingBinder
    local waitingBinder = self.waitingBinder

    --去掉管理員自己
    local playing_user = {}
    local waiting_user = {}
    for _, user in ipairs(user_data) do
        if user.status == EnumDefine.SelfBuildStatus.Playing then
            table.insert(playing_user, user)
        else
            table.insert(waiting_user, user)
        end
    end
    self.playing_user = playing_user
    self.waiting_user = waiting_user

    self:UpdatePage(self.playing_page_idx, self.playingBinder, self.playing_user, 1)
    self:UpdatePage(self.waiting_page_idx, self.waitingBinder, self.waiting_user, 2)

    playingBinder.player_num.text = string.format("%s", #playing_user)
    waitingBinder.player_num.text = string.format("%s", #waiting_user)
end

function M:OnKickSelfUser(data, req_data)
    self:OnGetSelfManageInfo()
end

function M:UpdateLanguage()
    --self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.playingBinder.titleName.text = i18NStr.TOURNAMENT_MANAGE_TITLE_PLAYING
    self.waitingBinder.titleName.text = i18NStr.TOURNAMENT_MANAGE_TITLE_WAITING
end

return M
