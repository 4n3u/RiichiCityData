--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MemoryMahjongTimer = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongTimer"
local MemoryMahjongPlayerArea = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongPlayerArea"
local MemoryMahjongConst = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongConst"

local M = class(UIViewBase)
local MyTurnTimePos = Vector2.New(-282.06, 190)
local OtherTurnTimePos = Vector2.New(-282.06, 636.9)
local DefaultCardBackId = 14001
local DefaultCardFaceId = 26001
-- 道具使用不再弹 MemoryMahjongItemUse 面板，但倒计时暂停的时长需要保留；
-- 沿用原来那个面板的自动关闭时长（1.2 秒）作为暂停时长。
local ItemUsePauseDuration = 1.2
-- 对局 BGM：小局开始动画（RoundReady + 服务端 wait_time）播完后开始循环播放，自摸后停止，
-- 下一小局开始动画播完再重新播放。走 SoundType.back 通道（PlayActBgMusic）。
local GameBgMusicName = "bgm_event_KD_game"

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MemoryMahjongGameViewBinder
---@field closeBtn UnityEngine.GameObject
---@field helpBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field myPlayer UnityEngine.GameObject
---@field otherPlayer UnityEngine.GameObject
---@field chatBtn UnityEngine.GameObject
---@field myScoreTxt UnityEngine.UI.Text
---@field otherScoreTxt UnityEngine.UI.Text
---@field myScoreFirst UnityEngine.GameObject
---@field otherScoreFirst UnityEngine.GameObject
---@field roundTxt UnityEngine.UI.Text
---@field remainTimeLayout UnityEngine.RectTransform
---@field timeTrans UnityEngine.RectTransform
---@field remainTime UnityEngine.UI.Text
---@field addRemainTime UnityEngine.UI.Text
---@field baoList table

function M:OnBindVariable()
    ---@type MemoryMahjongGameViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    ---@type NormalGameModel
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.myUserId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    -- 本界面只负责倒计时显示和暂停恢复，真实超时判定仍以服务端广播为准。
    self.timerView = MemoryMahjongTimer.new(self.uiElemsBinder.remainTime, self.uiElemsBinder.addRemainTime)
    -- 玩家区域分别管理头像、道具按钮、聊天气泡和自摸提示。
    self.myPlayerArea = MemoryMahjongPlayerArea.new(self.uiElemsBinder.myPlayer, self.uiResLoaderCmptCache, 1)
    self.otherPlayerArea = MemoryMahjongPlayerArea.new(self.uiElemsBinder.otherPlayer, self.uiResLoaderCmptCache, 3)
    self.myPlayerArea:SetItemButtonClick(self, self.OnClickUseItem)
    self.otherPlayerArea:SetItemButtonClick(self, self.OnClickOtherItem)
    self.myPlayerArea:SetHeadClick(self, self.OnClickPlayerHead)
    self.otherPlayerArea:SetHeadClick(self, self.OnClickPlayerHead)
    -- 控制 timeTrans 显隐；胡牌、结算和终局时置 false。
    self.isRoundPlaying = false
    self:RefreshTimeTrans()
    self:RefreshItemButtonState()
    self:RefreshBaoList()
end

function M:OnShow(enter_room_data)
    self.enter_room_data = enter_room_data
    self.memoryModel:CacheEnterRoomData(enter_room_data)
    self:RefreshAll()
    self:RefreshBaoList(self.memoryModel:GetSnapshot())
    if enter_room_data and enter_room_data.is_reconnect then
        self:RestoreEnterRoomReconnect()
    end
end

-- 刷新局数文本（播放 Round_1/Round_1Q2/Round_2Q3 对应的局数动画）。isReconnect 为 true 时只是
-- 按快照恢复当前显示。se_event_KD_mg_change 只在真正播放"局数切换"动画（Round_1Q2/Round_2Q3）
-- 时播放，和局数本身无关；se_event_KD_mg_start 不在这里处理，固定在 MemoryMahjongRoundReadyView
-- 显示时播放，两个音效各管各的，互不依赖。
function M:RefreshRoundIndexText(roundIndex, isReconnect)
    roundIndex = (roundIndex or 0) + 1
    local animatorName
    if isReconnect then
        animatorName = "Round_"..roundIndex
        self.uiElemsBinder.roundAnimator:Play(animatorName)
        return
    end

    if roundIndex == 1 then
        animatorName = "Round_1"
    elseif roundIndex == 2 then
        animatorName = "Round_1Q2"
    elseif roundIndex == 3 then
        animatorName = "Round_2Q3"
    end
    self.uiElemsBinder.roundAnimator:Play(animatorName)

    if animatorName == "Round_1Q2" or animatorName == "Round_2Q3" then
        SoundManager.Play("se_event_KD_mg_change", SoundType.UI)
    end
end

-- 原地重连不会重新打开界面，直接使用已写入 Model 的 memory_game_info 快照刷新显示与倒计时。
function M:OnEnterRoomReconnect(enterRoomData)
    self.enter_room_data = enterRoomData
    self.memoryModel:CacheEnterRoomData(enterRoomData)
    self:RestoreEnterRoomReconnect()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.tipBtn, self.OnClickTips)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.chatBtn, self.OnClickChat)

    Event.AddSelfListener(self, NetEvt.cmd_memory_sub_round_start, self.OnSubRoundStart)
    Event.AddSelfListener(self, NetEvt.cmd_memory_flip_result, self.OnFlipResult)
    Event.AddSelfListener(self, NetEvt.cmd_memory_item_reveal, self.OnItemReveal)
    Event.AddSelfListener(self, NetEvt.cmd_memory_sub_round_end, self.OnSubRoundEnd)
    Event.AddSelfListener(self, NetEvt.cmd_memory_game_over, self.OnGameOver)
    Event.AddSelfListener(self, NetEvt.cmd_online_state, self.OnCMDOnlineState)
    Event.AddSelfListener(self, NetEvt.cmd_send_symbol, self.OnCMDSendSymbol)
    Event.AddSelfListener(self, NetEvt.rsp_send_symbol, self.OnRSPSendSymbol)
    Event.AddSelfListener(self, InternalEvt.chat_stop_all, self.OnStopAllChat)
    Event.AddSelfListener(self, InternalEvt.memoryMahjongFlipRequestStateChanged, self.OnFlipRequestStateChanged)
    Event.AddSelfListener(self, InternalEvt.memoryMahjongRoundReadyClosed, self.OnRoundReadyClosed)
    Event.AddSelfListener(self, InternalEvt.on_game_final_click_exit, self.OnGameFinalClickExit)
    Event.AddSelfListener(self, InternalEvt.open_chat_panel, self.OnOpenChatPanel)
    Event.AddSelfListener(self, InternalEvt.close_chat_panel, self.OnCloseChatPanel)
    Event.AddSelfListener(self, InternalEvt.memoryMahjongFlipWaitOver, self.OnFlipWaitOver)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:ClearRoundStartWaitTimer()
    self:ClearItemPauseTimer()
    -- 离开对局界面必须停掉对局 BGM，否则会一直循环播到大厅里去。
    self:StopGameBgMusic()
    if self.timerView then
        self.timerView:Release()
        self.timerView = nil
    end
    if self.myPlayerArea then
        self.myPlayerArea:Release()
        self.myPlayerArea = nil
    end
    if self.otherPlayerArea then
        self.otherPlayerArea:Release()
        self.otherPlayerArea = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickClose()

end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.MemoryMahjongRule)
end

function M:OnClickTips()
    UIHelper.ShowView(UIViewDef.MemoryMahjongGuide)
end

function M:OnClickUseItem()
    if self.memoryModel:CanUseItem() then
        UIHelper.ShowView(UIViewDef.MemoryMahjongItemPop)
    else
        local tip = self.memoryModel:GetUseItemFailureTip()
        if tip then
            CommonHelper.ShowTips(tip)
        end
    end
end

function M:OnClickOtherItem()
    --CommonHelper.ShowTips(i18NStr.MJ2D_COMMON_CANT_OPERATE or "")
end

function M:OnClickChat()
    CommonHelper.GameFlowLog("activity_kakegurui_emoji_click")
    if GameModules.UIMgr:IsViewShow(UIViewDef.Chat.viewName) then
        UIHelper.HideView(UIViewDef.Chat)
    else
        UIHelper.ShowView(UIViewDef.Chat)
    end
end


function M:OnOpenChatPanel( ... )
    self.uiElemsBinder.chatBtn:SetActive(false)
end

function M:OnCloseChatPanel( ... )
    self.uiElemsBinder.chatBtn:SetActive(true)
end

function M:OnClickPlayerHead(go,playerArea)
    local userId = playerArea and playerArea:GetUserId()
    if userId then
        UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
    end
end

function M:GetPlayerAreaByUserId(userId)
    if userId == nil then
        return nil
    end
    local targetUserId = tostring(userId)
    if self.myPlayerArea and tostring(self.myPlayerArea:GetUserId()) == targetUserId then
        return self.myPlayerArea
    end
    if self.otherPlayerArea and tostring(self.otherPlayerArea:GetUserId()) == targetUserId then
        return self.otherPlayerArea
    end
end

-- 玩家掉线或重连时，仅刷新对应头像区域的离线遮罩。
function M:OnCMDOnlineState(data)
    local playerArea = data and self:GetPlayerAreaByUserId(data.UserID)
    if playerArea then
        local isOnline = data.IsOnline == true
        playerArea:SetIsOffline(not isOnline)
        -- 实时在线协议优先级高于进房/重连快照，写回缓存避免下一次全量刷新回退为旧离线状态。
        self.memoryModel:UpdateEnterRoomPlayerOnlineState(data.UserID, isOnline)
    end
end

-- 播放其他玩家广播过来的快捷文字或表情。
function M:OnCMDSendSymbol(data)
    local playerArea = data and self:GetPlayerAreaByUserId(data.UserID)
    if playerArea == nil then
        logError("MemoryMahjongGameView OnCMDSendSymbol player nil %s", TableUtil.ToString(data))
        return
    end
    playerArea:ShowSendSymbol(data)
end

-- 服务端不会再给发送者单独广播时，本地响应里补上自己的 UserID 后复用显示逻辑。
function M:OnRSPSendSymbol(data)
    if data == nil then
        return
    end
    data.UserID = self.myUserId
    self:OnCMDSendSymbol(data)
end

function M:OnStopAllChat()
    if self.myPlayerArea then
        self.myPlayerArea:HideChat()
    end
    if self.otherPlayerArea then
        self.otherPlayerArea:HideChat()
    end
    SoundManager.StopAudioByType(SoundType.Chat)
end

function M:OnGameFinalClickExit(room_end_data)

end

-- 刷新单个玩家显示区域。
-- 房间通用玩家信息来自 enter_room_data 缓存，道具数和累计分来自 cmd_memory_sub_round_start 维护的本玩法玩家数据。
function M:RefreshPlayerArea(playerArea, scoreText, roomPlayer)
    if roomPlayer == nil then
        return
    end

    local userId = self.memoryModel:GetRoomPlayerUserId(roomPlayer)
    local gamePlayer = userId and self.memoryModel:GetPlayer(userId)
    local itemNum = gamePlayer and gamePlayer.item_num or 0
    local totalScore = gamePlayer and gamePlayer.total_score or 0

    playerArea:SetData(roomPlayer, itemNum)
    if roomPlayer.room_status ~= nil then
        -- 重连快照不会保证补发 cmd_online_state，首次刷新直接按 room_status 还原离线遮罩。
        -- 通用房间约定 room_status 为 0 时在线，其他状态均显示为离线。
        playerArea:SetIsOffline(roomPlayer.room_status ~= 0)
    end
    scoreText.text = tostring(totalScore)
end

-- 根据双方当前总分刷新领先标识；平分时不显示任一方领先。
function M:RefreshScoreFirstState()
    local myScore = tonumber(self.uiElemsBinder.myScoreTxt.text) or 0
    local otherScore = tonumber(self.uiElemsBinder.otherScoreTxt.text) or 0
    self.uiElemsBinder.myScoreFirst:SetActive(myScore > otherScore)
    self.uiElemsBinder.otherScoreFirst:SetActive(otherScore > myScore)
end

function M:RefreshAll()
    local myRoomPlayer = self.memoryModel:GetEnterRoomPlayer(self.myUserId)
    local otherRoomPlayer = self.memoryModel:GetOtherEnterRoomPlayer(self.myUserId)

    self:RefreshPlayerArea(self.myPlayerArea, self.uiElemsBinder.myScoreTxt, myRoomPlayer)
    self:RefreshPlayerArea(self.otherPlayerArea, self.uiElemsBinder.otherScoreTxt, otherRoomPlayer)
    self:RefreshScoreFirstState()
    self:RefreshItemButtonState()
    self:RefreshTimeTrans()
end

-- 当前行动玩家变化时移动并显示倒计时条。
function M:RefreshTimeTrans()
    local timeTrans = self.uiElemsBinder.timeTrans
    if nil == timeTrans then
        return
    end

    local currentUserId = self.memoryModel:GetCurrentUserId()
    local hasTurn = self.isRoundPlaying == true and currentUserId ~= nil
    timeTrans.gameObject:SetActive(hasTurn)
    if not hasTurn then
        return
    end

    timeTrans.anchoredPosition = self.memoryModel:IsMe(currentUserId) and MyTurnTimePos or OtherTurnTimePos
end

-- 只有自己回合、未确认第一张牌、且道具数量大于 0 时，自己的道具按钮才可用。
function M:RefreshItemButtonState()
    if self.myPlayerArea then
        self.myPlayerArea:SetItemButtonState(self.isRoundPlaying == true and self.memoryModel:CanUseItem())
    end
    if self.otherPlayerArea then
        self.otherPlayerArea:SetItemButtonState(false)
    end
end

function M:RefreshBaoList(data)
    if data and data.bao_card then
        self.memoryModel:UpdateBaoList(data)
    end

    local baoCards = data and (data.bao_card or data.bao_cards) or {}
    if type(baoCards) == "userdata" then
        baoCards = {}
    end
    for idx, cardGo in ipairs(self.uiElemsBinder.baoList or {}) do
        local flag = baoCards[idx]
        cardGo:SetActive(true)
        if flag == nil or flag == 0 then
            UIHelper.ShowCardBack(cardGo, self.uiResLoaderCmptCache, DefaultCardBackId)
        else
            UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache, DefaultCardBackId, DefaultCardFaceId)
        end
    end
end

function M:OnSubRoundStart(data)
    if self.memoryModel:IsForceOverPaused() then
        return
    end
    self:ClearRoundStartWaitTimer()
    self.isRoundPlaying = false
    -- 局数文本刷新延后到 MemoryMahjongRoundReadyView 关闭时（memoryMahjongRoundReadyClosed）
    -- 再触发，见 M:OnRoundReadyClosed；se_event_KD_mg_start 已经在 MemoryMahjongRoundReadyView:OnShow
    -- 里直接播放，跟这里的局数刷新时机无关。
    self:RefreshBaoList(data)
    if self.timerView then
        self.timerView:Stop()
    end
    self:RefreshAll()

    local waitTime = data and (tonumber(data.wait_time) / 1000) or 0
    if waitTime > 0 then
        -- 小局开始会先展示 Ready 提示，wait_time 结束后才真正显示并启动行动倒计时。
        local timerTable = self.memoryModel:GetTimerTable()
        if timerTable then
            self.roundStartWaitTimer = timerTable:Append(function()
                self.roundStartWaitTimer = nil
                self:StartSubRoundTimer(data)
            end, waitTime, 1)
        else
            self:StartSubRoundTimer(data)
        end
        return
    end

    self:StartSubRoundTimer(data)
end

-- MemoryMahjongRoundReadyView（小局开始提示）关闭后才刷新局数文本（Round_1/Round_1Q2/Round_2Q3），
-- 保证"先播完对局开始提示，再播局数动画"，而不是提示还没关就已经变了局数。
-- se_event_KD_mg_change 是不是响，在 RefreshRoundIndexText 里按动画名判断，这里不用关心。
-- 重连不会广播这个事件（重连走 RestoreEnterRoomReconnect 直接按最新局数显示，不受影响）。
function M:OnRoundReadyClosed(data)
    if self.memoryModel:IsForceOverPaused() then
        return
    end
    self:RefreshRoundIndexText(data and data.round_index, false)
end

-- 清理小局开始前的等待计时器，避免界面关闭或新小局到来后旧回调再次启动倒计时。
function M:ClearRoundStartWaitTimer()
    if self.roundStartWaitTimer then
        self.roundStartWaitTimer:Stop()
        self.roundStartWaitTimer = nil
    end
end

-- 正式进入本小局行动阶段，开始显示当前玩家倒计时。
function M:StartSubRoundTimer(data)
    if nil == self.timerView then
        return
    end

    self.isRoundPlaying = true
    -- 记录倒计时归属玩家，用于判断下一次翻牌结果是否已经进入新行动。
    self.timerUserId = self.memoryModel:GetCurrentUserId()
    -- 新回合：加时区清零，按服务端绝对结束时间重新起算。
    self.timerView:ResetForNewRound(self:GetRoundEndTime(data))
    -- 小局开始动画（RoundReady + wait_time）已经播完，这里才开始播对局 BGM。
    self:PlayGameBgMusic()
    self:RefreshAll()
end

-- 开始播放对局 BGM。已经在播时不重播，避免重连或重复调用把 BGM 从头切一次。
function M:PlayGameBgMusic()
    if not SoundManager.IsPlayActBgMusic(GameBgMusicName) then
        SoundManager.PlayActBgMusic(GameBgMusicName)
    end
end

-- 停止对局 BGM。只在确认当前播的就是本玩法 BGM 时才停，避免误停其它来源的背景音乐。
function M:StopGameBgMusic()
    if SoundManager.IsPlayActBgMusic(GameBgMusicName) then
        SoundManager.StopAudioByType(SoundType.back)
    end
end

-- 计算本回合的服务端绝对结束时间（和 CommonHelper.GetCurrSrvTimePrecise() 同单位，带小数的秒）。
-- 优先信任协议给的 end_time；没有 end_time 的兼容场景（旧协议/极端时序）下才用时长兜底——
-- punish 与 round_duration 同级，true 表示先手玩家上一小局挂机惩罚状态延续到了本小局第一回合，
-- 要按惩罚时长（Const.PunishRoundDuration，5 秒）起算，而不是正常的 round_duration（20 秒），
-- 否则会出现显示 20 秒、但服务端其实按 5 秒判定超时换人的倒计时错乱。
function M:GetRoundEndTime(data)
    local endTime = data and self:NormalizeEndTime(data.end_time)
    if endTime then
        return endTime
    end
    local duration
    if data and data.punish == true then
        duration = MemoryMahjongConst.PunishRoundDuration
    else
        duration = data and data.round_duration or 20
    end
    -- 用精确服务器时间起算，避免和后面依赖 GetCurrSrvTimePrecise 的剩余时间计算混用不同基准。
    return CommonHelper.GetCurrSrvTimePrecise() + duration
end

function M:OnFlipResult(data)
    if self.memoryModel:IsForceOverPaused() or nil == self.timerView then
        return
    end
    if data and data.is_hu == true then
        -- 自摸胡牌后本局行动已经结束，倒计时需要立即隐藏，后续 wait_time 只留给收牌和结算动画。
        self:StopRoundTimer()
        self:TryShowZimo(data)
        return
    end

    local waitTime = data and (tonumber(data.wait_time) / 1000) or 0
    if waitTime > 0 then
        -- 服务端要求等待时，先停住本地倒计时，把这段时间留给牌桌播放收牌、翻回、下沉等动画。
        self.timerView:Stop()
        self:RefreshItemButtonState()
        self:TryShowZimo(data)
        return
    end

    self:RefreshFlipTimer(data)
    self:RefreshAll()
    self:TryShowZimo(data)
end

-- wait_time 结束后才正式刷新到下一行动状态并启动倒计时。
function M:OnFlipWaitOver(data)
    if self.memoryModel:IsForceOverPaused() or nil == self.timerView then
        return
    end
    if data and data.is_hu == true then
        self:StopRoundTimer()
        return
    end

    self:RefreshFlipTimer(data)
    self:RefreshAll()
end

function M:StopRoundTimer()
    self:ClearRoundStartWaitTimer()
    self.isRoundPlaying = false
    self.timerUserId = nil
    if self.timerView then
        self.timerView:Stop()
    end
    -- 本小局行动结束（自摸、终局、强制结束）时一并停掉对局 BGM，等下一小局开始动画播完再重播。
    self:StopGameBgMusic()
    self:RefreshTimeTrans()
    self:RefreshItemButtonState()
end

-- 根据翻牌结果同步倒计时。总剩余时间始终以服务端 end_time 为准，本地不做任何"假设正好流逝
-- 1 秒"的衰减运算：只要协议带了 end_time 就直接整体覆盖，等值覆盖无副作用，因此不需要再判断
-- "end_time 是否变化"。
function M:RefreshFlipTimer(data)
    local currentUserId = self.memoryModel:GetCurrentUserId()
    local isTurnChanged = self.timerUserId ~= nil
        and currentUserId ~= nil
        and tostring(self.timerUserId) ~= tostring(currentUserId)
    -- 组成面子（is_mian_zi）会开启新回合，但下一回合的行动人仍是同一个玩家（next_user_id == user_id），
    -- 光靠"行动人是否变化"判断不出这是新回合，必须和 isTurnChanged 一样按新回合处理，
    -- 否则会把上一回合用剩的加时区当成还没清空，导致新回合的完整时长被错误地并入加时区显示。
    local isNewRound = isTurnChanged or (data and data.is_mian_zi == true)
    local endTime = data and self:NormalizeEndTime(data.end_time)

    if isNewRound then
        -- 新回合开始，加时只属于上一回合，必须清空；从服务端绝对结束时间重新开始。
        self.timerView:ResetForNewRound(endTime)
    else
        if endTime ~= nil then
            self.timerView:SyncEndTime(endTime)
        end
        -- 惩罚恢复加时是精确追加，和上面的 end_time 覆盖互不影响、没有先后依赖。
        local punishAddTime = self:GetPunishAddTime(data, currentUserId)
        if punishAddTime > 0 then
            self.timerView:AddExtraTime(punishAddTime)
        end
    end
    self.timerUserId = currentUserId
end

-- 惩罚恢复加时仅用于更新客户端加时区，实际总剩余时间仍以 end_time 为准。
function M:GetPunishAddTime(data, currentUserId)
    -- punish_add_time 属于本次翻牌结果中的当前行动玩家；只有当前行动未切换时才追加到加时区。
    if data and tostring(data.user_id) == tostring(currentUserId) then
        return math.max(0, tonumber(data.punish_add_time) or 0)
    end
    return 0
end

-- 把协议里的 end_time 统一换算成和 CommonHelper.GetCurrSrvTimePrecise() 同单位（秒）的绝对时间。
-- 后端历史上出现过秒级和毫秒级两种 end_time，这里沿用既有的位数判断方式区分。
function M:NormalizeEndTime(endTime)
    endTime = tonumber(endTime)
    if endTime == nil then
        return nil
    end
    if endTime <= 100000000000 then
        return endTime
    end
    return endTime / 1000
end

function M:TryShowZimo(data)
    if data and data.is_hu == true then
        local playerArea = self:GetPlayerAreaByUserId(data.user_id)
        if playerArea then
            playerArea:ShowZimo()
        end
    end
end

function M:OnItemReveal(data)
    if self.memoryModel:IsForceOverPaused() then
        return
    end
    -- 不再弹 MemoryMahjongItemUse 面板
    --SoundManager.Play("se_event_KD_mg_prop", SoundType.UI)
    if self.timerView then
        -- 道具协议带的 end_time 已经把动画暂停时长补偿进去了。先 Pause 再同步数据：暂停只是不刷新 UI，
        -- end_time / 加时照常覆盖、累加，恢复时按最新数据现算，补偿的暂停时长正好被抵消。
        self.timerView:Pause()
        local endTime = data and self:NormalizeEndTime(data.end_time)
        if endTime ~= nil then
            self.timerView:SyncEndTime(endTime)
        end
        local currentUserId = self.memoryModel:GetCurrentUserId()
        if data and data.user_id and currentUserId and tostring(data.user_id) == tostring(currentUserId) then
            self.timerView:AddExtraTime(5)
        end
        -- 不再弹 MemoryMahjongItemUse 面板（关闭时才广播 memoryMahjongItemUseClosed 恢复倒计时），
        -- 改成自己起一个定时器，按同样的时长（ItemUsePauseDuration）暂停后自动恢复。
        self:ClearItemPauseTimer()
        local timerTable = self.memoryModel:GetTimerTable()
        if timerTable then
            self.itemPauseTimer = timerTable:Append(function()
                self.itemPauseTimer = nil
                if self.timerView then
                    self.timerView:Resume()
                end
            end, ItemUsePauseDuration, 1)
        else
            self.timerView:Resume()
        end
    end
    self:ShowItemUseTips(data)
    self:RefreshAll()
end

-- 翻牌请求发出或被服务端确认后，立即刷新道具按钮的可用状态。
function M:OnFlipRequestStateChanged()
    self:RefreshItemButtonState()
end

-- 清理道具暂停恢复的定时器，避免界面关闭或再次使用道具后旧回调重复触发 Resume。
function M:ClearItemPauseTimer()
    if self.itemPauseTimer then
        self.itemPauseTimer:Stop()
        self.itemPauseTimer = nil
    end
end

-- 道具使用成功时提示使用者名称。
function M:ShowItemUseTips(data)
    local useStr = self.myUserId == data.user_id and i18NStr.act_kakegurui_event_mg_game_prop_effect or i18NStr.act_kakegurui_event_mg_game_prop_effect_rival
    CommonHelper.ShowTips(useStr)
end

function M:ShowTips(useStr)
    self.uiElemsBinder.skillUseGo:SetActive(true)
    self.uiElemsBinder.skillAnimator:Play("Skill_Ru")
    self.uiElemsBinder.skillUseTxt.text = useStr
    local timerTable = self.memoryModel:GetTimerTable()
    timerTable:Append(function()
        self.uiElemsBinder.skillAnimator:Play("Skill_Chu")
    end,1,1)
    timerTable:Append(function()
        self.uiElemsBinder.skillUseGo:SetActive(false)
    end,1.3,1)
end

function M:OnSubRoundEnd(data)
    self:ClearRoundStartWaitTimer()
    self.isRoundPlaying = false
    self.timerUserId = nil
    -- 正常流程里自摸时（StopRoundTimer）已经停过一次，这里再兜一次，保证"小局结束就没有 BGM"这个
    -- 不变式成立（StopGameBgMusic 有 IsPlayActBgMusic 判断，重复调用没有副作用）。
    self:StopGameBgMusic()
    self:RefreshAll()
end

function M:OnGameOver(data)
    self:StopRoundTimer()
end

-- cmd_enter_room 的 memory_game_info 已在进场前写入 Model；界面显示时直接按快照恢复回合和倒计时。
function M:RestoreEnterRoomReconnect()
    local data = self.memoryModel:GetSnapshot()
    if data == nil or self.memoryModel:IsForceOverPaused() then
        self:StopRoundTimer()
        return
    end

    self:ClearRoundStartWaitTimer()
    self:RefreshRoundIndexText(data.round_index, true)
    self.isRoundPlaying = true
    self.timerUserId = self.memoryModel:GetCurrentUserId()
    self:RefreshBaoList(data)
    if self.timerView then
        -- 重连快照没有"目前加时区已经用了多少"这个字段，无法还原 base/add 拆分，和历史行为一致：
        -- 整段剩余时间都算作基础区（加时区清零），只是改成按绝对 end_time 起算，避免两端因
        -- 进入场景先后不同而倒计时不一致；旧版本快照未携带 end_time 时才兼容用 round_duration 兜底。
        self.timerView:ResetForNewRound(self:GetRoundEndTime(data))
    end
    -- 重连回到还在进行中的小局，补播对局 BGM（不重连的话这一小局剩下的时间都会没有 BGM）。
    -- 快照里没有"本小局是否已经自摸结束"的字段，极端情况下（正好在结算阶段重连）可能会提前响，
    -- 但下一小局开始/下一次自摸都会把状态纠正回来。
    self:PlayGameBgMusic()
    self:RefreshAll()
end

return M
