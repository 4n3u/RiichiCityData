--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/7/5 18:48:37
    Comment:    这个界面继承自ReplayView
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local ReplayView      = require "UIView/Replay/ReplayView"
local AIActionBox     = require "UIView/Replay/AIActionBox"
local MyActionBox     = require "UIView/Replay/MyActionBox"
local ActionList      = require "UIView/Replay/ActionList"
local ConsistentState = require "UIView/Replay/ConsistentState"
local FocusNode       = require "UIView/Replay/FocusNode"
local XiangTingState  = require "UIView/Replay/XiangTingState"
local TimerTable      = require "Common.TimerTable"

local M = class(ReplayView)

local ChiBaoPai = {
    [0x105] = 5,
    [0x115] = 21,
    [0x125] = 37,
}

local ActionMakeTag = {

    [EMjActionType.ActionChiHu] = {
        color = Color.New(252 / 255,100 / 255,175 / 255,1),
        name = "ai_study_overview_title1_table_ron",
    },
    [EMjActionType.ActionLiZhi] = {
        color = Color.New(250 / 255,180 / 255,1 / 255,1),
        name = "ai_study_overview_title1_table_riichi",
    },
    [EMjActionType.ActionZiMo] = {
        color = Color.New(252 / 255,100 / 255,175 / 255,1),
        name = "ai_study_overview_title1_table_Tsumo",
    },
}

local default_round_color = Color.New(105 / 255,169 / 255,215 / 255,1)

function M:ctor()
   
end

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.actionList           = ActionList.new(uiElemsBinder.actionNode,self.uiResLoaderCmptCache,self)
    self.aiActionBox          = AIActionBox.new(uiElemsBinder.aINode,self.uiResLoaderCmptCache,self)
    self.myActionBox          = MyActionBox.new(uiElemsBinder.myNode,self.uiResLoaderCmptCache,self)
    self.consistentState      = ConsistentState.new(uiElemsBinder.stateNode,self.uiResLoaderCmptCache,self)
    self.focusBuleNode        = FocusNode.new(uiElemsBinder.focusBlue,self)
    self.focusRedNode         = FocusNode.new(uiElemsBinder.focusRed,self)
    self.focusGreenNode       = FocusNode.new(uiElemsBinder.focusGreen,self)
    self.uiCamera             = GameModules.UIMgr:GetCamera()
    self.replayModel          = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.cur_user_id          = nil
    self.cur_room_id          = nil --当前的房间ID
    self.preFocusNode         = nil
    self.game                 = nil
    self.gameTable            = nil 
    self.enter_room_data      = nil
    self.lockCamera           = nil
    self.mainCamera           = nil
    self.ai_log_data          = nil
    self.check_ai_data        = nil --当前检索的ai数据 {gameIdx = ？,data = ？}
    self.check_ai_list        = {}  --ai数据集合{gameidx下标}
    self.check_game_list      = {}  --牌谱数据集合{gameidx下标}
    self.check_game_data      = nil --当前检索的我的数据 {gameIdx = ？,data = ？}
    self.round_ai_data        = {}  --round ai 数据缓存
    self.game_ai_data         = {}  --game ai 数据缓存 
    self.cache_xt_data        = {}  --向听数据缓存
    self.hand_rect_info       = {origin = nil,set = UnityEngine.Rect.New(-0.14,0.14,1,1)}
    self.main_rect_info       = {origin = nil,set = UnityEngine.Rect.New(-0.13,0.14,1,1)}
    self.first_event_pos      = 0 --第一个事件的eventPos
    self.in_table_enter       = false   --是否是从牌桌进入的
    self.set_adapter          = false
    self.resizeTimer          = nil
end

function M:OnShow(enter_room_data,in_table_enter)
    self.super.OnShow(self)
    self.in_table_enter  = in_table_enter
    self.game            = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.gameTable       = self.game:GetGameTable()
    self.enter_room_data = enter_room_data
    self.cur_room_id     = self.cur_room_data.roomId
    --初始化相机
    self:InitCardFace()
    self:InitCamera()
    self:ReSizeViewPortOffset()
    self:InitFoucs()
    self.cur_user_id = self.replayModel:GetAnalyzeUserId()
    --请求数据
    self.timerTable = TimerTable.new()
    self.replayModel:aiPaiPuAnalysisDetail(self.cur_room_id,self.cur_user_id)
    Event.Brocast(InternalEvt.replay_analyze_overwrite,true,self.is_cut_out)
end

function M:InitCardFace()
    local wear_card_face_id = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace)
    self.actionList:SetCardFaceId(wear_card_face_id)
    self.aiActionBox:SetCardFaceId(wear_card_face_id)
    self.myActionBox:SetCardFaceId(wear_card_face_id)
end

function M:InitCamera()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local mainCamera = game:GetGameCamera()
    local lockCamera = game:GetLockCamera()
 
    self.mainCamera = mainCamera
    self.lockCamera = lockCamera
    --初始化
    local rect1 = lockCamera.rect
    local rect2 = mainCamera.rect
    self.hand_rect_info.origin = UnityEngine.Rect.New(rect1.x,rect1.y,rect1.width,rect1.height)
    self.main_rect_info.origin = UnityEngine.Rect.New(rect2.x,rect2.y,rect2.width,rect2.height)
end

function M:ResetCamera()
    if self.mainCamera == nil then
        return
    end
    if self.lockCamera == nil then
        return
    end
    self.mainCamera.rect = self.main_rect_info.origin
    self.lockCamera.rect = self.hand_rect_info.origin
end

function M:ReSizeViewPortOffset()
    --计算出相机的偏移
    local uiElemsBinder = self.uiElemsBinder
    local screen_width = UnityEngine.Screen.width
    local screen_height = UnityEngine.Screen.height


    local w_pos = uiElemsBinder.smpOffset.transform.position
    local screenpos = self.uiCamera:WorldToScreenPoint(w_pos)

    local offset_x_ratio_1 = -(screen_width - screenpos.x) / screen_width
    local offset_y_ratio_1 = screenpos.y / screen_height

    --计算偏移
    self.main_rect_info.set = UnityEngine.Rect.New(offset_x_ratio_1,offset_y_ratio_1,1,1)
    
    local screenRatio = DeviceManager.GetScreenRatio()
    if screenRatio.x == 1 and screenRatio.y > 1 then
        self.hand_rect_info.set = UnityEngine.Rect.New(-0.14,0.14,1,0.7)
        self.focusBuleNode:SetScale(0.85)
        self.focusGreenNode:SetScale(0.85)
        self.focusRedNode:SetScale(0.85)
    else
        self.hand_rect_info.set = UnityEngine.Rect.New(-0.14,0.14,1,1)
        self.focusBuleNode:SetScale(1)
        self.focusGreenNode:SetScale(1)
        self.focusRedNode:SetScale(1)
    end

    --设置偏移
    if not self.set_adapter then
        local cmp = self.lockCamera.gameObject:GetComponent("CameraAdapter")
        if cmp then
            FunctionUtil.SetCameraAdapterRect(cmp,self.hand_rect_info.set)
            FunctionUtil.SetCameraAdapterKeepX(cmp,true)
            FunctionUtil.SetCameraAdapterKeepRect(cmp,false)
        end
        self.set_adapter = true
    end
    if self.mainCamera then
        self.mainCamera.rect = self.main_rect_info.set 
    end

    if self.lockCamera then
        self.lockCamera.rect = self.hand_rect_info.set
    end
end

function M:InitFoucs()
    self.focusBuleNode:Init(self.mainCamera,self.lockCamera,self.uiCamera,self.gameTable,self.enter_room_data)
    self.focusRedNode:Init(self.mainCamera,self.lockCamera,self.uiCamera,self.gameTable,self.enter_room_data)
    self.focusGreenNode:Init(self.mainCamera,self.lockCamera,self.uiCamera,self.gameTable,self.enter_room_data)
    self.focusBuleNode:SetName("AI")
    self.focusRedNode:SetName(i18NStr.ai_study_review_ai_me)
    self.focusGreenNode:SetName("")
    self.focusBuleNode:SetActive(false)
    self.focusRedNode:SetActive(false)
    self.focusGreenNode:SetActive(false)
    --self:RefershAILogShareBtn()
end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.setBtn, self.OnClickSet)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.calcBtn, self.OnClickCalc)
    UITools.AddSelfClickHandle(self, uiElemsBinder.aILogShareBtn.gameObject, self.OnClickAILogShareBtn)
    uiElemsBinder.triggerMask.onPointEvent = function()
        if self.actionList then
            self.actionList:HideRecNode()
        end
    end

    UITools.AddSelfClickHandle(self, uiElemsBinder.roundLeftDoubtBtn, self.OnClickRoundLeftDoubt)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roundRightDoubtBtn, self.OnClickRoundRightDoubt)
    --绑定事件
    self.consistentState:BindClickStateCall(self,self.OnClickStateCall)
    --AI数据返回
    Event.AddSelfListener(self,NetEvt.aiPaiPuAnalysisDetail, self.OnAiPaiPuAnalysisDetail)
    --切巡完成
    Event.AddSelfListener(self,InternalEvt.replay_change_round_done, self.OnReplayChangeRoundDone)
    --屏幕修改更新
    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
    --役满处理
    Event.AddSelfListener(self, InternalEvt.play_yiman_card_effect, self.OnPlayYiManCardEffect)
    Event.AddSelfListener(self, InternalEvt.end_play_yiman, self.OnEndPlayYiMan)
end

--取消订阅时间
function M:OnUnInitEvent()
    self.super.OnUnInitEvent(self)
    Event.RemoveSelfListener(self)
end

function M:OnClose()
   self.replayModel:SetAnalyzeUserId(nil)
   self.super.OnClose(self)
end

--界面销毁
function M:OnDestroy()
    self.super.OnDestroy(self)
    self:StopReSizeTimer()
    self.focusRedNode:Destroy()
    self.actionList:Destroy()
    self.aiActionBox:Destroy()
    self.myActionBox:Destroy()
    self.consistentState:Destroy()
    self.focusBuleNode:Destroy()
    self.focusGreenNode:Destroy()
end

function M:OnClickTip()
    local conentDatas = {
        [1] = {titleStr = "ai_study_rule_title2",contentStr = "ai_study_rule_text2"},
        [2] = {titleStr = "ai_study_rule_title3",contentStr = "ai_study_rule_text3"},
        [3] = {titleStr = "ai_study_rule_title1",contentStr = "ai_study_rule_text1"},
        [4] = {titleStr = "ai_study_rule_title6",contentStr = "ai_study_rule_text6"},
        [5] = {titleStr = "ai_study_rule_title4",contentStr = "ai_study_rule_text4"},
        [6] = {titleStr = "ai_study_rule_title5",contentStr = "ai_study_rule_text5"},
    }
    UIHelper.ShowView(UIViewDef.CommSingleRule,conentDatas,"ai_study_popup_title")
end

function M:OnClickSet()
    UIHelper.ShowView(UIViewDef.GameSet)
end

function M:OnClickClose()
    self.focusBuleNode:SetActive(false)
    self.focusGreenNode:SetActive(false)
    self.focusRedNode:SetActive(false)
    local viewDef = self.cur_room_data.options.viewDef
    local viewParams = self.cur_room_data.options.viewParams
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams,nil,function ()
        --非普通牌谱进来或者是段位战进来的
        if not self.in_table_enter then
            UIHelper.ShowView(UIViewDef.AILogSheet,self.cur_user_id,true)
        end
    end,nil,self.cur_room_data.options.isTinyWatch)    
end

function M:OnClickCalc()
    local gameTable = GameModules.ProceMgr:GetCurrProce():GetGame()
    if gameTable ~= nil then
        local player = gameTable:GetLookPlayer()
        local input_info = player:GetPaiXiaoInputCardInfo()
        UIHelper.ShowView(UIViewDef.MahjongStudyPxCal,input_info)
    end
end


--重写Back
function M:OnClickBack()
    if self.isPlaying then
        self:OnClickStop()
    end
    local one_data = self.cur_round_list[1]
    if one_data and one_data.eventPos then
        if self.cur_event_pos then
            if self.cur_event_pos <= one_data.eventPos then
                return
            end
        end
    end
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:SetLastReplayBack(true)
    Event.Brocast(InternalEvt.replay_play_back)
    Event.Brocast(InternalEvt.shacode_play_update)
end

--overwrite 获取所有可以行动的巡（吃碰杠等...）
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
    if (select_chair_id - 1) == game_start_data.dealer_pos then
        --庄家开局为1巡开始
        round_num = 1
    end
    local the_one_data = {round = round_num, eventPos = game_start_event_data.eventPos}
    table.insert(round_list,the_one_data )
    local action_num = 0
    local cp_fist_event_pos = 0
    for _, record in ipairs(hand_record.handEventRecord) do
        --观战状态下 会显示当前能查看到的记录
        if is_last_record and self.limit_event_idx ~= nil and _ > self.limit_event_idx then
            break
        end

        if cp_fist_event_pos == 0 then
            if record.eventType == EMjReplayEventType.SendCurrentAction or record.eventType == EMjReplayEventType.SendOtherAction  then
                cp_fist_event_pos = record.eventPos        
                the_one_data.eventPos = cp_fist_event_pos
                the_one_data.eventType = EMjReplayEventType.SendCurrentAction
                if self.first_event_pos == 0 then
                    self.first_event_pos = record.eventPos  
                end
            end
        end
        --防止添加进start eventPos
        if (record.userId == 0 or record.userId == select_user_id) and record.eventPos ~= cp_fist_event_pos then
            if record.eventType == EMjReplayEventType.SendCurrentAction then
                --自己摸牌后 巡数+1
                if record.data.in_card ~= 0 then
                    round_num = round_num + 1
                    action_num = 0
                else
                    action_num = action_num + 1
                end
                table.insert(round_list, {eventType = EMjReplayEventType.SendCurrentAction, round = round_num, eventPos = record.eventPos,del = _,action_num = action_num})
            elseif record.eventType == EMjReplayEventType.SendOtherAction then
                --分支
                action_num = action_num + 1
                table.insert(round_list, {round = round_num,action_num = action_num, eventPos = record.eventPos,del = _})
            end
        end
    end
    return cur_round_data
end

-- overwrite UpdateRoundIdx
function M:UpdateRoundIdx()
    self.replayModel:SetCurRoundIdx(self.roundIdx)
    local round_data = self.cur_round_list[self.roundIdx]
    if round_data.action_num and round_data.action_num > 0 then
        self.uiElemsBinder.roundText.text = string.format(i18NStr.REPLAY_VIEW_ROUND.."-"..round_data.action_num, round_data.round)
    else
        self.uiElemsBinder.roundText.text = string.format(i18NStr.REPLAY_VIEW_ROUND, round_data.round)
    end
end

-- overwrite OnUpdateGameItem
function M:OnUpdateGameItem(item_info, data, data_idx)
    self.super.OnUpdateGameItem(self,item_info,data,data_idx)
    local elemsBinder = item_info.elemsBinder
    local info = self:GetAiSameRateByGameIdx(data_idx)
    local show_str = ""
    if info and info.all_num > 0 then
        show_str = string.format("%s:%s",i18NStr.ai_study_review_ai_match_rate,info.rate)
        show_str = show_str .. "%"
    else
        show_str = ""
    end
    elemsBinder.consistencyRate.text = show_str
end

--overwrite OnUpdateRoundItem
function M:OnUpdateRoundItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    self.cur_round_item_info = item_info
    local elemsBinder = item_info.elemsBinder

    if data.action_num and data.action_num > 0 then
        local round_name = string.format(i18NStr.REPLAY_VIEW_ROUND, data.round)
        elemsBinder.roundName.text = round_name.."-"..data.action_num
    else
        elemsBinder.roundName.text = string.format(i18NStr.REPLAY_VIEW_ROUND, data.round)
    end

    --向听显示
    local change_ting_color = true
    local tag_cfg = self:GetActionMakeTag(data.eventPos)
    if tag_cfg == nil then
        --根据eventType判断向听的取值
        local tings = nil
        if data.eventType == EMjReplayEventType.SendCurrentAction then
            --前一个向听
            tings = self:GetXiangTingDataByPos(data.eventPos + 1)
        else
            tings = self:GetXiangTingDataByPos(data.eventPos)
        end
        local xt_data = tings and tings[self.cur_user_id] or nil
        if xt_data and xt_data.tingCount > 0 then
            elemsBinder.tingNum.color = default_round_color
            elemsBinder.tingNum.text = string.format(i18NStr.ai_study_overview_title1_table_sided_wait,xt_data.tingCount)
        else
            elemsBinder.tingNum.text = i18NStr.ai_study_overview_title1_table_tenpai
        end
    else
        change_ting_color = false
        elemsBinder.tingNum.color = tag_cfg.color
        elemsBinder.tingNum.text = i18NStr[tag_cfg.name]
    end

    --行动一致状态
    local rs_state = self:GetAiDiffState(data.eventPos)
    if rs_state then
        if rs_state.idx == -1 then
            elemsBinder.state.gameObject:SetActive(false)
        else
            local show_str = rs_state.str
            if rs_state.key then
                show_str = string.format(rs_state.str,i18NStr[rs_state.key])
            end
            elemsBinder.stateTxt.text = show_str
            elemsBinder.state.gameObject:SetActive(true)
            elemsBinder.stateBlue:SetActive(rs_state.state == 2)
            elemsBinder.stateGreen:SetActive(rs_state.state == 1)
        end
    else
        elemsBinder.state.gameObject:SetActive(false)
    end

    local is_select = data_idx == self.roundIdx
    if is_select then
        if change_ting_color then
            elemsBinder.tingNum.color = Color.New(1,1,1,1)
        end
        elemsBinder.roundName.color = Color.New(1,1,1,1)
    else
        elemsBinder.roundName.color = Color.New(105 / 255,169 / 255,215 / 255,1)
        if change_ting_color then
            elemsBinder.tingNum.color = Color.New(105 / 255,169 / 255,215 / 255,1)
        end
    end
    --选中？
    elemsBinder.bg:SetActive(is_select)
end

function M:OnAiPaiPuAnalysisDetail(data,req_data)
    --AI数据返回(初始化)
    self.ai_log_data =self.replayModel:GetAiLogData(self.cur_room_id)
    self:RefreshAnalyze(self.first_event_pos)
    self:RefreshXiangTing(self.first_event_pos)
end

function M:WheelLeft()
    self:OnClickBack()
end

function M:WheelRight()
    self:OnClickForward()
end

function M:TestEventPos(eventPos)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.testXiangTing.text = tostring(eventPos)
end

function M:OnUpdateEventIdx(event_idx, eventPos)
    self.super.OnUpdateEventIdx(self,event_idx,eventPos)
    self:RefreshAnalyze(eventPos)
    self:RefreshXiangTing(eventPos)
    self:TestEventPos(eventPos)
end

function M:OnReplayChangeRoundDone(event_idx,eventPos)
   self:RefreshAnalyze(eventPos)
   self:RefreshXiangTing(eventPos)
   self:TestEventPos(eventPos)
end

function M:OnResolutionChange()
   self:StopReSizeTimer()
   self.resizeTimer = self.timerTable:Append(function()
        self:ReSizeViewPortOffset()
        self.focusBuleNode:Refresh()
        self.focusGreenNode:Refresh()
        self.focusRedNode:Refresh()
    end, 0.01, 1)
end

function M:StopReSizeTimer()
    if self.resizeTimer then
        self.resizeTimer:Stop()
        self.resizeTimer = nil
    end
end

function M:OnPlayYiManCardEffect()
    self.ViewGo:SetActive(false)
    self:ResetCamera()
end

function M:OnEndPlayYiMan()
    self.ViewGo:SetActive(true)
    self:ReSizeViewPortOffset()
end

function M:GetActionMakeTag(eventPos)
    local ai_data = self:GetAiDataByEventPos(eventPos)
    if ai_data then
        local player_action_data = ai_data.playerAction[1]
        if player_action_data == nil then
            player_action_data = ai_data.actualAction
        end

        if player_action_data.actionType then
            local cfg = ActionMakeTag[player_action_data.actionType]
            return cfg
        end
    end
    return nil
end

--获取AI局数数据
function M:GetAiDataByGameIdx(gameIdx)
    if self.ai_log_data == nil then
        return
    end
    --有缓存读缓存
    local ai_cache_data = self.check_ai_list[gameIdx]
    if ai_cache_data then
        return ai_cache_data
    end

    local cur_game_idx = gameIdx
    local ai_log_data = self.ai_log_data
    --某个人
    local aim_ai_data = nil
    for k,v in ipairs(ai_log_data.userInfoList or {}) do
        if v.userID == self.cur_user_id then
            aim_ai_data = v
            break
        end
    end
    if aim_ai_data == nil then
        return
    end
    local cur_game_ai_data = nil
    local cur_game_xt_data = {}
    --当前局的ai数据
    for k,v in pairs(aim_ai_data.aiHandList or {}) do
        if v.handID == (self.cur_room_id.."_"..cur_game_idx) then
            cur_game_ai_data = v
            break
        end
    end
    --当前局的向听数据（所有人）
    for k,v in ipairs(ai_log_data.userInfoList or {}) do
        for _,data in pairs(v.diffTingHandList or {}) do
            if data.handID == (self.cur_room_id.."_"..cur_game_idx) then
                cur_game_xt_data[v.userID] = data.events
            end
        end
    end

    if cur_game_ai_data == nil then
        return
    end
    local same_num = cur_game_ai_data.aiSameNum or 1
    local not_same_num = cur_game_ai_data.aiNotSameNum or 1
    local cal_all_num = (same_num + not_same_num) == 0 and 1 or (same_num + not_same_num)
    --计算Ai一致率
    local same_rate = string.format("%.1f",same_num / (cal_all_num) * 100)
    --缓存起来
    local cache_data = {
                         game_idx = cur_game_idx,
                         data = cur_game_ai_data.events,
                         xiang_data = cur_game_xt_data,
                         cache_ai_data = {},
                         cache_xt_data = {},
                         init_xt_data = nil, --是否初始化了想听向听数
                         cache_calc_data = {},
                         same_rate = { 
                            rate = same_rate,
                            all_num = (same_num + not_same_num)
                         },
                        }
    self.check_ai_list[cur_game_idx] = cache_data
    return cache_data
end

--获取Ai eventPos的数据
function M:GetAiDataByEventPos(eventPos)
    if eventPos == nil then
        return
    end
    if self.check_ai_data == nil or self.check_ai_data.game_idx ~= self.gameIdx then
        if self.ai_log_data == nil then
            return
        end
        local cache_data = self:GetAiDataByGameIdx(self.gameIdx)
        self.check_ai_data = cache_data
    end

    if self.check_ai_data == nil then
        return
    end
    
    local cache_data = self.check_ai_data.cache_ai_data[eventPos]
    if cache_data then
        return cache_data
    end
    local back_data = nil
    for k,data in pairs(self.check_ai_data.data or {}) do
        if data.eventPos == eventPos then  --待定
            back_data = data
            break
        end
    end
    --缓存起来
    self.check_ai_data.cache_ai_data[eventPos] = back_data
    --一致率计算
    return back_data
end

--获取向听数据
function M:GetXiangTingDataByPos(eventPos)

    --因为向听数据，服务器有更新才会记录，所以这里当前的eventPos没有，则，需要往前找
    if eventPos == nil then
        return
    end
    if self.check_ai_data == nil or self.check_ai_data.game_idx ~= self.gameIdx then
        if self.ai_log_data == nil then
            return
        end
        local cache_data = self:GetAiDataByGameIdx(self.gameIdx)
        self.check_ai_data = cache_data
    end

    if self.check_ai_data == nil then
        return
    end

    local xt_cache_data = self.check_ai_data.cache_xt_data[eventPos] 
    if xt_cache_data then
        return xt_cache_data
    end
    local xiang_data = self.check_ai_data.xiang_data
    if xiang_data == nil then
        return
    end

    --直接初始化所有eventPos的向听数
    if self.check_ai_data.init_xt_data == nil then
        local init_xt_data = {}
        for user_id,tings in pairs(xiang_data or {}) do
            for _,v in pairs(tings or {}) do
                local ready_fire_data = {userId = user_id, eventPos = v.eventPos,eventType = v.eventType,diffTingCount = v.diffTingCount}
                if init_xt_data[user_id] == nil then
                    init_xt_data[user_id] = {}
                end
                init_xt_data[user_id][v.eventPos] = ready_fire_data
            end
        end
        self.check_ai_data.init_xt_data = init_xt_data
    end

    local back_data = nil
    local player_xt_data = self.check_ai_data.init_xt_data
    for user_id,tings in pairs(player_xt_data or {}) do
        for i = eventPos,0,-1 do
            --往后找
            local v = tings[i]
            if v then
                local ready_fire_data = {userId = user_id, eventPos = v.eventPos,eventType = v.eventType,tingCount = v.diffTingCount}
                if back_data == nil then
                    back_data = {}
                end
                back_data[user_id] = ready_fire_data
                break
            end
        end
    end
    --缓存起来
    self.check_ai_data.cache_xt_data[eventPos] = back_data
    return back_data
end

-- --获取当前行动数据
function M:GetStepDataByEventPos(eventPos)
    if eventPos == nil then
        return
    end
    if self.check_game_data == nil or self.check_game_data.gameIdx ~= self.gameIdx then
        --缓存
        local gameIdx = self.gameIdx
        local cache_data = self.check_game_list[gameIdx]
        if cache_data then
            self.check_game_data = cache_data
        else
            local cur_room_data = self.cur_room_data
            local cur_hand_record = cur_room_data.handRecord[gameIdx]
            local handEventRecord = cur_hand_record.handEventRecord
            --cache_my_data 缓存牌谱的数据，eventPos为下标
            self.check_game_data = {gameIdx = gameIdx,data = handEventRecord,cache_player_data = {}}
        end        
    end
    if self.check_game_data == nil then
        return
    end

    --优先读缓存
    local cache_data = self.check_game_data.cache_player_data[eventPos]
    if cache_data then
        return cache_data
    end
    local back_data = nil
    for k,data in pairs(self.check_game_data.data or {}) do
        if data.eventPos == eventPos then --待定
            back_data = data
            break
        end
    end
    self.check_game_data.cache_player_data[eventPos] = back_data
    return back_data
end

--获取行动一致状态
function M:GetAiDiffState(eventPos)
    --AI一致率计算
    if self.check_ai_data == nil then
        return
    end
   
    local cache_data = self.check_ai_data.cache_calc_data[eventPos]
    if cache_data then
        return cache_data
    end
    local result = nil
    local ai_data = self:GetAiDataByEventPos(eventPos)
    if ai_data then
        if ai_data.isSame then
            result = {str = "<color=#0C2B49>%s</color>",state = 1,idx = 0,key = "ai_study_review_ai_same"}
        else
            local player_action_data = ai_data.playerAction[1]
            if player_action_data == nil then
                player_action_data = ai_data.actualAction
            end
            local player_action_idx = self:GetPlayerActionIdxInAi(ai_data.actionList,player_action_data)
            local str = string.format("<color=#FFE033>#%s</color>/%s",player_action_idx,#ai_data.actionList)
            result = {str = str,state = 2,idx = player_action_idx}
        end
    end
    --缓存起来
    self.check_ai_data.cache_calc_data[eventPos] = result
    return result
end

--获取AI一致率
function M:GetAiSameRateByGameIdx(gameIdx)
    if self.ai_log_data == nil then
        return 0
    end
    local ai_game_data = self:GetAiDataByGameIdx(gameIdx)
    if ai_game_data == nil then
        return
    end
    local rate = ai_game_data.same_rate
    return rate 
end

function M:CalcCardVal(cards)
    local sum = 0
    for _,flag in pairs(cards or {}) do
        local truely_flag = flag
        if ChiBaoPai[flag] then
            truely_flag = ChiBaoPai[flag]
        end
        sum = sum + truely_flag
    end
    return sum
end


--考虑赤宝牌的情况
function M:CalcCardValAccChiBao(cards)
    local sum = 0
    for _,flag in pairs(cards or {}) do
        local truely_flag = flag
        sum = sum + truely_flag
    end
    return sum
end


--获取我的行动在AI中行动列表的idx
function M:GetPlayerActionIdxInAi(actionList,my_action_data)

    local target_idx = -1
    for idx,v in pairs(actionList or {}) do
        if v.actionType == my_action_data.actionType then
            --出牌一致
             if self:CalcCardValAccChiBao(v.cards) == self:CalcCardValAccChiBao(my_action_data.cards) then
                target_idx = idx
                break
             end
        end
    end

    --区分赤宝没找到，尝试不区分查找
    if target_idx == -1 then
        for idx,v in pairs(actionList or {}) do
            if v.actionType == my_action_data.actionType then
                --出牌一致
                 if self:CalcCardVal(v.cards) == self:CalcCardVal(my_action_data.cards) then
                    target_idx = idx
                    break
                 end
            end
        end
    end

    return target_idx
end

function M:GetIsSameWithAi(ai_action_data,my_action_data)
    if ai_action_data.actionType == my_action_data.actionType then
        --出牌一致
         if self:CalcCardVal(ai_action_data.cards) == self:CalcCardVal(my_action_data.cards) then
             return true
         end
    end
    return false
end

-- -- 根据Action返回牌型
function M:GetCardsByAction(action,data)
    local cards = {}
    if data == nil then
        return cards
    end
    if action == EMjActionType.ActionZuoChi then
        local origin_card = data.data.out_card
        cards = {origin_card + 1,origin_card + 2}
    end
    if action == EMjActionType.ActionYouChi then
        local origin_card = data.data.out_card
        cards = {origin_card - 2,origin_card - 1}
    end
    if action == EMjActionType.ActionZhongChi then
        local origin_card = data.data.out_card
        cards = {origin_card - 1,origin_card + 1}
    end
    if action == EMjActionType.ActionPeng then
        local origin_card = data.data.out_card
        cards = {origin_card,origin_card} 
    end
    if action == EMjActionType.ActionAnGang then
        local origin_card = data.data.card
        cards = {origin_card,origin_card,origin_card}    
    end
    if action == EMjActionType.ActionBuGang then
        local origin_card = data.data.card
        cards = {origin_card,origin_card,origin_card}    
    end
    if action == EMjActionType.ActionMingGang then
        local origin_card = data.data.out_card
        cards = {origin_card,origin_card,origin_card}    
    end
    if action == EMjActionType.ActionOutCard then
        local origin_card = data.data.card
        cards = {origin_card}
    end
    --自摸
    if action == EMjActionType.ActionZiMo then
        local origin_card = data.data.card
        cards = {origin_card}
    end
    --荣和
    if action == EMjActionType.ActionChiHu then
        local origin_card = data.data.out_card
        cards = {origin_card}
    end

    return cards
end


--刷新向听表现
function M:RefreshXiangTing(eventPos)
    local xiang_data = self:GetXiangTingDataByPos(eventPos)
    --更新向显示
    if xiang_data then
        Event.Brocast(InternalEvt.replay_change_xiangting,true,xiang_data)
    end
end

--刷新Ai表现
function M:RefreshAnalyze(eventPos)

    local ai_check_pass = false
    local my_focous_card = true
    local cur_step_data = nil
    local ai_data = self:GetAiDataByEventPos(eventPos)
    if ai_data then
        local out_card_pos = nil
        local player_action_data = ai_data.playerAction[1]
        local ai_action_data = ai_data.actualAction
        if player_action_data == nil then
            player_action_data = ai_action_data
        end
        local player_action_idx = self:GetPlayerActionIdxInAi(ai_data.actionList,player_action_data)
        --设置玩家表现
        local the_truely_action_type = nil
        local the_truly_action_cards = nil
        if player_action_data then
            local player_skip = false
            local player_action_type = player_action_data.actionType
            --出牌
            if player_action_type == EMjActionType.ActionOutCard then
                --出牌的话
                 cur_step_data = self:GetStepDataByEventPos(eventPos)
                if cur_step_data and cur_step_data.userId == self.cur_user_id then
                    if cur_step_data.data and cur_step_data.data.action == EMjActionType.ActionOutCard then
                        if cur_step_data.data.move_cards_pos and type(cur_step_data.data.move_cards_pos) ~= "userdata"  then
                            out_card_pos = cur_step_data.data.move_cards_pos[1]
                        end
                    end
                    
                    ai_check_pass = false
                    if cur_step_data.data.is_li_zhi then
                        --事件立直，且玩家已经立直，表示出牌行为，分析结束
                        local player = self.focusRedNode:GetPlayer(self.cur_user_id)
                        if player then
                            local is_li_zhi = player:GetIsLiZhi()
                            if is_li_zhi then
                                ai_check_pass = true
                            end
                        end
                    end

                end

                if out_card_pos == nil then
                    local next_step_data = self:GetStepDataByEventPos(eventPos + 1)
                    if next_step_data then
                        if next_step_data.userId == self.cur_user_id then
                            
                            if next_step_data.data and next_step_data.data.action == EMjActionType.ActionOutCard  then
                                if next_step_data.data.move_cards_pos and type(next_step_data.data.move_cards_pos) ~= "userdata" then
                                    out_card_pos = next_step_data.data.move_cards_pos[1]
                                end
                                
                            end
                        end
                    end
                end
                my_focous_card = self.focusRedNode:FocusHandCard(self.cur_user_id,player_action_data.cards[1],out_card_pos)
                self.focusRedNode:SetRcValue(player_action_data.pValue)
            else
                self.focusRedNode:SetActive(false)
            end
            if player_action_type == EMjActionType.ActionCheck then
                player_skip = true
                local step_data = self:GetStepDataByEventPos(eventPos)
                if step_data then
                    if step_data.eventType ==  EMjReplayEventType.SendOtherAction then
                        local action_list = step_data.data.action_list
                        if action_list then
                            --等于第一个操作可能，即使有多个
                            the_truely_action_type = action_list[1]
                            the_truly_action_cards = self:GetCardsByAction(the_truely_action_type,step_data)
                        end
                    end
                end
            end
            if player_skip then
                self.myActionBox:SetAction(the_truely_action_type,player_skip,the_truly_action_cards)
            else
                self.myActionBox:SetAction(player_action_type,player_skip,player_action_data.cards)
            end
        end

        --设置Ai的表现
        if ai_action_data then 
            self.actionList:UpdateActions(ai_data.actionList,player_action_idx,ai_data.isSame)
            local ai_action = ai_action_data.actionType
            local ai_skip = false
            local ai_cards = ai_action_data.cards
            local ai_same = self:GetIsSameWithAi(ai_action_data,player_action_data)
            if ai_action == EMjActionType.ActionCheck then
                ai_skip = true
            end

            if ai_skip then
                if the_truely_action_type == nil then
                    local step_data = self:GetStepDataByEventPos(eventPos)
                    if step_data then
                        if step_data.eventType == EMjReplayEventType.SendOtherAction then
                            local action_list = step_data.data.action_list
                            if action_list then
                                --等于第一个操作可能，即使有多个
                                the_truely_action_type = action_list[1]
                                the_truly_action_cards = self:GetCardsByAction(the_truely_action_type,step_data)
                            end
                        end
                    end
                end
                self.aiActionBox:SetAction(the_truely_action_type,ai_skip,the_truly_action_cards)
            else
                self.aiActionBox:SetAction(ai_action,ai_skip,ai_cards)
            end

            --AI出牌
            if ai_action_data.actionType == EMjActionType.ActionOutCard then
                self.focusBuleNode:FocusHandCard(self.cur_user_id,ai_action_data.cards[1])
                self.focusBuleNode:SetRcValue(ai_action_data.pValue)

            else
                self.focusBuleNode:SetActive(false)
            end
            
            if ai_same then
                self.consistentState:SetState(AILogConsistentState.Same,ai_data.notStats)
                --如果行动一致
                self.focusBuleNode:SetActive(false)
                self.focusRedNode:SetActive(false)
                if ai_action_data.actionType == EMjActionType.ActionOutCard then
                    self.focusGreenNode:FocusHandCard(self.cur_user_id,ai_cards[1],out_card_pos)
                    self.focusGreenNode:SetRcValue(ai_action_data.pValue)
                else
                    self.focusGreenNode:SetActive(false)
                end
            else
                self.focusGreenNode:SetActive(false)
                self.consistentState:SetState(AILogConsistentState.Diff,ai_data.notStats)
            end
        else
            self.focusBuleNode:SetActive(false)
        end   
    else
        --重置
        local is_me_but_none = false
        if cur_step_data == nil then
            cur_step_data = self:GetStepDataByEventPos(eventPos) 
        end
        if cur_step_data then
            if cur_step_data and cur_step_data.userId == self.cur_user_id then
                if cur_step_data.eventType == EMjReplayEventType.SendCurrentAction then
                    is_me_but_none = true 
                end
            end
        end
        self:RefreshAIDisplay(is_me_but_none)
    end
    --初始化,event
    if my_focous_card == false or ai_check_pass then
        --重置
        self:RefreshAIDisplay()
    else
        if ai_data then
            local uiElemsBinder = self.uiElemsBinder
            if uiElemsBinder.analyzeAnimator then
                uiElemsBinder.analyzeAnimator:Play("")
                uiElemsBinder.analyzeAnimator:Play("RCbg_Refresh")
                uiElemsBinder.analyzeAnimator:Update(0)
            end
        end 
    end
end

function M:RefreshAIDisplay(is_me_but_none)
    self.myActionBox:SetAction(nil)
    self.aiActionBox:SetAction(nil)
    self.focusRedNode:SetActive(false)
    self.focusBuleNode:SetActive(false)
    self.focusGreenNode:SetActive(false)
    if is_me_but_none then
        self.consistentState:SetState(AILogConsistentState.MeButNone)
    else
        self.consistentState:SetState(AILogConsistentState.None)
    end
    self.actionList:UpdateActions({})
end

function M:RefershAILogShareBtn()
    self.uiElemsBinder.aILogShareBtn.gameObject:SetActive(true)
    self.uiElemsBinder.shareCodeImg:SetActive(false)
end

function M:OnClickAILogShareBtn()
    --先隐藏顶部按钮,然后缩放再截图
    self.uiElemsBinder.shareCodeImg:SetActive(true)
    self.uiElemsBinder.aILogShareBtn.gameObject:SetActive(false)
    GameModules.UIMgr:HideClickEffect()
    local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
    csharp.ScreenCaptureComp.CaptureScreen(save_file_name, 1, function(texture2D)
        UIHelper.ShowView(UIViewDef.AILogShareScreen,texture2D)
        self.uiElemsBinder.shareCodeImg:SetActive(false)
        self.uiElemsBinder.aILogShareBtn.gameObject:SetActive(true)
    end)
end

function M:OnClickRoundLeftDoubt()
    --找到上一个疑问手
    local res_idx = nil 
    for i = self.roundIdx - 1,1,-1 do
        local data = self.cur_round_list[i]
        local rs_state = self:GetAiDiffState(data.eventPos)
        if rs_state and  rs_state.state == 2 then
            res_idx = i
            break
        end
    end

    if res_idx == nil then
        return
    end
    self:JumpRoundIdx(res_idx)
end

function M:OnClickRoundRightDoubt()
    --找到下一个疑问手
    local res_idx = nil 
    for i = self.roundIdx + 1,#self.cur_round_list do
        local data = self.cur_round_list[i]
        local rs_state = self:GetAiDiffState(data.eventPos)
        if rs_state and rs_state.state == 2 then
            res_idx = i
            break
        end
    end
    if res_idx == nil then
        return
    end
    self:JumpRoundIdx(res_idx)
end

--跳转到这个roundidx
function M:JumpRoundIdx(res_idx)
    self.roundIdx = res_idx
    self:UpdateRoundIdx()
    self.uiElemsBinder.roundBg:SetActive(false)
    self.cur_event_pos = self.cur_round_list[self.roundIdx].eventPos
    Event.Brocast(InternalEvt.replay_change_round_idx, self.gameIdx, self.cur_round_list[self.roundIdx].eventPos)
    self.isPlaying = false
    self:UpdatePlayStatus()
    self.roundListView:ReloadDatas()
end

function M:OnClickStateCall(state)
    if state == AILogConsistentState.Special then
        local conentDatas = {
            [1] = {titleStr = "ai_study_rule_title6",contentStr = "ai_study_rule_text6"},
        }
        UIHelper.ShowView(UIViewDef.CommSingleRule,conentDatas,"ai_study_title_tips")
    end
end

function M:UpdateLanguage()
    self.actionList:UpdateLanguage()
    self.aiActionBox:UpdateLanguage()
    self.myActionBox:UpdateLanguage()
    self.consistentState:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if self.IsShow then
        self.focusRedNode:SetName(i18NStr.ai_study_review_ai_me)
        self.focusBuleNode:SetName("AI")
        self.focusGreenNode:SetName("")

        if self.roundIdx ~= nil then
            local round_data = self.cur_round_list[self.roundIdx]
            if round_data.action_num then
                uiElemsBinder.roundText.text = string.format(i18NStr.REPLAY_VIEW_ROUND.."-"..round_data.action_num, round_data.round)
            else
                uiElemsBinder.roundText.text = string.format(i18NStr.REPLAY_VIEW_ROUND, round_data.round)
            end
        end

        if self.gameIdx ~= nil then
            local data = self.cur_room_data.handRecord[self.gameIdx]
            local game_str = ""
            if self.player_count == EnumDefine.PlayerCount.Two then
                game_str = string.format(i18NStr.FRIEND_ROOM_CHINITSU_LOG_1,self.gameIdx)
            else
                local roundIdx = GameHelper.GetRoundIdx(data.quanFeng, data.changCi)
                game_str = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
            end
            uiElemsBinder.gameTxt.text = game_str
        end

        self.roundListView:ReloadDatas()
        self.gameListView:ReloadDatas()
    end

    --多语言
    uiElemsBinder.forwardSelfTxt.text = i18NStr.ai_study_review_btn_next_self
    uiElemsBinder.backSelfTxt.text = i18NStr.ai_study_review_btn_prev_self
    uiElemsBinder.forwardSelfDoubtTxt.text = i18NStr.ai_study_review_btn_nextdifference
    uiElemsBinder.backSelfDoubtTxt.text = i18NStr.ai_study_review_btn_prevdifference

    if uiElemsBinder.mountTxt then
        uiElemsBinder.mountTxt.text = i18NStr.PS_DISPLAY
    end
    uiElemsBinder.aILogShareBtn.sprite = LocalizationUtil.GetLanSprite("fenxiangyouli", "AILogShare", self.uiResLoaderCmptCache)
    uiElemsBinder.aILogShareBtn:SetNativeSize()
end

return M
