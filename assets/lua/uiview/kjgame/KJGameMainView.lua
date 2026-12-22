local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local KJGameConst = require "UIView/KJGame/KJGameConst"
local M = class(UIViewBase)

-- 这些字段来自 KJGameMainPanel 的实际 binder；playerItemList 固定六个，
-- 其顺序是名次，不能按服务端 players 的原始顺序直接展示。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化 Model、资源加载器和玩家组件。
function M:OnInit()
    ---@type KJGameModel
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type boolean
    self.rewardExpanded = true
    ---@type number|nil
    self.rewardRoundIdx = nil
    ---@type TimerTable
    self.timerTable = TimerTable.new()
    ---@type table
    self.playerItems = {}
    ---@type table<number, PurgatoryPlayer>
    self.playerDataByRank = {}
    -- 淘汰特效按玩家计时，名次变化时更新该玩家对应的界面项。
    self.eliminateEffects = {}
    for i, go in ipairs(self.uiElemsBinder.playerItemList) do
        self.playerItems[i] = CommonHelper.GetUIElemBinder(go)
    end
    local ui = self.uiElemsBinder
    ---@type SimpleListView
    self.handList = SimpleListView.new(ui.handsRoot, ui.cardItem, self.OnInitHandCard, self.OnUpdateHandCard, self)
    ---@type SimpleListView
    self.stageList = SimpleListView.new(ui.stageShowConent, ui.stageItem, nil, self.OnUpdateStage, self)
    ---@type SimpleListView
    self.rewardList = SimpleListView.new(ui.rewardConent, ui.rewardItem, nil, self.OnUpdateReward, self)
end

-- 注册主界面事件。
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.purgatoryGetGame, self.OnGameSnapshot)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnMainReconnect)
    Event.AddSelfListener(self, NetEvt.purgatoryFinalRank, self.OnFinalRank)
    Event.AddSelfListener(self, NetEvt.purgatoryReady, self.OnPurgatoryReady)
    Event.AddSelfListener(self, NetEvt.purgatoryEditDeck, self.RefreshDeck)
    Event.AddSelfListener(self, NetEvt.purgatoryUnlockSlot, self.RefreshUnlockedSlot)
    Event.AddSelfListener(self, NetEvt.purgatoryShopBuy, self.RefreshChips)
    Event.AddSelfListener(self, NetEvt.purgatoryShopRefresh, self.RefreshChips)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_phase_change, self.RefreshGame)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_player_update, self.RefreshPlayersAndReady)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_table_end, self.OnTableResult)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_player_out, self.OnFinalRank)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_game_end, self.OnFinalRank)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.readyBtn, self.OnClickReady)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.arrowBtn, self.OnClickReward)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.shopBtn, self.OnClickShop)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.bagBtn, self.OnClickBag)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.helpBtn, self.OnClickRule)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.coinBg, self.OnClickChips)
    for rank, item in ipairs(self.playerItems) do
        UITools.AddSelfClickHandleSafe(self, item.item, self.OnClickPlayer, rank)
    end
end

-- 场内筹码和活动货币不是同一种道具，不借用活动币说明。
function M:OnClickChips(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.Kj_Game_Chips_Des, pos)
end

-- 固定六个位置按排名查询玩家，复用已有个人资料入口。
---@param rank number
function M:OnClickPlayer(go, rank)
    local player = self.playerDataByRank[rank]
    if player then
        UIHelper.ShowView(UIViewDef.PersonalPopup, player.userId)
    end
end

-- 打开小游戏规则。
function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.KJGameRule)
end

-- 被淘汰或整场结束后打开排名结算。
---@param result PurgatoryFinalRank
function M:OnFinalRank(result)
    if UIHelper.IsViewShow(UIViewDef.KJGameFinalRank) then
        self:Close()
        return
    end
    if self.showingReward then
        return
    end
    -- 离线期间可能同时产生桌奖励和淘汰结果，先按已有流程消费本桌奖励。
    if self.model.pendingTableResult then
        self:ShowPendingResults()
        return
    end
    UIHelper.ShowView(UIViewDef.KJGameFinalRank, result)
    self:Close()
end

-- 本桌结算后显示奖励；淘汰或终局推送可能紧随其后，先等待弹窗关闭。
---@param data MSGPurgatoryTableEnd
function M:OnTableResult(data)
    self:RefreshGame()
end

-- 短断线只恢复当前显示的场次。公共房间已接管时，无需再拉场外快照。
function M:OnMainReconnect()
    local room = GameModules.ModelMgr:GetModel(EModelType.Room)
    if not self.IsShow or not self.model.game or room:IsInGameData() then
        return
    end
    self.model:purgatoryGetGame(self.model.game.gameId, nil, function(game)
        if not self.IsShow then
            return
        end
        -- 断线期间可能换轮，先停止原倒计时和归零后排队的五秒入桌补偿。
        self.timerTable:Stop(self.timeTimer)
        self.timerTable:Stop(self.tableWaitTimer)
        self.timeTimer = nil
        self.tableWaitTimer = nil
        self:StopTimeSliderTween()
        if type(game.self.roomId) == "string" and game.self.roomId ~= "" then
            room:ReqReconnect()
            return
        end
        self:RefreshGame()
        if self.IsShow then
            if not self.tableWaitTimer then
                self.timeTimer = self.timerTable:Append(self.RefreshTime, 1, -1, self)
            end
            self:ReportTableBack()
        end
    end)
end

-- 普通快照通过事件刷新。带回调的快照已由发起者处理，避免重复开界面和上报。
---@param data PurgatoryGameInfo
---@param request KJPurgatoryGameRequest
function M:OnGameSnapshot(data, request)
    if request.onSnapshot then
        return
    end
    -- 正常返场已在 OnShow 按刚结束的轮次上报。补拉快照只更新画面。
    self:RefreshGame()
end

-- 返回游戏页或重连恢复等待状态时，上报刚结束的牌桌轮次。
---@param context purgatoryTableBackReq|nil 从牌桌返回时保存的入桌轮次
function M:ReportTableBack(context)
    local game = self.model.game
    if not game or self.model.finalRank then
        return
    end
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    for _, player in ipairs(game.players) do
        if player.userId == userId and player.eliminated then
            return
        end
    end
    if context then
        if context.gameId == game.gameId and context.roundIdx > 0 then
            self.model:purgatoryTableBack(context.gameId, context.roundIdx)
        end
    elseif game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePlaying
        and (type(game.self.roomId) ~= "string" or game.self.roomId == "") then
        self.model:purgatoryTableBack(game.gameId, game.roundIdx)
    end
end

-- 本桌奖励只展示一次，终局推送排在奖励关闭后处理。
function M:ShowPendingResults()
    if self.showingReward then
        return
    end
    local result = self.model:TakeTableResult()
    if result then
        self.showingReward = true
        UIHelper.ShowView(UIViewDef.KJGameReward, result, function()
            self.showingReward = false
            if self.model.finalRank then
                self:OnFinalRank(self.model.finalRank)
            else
                self:RefreshGame()
            end
        end)
    elseif self.model.finalRank then
        self:OnFinalRank(self.model.finalRank)
    end
end

-- 准备阶段及本人牌桌结束后的等待阶段可编辑牌组。
function M:OnClickBag()
    if UIHelper.IsViewShow(UIViewDef.KJGameShop) then
        return
    end
    if self.model:CanEditGame() then
        UIHelper.ShowView(UIViewDef.KJGameBag)
    end
end

-- 打开麻将商店。
function M:OnClickShop()
    if UIHelper.IsViewShow(UIViewDef.KJGameBag) then
        return
    end
    if self.model:CanEditGame() then
        UIHelper.ShowView(UIViewDef.KJGameShop)
    end
end

-- 移除主界面事件。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 准备阶段展示轮次提示；本次匹配首次入场先展示游戏开始。
function M:PlayEnterEffect()
    local game = self.model.game
    if not self.introPending or not game or game.roundIdx < 1
        or game.phase ~= KJGameConst.PurgatoryPhase.PurgatoryPhasePrepare then
        return
    end
    local round = game.rounds[game.roundIdx]
    if not round then
        return
    end
    self.introPending = false
    local gameId = game.gameId
    if self.showGameStart then
        self.showGameStart = false
        self.uiElemsBinder.gameStartShow:SetActive(true)
        self.timerTable:Append(function()
            self.uiElemsBinder.gameStartShow:SetActive(false)
            if self.IsShow and self.model.game and self.model.game.gameId == gameId then
                self:ShowRoundChangeEffect()
            end
        end, 2, 1)
    else
        self:ShowRoundChangeEffect()
    end
end

-- 根据当前轮次展示准备或淘汰提示，两秒后播放退出动画。
function M:ShowRoundChangeEffect()
    local game = self.model.game
    local round = game.rounds[game.roundIdx]
    if not round then
        return
    end
    local ui = self.uiElemsBinder
    ui.roundChangeText.text = round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundEliminate
        and i18NStr.Kj_Game_Main_Stage_Eliminate or i18NStr.Kj_Game_Main_Stage_Decision
    ui.roundChangeShow:SetActive(true)
    SoundManager.PlayWithPath("purgatory", "se_event_purgatory_pop", SoundType.UI)
    self.timerTable:Append(function()
        ui.roundChangeShowAnimator:Play("RoundChangeShow_Exit", 0, 0)
        self.timerTable:Append(function()
            ui.roundChangeShow:SetActive(false)
        end, GameParam.NormalPopDelayTime, 1)
    end, 2, 1)
end

-- 显示时刷新场次。
---@param fromLoading boolean|nil 是否从首次匹配加载界面进入
---@param tableBackContext purgatoryTableBackReq|nil 从牌桌返回时保存的入桌轮次
function M:OnShow(fromLoading, tableBackContext)
    self.timerTable:StopAll()
    self.uiElemsBinder.gameStartShow:SetActive(false)
    self.uiElemsBinder.roundChangeShow:SetActive(false)
    self.uiElemsBinder.timeFX:SetActive(false)
    self.uiElemsBinder.readyFX:SetActive(false)
    self.introPending = true
    self.showGameStart = fromLoading == true
    self.showingReward = false
    self.tableWaitTimer = nil
    self.timeTimer = nil
    self:RefreshGame()
    self:PlayActBGM()
    -- 结算可能在刷新时同步关闭主界面，不能再给已关闭界面追加定时器。
    if not self.IsShow then
        return
    end
    self:ReportTableBack(tableBackContext)
    if not self.tableWaitTimer then
        self.timeTimer = self.timerTable:Append(self.RefreshTime, 1, -1, self)
    end
end

function M:PlayActBGM()
    local bg_name = "bgm_event_KJ_game"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
        local audio_volume = SoundManager.GetVolume(SoundCtrlType.BgMusic)
        csharp.soundMgr:SetSoundVolume(SoundType.back, 0)
        csharp.Util.DOTweenFloatTo(function(x)
            csharp.soundMgr:SetSoundVolume(SoundType.back, x)
        end,0,audio_volume,1.5)

    end
end

-- 关闭时停止倒计时并清理界面特效。
function M:OnClose()
    self:StopTimeSliderTween()
    self.introPending = false
    self.tableWaitTimer = nil
    self.timeTimer = nil
    self.uiElemsBinder.gameStartShow:SetActive(false)
    self.uiElemsBinder.roundChangeShow:SetActive(false)
    self.uiElemsBinder.timeFX:SetActive(false)
    self.uiElemsBinder.readyFX:SetActive(false)
    self.timerTable:Clear()
    self.eliminateEffects = {}
    for _, item in ipairs(self.playerItems) do
        item.outFlagEff:SetActive(false)
    end
    GameHelper.PlayDefaultBGM()
end

-- 刷新多语言。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if self.model.game then
        self:RefreshReadyButton()
    end
end

-- 完整刷新场次，并处理结算和入场提示。
function M:RefreshGame()
    local game = self.model.game
    if not game then return end
    self:RefreshPlayers()
    self:RefreshChips()
    self:RefreshHandCards(game)
    self:RefreshRound()
    self:ShowPendingResults()
    if self.IsShow then
        self:PlayEnterEffect()
    end
end

-- 刷新筹码数量。
function M:RefreshChips()
    local game = self.model.game
    if not game then return end
    self.uiElemsBinder.coinText.text = tostring(game.self.chips)
end

-- 牌组编辑只影响玩家区域和底部牌槽。
function M:RefreshDeck()
    local game = self.model.game
    if not game then return end
    self:RefreshPlayers()
    self:RefreshHandCards(game)
end

-- 解锁牌槽会消耗筹码，并改变底部牌槽状态。
function M:RefreshUnlockedSlot()
    local game = self.model.game
    if not game then return end
    self:RefreshChips()
    self:RefreshHandCards(game)
end

local function RefreshReadyFlag(item, ready)
    local flag = item.readyFlag.gameObject
    local isReady = ready == true
    if flag.activeSelf ~= isReady then
        flag:SetActive(isReady)
        if isReady then
            local animator = item.readyFlagAnimator
            animator:Play("readyFlag", 0, 0)
            animator:Update(0)
        end
    end
end

-- 准备回包只更新本人标签和按钮。
function M:OnPurgatoryReady()
    local game = self.model.game
    if not game then return end
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    for _, player in ipairs(game.players) do
        if player.userId == userId then
            local item = self.playerItems[player.rank]
            if item then
                RefreshReadyFlag(item, player.ready)
            end
            break
        end
    end
    self:RefreshReadyButton()
end

-- 玩家状态变化时同步准备按钮。
function M:RefreshPlayersAndReady()
    if not self.model.game then return end
    self:RefreshPlayers()
    self:RefreshReadyButton()
end

-- 按名次刷新玩家区域和存活人数，清理已失效的淘汰特效计时。
function M:RefreshPlayers()
    local game = self.model.game
    if not game then return end
    local active = 0
    local byRank = {}
    local willEliminateByUserId = {}
    for _, player in ipairs(game.players) do
        if not player.eliminated then
            active = active + 1
        end
        byRank[player.rank] = player
        if player.willEliminate == true then
            willEliminateByUserId[player.userId] = true
        end
    end
    for userId, effect in pairs(self.eliminateEffects) do
        if not willEliminateByUserId[userId] or effect.gameId ~= game.gameId or effect.roundIdx ~= game.roundIdx then
            self.timerTable:Stop(effect.timer)
            self.eliminateEffects[userId] = nil
        end
    end
    self.uiElemsBinder.curPlayerNum.text = tostring(active)
    self.uiElemsBinder.playerLimitCount.text = tostring(#game.players)
    self.playerDataByRank = byRank
    for rank, item in ipairs(self.playerItems) do
        local player = byRank[rank]
        item.item:SetActive(player ~= nil)
        if player then
            self:RefreshPlayer(item, player)
        else
            item.outFlagEff:SetActive(false)
        end
    end
end

-- 刷新轮次、奖励、倒计时和准备状态。
function M:RefreshRound()
    local game = self.model.game
    if not game then return end
    local ui = self.uiElemsBinder
    if self.rewardRoundIdx ~= game.roundIdx then
        self.rewardRoundIdx = game.roundIdx
        self.rewardExpanded = true
    end
    ui.roundText.text = string.format(i18NStr.Kj_Game_Main_Round_Show, game.roundIdx)
    ui.rewardTitleText.text = string.format(i18NStr.Kj_Game_Main_Reward_Title, game.roundIdx)

    self.stageList:UpdateListData(game.rounds)
    local round = game.rounds and game.rounds[game.roundIdx]
    self:RefreshRoundReward(round)
    self:RefreshTime(true)
    ui.rewardConent.gameObject:SetActive(round ~= nil and self.rewardExpanded and (round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundReal or round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundMjCpu))
    ui.rewardConent2.gameObject:SetActive(round ~= nil and self.rewardExpanded and round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundChipCpu)
    -- 淘汰轮没有准备操作；Playing 和 Loading 阶段也不能请求准备。
    ui.readyBtn:SetActive(game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePrepare and round ~= nil and round.type ~= KJGameConst.PurgatoryRoundType.PurgatoryRoundEliminate)
    self:RefreshReadyButton()
    local hasReward = round ~= nil and round.type ~= KJGameConst.PurgatoryRoundType.PurgatoryRoundEliminate
    ui.arrowBtn:SetActive(hasReward)
    ui.rewardTitleText.gameObject:SetActive(hasReward)
    self:RefreshRewardArrow()
    if game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePlaying then
        ui.topDescText.text = i18NStr.Kj_Game_Main_Round_Tips_5
    elseif round then
        -- 用户确认本版淘汰轮保留前三名，后续由策划调整多语言。
        ui.topDescText.text = i18NStr[KJGameConst.RoundDescriptionKey[round.type]]
    else
        ui.topDescText.text = ""
    end
end

-- 按本人准备状态刷新按钮图片，按钮可见且未准备时播放特效。
function M:RefreshReadyButton()
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local ready = false
    for _, player in ipairs(self.model.game.players) do
        if player.userId == userId then
            ready = player.ready
            break
        end
    end
    local ui = self.uiElemsBinder
    local prefix = ready and "center_cancelbutton_" or "center_readybutton_"
    ui.readyBtnBgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KJGameMain", prefix .. "image")
    ui.readyBtnImg.sprite = LocalizationUtil.GetLanSprite(prefix .. "title", "KJGameMain", self.uiResLoaderCmptCache)
    ui.readyBtnImg:SetNativeSize()
    ui.readyFX:SetActive(self.IsShow == true and ui.readyBtn.activeSelf and not ready)
end

-- 奖励折叠时同步翻转预设箭头。
function M:RefreshRewardArrow()
    self.uiElemsBinder.iconArrow.transform.localEulerAngles = Vector3(0, 0, self.rewardExpanded and 0 or 180)
end

function M:StopTimeSliderTween()
    if self.timeSliderTween then
        self.timeSliderTween:Kill()
        self.timeSliderTween = nil
    end
end

-- 轮次或快照刷新时校准进度，秒级刷新更新数字、最后三秒特效和超时状态。
function M:RefreshTime(resyncSlider)
    local game = self.model.game
    local round = game and game.rounds[game.roundIdx]
    local serverTime = self.model:GetPurgatoryServerTime()
    local show = game and game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePrepare and round and game.phaseEndAt > 0 and serverTime
    local timeSliderFill = self.uiElemsBinder.timeSliderFill
    local timeFX = self.uiElemsBinder.timeFX
    if resyncSlider or not show then
        self:StopTimeSliderTween()
    end
    timeSliderFill.gameObject:SetActive(show ~= nil and show ~= false)
    if show then
        local remain = math.max(0, game.phaseEndAt - serverTime)
        local showTimeFX = remain > 0 and remain <= 3000
        if timeFX.activeSelf ~= showTimeFX then
            timeFX:SetActive(showTimeFX)
            if showTimeFX then
                SoundManager.PlayWithPath("purgatory", "se_event_purgatory_time", SoundType.UI)
            end
        end
        if remain == 0 and round.type ~= KJGameConst.PurgatoryRoundType.PurgatoryRoundEliminate and not self.tableWaitTimer then
            -- 入桌轮归零后等待服务端拉入牌桌，淘汰轮沿用倒计时定时器刷新下一轮。
            self.timerTable:Stop(self.timeTimer)
            self.timeTimer = nil
            self.tableWaitTimer = self.timerTable:Append(function()
                GameModules.ModelMgr:GetModel(EModelType.Room):ReqReconnect()
            end, 5, 1)
        end
        local secondsLeft = remain / 1000
        self.uiElemsBinder.timeText.text = tostring(math.ceil(secondsLeft))
        if round.waitSec > 0 then
            if remain == 0 then
                self:StopTimeSliderTween()
                timeSliderFill.fillAmount = 0
            elseif not self.timeSliderTween then
                local duration = math.min(secondsLeft, round.waitSec)
                local fillAmount = duration / round.waitSec
                timeSliderFill.fillAmount = fillAmount
                local tween = csharp.Util.DOTweenFloatTo(function(value)
                    timeSliderFill.fillAmount = value
                end, fillAmount, 0, duration)
                tween:SetEase(csharp.Ease.Linear)
                tween:SetUpdate(true)
                tween:SetDelay(secondsLeft - duration)
                self.timeSliderTween = tween
            end
        end
    else
        timeFX:SetActive(false)
        self.uiElemsBinder.timeText.text = game and game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePlaying and i18NStr.Kj_Game_Main_Round_Tips_6 or ""
    end
end

-- 注册锁槽点击；itemInfo 会随列表刷新更新当前下标。
function M:OnInitHandCard(itemInfo)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.cardFaceItem, self.OnClickBag)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.emptyGo, self.OnClickBag)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.lockGo, self.OnClickLockedSlot, itemInfo)
end

-- 仅允许依次解锁；确认后再向服务端发送请求。
function M:OnClickLockedSlot(go, itemInfo)
    local game = self.model.game
    if not game then return end
    local slot = itemInfo.data_idx
    if slot ~= game.self.unlockedSlots + 1 then
        CommonHelper.ShowTips(i18NStr.Kj_Game_Main_Tiles_Unlock_Error)
        return
    end
    local cost = itemInfo.data.cost
    if not self.model:CheckBuyChips(cost) then
        return
    end
    UIHelper.ShowView(UIViewDef.KJGamePop, string.format(i18NStr.Kj_Game_Main_Tiles_Unlock_Hint, cost), function()
        if self.model.game ~= game then
            return
        end
        if game.phase ~= KJGameConst.PurgatoryPhase.PurgatoryPhasePrepare and not (game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePlaying and (type(game.self.roomId) ~= "string" or game.self.roomId == "")) then
            return
        end
        if self.model:CheckBuyChips(cost) then
            self.model:purgatoryUnlockSlot(game.gameId, slot)
        end
    end)
end

-- 按牌桌顺序展示牌组，已解锁的空槽和待解锁价格分别展示。
---@param game PurgatoryGameInfo
function M:RefreshHandCards(game)
    local deck = TableUtil.CloneTable(game.self.deck)
    GameHelper.SortHands(deck)
    self.uiElemsBinder.cardsTitleText.text = string.format(i18NStr.Kj_Game_Main_Tiles_Title, #deck, game.self.unlockedSlots)
    local slots = {}
    for i = 1, 13 do
        local locked = i > game.self.unlockedSlots
        local cost
        if locked and i > game.freeSlots then
            cost = game.slotCosts[i - game.freeSlots]
        end
        slots[i] = {tile = deck[i], locked = locked, cost = cost}
    end
    self.handList:UpdateListData(slots)
end

-- 刷新单个牌槽的已装配、空槽或未解锁状态。
function M:OnUpdateHandCard(itemInfo, data)
    local binder = itemInfo.elemsBinder
    binder.cardFaceItem:SetActive(data.tile ~= nil)
    binder.emptyGo:SetActive(not data.locked and data.tile == nil)
    binder.lockGo:SetActive(data.locked)
    binder.selectBg:SetActive(false)
    if data.tile then
        self.model:ShowCardFlag(itemInfo.itemGo, data.tile, self.uiResLoaderCmptCache)
    elseif data.locked then
        binder.lockNum.text = data.cost and tostring(data.cost) or ""
    end
end

-- 根据轮次类型和当前进度刷新图标。
---@param round PurgatoryRound
function M:OnUpdateStage(itemInfo, round, index)
    local prefix = KJGameConst.RoundIcon[round.type]
    local current = self.model.game.roundIdx
    local state = index < current and "past" or (index == current and "light" or "dark")
    itemInfo.elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KJGameMain", prefix .. state)
    itemInfo.elemsBinder.icon:SetNativeSize()
    itemInfo.elemsBinder.curStageFlag:SetActive(index == current)
end

-- 根据服务端配置刷新当前轮次奖励。
---@param round PurgatoryRound|nil
function M:RefreshRoundReward(round)
    local rewards = {}
    self.uiElemsBinder.specialRewardText.text = ""
    if round then
        if round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundReal then
            if type(round.realRankRewards) == "table" then
                rewards = round.realRankRewards
            end
        elseif round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundMjCpu then
            if type(round.mjCpuRewardTiers) == "table" then
                rewards = round.mjCpuRewardTiers
            end
        elseif round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundChipCpu and round.chipCpuPointsPerChip then
            self.uiElemsBinder.specialRewardText.text = string.format(i18NStr.Kj_Game_Main_Reward_Text5, round.chipCpuPointsPerChip)
            --Kj_Game_Main_Reward_Text5
        end
    end
    self.rewardList:UpdateListData(rewards)
end

-- 真人轮显示名次，麻将牌 CPU 轮显示和牌次数及奖励张数。
function M:OnUpdateReward(itemInfo, data, index)
    local binder = itemInfo.elemsBinder
    binder.rewardBg.gameObject:SetActive(index % 2 == 0)
    local isChips = data.chips ~= nil
    binder.rewardText1.text = "x"..tostring(data.tileNum)
    binder.rewardImg1.gameObject:SetActive(true)
    --binder.rewardImg1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KJGameMain", "center_item_reward_icon_mahjong")
    binder.rewardImg2.gameObject:SetActive(isChips)
    if isChips then
        if data.rank <= 3 then
            binder.rankText.text = i18NStr["Kj_Game_Main_Reward_Text"..data.rank]
        else
            binder.rankText.text = data.rank
        end
        binder.rewardText2.text = "x"..tostring(data.chips)
        --binder.rewardImg2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KJGameMain", "center_item_reward_icon_money")
    else
        binder.rankText.text = string.format(i18NStr.Kj_Game_Main_Reward_Text4,data.huCount)
    end
end

-- 展开或收起当前轮次的奖励内容。
function M:OnClickReward()
    self.rewardExpanded = not self.rewardExpanded
    self:RefreshRewardArrow()
    local game = self.model.game
    local round = game.rounds[game.roundIdx]
    if round then
        self.uiElemsBinder.rewardConent.gameObject:SetActive(self.rewardExpanded and (round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundReal or round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundMjCpu))
        self.uiElemsBinder.rewardConent2.gameObject:SetActive(self.rewardExpanded and round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundChipCpu)
    end
end

-- 切换本人准备状态。
function M:OnClickReady()
    local game = self.model.game
    if not game or game.phase ~= KJGameConst.PurgatoryPhase.PurgatoryPhasePrepare then return end
    local round = game.rounds and game.rounds[game.roundIdx]
    if not round or round.type == KJGameConst.PurgatoryRoundType.PurgatoryRoundEliminate then return end
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    for _, player in ipairs(game.players) do
        if player.userId == userId then
            self.model:purgatoryReady(game.gameId, not player.ready)
            return
        end
    end
end

-- 预计淘汰优先展示延时特效，其他玩家按协议的已淘汰状态显示标记。
---@param player PurgatoryPlayer
function M:RefreshEliminateFlag(item, player)
    local willEliminate = player.willEliminate == true
    item.outFlag:SetActive(not willEliminate and player.eliminated == true)
    if not willEliminate then
        item.outFlagEff:SetActive(false)
        return
    end

    local userId = player.userId
    local effect = self.eliminateEffects[userId]
    if not effect then
        local game = self.model.game
        effect = {gameId = game.gameId, roundIdx = game.roundIdx, shown = false}
        self.eliminateEffects[userId] = effect
        effect.timer = self.timerTable:Append(function()
            -- 定时器可以被复用，执行后不再保存它；界面项以玩家当前名次为准。
            effect.timer = nil
            if self.IsShow and self.eliminateEffects[userId] == effect then
                effect.shown = true
                effect.item.outFlagEff:SetActive(true)
            end
        end, 3, 1)
    end
    effect.item = item
    item.outFlagEff:SetActive(effect.shown)
end

-- 刷新单个排名位置的玩家信息。
---@param player PurgatoryPlayer
function M:RefreshPlayer(item, player)
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local isSelf = player.userId == userId
    item.curSelectFlag:SetActive(isSelf)
    item.playerName.text = player.nickname
    item.stickText.text = tostring(math.max(0, player.points))
    item.mahjongNumText.text = tostring(player.deckNum)
    item.championText.text = tostring(player.crowns)
    RefreshReadyFlag(item, player.ready)
    if player.headId and player.headId > 0 then
        item.playerHead.sprite = UIHelper.LoadCustomHead(player.headId, player.roleId, player.skinId, player.model, self.uiResLoaderCmptCache)
    else
        item.playerHead.sprite = UIHelper.LoadHeadSimple(player.roleId, player.skinId, player.model, self.uiResLoaderCmptCache)
    end
    local health = self.model:GetPlayerHealth(player)
    self:RefreshEliminateFlag(item, player)
    local isOffline = player.isOnline == false
    if isSelf then
        -- 重连快照里的本人在线状态可能仍是旧值。
        isOffline = not csharp.networkMgr:IsConnected()
    end
    item.offlineBg:SetActive(isOffline and not health.eliminated)

    -- 血条颜色和比例沿用点数计算。
    for color, image in pairs({green = item.fillGreen, orange = item.fillOrange, red = item.fillRed}) do
        local visible = health.fill ~= nil and health.color == color
        image.gameObject:SetActive(visible)
        if visible then
            image.fillAmount = health.fill
        end
    end
end

return M
