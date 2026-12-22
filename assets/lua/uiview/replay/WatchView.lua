--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/20 12:11:55
    Comment: 观战列表界面
]]
local TimerTable = require "Common/TimerTable"
local UIToggleComp = require "UIView/Common/UIToggleComp"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local DropDownListComp = require "UIView/Common/DropDownListComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec3_scale = Vector3.New(0.7,0.7, 0.7)

local idx_to_gametype_cfg = {
    [1] = {gameType = EnumDefine.GamePlayType.Rank, player_count = 4},
    [2] = {gameType = EnumDefine.GamePlayType.Rank, player_count = 3},
    [3] = {gameType = EnumDefine.GamePlayType.Match},
}

local idx_to_statge_cfg = 
{
    --[1] = {stageType = 1, round = 1},
    --[2] = {stageType = 1, round = 2},
    --[1] = {stageType = 2, round = 1},
    --[2] = {stageType = 2, round = 2},
    [1] = {stageType = 3, round = 1},
    [2] = {stageType = 3, round = 2},
    [3] = {stageType = 4, round = 1},
    [4] = {stageType = 4, round = 2},
}

local last_select_watch_player_count_key = "last_select_watch_player_count_key"

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.nav_dropdowns = {}
    for _, dropGo in ipairs(uiElemsBinder.navList) do
        if _ == 2 then
            self.nav_dropdowns[_] = DropDownListComp.new(dropGo, 6, nil, self.OnNavSelect, self, _)
        else
            self.nav_dropdowns[_] = DropDownListComp.new(dropGo, 1, nil, self.OnNavSelect, self, _)
        end
    end
    self.friendToggle = UIToggleComp.new(uiElemsBinder.friendToggle, false, nil, function(is_select)
        self.replayModel:readOnlineRoom(self.select_game_type, self.select_playering_type, self.select_stage_type, self.select_round_type,nil,nil,nil,is_select)
    end)

    --self.watch_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
    self.watch_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
    --self.watch_list_view:AddDragLoad(nil, nil, self.OnDragToEnd)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.select_playering_type = EnumDefine.PlayerCount.Four
    self.show_aim = true
end

function M:OnShow(viewParams)
    self.timerTable = TimerTable.new()
    self.timerCDTable = TimerTable.new()
    self.fillTimerTable = TimerTable.new()
    self.isNotCanClickWatchItem = false
    if viewParams and viewParams.isReEnter then
        self.IsDestoryOnClose = true
        --上次点击的UI播放特效
        if self.effctGoIdx then
            self.watch_list_view:ReloadDatas()
            self.timerTable:Append(function()
                local itemGo = self.watch_list_view:GetItemGoByDataIdx(self.effctGoIdx)
                if itemGo then
                    local elemsBinder  = CommonHelper.GetUIElemBinder(itemGo)
                    self.effctGoElemsBinder = elemsBinder
                    elemsBinder.scanLineAnimator.enabled = true
                    elemsBinder.scanLineAnimator.gameObject:SetActive(true)
                    self.timerTable:Append(function()
                        elemsBinder.scanLineAnimator.enabled = false
                        elemsBinder.scanLineAnimator.gameObject:SetActive(false)
                    end,3,1);
                end
            end,0.1,1);
        end
        return
    end
    ---@type ReplayModel
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.replayModel = replayModel
    self.select_game_type = EnumDefine.GamePlayType.Rank
    --self.select_playering_type = EnumDefine.PlayerCount.Four
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local player_count = playerModel:GetSelectPlayerCount()
    self.select_playering_type = player_count --csharp.CryptoPrefs.GetInt(last_select_watch_player_count_key, EnumDefine.PlayerCount.Four)
    self.select_stage_type = EnumDefine.StateType.HotSun
    self.select_round_type = EnumDefine.RoundType.East
    local idx = 1
    for _, cfg in ipairs(idx_to_gametype_cfg) do
        if cfg.gameType == self.select_game_type and cfg.player_count == self.select_playering_type then
            idx = _
            break
        end
    end
    self.nav_dropdowns[1]:SetSelect(idx)
    self.nav_dropdowns[2]:SetSelect(1)
    replayModel:readOnlineRoom(self.select_game_type, self.select_playering_type, self.select_stage_type, self.select_round_type, nil, nil, true)
    self.imgFillAmount = 1
    --test
    -- local test_datas = {}
    -- local players = {
    --     [1] = {userId = 1, nickname = "nickname", points = 100},
    --     [2] = {userId = 2, nickname = "nickname", points = 100},
    --     [3] = {userId = 3, nickname = "nickname", points = 100},
    --     [4] = {userId = 4, nickname = "nickname", points = 100},
    -- }
    -- for i = 1, 100 do
    --     local isCollect = false
    --     if i % 5 == 0 then
    --         isCollect = true
    --     end
    --     table.insert(test_datas, {startTime = os.time(),  endTime = os.time(), players = players})
    -- end
    -- self.watch_list_view:UpdateListData(test_datas)
end

--订阅事件
function M:OnInitEvent()
    if not self.IsDestoryOnClose then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.refreshBtn.gameObject, self.OnClickRefreshBtn)

    Event.AddSelfListener(self, NetEvt.readOnlineRoom, self.OnReadOnlineRoom)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClickClose()
    for i, v in pairs(self.nav_dropdowns) do
        if v:IsSelecting() then
            v:OnClickEventMask()
            return
        end
    end
    self:Close()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.timerCDTable ~= nil then
        self.timerCDTable:Clear()
        self.timerCDTable = nil
    end
    if self.fillTimerTable ~= nil then
        self.imgFillAmount = 1
        self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
        self.fillTimerTable:Clear()
        self.fillTimerTable = nil
    end
    self.select_player_uid = nil
    self.effctGoElemsBinder = nil
end

--界面销毁
function M:OnDestroy()
    Event.RemoveSelfListener(self)
    self.effctGoIdx = nil
end

function M:OnClickRefreshBtn()
    --cd时间
    if self.imgFillAmount and self.imgFillAmount < 1 then
        CommonHelper.ShowTips(i18NStr.WATCH_VIEW_BUTTON_REFRESH_ERROR)
        return
    end
    --更新数据
    self.imgFillAmount = 0
    self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
    local isSelect = self.friendToggle:IsSelect()
    self.replayModel:readOnlineRoom(self.select_game_type, self.select_playering_type, self.select_stage_type, self.select_round_type,nil,nil,nil,isSelect)
    if self.fillTimerTable == nil then
        self.fillTimerTable = TimerTable.new()
    end
    self.fillTimerTable:Append(self.OnRefreshTimer, 0.1, -1, self)
end

function M:OnRefreshTimer()
    if self.imgFillAmount >= 1 then
        self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
        self.fillTimerTable:Clear()
        self.fillTimerTable = nil
        return
    end
    self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
    self.imgFillAmount = self.imgFillAmount + 1/50
end

function M:OnNavSelect(idx, navIdx)
    if navIdx == 2 then
        local cfg = idx_to_statge_cfg[idx]
        self.select_stage_type = cfg.stageType
        self.select_round_type = cfg.round
    else
        local cfg = idx_to_gametype_cfg[idx]
        self.select_game_type = cfg.gameType
        self.select_playering_type  = cfg.player_count
    end
    local isSelect = self.friendToggle:IsSelect()
    self.replayModel:readOnlineRoom(self.select_game_type, self.select_playering_type, self.select_stage_type, self.select_round_type,nil,nil,nil,isSelect)
end

function M:OnClickWatchItem(go, item_info, idx)
    if self.isNotCanClickWatchItem then
        log("CD被阻")
        return
    end
    self.isNotCanClickWatchItem = true
    self.timerCDTable:Append(function()
        self.isNotCanClickWatchItem = false
    end,1,1)

    self.select_player_uid = item_info.data.players[idx].userId
    if item_info.data.startTime ~= nil and item_info.data.nowTime ~= nil then
        local elapse_time = item_info.data.nowTime - item_info.data.startTime
        local delta_time = Time.realtimeSinceStartup - item_info.data.recv_time
        local cd_time = 300 - elapse_time
        cd_time = cd_time - delta_time
        if cd_time > 0 then
            --弹窗倒计时
            UIHelper.ShowView(UIViewDef.WatchCD, math.ceil(cd_time), item_info.data.roomId)
            return
        end
    end

    ---打点参数
    local parmas = {
        game_play = self.select_game_type,
        player_count = self.select_playering_type,
        stage_type = self.select_stage_type,
        round_type = self.select_round_type
    }

    ---如果上一个闪光特效存在，那么必须要暂停
    if self.effctGoIdx then
        for go,data in pairs(self.watch_list_view.item_go_2_data) do
            data.elemsBinder.scanLineAnimator.enabled = false
            data.elemsBinder.scanLineAnimator.gameObject:SetActive(false)
        end
        if self.timerTable ~= nil then
            self.timerTable:Clear()
        end
    end

    self.effctGoIdx = item_info.data_idx
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.ViewGameWatchEVD, parmas)
    self.replayModel:getRoomData(true, item_info.data.roomId)
end

function M:OnInitWatchItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    for _, binderCmp in ipairs(elemsBinder.players) do
        UITools.AddSelfClickHandleSafe(self, binderCmp.gameObject, self.OnClickWatchItem, item_info, _)
    end
    return item_info
end

function M:OnUpdateWatchItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder

    elemsBinder.animator.gameObject:SetActive(false)
    if data_idx <= 4 and self.show_aim then
        elemsBinder.animator.enabled = true
        elemsBinder.animator.gameObject:SetActive(true)
        elemsBinder.animator:Update(-0.01 * data_idx)
        if data_idx >= 4 or data_idx >= #self.online_room_data then
            self.show_aim = false
        end
    else
        elemsBinder.animator.transform.anchoredPosition = Vector3.New(0,0,0)
        FunctionUtil.SetCanvasGroupAlpha(elemsBinder.canvas,1)
        elemsBinder.animator.enabled = false
        elemsBinder.animator.gameObject:SetActive(true)
    end

    for _, binderCmp in ipairs(elemsBinder.players) do
        local binder = binderCmp:GetLuaTable()
        local player_data = data.players[_]
        if player_data ~= nil then
            binderCmp.gameObject:SetActive(true)
            binder.name_txt.text =  CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Watch,player_data)
            binder.headImg.sprite = UIHelper.LoadCustomHead(0,player_data.roleID, player_data.skinID,player_data.model, self.uiResLoaderCmptCache)
            UIHelper.LoadRankedIcon(binder.level_img,player_data.stageLevel, data.playerCount,self.uiResLoaderCmptCache)
            CommonHelper.SetHeadTag(binder.headTag, player_data.headTag, self.uiResLoaderCmptCache)
            local userTag = player_data.userTag
            if player_data.userTag == 4 then
                userTag = 0
            end
            UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Watch,player_data),userTag)
            if binder.frame ~= nil then
                local frame_id = player_data.profileFrameId
                CommonHelper.SetAvatarFrame(frame_id,binder.frame.transform,nil,cache_vec3_scale)
            end
        else
            binderCmp.gameObject:SetActive(false)
        end
    end
    if data.startTime ~= nil then
        elemsBinder.time_txt.text = DateUtil.FormatServerTimeHM(data.startTime)
    end

    if elemsBinder.scanLineAnimator.enabled then
        if data_idx == self.effctGoIdx then
            return
        end
        elemsBinder.scanLineAnimator.enabled = false
        elemsBinder.scanLineAnimator.gameObject:SetActive(false)
    end
end

function M:OnReadOnlineRoom(data, req_data)
    local replayModel = self.replayModel
    local online_room_data = replayModel:GetOnlineRoomData()
    if online_room_data == nil then
        self.online_room_data = {}
    else
        self.online_room_data = online_room_data
    end
    self.show_aim = true
    self.watch_list_view:UpdateListData(self.online_room_data)
    self.watch_list_view:ScrollTo(1)
    --self:OnPlayItemAnimator()
    if self.online_room_data == nil or #self.online_room_data <= 0 then
        self.uiElemsBinder.empty_node:SetActive(true)
        self.uiElemsBinder.scrollbarGo:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(false)
    end
    if req_data.isStageMax == true and req_data.stageType ~= nil then
        self.select_stage_type = req_data.stageType --EnumDefine.StateType.MilkyWay
        self.select_round_type = req_data.round --EnumDefine.RoundType.South
        local idx = 1
        for _, cfg_item in ipairs(idx_to_statge_cfg) do
            if cfg_item.stageType == self.select_stage_type and cfg_item.round == self.select_round_type then
                idx = _
                break
            end
        end
        self.nav_dropdowns[2]:SetSelect(idx)
    end
end

function M:OnGetRoomData(data, req_data)
    local replayModel = self.replayModel
    if req_data.isObserve then
        --观战
        replayModel:SetIsWatching(true)
        --ignoreLoading
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.Watch
        cur_room_data.options.viewParams = {isReEnter = true}
        self.IsDestoryOnClose = false
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options, self.select_player_uid)
    else
       logError("req error ? %s", TableUtil.ToString(req_data))
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.empty_txt.text = i18NStr.WATCH_VIEW_CONTENT_EMPTY_TIPS
    uiElemsBinder.friendText.text = i18NStr.WATCH_VIEW_FRINED_SETTINGS
    uiElemsBinder.titleText.text = i18NStr.TOURNAMENT_BUILD_TAB_2
    --uiElemsBinder.navNames[3].text = i18NStr.WATCH_VIEW_SORT_START_TIME
    local nav1_item_names = {}
    for i = 1, 2 do
        local cfg = idx_to_gametype_cfg[i]
        local idx = 1
        if cfg.gameType == EnumDefine.GamePlayType.Rank then
            idx = 1
        elseif cfg.gameType == EnumDefine.GamePlayType.Match then
            idx = 2
        end

        local gameType = i18NStr["WATCH_VIEW_GAME_TYPE_NAME_"..idx]
        local playerCnt = i18NStr["MATCHING_VIEW_PLYAER_" .. cfg.player_count]

        local lan = LocalizationUtil.GetLanguage()
        if lan == LanguageType.English then
            nav1_item_names[i] = string.format("%s %s", playerCnt, gameType)
        else
            nav1_item_names[i] = string.format("%s. %s", gameType, playerCnt)
        end
    end
    self.nav_dropdowns[1]:UpdateNames(nav1_item_names)
    
    local nav2_item_names = {}
    for i = 1, 4 do
        local cfg = idx_to_statge_cfg[i]
        local stageName = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. cfg.stageType]
        local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. cfg.round]
        nav2_item_names[i] = string.format("%s%s", stageName, roundName)
    end
    self.nav_dropdowns[2]:UpdateNames(nav2_item_names)
end

return M
