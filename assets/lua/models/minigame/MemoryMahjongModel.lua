--[[
    Copyright(c) HappyWoods
    Creator     : dylan
    Date        : 2026/07/29 17:43:08
    Comment     : 记忆麻将
]]
local TimerTable = require "Common/TimerTable"
local Const = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongConst"

---@class MemoryMahjongModel
local M = class()

local RSP = {}
local S2C = {}

NetEvt.memoryMahjongGameRank = "memoryMahjongGameRank"
NetEvt.memoryMahjongGameRankAll = "memoryMahjongGameRankAll"
NetEvt.memoryMahjongProgressInfo = "memoryMahjongProgressInfo"
NetEvt.memoryMahjongProgressAward = "memoryMahjongProgressAward"
NetEvt.memoryMahjongGameInfo = "memoryMahjongGameInfo"
NetEvt.memoryMahjongGameSign = "memoryMahjongGameSign"
NetEvt.memoryMahjongGameCancel = "memoryMahjongGameCancel"
NetEvt.createMemoryFriendRoom = "createMemoryFriendRoom"
NetEvt.enterMemoryFriendRoom = "enterMemoryFriendRoom"
NetEvt.getMemoryFriendRoomInfo = "getMemoryFriendRoomInfo"
NetEvt.friendMemoryPlayerAction = "friendMemoryPlayerAction"

NetEvt.rsp_memory_flip = "rsp_memory_flip"
NetEvt.rsp_memory_use_item = "rsp_memory_use_item"
NetEvt.cmd_memory_sub_round_start = "cmd_memory_sub_round_start"
NetEvt.cmd_memory_flip_result = "cmd_memory_flip_result"
NetEvt.cmd_memory_item_reveal = "cmd_memory_item_reveal"
NetEvt.cmd_memory_hu = "cmd_memory_hu"
NetEvt.cmd_memory_sub_round_end = "cmd_memory_sub_round_end"
NetEvt.cmd_memory_game_over = "cmd_memory_game_over"
InternalEvt.memoryMahjongFlipRequestStateChanged = "memoryMahjongFlipRequestStateChanged"
InternalEvt.memoryMahjongItemUseClosed = "memoryMahjongItemUseClosed"
InternalEvt.memoryMahjongRoundResultClosed = "memoryMahjongRoundResultClosed"
InternalEvt.memoryMahjongFlipWaitOver = "memoryMahjongFlipWaitOver"
InternalEvt.memoryMahjongOverTimeChangePlayer = "memoryMahjongOverTimeChangePlayer"
-- 小局开始提示（MemoryMahjongRoundReadyView）关闭时广播，携带 cmd_memory_sub_round_start 的原始数据；
-- 局数文本刷新和对应音效要等这个提示播完再触发，不能在小局开始那一刻就立刻切。
InternalEvt.memoryMahjongRoundReadyClosed = "memoryMahjongRoundReadyClosed"

local _instance

-- 初始化记忆麻将 Model，负责入口 HTTP 数据、游戏内协议缓存和本地临时状态
function M:Init()
    _instance = self
    self.activityId = 485001
    self.progressInfoData = nil
    self.gameRankData = nil
    self.gameRankAllData = nil
    self.gameInfoData = nil
    self.matchID = nil
    self.isMatching = false
    self.beKickDict = nil
    self.beTimeOutKickDict = nil
    self.beLeaveDict = nil
    -- 当前客户端是否真正处于记忆麻将房间内；大退离房后用于屏蔽后端继续下发的房间内广播。
    self.isInMemoryMahjongRoom = false
    -- 最近一次服务端小局快照，用于场景重建或重连后恢复牌桌。
    self.snapshot = nil
    self.stage = Const.Stage.Idle
    -- 牌桌格子缓存，key 是 cell，value 是服务端 tile 数据。
    self.tiles = {}
    -- 本玩法玩家缓存，key 是 user_id，保存 total_score、item_num 等小游戏字段。
    self.players = {}
    -- enter_room_data.players 缓存，保存头像、头像框、昵称等通用玩家信息。
    self.enterRoomPlayers = {}
    self.enterRoomPlayerMap = {}
    -- baoList 是真实宝牌列表，baoMap 用于快速判断某张牌是否需要扫光。
    self.baoList = {}
    self.baoMap = {}
    -- 当前行动玩家 user_id；wait_time 期间已经是服务端的 next_user_id，但本地会临时禁止操作。
    self.currentUserId = nil
    -- 服务端已确认的当前行动翻牌列表，用于道具按钮可用性判断。
    self.currentFlips = {}
    -- 当前正在等待服务端确认的翻牌格子。它只用于禁止连点和刷新道具按钮，不保存牌面状态。
    self.flipRequestCell = nil
    -- wait_time 动画等待状态；为 true 时禁止翻牌和使用道具。
    self.isFlipWaiting = false
    self.flipWaitTimer = nil
    -- 强制结束提示出现后，牌桌不再接收新的翻牌和道具操作；协议后续仍可正常下发。
    self.isForceOverPaused = false
    self.timerTable = TimerTable.new()
    -- 重连进房后牌桌加载完成前，房间协议先缓存到 msgCache，加载完成（StartRecvMsg）后按顺序回放。
    self.isMsgReady = true
    self.msgCache = {}
    self.recvMsgTimer = nil
    self.myUserId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
end

-- 释放 Model 持有的计时器和单例引用
function M:Release()
    _instance = nil
    self.isInMemoryMahjongRoom = false
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

-- 清空上一局残留的对局内状态（快照、牌桌、玩家分数、宝牌等）。
-- Model 是跨对局复用的单例，退出记忆麻将玩法时必须调用，否则好友房连续开局时，
-- 新一局场景/界面在收到自己的 cmd_memory_sub_round_start 之前，会用上一局残留数据
-- 渲染出一瞬间的宝牌指示牌、比分（甚至牌桌牌面），直到新数据到来才被覆盖刷新。
function M:ResetGameState()
    self.snapshot = nil
    self.stage = Const.Stage.Idle
    self.tiles = {}
    self.players = {}
    self.enterRoomPlayers = {}
    self.enterRoomPlayerMap = {}
    self.baoList = {}
    self.baoMap = {}
    self.currentUserId = nil
    self.currentFlips = {}
    self.flipRequestCell = nil
    self:StopFlipWaitTimer()
    self.isForceOverPaused = false
    self.gameOverData = nil
    self:ResetMsgCache(true)
end

-- 获取 Model 内部计时器，供道具提示等短延时表现复用
function M:GetTimerTable()
    return self.timerTable
end

-- 设置当前是否处于记忆麻将房间内，由 MemoryMahjongGame 的 Init/Release 维护。
function M:SetInMemoryMahjongRoom(isInRoom)
    self.isInMemoryMahjongRoom = isInRoom == true
end

-- 判断当前是否处于记忆麻将房间内。
function M:IsInMemoryMahjongRoom()
    return self.isInMemoryMahjongRoom == true
end

-- 房间内协议统一门禁；离开房间后后端可能继续下发旧房间广播，本地直接忽略。
function M:CanHandleRoomProtocol(protocolName)
    return self:IsInMemoryMahjongRoom()
end

-- 清空缓存的房间协议并设置是否放行。重连进房（ApplyEnterRoomReconnect）置为不放行，
-- 退出对局（ResetGameState）置为放行。
function M:ResetMsgCache(isReady)
    if self.recvMsgTimer then
        self.recvMsgTimer:Stop()
        self.recvMsgTimer = nil
    end
    self.msgCache = {}
    self.isMsgReady = isReady == true
end

-- 房间内会推动牌桌/界面流程的协议统一入口：牌桌还没加载完（isMsgReady == false）时，
-- 把"数据应用 + 事件广播"整体入队，等 StartRecvMsg 回放。否则这段时间的广播没有任何监听者，
-- 状态只半生效，结算/终局这类一次性协议会丢失，玩家卡在牌桌里出不去。
function M:DispatchRoomProtocol(handler)
    if not self.isMsgReady then
        table.insert(self.msgCache, handler)
        return
    end
    handler()
end

-- 牌桌（MemoryMahjongGame）和界面（MemoryMahjongGameView）都就绪后调用，按收到顺序回放缓存协议。
-- 界面是异步创建的，没显示出来之前继续等，避免回放的广播没有监听者。
function M:StartRecvMsg()
    if self.isMsgReady then
        return
    end
    if self.recvMsgTimer then
        self.recvMsgTimer:Stop()
        self.recvMsgTimer = nil
    end
    if not UIHelper.IsViewShow(UIViewDef.MemoryMahjongGame) then
        self.recvMsgTimer = self.timerTable:Append(function()
            self.recvMsgTimer = nil
            self:StartRecvMsg()
        end, 0.1, 1)
        return
    end

    local cache = self.msgCache
    self.msgCache = {}
    self.isMsgReady = true
    for _, handler in ipairs(cache) do
        handler()
    end
end

-- 获取入口进度信息缓存
function M:GetProgressInfoData()
    return self.progressInfoData
end

-- 获取好友排行榜缓存
function M:GetGameRankData()
    return self.gameRankData
end

-- 获取全服排行榜缓存
function M:GetGameRankAllData()
    return self.gameRankAllData
end

-- 获取大厅侧记忆麻将对局信息缓存
function M:GetGameInfoData()
    return self.gameInfoData
end

-- 判断大厅侧是否提示当前有未结束的记忆麻将对局
function M:IsInMemoryGame()
    return self.gameInfoData ~= nil and self.gameInfoData.inGame == true
end

-- 获取当前报名返回的匹配 ID，取消报名时需要回传
function M:GetMatchID()
    return self.matchID
end

-- 判断当前是否处于记忆麻将报名等待中
function M:IsMatching()
    return self.isMatching == true
end

-- 设置报名状态
function M:SetMatching(state)
    self.isMatching = state
end

function M:SetKickUser(userID)
    if not self.beKickDict then
        self.beKickDict = {}
    end
    self.beKickDict[userID] = true
end

function M:SetTimeOutKickUser(userID)
    if not self.beTimeOutKickDict then
        self.beTimeOutKickDict = {}
    end
    self.beTimeOutKickDict[userID] = true
end

function M:SetLeaveUser(userID)
    if not self.beLeaveDict then
        self.beLeaveDict = {}
    end
    self.beLeaveDict[userID] = true
end

function M:IsKickUser(userID)
    return self.beKickDict ~= nil and self.beKickDict[userID] == true
end

function M:IsTimeOutKickUser(userID)
    return self.beTimeOutKickDict ~= nil and self.beTimeOutKickDict[userID] == true
end

function M:IsLeaveUser(userID)
    return self.beLeaveDict ~= nil and self.beLeaveDict[userID] == true
end

function M:ClearAllRoomUserFlag()
    self.beKickDict = nil
    self.beTimeOutKickDict = nil
    self.beLeaveDict = nil
end

function M:JumpFriendRoomReady(roomId)
    local myUserId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    if self:IsKickUser(myUserId) then
        UIHelper.ShowView(UIViewDef.MemoryMahjongCreate)
        CommonHelper.ShowTips(i18NStr.YOU_BE_OUT)
    elseif self:IsTimeOutKickUser(myUserId) then
        UIHelper.ShowView(UIViewDef.MemoryMahjongCreate)
        CommonHelper.ShowConfirm1(i18NStr.FRIEND_ROOM_PUBLIC_BAN_TIPS_3)
    elseif self:IsLeaveUser(myUserId) then
        UIHelper.ShowView(UIViewDef.MemoryMahjongCreate)
    else
        UIHelper.ShowView(UIViewDef.MemoryMahjongRoom, roomId)
    end
end

-- 获取当前服务端快照，用于场景加载完成后恢复牌桌
function M:GetSnapshot()
    return self.snapshot
end

-- 获取当前小局由宝牌指示牌换算出的真实宝牌列表。
function M:GetBaoList()
    return self.baoList
end

-- 判断指定牌是否为当前小局真实宝牌。
function M:IsBaoCard(flag)
    if flag == nil or flag == 0 then
        return false
    end
    local realFlag = flag & 0xFF
    return self.baoMap and self.baoMap[realFlag] == true
end

-- 获取当前双方玩家数据映射
function M:GetPlayers()
    return self.players
end

-- 获取当前行动玩家 user_id
function M:GetRoomPlayerUserId(player)
    return player and player.user and player.user.user_id or player and player.user_id
end

function M:CacheEnterRoomData(enterRoomData)
    self.enterRoomPlayers = {}
    self.enterRoomPlayerMap = {}
    for _, player in ipairs(enterRoomData and enterRoomData.players or {}) do
        local userId = self:GetRoomPlayerUserId(player)
        if userId then
            table.insert(self.enterRoomPlayers, player)
            self.enterRoomPlayerMap[userId] = player
        end
    end
end

-- 根据 enter_room_data.players[].user.user_id 获取缓存的房间通用玩家数据。
function M:GetEnterRoomPlayer(userId)
    return self.enterRoomPlayerMap and self.enterRoomPlayerMap[userId]
end

-- 获取除指定玩家外的另一个房间通用玩家数据，记忆麻将当前只支持两人对局。
function M:GetOtherEnterRoomPlayer(userId)
    for _, player in ipairs(self.enterRoomPlayers or {}) do
        if self:GetRoomPlayerUserId(player) ~= userId then
            return player
        end
    end
end

-- 收到实时在线状态后同步写回房间玩家缓存，避免后续刷新继续用旧重连快照的 room_status 覆盖最新状态。
function M:UpdateEnterRoomPlayerOnlineState(userId, isOnline)
    for _, player in ipairs(self.enterRoomPlayers or {}) do
        if tostring(self:GetRoomPlayerUserId(player)) == tostring(userId) then
            -- 房间通用协议约定 room_status 为 0 表示在线，非 0 表示离线。
            player.room_status = isOnline == true and 0 or 1
            return true
        end
    end
    return false
end

function M:GetCurrentUserId()
    return self.currentUserId
end

-- 翻牌结果要求客户端等待动画播放时，临时禁止本地翻牌和道具操作。
function M:IsFlipWaiting()
    return self.isFlipWaiting == true
end

-- 判断指定 user_id 是否为自己
function M:IsMe(userId)
    return userId ~= nil and userId == self.myUserId
end

-- 判断当前是否轮到自己操作
function M:IsMyTurn()
    return self.currentUserId ~= nil and self.currentUserId == self.myUserId
end

-- 开始等待服务端翻牌结果。客户端不在此处预翻牌，只锁定后续输入。
function M:BeginFlipRequest(cell)
    self.flipRequestCell = cell
    Event.Brocast(InternalEvt.memoryMahjongFlipRequestStateChanged)
end

function M:IsFlipRequestPending()
    return self.flipRequestCell ~= nil
end

-- 服务端回包确认本次请求后解除输入锁。极限超时的 action_done 可能没有 cell，
-- 但只要是自己本回合的结束协议，同样解除等待状态。
function M:ResolveFlipRequest(data)
    if self.flipRequestCell == nil then
        return
    end

    local isMatchedCell = data and data.cell == self.flipRequestCell
    -- 请求在途只能由本地玩家发起；极限超时 action_done 可能不带 cell 或 user_id，
    -- 因此收到该回合结束协议时直接解除输入锁。
    local isActionDone = data and data.action_done == true
    if isMatchedCell or isActionDone then
        self.flipRequestCell = nil
        Event.Brocast(InternalEvt.memoryMahjongFlipRequestStateChanged)
    end
end

-- 根据 user_id 获取玩家数据
function M:GetPlayer(userId)
    return self.players[userId]
end

-- 获取自己的玩家数据
function M:GetMyPlayer()
    return self.players[self.myUserId]
end

-- 获取对方玩家数据
function M:GetOtherPlayer()
    for userId, player in pairs(self.players or {}) do
        if userId ~= self.myUserId then
            return player
        end
    end
end

-- 根据 cmd_memory_sub_round_start.bao_card 指示牌生成真实宝牌缓存。
function M:UpdateBaoList(data)
    if data == nil or data.bao_card == nil then
        return
    end

    self.baoList = {}
    self.baoMap = {}

    for _, flag in ipairs(data and data.bao_card or {}) do
        if flag and flag ~= 0 then
            local baoFlag = GameHelper.IndicateToBaoPai(flag & 0xFF, 4, EnumDefine.GameModeType.Normal)
            table.insert(self.baoList, baoFlag)
            self.baoMap[baoFlag & 0xFF] = true
        end
    end
end

-- 获取指定 cell 的牌状态缓存
function M:GetTile(cell)
    return self.tiles[cell]
end

-- 客户端基础可点判断；最终是否合法仍以服务端响应为准
function M:CanFlipCell(cell)
    if self.isForceOverPaused or self:IsFlipWaiting() then
        return false
    end
    if not self:IsMyTurn() then
        return false
    end
    local tile = self.tiles[cell]
    if tile and tile.state == Const.CardState.Collected then
        return false
    end
    -- 本回合已被服务端确认翻开的格子：从收到 cmd_memory_flip_result 起就拦住，
    -- 覆盖"翻牌动画还没播完、isFloating 尚未置位"的空档，避免对它重复发请求被服务端拒绝而锁死。
    for _, flipCell in ipairs(self.currentFlips) do
        if flipCell == cell then
            return false
        end
    end
    return true
end

-- 判断当前是否允许使用道具；服务端仍会做最终校验
function M:CanUseItem()
    local player = self:GetMyPlayer()
    return not self.isForceOverPaused
        and not self:IsFlipWaiting()
        and self:IsMyTurn()
        and player ~= nil
        and (player.item_num or 0) > 0
        and not self:IsFlipRequestPending()
        and #self.currentFlips == 0
end

-- 返回当前无法使用道具时需要展示的提示。优先级与玩法规则一致：已翻牌、非行动回合、次数耗尽。
function M:GetUseItemFailureTip()
    if not self:IsMyTurn() then
        return i18NStr.act_kakegurui_event_mg_game_prop_failure_2
    end
    if #self.currentFlips > 0 or self:IsFlipRequestPending() then
        return i18NStr.act_kakegurui_event_mg_game_prop_failure_1
    end
    local player = self:GetMyPlayer()
    if player == nil or (player.item_num or 0) <= 0 then
        return i18NStr.act_kakegurui_event_mg_game_prop_failure_3
    end
    return nil
end

-- 小局开始时重置本地牌桌、玩家、当前回合等缓存
function M:ResetRoundData(data)
    self.snapshot = data
    self.stage = Const.Stage.MeldSelect
    self.currentUserId = data.first_user_id
    self.currentFlips = {}
    self.flipRequestCell = nil
    self:StopFlipWaitTimer()
    self.isForceOverPaused = false
    self.tiles = {}
    self.players = {}
    self:UpdateBaoList(data)

    for _, tile in ipairs(data.tiles or data.face_up_tiles or {}) do
        self.tiles[tile.cell] = tile
    end

    for _, player in ipairs(data.players or {}) do
        local userId = player.user_id
        if userId then
            self.players[userId] = player
        end
    end
end

-- 应用 cmd_enter_room.hand_status.memory_game_info 重连快照。
-- 后端 grid 使用 Card、FaceUp、Taken 三个大写字段；这里统一转换为牌桌既有的 tile 数据结构。
function M:ApplyEnterRoomReconnect(enterRoomData)
    local memoryInfo = enterRoomData and enterRoomData.hand_status and enterRoomData.hand_status.memory_game_info
    if memoryInfo == nil then
        return false
    end

    self:SetInMemoryMahjongRoom(true)
    -- 重连进房后牌桌要重新加载/重建，在 StartRecvMsg 之前到达的房间协议先缓存。
    self:ResetMsgCache(false)
    self:CacheEnterRoomData(enterRoomData)
    self.stage = Const.Stage.MeldSelect
    self.currentUserId = memoryInfo.action_user_id
    self.flipRequestCell = nil
    self:StopFlipWaitTimer()
    self.isForceOverPaused = false
    self.tiles = {}
    self.players = {}

    -- player_open_cells 是 action_user_id 本回合已翻但服务端尚未用 action_done/is_mian_zi/is_hu 结算的格子，
    -- 按翻牌顺序排列，第一个格子是组合失败时唯一保留明牌的首翻牌。没有翻牌时后端会下发 null，
    -- Lua 侧识别为 userdata，不能直接 ipairs，需要按 ming_cards 同样的方式特判成空表。
    local playerOpenCells = memoryInfo.player_open_cells
    if playerOpenCells == nil or type(playerOpenCells) == "userdata" then
        playerOpenCells = {}
    end
    self.currentFlips = {}
    for _, cell in ipairs(playerOpenCells) do
        table.insert(self.currentFlips, cell)
    end

    local snapshot = {
        round_index = memoryInfo.round_index or 0,
        bao_card = memoryInfo.bao_card or {},
        round_duration = memoryInfo.round_duration or 0,
        -- 重连快照的绝对回合结束时间，用于各客户端按同一服务器时间基准恢复倒计时。
        end_time = memoryInfo.end_time,
        action_user_id = memoryInfo.action_user_id,
        -- 供 MemoryMahjongTable:Rebuild 恢复本回合尚未结算的浮起牌和 currentFlips。
        player_open_cells = playerOpenCells,
        players = {},
        tiles = {},
    }

    for cell, gridCell in ipairs(memoryInfo.grid or {}) do
        local isTaken = gridCell.Taken == true
        local isFaceUp = gridCell.FaceUp == true
        local tile = {
            cell = cell - 1,
            card = gridCell.Card or gridCell.card or 0,
            face_up = isFaceUp,
            state = isTaken and Const.CardState.Collected or (isFaceUp and Const.CardState.FaceUp or Const.CardState.Back),
        }
        self.tiles[tile.cell] = tile
        table.insert(snapshot.tiles, tile)
    end

    for index, player in ipairs(memoryInfo.players or {}) do
        local restorePlayer = {}
        for key, value in pairs(player) do
            restorePlayer[key] = value
        end
        local userId = restorePlayer.user_id
        -- 服务端快照中的 user_id 缺失或为 0 时，按房间玩家顺序补齐，保证头像与分数可正确对应。
        if userId == nil or userId == 0 then
            userId = self:GetRoomPlayerUserId((enterRoomData.players or {})[index])
            restorePlayer.user_id = userId
        end
        if userId then
            self.players[userId] = restorePlayer
        end
        table.insert(snapshot.players, restorePlayer)
    end

    self.snapshot = snapshot
    self:UpdateBaoList(snapshot)
    return true
end

-- 强制结束时清除本地等待状态并锁定输入，避免弹窗期间仍有翻牌请求发出。
function M:SetForceOverPaused(paused)
    self.isForceOverPaused = paused == true
    if self.isForceOverPaused then
        self.flipRequestCell = nil
        self:StopFlipWaitTimer()
        Event.Brocast(InternalEvt.memoryMahjongFlipRequestStateChanged)
    end
end

function M:IsForceOverPaused()
    return self.isForceOverPaused == true
end

-- 终局数据（cmd_memory_game_over，非挂机/超时强制结束）是否已经下发。
function M:HasFinalResult()
    return self.gameOverData ~= nil
end

function M:StopFlipWaitTimer()
    if self.flipWaitTimer then
        self.flipWaitTimer:Stop()
        self.flipWaitTimer = nil
    end
    self.isFlipWaiting = false
end

-- 根据服务端 wait_time 暂停本地操作，等待客户端动画播放完再通知 UI 进入下一步。
function M:StartFlipWait(data)
    local waitTime = data and (tonumber(data.wait_time) / 1000) or 0
    self:StopFlipWaitTimer()
    if waitTime <= 0 then
        return
    end

    self.isFlipWaiting = true
    self.flipWaitTimer = self.timerTable:Append(function()
        self.flipWaitTimer = nil
        self.isFlipWaiting = false
        Event.Brocast(InternalEvt.memoryMahjongFlipWaitOver, data)
    end, waitTime, 1)
end

-- 应用服务端翻牌结果到本地缓存
function M:ApplyFlipResult(data)
    self.currentUserId = data.next_user_id or self.currentUserId
    -- 翻牌结果会带最新玩家分数，玩家区域刷新时统一读取 total_score。
    for userId, score in pairs(data.user_point or {}) do
        local player = self.players[tonumber(userId) or userId]
        if player then
            player.total_score = score
        end
    end

    -- 挂机惩罚的触发与解除均以服务端结果为准；客户端只缓存协议原始惩罚字段。
    local currentPlayer = self.players[data.user_id]
    if currentPlayer then
        currentPlayer.punish = data.punish == true
        currentPlayer.punish_add_time = tonumber(data.punish_add_time) or 0
    end
    local nextPlayer = self.players[data.next_user_id]
    if nextPlayer then
        nextPlayer.punish = data.next_user_punish == true
        -- 当前玩家仍继续行动时，保留本次惩罚恢复加时；换人后下一名玩家只保留自己的惩罚基础时间。
        if tostring(data.next_user_id) ~= tostring(data.user_id) then
            nextPlayer.punish_add_time = 0
        end
    end

    -- 极限超时的 action_done 可以不携带翻牌 cell；该协议只切回合，不更新牌桌格子。
    if data.cell ~= nil then
        local tile = self.tiles[data.cell] or { cell = data.cell }
        tile.card = data.card
        tile.face_up = data.face_up
        tile.state = data.face_up and Const.CardState.FaceUp or Const.CardState.Back
        self.tiles[data.cell] = tile
        table.insert(self.currentFlips, data.cell)
    end
    if data.is_mian_zi or data.action_done or data.is_hu then
        self.currentFlips = {}
    end

    -- 防僵局：action_done 时服务端可能随机永久公开 1 张盖牌（force_open），和玩家本次翻的牌
    -- 是两码事，只在 action_done 时出现，即便玩家这轮完全没翻牌（data.cell 为 nil）也可能带上。
    -- 直接当永久明牌记进 tiles，不 insert 进 currentFlips——不算这次行动翻的牌，后续收牌/
    -- 失败翻回都不应该碰到它。为空时后端下发的是 null，Lua 侧识别为 userdata。
    local forceOpen = data.force_open
    if forceOpen ~= nil and type(forceOpen) ~= "userdata" then
        local tile = self.tiles[forceOpen.cell] or { cell = forceOpen.cell }
        tile.card = forceOpen.card
        tile.face_up = true
        tile.state = Const.CardState.FaceUp
        self.tiles[forceOpen.cell] = tile
    end
    self:StartFlipWait(data)
    -- 所有服务端状态落盘后再解除输入锁，UI 刷新时不会短暂显示错误的道具可用状态。
    self:ResolveFlipRequest(data)
end

-- 应用服务端道具结果到本地缓存
function M:ApplyItemReveal(data)
    local player = self.players[data.user_id]
    if player then
        player.item_num = data.item_left
    end
end

-- 应用小局结束数据，主要刷新阶段和累计分
function M:ApplySubRoundEnd(data)
    self.stage = Const.Stage.RoundResult
    if data.total_by_user then
        for userId, score in pairs(data.total_by_user) do
            local player = self.players[tonumber(userId) or userId]
            if player then
                player.total_score = score
            end
        end
    end
end

-- 应用终局数据
function M:ApplyGameOver(data)
    self.stage = Const.Stage.GameOver
    self.gameOverData = data
    if data.total_by_user then
        for userId, score in pairs(data.total_by_user) do
            local player = self.players[tonumber(userId) or userId]
            if player then
                player.total_score = score
            end
        end
    end
end

--region REQ

-- 查询当前玩家是否处于一局未结束的记忆麻将对局中
function M:memoryGameInfo(req_data)
    HttpUtil.MjGamePost("lobbys/memoryGameInfo", {}, RSP.memoryGameInfo, req_data or {})
end

-- 记忆麻将报名；regain 为 true 时表示恢复已有对局
function M:memoryGameSign(regain)
    local data = { regain = regain == true }
    HttpUtil.MjGamePost("lobbys/memoryGameSign", data, RSP.memoryGameSign, data, true)
end

-- 取消记忆麻将报名；matchID 来自 memoryGameSign 返回
function M:memoryGameCancel()
    local data = { matchID = self.matchID or "", configID = "" }
    HttpUtil.MjGamePost("lobbys/memoryGameCancel", data, RSP.memoryGameCancel, data, true)
end

-- 创建记忆麻将友人房，当前规则只包含回合固定思考时间 fixedTime。
function M:createMemoryFriendRoom(rule)
    local data = { rule = rule or {} }
    HttpUtil.MjGamePost("lobbys/createMemoryFriendRoom", data, RSP.createMemoryFriendRoom, data)
end

-- 通过六位房号进入记忆麻将友人房。
function M:enterMemoryFriendRoom(roomNum)
    local data = { roomNum = roomNum }
    HttpUtil.MjGamePost("lobbys/enterMemoryFriendRoom", data, RSP.enterMemoryFriendRoom, data)
end

-- 通过房间 ID 拉取记忆麻将友人房详情。
function M:getMemoryFriendRoomInfo(roomId)
    local data = { roomId = roomId }
    HttpUtil.MjGamePost("lobbys/getMemoryFriendRoomInfo", data, RSP.getMemoryFriendRoomInfo, data)
end

-- 记忆麻将友人房准备界面行为：准备、取消准备、开始、离开、踢人。
function M:friendMemoryPlayerAction(roomId, action, kickUserId, rule)
    local data = { roomId = roomId, action = action, kickUserId = kickUserId, rule = rule }
    HttpUtil.MjGamePost("lobbys/friendMemoryPlayerAction", data, RSP.friendMemoryPlayerAction, data)
end

-- 请求小游戏好友排行榜
function M:kdzyGameRank()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/kdzyGameRank", data, RSP.kdzyGameRank, data)
end

-- 请求小游戏全服排行榜
function M:kdzyGameRankAll()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/kdzyGameRankAll", data, RSP.kdzyGameRankAll, data)
end

-- 请求小游戏入口进度信息
function M:kdzyGameProgressInfo()
    local data = { activityId = self.activityId }
    HttpUtil.MjGamePost("activity/kdzyGameProgressInfo", data, RSP.kdzyGameProgressInfo, data)
end

-- 领取小游戏进度奖励
function M:kdzyGameProgressAward(id, category)
    local data = { activityId = self.activityId, id = id, category = category or 0 }
    HttpUtil.MjGamePost("activity/kdzyGameProgressAward", data, RSP.kdzyGameProgressAward, data)
end

-- 请求翻开指定 cell 的牌
function M:ReqMemoryFlip(cell)
    MessageManager.SendPlayingData("req_memory_flip", { cell = cell })
end

-- 请求使用道具
function M:ReqMemoryUseItem()
    MessageManager.SendPlayingData("req_memory_use_item")
end

--endregion

--region RSP

-- 记忆麻将对局信息返回
function RSP.memoryGameInfo(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local data = ret_data.data or ret_data
    _instance.gameInfoData = data
    Event.Brocast(NetEvt.memoryMahjongGameInfo, data, req_data)
end

-- 记忆麻将报名返回
function RSP.memoryGameSign(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local data = ret_data.data or {}
    _instance.matchID = data.matchID
    _instance.isMatching = req_data and req_data.regain ~= true
    if _instance.isMatching then
        local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
        lobbyModel:AddMemoryMahjongMatch(data.matchID)
        if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
            UIHelper.ShowView(UIViewDef.MatchingStatus, true)
        end
    end
    Event.Brocast(NetEvt.memoryMahjongGameSign, ret_data, req_data)
end

-- 记忆麻将取消报名返回
function RSP.memoryGameCancel(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance.matchID = nil
    _instance.isMatching = false
    GameModules.ModelMgr:GetModel(EModelType.Lobby):CancelMemoryMahjongMatch()
    Event.Brocast(NetEvt.memoryMahjongGameCancel, ret_data, req_data)
end

function RSP.createMemoryFriendRoom(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.createMemoryFriendRoom, ret_data.data, req_data)
end

function RSP.enterMemoryFriendRoom(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    UIHelper.HideView(UIViewDef.MemoryMahjongRoom)
    UIHelper.HideView(UIViewDef.MemoryMahjongCreate)
    UIHelper.HideView(UIViewDef.MemoryMahjongRoomSetting)
    UIHelper.ShowView(UIViewDef.MemoryMahjongRoom, nil, ret_data.data)
    Event.Brocast(NetEvt.enterMemoryFriendRoom, ret_data.data, req_data)
end

function RSP.getMemoryFriendRoomInfo(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.getMemoryFriendRoomInfo, ret_data.data, req_data)
end

function RSP.friendMemoryPlayerAction(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.friendMemoryPlayerAction, ret_data.data, req_data)
end

-- 好友排行榜返回
function RSP.kdzyGameRank(ret_data, req_data)
    _instance.gameRankData = ret_data.data
    Event.Brocast(NetEvt.memoryMahjongGameRank, ret_data.data, req_data)
end

-- 全服排行榜返回
function RSP.kdzyGameRankAll(ret_data, req_data)
    _instance.gameRankAllData = ret_data.data
    Event.Brocast(NetEvt.memoryMahjongGameRankAll, ret_data.data, req_data)
end

-- 入口进度信息返回
function RSP.kdzyGameProgressInfo(ret_data, req_data)
    _instance.progressInfoData = ret_data.data
    Event.Brocast(NetEvt.memoryMahjongProgressInfo, ret_data.data, req_data)
end

-- 领取进度奖励返回
function RSP.kdzyGameProgressAward(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local awards = nil
    local progressInfo = _instance:GetProgressInfoData()
    if progressInfo and progressInfo.progressList then
        for _, item in ipairs(progressInfo.progressList) do
            if item.id == req_data.id then
                item.status = EnumDefine.TaskStatus.Received
                awards = {}
                for idx, awardData in ipairs(item.awardList or {}) do
                    awards[idx] = { itemID = awardData.itemId, num = awardData.count, category = awardData.category }
                end
                break
            end
        end
    end
    Event.Brocast(NetEvt.memoryMahjongProgressAward, ret_data.data, req_data, awards)
end

-- 翻牌请求响应
function S2C.rsp_memory_flip(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("rsp_memory_flip") then
        return
    end
    Event.Brocast(NetEvt.rsp_memory_flip, proto_data.data)
end

-- 使用道具请求响应
function S2C.rsp_memory_use_item(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("rsp_memory_use_item") then
        return
    end
    Event.Brocast(NetEvt.rsp_memory_use_item, proto_data.data)
end

-- 小局开始广播
function S2C.cmd_memory_sub_round_start(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("cmd_memory_sub_round_start") then
        return
    end
    local data = proto_data.data
    _instance:DispatchRoomProtocol(function()
        _instance:ResetRoundData(data)
        Event.Brocast(NetEvt.cmd_memory_sub_round_start, data)
    end)
end

-- 翻牌结果广播
function S2C.cmd_memory_flip_result(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("cmd_memory_flip_result") then
        return
    end
    local data = proto_data.data
    _instance:DispatchRoomProtocol(function()
        _instance:ApplyFlipResult(data)
        Event.Brocast(NetEvt.cmd_memory_flip_result, data)
    end)
end

-- 道具揭示结果广播
function S2C.cmd_memory_item_reveal(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("cmd_memory_item_reveal") then
        return
    end
    local data = proto_data.data
    _instance:DispatchRoomProtocol(function()
        _instance:ApplyItemReveal(data)
        Event.Brocast(NetEvt.cmd_memory_item_reveal, data)
    end)
end

-- 胡牌广播
function S2C.cmd_memory_hu(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("cmd_memory_hu") then
        return
    end
    local data = proto_data.data
    _instance:DispatchRoomProtocol(function()
        Event.Brocast(NetEvt.cmd_memory_hu, data)
    end)
end

-- 小局结束广播
function S2C.cmd_memory_sub_round_end(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("cmd_memory_sub_round_end") then
        return
    end
    local data = proto_data.data
    _instance:DispatchRoomProtocol(function()
        _instance:ApplySubRoundEnd(data)
        Event.Brocast(NetEvt.cmd_memory_sub_round_end, data)
    end)
end

-- 终局广播
function S2C.cmd_memory_game_over(proto_data)
    if not _instance or not _instance:CanHandleRoomProtocol("cmd_memory_game_over") then
        return
    end
    local data = proto_data.data
    _instance:DispatchRoomProtocol(function()
        -- 挂机和总对局时长结束只负责暂停房间并提示，不是常规战绩结算数据。
        if data and (data.on_hook == true or data.over_time == true) then
            _instance:SetForceOverPaused(true)
        else
            _instance:ApplyGameOver(data)
        end
        Event.Brocast(NetEvt.cmd_memory_game_over, data)
    end)
end

--endregion

MessageManager.RegistCMDPlaying(S2C)
return M
