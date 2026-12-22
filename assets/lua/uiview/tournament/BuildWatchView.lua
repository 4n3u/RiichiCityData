--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/27 20:37:34
    Comment: 自建賽觀戰
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3_scale = Vector3.New(0.7,0.7, 0.7)
function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.watch_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
    self.watch_list_view:SetItemSizeFun(self.OnSetItemSize)
    self.show_aim = true
    self.timerTable = nil
end

function M:OnShow()
    --
    self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    local cur_enter_build_data = matchModel:GetCurBuildData()
    local matchInfo = cur_enter_build_data.matchInfo
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.replayModel = replayModel
    replayModel:readOnlineRoom(EnumDefine.GamePlayType.Match, nil, 0, matchInfo.round, cur_enter_build_data.classifyID, EnumDefine.MatchType.SelfBuild)
    self.isAmind = cur_enter_build_data.isAdmin or cur_enter_build_data.ownerID == self.my_user_id
end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local matchInfo = cur_enter_build_data.matchInfo
    self.replayModel:readOnlineRoom(EnumDefine.GamePlayType.Match, nil, 0, matchInfo.round, cur_enter_build_data.classifyID, EnumDefine.MatchType.SelfBuild)
    self.isAmind = cur_enter_build_data.isAdmin or cur_enter_build_data.ownerID == self.my_user_id
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.readOnlineRoom, self.OnReadOnlineRoom)
    Event.AddSelfListener(self, NetEvt.controlSelfRoom, self.OnControlSelfRoom)
    --Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

end

--界面销毁
function M:OnDestroy()
end

function M:OnClickWatchItem(go, item_info, idx)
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
    self.replayModel:getRoomData(true, item_info.data.roomId)
end

function M:OnClickPauseBtn(go, item_info)
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.BUILD_MANAGE_PAUSE_TITLE, function()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:controlSelfRoom(1, item_info.data.roomId, cur_enter_build_data.matchID, true, item_info.data.paiPuId)
    end, nil, nil, i18NStr.COMMON_NAME_QUEREN, i18NStr.COMMON_NAME_QUXIAO)
end

function M:OnClickTerminate(go, item_info)
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.BUILD_MANAGE_TERMINATE_TITLE, function()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:controlSelfRoom(3, item_info.data.roomId, cur_enter_build_data.matchID, true, item_info.data.paiPuId)
    end, nil, nil, i18NStr.COMMON_NAME_QUEREN, i18NStr.COMMON_NAME_QUXIAO)
end

function M:OnClickResume(go, item_info)
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:controlSelfRoom(2, item_info.data.roomId, cur_enter_build_data.matchID, true, item_info.data.paiPuId)
end

function M:OnSetItemSize(item_data, data, data_idx)
    local flag = self:IsLargeBg(data)
    if flag then
        item_data.cachedItemSize = 286
    else
        item_data.cachedItemSize = 240
    end
end

function M:OnInitWatchItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    --UITools.AddSelfClickHandleSafe(self, item_info.itemGo, self.OnClickWatchItem, item_info)
    for _, binderCmp in ipairs(elemsBinder.players) do
        UITools.AddSelfClickHandleSafe(self, binderCmp.gameObject, self.OnClickWatchItem, item_info, _)
    end
    UITools.RemoveSelfClickHandle(self, elemsBinder.pauseBtn)
    UITools.RemoveSelfClickHandle(self, elemsBinder.terminateBtn)
    UITools.RemoveSelfClickHandle(self, elemsBinder.resumeBtn)
    UITools.AddSelfButtonClick(self, elemsBinder.pauseBtn, self.OnClickPauseBtn, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.terminateBtn, self.OnClickTerminate, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.resumeBtn, self.OnClickResume, item_info)

    return item_info
end

function M:OnUpdateWatchItem(item_info, data, data_idx)
    
    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder

    if data_idx <= 5 and self.show_aim then
        elemsBinder.animator.enabled = true
        elemsBinder.animator:Update(-0.01 * data_idx)
    else
        elemsBinder.animator:Update(1)
        elemsBinder.animator.enabled = false
    end

    for _, player_data in ipairs(data.players) do
        local binderCmp = elemsBinder.players[_]
        binderCmp.gameObject:SetActive(true)
        local binder = binderCmp:GetLuaTable()
        --local player_data = data.players[_]
        local playerName
        if player_data.identity == 1 then
            playerName = CommonHelper.GetCPUName(player_data.roleID,true)
            local use_count = data.playerCount == 2 and 4 or data.playerCount
            UIHelper.LoadRankedIcon(binder.level_img,1,use_count,self.uiResLoaderCmptCache)
        else
            playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Watch,player_data)
            local use_count = data.playerCount == 2 and 4 or data.playerCount
            UIHelper.LoadRankedIcon(binder.level_img,player_data.stageLevel,use_count,self.uiResLoaderCmptCache)
        end
        binder.name_txt.text = playerName
        UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,playerName,player_data.userTag)
        local frame_id = player_data.profileFrameId
        CommonHelper.SetAvatarFrame(frame_id,binder.frame.transform,nil,cache_vec3_scale)
        binder.headImg.sprite =  UIHelper.LoadCustomHead(player_data.headID,player_data.roleID, player_data.skinID,player_data.model, self.uiResLoaderCmptCache)
    end

    for i = #data.players + 1, 4 do
        elemsBinder.players[i].gameObject:SetActive(false)
    end
    if data.startTime ~= nil then
        elemsBinder.time_txt.text = DateUtil.FormatServerTimeHM(data.startTime)
    end
    elemsBinder.pauseBtn.gameObject:SetActive(not data.isPause and not data.isEnd and self.isAmind)
    elemsBinder.resumeBtn.gameObject:SetActive(data.isPause and not data.isEnd and self.isAmind)
    elemsBinder.terminateBtn.gameObject:SetActive(not data.isEnd and self.isAmind)

    local isShowLarge = self:IsLargeBg(data)
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentWatchNew", isShowLarge and "Sbc_watching_ui_di1" or "Sbc_watching_ui_di2")
    elemsBinder.bg:SetNativeSize()
    elemsBinder.playerRootRect.localPosition = Vector3.New(-5,isShowLarge and -51 or -23,0)

    elemsBinder.alphaNode.enabled = data.isPause
    elemsBinder.pauseTxt.text = i18NStr.BUILD_WATCH_PAUSE
    elemsBinder.terminateTxt.text = i18NStr.BUILD_WATCH_TERMINATE
    elemsBinder.resumeTxt.text = i18NStr.BUILD_WATCH_RESUME
end

function M:IsLargeBg(data)
    local flag1 = not data.isPause and not data.isEnd and self.isAmind
    local flag2 = data.isPause and not data.isEnd and self.isAmind
    local flag3 = not not data.isEnd and self.isAmind
    return flag1 or flag2 or flag3
end

function M:OnReadOnlineRoom()
    local replayModel = self.replayModel
    local online_room_data = replayModel:GetOnlineRoomData()
    if online_room_data == nil then
        self.online_room_data = {}
    else
        self.online_room_data = online_room_data
    end
    self.watch_list_view:UpdateListData(self.online_room_data)

    if self.show_aim then
        self.timerTable:Append(function()
            self.show_aim = false
            self.watch_list_view:ReloadDatas()
        end,1,1)
    end

    if self.online_room_data == nil or #self.online_room_data <= 0 then
        self.uiElemsBinder.empty_node:SetActive(true)
    else
        self.uiElemsBinder.empty_node:SetActive(false)
    end
end

function M:OnGetRoomData(data, req_data)
    -- local replayModel = self.replayModel
    -- if req_data.isObserve then
    --     --观战
    --     replayModel:SetIsWatching(true)
    --     --ignoreLoading
    --     local cur_room_data = replayModel:GetCurRoomData()
    --     cur_room_data.options.viewDef = UIViewDef.TournamentBuild
    --     cur_room_data.options.subViewDef = UISubViewDef.BuildWatch
    --     GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options, self.select_player_uid)
    -- else
    --    --logError("req error ? %s", TableUtil.ToString(req_data))
    -- end
end

--[[
    1:暂停  2:再开 3:终止
]]
function M:OnControlSelfRoom(ret_data, req_data)
    local is_find = false
    if req_data.roomID ~= nil then
        for _, data in ipairs(self.online_room_data) do
            if data.roomId == req_data.roomID then
                if req_data.type == 1 then
                    data.isPause = true
                elseif req_data.type == 2 then
                    data.isPause = false
                elseif req_data.type == 3 then
                    data.isEnd = true
                end
                is_find = true
                break
            end
        end
    end
    if is_find then
        self.watch_list_view:ReloadDatas()
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.empty_txt.text = i18NStr.WATCH_VIEW_CONTENT_EMPTY_TIPS
end

return M
