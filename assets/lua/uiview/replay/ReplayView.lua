--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/14 11:45:04
    Comment: 牌谱回看
]]
local TimerTable       = require "Common/TimerTable"
local UIListView       = require "UIView/Common/UIListView"
local UIScrollRect     = require "UIView/Common/UIScrollRect"
local EGameCmptType    = require "ProceStates/Game/EGameCmptType"
local UIViewBase       = require "Modules/UIView/UIViewBase"
local csharp           = csharp
local Application      = csharp.Application
local RuntimePlatform  = csharp.RuntimePlatform
local isPcPlatform     = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
local isMobilePlatform = Application.isMobilePlatform
local Util             = csharp.Util
---@class ReplayView
local M = class(UIViewBase)

local game_end_type_to_color = 
{
    [EMjGameEndType.ZiMo]       = Color.New(81 / 255, 230 / 255, 148 / 255, 1),
    [EMjGameEndType.ChiHu]      = Color.New(237 / 255, 92/255, 157 / 255, 1),
    [EMjGameEndType.Cheat]      = Color.New(155 / 255, 116 /255, 255 / 255, 1),
    [EMjGameEndType.HuangCheat] = Color.New(155 / 255, 116 /255, 255 / 255, 1),
    --other
}

local game_end_taiwan_name = {
    [EMjGameEndType.ZiMo] = "TAI_MAHJONG_LOG_ENDWAY_1",
    [EMjGameEndType.ChiHu] = "TAI_MAHJONG_LOG_ENDWAY_2_1",
    [EMjGameEndType.HuanPai] = "TAI_MAHJONG_LOG_ENDWAY_3",
    [EMjGameEndType.QiQiangYiEnd] = "TAI_MAHJONG_LOG_ENDWAY_2_1",
    [EMjGameEndType.QiQiangYiAndZiMoEnd] = "TAI_MAHJONG_LOG_ENDWAY_1",
    [EMjGameEndType.QiQiangYiAndChiHuEnd] = "TAI_MAHJONG_LOG_ENDWAY_2_1",
    [EMjGameEndType.BaXianGuoHaiEnd] = "TAI_MAHJONG_LOG_ENDWAY_1",
    [EMjGameEndType.BaXianGuoHaiAndZiMoEnd] = "TAI_MAHJONG_LOG_ENDWAY_1"
}

local other_end_type_color = Color.New(137 / 255, 150 / 255, 226 / 255, 1)
local playing_type_color   = Color.New(95 / 255, 1, 121 / 255, 1)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.gameListView = UIListView.new(uiElemsBinder.gameListView,  self.OnInitGameItem,self.OnUpdateGameItem, self)
    self.gameListView:SetItemSizeFun(self.OnSetItemSize)
    self.roundListView = UIListView.new(uiElemsBinder.roundListView, self.OnInitRoundItem, self.OnUpdateRoundItem, self)
    self.shaCodeView = nil
    self.shaCodeDetailView = nil
    self.can_ctrl = true
    self.player_count = 4
    self.bleed_switch_pos = nil
    self.canvasGroup = LuaUtil.GetOrAddComponent(viewGo.transform, typeof("UnityEngine.CanvasGroup"))
end

--[[
    獲取一局數據，計算出round 信息
    event_idx,限制在event_idx为止
]]

function M:GetCurRoundData(record_idx, select_chair_id)
    local cur_room_data = self.cur_room_data
    local hand_record =  cur_room_data.handRecord[record_idx]
    local is_last_record = record_idx == self.gameCount
    local round_datas = self.record_to_round_datas[record_idx]
    if round_datas == nil then
        round_datas = {}
        self.record_to_round_datas[record_idx] = round_datas
    end

    local cur_round_data = round_datas[select_chair_id]
    if cur_round_data ~= nil then
        return cur_round_data
    end
    cur_round_data = {}
    round_datas[select_chair_id] = cur_round_data

    local select_player
    local select_user_id
    for _, player in ipairs(hand_record.players) do
        if player.position == (select_chair_id - 1) then
            select_player = player
            select_user_id = player.userId
            break
        end
    end
    if select_player == nil then
        logError("GetCurRoundData select_player is nil record_idx:%s, select_chair_id:%s, hand_record:%s", record_idx, select_chair_id, TableUtil.ToString(hand_record))
        return
    end

    local game_start_data
    local game_start_event_data
    for _, record in ipairs(hand_record.handEventRecord) do
        if record.eventType == EMjReplayEventType.GameStart and record.userId == select_user_id then
            game_start_data = record.data
            game_start_event_data = record
            break
        end
    end

    local round_list = {}
    cur_round_data.round_list = round_list
    cur_round_data.game_start_data = game_start_data

    local round_num = 0
    if self.game_mode == EnumDefine.GameModeType.Seventeen then
        -- 十七步里非庄家的第0巡为庄家出完牌那一刻
        if (select_chair_id - 1) ~= game_start_data.dealer_pos then
            local firstActionBrc = nil
            for _, record in ipairs(hand_record.handEventRecord) do
                if record.eventType == EMjReplayEventType.ActionBrc and (record.userId ~= select_user_id) then
                    firstActionBrc = record
                    break
                end
            end
            if firstActionBrc then
                table.insert(round_list, {round = round_num, eventPos = firstActionBrc.eventPos})
            end
        end
        if #round_list == 0 then
            -- 如果没有人出牌，起始为选完牌之后，如果还没选牌则初始为游戏开始时
            local lastChooseEndBrc = nil
            for _, record in ipairs(hand_record.handEventRecord) do
                if record.eventType == EMjReplayEventType.SeventeenChooseEnd then
                    lastChooseEndBrc = record
                end
            end
            if lastChooseEndBrc then
                table.insert(round_list, {round = round_num, eventPos = lastChooseEndBrc.eventPos})
            else
                table.insert(round_list, {round = round_num, eventPos = game_start_event_data.eventPos})
            end
        end
    else
        if (select_chair_id - 1) == game_start_data.dealer_pos then
            --庄家开局为1巡开始
            round_num = 1
        end
        table.insert(round_list, {round = round_num, eventPos = game_start_event_data.eventPos})
    end

    for _, record in ipairs(hand_record.handEventRecord) do
        --观战状态下 会显示当前能查看到的记录
        if is_last_record and self.limit_event_idx ~= nil and _ > self.limit_event_idx then
            break
        end
        if record.userId == 0 or record.userId == select_user_id then
            if self.game_mode == EnumDefine.GameModeType.Seventeen then
                --自己出牌后 巡数+1
                if record.eventType == EMjReplayEventType.ActionBrc then
                    round_num = round_num + 1
                    table.insert(round_list, {round = round_num, eventPos = record.eventPos,del = _})
                end
            else
                if record.eventType == EMjReplayEventType.SendCurrentAction then
                    --自己摸牌后 巡数+1
                    -- if record.data.in_card ~= 0 then
                        round_num = round_num + 1
                        table.insert(round_list, {round = round_num, eventPos = record.eventPos,del = _})
                        --东西
                    -- end
                end
            end
        end
    end

    return cur_round_data
end

function M:OnShow(_,jump_game_idx)
    if CommonHelper.IsWatchingWindow() then
        self.ViewGo:SetActive(false)
        Event.Brocast(InternalEvt.getreplayview)
    end
    self.timerTable = TimerTable.new()

    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    --巡的信息
    self.record_to_round_datas = {}
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type ReplayModel
    self.replayModel = replayModel
    self.gameReplay = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.is_watching = false
    local cur_room_data = replayModel:GetCurRoomData()
    self.cur_room_data = cur_room_data
    self.player_count = cur_room_data.playerCount
    self.game_mode = cur_room_data.options.game_mode
    self.uiElemsBinder.gameBg:SetActive(false)
    self.uiElemsBinder.roundBg:SetActive(false)

    self:InitGameData()
    self:UpdateGameIdx()
    self:UpdateRoundIdx()
    self.isPlaying = false
    self:UpdatePlayStatus()
    self:ListenFasterInput()

    if self.uiElemsBinder.detailBg then
        self.shaCodeDetailView = self:CreateChildView(nil, UISubViewDef.ShaCodeDetail,self.uiElemsBinder.detailBg)
    end
    Event.Brocast(InternalEvt.on_curroom_init)
    Event.Brocast(InternalEvt.replay_change_round_done,nil,nil)

    if jump_game_idx then
        --跳到指定场
        self:OnClickGameItem(nil,nil,jump_game_idx)
    end
end

function M:IsNextRoundResult()
    --local cur_room_data = self.cur_room_data
    if self.roundIdx == self.roundTotal then
        --下一场必结束
        return true
    else
        return false
    end
end

function M:GetVideoSliderPoint()
    local cur_room_data = self.cur_room_data
    local hand_record =  cur_room_data.handRecord[self.gameIdx].handEventRecord
    local pointMap = {}
    for i,v in pairs(hand_record)do
        if v.eventType ==  EMjReplayEventType.SendOtherAction or v.eventType == EMjReplayEventType.SendCurrentAction
                or v.eventType == EMjReplayEventType.ActionBrc then
            table.insert(pointMap,v)
        end
        --table.insert(pointMap,v)
        --[[if v.eventType ==  EMjReplayEventType.SendOtherAction or v.eventType == EMjReplayEventType.GameEnd  or v.eventType == EMjReplayEventType.ActionBrc then
            table.insert(pointMap,v)
        end]]
    end
    return pointMap
end

function M:IsNextStepResult()
    local cur_room_data = self.cur_room_data
    local hand_record =  cur_room_data.handRecord[self.gameIdx]
    if not self.event_idx then
        for _, record in ipairs(hand_record.handEventRecord) do
            if record.eventType == EMjReplayEventType.ActionBrc or (record.eventType == EMjReplayEventType.SendCurrentAction ) then --and record.data.in_card ~= 0
                self.event_idx = _
                break
            end
        end
    end

    if not hand_record.handEventRecord[self.event_idx + 1] then
        return false
    end
    if hand_record.handEventRecord[self.event_idx + 1].eventType == EMjReplayEventType.RoomEnd or hand_record.handEventRecord[self.event_idx + 1].eventType == EMjReplayEventType.GameEnd then
        --self.isPlaying = false
        return true
    end
    return false
end

--监听PC端输入
function M:ListenFasterInput()

    if self.inputTimer ~= nil then
        self.inputTimer:Stop()
        self.inputTimer = nil
    end
    local boundary = 0.08

    local isShowResult = function()
        local isshow = false
        local views = {
            UIViewDef.GameResultScore,
            UIViewDef.BleedResultSingle,
            UIViewDef.GameResultSingle,
            UIViewDef.GameResultFinal,
            UIViewDef.GameResultLiuJu,
            UIViewDef.GameSet
            }
        for k,v in pairs(views) do
            if GameModules.UIMgr:IsViewShow(v.viewName) then
                isshow = true
                break
            end
        end
        return isshow
    end

    local otherUIShow = function()
        local person = GameModules.UIMgr:IsViewShow(UIViewDef.PersonalPopup.viewName)
        return person or not FunctionUtil.GetCanvasGroupBlocksRaycasts(self.canvasGroup)
    end

    local isTouchDown = function()
        if isMobilePlatform then
            if csharp.Input.touchCount > 0 then 
                local touch = csharp.Input.GetTouch(0)
                if touch.phase == csharp.TouchPhase.Began then
                    return true
                else
                    return false
                end
            else
                return false
            end
        else
            --在电脑上
            return csharp.Input.GetMouseButtonDown(0) or csharp.Input.GetMouseButtonDown(1)
        end
    end

    self.inputTimer = self.timerTable:Append(function()
        if isTouchDown() then
            if not Util.IsPointerOverUIObject() and otherUIShow() == false  then
                if self:CheckTipsShow() == false then
                    if csharp.Input.GetMouseButtonDown(0) then
                        self:OnClickForward()
                    elseif csharp.Input.GetMouseButtonDown(1) then
                        self:OnClickBack()
                    end
                end
            end
        end
        if isMobilePlatform then
            -- //
        else
            local offset = csharp.Input.GetAxis("Mouse ScrollWheel")
            if otherUIShow() == false and not Util.IsPointerOverUIObject() then
                if offset > boundary then
                    if isShowResult() == false then
                       self:WheelLeft()
                    end
                elseif offset < - boundary then
                    if isShowResult() == false then
                        self:WheelRight()
                    end
                end
            end
        end
    end,0,-1)
end

function M:WheelLeft()
    self:OnClickRoundLeft()
end

function M:WheelRight()
    self:OnClickRoundRight()
end

function M:InitGameData()
    self.limit_event_idx = nil
    self.limit_record_idx = nil
    self.cur_event_pos = nil
    local cur_room_data = self.cur_room_data
    self.gameIdx = 1
    self.gameCount = #cur_room_data.handRecord
    self.roundIdx = 1
    local replayModel = self.replayModel

    if self.uiElemsBinder.savedImg ~= nil then
        self.uiElemsBinder.savedImg:SetActive(false)
    end

    local showList = {}
    if self.game_mode == EnumDefine.GameModeType.Bleed then
        for k,data in ipairs(cur_room_data.handRecord or {}) do
            for _,v in ipairs(data.bleed_hu_list or {}) do
                local item = TableUtil.CloneTable(data)
                item.hu_data = v
                item.hu_times = _
                item.game_idx = k
                item.quanFeng = data.quanFeng
                item.changCi = data.changCi
                table.insert(showList,item)
            end
        end
    else
        showList =  cur_room_data.handRecord
    end

    self.gameListView:UpdateListData(showList)
    self:GoToRecordIdx()
    self:UpdateCollectState()
    local replay_setting = replayModel:GetCurSetting()
    local is_show_replay_view = replay_setting[EMjSettingType.ShowReplayView]
end

--[[
    是否播放中
]]
function M:IsGameDataPlaying(game_end_data, game_idx)
    return false
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.saveBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.saveBtn, self.OnClickSave)
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameLeftBtn, self.OnClickGameLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGame)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameRightBtn, self.OnClickGameRight)

    UITools.AddSelfClickHandle(self, uiElemsBinder.roundLeftBtn, self.OnClickRoundLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roundBtn, self.OnClickRound)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roundRightBtn, self.OnClickRoundRight)

    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickBack)
    UITools.AddSelfClickHandle(self, uiElemsBinder.playBtn, self.OnClickPlay)
    UITools.AddSelfClickHandle(self, uiElemsBinder.stopBtn, self.OnClickStop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fowardBtn, self.OnClickForward)

    --新增
    if uiElemsBinder.showBtn then
        UITools.AddSelfClickHandle(self, uiElemsBinder.showBtn, self.OnClickShow)
    end

    if uiElemsBinder.hideBtn then
        UITools.AddSelfClickHandle(self, uiElemsBinder.hideBtn, self.OnClickHide)
    end
 
    if uiElemsBinder.shaCodeBtn then
        UITools.AddSelfClickHandle(self, uiElemsBinder.shaCodeBtn, self.OnClickShaCode)
    end

    Event.AddSelfListener(self, InternalEvt.update_event_idx, self.OnUpdateEventIdx)
    Event.AddSelfListener(self, InternalEvt.replay_change_look_chair_id, self.OnChangeLookChairID)

    --Event.AddSelfListener(self,InternalEvt.update_sha_code,self.OnUpdateBaoPai)
    Event.AddSelfListener(self,InternalEvt.replay_change_round_idx,self.OnUpdateBaoPai)
    Event.AddSelfListener(self,InternalEvt.shacode_play_update,self.OnUpdateBaoPai)



    Event.AddSelfListener(self, InternalEvt.replay_game_end, self.OnGameEnd)
    Event.AddSelfListener(self, InternalEvt.replay_to_limit_pos, self.OnReplayToLimitPos)

    Event.AddSelfListener(self, InternalEvt.on_global_point_down, self.OnGlobalPointDown)

    Event.AddSelfListener(self, InternalEvt.replay_next_step, self.OnClickForward)
    Event.AddSelfListener(self, InternalEvt.replay_pre_step, self.OnClickBack)
    Event.AddSelfListener(self, InternalEvt.replay_next_round, self.OnClickRoundRight)
    Event.AddSelfListener(self, InternalEvt.replay_pre_round, self.OnClickRoundLeft)
    Event.AddSelfListener(self, InternalEvt.replay_play, self.OnClickPlay)
    Event.AddSelfListener(self, InternalEvt.replay_stop, self.OnClickStop)
    Event.AddSelfListener(self, InternalEvt.replay_showpaishan, self.OnClickShowpaishan)
    Event.AddSelfListener(self, InternalEvt.replay_showhandcard, self.OnClickShowHandCard)
    Event.AddSelfListener(self, InternalEvt.replay_restart, self.OnClickRestart)
    Event.AddSelfListener(self, InternalEvt.getreplayview, self.OnGetrePlayView)

    Event.AddSelfListener(self, NetEvt.collectPaiPu, self.OnCollectPaiPu)

    --nick_name
    Event.AddSelfListener(self,InternalEvt.update_replay_set, self.OnUpdateNickName)
    Event.AddSelfListener(self, InternalEvt.updateLiveModelSetting,self.OnUpdateLiveModelSetting)


end

function M:OnUpdateBaoPai()
    self.timerTable:Append(function()
        local game = GameModules.ProceMgr:GetCurrProce():GetGame();
        self.gameTable = GameModules.ProceMgr:GetCurrProce():GetGame().gameTable;
        ---@type ReplayComponent
        self.replayCom = game:GetComponent(EGameCmptType.Replay)
        self.gameTable:RefreshGangBao(self.replayCom.event_idx);
    end,0.01,1)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cur_round_item_info = nil
    self.gameIdx = nil
    self.event_idx = nil    
end

--界面销毁
function M:OnDestroy()
    self:StopWaitingAimTimer()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    
    if self.inputTimer ~= nil then
        self.inputTimer:Stop()
        self.inputTimer = nil
    end
    if self.shaCodeDetailView then
        self.shaCodeDetailView:OnDestroy()
    end
end

function M:StopWaitingAimTimer()
    if self.waiting_aim_timer then
        self.waiting_aim_timer:Stop()
        self.waiting_aim_timer = nil
    end
end

function M:CheckCanCtrl()
    --是否禁用动画
    if self.is_watching then
        local watch_sets = self.replayModel:GetWatchSet()
        if watch_sets[EMjSettingType.ShowAnim] == false then
            return true
        end
    else
        local replay_sets = self.replayModel:GetReplaySet()
        if replay_sets[EMjSettingType.ShowAnim] == false then
            return true
        end
    end
    if not self.can_ctrl then
        return false
    else
        
        --bleed change card ald?
        if  self.gameTable and self.gameTable:GetIsPlayingExchangeCard() then
            return false
        end

        local action_ctrl = {
            [-1] = false,
            [EMjActionType.ActionZuoChi] = true,
            [EMjActionType.ActionZhongChi] = true,
            [EMjActionType.ActionYouChi] = true,
            [EMjActionType.ActionPeng] = true,
            [EMjActionType.ActionMingGang] = true,
            [EMjActionType.ActionBuGang] = true,
            [EMjActionType.ActionAnGang] = true,
            [EMjActionType.ActionPullNorth] = true,
        }
        --当前的事件
        local t = 0.4
        if self.event_idx and self.gameIdx then
            local hand_record = self.cur_room_data.handRecord[self.gameIdx]
            local event = hand_record.handEventRecord[self.event_idx + 1]
            if event and event.data then
                if event.data.is_li_zhi then
                    t = 1.4
                else
                    for _,v in pairs(event.data.action_list or {}) do
                        if action_ctrl[v] then
                            t = 0.7
                            break
                        end
                    end
                end
            end
        end
        self.can_ctrl = false
        self:StopWaitingAimTimer()
        self.waiting_aim_timer = self.timerTable:Append(function()
            self.can_ctrl = true    
        end,t,1)
        return true
    end
end

function M:GoToRecordIdx(is_change_chair)
    local replayModel = self.replayModel
    local cur_round_data = self:GetCurRoundData(self.gameIdx, replayModel:GetLookChairID())
    self.cur_round_data = cur_round_data
    self.roundTotal = #cur_round_data.round_list

    self.roundListView:UpdateListData(cur_round_data.round_list)

    if self.roundIdx then
        self.roundListView:ScrollTo(self.roundIdx)
    end

    if self.gameIdx then
        self.gameListView:ScrollTo(self.gameIdx)
    end

    self.cur_round_list = cur_round_data.round_list
    --Event.Brocast(NetEvt.s2c_cmd_game_start, cur_round_data.game_start_data)
    -- log("game_start_data = %s", TableUtil.ToString(cur_round_data.game_start_data))
    --self.gameReplay:S2CGameStart(cur_round_data.game_start_data)
    --Event.Brocast(InternalEvt.replay_change_record_idx, self.record_idx, self.select_chair_id)
    if self.cur_event_pos ~= nil then
        Event.Brocast(InternalEvt.replay_change_round_idx, self.gameIdx, self.cur_event_pos,is_change_chair)
    else
  
        self.cur_event_pos = self.cur_round_list[self.roundIdx].eventPos
        Event.Brocast(InternalEvt.replay_change_round_idx, self.gameIdx, self.cur_round_list[self.roundIdx].eventPos,is_change_chair)
    end
    Event.Brocast(InternalEvt.on_eventIdx_change,self.cur_event_pos)
    self.isPlaying = false
    self:UpdatePlayStatus()
end

function M:GetBleedHuPoint(profit_list,user_id)
    for k,v in pairs(profit_list or {}) do
        if v.user_id == user_id then
            return v.point_profit
        end
    end
    return 0
end

function M:GetPlayerData(players, user_id)
    for _, player in ipairs(players) do
        if player.userId == user_id then
            return player
        end
    end
end

function M:GetUserProfit(user_profit, user_id)
    for _, profit in ipairs(user_profit) do
        if profit.user_id == user_id then
            return profit
        end
    end
end

function M:GetReduceUserProfit(user_profit)
    for _, profit in ipairs(user_profit) do
        if profit.point_profit < 0  then
            return profit
        end
    end
end

function M:GetBaoList(user_profit,win_infos,fangchong_uid)
    local bao_list = {}
    for _, profit in ipairs(user_profit or {}) do
        if profit.is_bao_pai and profit.user_id ~= fangchong_uid then
            local has_inclue = false
            for _,user in ipairs(win_infos or {}) do
                if user.user_id == profit.user_id then
                    has_inclue = true
                    break
                end
            end
            if has_inclue == false then
                table.insert(bao_list,profit)
            end
        end
    end
    return bao_list
end

function M:SetNickName(nameTxt, player_data)

    if player_data == nil then
        nameTxt.text =  ""
        return
    end
    
    if self.replayModel:IsHideName() or not self.replayModel:GetCurRoomData().isWithUser then
        if  self.my_user_id  == player_data.userId then
            nameTxt.text = i18NStr.GUIDE_STYLE_TITLE_2
        else
            nameTxt.text = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, player_data.position + 1)
        end
    else
        local name =  CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data)
        nameTxt.text =  name
    end
end

function M:RefreshArrow()
    if self.cur_room_data.handRecord then
        local count = #self.cur_room_data.handRecord
        if count > 0 then
            local item = self.gameListView:GetItemGoByDataIdx(count)
            if item then
                self.uiElemsBinder.arrowDown:SetActive(false)
            else
                self.uiElemsBinder.arrowDown:SetActive(true)
            end
        end
    end
end

function M:OnSetItemSize(item_data, data, data_idx)

    if self.game_mode == EnumDefine.GameModeType.Bleed  then
        local hu_data = data.hu_data
        local hu_type = hu_data.hu_type
        if hu_type == 1 then
            item_data.cachedItemSize = 108
        else
            local all_count = #hu_data.hu_users + 1 
            local hight_cfg = {
                [1] = 108,
                [2] = 165,
                [3] = 225,
                [4] = 282,
                [5] = 340,
                [6] = 398,
                [7] = 456,
            }
            item_data.cachedItemSize = hight_cfg[all_count]
        end
        return
    end

    local game_end_data = data.game_end_data
    if self:IsGameDataPlaying(game_end_data, data_idx) then
        item_data.cachedItemSize = 108
        return
    end

    if game_end_data.end_type == EMjGameEndType.VoteTermination or game_end_data.end_type == EMjGameEndType.ForcedEnd then
        item_data.cachedItemSize = 108
        return
    end

    if game_end_data.end_type == EMjGameEndType.ZiMo then
        item_data.cachedItemSize = 108
    elseif game_end_data.end_type == EMjGameEndType.ChiHu or game_end_data.end_type ==  EMjGameEndType.QiQiangYiEnd or game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd  then
        --存在多个人胡的情况(最多两人)
        local win_count = #game_end_data.win_info
        local bao_list = self:GetBaoList(game_end_data.user_profit,game_end_data.win_info,data.fangchong_uid)
        local bao_count = #bao_list
        local all_count = win_count + bao_count + 1 
        local hight_cfg = {
            [1] = 108,
            [2] = 165,
            [3] = 225,
            [4] = 282,
            [5] = 340,
            [6] = 398,
            [7] = 456,
        }
        item_data.cachedItemSize = hight_cfg[all_count]
    elseif game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd then
        item_data.cachedItemSize = 225
    elseif game_end_data.end_type == EMjGameEndType.HuanPai then
        local has_profit = false
        if game_end_data.user_profit ~= nil and #game_end_data.user_profit > 0 then
            for _, profit in ipairs(game_end_data.user_profit) do
                if profit.point_profit ~= 0 then
                    has_profit = true
                    break
                end
            end
        end

        if game_end_data.win_info == nil or #game_end_data.win_info <= 0 or not has_profit then
            item_data.cachedItemSize = 108
        else
            local new_win_info = {}
            for k,v in pairs(game_end_data.win_info or {}) do
               local user_id = v.user_id
               local profit = self:GetUserProfit(game_end_data.user_profit, user_id)
               if profit.point_profit > 0 then
                table.insert(new_win_info,v)
               end
            end
            local win_count = #new_win_info
            if win_count == 1 then
                item_data.cachedItemSize = 108
            elseif win_count == 2 then
                item_data.cachedItemSize = 165
            else
                item_data.cachedItemSize = 225
            end
        end
    elseif game_end_data.end_type == EMjGameEndType.Cheat or game_end_data.end_type == EMjGameEndType.HuangCheat  then
        item_data.cachedItemSize = 165
    else
        item_data.cachedItemSize = 108
    end
end

function M:OnInitGameItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateGameItem(item_info, data, data_idx)
    if self.game_mode == EnumDefine.GameModeType.Bleed then
        self:OnUpdateBleedGameItem(item_info,data,data_idx)
    else
        self:OnUpdateBaseGameItem(item_info,data,data_idx)
    end    
end

function M:OnUpdateBleedGameItem(item_info,data,data_idx)
    self:RefreshArrow()
    local elemsBinder = item_info.elemsBinder
    --重置所有布局
    elemsBinder.zimoLayout:SetActive(false)
    elemsBinder.rongLayout:SetActive(false)
    elemsBinder.baoLayout:SetActive(false)
    elemsBinder.chongLayout:SetActive(false)
    elemsBinder.huangLayout:SetActive(false)
    elemsBinder.singleLayout:SetActive(false)
    elemsBinder.cheatLayout:SetActive(false)
    elemsBinder.bleedLayout:SetActive(false)
    local hu_data = data.hu_data
    local the_round = 1
    local one_user = hu_data.hu_users[1]
    if one_user then
        the_round = one_user.round
    end

    UITools.RemoveSelfClickHandle(self,elemsBinder.bg )
    UITools.AddSelfClickHandle(self, elemsBinder.bg, self.OnClickBleedHuItem, data,data.hu_data, data_idx)
    local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
    elemsBinder.nameTxt.text = ""
    elemsBinder.txt.text = ""
    local game_start = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
    elemsBinder.nameTxt2.text = game_start.."-"..string.format(i18NStr.Fury_Waves_Result_Log_Text_1,data.hu_times)
    local hu_type = hu_data.hu_type
    if hu_type == 0 then
       --荣和
       elemsBinder.rongLayout:SetActive(true)
       for idx,go in pairs(elemsBinder.ronglist or {} ) do
           if idx <= #hu_data.hu_users then
               go:SetActive(true)
               local user_data = hu_data.hu_users[idx]
               local ele = CommonHelper.GetUIElemBinder(go)
               local user_id = user_data.user_id
               local player_data = self:GetPlayerData(data.players, user_id)
               local point = self:GetBleedHuPoint(hu_data.profit_list, user_id)
               self:SetNickName(ele.name, player_data)
               if point == 0 then
                  ele.score.text = "+0"
               else
                  ele.score.text = FormatUtil.FormatScore(point)
               end
           else
               go:SetActive(false)
           end
       end
       elemsBinder.rongTypeTxt.text = i18NStr.GAME_END_TYPE_NAME_0
       elemsBinder.chongLayout:SetActive(true)
       local chongEle = CommonHelper.GetUIElemBinder(elemsBinder.chonglist[1])
       elemsBinder.chongTypeTxt.text = i18NStr.GAME_END_TYPE_NAME_CHONG
       local player_data = self:GetPlayerData(data.players, hu_data.chong_user_id)
       self:SetNickName( chongEle.name, player_data)
       local point = self:GetBleedHuPoint(hu_data.profit_list, hu_data.chong_user_id)
       if point == 0 then
            chongEle.score.text = "-0"
        else
            chongEle.score.text = FormatUtil.FormatScore(point) 
       end
       
    elseif hu_type == 1 then
       --自摸
       elemsBinder.ziMoTypeTxt.text = i18NStr.GAME_END_TYPE_NAME_1
       elemsBinder.zimoLayout:SetActive(true)
       local hu_user = hu_data.hu_users[1]
       local player_data = self:GetPlayerData(data.players, hu_user.user_id)
       local ele = CommonHelper.GetUIElemBinder(elemsBinder.zimolist[1])
       self:SetNickName(ele.name, player_data)
       local profit = self:GetBleedHuPoint(hu_data.profit_list, hu_user.user_id)
       if profit == 0 then
          ele.score.text = "+0"
       else
          ele.score.text = FormatUtil.FormatScore(profit)
       end
    end
end

function M:OnClickBleedHuItem(go,data,hu_data)

    --先切场
    if self.gameIdx ~= data.game_idx then
        self.cur_event_pos = nil
        self.gameIdx = data.game_idx
        self.uiElemsBinder.gameBg:SetActive(false)
        self.roundIdx = 1
        self:GoToRecordIdx()
        self:UpdateGameIdx()
        self:UpdateRoundIdx()        
    end

    local one_user = hu_data.hu_users[1]
    if one_user == nil then
        return 
    end
    local look_chair_id =  self.gameTable:GetLookChairID()
    local aim_round_player_id = 0

    local find_user_id = nil
    if hu_data.hu_type == 1 then
        --自摸的人
        find_user_id = hu_data.hu_users[1].user_id
    elseif hu_data.hu_type == 0 then
        find_user_id = hu_data.chong_user_id
    end

    if find_user_id then
        local player_data = self:GetPlayerData(data.players,find_user_id)
        aim_round_player_id = player_data.position + 1
    end

    if look_chair_id ~= aim_round_player_id then
        --需要切换视角（先切换视角）
        --切换视角
        self.uiElemsBinder.gameBg:SetActive(false)
        local aim_event_pos = hu_data.eventPos --需要跳转到的eventPos
        local pos_idx = GameHelper.ChairIDToPosIdx(look_chair_id,aim_round_player_id, 4)
        self.bleed_switch_pos = aim_event_pos
        Event.Brocast(InternalEvt.on_bleed_replay_change_look,nil,pos_idx)
        self:UpdateRoundIdx()
        self.uiElemsBinder.roundBg:SetActive(false)
        Event.Brocast(InternalEvt.replay_change_round_idx, self.gameIdx, self.cur_event_pos)
        self.isPlaying = false
        self:UpdatePlayStatus()
        self.roundListView:ReloadDatas()

    else
        self.uiElemsBinder.roundBg:SetActive(false)
        local aim_event_pos = hu_data.eventPos --需要跳转到的eventPos
        local jump_round = #self.cur_round_list
        for i = 1, #self.cur_round_list do
            local bef_round = self.cur_round_list[i]
            local aft_round = self.cur_round_list[i+1]
            if aft_round then
                if aim_event_pos >= bef_round.eventPos and aim_event_pos <= aft_round.eventPos then
                    jump_round = i
                    break
                end
            end
        end
        self.roundIdx = jump_round
        self:UpdateRoundIdx()
        self.cur_event_pos = self.cur_round_list[self.roundIdx].eventPos
        self.uiElemsBinder.gameBg:SetActive(false)
        Event.Brocast(InternalEvt.replay_change_round_idx, self.gameIdx, self.cur_round_list[self.roundIdx].eventPos)
        self.isPlaying = false
        self:UpdatePlayStatus()
        self.roundListView:ReloadDatas()
    end
end

function M:OnUpdateBaseGameItem(item_info,data,data_idx)
    self:RefreshArrow()
    local elemsBinder = item_info.elemsBinder
    local game_end_data = data.game_end_data
    local game_start_data = data.game_start_data
    local itemGo = elemsBinder.item

    --重置所有布局
    elemsBinder.zimoLayout:SetActive(false)
    elemsBinder.rongLayout:SetActive(false)
    elemsBinder.baoLayout:SetActive(false)
    elemsBinder.chongLayout:SetActive(false)
    elemsBinder.huangLayout:SetActive(false)
    elemsBinder.singleLayout:SetActive(false)
    elemsBinder.cheatLayout:SetActive(false)
    elemsBinder.bleedLayout:SetActive(false)


    if self.player_count == EnumDefine.PlayerCount.Two and self.game_mode ~= EnumDefine.GameModeType.Seventeen then
        --清一色试炼，不一样的显示
        elemsBinder.nameTxt2.text = string.format(i18NStr.FRIEND_ROOM_CHINITSU_LOG_1,data_idx)
        elemsBinder.txt.text = ""
        elemsBinder.nameTxt.text = ""
    else
        local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
        if self.game_mode == EnumDefine.GameModeType.TaiWan then
            elemsBinder.nameTxt.text = i18NStr["TAI_MAHJONG_GAME_START_"..roundIdx]
            elemsBinder.txt.text = string.format(i18NStr.TAI_MAHJONG_GAME_DEALER, game_start_data.ben_chang_num)
            elemsBinder.nameTxt2.text = ""
        else
            elemsBinder.nameTxt.text = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
            elemsBinder.txt.text = string.format("%s %s", game_start_data.ben_chang_num, i18NStr.GAME_COMMON_BENCHANG)
            elemsBinder.nameTxt2.text = ""
        end
    end

    UITools.RemoveSelfClickHandle(self,elemsBinder.bg )
    UITools.AddSelfClickHandle(self, elemsBinder.bg, self.OnClickGameItem, data, data_idx)

    if self:IsGameDataPlaying(game_end_data, data_idx) then
        elemsBinder.singleLayout:SetActive(true)
        elemsBinder.singleTypeTxt.color = playing_type_color
        elemsBinder.singleTypeTxt.text = i18NStr.REPLAY_VIEW_GAME_PLAYING
        return
    end

    --本场
    local end_type = game_end_data.end_type
    if self.cur_room_data.playerCount == 3 and (end_type == EMjGameEndType.SiFengLianDa or end_type == EMjGameEndType.SiJiaLiZhi) then
        end_type = end_type + EMjGameEndType.SanMaStart
        game_end_data.end_type = end_type
    end

    --强制退出，或者超时结束
    if game_end_data.end_type == EMjGameEndType.VoteTermination or game_end_data.end_type == EMjGameEndType.ForcedEnd then
        elemsBinder.singleLayout:SetActive(true)
        elemsBinder.singleTypeTxt.color = other_end_type_color
        elemsBinder.singleTypeTxt.text = i18NStr["GAME_END_TYPE_NAME_"..game_end_data.end_type]
        return
    end
    
    local game_end_text_compent = nil --游戏结束txt组件

    if game_end_data.end_type == EMjGameEndType.ZiMo or game_end_data.end_type  == EMjGameEndType.BaXianGuoHaiAndZiMoEnd or game_end_data.end_type == EMjGameEndType.BaXianGuoHaiEnd  then

        elemsBinder.zimoLayout:SetActive(true)
        game_end_text_compent = elemsBinder.ziMoTypeTxt
        local user_id = game_end_data.win_info[1].user_id
        local player_data = self:GetPlayerData(data.players, user_id)
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.zimolist[1])
        self:SetNickName(ele.name, player_data)
        local profit = self:GetUserProfit(game_end_data.user_profit, user_id)
        ele.score.text = FormatUtil.FormatScore(profit.point_profit)

    elseif  game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd then
        elemsBinder.zimoLayout:SetActive(true)
        elemsBinder.ziMoTypeTxt.text = i18NStr.TAI_MAHJONG_LOG_ENDWAY_1
        local zimoEle = CommonHelper.GetUIElemBinder(elemsBinder.zimolist[1])

        elemsBinder.rongLayout:SetActive(true)
        elemsBinder.rongTypeTxt.text = i18NStr.TAI_MAHJONG_LOG_ENDWAY_2_1
        for idx,go in pairs(elemsBinder.ronglist or {} ) do
            if idx == 1 then
                local ele = CommonHelper.GetUIElemBinder(go)
                local user_id = game_end_data.win_info[idx].user_id
                local player_data = self:GetPlayerData(data.players, user_id)
                local profit = self:GetUserProfit(game_end_data.user_profit, user_id)
                self:SetNickName(ele.name, player_data)
                ele.score.text = FormatUtil.FormatScore(profit.point_profit - profit.extra_profit)
                go:SetActive(true)
                --自摸
                self:SetNickName(zimoEle.name,player_data)
                zimoEle.score.text = FormatUtil.FormatScore(profit.extra_profit)
            else
                go:SetActive(false)
            end
        end

        elemsBinder.chongLayout:SetActive(true)
        if self.game_mode == EnumDefine.GameModeType.TaiWan then
            elemsBinder.chongTypeTxt.text = i18NStr.TAI_MAHJONG_LOG_ENDWAY_2_2
        end
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.chonglist[1])
        local player_data = self:GetPlayerData(data.players, data.fangchong_uid)
        local profit = self:GetUserProfit(game_end_data.user_profit, data.fangchong_uid)
        self:SetNickName(ele.name, player_data)
        if profit then
            ele.score.text = FormatUtil.FormatScore(profit.point_profit)
        end   
    elseif game_end_data.end_type == EMjGameEndType.ChiHu or game_end_data.end_type ==  EMjGameEndType.QiQiangYiEnd or game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd   then
        --荣和
        local win_count = #game_end_data.win_info
        elemsBinder.rongLayout:SetActive(true)
        game_end_text_compent = elemsBinder.rongTypeTxt

        for idx,go in pairs(elemsBinder.ronglist or {} ) do
            if idx <= win_count then
                go:SetActive(true)
                local ele = CommonHelper.GetUIElemBinder(go)
                local user_id = game_end_data.win_info[idx].user_id
                local player_data = self:GetPlayerData(data.players, user_id)
                local profit = self:GetUserProfit(game_end_data.user_profit, user_id)
                self:SetNickName(ele.name, player_data)
                ele.score.text = FormatUtil.FormatScore(profit.point_profit)
            else
                go:SetActive(false)
            end
        end

        --包牌
        local bao_list= self:GetBaoList(game_end_data.user_profit,game_end_data.win_info,data.fangchong_uid)
        local bao_count = #bao_list
        if bao_count > 0 then
            elemsBinder.baoLayout:SetActive(true)
            elemsBinder.baoTypeTxt.text = i18NStr.GAME_COMMON_BAO_PAI
            for idx,go in ipairs(elemsBinder.baolist or {}) do
                if idx <= bao_count then
                    go:SetActive(true)
                    local ele = CommonHelper.GetUIElemBinder(go)
                    local user_id = bao_list[idx].user_id
                    local player_data = self:GetPlayerData(data.players, user_id)
                    local profit = self:GetUserProfit(game_end_data.user_profit, user_id)
                    self:SetNickName(ele.name, player_data)
                    ele.score.text = FormatUtil.FormatScore(profit.point_profit)
                else
                    go:SetActive(false)
                end
            end
        end

        --放铳
        elemsBinder.chongLayout:SetActive(true)
        if self.game_mode == EnumDefine.GameModeType.TaiWan then
            elemsBinder.chongTypeTxt.text = i18NStr.TAI_MAHJONG_LOG_ENDWAY_2_2
        else
            elemsBinder.chongTypeTxt.text = i18NStr.GAME_END_TYPE_NAME_CHONG
        end

        local ele = CommonHelper.GetUIElemBinder(elemsBinder.chonglist[1])
        if game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd then
            --7抢1 
            local profit = self:GetReduceUserProfit(game_end_data.user_profit)
            if profit then
                ele.score.text = FormatUtil.FormatScore(profit.point_profit)
            end
            local player_data = self:GetPlayerData(data.players, profit.user_id)
            self:SetNickName(ele.name, player_data)

        else
            local player_data = self:GetPlayerData(data.players, data.fangchong_uid)
            local profit = self:GetUserProfit(game_end_data.user_profit, data.fangchong_uid)
            self:SetNickName(ele.name, player_data)
            if profit then
                ele.score.text = FormatUtil.FormatScore(profit.point_profit)
            end   
        end

    elseif game_end_data.end_type == EMjGameEndType.HuanPai then

        local has_profit = false
        if game_end_data.user_profit ~= nil and #game_end_data.user_profit > 0 then
            for _, profit in ipairs(game_end_data.user_profit) do
                if profit.point_profit ~= 0 then
                    has_profit = true
                    break
                end
            end
        end
        if game_end_data.win_info == nil or #game_end_data.win_info <= 0 or not has_profit then
            elemsBinder.singleLayout:SetActive(true)
            game_end_text_compent = elemsBinder.singleTypeTxt
        else
            local new_win_info = {}
            for _,v in pairs(game_end_data.win_info or {}) do
               local user_id = v.user_id
               local profit = self:GetUserProfit(game_end_data.user_profit, user_id)
               if profit.point_profit > 0 then
                table.insert(new_win_info,v)
               end
            end

            local win_count = #new_win_info
            elemsBinder.huangLayout:SetActive(true)
            game_end_text_compent = elemsBinder.huangTypeTxt

            for idx,go in ipairs(elemsBinder.huanglist or {}) do
                if idx <= win_count then
                    go:SetActive(true)
                    local ele = CommonHelper.GetUIElemBinder(go)
                    local user_id = new_win_info[idx].user_id
                    local player_data = self:GetPlayerData(data.players, user_id)
                    local profit = self:GetUserProfit(game_end_data.user_profit, user_id)
                    self:SetNickName(ele.name, player_data)
                    ele.score.text = FormatUtil.FormatScore(profit.point_profit)
                else
                    go:SetActive(false)
                end
            end
        end
    elseif game_end_data.end_type == EMjGameEndType.Cheat or game_end_data.end_type == EMjGameEndType.HuangCheat then
        --诈和/慌牌错听
        game_end_text_compent = elemsBinder.cheatTypeTxt 
        elemsBinder.cheatLayout:SetActive(true)

        --添加排序
        local sort_profit = TableUtil.CloneTable(game_end_data.user_profit)
        table.sort(sort_profit,function(a,b)
            return a.point_profit > b.point_profit
        end)
        for idx,go in ipairs(elemsBinder.cheatlist or {}) do
            local ele = CommonHelper.GetUIElemBinder(go)
            local user_id = sort_profit[idx].user_id
            local player_data = self:GetPlayerData(data.players, user_id)
            local profit = self:GetUserProfit(sort_profit, user_id)
            self:SetNickName(ele.name, player_data)
            ele.score.text = FormatUtil.FormatScore(profit.point_profit)     
        end
    else
        elemsBinder.singleLayout:SetActive(true)
        game_end_text_compent = elemsBinder.singleTypeTxt
    end
    
    local end_type_color = game_end_type_to_color[game_end_data.end_type]
    if end_type_color == nil then
        end_type_color = other_end_type_color
    end
    --other_end_type_color
    if game_end_text_compent  then
        game_end_text_compent.color = end_type_color

        if self.game_mode == EnumDefine.GameModeType.TaiWan then
            local key = game_end_taiwan_name[game_end_data.end_type]
             game_end_text_compent.text = i18NStr[key]
        else
            game_end_text_compent.text = i18NStr["GAME_END_TYPE_NAME_"..game_end_data.end_type]
        end

        if game_end_data.end_type == EMjGameEndType.HuanPai then
            --流局满贯单独显示
            local is_liujumanguan = false
            if not FunctionUtil.IsLuaNil(game_end_data.win_info) then
                for _, info in ipairs(game_end_data.win_info) do
                    if  not FunctionUtil.IsLuaNil(info.fang_info) then
                        for _, fan in ipairs(info.fang_info) do
                            if fan.fang_type == EMjFangType.fangTypeLiuJuManGuan then
                                is_liujumanguan = true
                                break
                            end
                        end
                    end
                    if is_liujumanguan then
                        break
                    end
                end
            end
            if is_liujumanguan then
                game_end_text_compent.text = i18NStr.GAME_FANG_NAME_30
            end
        end
    end
end

function M:OnClickGameItem(go, data, data_idx)

    if self.gameIdx == data_idx then
        self.uiElemsBinder.gameBg:SetActive(false)
        return
    end
    self.cur_event_pos = nil
    self.gameIdx = data_idx
    self.uiElemsBinder.gameBg:SetActive(false)
    self.roundIdx = 1
    self:GoToRecordIdx()
    self:UpdateGameIdx()
    self:UpdateRoundIdx()
end

function M:OnInitRoundItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickRoundItem, item_info)
    return item_info
end

function M:OnUpdateRoundItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    self.cur_round_item_info = item_info
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roundTxt.text = string.format(i18NStr.REPLAY_VIEW_ROUND, data.round)
    elemsBinder.select:SetActive(data_idx == self.roundIdx)
end

function M:OnClickRoundItem(go, item_info)

    self.roundIdx = item_info.data_idx
    self:UpdateRoundIdx()
    self.uiElemsBinder.roundBg:SetActive(false)
    self.cur_event_pos = self.cur_round_list[self.roundIdx].eventPos
    Event.Brocast(InternalEvt.replay_change_round_idx, self.gameIdx, self.cur_round_list[self.roundIdx].eventPos)
    self.isPlaying = false
    self:UpdatePlayStatus()
    self.roundListView:ReloadDatas()
end

function M:OnClickSave()
    local cur_room_data = self.replayModel:GetCurRoomData()
    if cur_room_data.isCollect then
        UIHelper.ShowView(UIViewDef.CancleCollectLog, self.cur_room_data.paiPuId)
    else
        UIHelper.ShowView(UIViewDef.CollectLog, self.cur_room_data.paiPuId)
    end
end

function M:UpdateCollectState()
    if not self.replayModel:GetIsWatching() then
        --self.cur_room_data.paiPuId
        local cur_room_data = self.replayModel:GetCurRoomData()
        if self.uiElemsBinder.savedImg then
            self.uiElemsBinder.savedImg:SetActive(cur_room_data.isCollect)
        end
    end
end

function M:UpdateGameIdx()
    local data = self.cur_room_data.handRecord[self.gameIdx]
    local game_str = ""
    if  self.player_count == EnumDefine.PlayerCount.Two and self.game_mode ~= EnumDefine.GameModeType.Seventeen then
        game_str = string.format(i18NStr.FRIEND_ROOM_CHINITSU_LOG_1,self.gameIdx)
    elseif self.game_mode == EnumDefine.GameModeType.TaiWan then
        local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
        game_str = i18NStr["TAI_MAHJONG_GAME_START_"..roundIdx]
    else
        local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
        game_str = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
    end
    self.uiElemsBinder.gameTxt.text = game_str
    self.uiElemsBinder.minGameTxt.text = game_str
end

function M:OnClickGameLeft(go)

    if not self:CheckCanCtrl() then
        return 
    end

    self.gameIdx = self.gameIdx - 1
    if self.gameIdx <= 0 then
        self.gameIdx = self.gameCount
    end
    self.cur_event_pos = nil
    self.roundIdx = 1
    self:GoToRecordIdx()
    self:UpdateGameIdx()
    self:UpdateRoundIdx()
end

function M:OnClickGame()
    local is_show = not self.uiElemsBinder.gameBg.activeSelf
    self.uiElemsBinder.gameBg:SetActive(is_show)
    if is_show then
        if self.gameIdx then
            self.gameListView:ScrollTo(self.gameIdx)
        end
        self.uiElemsBinder.roundBg:SetActive(false)
        if self.shaCodeDetailView then
            self.shaCodeDetailView:Close()
        end
    end
end

function M:OnClickGameRight()

    if not self:CheckCanCtrl() then
        return 
    end

    self.gameIdx = self.gameIdx + 1
    if self.gameIdx > self.gameCount then
        self.gameIdx = 1
    end
    self.cur_event_pos = nil
    self.roundIdx = 1
    self:GoToRecordIdx()
    self:UpdateGameIdx()
    self:UpdateRoundIdx()

end

function M:UpdateRoundIdx()
    self.replayModel:SetCurRoundIdx(self.roundIdx)
    local round_data = self.cur_round_list[self.roundIdx]
    self.uiElemsBinder.roundText.text = string.format(i18NStr.REPLAY_VIEW_ROUND, round_data.round)
    self.uiElemsBinder.minRoundTxt.text = string.format(i18NStr.REPLAY_VIEW_ROUND, round_data.round)
end

function M:OnClickRoundLeft()

     if not self:CheckCanCtrl() then
        return 
    end
    self.cur_event_pos = nil
    self.roundIdx = self.roundIdx - 1
    if self.roundIdx <= 0 then
        self.gameIdx = self.gameIdx - 1
        if self.gameIdx <= 0 then
            self.gameIdx = self.gameCount
        end
        self.cur_event_pos = nil
        local cur_round_data = self:GetCurRoundData(self.gameIdx, self.replayModel:GetLookChairID())
        self.cur_round_data = cur_round_data
        self.roundIdx = #cur_round_data.round_list
        self:GoToRecordIdx()
        self:UpdateGameIdx()
        self:UpdateRoundIdx()
        return
    end
    
    self:GoToRecordIdx()
    self:UpdateRoundIdx()
end

function M:OnClickRound()
    local is_show = not self.uiElemsBinder.roundBg.activeSelf
    self.uiElemsBinder.roundBg:SetActive(is_show)
    if is_show then
        if self.roundIdx then
            self.roundListView:ScrollTo(self.roundIdx)
        end
        self.roundListView:ReloadDatas()
        self.uiElemsBinder.gameBg:SetActive(false)
        if self.shaCodeDetailView then
            self.shaCodeDetailView:Close()
        end
    end
end

function M:OnClickRoundRight()

    if not self:CheckCanCtrl() then
        return 
    end
    self.cur_event_pos = nil
    if self.roundIdx >= self.roundTotal then
        --todo等待结算界面点击会无效
        --直接跳到结束
        local replayModel = self.replayModel
        if replayModel and (not replayModel:GetIsWatching()) then
            local record_idx = self.gameIdx
            local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
            local cur_room_data = replayModel:GetCurRoomData()
            local cur_hand_record = cur_room_data.handRecord[record_idx]
            local handEventRecord = cur_hand_record.handEventRecord
            local last_index = #handEventRecord
            local last_data = handEventRecord[last_index]
            Event.Brocast(InternalEvt.replay_change_round_idx, self.gameIdx, last_data.eventPos)
        end
        return
    end

    self.roundIdx = self.roundIdx + 1
    if self.roundIdx > self.roundTotal then
        self.roundIdx = self.roundTotal
    end
    
    self:GoToRecordIdx()
    self:UpdateRoundIdx()
end

function M:OnClickBack()
    if self.isPlaying then
        self:OnClickStop()
    end
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:SetLastReplayBack(true)
    Event.Brocast(InternalEvt.replay_play_back)
    Event.Brocast(InternalEvt.shacode_play_update)    
end

function M:OnClickPlay()
    self.isPlaying = true
    self:UpdatePlayStatus()
    Event.Brocast(InternalEvt.replay_auto_playing, self.isPlaying)
end

function M:OnClickStop()
    self.isPlaying = false
    self:UpdatePlayStatus()
    Event.Brocast(InternalEvt.replay_auto_playing, self.isPlaying)
end

function M:OnClickShowpaishan(isOn)
    ---@type ReplayModel
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local watchSet = replayModel:GetWatchSet()
    watchSet[EMjSettingType.ShowHeapCards] = isOn
    Event.Brocast(InternalEvt.update_replay_set, EMjSettingType.ShowHeapCards, isOn)
end

function M:OnClickShowHandCard(isOn)
    ---@type ReplayModel
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local watchSet = replayModel:GetWatchSet()
    watchSet[EMjSettingType.ShowHands] = isOn
    Event.Brocast(InternalEvt.update_replay_set, EMjSettingType.ShowHands, isOn)
end

function M:OnClickRestart()
    self:InitGameData()
    Event.Brocast(InternalEvt.replay_change_round_idx, 1, 0)
    Event.Brocast(InternalEvt.replay_auto_playing, true)
end

function M:OnGetrePlayView()
    Event.Brocast(InternalEvt.ongetreplayview, self)
end

function M:OnClickForward()

    if not self:CheckCanCtrl() then
        return 
    end

    if self.isPlaying then
        self:OnClickStop()
    end
    Event.Brocast(InternalEvt.replay_play_forward)
    Event.Brocast(InternalEvt.shacode_play_update)
end

--展开控制
function M:OnClickShow()
    self.uiElemsBinder.maxCtrl:SetActive(true)
    self.uiElemsBinder.hideBtn.gameObject:SetActive(true)
    self.uiElemsBinder.showBtn.gameObject:SetActive(false)
    self.uiElemsBinder.playBgAnimator:Play("PlayBg_open")
end

function M:OnClickHide()
    
    self.uiElemsBinder.maxCtrl:SetActive(false)
    self.uiElemsBinder.hideBtn.gameObject:SetActive(false)
    self.uiElemsBinder.showBtn.gameObject:SetActive(true)
    self.uiElemsBinder.gameBg:SetActive(false)
    self.uiElemsBinder.roundBg:SetActive(false)
  
    if self.shaCodeDetailView then
        self.shaCodeDetailView:Close()
    end
    self.uiElemsBinder.playBgAnimator:Play("PlayBg_Close")
end

function M:OnClickShaCode()
    local is_show = self.shaCodeDetailView.IsShow
    if is_show then
        self.shaCodeDetailView:Close()
    else
        self.isPlaying = false
        self:UpdatePlayStatus()
        Event.Brocast(InternalEvt.replay_auto_playing, self.isPlaying)
        self.shaCodeDetailView:Show(self.gameIdx)
        self.uiElemsBinder.gameBg:SetActive(false)
        self.uiElemsBinder.roundBg:SetActive(false)
    end
end

function M:UpdatePlayStatus()
    self.uiElemsBinder.playBtn:SetActive(not self.isPlaying)
    self.uiElemsBinder.stopBtn:SetActive(self.isPlaying)
end

function M:OnUpdateEventIdx(event_idx, eventPos)
    
    local replayModel = self.replayModel
    local cur_round_data = self:GetCurRoundData(self.gameIdx, replayModel:GetLookChairID())
    for _, round_data in ipairs(self.cur_round_list) do
        if round_data.eventPos == eventPos then
            self.roundIdx = _
            self:UpdateRoundIdx()
            break
        end
    end
    
    if self.roundIdx then
        self.roundListView:ScrollTo(self.roundIdx)
    end
    self.roundListView:ReloadDatas()

    self.cur_event_pos = eventPos
    self.event_idx = event_idx
    Event.Brocast(InternalEvt.on_eventIdx_change,self.cur_event_pos)
    -- log("the cur_event_pos %s",self.cur_event_pos)
    -- log("the event_idx %s",self.event_idx)
end

function M:OnChangeLookChairID()
    local replayModel = self.replayModel
    local cur_round_data = self:GetCurRoundData(self.gameIdx, replayModel:GetLookChairID())
    self.cur_round_data = cur_round_data
    self.roundTotal = #cur_round_data.round_list
    self.roundListView:UpdateListData(cur_round_data.round_list)
    self.cur_round_list = cur_round_data.round_list

    --血流玩法独有
    if self.bleed_switch_pos then
        local jump_round = #self.cur_round_list
        for i = 1, #self.cur_round_list do
            local bef_round = self.cur_round_list[i]
            local aft_round = self.cur_round_list[i+1]
            if aft_round then
                if self.bleed_switch_pos >= bef_round.eventPos and self.bleed_switch_pos <= aft_round.eventPos then
                    jump_round = i
                    break
                end
            end
        end
        self.cur_event_pos =  self.cur_round_list[jump_round].eventPos
        self.bleed_switch_pos = nil
    end

    self.roundIdx = 1
    if self.cur_event_pos ~= nil then
        for _, round_data in ipairs(self.cur_round_list) do
            if round_data.eventPos <= self.cur_event_pos then
                self.roundIdx = _
            else
                break
            end
        end
    else
        self.roundIdx = 1
    end

    self:UpdateRoundIdx()
    self:GoToRecordIdx(true)
    self.isPlaying = false
    self:UpdatePlayStatus()
    self:OnUpdateBaoPai()
end

function M:OnGameEnd()
    --继续播放下一局
    if self.gameIdx < self.gameCount then
        local pre_isPlaying = self.isPlaying
        self:OnClickGameRight()

        if pre_isPlaying then
            if self.is_watching then
                self:OnClickPlay()
            --else
                --self:OnClickStop()
            end
        end
    end
end

function M:OnReplayToLimitPos()
    self.isPlaying = false
    self:UpdatePlayStatus()
end

function M:CheckTipsShow()
    return self.uiElemsBinder.gameBg.activeSelf or self.uiElemsBinder.roundBg.activeSelf
end

function M:OnGlobalPointDown(is_click_ui)
    if not is_click_ui then
        self.uiElemsBinder.gameBg:SetActive(false)
        self.uiElemsBinder.roundBg:SetActive(false)
    end
end

function M:OnCollectPaiPu(data)
    local cur_room_data = self.replayModel:GetCurRoomData()
    cur_room_data.isCollect = not data.isCancel
    cur_room_data.remark = data.remark
    self:UpdateCollectState()
end

function M:OnUpdateNickName(set_type,isOn)
    if set_type == EMjSettingType.HideName then
        self.gameListView:ReloadDatas()
    end
end

function M:OnUpdateLiveModelSetting()
    self.gameListView:ReloadDatas()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
    if self.IsShow then
        self.gameListView:ReloadDatas()
        if self.roundIdx ~= nil then
            local round_data = self.cur_round_list[self.roundIdx]
            self.uiElemsBinder.roundText.text = string.format(i18NStr.REPLAY_VIEW_ROUND, round_data.round)
            self.uiElemsBinder.minRoundTxt.text = string.format(i18NStr.REPLAY_VIEW_ROUND, round_data.round)
        end
        if self.gameIdx ~= nil then
            
            local data = self.cur_room_data.handRecord[self.gameIdx]
            local game_str = ""
            if self.player_count == EnumDefine.PlayerCount.Two and self.game_mode ~= EnumDefine.GameModeType.Seventeen then
                game_str = string.format(i18NStr.FRIEND_ROOM_CHINITSU_LOG_1,self.gameIdx)
            elseif self.game_mode == EnumDefine.GameModeType.TaiWan then
                local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
                game_str = i18NStr["TAI_MAHJONG_GAME_START_"..roundIdx]
            else
                local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
                game_str = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
            end
            self.uiElemsBinder.gameTxt.text = game_str
            self.uiElemsBinder.minGameTxt.text = game_str
        end
    end
end



return M
