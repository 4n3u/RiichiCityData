--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/11 17:19:34
    Comment: 結算支付界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)
local cache_vec3 = Vector3.New(0.7,0.7, 0.7)
local aim_times  = 0.6

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.replayModel          = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.normalGameModel      = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.game_end_data        = nil
    self.room_data            = nil
    self.is_replay            = false
    self.game_start_data      = nil
    self.is_watching          = false
    self.auto_close_event     = true
    self.timerTable           = TimerTable.new()
end

function M:OnShow(game_end_data, room_data)

    local uiElemsBinder = self.uiElemsBinder
    self.game_end_data = game_end_data
    self.room_data = room_data

    local gameCmp = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = gameCmp:GetGameTable()
    local game_start_data = gameCmp:GetGameStartData()
    self.game_start_data = game_start_data
    self.is_replay = gameCmp.game_type == EGameType.Replay
    self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()

    local hu_users = {}
    local is_zi_mo = false 
    local chong_user_id = nil
    local out_users = {}
    if game_end_data.bleed_data then
        for k,v in pairs(game_end_data.bleed_data.hu_users or {}) do
            hu_users[v.user_id] = true
        end
    end

    if game_end_data.zi_mo then
        is_zi_mo = true
    end

    if game_end_data.chong_user_id then
        chong_user_id = game_end_data.chong_user_id
    end

    if game_end_data.out_list then
        for k,v in pairs(game_end_data.out_list) do
            out_users[v] = true
        end
    end


    for _, profit_info in ipairs(game_end_data.user_profit) do
        local player = GameHelper.GetPlayerData(room_data.players, profit_info.user_id)
        local seat = GameHelper.ChairIDToPosIdx(game_end_data.look_chair_id, player.position_at + 1, room_data.options.player_count)
        local scoreGo = uiElemsBinder.scores[seat]
        local elemsBinder = CommonHelper.GetUIElemBinder(scoreGo)
        elemsBinder.animator:Play("")
        elemsBinder.scoreGold.text = ""
        elemsBinder.scoreRed.text = ""
        if profit_info.point_profit == 0 then
            --判断是否被击飞了
            if is_zi_mo and (hu_users[profit_info.user_id] == nil) and (out_users[profit_info.user_id] == nil) then
                --自摸支付
                scoreGo:SetActive(true)
                elemsBinder.animator:Play("ScoreNodeAnim")
                elemsBinder.scoreRed.text =  string.format("-%s",profit_info.point_profit)
                elemsBinder.scoreGold.gameObject:SetActive(false)
            else
                if profit_info.user_id == chong_user_id then
                   --放铳支付
                   scoreGo:SetActive(true)
                   elemsBinder.animator:Play("ScoreNodeAnim")
                   elemsBinder.scoreRed.text =  string.format("-%s",profit_info.point_profit)
                   elemsBinder.scoreGold.gameObject:SetActive(false)
                else
                    if hu_users[profit_info.user_id] then
                        scoreGo:SetActive(true)
                        elemsBinder.animator:Play("ScoreNodeAnim")
                        elemsBinder.scoreGold.text =  string.format("+%s",profit_info.point_profit)
                        elemsBinder.scoreGold.gameObject:SetActive(true)
                    else
                        scoreGo:SetActive(false)
                    end
                end
            end
        elseif profit_info.point_profit > 0 then
            scoreGo:SetActive(true)
            elemsBinder.animator:Play("ScoreNodeAnim")
            elemsBinder.scoreGold.gameObject:SetActive(true)
            elemsBinder.scoreGold.text =  string.format("+%s",profit_info.point_profit)
        else
            scoreGo:SetActive(true)
            elemsBinder.animator:Play("ScoreNodeAnim")
            elemsBinder.scoreGold.gameObject:SetActive(false)
            elemsBinder.scoreRed.text =  string.format("%s",profit_info.point_profit)
        end
    end

    ---刷新分数
    for _, profit_info in ipairs(game_end_data.user_profit) do
        local player = GameHelper.GetPlayerData(room_data.players, profit_info.user_id)
        local handScore = self:GetHandPoint(profit_info.user_id)
        local is_lizhi = self:GetIsLiZhi(player.position_at)
        local last_score = 0
        if is_lizhi and self.is_replay  then
            handScore  = handScore - GameParam.LiZhiScore
        end

        last_score = handScore + profit_info.point_profit
        if not self.is_replay and profit_info.user_point ~= nil then--非牌谱
            last_score = profit_info.user_point
            gameTable:UpdateScore(player.position_at + 1, last_score)
        end
    end

    --非牌谱观战
    if not self.is_replay then
        self.timerTable:Append(function ()
            self:Close()
        end,1.5,1)
    else
        uiElemsBinder.okBtn:SetActive(true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)
    Event.AddSelfListener(self, InternalEvt.show_room_end, self.OnShowRoomEnd)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.OnCMDGameStart)
    Event.AddSelfListener(self, InternalEvt.on_enter_room, self.OnEnterRoom)
    Event.AddSelfListener(self, InternalEvt.replay_change_round_idx,self.OnReplayChangeRoundIdx)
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
    if self.auto_close_event then
        Event.Brocast(InternalEvt.on_game_result_score_close)
    end
end

--界面销毁
function M:OnDestroy()

end

function M:GetHandPoint(user_id)
    for k,v in pairs(self.game_start_data.user_info_list or {}) do
        if user_id == v.user_id then
            return v.hand_points
        end
    end
    return 0
end

function M:GetIsLiZhi(position_at)
    local cur_chair_id = position_at + 1
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    if gameTable then
        local player = gameTable:GetPlayer(cur_chair_id)
        if player then
            return player:GetIsRealLiZhi() 
        end
    end
    return false
end


function M:OnClickOkBtn()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game ~= nil and game:GetRoomEndData() == nil and not self.is_replay and not game:IsCMDGameStart()  then
        self.uiElemsBinder.tipsText.gameObject:SetActive(true)
        self.uiElemsBinder.okBtn:SetActive(false)
        self.uiElemsBinder.photoBtn:SetActive(false)
        self:Close()
    else
        --观战中
        if self.is_watching then
            local is_real_time = game.is_real_time
            if is_real_time then
                 self:StopCountDownTimer()
                --实时播放，需要显示等待玩家确认...
                self.uiElemsBinder.tipsText.gameObject:SetActive(true)
                self.uiElemsBinder.okBtn:SetActive(false)
                self.uiElemsBinder.photoBtn:SetActive(false)
                self.auto_close_event = false
                Event.Brocast(InternalEvt.on_game_result_score_close)
            else
                self:Close()
            end
        else            
            self:Close()
        end
    end
end

function M:OnClickPhoto()
    --截图
    CommonHelper.CaptureScreenshot()
end

function M:OnShowRoomEnd()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tipsText.gameObject:SetActive(false)
    uiElemsBinder.okBtn:SetActive(true)
end

function M:OnCMDGameStart()
    self:Close()
end

function M:OnEnterRoom()
    self:Close()
end

function M:OnReplayChangeRoundIdx()
    self:Close()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.tipsText.text = i18NStr.GAME_RESULT_SCORE_TIPS
    uiElemsBinder.countDownTxt.text = i18NStr.COMMON_NAME_OK
end

return M
