--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/7 16:50:22
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.watch_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = nil
    ---@type ReplayModel
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow()
    self:OnRefershView()
    self.imgFillAmount = 1
    self.timerCDTable = TimerTable.new()
    self.fillTimerTable = TimerTable.new()
    self.timerTable = TimerTable.new()
end

function M:OnRefresh()
    self:OnRefershView()
end

function M:OnRefershView()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    self.replayModel:readOnlineRoom(EnumDefine.GamePlayType.Match, 4, 0, 0, self.curTeamMatchPageData.classifyId, EnumDefine.MatchType.FLHSRace)
end


--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.refreshBtn.gameObject, self.OnClickRefreshBtn)

    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    Event.AddSelfListener(self, NetEvt.readOnlineRoom, self.OnReadOnlineRoom)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefresh()

end

function M:OnReadOnlineRoom()
    local replayModel = self.replayModel
    local online_room_data = replayModel:GetOnlineRoomData()
    if online_room_data == nil then
        self.online_room_data = {}
    else
        self.online_room_data = online_room_data
    end
    if self.online_room_data == nil or #self.online_room_data <= 0 then
        self.uiElemsBinder.emptyNode:SetActive(true)
    else
        self.uiElemsBinder.emptyNode:SetActive(false)
        self:RefershListAnimatorStart()
    end
    self.watch_list_view:UpdateListData(self.online_room_data)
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
    local stage = data.matchStage and data.matchStage or 0
    local stageName
    if stage == 0 then
        stageName = i18NStr.FLKZ_DUEL_MATCH_FIRST
        elemsBinder.watchName.text = ""
    else
        stageName = i18NStr.FLKZ_DUEL_MATCH_FINAL
        if data.stageNum then
            elemsBinder.watchName.text = string.format(i18NStr.STAR_FEEDBACK_TIMES,data.stageNum)
        else
            elemsBinder.watchName.text = ""
        end
    end
    for _, player_data in ipairs(data.players) do
        local binderCmp = elemsBinder.players[_]
        binderCmp.gameObject:SetActive(true)
        local binder = binderCmp:GetLuaTable()
        --local player_data = data.players[_]
        if player_data.identity == 1 then
            --binder.name_txt.text = CommonHelper.GetCPUName(player_data.roleID,true)
            local playerName = CommonHelper.GetCPUName(player_data.roleID,true)
            UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,playerName,player_data.userTag,EnumDefine.NameTagLayoutType.Left)
            UIHelper.LoadRankedIcon(binder.level_img,1, data.playerCount,self.uiResLoaderCmptCache)
        else
            local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Watch,player_data)
            UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,playerName,player_data.userTag,EnumDefine.NameTagLayoutType.Left)
            --binder.name_txt.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Watch,player_data)
            UIHelper.LoadRankedIcon(binder.level_img,player_data.stageLevel, data.playerCount,self.uiResLoaderCmptCache)
        end
        binder.headImg.sprite = UIHelper.LoadCustomHead(player_data.headID,player_data.roleID, player_data.skinID,player_data.model, self.uiResLoaderCmptCache)
        CommonHelper.SetAvatarFrame(player_data.profileFrameId,binder.frame)
    end
    for i = #data.players + 1, 4 do
        elemsBinder.players[i].gameObject:SetActive(false)
    end
    if data.startTime ~= nil then
        elemsBinder.time_txt.text = DateUtil.FormatServerTimeHM(data.startTime)
    end

    if self.isReadyPlayAnimator and self.animatorPlayNum and self.animatorPlayNum <= 4 then
        elemsBinder.itemRootRect.gameObject:SetActive(false)
        self.timerTable:Append(function()
            if nil == elemsBinder.animator then
                return
            end
            elemsBinder.animator.enabled = true
            elemsBinder.itemRootRect.gameObject:SetActive(true)
            elemsBinder.animator:Play("RankItem",0,0)
        end,self.animatorDelayTime,1)
        self.animatorDelayTime = self.animatorDelayTime + 0.02
        self.animatorPlayNum = self.animatorPlayNum + 1
    else
        elemsBinder.itemRootRect.gameObject:SetActive(true)
    end
end

function M:RefershListAnimatorStart()
    self.isReadyPlayAnimator = true
    self.animatorDelayTime = 0.01
    self.animatorPlayNum = 1
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable:Append(function()
        self.isReadyPlayAnimator = false
    end,1,1)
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
            UIHelper.ShowView(UIViewDef.WatchCD, math.ceil(cd_time), item_info.data.roomId,true)
            return
        end
    end
    self.replayModel:getRoomData(true, item_info.data.roomId)
end

function M:OnGetRoomData(data, req_data)
     if req_data.isObserve then
         --观战
         self.replayModel:SetIsWatching(true)
         --ignoreLoading
         local cur_room_data = self.replayModel:GetCurRoomData()
         cur_room_data.options.viewDef = UIViewDef.StarActivity
         cur_room_data.options.viewParams = 2
         GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options, self.select_player_uid)
     else
        --logError("req error ? %s", TableUtil.ToString(req_data))
    end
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
    self.replayModel:readOnlineRoom(EnumDefine.GamePlayType.Match, 4, 0, 0, self.curTeamMatchPageData.classifyId, EnumDefine.MatchType.FLHSRace)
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


function M:OnClose()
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
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.emptyTxt.text = i18NStr.WATCH_VIEW_CONTENT_EMPTY_TIPS
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
