local Const = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongConst"
local MemoryMahjongTable = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongTable"

local M = class()

function M:ctor()
end

function M:Init()
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
    ---@type NormalGameModel
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    -- 已进入实际房间，清除入口侧“匹配中”标记；不发送取消报名请求。
    self.memoryModel:SetMatching(false)
    self.memoryModel:SetInMemoryMahjongRoom(true)
    self.room_data = self.normalGameModel:GetEnterRoomData()
    self.memoryModel:CacheEnterRoomData(self.room_data)
    self.game_start_data = self:BuildGameStartData()
    -- 等待 GameResultSinglePanel 关闭后再打开的一小局分数面板数据。
    self.pendingRoundResultData = nil
    -- 收到终局广播时先缓存，等 MemoryMahjongRoundResultPanel 关闭后再打开终局结算。
    self.pendingFinalResultData = nil
    -- wait_time 动画等待期间收到小局结束时先缓存，避免结算弹窗打断牌桌动画。
    self.waitingSubRoundEndData = nil
    -- cmd_memory_hu 缓存，供小局结束时构造 GameResultSinglePanel 的番种数据。
    self.huData = nil
    self.table = MemoryMahjongTable.new(self.memoryModel)
    self.table:Init()
    self:InitEvent()

    local snapshot = self.memoryModel:GetSnapshot()
    if snapshot then
        self.table:Rebuild(snapshot)
    end
    -- 记忆麻将不走完整普通牌桌开局动画，这里主动通知服务端客户端场景已经准备完成。
    self.normalGameModel:ReqUserPrepare()
    -- 牌桌监听和快照都就绪了，回放重连进房后、加载期间缓存的房间协议。
    self.memoryModel:StartRecvMsg()
end

function M:InitEvent()
    Event.AddSelfListener(self, NetEvt.cmd_memory_sub_round_start, self.OnSubRoundStart)
    Event.AddSelfListener(self, NetEvt.cmd_memory_flip_result, self.OnFlipResult)
    Event.AddSelfListener(self, NetEvt.cmd_memory_item_reveal, self.OnItemReveal)
    Event.AddSelfListener(self, NetEvt.cmd_memory_hu, self.OnHu)
    Event.AddSelfListener(self, NetEvt.cmd_memory_sub_round_end, self.OnSubRoundEnd)
    Event.AddSelfListener(self, NetEvt.cmd_memory_game_over, self.OnGameOver)
    -- 原地断线重连时场景不会重建，需要监听通用进房广播并主动恢复玩法快照。
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnEnterRoomReconnect)

    Event.AddSelfListener(self, InternalEvt.on_game_result_single_close, self.ShowPendingRoundResult)
    Event.AddSelfListener(self, InternalEvt.memoryMahjongRoundResultClosed, self.ShowPendingFinalResult)
    Event.AddSelfListener(self, InternalEvt.memoryMahjongFlipWaitOver, self.OnFlipWaitOver)
    Event.AddSelfListener(self,NetEvt.cmd_activity_award,self.OnCMDActivityAward)
end

-- 当前仍停留在记忆麻将场景时，cmd_enter_room 不会触发场景重建；按最新快照清理旧动画和请求状态后原地恢复。
function M:OnEnterRoomReconnect(enterRoomData)
    local options = enterRoomData and enterRoomData.options
    if enterRoomData == nil or enterRoomData.is_reconnect ~= true
        or options == nil or options.game_mode ~= EnumDefine.GameModeType.MemoryMahjong then
        return
    end

    self.room_data = enterRoomData
    self.memoryModel:CacheEnterRoomData(enterRoomData)
    self.game_start_data = self:BuildGameStartData()
    self.pendingRoundResultData = nil
    self.pendingFinalResultData = nil
    self.waitingSubRoundEndData = nil
    self.huData = nil

    local snapshot = self.memoryModel:GetSnapshot()
    if snapshot and self.table then
        -- Rebuild 会终止旧 Tween、翻回延迟计时和本地请求锁，以服务端快照为唯一状态来源。
        self.table:Rebuild(snapshot)
    end
    if UIHelper.IsViewShow(UIViewDef.MemoryMahjongGame) then
        local gameView = UIHelper.FindView(UIViewDef.MemoryMahjongGame)
        if gameView then
            gameView:OnEnterRoomReconnect(enterRoomData)
        end
    end
    -- 原地重连时 ApplyEnterRoomReconnect 把房间协议置为先缓存，快照恢复完后回放。
    self.memoryModel:StartRecvMsg()
end

function M:OnSubRoundStart(data)
    self.game_start_data = self:BuildGameStartData()
    --self.pendingRoundResultData = nil
    self.huData = nil
    self.table:Rebuild(data)
    UIHelper.ShowView(UIViewDef.MemoryMahjongRoundReady, data)
end

function M:OnFlipResult(data)
    self.table:OnFlipResult(data)
end

function M:OnItemReveal(data)
    -- 不再弹 MemoryMahjongItemUse 面板展示道具效果，只保留翻牌提示动画；
    -- 倒计时暂停由 MemoryMahjongGameView:OnItemReveal 自己起时长一致的定时器恢复。
    self.table:SyncCollectedByServer(data.players)
    self.table:RevealHintTiles(data.tiles)
end

function M:OnHu(data)
    self.huData = data
end

function M:OnSubRoundEnd(data)
    if self.memoryModel and self.memoryModel:IsFlipWaiting() then
        -- wait_time 期间先缓存小局结束，等牌桌动画播完后再走结算弹窗流程。
        self.waitingSubRoundEndData = data
        return
    end

    self:ProcessSubRoundEnd(data)
end

function M:ProcessSubRoundEnd(data)
    self.pendingRoundResultData = data

    local singleResultData = self:BuildSingleResultData(data)
    if singleResultData then
        UIHelper.ShowView(UIViewDef.GameResultSingle, singleResultData, self.room_data, self.game_start_data)
    else
        self:ShowPendingRoundResult()
    end
end

function M:OnFlipWaitOver()
    if not self.waitingSubRoundEndData then
        return
    end

    local data = self.waitingSubRoundEndData
    self.waitingSubRoundEndData = nil
    self:ProcessSubRoundEnd(data)
end

function M:OnCMDActivityAward(data)
    self.finalRewards = data and data.itemList
end


function M:OnGameOverExit()
    local roll_aim = nil
    local options = self.room_data.options
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil , nil, function()
        UIHelper.ShowView(UIViewDef.MemoryMahjongEnter,nil,true)
        if options.game_play == EnumDefine.GamePlayType.MemoryMahjongFriend then
            ---@type MemoryMahjongModel
            local memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
            memoryModel:JumpFriendRoomReady(options.friend_number)
        end
    end,roll_aim)
end

function M:OnGameOver(data)
    if data and (data.on_hook == true or data.over_time == true) then
        self:PauseForForceOver(data)
        return
    end
    self.room_end_data = self:BuildFinalResultData(data)
    self.pendingFinalResultData = self.room_end_data
end

-- 挂机、最大对局时间结束均暂停记忆麻将自身的计时和输入；不进入普通终局结算流程。
function M:PauseForForceOver(data)
    if self.table then
        self.table:PauseForForceOver()
    end

    -- 若先收到总时长提示、随后又收到挂机结束，以挂机提示覆盖前一个不可操作提示。
    UIHelper.HideView(UIViewDef.CommonConfirm)
    if data.on_hook or data.over_time then
        local tipStr = ""
        if data.on_hook then
            tipStr = i18NStr.act_kakegurui_event_mg_tips_disconnect
        elseif data.over_time then
            tipStr = i18NStr.act_kakegurui_event_mg_tips_overtime
        end
        UIHelper.ShowView(UIViewDef.CommonConfirm,tipStr,function()
            self:ExitForceOverRoom()
        end,nil,nil,nil,nil,true,true,nil,nil,nil,true)
    end
end

-- 强制结束弹窗只有确认按钮
function M:ExitForceOverRoom()
    self:OnGameOverExit()
end

function M:ShowPendingRoundResult()
    if not self.pendingRoundResultData then
        return
    end

    local data = self.pendingRoundResultData
    self.pendingRoundResultData = nil
    self.huData = nil
    UIHelper.ShowView(UIViewDef.MemoryMahjongRoundResult, data)
end

function M:ShowPendingFinalResult()
    if not self.pendingFinalResultData then
        return
    end

    local data = self.pendingFinalResultData
    self.pendingFinalResultData = nil
    UIHelper.ShowView(UIViewDef.GameResultFinal, data, self.room_data, self.game_start_data)
    if self.finalRewards then
        CommonHelper.ShowReward(self.finalRewards)
        self.finalRewards = nil
    end
end

function M:GetEnterRoomData()
    return self.room_data or {}
end

function M:BuildSingleResultData(subRoundData)
    local huData = self.huData
    if not huData or not huData.fang_info or #huData.fang_info <= 0 then
        return nil
    end

    local userCards = huData.user_cards or {}
    local huCard = huData.hu_card
    if (huCard == nil or huCard == 0) and #userCards > 0 then
        huCard = userCards[#userCards]
    end

    self.game_start_data = self.game_start_data or self:BuildGameStartData()
    --为了不改结算代码，这里数据删除第一个牌
    local temp_bao_cards = table.remove(huData.bao_cards,1)
    return {
        end_type = huData.end_type or EMjGameEndType.ZiMo,
        win_info = {
            {
                user_id = huData.user_id or subRoundData.win_user_id,
                user_cards = userCards,
                group_cards = huData.group_cards or {},
                fang_info = huData.fang_info,
                all_fang_num = huData.all_fang_num or 0,
                all_fu = huData.all_fu or 0,
                all_point = huData.all_point or 0,
                hu_card = huCard or 0,
                pull_north_num = huData.pull_north_num or 0,
                pull_you_num = huData.pull_you_num or 0,
                li_bao_card = huData.li_bao_card,
            },
        },
        pull_north_num = huData.pull_north_num or 0,
        pull_you_num = huData.pull_you_num or 0,
        gang_bao_cards = {cards = huData.bao_cards},
        li_zhi_num = huData.li_zhi_num or 0,

    }
end

function M:BuildFinalResultData(data)
    local userData = {}
    local lookChairId = 1

    for _, player in ipairs(self.room_data and self.room_data.players or {}) do
        local userId = player.user.user_id
        local total = 0
        if data.total_by_user then
            total = data.total_by_user[userId] or data.total_by_user[tostring(userId)] or 0
        end

        if data.win_user_id == userId then
            lookChairId = (player.position_at or 0) + 1
        end

        table.insert(userData, {
            user_id = userId,
            point_num = total,
            score = total * 10,
            coin = total,
            rate_value = 0,
            pt_value = 0,
            user_pt_value = 0,
            next_pt_value = 1,
            is_winner = data.win_user_id == userId,
        })
    end
    table.sort(userData,function(a, b)
        return a.score > b.score
    end)
    return {
        look_chair_id = lookChairId,
        win_user_id = data.win_user_id,
        is_tie = data.is_tie,
        user_data = userData,
    }
end

function M:BuildGameStartData()
    local userInfoList = {}
    local dealerPos = 0
    local baoPaiCard = 0
    local snapshot = self.memoryModel and self.memoryModel:GetSnapshot()
    if snapshot and snapshot.bao_card then
        baoPaiCard = snapshot.bao_card[1] or 0
    end

    for idx, player in ipairs(self.room_data and self.room_data.players or {}) do
        local userId = player.user.user_id
        local score = player.hand_chips or player.init_points or 0
        if idx == 1 then
            dealerPos = player.position_at or 0
        end
        table.insert(userInfoList, {
            user_id = userId,
            hand_points = score,
        })
    end

    return {
        quan_feng = 1,
        chang_ci = 1,
        ben_chang_num = 0,
        lian_zhuang_num = 0,
        dealer_pos = dealerPos,
        dong_pos = dealerPos,
        bao_pai_card = baoPaiCard,
        user_info_list = userInfoList,
    }
end

function M:GetGameTable()
    return self.table
end

function M:GetRoomEndData()
    return self.room_end_data
end

function M:GetGameStartData()
    return self.game_start_data
end

function M:IsCMDGameStart()
    return false
end

function M:HandleUserSalvage()
end

function M:HandleReward()
end

function M:TryPopAbnormalNoAward()
end

function M:HandleStageUpgrade(callBack)
    self:OnGameOverExit()
end

function M:Release()
    Event.RemoveSelfListener(self)
    if self.memoryModel then
        self.memoryModel:SetInMemoryMahjongRoom(false)
        -- 退出记忆麻将玩法时清空上一局残留状态；Model 是好友房连续开局间复用的单例，
        -- 不清理的话下一局进桌时会先用上一局的快照/比分/宝牌渲染一瞬间，直到新的
        -- cmd_memory_sub_round_start 到达才刷新回正确数据。
        self.memoryModel:ResetGameState()
    end
    if self.table then
        self.table:Release()
        self.table = nil
    end
    self.normalGameModel = nil
    self.memoryModel = nil
    self.room_data = nil
    self.room_end_data = nil
    self.game_start_data = nil
    self.pendingRoundResultData = nil
    self.pendingFinalResultData = nil
    self.waitingSubRoundEndData = nil
    self.huData = nil
    self.forceOverDialogType = nil
end

return M
