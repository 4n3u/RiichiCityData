local Const = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongConst"
local MemoryMahjongCard = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongCard"

local M = class()

function M:ctor(model)
    ---@type MemoryMahjongModel
    self.model = model
    -- 牌桌 6x6 区域的牌实例，key 是 cell。
    ---@type MemoryMahjongCard[]
    self.cards = {}
    -- 当前行动已经翻开的牌，保存 cell/card/faceUp；收牌和失败翻回都依赖它。
    self.currentFlips = {}
    -- 当前行动玩家，用来发现换人时是否需要先清理上一玩家残留翻牌。
    self.currentActionUserId = nil
    -- 双方收牌区已放入的牌数量，用于计算下一张收牌位置。
    self.myCollectCount = 0
    self.oppCollectCount = 0
    -- 当前仅发光预选但尚未确认翻开的牌。
    self.selectedCard = nil
    -- 正在等待服务端确认的翻牌格子。请求在途期间不允许再次选择，避免连点。
    self.pendingRequestCell = nil
    -- 真实宝牌快速查询表，明牌宝牌会显示通用扫光。
    self.baoMap = {}
    -- 失败组合延迟翻回的定时器；跨小局重置时需要单独停掉，避免旧回调影响新牌桌。
    self.dropFlipBackTimer = nil
    -- 强制结束后不再执行牌桌动画结束回调，避免暂停期间继续收牌或翻回。
    self.isForceOverPaused = false
end

function M:Init()
    self.pointerClickHandler = function(eventHandler, eventData)
        self:OnPointerClick(eventHandler, eventData)
    end
    self.pointerDownHandler = function(eventHandler, eventData)
        self:OnPointerDown(eventHandler, eventData)
    end
    csharp.EventHandlerComp.s_onPointerClick = self.pointerClickHandler
    csharp.EventHandlerComp.s_onPointerDown = self.pointerDownHandler

    self.boardRoot = csharp.GameObject.Find(Const.Board.RootPath).transform
    self.myCollectRoot = csharp.GameObject.Find(Const.SelfCollect.RootPath).transform
    self.oppCollectRoot = csharp.GameObject.Find(Const.OppCollect.RootPath).transform
    self:InitCardTemplate()
    self:InitCollectLayout()
    self:BuildBoard()
end

-- 优先使用场景里调好碰撞体的 MjTile 模板，避免资源 prefab 的 Collider 过大导致点到相邻牌。
function M:InitCardTemplate()
    local templateTrans = self.boardRoot and self.boardRoot:Find("MjTile")
    if templateTrans then
        self.cardTemplate = templateTrans.gameObject
        self.cardTemplate:SetActive(false)
        self.isSceneCardTemplate = true
        return
    end

    self.cardTemplate = GameModules.ResMgr:LoadPrefab(EResType.Room, "MjTile")
    self.isSceneCardTemplate = false
end

-- 读取场景中手牌/对手收牌区的 MjTile 模板位置，避免 Lua 常量和场景实际摆位不一致。
function M:InitCollectLayout()
    self.myCollectStartPos = Const.SelfCollect.StartPos
    self.oppCollectStartPos = Const.OppCollect.StartPos

    local myTemplateTrans = self.myCollectRoot and self.myCollectRoot:Find("MjTile")
    if myTemplateTrans then
        self.myCollectStartPos = myTemplateTrans.localPosition
        myTemplateTrans.gameObject:SetActive(false)
    end

    local oppTemplateTrans = self.oppCollectRoot and self.oppCollectRoot:Find("MjTile")
    if oppTemplateTrans then
        self.oppCollectStartPos = oppTemplateTrans.localPosition
        oppTemplateTrans.gameObject:SetActive(false)
    end
end

-- 计算我方收牌区第 index 张牌的位置，第一张以场景模板为准。
function M:GetSelfCollectPos(index)
    local startPos = self.myCollectStartPos or Const.SelfCollect.StartPos
    return Vector3.New(startPos.x + (index - 1) * Const.SelfCollect.XGap, startPos.y, startPos.z)
end

-- 计算对方收牌区第 index 张牌的位置，第一张以场景模板为准。
function M:GetOppCollectPos(index)
    local startPos = self.oppCollectStartPos or Const.OppCollect.StartPos
    return Vector3.New(startPos.x + (index - 1) * Const.OppCollect.XGap, startPos.y, startPos.z)
end

function M:BuildBoard()
    self:Clear()
    for cell = 0, 35 do
        local go = FunctionUtil.newObject(self.cardTemplate, self.boardRoot)
        go:SetActive(true)
        go.transform.parent = self.boardRoot
        go.transform.localPosition = Const.GetBoardPos(cell)
        go.transform.localRotation = Quaternion.Euler(0, 0, 0)
        go.transform.localScale = Vector3.New(1, 1, 1)

        local card = MemoryMahjongCard.new(go, cell, self, self.OnClickCard)
        card:SetBaoMap(self.baoMap)
        card:SetTableView()
        card:SetBack()
        self.cards[cell] = card
    end
end

function M:Clear()
    self:StopDropFlipBackTimer()
    for _, card in pairs(self.cards or {}) do
        local go = card.go
        card:Release()
        if go then
            FunctionUtil.destroy(go)
        end
    end
    self.cards = {}
    self.currentFlips = {}
    self.currentActionUserId = nil
    self.myCollectCount = 0
    self.oppCollectCount = 0
    self.selectedCard = nil
    self.pendingRequestCell = nil
end

-- 同步当前小局真实宝牌列表到所有场景牌，明牌宝牌会显示通用扫光。
function M:SetBaoList(baoList)
    self.baoMap = {}
    for _, flag in ipairs(baoList or {}) do
        if flag and flag ~= 0 then
            self.baoMap[flag & 0xFF] = true
        end
    end

    for _, card in pairs(self.cards or {}) do
        card:SetBaoMap(self.baoMap)
    end
end

function M:Rebuild(snapshot)
    self.isForceOverPaused = false
    if next(self.cards) == nil then
        self:BuildBoard()
    else
        self:ResetBoard()
    end
    self:SetBaoList(self.model and self.model:GetBaoList() or {})

    for _, tile in ipairs(snapshot and (snapshot.face_up_tiles or snapshot.tiles) or {}) do
        local card = self.cards[tile.cell]
        if card then
            if tile.state == Const.CardState.Collected then
                card:SetCollected(true)
            elseif tile.face_up or tile.state == Const.CardState.FaceUp then
                card:SetFace(tile.card)
            else
                card:SetBack()
            end
        end
    end
    self:RestoreCurrentFlips(snapshot)
    self:RestoreCollectedCards(snapshot)
end

-- 重连恢复本回合尚未结算的翻牌：player_open_cells 是行动玩家本回合已确认翻开、
-- 但服务端还没用 action_done/is_mian_zi/is_hu 结算的格子列表。
-- 收牌（CollectCardsByMeld）和失败翻回（BuildActionDoneDropList）都靠 currentFlips 按 cell 匹配，
-- 不恢复的话重连后会因为找不到已翻开的格子而漏收、漏翻。
function M:RestoreCurrentFlips(snapshot)
    local openCells = snapshot and snapshot.player_open_cells
    if openCells == nil or type(openCells) == "userdata" or #openCells <= 0 then
        return
    end

    self.currentActionUserId = snapshot.action_user_id
    for _, cell in ipairs(openCells) do
        local card = self.cards[cell]
        local tile = self.model and self.model:GetTile(cell)
        if card and tile then
            -- player_open_cells 里的格子当前一定是翻开状态展示给玩家的，不论 grid.FaceUp 是 true 还是 false
            -- 都要显示正面：本回合新翻、尚未判定是否永久保留的陪跑牌 FaceUp 是 false，
            -- 上面的 tile 状态循环会把它渲染成背面，这里需要强制纠正为正面。
            card:SetFace(tile.card)
            card:PlayFloatUp()
            -- grid.FaceUp 是服务端权威的"这张牌是否已确定永久保留"标记，不能用"是否本轮第一个选的格子"代替：
            -- 本轮首翻牌一定为 true；但陪跑牌如果刚好选中了此前已经永久明牌的格子
            -- （其他回合的首翻牌，或道具翻开的牌），即使不是本轮首翻，FaceUp 也会是 true，
            -- 失败时同样不能翻回背面，只有 FaceUp 才能正确覆盖这个情况。
            table.insert(self.currentFlips, {
                cell = cell,
                card = tile.card,
                faceUp = tile.face_up == true,
            })
        end
    end
end

-- 重连快照中已收走的牌只有 grid.Taken 和玩家 ming_cards，需按牌值匹配后放回双方收牌区。
function M:RestoreCollectedCards(snapshot)
    local usedCellMap = {}
    local tiles = snapshot and (snapshot.face_up_tiles or snapshot.tiles) or {}
    for _, player in ipairs(snapshot and snapshot.players or {}) do
        local mingCards =  player.ming_cards
        if player.ming_cards == nil or type(player.ming_cards) == "userdata" then
            mingCards = {}
        end
        local isMe = self.model and self.model:IsMe(player.user_id)
        local root = isMe and self.myCollectRoot or self.oppCollectRoot
        for _, flag in ipairs(mingCards) do
            for _, tile in ipairs(tiles) do
                if not usedCellMap[tile.cell]
                    and tile.state == Const.CardState.Collected
                    and tile.card == flag then
                    local card = self.cards[tile.cell]
                    if card then
                        usedCellMap[tile.cell] = true
                        card.go:SetActive(true)
                        -- 重连恢复必须与正常收牌保持相同顺序：先写入牌面但不改朝向，
                        -- 再切换到收牌区。收牌区使用 0° 朝向，不能调用会旋转到 180° 的 SetFace。
                        card:SetFace(tile.card, false)
                        if isMe then
                            self.myCollectCount = self.myCollectCount + 1
                            -- 复用正常收牌的变换重置，避免重连时遗留牌桌旋转、缩放或 Tween。
                            card:PlayMoveTo(root, self:GetSelfCollectPos(self.myCollectCount))
                            card:SetCollectView(true)
                        else
                            self.oppCollectCount = self.oppCollectCount + 1
                            -- 复用正常收牌的变换重置，避免重连时遗留牌桌旋转、缩放或 Tween。
                            card:PlayMoveTo(root, self:GetOppCollectPos(self.oppCollectCount))
                            card:SetCollectView(false)
                        end
                    end
                    break
                end
            end
        end
    end
end

-- 服务端在 players 里下发双方全量副露（ming_cards_detail，带格子索引），内容是本条消息处理之前的收牌状态。
-- 本地收牌数比服务端少说明漏收了（典型场景：重连时对方刚凑成面子、客户端没收到协议），
-- 此时无动画地按服务端列表重排该玩家的收牌区，并且必须在本条消息自己的收牌流程之前调用。
function M:SyncCollectedByServer(players)
    if players == nil or type(players) == "userdata" then
        return
    end
    for _, player in ipairs(players) do
        local detail = player.ming_cards_detail
        if detail ~= nil and type(detail) ~= "userdata" then
            local isMe = self.model and self.model:IsMe(player.user_id)
            local localCount = isMe and self.myCollectCount or self.oppCollectCount
            if localCount < #detail then
                local root = isMe and self.myCollectRoot or self.oppCollectRoot
                for index, info in ipairs(detail) do
                    local card = self.cards[info.cell]
                    if card then
                        if self.selectedCard == card then
                            self:ClearSelectedCard()
                        end
                        card.go:SetActive(true)
                        card:SetFace(info.card, false)
                        local pos = isMe and self:GetSelfCollectPos(index) or self:GetOppCollectPos(index)
                        card:PlayMoveTo(root, pos)
                        card:SetCollectView(isMe)
                    end
                end
                if isMe then
                    self.myCollectCount = #detail
                else
                    self.oppCollectCount = #detail
                end
            end
        end
    end
end

function M:ResetBoard()
    self:StopDropFlipBackTimer()
    self.currentFlips = {}
    self.currentActionUserId = nil
    self.myCollectCount = 0
    self.oppCollectCount = 0
    self.pendingRequestCell = nil
    self.isForceOverPaused = false
    for cell, card in pairs(self.cards or {}) do
        card.go:SetActive(true)
        card.go.transform.parent = self.boardRoot
        card.go.transform.localPosition = Const.GetBoardPos(cell)
        card.go.transform.localRotation = Quaternion.Euler(0, 0, 0)
        card.go.transform.localScale = Vector3.New(1, 1, 1)
        card:ResetSelectState()
        card:SetBaoMap(self.baoMap)
        card:SetTouchable(true)
        card:SetTableView()
        card:SetBack()
    end
end

-- 清理当前预选牌的发光状态。
function M:ClearSelectedCard()
    if self.selectedCard then
        self.selectedCard:SetSelected(false)
        self.selectedCard = nil
    end
end

-- 强制结束时停止尚未触发的延迟翻回，清掉预选和请求锁；已开始的展示动画不再驱动新的牌桌操作。
function M:PauseForForceOver()
    self.isForceOverPaused = true
    self:StopDropFlipBackTimer()
    self:ClearSelectedCard()
    self.pendingRequestCell = nil
end

function M:OnClickCard(go, cell)
    if not self.model or self.pendingRequestCell ~= nil or not self.model:CanFlipCell(cell) then
        return
    end

    local card = self.cards[cell]
    if not card then
        return
    end
    if card.isFloating then
        -- 已由服务端确认翻开并提起的牌属于本回合已选状态，重复点击不应再次发送翻牌请求。
        -- 否则服务端可能不再回包，pendingRequestCell 会一直占用并导致后续翻牌无法操作。
        return
    end

    if self.selectedCard == card then
        -- 客户端只保留发光预选。再次点击后等待服务端确认，不预翻牌、不上浮、不改牌面状态。
        self:ClearSelectedCard()
        self.pendingRequestCell = cell
        self.model:BeginFlipRequest(cell)
        self.model:ReqMemoryFlip(cell)
        return
    end

    self:ClearSelectedCard()
    card:SetSelected(true)
    self.selectedCard = card
    SoundManager.Play("se_event_KD_mg_choose", SoundType.UI)
end

function M:OnPointerClick(eventHandler, eventData)
    if self.pointerDownHandled then
        self.pointerDownHandled = false
        return
    end
    local card = eventHandler and eventHandler.luaTable
    if card and card.clickOwner == self and card.OnClick then
        card:OnClick()
    end
end

function M:OnPointerDown(eventHandler, eventData)
    local card = eventHandler and eventHandler.luaTable
    if card and card.clickOwner == self and card.OnClick then
        self.pointerDownHandled = true
        card:OnClick()
    end
end

function M:OnFlipResult(data)
    if self.isForceOverPaused then
        return
    end

    -- 先校正双方收牌区，再走下面本条消息自己的收牌/翻回流程。
    self:SyncCollectedByServer(data.players)

    -- 防僵局：action_done 时服务端可能随机永久公开 1 张盖牌（force_open），跟玩家本次翻的牌
    -- 是两码事。如果玩家这回合已经翻了牌（currentFlips 非空），要等这些牌翻回/落地的动画
    -- 播完了再翻开它，避免和玩家自己那组牌的失败动画同时播、混在一起；如果玩家这回合完全
    -- 没翻牌（比如整轮超时），currentFlips 本来就是空的，就不用等，直接翻开。这个时机通过
    -- 把 revealForceOpen 作为 onComplete 传给下面 DropCurrentFlipsOnActionDone 来实现——
    -- 那边内部如果发现没有牌要翻回，会直接同步调用 onComplete，等价于立即翻开。
    local forceOpen = data.force_open
    if forceOpen ~= nil and type(forceOpen) == "userdata" then
        forceOpen = nil
    end
    local revealForceOpen = function()
        if forceOpen == nil then
            return
        end
        local forceCard = self.cards[forceOpen.cell]
        if forceCard and forceCard.state == Const.CardState.Back then
            -- 目前不需要音效；如果以后要加，这里补一句 SoundManager.Play("音效名", SoundType.xxx)。
            forceCard:PlayFlip(forceOpen.card)
        end
    end

    local cell = data.cell
    local card = self.cards[cell]
    if self.pendingRequestCell == cell then
        self.pendingRequestCell = nil
    end
    local isActionChanged = self.currentActionUserId ~= nil
        and data.user_id ~= nil
        and tostring(self.currentActionUserId) ~= tostring(data.user_id)
    if isActionChanged then
        -- 新玩家已经开始翻牌时，先清理上一名玩家未完成行动留下的牌。
        -- 回合切换后，上一回合仅发光预选但未确认的牌也必须立即取消选中。
        self:ClearSelectedCard()
        self:DropCurrentFlipsOnActionDone()
        self.currentActionUserId = data.user_id
    end

    if not card then
        if data.action_done then
            -- action_done 可能不携带上一回合预选牌的 cell，仍要清掉发光效果。
            self:ClearSelectedCard()
            self.pendingRequestCell = nil
            self:DropCurrentFlipsOnActionDone(revealForceOpen)
            self.currentActionUserId = data.next_user_id
            Event.Brocast(InternalEvt.memoryMahjongOverTimeChangePlayer)
        end
        return
    end

    if self.selectedCard == card then
        self:ClearSelectedCard()
    elseif self.model and not self.model:IsMe(data.user_id) then
        self:ClearSelectedCard()
    end

    if self.currentActionUserId ~= data.user_id then
        self.currentActionUserId = data.user_id
    end

    -- currentFlips 是服务端已确认的本回合翻牌状态，不是动画完成列表。
    -- 必须在启动动画前登记，避免翻牌动画尚未结束就收到 action_done 或换人时，
    -- 回收逻辑找不到该牌而漏翻回、漏落下。
    local flipEntry = {
        cell = cell,
        card = data.card,
        faceUp = data.face_up == true or data.flip_count == 1,
    }
    table.insert(self.currentFlips, flipEntry)

    local playDone = function()
        if self.isForceOverPaused then
            return
        end
        if data.is_hu then
            -- 凑成雀头时，把当前翻出的两张雀头牌收进玩家手牌区。
            self:CollectCardsByMeld(data.user_id, data.meld)
            self.currentFlips = {}
            self.currentActionUserId = data.next_user_id
        elseif data.is_mian_zi then
            self:CollectCardsByMeld(data.user_id, data.meld)
            self.currentFlips = {}
            self.currentActionUserId = data.next_user_id
        elseif data.action_done then
            -- 行动结束但未成面子时按失败规则处理；未翻满三张多为超时，立即翻回，避免残留到下一回合。
            SoundManager.Play("se_event_KD_mg_error_spare", SoundType.UI)
            self:DropCurrentFlipsOnActionDone(revealForceOpen)
            self.currentActionUserId = data.next_user_id
        end
    end

    if card.state == Const.CardState.FaceUp then
        card:PlayFloatUp(playDone)
    else
        -- 翻转期间如果这次翻牌已经被 action_done（比如最后一秒超时）清掉，翻完就不能再浮起来：
        -- 落下逻辑在翻转中途执行时，牌既不是 FaceUp 也没有 isFloating，会漏掉落下，
        -- 而这里翻完后再浮起就没有任何逻辑把它放下了。currentFlips 被清空（action_done、Rebuild、
        -- ResetBoard）后这一项就不在列表里，作废的翻牌只保持翻开平放。
        card:PlayFlip(data.card, function()
            for _, entry in ipairs(self.currentFlips) do
                if entry == flipEntry then
                    card:PlayFloatUp(playDone)
                    return
                end
            end
        end)
    end
end

-- onComplete 是这一批翻回/落地动画全部播完之后的回调（比如"防僵局强开"要等这里播完才翻开）；
-- 如果这回合本来就没有牌需要翻回，会在下面直接同步调用，等价于立即触发。
function M:DropCurrentFlipsOnActionDone(onComplete)
    local dropList = self:BuildActionDoneDropList()
    -- 回合已结束，不论本回合是否存在已确认翻牌，都解除本地请求锁。
    self.pendingRequestCell = nil
    if #dropList <= 0 then
        if onComplete then
            onComplete()
        end
        return
    end

    local needImmediateDrop = #dropList < 3
    self:DelayDropAndFlipBackUnkeptCards(needImmediateDrop, dropList, onComplete)
    self.currentFlips = {}
end

function M:BuildActionDoneDropList()
    local dropList = {}
    for _, flipInfo in ipairs(self.currentFlips) do
        table.insert(dropList, {
            cell = flipInfo.cell,
            needFlipBack = not flipInfo.faceUp,
        })
    end

    return dropList
end

function M:DelayDropAndFlipBackUnkeptCards(immediate, dropList, onComplete)
    dropList = dropList or self:BuildActionDoneDropList()

    if immediate then
        self:DropAndFlipBackCards(dropList, onComplete)
        return
    end

    local timerTable = self.model and self.model:GetTimerTable()
    if timerTable then
        self:StopDropFlipBackTimer()
        self.dropFlipBackTimer = timerTable:Append(function()
            self.dropFlipBackTimer = nil
            self:DropAndFlipBackCards(dropList, onComplete)
        end, 1, 1)
    else
        self:DropAndFlipBackCards(dropList, onComplete)
    end
end

function M:StopDropFlipBackTimer()
    if self.dropFlipBackTimer then
        self.dropFlipBackTimer:Stop()
        self.dropFlipBackTimer = nil
    end
end

-- 兼容旧调用：只翻回指定牌，不处理悬浮状态。
function M:FlipBackCards(cells)
    for _, cell in ipairs(cells or {}) do
        local card = self.cards[cell]
        if card and card.state == Const.CardState.FaceUp then
            card:PlayFlipBack()
        end
    end
end

-- 判定失败后，保留的明牌只落下，需要盖回去的牌翻回并落下。
-- onComplete 会等这一批里实际播了动画的牌全部回调完才触发；如果一张都没有实际要播动画的牌，
-- 直接同步调用 onComplete（比如所有牌都已经不是浮起状态，理论上不太会发生，但防御一下）。
function M:DropAndFlipBackCards(flipInfos, onComplete)
    local pendingCards = {}
    for _, flipInfo in ipairs(flipInfos or {}) do
        local card = self.cards[flipInfo.cell]
        if card and flipInfo.needFlipBack then
            table.insert(pendingCards, { card = card, needFlipBack = true })
        elseif card and card.state == Const.CardState.FaceUp then
            table.insert(pendingCards, { card = card, needFlipBack = false })
        end
    end

    if #pendingCards <= 0 then
        if onComplete then
            onComplete()
        end
        return
    end

    local pendingCount = #pendingCards
    local onOneDone = function()
        pendingCount = pendingCount - 1
        if pendingCount > 0 then
            return
        end
        if onComplete then
            onComplete()
        end
    end

    for _, entry in ipairs(pendingCards) do
        if entry.needFlipBack then
            -- 行动结束可能早于翻牌动画切换状态，此时 state 仍为 Back。
            -- 强制盖回会先终止未完成的翻转/上浮动画，避免极限倒计时下牌面停在翻开悬浮状态。
            entry.card:PlayFlipBackAndDrop(onOneDone)
        else
            -- 已确认保留的明牌不盖回，只在已经上浮时落回原位。
            entry.card:PlayDropDown(onOneDone)
        end
    end
end

function M:FlipBackUnkeptCards()
    for _, flipInfo in ipairs(self.currentFlips) do
        if not flipInfo.faceUp then
            local card = self.cards[flipInfo.cell]
            if card and card.state == Const.CardState.FaceUp then
                card:PlayFlipBack()
            end
        end
    end
end

function M:CollectCards(userId, cells)
    local isMe = self.model and self.model:IsMe(userId)
    local root = isMe and self.myCollectRoot or self.oppCollectRoot
    local collectCells = cells
    if collectCells == nil then
        collectCells = {}
        for _, flipInfo in ipairs(self.currentFlips) do
            table.insert(collectCells, flipInfo.cell)
        end
    end

    -- 收牌前按本回合翻牌缓存再强制刷新一次牌面，避免之前的翻回/隐藏贴图回调导致收牌区出现白面。
    local collectCardMap = {}
    for _, flipInfo in ipairs(self.currentFlips or {}) do
        if flipInfo.cell ~= nil and flipInfo.card ~= nil and flipInfo.card ~= 0 then
            collectCardMap[flipInfo.cell] = flipInfo.card
        end
    end

    for _, cell in ipairs(collectCells) do
        local card = self.cards[cell]
        if card then
            if collectCardMap[cell] ~= nil then
                card:SetFace(collectCardMap[cell], false)
            end
            if isMe then
                self.myCollectCount = self.myCollectCount + 1
                card:PlayMoveTo(root, self:GetSelfCollectPos(self.myCollectCount))
                card:SetCollectView(true)
            else
                self.oppCollectCount = self.oppCollectCount + 1
                card:PlayMoveTo(root, self:GetOppCollectPos(self.oppCollectCount))
                card:SetCollectView(false)
            end
        end
    end
end

-- 根据服务端下发的 meld 牌值匹配本回合已翻开的格子，再移动到玩家收牌区。
function M:CollectCardsByMeld(userId, meld)
    if meld == nil or #meld <= 0 then
        return
    end

    local collectCells = {}
    local usedFlipIdxMap = {}

    -- meld 只给牌值，不给 cell；这里按牌值逐个匹配 currentFlips，重复牌用 usedFlipIdxMap 防止复用同一格。
    for _, meldCard in ipairs(meld or {}) do
        for flipIdx, flipInfo in ipairs(self.currentFlips or {}) do
            if not usedFlipIdxMap[flipIdx] and flipInfo.card == meldCard then
                usedFlipIdxMap[flipIdx] = true
                table.insert(collectCells, flipInfo.cell)
                break
            end
        end
    end

    if #collectCells <= 0 then
        logError("MemoryMahjongTable CollectCardsByMeld cells empty userId:%s meld:%s", tostring(userId), TableUtil.ToString(meld))
        return
    end

    self:GatherThenCollect(userId, collectCells)
end

-- 面子/雀头成功时复用牌桌"碰牌"同款音效和摆放手感：牌先瞬间摆到收牌区末尾再往外偏移一点的
-- "入口"位置（已经按最终的相对间距排好，即已经并列成一排），再统一滑入实际收牌槽位——
-- 而不是从棋盘上分散的原始格子各自飞向中点汇合。cells 数量不固定（面子 3 张/雀头 2 张），
-- 两种情况共用同一套逻辑。
function M:GatherThenCollect(userId, cells)
    local isMe = self.model and self.model:IsMe(userId)
    local root = isMe and self.myCollectRoot or self.oppCollectRoot
    -- 用收牌前的计数算目标槽位，和 CollectCards 最终会分配到的槽位保持一致；
    -- CollectCards 自己再去真正递增 myCollectCount/oppCollectCount。
    local baseCount = isMe and self.myCollectCount or self.oppCollectCount
    local function GetFinalPos(index)
        if isMe then
            return self:GetSelfCollectPos(index)
        end
        return self:GetOppCollectPos(index)
    end

    -- 收牌前按本回合翻牌缓存刷新一次牌面，避免之前的翻回/隐藏贴图回调导致"入口"位置出现白面。
    local collectCardMap = {}
    for _, flipInfo in ipairs(self.currentFlips or {}) do
        if flipInfo.cell ~= nil and flipInfo.card ~= nil and flipInfo.card ~= 0 then
            collectCardMap[flipInfo.cell] = flipInfo.card
        end
    end

    local cardsToGather = {}
    for _, cell in ipairs(cells) do
        local card = self.cards[cell]
        if card then
            table.insert(cardsToGather, { cell = cell, card = card })
        end
    end

    if #cardsToGather <= 0 then
        self:CollectCards(userId, cells)
        return
    end

    -- 第一步：瞬间摆到"入口"——收牌区末尾往外偏移 Const.Anim.CollectEntranceOffsetX，
    -- 相对间距和最终槽位一致，看起来已经是排好的一排。这里必须提前调用 SetCollectView，
    -- 不能等最后 CollectCards 才调用：SetCollectView 内部 GameHelper.ChangeToLockView 会把
    -- 自己一侧的牌切到 EMjLayer.LockMjTile 层，只有切了这个层 LockCamera（自己手牌专用的
    -- 锁定视角相机）才会渲染这张牌——不切的话，整段"入口摆放+滑入"动画期间牌用的还是棋盘
    -- 那层，LockCamera 根本看不到，表现上就是"自己这侧完全没有动效"；同时 UpdateCardNode
    -- 也会切换到收牌区对应的材质（阴影/贴图和棋盘上不一样），不提前切会导致阴影和正常
    -- 手牌不一致。对方一侧不受 LockCamera 影响，之前才会看起来"有动效"。
    for idx, entry in ipairs(cardsToGather) do
        if collectCardMap[entry.cell] ~= nil then
            entry.card:SetFace(collectCardMap[entry.cell], false)
        end
        local finalPos = GetFinalPos(baseCount + idx)
        local stagePos = Vector3.New(finalPos.x + Const.Anim.CollectEntranceOffsetX, finalPos.y, finalPos.z)
        entry.card:PlayMoveTo(root, stagePos)
        entry.card:SetCollectView(isMe)
    end

    -- 第二步：统一从"入口"滑入各自实际的收牌槽位，模拟牌桌"碰"过来的效果。
    -- 先统计好总数再启动动画，避免 DOTween 极端情况下同步回调导致计数错乱。
    -- 音效放在滑入动画全部播完之后再响，不在动画一开始就响（之前太靠前）。
    local pendingCount = #cardsToGather
    local onSlideDone = function()
        pendingCount = pendingCount - 1
        if pendingCount > 0 then
            return
        end
        if self.isForceOverPaused then
            return
        end
        SoundManager.Play(EnumDefine.SoundName.GameChiPengGang, SoundType.GameAct)
        self:CollectCards(userId, cells)
    end

    for idx, entry in ipairs(cardsToGather) do
        local finalPos = GetFinalPos(baseCount + idx)
        entry.card:PlayGatherTo(finalPos, Const.Anim.MoveTime, onSlideDone)
    end
end

function M:RevealHintTiles(tiles, keepSeconds, cb)
    for _, tile in ipairs(tiles or {}) do
        local card = self.cards[tile.cell]
        if card and card.state == Const.CardState.Back then
            card:SetBaoMap(self.baoMap)
            card:PlayFlip(tile.card)
        end
    end
    if cb then
        cb()
    end
end

function M:Release()
    self:StopDropFlipBackTimer()
    if csharp.EventHandlerComp.s_onPointerClick == self.pointerClickHandler then
        csharp.EventHandlerComp.s_onPointerClick = nil
    end
    if csharp.EventHandlerComp.s_onPointerDown == self.pointerDownHandler then
        csharp.EventHandlerComp.s_onPointerDown = nil
    end
    self.pointerClickHandler = nil
    self.pointerDownHandler = nil
    self.pointerDownHandled = nil
    self:ClearSelectedCard()
    self:Clear()
    if self.cardTemplate and self.isSceneCardTemplate then
        self.cardTemplate:SetActive(false)
    end
    self.cardTemplate = nil
    self.isSceneCardTemplate = nil
    self.myCollectStartPos = nil
    self.oppCollectStartPos = nil
    self.pendingRequestCell = nil
    self.baoMap = nil
    self.isForceOverPaused = nil
    self.model = nil
end

function M:GetPlayer()
    return {
        GetIsRealLiZhi = function()
            return false
        end
    }
end

function M:UpdateScore()
end

return M
