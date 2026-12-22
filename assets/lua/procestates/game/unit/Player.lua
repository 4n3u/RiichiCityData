--[[
    玩家
]]
local Card            = require "ProceStates/Game/Unit/Card"
local GameParam       = GameParam
local EPlayerState    = EPlayerState
local EMjTileNode     = EMjTileNode
local EMjActionType   = EMjActionType
local EMjZhenTingType = EMjZhenTingType
local cache_vec3      = Vector3.New(0,0, 0)
local DOTween         = csharp.DOTween
local TimerTable      = require "Common/TimerTable"
local GameHelper      = GameHelper
local PurgatoryTableHelper = require "ProceStates/Game/PurgatoryTableHelper"

---@class Player
local M               = class()


local function SetParent(trans, parentTrans, resetPos)
    trans.parent = parentTrans
    if resetPos then
        trans.localPosition = Vector3.zero
    end
    trans.localScale = Vector3.one
    trans.localRotation = Quaternion.identity
end

--[[
    isShowHandCard:是否展示手牌(正常状态只有自己展示手牌，录像状态所有玩家都展示手牌)
    观战和回放的时候 任何玩家都是本地玩家
    isOper:是否能操作牌,（点击牌然后出牌）
    isCameraLock:是否是相机锁定的玩家(正常状态锁定当前玩家，录像、观战锁定玩家可以切换)
    player_count:三人/四人
    pos_idx:坐在桌子的实际位置
]]

function M:ctor(seatNode, chair_id, player_count, pos_idx)
    self.chair_id = chair_id
    self.pos_idx = pos_idx
    --self.heapList = {}
    self.privateList = {}
    self.privateListSeventeen = {}
    self.publicList = {}
    self.discardList = {}
    self.northList = {}
    self.huaList = {}
    self.youList = {}
    self.exchangeList = {}
    self.bleedFallList = {}
    self.bleedZiMoList = {}
    --这个玩家的指令集合
    self.directiveList = {}
    self.effectDirectiveList = {} --生效中的指令牌
    self.game_play = nil
    self.game_mode = nil
    self.privateListSeventeenPage = 1

    self.player_count = player_count

    --group list 存放吃、碰、杠组
    self.groupList = {}
    --self.touchedCard = nil
    local elemsBinder = CommonHelper.GetUIElemBinder(seatNode)
    self.elemsBinder = elemsBinder
    self.heapNode = elemsBinder.heapNode
    if player_count == 3 then
        self.heapNode = elemsBinder.heapNode3
    elseif player_count == 2 then
        self.heapNode = elemsBinder.heapNode3
    end
    
    self.tablePrivateNode = elemsBinder.privateNode
    self.privateNode = elemsBinder.privateNode
    self.privateNodeSeventeen = elemsBinder.privateNodeSeventeen
    self.privateNodeSeventeen2 = elemsBinder.privateNodeSeventeen2
    self.discardNode = elemsBinder.discardNode
    self.discardNodeAK2P = elemsBinder.discardNodeAK2P
    self.publicNode = elemsBinder.publicNode
    self.outShowNode = elemsBinder.outShowNode
    self.northNode = elemsBinder.northNode --拔北节点
    self.publicNodeTaiWan = elemsBinder.publicNodeTaiWan
    self.exchangeNode = elemsBinder.exchangeNode
    self.exchangeOriginNode = elemsBinder.heapNode.parent
    self.exchangeOriginPos  = Vector3.New(0,0.0469,-0.24)
    self.exchangeOrginRotation = Quaternion.Euler(90,180,180)
    self.huaNode = elemsBinder.huaNode
    self.playerState = EPlayerState.Invalid

    self.timerTable = TimerTable.new()
    --整理手牌(外部控制是否开启手牌排序功能)
    self.isSortCard = true
    --整理手牌后的动画(用于外部整体禁用排序动画)
    self.isSortAnim = true
    --为了方便后面当前视角的玩家直接会替换privateNode
    self.cachePrivateNode = self.privateNode
    --用来判断吃、碰、杠的
    self.lastAction = EMjActionType.ActionNotOperate
    self.zhentingType = EMjZhenTingType.None
    --自己出牌的列表
    self.outCardList = {}

    --是否摊开手牌(牌谱回看可以摊开手牌)
    self.isShareHands = false

    --出牌后，延迟排序手牌（Replay快进状态下需要禁用）
    self.isDelaySort = false
    --乱序其他人出牌
    self.is_disorder_play = true
    --是否能食替（自建赛能开启食替）
    self.is_shi_ti = false
    --是否开启非食替
    self.is_jin_chi_ti = false
    --是否不显示手模切
    self.is_not_hand_fondle = false
    
    self.is_real_lizhi = false
    self.is_wait_lizhi =  false
    self.ready_hand_directive_card = true
    self.has_new_directive_card = false
    self.is_xuan_gao_ting = false  --台麻，宣告听牌 
    self.isGuoShui = false
    self.dis_card_round = 0 --悠悠麻将禁牌
    self.is_looking = false  --主视角玩家
    self.delay_sort_card_time = 1

    --血流玩法
    self.bleed_info = {
        recommed_swap_cards = nil,   --推荐的换牌
        swap_out_cards      = nil,   --换出的牌
        is_bleeding_hu      = false, --是否已胡了
        is_bleeding_out     = false, --是否已经出局
        select_ex_cards     = {},    --已选择要换的牌
        hu_list             = {},    --胡牌信息
        hu_card_list        = {},    --牌信息
        is_put_down         = false, --是否把手牌放到牌桌上了
        chong_card_list     = {},
        start_exchange      = false,
    }
    self.user_id = nil
    self.filp_anim_done     = true
    self.xiang_ting_num     = nil    --向听数
    self.xiang_ting_list    = nil
    self.kai_lizhi_ting_info =  {}
    self.last_chi_flag      = nil
    self:ResetPurgatoryState()
end

function M:SetShowHandCard(isShowHandCard)
    self.isShowHandCard = isShowHandCard
end

--[[
    except_card结算的时候自摸牌不用动
]]
function M:PushHandCard(b, except_card)
    local offset_z, offset_y = self:GetPrivateOffsetZ()
    local rotX, rotY, rotZ = self:GetPrivateRot()
    for _, card in ipairs(self.privateList) do
        if except_card ~= card then
            if b then
                card:SetLocalAngles(cache_vec3:Set(rotX, rotY, rotZ))
                local pos = card:GetPos()
                card.cardTrans.localPosition = cache_vec3:Set(pos.x , offset_y, offset_z)
                card:ShowShadowBack()            
            else
                card:SetLocalAngles(cache_vec3:Set(0, 0, 0))
                local pos = card:GetPos()
                --card:SetPos(cache_vec3:Set(pos.x , 0, 0))
                card.cardTrans.localPosition = cache_vec3:Set(pos.x , pos.y, 0)
                card:ShowShadowBottom()            
            end
        end
    end

    for _, card in ipairs(self.privateListSeventeen) do
        if except_card ~= card then
            if b then
                card:SetLocalAngles(cache_vec3:Set(rotX, rotY, rotZ))
                local pos = card:GetPos()
                card.cardTrans.localPosition = cache_vec3:Set(pos.x , offset_y, offset_z)
                card:ShowShadowBack()
            else
                card:SetLocalAngles(cache_vec3:Set(0, 0, 0))
                local pos = card:GetPos()
                --card:SetPos(cache_vec3:Set(pos.x , 0, 0))
                card.cardTrans.localPosition = cache_vec3:Set(pos.x , pos.y, 0)
                card:ShowShadowBottom()
            end
        end
    end
end

function M:MoveToPrivateNode()
    --只有当前观看的人需要
    if not self.isLook then
        return
    end
    local privateNode = self:GetSrcPrivateNode()
    --需要将牌放到private节点
    --local hand_count = #self.privateList
    for _, card in ipairs(self.privateList) do
        local pos = card.cardTrans.localPosition
        card:ChangeToLockView(false)
        card:SetParent(privateNode)
        card:SetPos(pos)
        card:UpdateCardNode(EMjTileNode.Private)
    end
end

function M:SetPrivateDisable(isDisable)
    for _, card in ipairs(self.privateList) do
        card:SetDisable(isDisable)
    end
    if not isDisable then
        self:RefreshPurgatoryCards()
    end
end

function M:SetIsShareHands(b)
    self.isShareHands = b
    --开立直后 就一直显示
    if self.is_kai_lizhi then
        return
    end
    if not self.isLook then
        self:PushHandCard(b)
    else
        for _, card in ipairs(self.privateList) do
            card:SetLocalAngles(cache_vec3:Set(0, 0, 0))
            local pos = card:GetPos()
            --card:SetPos(cache_vec3:Set(pos.x , 0, 0))
            card.cardTrans.localPosition = cache_vec3:Set(pos.x , 0, 0)
            --card:ShowShadow(false) 
        end

        for _, card in ipairs(self.privateListSeventeen) do
            card:SetLocalAngles(cache_vec3:Set(0, 0, 0))
            local pos = card.cardTrans.localPosition
            --card:SetPos(cache_vec3:Set(pos.x , 0, 0))
            card.cardTrans.localPosition = cache_vec3:Set(pos.x , 0, 0)
            --card:ShowShadow(false) 
        end
    end
end

function M:SetIsOper(isOper)
    self.isOper = isOper
end

--废弃
function M:SetIsDelaySort(b)
    self.isDelaySort = b
end

function M:SetIsShiTi(b)
    self.is_shi_ti = b
end

function M:SetIsJinShiTi( b )
    self.is_jin_chi_ti = b;
end

function M:SetCameraLock(isCameraLock, lookPrivateNode)
    self.isCameraLock = isCameraLock
    self.isLook = isCameraLock
    if isCameraLock then
        self.privateNode = lookPrivateNode
    else
        self.privateNode = self:IsSeventeen() and self.privateNodeSeventeen2 or self.cachePrivateNode
    end
end

function M:SetSortCard(b)
    if self.isSortCard ~= b then
        self.isSortCard = b
        if b then
            self:SortHandCard(true)
            self:RepositionHandCard(true, true)
        end
    end
end

function M:SetSortAnim(b)
    self.isSortAnim = b
end

function M:SetIsLiZhi(isLiZhi)
    self.isLiZhi = isLiZhi
end

function M:GetIsLiZhi()
    return self.isLiZhi
end

function M:SetIsRealLiZhi(is_real_lizhi)
    self.is_real_lizhi = is_real_lizhi
end

function M:GetIsRealLiZhi()
    return  self.is_real_lizhi
end

function M:GetIsGuoShui()
    return self.isGuoShui
end

--是否宣告听牌
function M:GetIsXuanGaoTing()
    return self.is_xuan_gao_ting
end

function M:SetIsXuanGaoTing(state)
    self.is_xuan_gao_ting = state
    Event.Brocast(InternalEvt.on_xuan_gao_ting_state)
end

--设置是否禁牌
function M:SetDisCardRound(num)
    self.dis_card_round = num
    Event.Brocast(InternalEvt.on_youyou_dis_card_state,num,self.privateList[1],self.chair_id)
end

function M:GetDisCardRound()
    return self.dis_card_round
end

function M:SetIsShowAutoGang(b)
    self.is_show_auto_gang = b
end

function M:IsShowAutoGang()
    return self.is_show_auto_gang
end

function M:GetHeapNode()
    return self.heapNode
end

function M:GetSrcPrivateNode()
    return self.cachePrivateNode
end

function M:GetChairID()
    return self.chair_id
end

function M:GetPosIdx()
    return self.pos_idx
end

function M:GetPlayerState()
    return self.playerState
end

function M:GetLastAction()
    return self.lastAction
end

--[[
    排序映射，玩家可以设置自己的排序规则
]]
function M:SetSortMap(map)
    self.sortMap = map
end

--[[
    有桌子调用，改变玩家状态
]]
function M:SetPlayerState(s)
    self.playerState = s
end

function M:SetPlayerType(t)
    self.playerType = t
end

function M:GetPlayerType()
    return self.playerType
end

function M:SetGamePlay(game_play)
    self.game_play = game_play
end

function M:GetGamePlay()
    return self.game_play
end

function M:SetGameMode(game_mode)
    self.game_mode = game_mode
    self:RefreshPrivateNodeOnGameModeChange()
end

function M:GetGameMode()
    return self.game_mode
end

function M:RefreshPrivateNodeOnGameModeChange()
    if self:IsSeventeen() then
        self.privateNode = self.privateNodeSeventeen2
    else
        self.privateNode = self.elemsBinder.privateNode
    end
    self.cachePrivateNode = self.privateNode
end

function M:IsSeventeen()
    return self.game_mode == EnumDefine.GameModeType.Seventeen
end

--[[
    初始化牌堆，flag都是为0的未知牌
]]
-- function M:InitHeap(count)
--     log("Player InitHeap count %s", count)
--     for i = 1, count do
--         local card = Card.new()
--         card:Init(0)
--         card:SetParent(self.heapNode)
--         cache_vec3.x = math.ceil(i / 2) * GameParam.MjCardW
--         if i % 2 == 0 then
--             cache_vec3.y = GameParam.MjCardTH
--         else
--             cache_vec3.y = 0
--         end
--         cache_vec3.z = 0
--         card:SetPos(cache_vec3)
--         table.insert(self.heapList, card)
--     end
-- end

-- function M:PopHeapLast()
--     local heapCount = #self.heapList
--     if heapCount <= 0 then
--         logError("GetHeapLast heapCount = %s", heapCount)
--     end
--     local card = self.heapList[heapCount]
--     table.remove(self.heapList, heapCount)
--     return card
-- end

--发牌
function M:Deal(card)
 
    card:SetParent(self.privateNode)
    local privateCount = #self.privateList
    local beginPosX = 0
    cache_vec3.x = GameParam.MjCardW * privateCount + beginPosX
    cache_vec3.y = 0
    cache_vec3.z = 0
    card:SetPos(cache_vec3)
    card:SetIndexOfSet(privateCount + 1)
    --card:DoDealAnim()
    table.insert(self.privateList, card)
    
    if self.isCameraLock then
        if self.game_mode == EnumDefine.GameModeType.Seventeen then
            self:RefreshPrivateListSeventeen()
        end

        card:ChangeToLockView(true)
        card:UpdateCardNode(EMjTileNode.LockNode)
    else
        card:UpdateCardNode(EMjTileNode.Private)
    end
end

function M:DealSeventeen(card)
    card:SetParent(self.privateNodeSeventeen)

    local privateCount = #self.privateListSeventeen
    cache_vec3.x = GameParam.MjCardW * privateCount
    cache_vec3.y = 0
    cache_vec3.z = 0
    card:SetPos(cache_vec3)
    card:SetIndexOfSet(privateCount + 1)

    table.insert(self.privateListSeventeen, card)

    card:UpdateCardNode(EMjTileNode.Private)
end

-- 十七步手牌切页
function M:SwitchPrivateListSeventeenPage(page)
    local max = #self.privateList > GameParam.MTInitHandCountSeventeenShow and 2 or 1
    page = Mathf.Clamp(page, 1, max)

    if self.privateListSeventeenPage ~= page then
        self.privateListSeventeenPage = page
        self:RefreshPrivateListSeventeen()
        Event.Brocast(InternalEvt.update_seventeen_hand_cards_page_btn)
    end
end

function M:RefreshPrivateListSeventeen()
    local offset = (self.privateListSeventeenPage - 1) * GameParam.MTInitHandCountSeventeenShow

    for i, card in ipairs(self.privateList) do
        local index = i - offset
        local x

        if self.isLook and (i <= offset or index > GameParam.MTInitHandCountSeventeenShow) then
            x = 9999
        else
            x = GameParam.MjCardW * (index - 1)
        end

        cache_vec3.x = x
        cache_vec3.y = 0
        cache_vec3.z = 0

        card:SetPos(cache_vec3)
        card:SetIndexOfSet(i)
    end
end

function M:OnDealEnd(bao_card)
    if self.isOper then
        for _, card in ipairs(self.privateList) do
            card:SetIsOper(true)
            if card:GetRealFlag() == bao_card then
                card:ShowBaoPaiLight()
            else
                --赤宝牌显示光效
                local flag = card:GetFlag()
                if flag~= 0 and GameHelper.IsChiBaoPai(flag) then
                    card:ShowBaoPaiLight()
                end
            end
        end

        for _, card in ipairs(self.privateListSeventeen) do
            --card:SetIsOper(true)
            if card:GetRealFlag() == bao_card then
                card:ShowBaoPaiLight()
            else
                --赤宝牌显示光效
                local flag = card:GetFlag()
                if flag~= 0 and GameHelper.IsChiBaoPai(flag) then
                    card:ShowBaoPaiLight()
                end
            end
        end
    else
        if self.isShowHandCard then
            for _, card in ipairs(self.privateList) do
                if card:GetRealFlag() == bao_card then
                    card:ShowBaoPaiLight()
                end
                --赤宝牌显示光效
                local flag = card:GetFlag()
                if flag~= 0 and GameHelper.IsChiBaoPai(flag) then
                    card:ShowBaoPaiLight()
                end
            end

            for _, card in ipairs(self.privateListSeventeen) do
                if card:GetRealFlag() == bao_card then
                    card:ShowBaoPaiLight()
                end
                --赤宝牌显示光效
                local flag = card:GetFlag()
                if flag~= 0 and GameHelper.IsChiBaoPai(flag) then
                    card:ShowBaoPaiLight()
                end
            end
        end
    end
end

local function SortCard(a, b, sortMap)
    local aValue = sortMap[a.flag]
    local bValue = sortMap[b.flag]
    if aValue > bValue then
        return false
    elseif aValue < bValue then
        return true
    else
        --相同按照索引排序
        if a.indexOfSet < b.indexOfSet then
            return true
        elseif a.indexOfSet > b.indexOfSet then
            return false
        else
            return false
        end
    end
end

function M:UpdateHandIndex()
    for _, card in ipairs(self.privateList) do
        card:SetIndexOfSet(_)
    end
    self:RefreshPurgatoryCards()
end

--整理手牌
function M:SortHandCard(needSort)
    if needSort and self.isSortCard then
        --刚摸上来的牌不排序
        local lastCard
        --莊家最後一张牌不排序
        local max_hand_card_num = 14
        if self.game_mode == EnumDefine.GameModeType.TaiWan then
            max_hand_card_num = 17
        elseif self.game_mode == EnumDefine.GameModeType.Seventeen then
            max_hand_card_num = 22
        elseif self.game_mode == EnumDefine.GameModeType.Hidden then
            max_hand_card_num = 13
        end
        local the_zhuang = #self.privateList >= max_hand_card_num
        if self.lastAction == EMjActionType.ActionDrawCard or the_zhuang then
            local count = #self.privateList
            lastCard = self.privateList[count]
            table.remove(self.privateList, count)
        end
        table.sort(self.privateList, 
        function(a, b)
             return SortCard(a, b, self.sortMap)
        end)
        if lastCard ~= nil then
            table.insert(self.privateList, lastCard)
        end
    end
   self:UpdateHandIndex()
end

--强制理牌
function M:SortHandCardMandatory(needSort)
    if needSort and self.isSortCard then
        table.sort(self.privateList, 
        function(a, b)
             return SortCard(a, b, self.sortMap)
        end)
    end
   self:UpdateHandIndex()
end

function M:SortSeventeenHandCard()
    table.sort(self.privateListSeventeen, function(a, b)
        return SortCard(a, b, self.sortMap)
    end)

    for i, card in ipairs(self.privateListSeventeen) do
        cache_vec3.x = GameParam.MjCardW * (i - 1)
        cache_vec3.y = 0
        cache_vec3.z = 0
        card:SetPos(cache_vec3)
        card:SetIndexOfSet(i)
    end
end

function M:SetFilpAnimState(flag)
    self.filp_anim_done = flag
end

--[[
    复位
    keepDrawCard:保持最后摸的牌
]]
function M:RepositionHandCard(isAnim, keepDrawCard)

    --假设翻牌动画未完成，不可打断动画
    if not self.filp_anim_done then
        return
    end

    local privateCount = #self.privateList
    local beginPosX = 0
    if self.game_mode == EnumDefine.GameModeType.TaiWan then
        local total_x = GameParam.MjCardW * (GameParam.MTInitHandCountTaiWan)
        beginPosX = total_x  - privateCount * GameParam.MjCardW
    end
     
    local offset_z, offset_y = self:GetPrivateOffsetZ()
    cache_vec3:Set(0, 0, offset_z)
    local lastCard
    if keepDrawCard and self.lastAction == EMjActionType.ActionDrawCard then
        lastCard = self.privateList[privateCount]
    end

    if self.game_mode == EnumDefine.GameModeType.Seventeen then

        if #self.privateList <= GameParam.MTInitHandCountSeventeenShow then
            self.privateListSeventeenPage = 1
        end

        local offset = (self.privateListSeventeenPage - 1) * GameParam.MTInitHandCountSeventeenShow

        for i, card in ipairs(self.privateList) do
            card:ShowCard(true)

            local index = i - offset

            if self.isLook and (i <= offset or index > GameParam.MTInitHandCountSeventeenShow) then
                cache_vec3.x = 9999
                cache_vec3.y = 0
                card:SetPos(cache_vec3)
            else
                cache_vec3.x = GameParam.MjCardW * (index - 1)
                cache_vec3.y = offset_y
                card:MoveToPos(cache_vec3, isAnim and self.isSortAnim,self.isLook,self.isShowHandCard)
                cache_vec3.y = 0
                card:UpdatePos(cache_vec3)
            end
        end

        if self.isLook then
            Event.Brocast(InternalEvt.update_seventeen_hand_cards_page_btn)
        end
    else
        for i = 1, privateCount do
            local card = self.privateList[i]
            if card ~= lastCard then
                card:ShowCard(true)
                cache_vec3.y = offset_y
                cache_vec3.x = GameParam.MjCardW * (i - 1) + beginPosX
                card:MoveToPos(cache_vec3, isAnim and self.isSortAnim,self.isLook,self.isShowHandCard)
                cache_vec3.y = 0
                card:UpdatePos(cache_vec3)
            end
        end
    end
    if self.isLook then
        Event.Brocast(InternalEvt.on_player_sort_card);
    end
end





function M:OnDrawCardAnimEnd()
    self:RepositionHandCard(true)
end

--[[
    整理手牌，lastCard最后摸上来的手牌
]]
function M:RepositionHandByCard(lastCard, toIndex)
    if not self.isSortAnim then
        self:RepositionHandCard(false)
        return
    end
    self:RepositionHandCard(true)
end

--[[
    请求出牌后，需要带上去自己将要移动的牌的位置
]]
function M:GetMoveIndexByOutCard(outCard)
    local privateCount = #self.privateList
    local lastCard = self.privateList[privateCount]
    local outIdx = outCard:GetIndexOfSet()
    if outIdx > privateCount or privateCount <= 2 or outIdx == privateCount then
        if privateCount <= 1 then
            return 1
        end
        return privateCount - 1
    else
        local cardFlag = lastCard:GetFlag()
        local sortMap = self.sortMap
        local lastSortFlag = sortMap[cardFlag]
        for idx, card in ipairs(self.privateList) do
            local sortFlag = sortMap[card:GetFlag()]
            if sortFlag > lastSortFlag then
                if idx <= outCard:GetIndexOfSet() then
                    return idx
                else
                    return idx - 1
                end
            end
        end

        return privateCount - 1
    end
end

local discard_space = 0.002

function M:DefaultGetCurDiscardPos(is_lizhi)
    local x = 0
    local z = 0
    local has_li_zhi = false
    local col_num = 0
    local row_num = 1
    local tile_with = GameParam.MjCardW - 0.001
    local mj_card_width = tile_with+ discard_space
    local first_row_max_x = 0
    local second_row_max_x = 0
    for idx, card in ipairs(self.discardList) do
        --超过三行，直接往第一行后面加
        if row_num < 3 and idx % GameParam.DiscardRowCount == 0 then
            z = z + GameParam.MjCardH
            x = 0
            has_li_zhi = false
            col_num = 0
            row_num = row_num + 1
        else
            col_num = col_num + 1
            local is_lizhi = card:GetIsLiZhi()
            if row_num == 3 then
                if col_num == GameParam.DiscardRowMax then
                    --减一行，摆到第二行
                    z = GameParam.MjCardH
                    x = second_row_max_x
                    has_li_zhi = is_lizhi
                end
            end

            if is_lizhi then
                x = x + tile_with + (GameParam.MjCardH - tile_with) / 2
                has_li_zhi = true
            else
                x = x + mj_card_width
            end

            if row_num == 1 then
                first_row_max_x = x
            elseif row_num == 2 then
                second_row_max_x = x
            end
            
        end
    end

    if is_lizhi or has_li_zhi then
        x = x + (GameParam.MjCardH - tile_with) / 2
    end

    return x, z
end


function M:YouYouGetCurDiscardPos(is_lizhi)

    local x = 0
    local z = 0
    local has_li_zhi = false
    local col_num = 0
    local row_num = 1
    local tile_with = GameParam.MjCardW - 0.001
    local mj_card_width = tile_with+ discard_space
    local first_row_max_x = 0
    local second_row_max_x = 0
    local third_row_max_x = 0
    local offset_x =  0

    for idx, card in ipairs(self.discardList) do
        --超过三行，直接往第一行后面加
        if idx % GameParam.DiscardRowCount == 0 then
            z = z + GameParam.MjCardH
            x = 0
            has_li_zhi = false
            col_num = 0
            row_num = row_num + 1
            if row_num == 6 then
                offset_x = GameParam.MjCardW * 7
                z = 0
            end
        else
            col_num = col_num + 1
            local is_lizhi = card:GetIsLiZhi()

            if is_lizhi then
                x = x + tile_with + (GameParam.MjCardH - tile_with) / 2
                has_li_zhi = true
            else
                x = x + mj_card_width
            end

            if row_num == 1 then
                first_row_max_x = x
            elseif row_num == 2 then
                second_row_max_x = x
            end
        end
    end

    if is_lizhi or has_li_zhi then
        x = x + (GameParam.MjCardH - tile_with) / 2 + offset_x
    else
        x  = x + offset_x
    end
    return x, z
end


function M:BleedGetCurDiscardPos(is_lizhi)
    local x = 0
    local z = 0
    local total_count = #self.discardList + 1
    local tile_with = GameParam.MjCardW - 0.001
    local mj_card_width = tile_with + discard_space
    local offset_x = GameParam.MjCardW * 7
    local has_li_zhi = false
    local has_white = false
    if total_count <= 24 then
        --3行6列
        local has_lizhi = false
        for idx,card in ipairs(self.discardList or {}) do
            if idx % GameParam.DiscardRowCount == 0 then
                z = z + GameParam.MjCardH
                x = 0
                has_lizhi = false
            else
                local is_lizhi = card:GetIsLiZhi()
                if is_lizhi then
                    x = x + tile_with + (GameParam.MjCardH - tile_with) / 2
                    has_lizhi = true
                else
                    x = x + mj_card_width 
                end
            end
        end

        if is_lizhi or has_lizhi then
            x = x + (GameParam.MjCardH - tile_with) / 2 
        end

        return x,z
    else
        local has_lizhi = false
        for idx = 25,#self.discardList do
            local card = self.discardList[idx]
            if (idx - 24) % 4 == 0 then
                z = z + GameParam.MjCardH
                x = 0
                has_lizhi  = false
            else
                local is_lizhi = card:GetIsLiZhi()
                if is_lizhi then
                    x = x + tile_with + (GameParam.MjCardH - tile_with) / 2 
                    has_lizhi = true
                else
                    x = x + mj_card_width
                end
            end
        end

        if is_lizhi or has_lizhi then
            x = x + (GameParam.MjCardH - tile_with) / 2 
        end
        return x + offset_x,z
    end
end

function M:AK2PGetCurDiscardPos(is_lizhi)
    local x = 0
    local z = 0

    local tile_with = GameParam.MjCardW - 0.001
    local mj_card_width = tile_with + discard_space
    
    local expand_space = 0.005
    local defaultMaxRowCount = 15 -- 默认区域最多单行数量
    local expandMaxRowCount = 4 -- 拓展区域最多单行数量
    local maxRow = 5 -- 最大行数

    local expandIndex = maxRow * defaultMaxRowCount

    local rowMaxX = {}
    local lastIsLiZhi = false

    local cnt = #self.discardList + 1
    for i = 1, cnt do
        local card = self.discardList[i]

        local isExpand = i > expandIndex
        local index = isExpand and i - expandIndex or i
        local maxRowCount = isExpand and expandMaxRowCount or defaultMaxRowCount

        local col_num = (index - 1) % maxRowCount + 1
        local row_num = math.ceil(index / maxRowCount)

        if col_num == 1 then
            if isExpand then
                x = rowMaxX[row_num] or rowMaxX[maxRow]
            else
                x = 0
                lastIsLiZhi = false
            end
            z = (row_num - 1) * GameParam.MjCardH
        else
            x = x + mj_card_width
        end

        if lastIsLiZhi then
            x = x + (GameParam.MjCardH - tile_with) / 2 - discard_space
            lastIsLiZhi = false
        end

        local isLiZhi = (card and card:GetIsLiZhi()) or (not card and is_lizhi)

        if isLiZhi then
            x = x + (GameParam.MjCardH - tile_with) / 2 - discard_space
            lastIsLiZhi = true
        end

        if not isExpand and col_num == maxRowCount then
            rowMaxX[row_num] = x + expand_space + mj_card_width
        end
    end

    return x, z
end

-- 左区从上到下摆 1～4 段，右区从下到上摆 5～8 段。第 8 段不限张数。
local purgatoryDiscardSegmentRows = {1, 2, 3, 4, 4, 3, 2, 1}
local purgatoryDiscardSegmentLimits = {6, 6, 6, 6, 5, 5, 5}
local purgatoryDiscardLeftSegmentCount = 4

-- 根据按出牌顺序保存的牌河计算下一张牌的落点，实时出牌和重连还原共用。
function M:PurgatoryGetCurDiscardPos(is_lizhi)
    local discardIndex = #self.discardList + 1
    local segment = 1
    local column = discardIndex
    for _, limit in ipairs(purgatoryDiscardSegmentLimits) do
        if column <= limit then
            break
        end
        column = column - limit
        segment = segment + 1
    end

    local tileWidth = GameParam.MjCardW - 0.001
    local tileHeight = GameParam.MjCardH
    local tileStep = tileWidth + discard_space
    local horizontalExtra = tileHeight - tileWidth
    local x = (column - 1) * tileStep
    if segment > purgatoryDiscardLeftSegmentCount then
        -- 右区起点固定，给左区六张牌中的一张立直横牌预留宽度。
        x = x + purgatoryDiscardSegmentLimits[1] * tileStep + horizontalExtra
    end

    -- 同段已落的横牌占用完整额外宽度，当前横牌的中心只向右移半个差值。
    local segmentStartIndex = discardIndex - column + 1
    for index = segmentStartIndex, discardIndex - 1 do
        if self.discardList[index]:GetIsLiZhi() then
            x = x + horizontalExtra
        end
    end
    if is_lizhi then
        x = x + horizontalExtra / 2
    end

    local z = (purgatoryDiscardSegmentRows[segment] - 1) * tileHeight
    return x, z
end

-- 按当前玩法选择牌河落点规则。
function M:GetCurDiscardPos(is_lizhi)
    if self.game_mode == EnumDefine.GameModeType.AK2P then
        return self:AK2PGetCurDiscardPos(is_lizhi)
    elseif self.game_mode == EnumDefine.GameModeType.YouYou then
        return self:YouYouGetCurDiscardPos(is_lizhi)
    elseif self.game_mode == EnumDefine.GameModeType.Bleed then
        return self:BleedGetCurDiscardPos(is_lizhi)
    elseif self.game_mode == EnumDefine.GameModeType.Purgatory then
        return self:PurgatoryGetCurDiscardPos(is_lizhi)
    else
        return self:DefaultGetCurDiscardPos(is_lizhi)
    end
end

function M:GetCurPublicPos(isHorizontal)
    --local x = GameParam.MjCardW * publicCount + GameParam.DrawOffsetDis
    local x = 0
    local y = 0
    local z = 0

    for _, card in ipairs(self.publicList) do
        if not card:GetIsBuGang() then
            if card:GetIsHorizontal() then
                x = x - GameParam.MjCardH
            else
                x = x - GameParam.MjCardW
            end
        end
    end

    if isHorizontal then
        x = x - (GameParam.MjCardH - GameParam.MjCardW) / 2
        z = z + (GameParam.MjCardH - GameParam.MjCardW) / 2
    end

    return x, y, z
end

function M:GetCurPublicPosTaiWan(isHorizontal,actionType)
    --local x = GameParam.MjCardW * publicCount + GameParam.DrawOffsetDis
    local x = 0
    local y = 0
    local z = 0

    for _, card in ipairs(self.publicList) do

        if not card:GetIsOnTop() then
            if card:GetIsHorizontal() then
                x = x + GameParam.MjCardH
            else
                x = x + GameParam.MjCardW
            end
        end
    end

    return x, y, z
end


function M:GetCurPrivatePos()
    local privateCount = #self.privateList

    local beginPosX = 0
    if self.game_mode == EnumDefine.GameModeType.TaiWan then
        local total_x = GameParam.MjCardW * (GameParam.MTInitHandCountTaiWan)
        return total_x
    end
    local posX = beginPosX + GameParam.MjCardW * privateCount
    return posX
end

function M:GetCurNorthPos()
    local x = 0
    local y = 0
    local z = 0
    for _, __ in ipairs(self.northList) do
        x = x - GameParam.MjCardW
    end

    return x, y, z
end

function M:GetBleedCurZiMoPos()
    --要叠叠乐
    local x = 0
    local y = 0
    local z = 0

    local total_count = #self.bleedZiMoList + 1

    if total_count > 4 then
    
        local h = math.floor(total_count / 4)
        local less = total_count % 4 
        if less == 0 then
            less = 4
            h = h - 1
        end
        for i = 1,less - 1,1 do
            x = x - GameParam.MjCardW
        end
        y = -h * GameParam.MjCardTH
        return x,y,z 
    else
        for i = 1,total_count -1,1 do
            x = x - GameParam.MjCardW
        end
        return x,y,z  
    end
end

function M:GetCurHuaPos()
    local x = 0
    local y = 0
    local z = 0 

    if #self.huaList >= 4  then
        z = GameParam.MjCardH
        for i = 1,#self.huaList - 4 do
            x = x + GameParam.MjCardW
        end
        return x,y,z 
    else
        for _,__ in ipairs(self.huaList) do
            x = x + GameParam.MjCardW
        end
        return x,y,z 
    end
end


function M:GetCurYouPos()
    local x = 0
    local y = 0
    local z = 0 

    if #self.youList >= 4  then
        z = GameParam.MjCardH
        for i = 1,#self.youList - 4 do
            x = x + GameParam.MjCardW
        end
        return x,y,z 
    else
        for _,__ in ipairs(self.youList) do
            x = x + GameParam.MjCardW
        end
        return x,y,z 
    end
end

--[[
    手牌摊开后的Z值(Y)
]]
function M:GetPrivateOffsetZ()
    if self.is_kai_lizhi then
        return GameParam.PrivatePositionHorZ, GameParam.PrivatePostionHorY
    end
    if self.isLook then
        return 0, 0
    end
    if not self.isShareHands then
        return 0, 0
    end

    return GameParam.PrivatePositionHorZ, GameParam.PrivatePostionHorY
end

function M:GetPrivateRot()
    if self.is_kai_lizhi then
        return 90, 0, 0
    end
    if self.isLook then
        return 0, 0, 0
    end
    if not self.isShareHands then
    return 0, 0, 0
    end

    return 90, 0, 0
end

function M:GetLastDiscardCard()
    return self.discardList[#self.discardList]
end

--[[
    一般是最后打出那张，补杠的时候是补杠的那张
]]
function M:GetLastOutCard()
    if self.lastAction == EMjActionType.ActionOutCard then
        return self:GetLastDiscardCard()
    elseif self.lastAction == EMjActionType.ActionBuGang then
        return self.lastBuGangCard
    elseif self.lastAction == EMjActionType.ActionAnGang then
        return self.lastAnGangCard
    elseif self.lastAction == EMjActionType.ActionPullNorth then
        return self.northList[#self.northList]
    elseif self.lastAction == EMjActionType.ActionBuHua then
        return self.huaList[#self.huaList]
    elseif self.lastAction == EMjActionType.ActionPullYou then
       return self.youList[#self.youList]
    elseif self.lastAction == EMjActionType.ActionDrawCard then
        return self:GetLastDiscardCard()
    else
        logError("GetLastOutCard not handle aciton :%s", self.lastAction)
        return self:GetLastDiscardCard()
    end
end

function M:GetLastBuHuaCard()
    return self.huaList[#self.huaList]
end

function M:RemoveLastDiscardCard()
    local len = #self.discardList
    if len <= 0 then
        logError("RemoveLastDiscardCard len <= 0 chair_id = %s", self.chair_id)
        return
    end
    local card = self.discardList[len]
    table.remove(self.discardList, len)
    return card
end

function M:UpdateHandsState(action, flag)
    if not self.isShowHandCard then
        return
    end

    if action == EMjActionType.ActionOutCard then
        for _, card in ipairs(self.privateList) do
            card:SetDisable(false)
        end
    elseif GameHelper.IsActionChi(action) then
   
        flag = 0xFF & flag
        self.last_chi_flag = flag
        if not self.is_shi_ti then
            local jingFlag = GameHelper.GetJinPai(flag, action)
            for _, card in ipairs(self.privateList) do
                local cardFlag = card:GetRealFlag()
                if (cardFlag == jingFlag and not self.is_jin_chi_ti) or cardFlag == flag then
                    card:SetDisable(true)
                end
            end
        end
      
    elseif action == EMjActionType.ActionPeng then
        flag = 0xFF & flag
        if not self.is_shi_ti then
            for _, card in ipairs(self.privateList) do
                local cardFlag = card:GetRealFlag()
                if cardFlag == flag then
                    card:SetDisable(true)
                end
            end
        end
    else
        for _, card in ipairs(self.privateList) do
            card:SetDisable(false)
        end
    end
    self:RefreshPurgatoryCards()
end

function M:UpdateZhenTing(t)
    --立直振听优先级最高, 而且不能被清理掉
    if self.zhentingType == EMjZhenTingType.LiZhi then
        return
    end

    log("the t is %s",tostring(t))
    self.zhentingType = t
    if self.isLook then
        if self.ting_list ~= nil then
            for _, info in ipairs(self.ting_list) do
                info.is_zhen_ting = self.zhentingType ~= EMjZhenTingType.None
            end
        end
        local firstCard
        if self.game_mode == EnumDefine.GameModeType.Seventeen then
            local offset = (self.privateListSeventeenPage - 1) * GameParam.MTInitHandCountSeventeenShow
            firstCard = self.privateList[offset + 1]
        else
            firstCard = self.privateList[1]
        end
        Event.Brocast(InternalEvt.update_zhenting_state, self.zhentingType, firstCard,self.is_kai_lizhi or self:GetHasPutDownHandCards() or self.isShowHandCard)
    end
end

function M:UpdateZhenTingOnAction(action, flag)
    if not self.isShowHandCard then
        return
    end
    --同巡振听
    if self.zhentingType == EMjZhenTingType.TongXun then
        self:UpdateZhenTing(EMjZhenTingType.None)
    end
end

--[[是否是自己舍弃的牌]]
function M:IsShePai(flag)
    flag = 0xFF & flag
    for _, card in ipairs(self.outCardList) do
        if card:GetRealFlag() == flag then
            return true
        end
    end
end

function M:IsShePaiZhenTing()
    if self.ting_list == nil then
        return false
    end

    for _, info in ipairs(self.ting_list) do
        if self:IsShePai(info.ting_card) then
            return true
        end
    end
end

--[[
    服务器同步下来的听牌信息,
    记录下给后续出牌后使用
]]
function M:UpdateInTingInfo(in_ting_info)

    self.in_ting_info = in_ting_info   
end

function M:GetDrawCardWorldPos()
    local offset_z, offset_y = self:GetPrivateOffsetZ()
    local posX = self:GetCurPrivatePos() + GameParam.DrawOffsetDis    
    local localPos = Vector3.New(posX,offset_y,offset_z) 
    local worldPos = self.privateNode:TransformPoint(localPos)
    return worldPos
end

--摸牌
function M:Draw(card, is_gang_incard,isOpeningBuHua)

    if not self.filp_anim_done then
        self.filp_anim_done = true
    end

    self:UpdateZhenTingOnAction(EMjActionType.ActionDrawCard)
    local offset_z, offset_y = self:GetPrivateOffsetZ()
    local rotX, rotY, rotZ = self:GetPrivateRot()

    if self.is_kai_lizhi then
        card:SetParent(self.cachePrivateNode)
    else
        card:SetParent(self.privateNode)
    end

    local privateCount = #self.privateList
    local posX = self:GetCurPrivatePos() + GameParam.DrawOffsetDis    
    cache_vec3:Set(posX, offset_y, offset_z)
    card:SetPos(cache_vec3,true)
    if not self.is_kai_lizhi then
        cache_vec3.y = 0
    end
    card:UpdatePos(cache_vec3)
    card:SetLocalAngles(cache_vec3:Set(rotX, rotY, rotZ))
    table.insert(self.privateList, card)
    card:SetIndexOfSet(privateCount + 1)
    if self.isOper then
        card:SetIsOper(true)
    end
    if self.isCameraLock then
        card:ChangeToLockView(true)
        card:UpdateCardNode(EMjTileNode.LockNode)
    else
        card:UpdateCardNode(EMjTileNode.Private)
        if self.isShareHands then
            card:ShowShadowBack()
        end
    end

    if isOpeningBuHua then
        --开局补花
        if self.game_mode == EnumDefine.GameModeType.TaiWan then
            if #self.privateList >= GameParam.MTInitHandCountTaiWan + 1 then
               --保持 
            else
                self:RepositionHandCard(false)
            end
        end
    end

    self.lastDrawCard = card
    self.lastAction = EMjActionType.ActionDrawCard

    --如果是放在牌桌里面了，那么显示阴影
    if self:GetHasPutDownHandCards() then
        card:ShowShadowBottom()
    end

    --摸牌动画
    Event.Brocast(InternalEvt.show_action_draw_card, self, card, is_gang_incard)
    self:RefreshPurgatoryCards()
end

--血流玩法換牌
function M:BleedExCardFallReady(cards,know_flags)

    for k,card in pairs(cards or {}) do
        local offset_z, offset_y = self:GetPrivateOffsetZ()
        local rotX, rotY, rotZ = self:GetPrivateRot()
        card:SetParent(self.privateNode)
        local privateCount = #self.privateList
        local posX = self:GetCurPrivatePos() + GameParam.DrawOffsetDis    
        cache_vec3:Set(posX, offset_y, offset_z)
        card:SetPos(cache_vec3,true)
        cache_vec3.y = 0
        card:UpdatePos(cache_vec3)
        card:SetLocalAngles(cache_vec3:Set(rotX, rotY, rotZ))
        table.insert(self.privateList, card)
        card:SetIndexOfSet(privateCount + 1)
        --还原颜色
        card:UpdateColor(EMjColorType.None)
        if self.isCameraLock then
            card:ChangeToLockView(true)
            card:UpdateCardNode(EMjTileNode.LockNode)
        else
            card:UpdateCardNode(EMjTileNode.Private)
            if self.isShareHands then
                card:ShowShadowBack()
            end
        end
        card:ShowCard(false)
    end

    if self.isLook or know_flags then
        table.sort(self.privateList, 
        function(a, b)
             return SortCard(a, b, self.sortMap)
        end)
        self:UpdateHandIndex()
    end

    if self.isLook then
        self.bleedFallList = cards
    end

    --假设翻牌动画未完成，不可打断动画
    if not self.filp_anim_done then
        return
    end

    local privateCount = #self.privateList
    local beginPosX = 0
    local offset_z, offset_y = self:GetPrivateOffsetZ()
    cache_vec3:Set(0, 0, offset_z)

    for i = 1, privateCount do
        local card = self.privateList[i]
        cache_vec3.y = offset_y
        cache_vec3.x = GameParam.MjCardW * (i - 1) + beginPosX
        card:MoveToPos(cache_vec3, false,self.isLook,self.isShowHandCard)
        cache_vec3.y = 0
        card:UpdatePos(cache_vec3)        
    end

    for k,card in pairs(cards or {}) do
        if self.isLook then
            local pos = card:GetPos()
            pos.z = pos.z +  GameParam.TouchMoveUpDis
            card:SetPos(pos)
            card:ShowCard(true)
        else
            card:ShowCard(true)
        end
    end
    if self.isLook then
        Event.Brocast(InternalEvt.on_player_sort_card);
    end
end

function M:BleedExCardFallDone() 
    for k,card in pairs(self.bleedFallList or {}) do
        card:MoveDown()
    end
    self.bleedFallList = {}
end

function M:MoveToDiscard(card, is_li_zhi_tag)

    if self.isCameraLock then
        card:ChangeToLockView(false)
    end
    card:KillTweens()
    card:UpdateCardNode(EMjTileNode.Discard)

    -- AK二人麻将要改变牌河
    local discardNode = self.game_mode == EnumDefine.GameModeType.AK2P and self.discardNodeAK2P or self.discardNode
    card:SetParent(discardNode)

    card:SetIsLiZhi(is_li_zhi_tag)
    --移入弃牌堆
    local x, z = self:GetCurDiscardPos(is_li_zhi_tag)
    card:KillTweens()
    card:SetPos(cache_vec3:Set(x, 0, z))
    if not is_li_zhi_tag then
        --打乱下牌的旋转
        local r_v = math.random(1, 100)
        if r_v <= 30 then
            if math.random(1, 100) <= 50 then
                card:SetLocalAngles(cache_vec3:Set(0, 1.65, 0))
            else
                card:SetLocalAngles(cache_vec3:Set(0, -1.65, 0))
            end
        end
    end
    --log("player outcardpos x:%s,y:%s,z:%s,   x:%s,y:%s,z:%s", card.cardTrans.localPosition.x, card.cardTrans.localPosition.y, card.cardTrans.localPosition.z, card.pos.x, card.pos.y, card.pos.z)
    table.insert(self.discardList, card)
    table.insert(self.outCardList, card)
    card:ChangeToSmallTex()
    card:SetIsOutCard(true)
end

--出牌
function M:Play(flag, index, toIndex, data)
    self.lastAction = EMjActionType.ActionOutCard
    self:UpdateHandsState(EMjActionType.ActionOutCard)
    self:UpdateZhenTingOnAction(EMjActionType.ActionOutCard)

    local card
    if index == nil then
        --服务器自动摸切
        if self.isShowHandCard then
            for i = #self.privateList, 1, -1 do
                if self.privateList[i].flag == flag then
                    index = i
                    break
                end
            end
        else
            index = #self.privateList
        end
        if index == nil then
            logWarn("index is nil flag = %s, handscount = %s, hands", flag, #self.privateList)
            local logStr = ""
            for _, card in pairs(self.privateList) do
                logStr = logStr .. "," .. card.flag
            end
            logWarn(logStr)
        end
        toIndex = nil
    else
        if not self.isShowHandCard and not self.isShareHands and self.is_disorder_play and not self.isLiZhi and index ~= #self.privateList then
            local len = #self.privateList
            len = len - 1 --排除掉最后一张，显示为模切
            if len < 1 then
                len = 1
            end
            index = math.random(1, len)
            toIndex = nil
        else
            if self.isShowHandCard or self.isShareHands then
                --容错处理, 判断牌是否正确
                local hand_card = self.privateList[index]
                if hand_card ~= nil and hand_card:GetFlag() ~= flag then
                    logWarn("Player Play fixed a error card %s,%s", index, toIndex)
                    for i = #self.privateList, 1, -1 do
                        if self.privateList[i].flag == flag then
                            index = i
                            break
                        end
                    end
                end
                toIndex = nil
            end
        end
    end

    if toIndex ~= nil and toIndex <= 0 then
        logError("Player Play toindex error %s", toIndex)
        toIndex = #self.privateList - 1
    end
    --立直只会有一次，立直之后是不能改了
    if data.is_li_zhi then
        self:SetIsLiZhi(true)
    end
    card = self.privateList[index]
    if card == nil then
        logWarn("card index error %s", index) 
        --容错处理
        if self.isShowHandCard then
            for i = #self.privateList, 1, -1 do
                if self.privateList[i].flag == flag then
                    index = i
                    card = self.privateList[index]
                    break
                end
            end
            if card == nil then
                local log_str = ""
                for i = #self.privateList, 1, -1 do
                    log_str = log_str .. self.privateList[i].flag .. ","
                end
                logError("Play card is nil %s, %s", flag, log_str)
            end
        else
            --自动模切，处理
            index = #self.privateList
            card = self.privateList[index]
        end
        --return
    end
    
    local cardFlag = card:GetFlag()
    if cardFlag == 0 then
        card:ChangeFlag(flag)
    else
        if cardFlag ~= flag then
            card:ChangeFlag(flag)
        end
    end
    if self.isOper then
        card:SetIsOper(false)
    end
    card:ShowCard(true)
    table.remove(self.privateList, index)
    local is_li_zhi_tag = data.is_li_zhi
    --已经立直了,检查下宣言牌有没有被抢走
    if self.isLiZhi and not data.is_li_zhi then
        local is_find = false
        for _, discard_card in ipairs(self.discardList) do
            if discard_card:GetIsLiZhi() then
                is_find = true
                break
            end
        end
        is_li_zhi_tag = not is_find
    end

    self:MoveToDiscard(card, is_li_zhi_tag)
    --翻转
    local command_game_data = GameHelper.GetCommandGameInfo(data)
    if (command_game_data and command_game_data.is_card_flipped)
    or (self.game_mode == EnumDefine.GameModeType.AK2P and data.is_jian_tao) then
        card:FlipZFormOrigin(true)
    end
    --其他玩家的牌不知道具体内容不需要排序
    local privateCount = #self.privateList
    local lastCard = self.privateList[privateCount]
    if lastCard ~= nil then--行动后移除特效
        lastCard:RemoveAllEffect()
    end
    if self.isSortCard and toIndex ~= nil and toIndex < privateCount then
        table.remove(self.privateList, privateCount)
        table.insert(self.privateList, toIndex, lastCard)
        self:SortHandCard(self.isShowHandCard)
        if self.isShowHandCard then
            if self.isSortAnim and (not self.isLook ) then
                self.timerTable:Append(function()
                    self:RepositionHandCard(true)
                end,self.delay_sort_card_time,1)
            else
                self:RepositionHandCard(true)
            end
        else
            --需要插入牌与牌之间
            if self.isSortAnim and (not self.isLook) then
                self.timerTable:Append(function()
                    self:RepositionHandByCard(lastCard, toIndex)
                end,self.delay_sort_card_time,1)
            else
                self:RepositionHandByCard(lastCard, toIndex)
            end
        end
    else
        self:SortHandCard(self.isShowHandCard or self.isShareHands)
        if self.isSortAnim and  (not self.isLook)  then
            self.timerTable:Append(function()
                self:RepositionHandCard(true)
            end,self.delay_sort_card_time,1)
        else
            self:RepositionHandCard(true)
        end
    end

    Event.Brocast(InternalEvt.player_play_action_done)
    return card, is_li_zhi_tag
end


--获取出的牌
function M:GetPlayCardIdx(flag, index)
    
    local card
    if index == nil then
        --服务器自动摸切
        if self.isShowHandCard then
            for i = #self.privateList, 1, -1 do
                if self.privateList[i].flag == flag then
                    index = i
                    break
                end
            end
        else
            index = #self.privateList
        end
    else
        if not self.isShowHandCard and self.is_disorder_play and not self.isLiZhi and index ~= #self.privateList then
            local len = #self.privateList
            len = len - 1 --排除掉最后一张，显示为模切
            if len < 1 then
                len = 1
            end
            index = math.random(1, len)
        else
            if self.isShowHandCard then
                --容错处理, 判断牌是否正确
                local hand_card = self.privateList[index]
                if hand_card ~= nil and hand_card:GetFlag() ~= flag then
                    for i = #self.privateList, 1, -1 do
                        if self.privateList[i].flag == flag then
                            index = i
                            break
                        end
                    end
                end
            end
        end
    end

    card = self.privateList[index]

    if card == nil then
        --容错处理
        if self.isShowHandCard then
            for i = #self.privateList, 1, -1 do
                if self.privateList[i].flag == flag then
                    index = i
                    card = self.privateList[index]
                    break
                end
            end
        else
            index = #self.privateList
            card = self.privateList[index]
        end
    end
    return card
end

function M:RemoveHandCard(cards, handIdxs)

    local max_count = self.game_mode == EnumDefine.GameModeType.TaiWan and 17 or 14
    local privateCount = #self.privateList
    local removeList = {}
    if self.isShowHandCard or self.is_kai_lizhi or self.isShareHands then
        for i = privateCount, 1 , -1 do
            local card = self.privateList[i]
            for _, flag in ipairs(cards) do
                if card.flag == flag then
                    table.remove(self.privateList, i)
                    table.insert(removeList, card)
                    table.remove(cards, _)
                    break
                end
            end
        end
    else
        --todo容错处理move_cards_pos可以不用传
        local remove_count = #cards
        if handIdxs ~= nil and #handIdxs == remove_count then
            if self.is_disorder_play then
                --随机取
                for i = 1, remove_count do
                    local idx = math.random(1, #self.privateList)
                    local card = self.privateList[idx]
                    table.insert(removeList, card)
                    table.remove(self.privateList, idx)
                end
            else
                --按真实位置取
                for i = privateCount, 1 , -1 do
                    local card = self.privateList[i]
                    for _, idx in ipairs(handIdxs) do
                        if idx <= 0 or idx > max_count then
                            logError("RemoveHandCard invalid ix idx = %s, idxs:%s", idx, TableUtil.ToString(handIdxs))
                        end
                        if idx == i then
                            table.insert(removeList, card)
                            table.remove(self.privateList, i)
                            break
                        end
                        
                    end 
                end
            end
            
        else
            for i = privateCount, 1 , -1 do
                local card = self.privateList[i]
                table.insert(removeList, card)
                table.remove(self.privateList, i)
                if #removeList >= remove_count then
                    break
                end
            end
        end
    end

    return removeList
end

function M:MoveToPublic(removeList, actionType, lastOutCard)

    if self.game_play == EnumDefine.GamePlayType.YouYou then
        for k,card in pairs(removeList or {}) do
            card:SetYouYouPublicCardDisable(false)
        end
    end

    --吃碰，把吃碰的牌夹在中间
    if self.game_mode == EnumDefine.GameModeType.TaiWan then
        for _, card in ipairs(removeList) do
            card:KillTweens()
            local publicCount = #self.publicList
            card:SetParent(self.publicNodeTaiWan)
            card:ChangeToLockView(false)
            local x, y, z = self:GetCurPublicPosTaiWan(false)
            if actionType == EMjActionType.ActionAnGang then
                --暗杠，全部牌扣起来
                card:SetLocalAngles(cache_vec3:Set(-180, 0, 0))
                if _ == 4 then
                    --第四张牌要放在第三张牌中间
                    x = x - GameParam.MjCardW * 2
                    y = y - GameParam.MjCardTH
                    card:UpdateCardNode(EMjTileNode.Public)
                    card:SetOnTop(true)
                else
                    card:UpdateCardNode(EMjTileNode.Public, true)
                end
            elseif actionType == EMjActionType.ActionMingGang then
                --明杠,
                if _ == 4 then
                    --第四张牌要放在第三张牌中间
                    x = x - GameParam.MjCardW * 2
                    y = y - GameParam.MjCardTH
                    card:SetOnTop(true)
                end
                card:UpdateCardNode(EMjTileNode.Public)
            else
                card:UpdateCardNode(EMjTileNode.Public)
            end

            card:ChangeToSmallTex()
            card:SetPos(cache_vec3:Set(x, y, z))
            table.insert(self.publicList, card)
        end
    else

        if actionType == EMjActionType.ActionAnGang then
            GameHelper.SortAnGangCards(removeList, true)
        end

        for _, card in ipairs(removeList) do
            card:KillTweens()
            local publicCount = #self.publicList
            card:SetParent(self.publicNode)
            card:ChangeToLockView(false)
            --碰的牌朝向上出牌的玩家
            local isHorizontal = false
            if card == lastOutCard then
                isHorizontal = true
                lastOutCard:SetIsHorizontal(true)
            end
            local x, y, z = self:GetCurPublicPos(isHorizontal)
            if actionType == EMjActionType.ActionAnGang then
                --第一张和最后一张都要翻过来
                if _ == 1 or _ == 4 then
                    card:SetLocalAngles(cache_vec3:Set(-180, 0, 0))
                    card:UpdateCardNode(EMjTileNode.Public, true)
                else
                    card:UpdateCardNode(EMjTileNode.Public)
                end
            else
                card:UpdateCardNode(EMjTileNode.Public)
            end
            card:ChangeToSmallTex()
            card:SetPos(cache_vec3:Set(x, y, z))
            table.insert(self.publicList, card)
        end
    end
    
    table.insert(self.groupList, {action = actionType, cards = removeList, out_card = lastOutCard})
end

function M:IsMenQing()
    local isMenQing = true
    for i, v in ipairs(self.groupList) do
        if v.action ~= EMjActionType.ActionAnGang then
            isMenQing = false
            break
        end
    end
    return isMenQing
end

function M:MoveBuGangToPublic(gangCard)

    if self.game_mode == EnumDefine.GameModeType.TaiWan then
        gangCard:SetParent(self.publicNodeTaiWan)
    else
        gangCard:SetParent(self.publicNode)
    end

    gangCard:ChangeToLockView(false)
    gangCard:UpdateCardNode(EMjTileNode.Public)
    
    --非台麻，补杠牌要横着放
    if self.game_mode ~= EnumDefine.GameModeType.TaiWan then
        gangCard:SetIsHorizontal(true)
    end

    if self.game_play == EnumDefine.GamePlayType.YouYou  then
        gangCard:SetYouYouPublicCardDisable(false)
    end

    gangCard:SetIsBuGang(true)
    gangCard:ChangeToSmallTex()
    --找到碰的那张牌
    local findPengCard
    local flag = gangCard:GetFlag()
    local realFlag = flag & 0xFF
    local idx = 1

    --台麻
    if self.game_mode == EnumDefine.GameModeType.TaiWan then
        local middle_idx = 0
        for _, card in ipairs(self.publicList) do
            --找到碰中间的牌
            if card:GetRealFlag() == realFlag then
                middle_idx = middle_idx + 1
                if middle_idx == 2 then
                    findPengCard = card
                    idx = _
                    break
                end
            end
        end
        if findPengCard == nil then
            logError("ActionBuGang flag is %s",tostring(flag))
            logError("ActionBuGang realFlag is %s",tostring(realFlag))
            logError("ActionBuGang findPengCard is nil")
        else
            table.insert(self.publicList, idx, gangCard)
            local pos = findPengCard:GetPos()
            pos.y = pos.y - GameParam.MjCardTH
            gangCard:SetPos(pos)
            gangCard:SetOnTop(true)
        end
    else
        for _, card in ipairs(self.publicList) do
            if card:GetRealFlag() == realFlag and card:GetIsHorizontal() then
                findPengCard = card
                idx = _
                break
            end
        end
        if findPengCard == nil then
            logError("ActionBuGang findPengCard is nil")
        else
            table.insert(self.publicList, idx, gangCard)
            local pos = findPengCard:GetPos()
            pos.z = pos.z - GameParam.MjCardW
            gangCard:SetPos(pos)
        end
    end
    for _, group_info in ipairs(self.groupList) do
        if group_info.action == EMjActionType.ActionPeng and group_info.cards[1]:GetRealFlag() == realFlag then
            table.insert(group_info.cards, gangCard)
            group_info.action = EMjActionType.ActionBuGang 
            break
        end
    end
end

function M:MoveToNorthNode(card)
    card:KillTweens()
    card:SetParent(self.northNode)
  
    card:ChangeToLockView(false)
    card:UpdateCardNode(EMjTileNode.Public)
    card:ChangeToSmallTex()
    local x, y, z = self:GetCurNorthPos()
    card:SetPos(cache_vec3:Set(x, y, z))
    table.insert(self.northList, card)
end

function M:MoveToHuaNode(card)
    card:KillTweens()
    card:SetParent(self.huaNode)
    card:ChangeToLockView(false)
    card:UpdateCardNode(EMjTileNode.Public)
    card:ChangeToSmallTex()
    local x,y,z = self:GetCurHuaPos()
    card:SetPos(cache_vec3:Set(x,y,z))
    table.insert(self.huaList,card)
end


function M:MoveToYouNode(card)
    card:KillTweens()
    card:SetParent(self.northNode)
    card:ChangeToLockView(false)
    card:UpdateCardNode(EMjTileNode.Public)
    card:ChangeToSmallTex()
    local x,y,z = self:GetCurYouPos()
    card:SetPos(cache_vec3:Set(x,y,z))
    table.insert(self.youList,card)
end


function M:GetLastActionOutCard()
    local group_info = self.groupList[#self.groupList]
    if group_info.action == EMjActionType.ActionBuGang then
        return group_info.cards[4], EMjActionType.ActionBuGang
    else
        return group_info.out_card, group_info.action
    end
end

--[[
    动作 碰 杠 吃
]]
function M:ActionChi(actionType, flag, handIdxs, lastOutCard, group_cards)
    self.lastAction = actionType
    self:UpdateZhenTingOnAction(actionType)

    if self.zhentingType == EMjZhenTingType.TongXun then
        self.zhentingType = EMjZhenTingType.None
    end
    
    --移除手上的牌到publicnode
    local cards = {}
    for i = #group_cards, 1, -1 do
        table.insert(cards, group_cards[i])
    end

    local removeList = self:RemoveHandCard(cards, handIdxs)

    if not self.isShowHandCard then
        for i = 1, #cards do
            removeList[i]:ChangeFlag(cards[i])
        end
    end
    --吃永远是上家
    if self.game_mode == EnumDefine.GameModeType.TaiWan then
        table.insert(removeList,2,lastOutCard)
        local fist_card = removeList[1]
        local last_card = removeList[3]
        --排序
        if last_card:GetRealFlag() < fist_card:GetRealFlag() then
            removeList[1] = last_card
            removeList[3] = fist_card
        else
            removeList[3] = last_card 
            removeList[1] = fist_card
        end
    else
        table.insert(removeList, lastOutCard)
    end

    self:UpdateHandIndex()
    self:MoveToPublic(removeList, actionType, lastOutCard)
    self:UpdateHandsState(actionType, flag)
    self.last_chi_flag = flag
    Event.Brocast(InternalEvt.show_action_chi, self, removeList, actionType, lastOutCard)
    self:RepositionHandCard(true)
    self:UpdateGuoShuiPos()
    return removeList
end

function M:ActionPeng(flag, handIdxs, lastOutCard, outSeatType, group_cards)
    self.lastAction = EMjActionType.ActionPeng
    self:UpdateZhenTingOnAction(EMjActionType.ActionPeng)

    local cards = {}
    for _, flag in ipairs(group_cards) do
        table.insert(cards, flag)
    end
    --移除手上的牌到publicnode
    local removeList = self:RemoveHandCard(cards, handIdxs)
    if not self.isShowHandCard then
        for i = 1, #cards do
            removeList[i]:ChangeFlag(cards[i])
        end
    end
    if outSeatType == EMjSeatType.MST_FORMER then
        table.insert(removeList, lastOutCard)
    elseif outSeatType == EMjSeatType.MST_LATTER then
        table.insert(removeList, 1, lastOutCard)
    else
        table.insert(removeList, 2, lastOutCard)
    end

    self:UpdateHandIndex()
    self:MoveToPublic(removeList, EMjActionType.ActionPeng, lastOutCard)
    self:UpdateHandsState(EMjActionType.ActionPeng, flag)
    Event.Brocast(InternalEvt.show_action_peng, self, removeList, lastOutCard)
    self:RepositionHandCard(true)
    self:UpdateGuoShuiPos()
    return removeList
end

--[[
    补杠,碰了以后再摸到一张牌,摸到的牌横着放到碰牌中横牌的上面
]]
function M:ActionBuGang(flag, handIdxs)

    local realFlag = flag & 0xFF
    self.lastAction = EMjActionType.ActionBuGang
    self:UpdateZhenTingOnAction(EMjActionType.ActionBuGang)

    --移除手上的牌到publicnode
    local removeList = self:RemoveHandCard({flag}, handIdxs)
    if not self.isShowHandCard and not self.isShareHands then
        for i = 1, #removeList do
            removeList[i]:ChangeFlag(flag)
            if self.game_play == EnumDefine.GamePlayType.YouYou then
               --youyou麻将需要更新牌的颜色，因为手牌可能是禁用的，但是可以补杠的操作
               removeList[i]:SetYouYouPublicCardDisable(false)
            end
        end
    end
    self:UpdateHandIndex()
    
    local is_bleed_hu = self:GetHasHu()
    if not is_bleed_hu then
        --这里判断补杠是否能解除过水
        local ting_list
        for _, info in ipairs(self.in_ting_info or {}) do
            if realFlag == (info.discard_card & 0xFF) then
                ting_list = info.ting_list
                break
            end
        end

        self.ting_list = ting_list
        if ting_list == nil then
            if self.isGuoShui then
                self:UpdateGuoShui(false)
            end
        end

        --过水--
        if self.isGuoShui then
            --如果当前是过水状态，现在判断打出的牌，是否能解除过水
            local is_guo_shui = false
            for _, ting_info in ipairs(ting_list or {}) do
                if realFlag == (ting_info.ting_card & 0xFF) then --打出的牌是听的牌
                    is_guo_shui = true
                    break
                end
            end
            
            self:UpdateGuoShui(is_guo_shui)
            for _, ting_info in ipairs(ting_list or {}) do
                ting_info.is_guo_shui = is_guo_shui
            end
        end
    end

    local gangCard = removeList[1]
    self:MoveBuGangToPublic(gangCard)

    self:UpdateHandsState(EMjActionType.ActionBuGang, flag)
    self.lastBuGangCard = gangCard
    --直接排序手牌
    self:SortHandCard(self.isShowHandCard or self.isShareHands)
    self:RepositionHandCard(true)
    Event.Brocast(InternalEvt.show_action_bugang, self, removeList, gangCard)
    return removeList
end

--[[
    明杠，手上有一组暗刻，别人打出一张
]]
function M:ActionMingGang(flag, handIdxs, lastOutCard, outSeatType, group_cards)
    self.lastAction = EMjActionType.ActionMingGang
    self:UpdateZhenTingOnAction(EMjActionType.ActionMingGang)

    local cards = {}
    for _, card in ipairs(group_cards) do
        table.insert(cards, card)
    end
    local removeList = self:RemoveHandCard(cards, handIdxs)
    if not self.isShowHandCard and not self.isShareHands then
        for i = 1, #removeList do
            removeList[i]:ChangeFlag(cards[i])
        end
    end
    self:UpdateHandIndex()

    if outSeatType == EMjSeatType.MST_FORMER then
        table.insert(removeList, lastOutCard)
    elseif outSeatType == EMjSeatType.MST_LATTER then
        table.insert(removeList, 1, lastOutCard)
    else
        table.insert(removeList, 3, lastOutCard)
    end
    self:MoveToPublic(removeList, EMjActionType.ActionMingGang, lastOutCard)

    self:UpdateHandsState(EMjActionType.ActionMingGang, flag)
    --直接排序手牌
    self:SortHandCard(self.isShowHandCard or self.isShareHands)
    self:RepositionHandCard(true)
    self:UpdateGuoShuiPos()
    Event.Brocast(InternalEvt.show_action_minggang, self, removeList)
    return removeList
end

--[[
    暗杠，手上有四张
]]
function M:ActionAnGang(flag, handIdxs, group_cards)

    self.lastAction = EMjActionType.ActionAnGang
    self:UpdateZhenTingOnAction(EMjActionType.ActionAnGang)

    local cards = {flag}
    for _, card in ipairs(group_cards) do
        table.insert(cards, card)
    end

    local removeList = self:RemoveHandCard(cards, handIdxs)
    if not self.isShowHandCard and not self.is_kai_lizhi and not self.isShareHands then
        for i = 1, #removeList do
            removeList[i]:ChangeFlag(cards[i])
        end
    end

    --暗杠中有红宝牌需要放中间
    for __, card in ipairs(removeList) do
        if GameHelper.IsChiBaoPai(card:GetFlag()) and (__ ~= 2 or __ ~= 3) then
            local swap_card = removeList[2]
            removeList[2] = card
            removeList[__] = swap_card
            break
        end
    end
    self:UpdateHandIndex()
    self:MoveToPublic(removeList, EMjActionType.ActionAnGang)
    self:UpdateHandsState(EMjActionType.ActionAnGang, flag)
    --直接排序手牌
    self:SortHandCard(self.isShowHandCard or self.is_kai_lizhi or self.isShareHands)
    self:RepositionHandCard(true)
    self:UpdateGuoShuiPos()
    self.lastAnGangCard = removeList[1]
    Event.Brocast(InternalEvt.show_action_angang, self, removeList)
    return removeList
end

function M:ActionPullNorth()
    self.lastAction = EMjActionType.ActionPullNorth
    local flags = {GameHelper.GetNorth()}
    local removeList = self:RemoveHandCard(flags)
    if not self.isShowHandCard and not self.is_kai_lizhi and not self.isShareHands then
        for i = 1, #removeList do
            removeList[i]:ChangeFlag(flags[i])
        end
    end
    self:UpdateHandIndex()

    --move to northNode
    local card = removeList[1]
    self:MoveToNorthNode(card)
    self:UpdateHandsState(EMjActionType.ActionPullNorth, flags[1])
    --直接排序手牌
    self:SortHandCard(self.isShowHandCard or self.is_kai_lizhi or self.isShareHands)
    self:RepositionHandCard(true)

    Event.Brocast(InternalEvt.show_action_pull_north, self, removeList)
    self:UpdateXiangInOutCard(97)
    return removeList
end

function M:ActionPullYou()
    self.lastAction = EMjActionType.ActionPullYou
    local flags = {GameHelper.GetYou()}
    local removeList = self:RemoveHandCard(flags)
    if not self.isShowHandCard and not self.is_kai_lizhi then
        for i = 1, #removeList do
            removeList[i]:ChangeFlag(flags[i])
            removeList[i]:SetYouYouPublicCardDisable(false)
        end
    end

    self:UpdateHandIndex()
    local card = removeList[1]
    self:MoveToYouNode(card)
    self:UpdateHandsState(EMjActionType.ActionPullYou, flags[1])
    self:SortHandCard(self.isShowHandCard or self.is_kai_lizhi or self.isShareHands)
    self:RepositionHandCard(true)
    Event.Brocast(InternalEvt.show_action_pull_you, self, removeList)
    return removeList
end

--[[
    胡牌显示牌
]]
function M:ActionZiMo(hand_cards, card)
    -- 怒涛和逃杀在自摸后保留舍牌振听，同巡振听仍由通用动作逻辑处理。
    if self.game_mode ~= EnumDefine.GameModeType.Bleed and self.game_mode ~= EnumDefine.GameModeType.Purgatory then
        if self.zhentingType ~= EMjZhenTingType.None then
            self:UpdateZhenTing(EMjZhenTingType.None)
        end
    end
 
    self:UpdateZhenTingOnAction(EMjActionType.ActionZiMo)

    self.zimoNetCardFlag = card
    self.lastAction = EMjActionType.ActionZiMo
    if self.isShowHandCard or self.is_kai_lizhi then
        self.huCard = self.lastDrawCard
        return
    end
    
    if hand_cards == nil then
        if self.game_mode == EnumDefine.GameModeType.Bleed or self.game_mode == EnumDefine.GameModeType.Purgatory then
            -- 连续和牌不摊开手牌，空手牌广播只用本次摸到的牌记录自摸。
            self:UpdateHandsState(EMjActionType.ActionZiMo)
            if self.lastDrawCard == nil then
                self.lastDrawCard = self.privateList[#self.privateList]
            end
            self.huCard = self.lastDrawCard
            self.lastDrawCard:ChangeFlag(card)
            return
        end
        logError("ActionZiMo hand_cards is nil")
        return
    end

    local hand_len = #hand_cards
    if hand_len  ~= #self.privateList then
        logError("ActionZiMo len is not eq? %s,%s", hand_len, #self.privateList)
        return
    end
    --把胡的牌移除来放到最后
    local is_find = false
    for _, flag in ipairs(hand_cards) do
        if flag == card then
            is_find = true
            table.remove(hand_cards, _)
            break
        end
    end
    if not is_find then
        logError("ActioNZiMo not find card %s, hands:%s", card, TableUtil.ToString(hand_cards))
    end
    GameHelper.SortHands(hand_cards)
    for i = 1, (hand_len - 1) do
        self.privateList[i]:ChangeFlag(hand_cards[i])
    end
    self:UpdateHandsState(EMjActionType.ActionZiMo)
    self.lastDrawCard:ChangeFlag(card)
    self.huCard = self.lastDrawCard
    self.isShowHandCard = true
end

-- 记录荣和牌，普通玩法有完整手牌时再摊牌。
function M:ActionChiHu(hand_cards, huCard,huFlag)
    self.zimoNetCardFlag  = huFlag
    if self.zhentingType ~= EMjZhenTingType.None then
        self:UpdateZhenTing(EMjZhenTingType.None)
    end
    self.lastAction = EMjActionType.ActionChiHu
    if self.isShowHandCard or self.is_kai_lizhi then
        self.huCard = huCard
        return
    end

    if FunctionUtil.IsLuaNil(hand_cards) then
        if self.game_mode == EnumDefine.GameModeType.Bleed or self.game_mode == EnumDefine.GameModeType.Purgatory then
            -- 连续和牌的荣和只引用牌河里的放铳牌，继续保留手牌。
            self:UpdateHandsState(EMjActionType.ActionChiHu)
            self.huCard = huCard
            return
        end
        logError("ActionChiHu hand_cards is nil")
        return
    end
    local hand_len = #hand_cards
    local privateList = self.game_mode == EnumDefine.GameModeType.Seventeen and self.privateListSeventeen or self.privateList
    if hand_len ~= #privateList then
        logError("ActionChiHu len is not eq? %s,%s", hand_len, #privateList)
        return
    end
    GameHelper.SortHands(hand_cards)
    for i = 1, hand_len do
        privateList[i]:ChangeFlag(hand_cards[i])
    end
    self:UpdateHandsState(EMjActionType.ActionChiHu)
    self.huCard = huCard
    self.isShowHandCard = true
end

function M:ActionKaiLiZhi(hand_cards, is_replay, out_flag)
    if self.is_kai_lizhi then
        return
    end
    self.is_kai_lizhi = true
    if not is_replay and not self.isShowHandCard and hand_cards ~= nil then
        --去掉out_flag
        for _, flag in ipairs(hand_cards) do
            if out_flag == flag then
                table.remove(hand_cards, _)
                break
            end
        end
        local hand_len = #hand_cards
        if hand_len ~= #self.privateList then
            logError("ActionKaiLiZhi len is not eq? %s,%s", hand_len, #self.privateList)
            return
        end
        GameHelper.SortHands(hand_cards)
        for i = 1, hand_len do
            self.privateList[i]:ChangeFlag(hand_cards[i])
        end
    end
    if self.isLook then
        self:MoveToPrivateNode()
    end
    self:PushHandCard(true)
end

function M:ActionBuHua(huaFlags,handIdxs)
    log("-------do this---------------")
    self.lastAction = EMjActionType.ActionBuHua

    local removeList = self:RemoveHandCard(huaFlags,handIdxs)
    if not self.isShowHandCard then
        for i = 1,#removeList do
            removeList[i]:ChangeFlag(huaFlags[i])
        end
    end

    table.sort(removeList,function (a,b)
        return a:GetFlag() < b:GetFlag()
    end)

    self:UpdateHandIndex()
    for _,card in pairs(removeList or {}) do
        self:MoveToHuaNode(card)
        self:UpdateHandsState(EMjActionType.ActionBuHua,huaFlags[_])
    end
    self:SortHandCard(self.isShowHandCard or self.is_kai_lizhi)
    self:RepositionHandCard(true)

    Event.Brocast(InternalEvt.show_action_bu_hua, self, removeList)
    return removeList
end


function M:ActionQiangHuaHu(hand_cards,huCard)

    self.lastAction = EMjActionType.ActionQiangHuaHu
    self.huCard = huCard
    self:UpdateHandsState(EMjActionType.ActionQiangHuaHu)
    Event.Brocast(InternalEvt.show_action_qiang_hua_hu, self)
end

function M:RemoveAllEffect( ... )
    self:RemoveCallLizhiEffect()
    self:RemoveCanLizhiEffect()
end

function M:ActionGameEnd(hand_cards)
    self.isActionEnd = true
    self:RemoveAllEffect()
    if self.isShowHandCard then
        return
    end
    self:ShowHandCardWithLastCard(hand_cards, hand_cards[#hand_cards])
end

-- 结算时重连调用
function M:ShowSeventeenHandCard(hand_cards)
    if self.isShowHandCard then
        logError("ShowHandCard alreay show.")
        return
    end
    if FunctionUtil.IsLuaNil(hand_cards) then
        logError("ActionGameEnd hand_cards is nil")
        return
    end

    local hand_len = #hand_cards
    if hand_len ~= #self.privateListSeventeen then
        logError("ActionGameEnd len is not eq? %s,%s", hand_len, #self.privateListSeventeen)
        return
    end
    GameHelper.SortHands(hand_cards)
    for i = 1, hand_len do
        self.privateListSeventeen[i]:ChangeFlag(hand_cards[i])
    end
    self.isShowHandCard = true
end

function M:ShowHandCard(hand_cards)
    if self.isShowHandCard then
        logError("ShowHandCard alreay show.")
        return
    end
    if FunctionUtil.IsLuaNil(hand_cards) then
        logError("ActionGameEnd hand_cards is nil")
        return
    end

    local hand_len = #hand_cards
    if hand_len ~= #self.privateList then
        logError("ActionGameEnd len is not eq? %s,%s", hand_len, #self.privateList)
        return
    end
    GameHelper.SortHands(hand_cards)
    for i = 1, hand_len do
        self.privateList[i]:ChangeFlag(hand_cards[i])
    end
    self.isShowHandCard = true
end

function M:ShowHandCardWithLastCard(arg_hand_cards, card)

    --断线重连bug，zimo糊card被移除 --fix 10001 
    local hand_cards = TableUtil.CloneTable(arg_hand_cards)

    if self.isShowHandCard then
        logError("ShowHandCard alreay show.")
        return
    end

    local hand_len = #hand_cards
    if hand_len  ~= #self.privateList then
        logError("ShowHandCardZiMo len is not eq? %s,%s", hand_len, #self.privateList)
        return
    end
    
    --把胡的牌移除来放到最后
    local is_find = false
    for _, flag in ipairs(hand_cards) do
        if flag == card then
            is_find = true
            ----fix 10001
            table.remove(hand_cards, _)
            break
        end
    end
    if not is_find then
        logError("ShowHandCardZiMo not find card %s, hands:%s", card, TableUtil.ToString(hand_cards))
    end
    self:RemoveAllEffect()
    GameHelper.SortHands(hand_cards)
    for i = 1, (hand_len - 1) do
        self.privateList[i]:ChangeFlag(hand_cards[i])
    end
    self.lastDrawCard = self.privateList[hand_len]
    self.lastDrawCard:ChangeFlag(card)
end

--[[
    将一张牌移动到最后， 一般是断线重连的时候 把胡的牌放移动到最后
]]
function M:MoveCardToLast(flag)
    local find_idx
    local find_card
    for _, card in ipairs(self.privateList) do
        if flag == card:GetFlag() then
            find_idx = _
            find_card = card
            break
        end
    end
    if find_idx ~= nil then
        table.remove(self.privateList, find_idx)
        table.insert(self.privateList, find_card)
        self:UpdateHandIndex()
        self:RepositionHandCard(false)
    else
        logError("MoveCardToLast find_idx is nil %s", flag)
    end

    return find_card
end

--[[
    自摸牌保证到最后一张
]]
function M:ShowHandCardZiMo(hand_cards, card)
    self:ShowHandCardWithLastCard(hand_cards, card)
    self.huCard = self.lastDrawCard
    self.isShowHandCard = true
end

function M:KeepLastDrawCardSpace()
    local hand_count = #self.privateList
    if hand_count < 2 then
        return
    end

    local last_sec_card = self.privateList[hand_count - 1]
    local last_card = self.privateList[hand_count]
    local last_sec_card_pos = last_sec_card:GetPos()
    cache_vec3:Set(last_sec_card_pos.x + GameParam.MjCardW + GameParam.DrawOffsetDis, last_sec_card_pos.y, last_sec_card_pos.z)
    last_card:SetPos(cache_vec3)
end

function M:RevertLastDrawCardSpace()
    local hand_count = #self.privateList
    if hand_count < 2 then
        return
    end

    local last_sec_card = self.privateList[hand_count - 1]
    local last_card = self.privateList[hand_count]
    local last_sec_card_pos = last_sec_card:GetPos()
    cache_vec3:Set(last_sec_card_pos.x + GameParam.MjCardW, last_sec_card_pos.y, last_sec_card_pos.z)
    last_card:SetPos(cache_vec3)
end

--[[
    给弃牌和附露的牌做一些变色标记
]]
function M:SignCardsByFlag(isSign, realFlag,check_private)
    for _, card in ipairs(self.publicList) do
        local curSign = false
        if isSign then
            if card:GetRealFlag() == realFlag then
                curSign = true
            end
        end
        card:SetIsSign(curSign)
    end

    for _, card in ipairs(self.discardList) do
        local curSign = false
        if isSign then
            if card:GetRealFlag() == realFlag then
                curSign = true
            end
        end
        card:SetIsSign(curSign)
    end

    --手牌的需要sign
    if check_private then
        for _,card in ipairs(self.privateList or {}) do
            local curSign = false
            if isSign then
                if card:GetRealFlag() == realFlag then
                    curSign = true
                end
            end
            card:SetIsSign(curSign)
        end
    else
        for _,card in ipairs(self.privateList or {}) do
            card:SetIsSign(false)
        end
    end
    
    for _,card in ipairs(self.northList or {}) do
        local curSign = false
        if isSign then
            if card:GetRealFlag() == realFlag then
                curSign = true
            end
        end
        card:SetIsSign(curSign)
    end


    for _,card in ipairs(self.youList or {}) do
        local curSign = false
        if isSign then
            if card:GetRealFlag() == realFlag then
                curSign = true
            end
        end
        card:SetIsSign(curSign)
    end

    for _,card in ipairs(self.huaList or {}) do
        local curSign = false
        if isSign then
            if card:GetRealFlag() == realFlag then
                curSign = true
            end
        end
        card:SetIsSign(curSign)
    end
end

--[[
    获取一张自动出牌
]]
function M:GetAutoOutCard()
    for i = #self.privateList, 1, -1 do
        local card = self.privateList[i]
        if not card.disable then
            return card
        end
    end
end

--[[
    悠悠麻将获取一张自动出牌
]]
function M:GetYouYouAutoOutCard()
    for i = #self.privateList,1,-1 do
        local card = self.privateList[i]
        if (not card.disable) and (not card:IsYouFlag()) then
            return card
        end
    end
end

--[[
    其他玩家出牌的时候更新下听牌的信息（数量）
    last_draw_real_flag：最后一张当前视角的摸牌
]]
function M:UpdateTingInOtherOutCard(flag,hidden_reduce, last_draw_real_flag)

    local realFlag = flag & 0xFF
    if (not self.isLook) then 
        --这里只更新别人的 self.kai_lizhi_ting_info 此时和ting_list 画等号
        if self.kai_lizhi_ting_info then
            if hidden_reduce then
                for _, info in ipairs(self.kai_lizhi_ting_info) do
                    local tingRealFlag = info.ting_card & 0xFF
                    if tingRealFlag == realFlag  then
                        info.left_num = info.left_num - 1
                        if info.left_num < 0 then
                            info.left_num = 0
                        end
                        break
                    end
                end
            elseif last_draw_real_flag then
                 --这里如果出的牌不是摸的牌，且摸的牌又在铳牌中，需要-1
                for _, info in ipairs(self.kai_lizhi_ting_info) do
                    local tingRealFlag = info.ting_card & 0xFF
                    if tingRealFlag == last_draw_real_flag  then
                        info.left_num = info.left_num - 1
                        if info.left_num < 0 then
                            info.left_num = 0
                        end
                        break
                    end
                end
            end
            return
        end
    end

    if self.ting_list == nil then
        return
    end

    for _, info in ipairs(self.ting_list) do
        local tingRealFlag = info.ting_card & 0xFF
        if tingRealFlag == realFlag then
            info.left_num = info.left_num - 1
            if info.left_num < 0 then
                info.left_num = 0
            end
            break
        end
    end
end

function M:ReduceTingCardNum(realFlag, num)
    for _, info in ipairs(self.ting_list) do
        if (info.ting_card & 0xFF) == realFlag then
            info.left_num = info.left_num - num
            if info.left_num < 0 then
                info.left_num = 0
            end
            break
        end
    end
end

function M:UpdateTingInOtherAction(action, flag)
    
    if self.ting_list == nil then
        return
    end
    local realFlag = flag & 0xFF
    
    if GameHelper.IsActionChi(action) then
        if action == EMjActionType.ActionZuoChi then
            self:ReduceTingCardNum(realFlag + 1, 1)
            self:ReduceTingCardNum(realFlag + 2, 1)
        elseif action == EMjActionType.ActionZhongChi then
            self:ReduceTingCardNum(realFlag - 1, 1)
            self:ReduceTingCardNum(realFlag + 1, 1)
        elseif action == EMjActionType.ActionYouChi then
            self:ReduceTingCardNum(realFlag - 2, 1)
            self:ReduceTingCardNum(realFlag - 1, 1)
        end
    elseif action == EMjActionType.ActionPeng then
        self:ReduceTingCardNum(realFlag, 2)
    elseif action == EMjActionType.ActionBuGang then
        self:ReduceTingCardNum(realFlag, 1)
    elseif action == EMjActionType.ActionMingGang then
        self:ReduceTingCardNum(realFlag, 3)
    elseif action == EMjActionType.ActionAnGang then
        self:ReduceTingCardNum(realFlag, 4)
    elseif action == EMjActionType.ActionPullNorth then
        self:ReduceTingCardNum(GameHelper.GetNorth(), 1)
    end
end

--[[
    自己出牌后判断下振听信息
    --is_ting_card_out : 是否打出听牌的牌
]]
function M:UpdateTingInOutCard(flag,is_look_player_out)
    local realFlag = flag & 0xFF

    --台麻
    if self.game_mode == EnumDefine.GameModeType.TaiWan then

        if self.in_ting_info == nil then
            if self.is_xuan_gao_ting then
                if self.ting_list ~= nil then

                    local is_guo_shui = false
                    for _, ting_info in ipairs(self.ting_list) do
                        if realFlag == (ting_info.ting_card & 0xFF) then --打出的牌是听的牌
                            is_guo_shui = true
                            break
                        end
                    end
                    self:UpdateGuoShui(is_guo_shui)
                end
            else
                if self.isGuoShui then
                    self:UpdateGuoShui(false)
                end
                self.ting_list = nil
            end
            return
        end

        local ting_list
        for _, info in ipairs(self.in_ting_info) do
            if realFlag == (info.discard_card & 0xFF) then
                ting_list = info.ting_list
                break
            end
        end

        self.in_ting_info = nil
        self.ting_list = ting_list
        if ting_list == nil then
            if self.isGuoShui then
                self:UpdateGuoShui(false)
            end
            return
        end

        if self.isGuoShui then
            --如果当前是过水状态，现在判断打出的牌，是否能解除过水
            local is_guo_shui = false
            for _, ting_info in ipairs(ting_list) do
                if realFlag == (ting_info.ting_card & 0xFF) then --打出的牌是听的牌
                    is_guo_shui = true
                    break
                end
            end
            self:UpdateGuoShui(is_guo_shui)

        else

            local is_guo_shui = false
            for _, ting_info in ipairs(ting_list) do
                if ting_info.is_guo_shui then
                    is_guo_shui = true
                    break
                end
            end

            if not is_guo_shui then
                --在判断下当前打出的牌是否造成过水
                for _, ting_info in ipairs(ting_list) do
                    if realFlag == (ting_info.ting_card & 0xFF) then
                        is_guo_shui = true
                        break
                    end
                end
            end
            
            self:UpdateGuoShui(is_guo_shui)
        end
    elseif self.game_play == EnumDefine.GamePlayType.YouYou then

        --悠悠麻将没有立直振听
        if self.in_ting_info == nil then
            if self.isLiZhi or self.is_xuan_gao_ting then
                if self.ting_list ~= nil then
                    --更新下听牌的数量
                    local is_zhen_ting = false
                    for _, ting_info in ipairs(self.ting_list) do
                        if realFlag == (ting_info.ting_card & 0xFF) then
                            ting_info.left_num = ting_info.left_num - 1
                            if ting_info.left_num < 0 then
                                ting_info.left_num = 0
                            end
                            is_zhen_ting = true
                        end
                    end
                    if is_zhen_ting then
                        self:UpdateZhenTing(EMjZhenTingType.TongXun)
                    else
                        self:UpdateZhenTing(EMjZhenTingType.None)
                    end
                end
            else
                if self.ting_list ~= nil then
                    self.ting_list = nil
                end

                if self.zhentingType ~= EMjZhenTingType.None then
                    self:UpdateZhenTing(EMjZhenTingType.None)
                end
            end
            return
        end

        local ting_list
        for _, info in ipairs(self.in_ting_info) do
            if realFlag == (info.discard_card & 0xFF) then
                ting_list = info.ting_list
                break
            end
        end

        self.in_ting_info = nil
        self.ting_list = ting_list
        if ting_list ~= nil then
            --更新下听牌的数量
            for _, ting_info in ipairs(ting_list) do
                if realFlag == (ting_info.ting_card & 0xFF) then
                    if not is_look_player_out then --玩家自己出的牌 
                        ting_info.left_num = ting_info.left_num - 1
                        if ting_info.left_num < 0 then
                            ting_info.left_num = 0
                        end
                    end
                  
                end
            end

            local is_zhen_ting = false
            for _, ting_info in ipairs(ting_list) do
                if ting_info.is_zhen_ting then
                    is_zhen_ting = true
                    break
                end
            end

            if not is_zhen_ting then
                for _, ting_info in ipairs(ting_list) do
                    if realFlag == (ting_info.ting_card & 0xFF) then
                        is_zhen_ting = true
                        break
                    end
                end
            end

            if is_zhen_ting then
                self:UpdateZhenTing(EMjZhenTingType.TongXun)
            else
                if self.zhentingType ~= EMjZhenTingType.None then
                    self:UpdateZhenTing(EMjZhenTingType.None)
                end
            end
        else
            if self.zhentingType ~= EMjZhenTingType.None then
                self:UpdateZhenTing(EMjZhenTingType.None)
            end
        end
    else
        --立直后不會再同步in_ting_info,或者已经糊过了，不会再更新in_ting_info
        if self.in_ting_info == nil then
            if self.is_real_lizhi or (self.game_mode == EnumDefine.GameModeType.AK2P and self.is_xuan_gao_ting) or self:GetHasHu() then
                if self.ting_list ~= nil then
                    --更新下听牌的数量
                    local is_zhen_ting = false
                    for _, ting_info in ipairs(self.ting_list) do
                        if realFlag == (ting_info.ting_card & 0xFF) then
                            -- 十七步自己出牌不会减少数量
                            if self.game_mode ~= EnumDefine.GameModeType.Seventeen then
                                ting_info.left_num = ting_info.left_num - 1
                                if ting_info.left_num < 0 then
                                    ting_info.left_num = 0
                                end
                            end
                            is_zhen_ting = true
                        end
                    end

                    if is_zhen_ting and self.zhentingType ~= EMjZhenTingType.ShePai then
                        self:UpdateZhenTing(EMjZhenTingType.LiZhi)
                    end
                end
            else
                if self.ting_list ~= nil then
                    if self.zhentingType ~= EMjZhenTingType.None then
                        self:UpdateZhenTing(EMjZhenTingType.None)
                    end
                    self.ting_list = nil
                end
            end
            return
        end

        local ting_list
        for _, info in ipairs(self.in_ting_info) do
            if realFlag == (info.discard_card & 0xFF) then
                ting_list = info.ting_list
                break
            end
        end

        self.in_ting_info = nil
        self.ting_list = ting_list
        if ting_list == nil then
            if self.zhentingType ~= EMjZhenTingType.None then
                self:UpdateZhenTing(EMjZhenTingType.None)
            end
        else
            --更新下听牌的数量
            for _, ting_info in ipairs(ting_list) do
                if realFlag == (ting_info.ting_card & 0xFF) then
                    if not is_look_player_out then --玩家自己出的牌 
                        ting_info.left_num = ting_info.left_num - 1
                        if ting_info.left_num < 0 then
                            ting_info.left_num = 0
                        end
                    end
                end
            end
            local is_zhen_ting = false
            for _, ting_info in ipairs(ting_list) do
                if ting_info.is_zhen_ting then
                    is_zhen_ting = true
                    break
                end
            end

            if not is_zhen_ting then
                --在判断下当前打出的牌是否造成振听
                for _, ting_info in ipairs(ting_list) do
                    if realFlag == (ting_info.ting_card & 0xFF) then
                        is_zhen_ting = true
                        break
                    end
                end
            end
            if is_zhen_ting then
                if self.is_real_lizhi and self.zhentingType ~= EMjZhenTingType.ShePai then
                    self:UpdateZhenTing(EMjZhenTingType.LiZhi)
                else
                    self:UpdateZhenTing(EMjZhenTingType.ShePai)
                end
            else
                if self.zhentingType ~= EMjZhenTingType.None then
                    self:UpdateZhenTing(EMjZhenTingType.None)
                end
            end
        end
    end
end

--自摸的时候已经确定了听什么牌了
function M:MakeSureBleedTingList(hucard)
    if self.ting_list == nil or #self.ting_list <= 0 then
        local ting_list
        local realFlag = hucard & 0xFF
        for _, info in ipairs(self.in_ting_info or {}) do
            if realFlag == (info.discard_card & 0xFF) then
                ting_list = info.ting_list
                break
            end
        end
        self.ting_list = ting_list
    end
    self.in_ting_info = nil
end


function M:UpdateTingInLiZhi()
    -- if self.ting_list ~= nil then
    --     --更新下听牌的数量
    --     local is_zhen_ting = false
    --     for _, ting_info in ipairs(self.ting_list) do
    --         ting_info.is_wu_yi = false
    --     end
    -- end
end

function M:GetTingList()
    return self.ting_list
end

--[[
    只会在开始的是调用一次
]]
function M:SetTingList(ting_list)
    self.ting_list = ting_list
end

function M:SetTingListOnReconnect(ting_list, is_li_zhi_zhen_ting, is_tong_xun_zhen_ting, is_qi_pai_zhen_ting,is_guo_shui)
    self.ting_list = ting_list
    --判斷是否有振聽
    --isLiZhi
    local is_zhen_ting = false
    for _, ting_info in ipairs(ting_list) do
        if ting_info.is_zhen_ting then
            is_zhen_ting = true
            break
        end
    end

    if is_zhen_ting then
        if is_li_zhi_zhen_ting then
            self:UpdateZhenTing(EMjZhenTingType.LiZhi)
        elseif is_qi_pai_zhen_ting then
            self:UpdateZhenTing(EMjZhenTingType.ShePai)
        else
            self:UpdateZhenTing(EMjZhenTingType.TongXun)
        end
    end
    self:UpdateGuoShui(is_guo_shui)
end

function M:SetNoTingZhenTing(is_li_zhi_zhen_ting, is_tong_xun_zhen_ting, is_qi_pai_zhen_ting)

    if is_li_zhi_zhen_ting then
        self:UpdateZhenTing(EMjZhenTingType.LiZhi)
    elseif is_qi_pai_zhen_ting then
        self:UpdateZhenTing(EMjZhenTingType.ShePai)
    elseif  is_tong_xun_zhen_ting then
        self:UpdateZhenTing(EMjZhenTingType.TongXun)
    end
end

--[[
    服务器下发更新
]]
function M:UpdateTongXunZhenTing()
    if self.ting_list == nil then
        logError("UpdateTongXunZhenTing ting_list is nil")
        return
    end
    for _, ting_info in ipairs(self.ting_list) do
        ting_info.is_zhen_ting = true
    end

    if self.game_play ==  EnumDefine.GamePlayType.YouYou then
        self:UpdateZhenTing(EMjZhenTingType.TongXun)
    else
        if self.isLiZhi and self.zhentingType ~= EMjZhenTingType.ShePai then
            self:UpdateZhenTing(EMjZhenTingType.LiZhi)
        elseif self:GetHasHu() and self.zhentingType ~= EMjZhenTingType.ShePai then
            self:UpdateZhenTing(EMjZhenTingType.LiZhi)
        elseif self.zhentingType ~= EMjZhenTingType.ShePai then
            self:UpdateZhenTing(EMjZhenTingType.TongXun)
        end
    end
end


--台麻，过水
function M:UpdateGuoShui(flag)
    for _, ting_info in ipairs(self.ting_list or {}) do
        ting_info.is_guo_shui = flag
    end
    self.isGuoShui = flag
    Event.Brocast(InternalEvt.update_guo_shui_state,self.isGuoShui, self.privateList[1])
end

--更新过水tag位置
function M:UpdateGuoShuiPos()
    if self.isGuoShui then
        Event.Brocast(InternalEvt.update_guo_shui_state,self.isGuoShui, self.privateList[1])
    end
end

--播放宣告立直特效
function M:PlayCallLizhiEffect( ... )
    -- if self.isLook then
    --     for _, card in ipairs(self.privateList) do
    --         card:PlayLizhiStateEffect()
    --     end
    -- end
end

function M:RemoveCallLizhiEffect( ... )
    if self.isLook then
        for _, card in ipairs(self.privateList) do
            card:RemoveLizhiStateEffect()
        end
    end
end

--播放可以立直特效
function M:PlayCanLizhiEffect( ... )
    if self.isLook then
        -- self.is_wait_lizhi = true
        -- GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "FX_lizhi_multiply", self.privateNode, 2, nil, Vector3.one)
        -- for _, card in ipairs(self.privateList) do
        --     card:PlayWaitLizhiEffect()
        -- end
    end
end

function M:RemoveCanLizhiEffect( ... )
    if self.isLook then
        self.is_wait_lizhi = false
        for _, card in ipairs(self.privateList) do
            card:RemoveWaitLiZhiEffect()
        end
    end
end

--[[
服务器下发更新
]]
function M:UpdateAfterLizhiTingInfo(data)
    self.ting_list = data.ting_info
    if self.ting_list and #self.ting_list <= 0 then
        self.ting_list = nil
    end
    Event.Brocast(InternalEvt.on_after_lizhi_ting_info, {ting_list = self.ting_list }, self.chair_id,self.isLiZhi)

    if self.game_mode == EnumDefine.GameModeType.Bleed and self.lastAction == EMjActionType.ActionZiMo then
        local has_zhen_ting = false
        if self.zhentingType == EMjZhenTingType.None then
            for _, info in ipairs(self.ting_list) do
                if info.is_zhen_ting then
                    has_zhen_ting = true
                    break
                end
            end
        end
        if has_zhen_ting then
            self:UpdateZhenTing(EMjZhenTingType.ShePai)
        end
    end
end

--[[
    杠宝牌
]]
function M:OnGangBao(flag)
    if self.ting_list == nil then
        return
    end
    local realFlag = flag & 0xFF
    for _, info in ipairs(self.ting_list) do
        if (info.ting_card & 0xFF) == realFlag then
            info.left_num = info.left_num - 1
            if info.left_num < 0 then
                info.left_num = 0
            end
            break
        end
    end
end


function M:Release()

    self:RemoveCanLizhiEffect()
    self:RemoveCallLizhiEffect()
    for _, card in ipairs(self.privateList) do
        card:Release()
    end

    for _, card in ipairs(self.privateListSeventeen) do
        card:Release()
    end

    for _, card in ipairs(self.publicList) do
        card:Release()
    end

    for _, card in ipairs(self.discardList) do
        card:Release()
    end
    for _, card in ipairs(self.northList) do
        card:Release()
    end

    for _,card in ipairs(self.youList) do
        card:Release()
    end

    for _,card in ipairs(self.huaList) do
        card:Release()
    end

    for _,card in ipairs(self.bleedZiMoList or {}) do
        card:Release()
    end
    
    for _,card in ipairs(self.bleedFallList or {}) do
        card:Release()
    end

    for _, card in ipairs(self.purgatoryZiMoList) do
        card:Release()
    end
    for _, card in ipairs(self.purgatoryFallList) do
        card:Release()
    end
    self:ResetPurgatoryState()

    for _,card in ipairs(self.exchangeList or {}) do
        card:Release()
    end


    self.bleedZiMoList = {}
    self.filp_anim_done = true
    self.privateList = nil
    self.privateListSeventeen = nil
    self.publicList = nil
    self.discardList = nil
    self.northList = nil
    self.youList = nil
    self.isLiZhi = false
    self.huaList = nil
    self.is_kai_lizhi = false
    self.is_real_lizhi = false
    self.is_fall_lizhi_bang = false
    self.is_xuan_gao_ting = false
    self.dis_card_round = 0
    self.privateListSeventeenPage = 1
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    --血流数据重置
    self.bleed_info = {
        recommed_swap_cards = nil,   --推荐的换牌
        swap_out_cards      = nil,   --换出的牌
        is_bleeding_hu      = false, --是否已胡了
        is_bleeding_out     = false, --是否已经出局
        select_ex_cards     = {},    --已选择要换的牌
        hu_list             = {},    --胡牌信息
        hu_card_list        = {},
        is_put_down         = false,  --是否把手牌放到牌桌上了
        chong_card_list     = {},
        start_exchange      = false,
    }
    self.xiang_ting_num     = nil     --向听数
    self.xiang_ting_list    = nil
    self.kai_lizhi_ting_info = nil
    self.last_chi_flag      = nil
end

function M:GetHandCard(flag,idx)
    local find_idx = 0
    for _, card in ipairs(self.privateList) do
        if card.flag == flag then
            find_idx = find_idx + 1
            if find_idx == idx then
                return card
            end
        end
    end
end

--获取某张牌的坐标
function M:GetHandCardPos(flag,idx)
    local find_idx = 0
    for _, card in ipairs(self.privateList) do
        if idx == nil then
            if card.flag == flag then
                return card:GetWorldPos(),card
            end
        else
            if card.flag == flag then
                find_idx = find_idx + 1
                if find_idx == idx then
                    return card:GetWorldPos(),card
                end
            end
        end
    end
    return nil
end

function M:GetRealCardPos(flag,card_idx)
    local aim_card = self:GetPlayCardIdx(flag,card_idx)
    if aim_card then
        return aim_card:GetWorldPos(),aim_card
    end
end

function M:GetRealCardList(flag)
    local list = {}
    for i = #self.privateList, 1, -1 do
        if self.privateList[i]:GetRealFlag() == flag then
            table.insert(list,self.privateList[i])    
        end
    end            
    return list
end

function M:GetOutCardPos(flag,idx)
    local find_idx = idx or 0
    local cur_idx = 0
    for _, card in ipairs(self.discardList) do
        if card.flag == flag then
            cur_idx = cur_idx + 1
            if cur_idx >= find_idx then
                return card:GetWorldPos()
            end
        end
    end
    return nil
end

function M:GetYouCardPos(flag,idx)
    local find_idx = idx or 0
    local cur_idx = 0
    for _, card in ipairs(self.youList) do
        if card.flag == flag then
            cur_idx = cur_idx + 1
            if cur_idx >= find_idx then
                return card:GetWorldPos()
            end
        end
    end
    return nil
end


--展示光效(引导用到)
function M:ShowCardLight(is_show,cards)
    for k,flag in pairs(cards) do
        for _, card in ipairs(self.privateList) do
            if card.flag == flag then
                card:ShowCardLight(is_show)
            end
        end
    end
end

--获取附录牌位置
function M:GetPublicCardPos(flag)
    for _, card in ipairs(self.publicList) do
        if card.flag == flag then
            return card:GetWorldPos()
        end
    end
    return nil 
end


function M:GetPublicCard(flag)
    for _, card in ipairs(self.publicList) do
        if card.flag == flag then
            return card
        end
    end
    return nil 
end


---------------------------------------------------------------------------------------------------------------
--指令玩法相关
--获取玩家的指令集合
function M:GetPlayerDirectives()
    return self.directiveList
end

function M:GetPlayerDirectiveByIndex(idx)
    return self.directiveList[idx]
end

function M:SetPlayerDirectives(directiveList,replenish_num)
    local list = {}
    for i = 1,#directiveList - replenish_num do
        local item = directiveList[i]
        table.insert(list,item)
    end
    self.directiveList = list
    Event.Brocast(InternalEvt.refresh_directive_group_info,self)
end

function M:ReplaceDirective(data)
    if self.directiveList == nil then
        return
    end
    for k,card_data in pairs(data or {}) do
        local truely_idx = tonumber(k) + 1
        self.directiveList[truely_idx] = card_data
    end

end

function M:GetDirectiveNum()
    return #self.directiveList
end

function M:ActionDirectiveOutCard(look_chair_id,chair_id,action,action_data)
    for idx,data in ipairs(self.directiveList or {}) do
        if idx == action_data.card_index + 1 then
            table.remove(self.directiveList,idx)
            break
        end
    end
    Event.Brocast(InternalEvt.show_action_directive_out_card, look_chair_id,chair_id,action,action_data)
end

function M:PushDirectiveCard(look_chair_id,chair_id,card_data)
    if self.directiveList == nil then
        self.directiveList = {}
    end
    self:SetHasNewDirectiveCard(true)
    table.insert(self.directiveList,card_data)
    Event.Brocast(InternalEvt.push_new_directive_card,look_chair_id,chair_id,card_data)
end

function M:SetReadyHandDirectiveCard(flag)
    self.ready_hand_directive_card = flag
end

function M:GetReadyHandDirectiveCard()
    return self.ready_hand_directive_card
end

function M:GetHasNewDirectiveCard()
    return self.has_new_directive_card
end

function M:SetHasNewDirectiveCard(flag)
    self.has_new_directive_card = flag
end

function M:GetPrivateCount()
    return #self.privateList
end

------------------------------台麻--------------------------
function M:GetHuaListFlag()
    local flags = {}
    for k,v in pairs(self.huaList or {}) do
        local flag = v:GetFlag()
        table.insert(flags,flag)
    end
    return flags
end

function M:GetLastHuaCard()

    local card = self.huaList[#self.huaList]
    return card
end

function M:GetFirstCard()
    return self.privateList[1]
end

--悠悠麻将，置灰弃牌
function M:RefreshDisCardDisableBut(flag)
    local find_count = 0
    local find_card = nil
    for i = #self.discardList,1 ,-1 do
        local card = self.discardList[i]
        if card.flag == flag then
            find_count = find_count + 1
            if find_count == 1 then
                card:SetYouYouPublicCardDisable(false)
                find_card = card
            else
                card:SetYouYouPublicCardDisable(true)
            end
        else
            card:SetYouYouPublicCardDisable(true)
        end
    end    
    return find_card
end


--悠悠麻将，根据最后一个出牌，判断哪些牌可以出那些牌不可出
function M:RefreshDisableCards(out_card_list)
    local k_v_list = {}
    for k,v in pairs(out_card_list or {}) do
        k_v_list[v] = true
    end

    if self.is_real_lizhi or self.is_xuan_gao_ting then
        --立直只需要 
        for k,card in ipairs(self.privateList or {}) do
            card:SetYouYouDisable(false)
            if k == #self.privateList then
                card:SetYouYouDisable(false)
            else
                --放下
                card:SetYouYouDisableDown(false)
            end
        end
    else
        for k,card in pairs(self.privateList or {}) do
            local flag = card:GetFlag()
            if k_v_list[flag] then
                card:SetYouYouDisable(false)
            else
                card:SetYouYouDisable(true)
            end
        end
    end
end

--悠悠麻将
function M:RefreshDisableCardsAccDraw(dis)
    local idx = #self.privateList
    for k,card in pairs(self.privateList or {}) do
        local flag = card:GetFlag()
        if k == #self.privateList then
            card:SetYouYouDisable(dis)
        else
            card:SetYouYouDisable(true)
        end
    end
end

--禁用或者开启所有牌
function M:SetDisableAllCardsAndDown(flag)
    for k,card in pairs(self.privateList or {}) do
        card:SetYouYouDisableDown(flag)
    end
end

--容错判断方法
function M:GetHasAbnormalCard()
    local res = false
    for k,card in pairs(self.privateList or {}) do
        if not card:IsStanding() then
            res = true
            break
        end
    end
    return res
end

function M:UpdateYouYouZhenTingState()
    if self.zhentingType ~= EMjZhenTingType.None then
        self:UpdateZhenTing(EMjZhenTingType.None)
    end
end

function M:GetBleedReadyExChangeCards()
    return self.bleed_info.select_ex_cards
end

--把准备换的牌放到换牌节点中去
function M:PrepareToExChangeCards(swap_out_cards)

    local get_exchange_pos = function()
        local x = -GameParam.MjCardW
        local y = 0
        local z = 0
        for _, __ in ipairs(self.exchangeList) do
            x = x + GameParam.MjCardW
        end
        return x, y, z
    end

    --这里得判断下，如果不是玩家自己，则随机3个牌放进来
    local select_ex_cards = self.bleed_info.select_ex_cards
    if #select_ex_cards <= 0 or self.bleed_info.start_exchange == false then
        self.bleed_info.select_ex_cards = {}
        select_ex_cards = {}
        if swap_out_cards then
            --牌谱就有值了
            local flag_idxs = {}
            for k,flag in pairs(swap_out_cards or {}) do
                if flag_idxs[flag] == nil then
                    flag_idxs[flag] = 0
                end
                flag_idxs[flag] = flag_idxs[flag] + 1
                local _,card = self:GetHandCardPos(flag,flag_idxs[flag])
                if card then
                    table.insert(select_ex_cards,card)
                end
            end
        else
            for i = 1,3 do
                local rd_card = self.privateList[i]
                table.insert(select_ex_cards,rd_card)
            end
        end
    end
    
    for k,card in pairs(select_ex_cards or {}) do
        local privateCount = #self.privateList
        for i = privateCount, 1 , -1 do
            local handCard = self.privateList[i]
            if handCard == card then 
                table.remove(self.privateList, i)
                break
            end     
        end
        card:KillTweens()
        card:SetParent(self.exchangeNode)
        card:ChangeToLockView(false)
        card:UpdateCardNode(EMjTileNode.Public)
        card:ChangeToSmallTex()
        local x, y, z = get_exchange_pos()
        card:SetPos(cache_vec3:Set(x, y, z))
        table.insert(self.exchangeList, card)
    end
    self:RepositionHandByCard(false)
end

--放倒要交换的牌
function M:BringDownExchangeCards()
    self.exchangeNode:DOLocalRotateQuaternion(Quaternion.Euler(180,180,180),0.2)
end

--设置交换节点的父节点
function M:SetExchangeNodeToParent(root)

    self.exchangeNode.parent = root
end

function M:GetExchangeNodeWorldPos()
    return self.exchangeNode.position
end

--拿出交换的牌
function M:PopExchangeCard()
    local card = self.exchangeList[1]
    if card then
        table.remove(self.exchangeList,1)
        return card
    end
    return nil
end

function M:ExchangeNodeMoveTo(worldPos,t)
    t = t or 0.5
    self.exchangeNode:DOMove(worldPos,t)
end

--添加要交换的牌
function M:AddExchangeCard(card)

    local find_it = false
    for k,v in pairs(self.bleed_info.select_ex_cards or {}) do
        if v == card then
            find_it = true
            break
        end
    end
    
    if not find_it then  
        table.insert(self.bleed_info.select_ex_cards,card)
        local cards = self.bleed_info.select_ex_cards
        Event.Brocast(InternalEvt.on_bleed_select_exchange_card,#cards,cards) 
    end
end

function M:RemoveExchangeCard(card)
    local cards = self.bleed_info.select_ex_cards
    for idx ,_card in ipairs(cards or {}) do
        if _card == card then
            table.remove(cards,idx)
            break
        end
    end
    Event.Brocast(InternalEvt.on_bleed_select_exchange_card,#cards,cards)
end

--重新准备要交换的牌
function M:RePreparedBleedExchangeCard(net_swap_cards)
    local cards = self.bleed_info.select_ex_cards
    for idx ,_card in ipairs(cards or {}) do
        self:RemoveExchangeCard(_card)
    end
    local find_ids = {}
    self.bleed_info.select_ex_cards = {}
    for k,flag in pairs(net_swap_cards or {}) do
        if find_ids[flag] == nil then
            find_ids[flag] = 0
        end
        find_ids[flag] = find_ids[flag] + 1
        local card = self:GetHandCard(flag,find_ids[flag])
        if card then
           card:MoveUp()
           self:AddExchangeCard(card)
        end
    end
end

function M:DisableBleedCards()

    for _,card in ipairs(self.privateList or {}) do
        local is_select = false
        for _,select in ipairs(self.bleed_info.select_ex_cards or {}) do
            if card == select then
                is_select = true
                break
            end
        end
        if is_select == false then
            card:SetDisable(true)
        end
    end
end

function M:ReadyAllBleedCards()
    for _,card in ipairs(self.privateList or {}) do
        card:SetDisable(false)
    end
end

--获取交换牌的数量
function M:IsFullExchangeCard()
    local ex_cards = self.bleed_info.select_ex_cards
    return #ex_cards >= 3
end

--添加胡牌信息
function M:PushBleedHuData(data)
    table.insert(self.bleed_info.hu_list,data)
    Event.Brocast(InternalEvt.on_bleed_hu_update_state,self.pos_idx,self.bleed_info.hu_list)
end

--获取胡牌信息
function M:GetBleedHuData()
    return self.bleed_info.hu_list
end

--初始化胡牌信息
function M:SetBleedHuData(hu_list)
    self.bleed_info.hu_list = hu_list
    Event.Brocast(InternalEvt.on_bleed_hu_update_state,self.pos_idx,self.bleed_info.hu_list)
end


--添加糊的牌的信息
function M:PushBleedHuCardData(item)

    local hu_card_list = self.bleed_info.hu_card_list
    local find_it = false
    for k,v in pairs(hu_card_list or {}) do
        if v.flag == item.flag then
            v.num = v.num + 1
            find_it = true
            break
        end
    end
    if not find_it then
        table.insert(self.bleed_info.hu_card_list,item)
    end
    self.bleed_info.is_bleeding_hu = true
    Event.Brocast(InternalEvt.on_bleed_hu_card_update_state,self.chair_id,self.bleed_info.hu_card_list,self.ting_list)
   
end

--获取胡牌信息
function M:GetBleedHuCardData()
    return self.bleed_info.hu_card_list
end

--初始化胡牌信息
function M:SetBleedHuCardData(hu_card_list)
    self.bleed_info.hu_card_list = hu_card_list
    Event.Brocast(InternalEvt.on_bleed_hu_card_update_state,self.chair_id,self.bleed_info.hu_card_list,self.ting_list)
end

--是否放下手牌
function M:GetIsPutDownHandCard()
    return self.bleed_info.is_put_down
end

--放下手中的牌到牌桌上
function M:PutDownHandCards()
    local get_table_pos = function(k) 
        local x = GameParam.MjCardW * (k - 1)
        local y = 0
        local z = 0
        return x, y, z
    end
    local tableNode = self.tablePrivateNode
    for k,card in ipairs(self.privateList or {}) do
        card:KillTweens()
        card:SetParent(tableNode)
        card:ChangeToLockView(false)
        card:UpdateCardNode(EMjTileNode.Private)
        card:ChangeToSmallTex()
        local x, y, z = get_table_pos(k)
        card:SetPos(cache_vec3:Set(x, y, z))
    end
    --这里的privateNode已经改变了
    self.privateNode = self.tablePrivateNode
    self.bleed_info.is_put_down = true
    if self.isLook then
        Event.Brocast(InternalEvt.on_bleed_pulldown_handcard)  
    end
end

--血流玩法 从手牌中把这张牌移除出去
function M:RemoveBleedZiMoCard(zimo_card)
    for i = 0,#self.privateList do
        local card = self.privateList[i]
        if card == zimo_card then
            table.remove(self.privateList,i)
            break
        end
    end
end

function M:GetCardNum(flag)
    local cardNum = 0
    local realFlag = flag & 0xFF
    for _,card in ipairs(self.privateList or {}) do
        local privateFlag = card.flag & 0xFF
        if realFlag == privateFlag then
            cardNum = cardNum + 1
        end
    end
    return cardNum
end

--血流玩法，把自摸的牌放到拔北节点中去
function M:MoveToBleedZimoNode(card)
    card:KillTweens()
    card:SetParent(self.northNode)
    card:ChangeToLockView(false)
    card:UpdateCardNode(EMjTileNode.Public)
    card:ChangeToSmallTex()
    local x, y, z = self:GetBleedCurZiMoPos()
    card:SetPos(cache_vec3:Set(x, y, z))
    table.insert(self.bleedZiMoList, card)
end

--血流玩法撤回立直
function M:RevokeLizhi()

    self.isLiZhi = false
    self.is_real_lizhi = false
    self.is_wait_lizhi = false
    --把刚立直横放的牌，重新摆放
    local lastCard = self.discardList[#self.discardList]
    if lastCard then
        lastCard:SetIsLiZhi(false)
        local pos = lastCard:GetPos()
        pos.x =  pos.x - (GameParam.MjCardH - GameParam.MjCardW) + 0.008
        lastCard:SetPos(pos)
    end

end

--血流玩法 设置弃牌牌堆铳牌
function M:SetBleedChongCards(chong_card_pos)
    for k,idx in pairs(chong_card_pos or {}) do
        local card = self.discardList[idx + 1]
        if card then
            card:SetBleedChongDisplay(true)
        end
    end
end


--已经被淘汰
function M:SetBleedOut(flag)
    self.bleed_info.is_bleeding_out = flag
    Event.Brocast(InternalEvt.on_bleed_disuse_update_state,self.chair_id,flag)
end

--是否已经胡过了
function M:SetBleedHu(flag)
    self.bleed_info.is_bleeding_hu = flag
end

function M:GetBleedHu()
    return self.bleed_info.is_bleeding_hu
end

--是否被淘汰
function M:GetIsBleedOut()
    return self.bleed_info.is_bleeding_out
end

function M:SetStartExchange(flag)
    self.bleed_info.start_exchange = true
end


function M:GetStartExchange()
    return self.bleed_info.start_exchange
end

function M:SetAndGetBleedTianHeCardList()
    local card_list = {}
    for k,v in pairs(self.privateList or {} ) do
        if not v:IsUniFlag() then
            table.insert(card_list,v)
            v:SetDisable(false)
        else
           v:SetDisable(true)
        end
    end
    return card_list
end

--血流玩法交換兩張牌
function M:BleedExchangeTwoCard(cardA,cardB)
    local idx_a = cardA:GetIndexOfSet()
    local idx_b = cardB:GetIndexOfSet()
    self.privateList[idx_b] = cardA
    self.privateList[idx_a] = cardB
end

--重置换牌节点
function M:ReSetExchangeNode()
    self.exchangeNode:DOKill()
    self:SetExchangeNodeToParent(self.exchangeOriginNode)
    self.exchangeNode.localPosition = self.exchangeOriginPos
    self.exchangeNode.localRotation = self.exchangeOrginRotation
end

function M:CheckCardIdx(index)
    local card = self.privateList[index]
    local card2 = self.privateListSeventeen[index]
    if card == nil and card2 == nil then
        return false
    end
    return true
end

--设置向听数
function M:SetXiangTingNum(num)
    self.xiang_ting_num = num
    if self.isLook then
        Event.Brocast(InternalEvt.on_update_xiang_ting_num,self.xiang_ting_num)
    end
end

function M:GetXiangTingNum()
    return self.xiang_ting_num
end

function M:SetXiangTingList(list)
    self.xiang_ting_list = list --flag:ting_num
end

function M:UpdateXiangInOutCard(flag)
    flag = flag & 0xFF
    if self.xiang_ting_list and type(self.xiang_ting_list) ~= "userdata" then
        local new_val = self.xiang_ting_list[tostring(flag)]
        self:SetXiangTingNum(new_val)
    end
end

function M:GetPaiXiaoInputCardInfo()

    --手牌
    local cards = {}
    for k,card in pairs(self.privateList or {}) do
        table.insert(cards,card:GetFlag())
    end
    --附露
    local fuLouList = nil
    for k,info in pairs(self.groupList or {}) do
        if fuLouList == nil then
            fuLouList = {}
        end
        local buGangPengCard = nil
        local groupCards = nil
        for k,card in pairs(info.cards or {}) do
            if groupCards == nil then
                groupCards = {}
            end
            table.insert(groupCards,card:GetFlag())
        end

        local out_card = nil
        if info.action == EMjActionType.ActionBuGang then
            buGangPengCard = info.cards[#info.cards]:GetFlag()
            out_card = info.out_card:GetFlag()
        elseif info.action == EMjActionType.ActionAnGang then
            out_card = nil
        else
            out_card = info.out_card:GetFlag()
        end
        local item = { actionType = info.action,card = out_card,groupCards = groupCards, buGangPengCard = buGangPengCard}
        table.insert(fuLouList,item)
    end
    return {cards = cards,fuLouList = fuLouList}
end

function M:PushKaiLizhiTingInfo(info)

    --排序
    for k,v in pairs(info or {}) do
        v.indexOfSet = 1
        v.flag = v.ting_card
    end
    GameHelper.SortCards(info)         
    self.kai_lizhi_ting_info = info
    self.ting_list = self.kai_lizhi_ting_info
    if self.isLook then
        --如果是自己的话，更新听牌信息
        Event.Brocast(InternalEvt.on_kai_lizhi_ting_info_update,self.kai_lizhi_ting_info)
    end
    Event.Brocast(InternalEvt.on_update_kailizhi_ting_info,self.chair_id,self.kai_lizhi_ting_info)
end

function M:GetKaiLizhiTingInfo()
    return self.kai_lizhi_ting_info
end

function M:GetKvPraviteCardRealFlags()
    local list = {}
    for k,card in pairs(self.privateList or {}) do
        local flag = card:GetRealFlag()
        if list[flag] == nil then
            list[flag] = {flag = flag,num = 1}
        else
            list[flag].num = list[flag].num + 1
        end
    end
    return list
end

--牌谱刷新开立直听牌信息
function M:RefreshReplayKaiLizhiTingList(kv_flags)
    
    if self.ting_list then 
        for _, info in ipairs(self.ting_list) do
            local tingRealFlag = info.ting_card & 0xFF
            if kv_flags[tingRealFlag] then
                info.left_num = info.left_num - kv_flags[tingRealFlag].num
                if info.left_num < 0 then
                    info.left_num = 0
                end
            end
        end
    end
end


function M:GetLastDrawRealFlag()
    if self.lastDrawCard then
        return self.lastDrawCard:GetRealFlag()
    end
end

-- 初始化牌组、和牌记录和展示牌数据。
function M:ResetPurgatoryState()
    ---@type PurgatoryPlayerState
    self.purgatoryInfo = { hasHu = false, isOut = false, hu_list = {}, hu_card_list = {}, is_put_down = false }
    ---@type Card[]
    self.purgatoryZiMoList = {}
    ---@type Card[]
    self.purgatoryFallList = {}
    ---@type number[]
    self.purgatoryDeck = {}
    ---@type table<number, number>
    self.purgatoryDeckCounts = {}
    ---@type table<number, boolean>|nil
    self.purgatoryLiZhiFlags = nil
end

-- 获取当前玩法的已和牌状态，供通用操作和提示使用。
---@return boolean
function M:GetHasHu()
    if self.game_play == EnumDefine.GamePlayType.Purgatory then
        return self:GetPurgatoryHu()
    end
    return self:GetBleedHu()
end

-- 获取当前玩法手牌是否已经放下。
---@return boolean
function M:GetHasPutDownHandCards()
    if self.game_play == EnumDefine.GamePlayType.Purgatory then
        return self:GetIsPurgatoryPutDownHandCard()
    end
    return self:GetIsPutDownHandCard()
end

-- 计算自摸展示牌位置。
function M:GetPurgatoryCurZiMoPos()
    --要叠叠乐
    local x = 0
    local y = 0
    local z = 0

    local total_count = #self.purgatoryZiMoList + 1

    if total_count > 4 then
        local h = math.floor(total_count / 4)
        local less = total_count % 4
        if less == 0 then
            less = 4
            h = h - 1
        end
        for i = 1, less - 1, 1 do
            x = x - GameParam.MjCardW
        end
        y = -h * GameParam.MjCardTH
        return x, y, z
    else
        for i = 1, total_count - 1, 1 do
            x = x - GameParam.MjCardW
        end
        return x, y, z
    end
end

-- 和牌后保留对应听牌项。
function M:MakeSurePurgatoryTingList(hucard)
    if self.ting_list == nil or #self.ting_list <= 0 then
        local ting_list
        local realFlag = hucard & 0xFF
        for _, info in ipairs(self.in_ting_info or {}) do
            if realFlag == (info.discard_card & 0xFF) then
                ting_list = info.ting_list
                break
            end
        end
        self.ting_list = ting_list
    end
    self.in_ting_info = nil
end

-- 追加和牌记录并刷新显示。
---@param data table 本地和牌记录
function M:PushPurgatoryHuData(data)
    table.insert(self.purgatoryInfo.hu_list, data)
    Event.Brocast(InternalEvt.on_purgatory_hu_update_state, self.pos_idx, self.purgatoryInfo.hu_list)
end

-- 读取和牌记录。
function M:GetPurgatoryHuData()
    return self.purgatoryInfo.hu_list
end

-- 恢复完整和牌记录。
---@param hu_list table[] 本地和牌记录
function M:SetPurgatoryHuData(hu_list)
    self.purgatoryInfo.hu_list = hu_list
    Event.Brocast(InternalEvt.on_purgatory_hu_update_state, self.pos_idx, self.purgatoryInfo.hu_list)
end

-- 累计和牌牌种与次数。
---@param item table 牌编码和次数
function M:PushPurgatoryHuCardData(item)
    local hu_card_list = self.purgatoryInfo.hu_card_list
    local find_it = false
    for k, v in pairs(hu_card_list or {}) do
        if v.flag == item.flag then
            v.num = v.num + 1
            find_it = true
            break
        end
    end
    if not find_it then
        table.insert(self.purgatoryInfo.hu_card_list, item)
    end
    self.purgatoryInfo.hasHu = true
    Event.Brocast(InternalEvt.on_purgatory_hu_card_update_state, self.chair_id, self.purgatoryInfo.hu_card_list, self.ting_list)
end

-- 读取和牌次数。
function M:GetPurgatoryHuCardData()
    return self.purgatoryInfo.hu_card_list
end

-- 恢复和牌次数。
---@param hu_card_list table[]
function M:SetPurgatoryHuCardData(hu_card_list)
    self.purgatoryInfo.hu_card_list = hu_card_list
    Event.Brocast(InternalEvt.on_purgatory_hu_card_update_state, self.chair_id, self.purgatoryInfo.hu_card_list, self.ting_list)
end

-- 读取手牌摊开状态。
---@return boolean
function M:GetIsPurgatoryPutDownHandCard()
    return self.purgatoryInfo.is_put_down
end

-- 摊开手牌并调整布局。
function M:PutDownPurgatoryHandCards()
    local get_table_pos = function(k)
        local x = GameParam.MjCardW * (k - 1)
        local y = 0
        local z = 0
        return x, y, z
    end
    local tableNode = self.tablePrivateNode
    for k, card in ipairs(self.privateList or {}) do
        card:KillTweens()
        card:SetParent(tableNode)
        card:ChangeToLockView(false)
        card:UpdateCardNode(EMjTileNode.Private)
        card:ChangeToSmallTex()
        local x, y, z = get_table_pos(k)
        card:SetPos(cache_vec3:Set(x, y, z))
    end
    --这里的privateNode已经改变了
    self.privateNode = self.tablePrivateNode
    self.purgatoryInfo.is_put_down = true
    if self.isLook then
        Event.Brocast(InternalEvt.on_purgatory_pulldown_handcard)
    end
end

-- 从手牌中移出自摸展示牌。
---@param zimo_card Card
function M:RemovePurgatoryZiMoCard(zimo_card)
    for i = 0, #self.privateList do
        local card = self.privateList[i]
        if card == zimo_card then
            table.remove(self.privateList, i)
            break
        end
    end
end

-- 放置自摸展示牌。
---@param card Card
function M:MoveToPurgatoryZimoNode(card)
    card:KillTweens()
    card:SetParent(self.elemsBinder.purgatoryZiMoNode)
    card:ChangeToLockView(false)
    card:UpdateCardNode(EMjTileNode.Public)
    card:SetDisable(false)
    card:ChangeToSmallTex()
    local x, y, z = self:GetPurgatoryCurZiMoPos()
    card:SetPos(cache_vec3:Set(x, y, z))
    table.insert(self.purgatoryZiMoList, card)
end

-- 恢复牌河中的放铳标记。
---@param chong_card_pos number[]
function M:SetPurgatoryChongCards(chong_card_pos)
    for k, idx in pairs(chong_card_pos or {}) do
        local card = self.discardList[idx + 1]
        if card then
            card:SetPurgatoryChongDisplay(true)
        end
    end
end

-- 更新击飞状态。
---@param flag boolean
function M:SetPurgatoryOut(flag)
    self.purgatoryInfo.isOut = flag
    Event.Brocast(InternalEvt.on_purgatory_disuse_update_state, self.chair_id, flag)
end

-- 更新已和牌状态。
---@param flag boolean
function M:SetPurgatoryHu(flag)
    self.purgatoryInfo.hasHu = flag
end

-- 读取已和牌状态。
---@return boolean
function M:GetPurgatoryHu()
    return self.purgatoryInfo.hasHu
end

-- 读取击飞状态。
---@return boolean
function M:GetIsPurgatoryOut()
    return self.purgatoryInfo.isOut
end

-- 缓存装配牌组及各牌数量。
---@param cards number[]
function M:SetPurgatoryDeck(cards)
    ---@type number[]
    self.purgatoryDeck = cards
    ---@type table<number, number>
    self.purgatoryDeckCounts = PurgatoryTableHelper.CountCards(cards)
    ---@type table<number, boolean>|nil
    self.purgatoryLiZhiFlags = nil
    self:RefreshPurgatoryCards()
end

-- 判断牌组和万能牌的出牌限制。
---@param flag number
---@return boolean
function M:CanPurgatoryDiscard(flag)
    if self.game_play ~= EnumDefine.GamePlayType.Purgatory then
        return true
    end
    if self:GetIsPurgatoryOut() or PurgatoryTableHelper.IsWildTile(flag) then
        return false
    end
    if self.is_real_lizhi or self:GetPurgatoryHu() then
        if not self.lastDrawCard or self.lastDrawCard:GetFlag() ~= flag then
            return false
        end
    end
    if self.purgatoryLiZhiFlags and not self.purgatoryLiZhiFlags[flag] then
        return false
    end
    local count = 0
    for _, card in ipairs(self.privateList) do
        if card:GetFlag() == flag then
            count = count + 1
        end
    end
    return count > (self.purgatoryDeckCounts[flag] or 0)
end

-- 刷新手牌可操作状态。
function M:RefreshPurgatoryCards()
    if self.game_play ~= EnumDefine.GamePlayType.Purgatory or not self.isLook or not self.privateList then
        return
    end
    local counts = {}
    local hasHu = self:GetPurgatoryHu()
    -- 只有尚待出牌的当前摸牌可以保持亮色。
    local pendingDrawCard = self.lastAction == EMjActionType.ActionDrawCard and self.lastDrawCard or nil
    for _, card in ipairs(self.privateList) do
        local flag = card:GetFlag()
        counts[flag] = (counts[flag] or 0) + 1
        local disabled = counts[flag] <= (self.purgatoryDeckCounts[flag] or 0)
            or PurgatoryTableHelper.IsWildTile(flag)
            or self:GetIsPurgatoryOut()
            or (hasHu and card ~= pendingDrawCard)
        if self.purgatoryLiZhiFlags then
            disabled = disabled or self.purgatoryLiZhiFlags[flag] ~= true
        end
        card:SetDisable(disabled)
    end
end

-- 设置立直可打牌候选。
---@param infos table[]
function M:SetPurgatoryLiZhiCandidates(infos)
    if self.game_play ~= EnumDefine.GamePlayType.Purgatory then
        return
    end
    self.purgatoryLiZhiFlags = nil
    local candidates = {}
    for _, info in ipairs(infos) do
        local flag = PurgatoryTableHelper.GetDiscardFlag(info)
        if self:CanPurgatoryDiscard(flag) then
            candidates[flag] = true
        end
    end
    self.purgatoryLiZhiFlags = candidates
    self:RefreshPurgatoryCards()
end

-- 清理立直出牌候选。
function M:ClearPurgatoryLiZhiCandidates()
    if self.game_play == EnumDefine.GamePlayType.Purgatory then
        self.purgatoryLiZhiFlags = nil
        self:RefreshPurgatoryCards()
    end
end

-- 交换手牌数组中两张牌的位置。
---@param cardA Card
---@param cardB Card
function M:ExchangeHandCards(cardA,cardB)
    local idx_a = cardA:GetIndexOfSet()
    local idx_b = cardB:GetIndexOfSet()
    self.privateList[idx_b] = cardA
    self.privateList[idx_a] = cardB
end

return M
