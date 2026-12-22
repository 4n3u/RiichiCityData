--[[
    打骰子
    发牌组件
]]
local CoroutineTable = require "Common.CoroutineTable"
local TimerTable = require "Common.TimerTable"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local Ease = csharp.Ease

function M:Init(owner)
    self.componentOwner = owner
    self.gameTable = owner:GetGameTable()
    self.cor_tab = CoroutineTable.new()
    self.timerTable = TimerTable.new()
end

function M:OnInitEvent()

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    self.componentOwner = nil
    if self.deal_cor ~= nil then
        coroutine.stop(self.deal_cor)
        self.deal_cor = nil
    end
    if self.deal_seventeen_cor ~= nil then
        coroutine.stop(self.deal_seventeen_cor)
        self.deal_seventeen_cor = nil
    end
    if self.dice_cor ~= nil then
        coroutine.stop(self.dice_cor)
        self.dice_cor = nil
    end
    if self.cor_tab ~= nil then
        self.cor_tab:Clear()
        self.cor_tab = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    
end

--[[
    disable_anim:禁用掉动画，断线重连的时候
]]
function M:StartDice(data, disable_anim, disable_deal_card,isGameStart,room_data)
    if self.dice_cor ~= nil then
        logWarn("self.dice_cor is not nil")
        coroutine.stop(self.dice_cor)
    end
    log("StartDice");
    if disable_anim then
        self:DiceCor(data, disable_anim, disable_deal_card,isGameStart,room_data)
    else
        self.dice_cor = coroutine.start(self.DiceCor, self, data, disable_anim, disable_deal_card,isGameStart,room_data)
    end
    
end

local dice_num_2_rot =
{
    [1] = Vector3.New(180, 0, 0),
    [2] = Vector3.New(0, 0, 90),
    [3] = Vector3.New(-90, 0, 0),
    [4] = Vector3.New(90, 0, 0),
    [5] = Vector3.New(0, 0, -90),
    [6] = Vector3.New(0, 0, 0),
}
local chair_id_to_rot = GameParam.chair_id_to_rot

function M:DiceCor(data, disable_anim, disable_deal_card,isGameStart,room_data)

    -- log("the dice cor hand_cards is %s",TableUtil.ToString(data.hand_cards))
    --step1.打骰子
    local is_taiwan_rule = false
    local banerPlayer = self.gameTable:GetBanker()
    local localPlayer = self.gameTable:GetLookPlayer()
    local the_player_count = 4
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if isGameStart == true and room_data ~= nil then
       local ismatch = UIHelper.IsViewShow(UIViewDef.MatchingResult3P) or UIHelper.IsViewShow(UIViewDef.MatchingResult)
       if ismatch == true then
           if not disable_anim then
               coroutine.wait(2.3)
           end
       end
       if game:NeedShowAllLast() then
           if not disable_anim then
               coroutine.wait(0.2)
               Event.Brocast(InternalEvt.hide_operate_btn,true)
           end
           game:ShowAllLast()
           if not disable_anim then
               coroutine.wait(1.1)
           end
        end
        local options = room_data.options
        if options.game_play == EnumDefine.GamePlayType.Match 
            and (options.match_type == EnumDefine.MatchType.Full or options.match_type == EnumDefine.MatchType.GrandPrix) 
            and not self.is_play_official_start_effect then
            self.is_play_official_start_effect = true
            if data.ben_chang_num == 0 and data.quan_feng == 0x31 and data.chang_ci == 1 then
                --东一 一本厂才播放
                Event.Brocast(InternalEvt.hide_operate_btn,true)
                Event.Brocast(InternalEvt.on_official_start_effect, room_data, game:GetPlayerDataByChairID(localPlayer.chair_id))
                if not disable_anim then
                    coroutine.wait(0.9)
                end
            end
        end
        the_player_count = options.player_count
    end

    if room_data == nil then
        local cur_room_data = self.componentOwner:GetEnterRoomData()
        if cur_room_data then
            the_player_count = cur_room_data.options.player_count
        end
        room_data = cur_room_data
    end

    --台麻规则
    is_taiwan_rule = room_data.options.game_mode == EnumDefine.GameModeType.TaiWan
    local is_public_card = room_data.options.is_public_card

    if not disable_anim then
        coroutine.wait(0.2)
        Event.Brocast(InternalEvt.show_dice_anim, banerPlayer.chair_id, banerPlayer)
        coroutine.wait(0.4)
    end

    local handCards = {}
    if is_public_card then
        for i, v in ipairs(data.user_info_list) do
            handCards[i] = v.hand_cards
        end
    else
        handCards[localPlayer.chair_id] = data.hand_cards
    end

    self.gameTable:InitGame(data.dices[1], data.dices[2],data.dices[3], handCards)
    local hasBaoPaiAnim = false
    local is_guide = game.game_type == EGameType.PlayGuide
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local is_guide_dis_show = guideModel:GetSkipBaoPaiShowAni() 

    if not disable_anim   then
        --显示宝牌相机动画
        if is_guide then
            --玩牌引导有些引导是不展示这个动画的
            if is_guide_dis_show ~= true  then
                Event.Brocast(InternalEvt.on_show_baopai_camera_anim,{data.bao_pai_card})
                hasBaoPaiAnim = true
            end
        elseif not (the_player_count == EnumDefine.PlayerCount.Two and room_data.options.game_mode ~= EnumDefine.GameModeType.Seventeen) and not is_taiwan_rule then

            local bao_pai_list = {}
            table.insert(bao_pai_list,data.bao_pai_card)
            --附加宝牌显示
            local game_start_data = self.componentOwner:GetGameStartData()
            local command_game_info = GameHelper.GetCommandGameInfo(game_start_data)
            if command_game_info and command_game_info.show_gang_bao_card then
                for k,v in ipairs(command_game_info.show_gang_bao_card or {}) do
                    table.insert(bao_pai_list,v)
                end
            end
            Event.Brocast(InternalEvt.on_show_baopai_camera_anim,bao_pai_list)
            hasBaoPaiAnim = true
        end
        coroutine.wait(1)
    end
    
    if hasBaoPaiAnim == false then--宝牌动画 会自己处理显示
        Event.Brocast(InternalEvt.hide_operate_btn,false)
    end
   
    local elemsBinder = self.componentOwner.elemsBinder
    elemsBinder.middleGo:SetActive(false)
    local dice_rotate_t = 1
    -- x:-0.03,0.03, z:-0.03,0.03
    local rot1 = dice_num_2_rot[data.dices[1]]
    local rot2 = dice_num_2_rot[data.dices[2]]

    local rot3 = nil

    if data.dices[3] then
        rot3 = dice_num_2_rot[data.dices[3]]
    end

    elemsBinder.diceRoots[1].gameObject:SetActive(true)
    elemsBinder.diceRoots[2].gameObject:SetActive(true)
    elemsBinder.diceRoots[1].localEulerAngles = rot1
    elemsBinder.diceRoots[2].localEulerAngles = rot2


    if data.dices[3] then
       elemsBinder.diceRoots[3].gameObject:SetActive(true)
       elemsBinder.diceRoots[3].localEulerAngles = rot3
    end

    if not disable_anim then
        local diceAnimators = self.componentOwner.diceAnimators
        diceAnimators[1].enabled = true
        diceAnimators[2].enabled = true
        diceAnimators[3].enabled = true
        diceAnimators[1]:Play("touzi_anim_1")
        diceAnimators[2]:Play("touzi_anim_2")
        diceAnimators[3]:Play("touzi_anim_3")
        diceAnimators[1]:Update(0)
        diceAnimators[2]:Update(0)
        diceAnimators[3]:Update(0)
        coroutine.wait(dice_rotate_t - 0.1)
        diceAnimators[1].enabled = false
        diceAnimators[2].enabled = false
        diceAnimators[3].enabled = false

        elemsBinder.diceRoots[1].localEulerAngles = rot1
        elemsBinder.diceRoots[2].localEulerAngles = rot2
        if rot3 then
            elemsBinder.diceRoots[3].localEulerAngles = rot3 
        end
        coroutine.wait(0.1)
    end
    elemsBinder.middleGo:SetActive(true)
    elemsBinder.diceRoots[1].gameObject:SetActive(false)
    elemsBinder.diceRoots[2].gameObject:SetActive(false)
    elemsBinder.diceRoots[3].gameObject:SetActive(false)

    -- self.gameTable:InitGame(data.dices[1], data.dices[2], {[localPlayer.chair_id] = data.hand_cards})
    self.gameTable:InitCardHeap()

    self.gameTable:PositionWanPai()

    -- 牌堆创建后才能按服务端剩余数量移除已消耗的牌。
    if room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self.gameTable:SetPurgatoryWallLeft(data.purgatory_room_info.left_pai_shan)
    end

    if not (the_player_count == EnumDefine.PlayerCount.Two) and room_data.options.game_mode ~= EnumDefine.GameModeType.TaiWan  then
        local baoCard = self.gameTable:GetBaoCard()
        baoCard:SetLocalAngles(cache_vec3:Set(-180, 0, 0))
        baoCard:ChangeFlag(data.bao_pai_card)
        baoCard:SetIsBaoIndicate(true)
        baoCard:ChangeToSmallTex()
        self.gameTable:UpdateBaoPaiLight()
    end

    local game_start_data = self.componentOwner:GetGameStartData()
    --指令战：继续翻宝牌
    local command_game_info = GameHelper.GetCommandGameInfo(game_start_data)
    if command_game_info and command_game_info.show_gang_bao_card  then
        for idx, flag in ipairs(command_game_info.show_gang_bao_card or {}) do
            local baoCard = self.gameTable:GetGangBaoPai(idx)
            baoCard:SetLocalAngles(cache_vec3:Set(-180, 0, 0))
            baoCard:ChangeFlag(flag)
            baoCard:SetIsBaoIndicate(true)
            baoCard:ChangeToSmallTex()
            self.gameTable:UpdateBaoPaiLight()
        end
    end

    if not disable_anim and not is_taiwan_rule  then
         --从地下慢慢升起
        local heap_rise_t = 0.5
        for _, player in ipairs(self.gameTable.playerChairList) do
            local heapNode = player:GetHeapNode()
            local prePos = heapNode.localPosition
            heapNode.localPosition = cache_vec3:Set(prePos.x, 0, prePos.z)
            heapNode:DOLocalMove(cache_vec3:Set(prePos.x, prePos.y, prePos.z), heap_rise_t)
        end
        SoundManager.Play("game_paishan", SoundType.Extension)
        self.componentOwner.deskAnimator.enabled = true
        self.componentOwner.deskAnimator:Play("CINEMA_4D___")
        coroutine.wait(heap_rise_t)
    end   

    local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()

    if is_public_card then
        for _, player in ipairs(self.gameTable.playerChairList) do
            player:SetSortCard(true)
        end
    else
        if localPlayer ~= nil then
            localPlayer:SetSortCard(operateSet[EMjOperateType.Li])
        end
    end

    if not disable_deal_card then
        self:StartDealCard(disable_anim)
    end

    --展示场地卡？
    if not disable_anim then
        
        local game_start_data = self.componentOwner:GetGameStartData()
        local pre_cards = GameHelper.GetCommandGameInfoPreCard(game_start_data)
        if pre_cards and #pre_cards > 0 then
            coroutine.wait(0.5)
            UIHelper.ShowView(UIViewDef.DirectiveReady,game_start_data)
        end

        if is_taiwan_rule  then
            UIHelper.ShowView(UIViewDef.TaiwanMahjongGameStart,game_start_data)
        end
    end
    self.dice_cor = nil
end

function M:StartDealCard(disable_anim)
    self.isBeginDeal = true
    if self.deal_cor ~= nil then
        logWarn("self.deal_cor is not nil")
        coroutine.stop(self.deal_cor)
    end
    if disable_anim then
        self:DealCor(disable_anim)
    else
        self.deal_cor = coroutine.start(self.DealCor, self)
    end
end

function M:StartDealCardSeventeen(disable_anim)
    self.isBeginDeal = true
    if self.deal_seventeen_cor ~= nil then
        logWarn("self.deal_seventeen_cor is not nil")
        coroutine.stop(self.deal_seventeen_cor)
    end
    if disable_anim then
        self:DealSeventeenCor(disable_anim)
    else
        self.deal_seventeen_cor = coroutine.start(self.DealSeventeenCor, self)
    end
end

function M:DealCor(disable_anim)

    local curDealCount = 0 --当前发牌轮次(一轮每个人发4张)
    local beginDealSeat = EMjSeatType.MST_OWNER --开始发牌人，一般都是庄家先发
    local curDealSeat = beginDealSeat --当前发牌到的玩家
    local room_data = self.componentOwner:GetEnterRoomData()

    local init_hand_card_num = 0
    if room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then

        init_hand_card_num = GameParam.MTInitHandCountTaiWan + 1

        --台麻
        while self.isBeginDeal do
            if curDealSeat == beginDealSeat then
                curDealCount = curDealCount + 1
            end
    
            if curDealCount > GameParam.DealCount then
                self.isBeginDeal = false
            else
                --每个人都拿4次4张（共16张。庄家在多拿一张即可）
                local dealCardNum = GameParam.DealEachTime

                for  i = 1, dealCardNum do
                    local dealFlag = 0
                    local hands = self.gameTable.handCards[curDealSeat]
                    if hands ~= nil then
                        local index = (curDealCount - 1) * GameParam.DealEachTime + i
                        dealFlag = hands[index]
                    end
                    --Deal
                    local card = self.gameTable:DealFromHeap()
                    if dealFlag ~= 0 then
                        card:ChangeFlag(dealFlag)
                    end
                    local player = self.gameTable.playerChairList[curDealSeat]
                    player:Deal(card)
                    if not disable_anim then
                        local local_pos = card.cardTrans.localPosition
                        if player.isLook then
                            card:SetLocalAngles(cache_vec3:Set(-144, 0, 0))
                        else
                            card:SetLocalAngles(cache_vec3:Set(-90, 0, 0))
                            card.cardTrans.localPosition = cache_vec3:Set(local_pos.x, -GameParam.PrivatePostionHorY, GameParam.PrivatePositionHorZ)
                        end
                    end
                end
                curDealSeat = curDealSeat + 1
                if curDealSeat > room_data.options.player_count then
                    curDealSeat = EMjSeatType.MST_OWNER
                end
            end
        end

    elseif room_data.options.game_mode == EnumDefine.GameModeType.Hidden then
        --隐牌战
        init_hand_card_num = GameParam.MTInitHiddenWarCount + 1
        while self.isBeginDeal do
            if curDealSeat == beginDealSeat then
                curDealCount = curDealCount + 1
            end

            if curDealCount >= 4 then
                self.isBeginDeal = false
            else
                --子家12张，庄家13张
                local dealCardNum = GameParam.DealEachTime
                for  i = 1, dealCardNum do
                    local dealFlag = 0
                    local hands = self.gameTable.handCards[curDealSeat]
                    if hands ~= nil then
                        local index = (curDealCount - 1) * GameParam.DealEachTime + i
                        dealFlag = hands[index]
                    end
                    --Deal
                    local card = self.gameTable:DealFromHeap()
                    if dealFlag ~= 0 then
                        card:ChangeFlag(dealFlag)
                    end
                    local player = self.gameTable.playerChairList[curDealSeat]
                    player:Deal(card)
                    if not disable_anim then
                        local local_pos = card.cardTrans.localPosition
                        if player.isLook then
                            card:SetLocalAngles(cache_vec3:Set(-144, 0, 0))
                        else
                            card:SetLocalAngles(cache_vec3:Set(-90, 0, 0))
                            card.cardTrans.localPosition = cache_vec3:Set(local_pos.x, -GameParam.PrivatePostionHorY, GameParam.PrivatePositionHorZ)
                        end
                    end
                end
                curDealSeat = curDealSeat + 1
                if curDealSeat > room_data.options.player_count then
                    curDealSeat = EMjSeatType.MST_OWNER
                end
            end
        end

    elseif room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
        -- 十七步不在这时候发牌
    else

        init_hand_card_num = GameParam.MTInitHandCount + 1

        while self.isBeginDeal do
            if curDealSeat == beginDealSeat then
                curDealCount = curDealCount + 1
            end
    
            if curDealCount > GameParam.DealCount then
                self.isBeginDeal = false
            else
                local dealCardNum = GameParam.DealEachTime
                if curDealCount == GameParam.DealCount then
                    dealCardNum = GameParam.DealLastTime
                end
                for i = 1, dealCardNum do
                    local dealFlag = 0
                    local hands = self.gameTable.handCards[curDealSeat]
                    if hands ~= nil then
                        local index = (curDealCount - 1) * GameParam.DealEachTime + i
                        dealFlag = hands[index]
                    end
                    --Deal
                    local card
                    if room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
                        card = self.gameTable:CreatePurgatoryCard()
                    else
                        card = self.gameTable:DealFromHeap()
                    end
                    if dealFlag ~= 0 then
                        card:ChangeFlag(dealFlag)
                    end
                    local player = self.gameTable.playerChairList[curDealSeat]
                    player:Deal(card)
                    if not disable_anim then
                        local local_pos = card.cardTrans.localPosition
                        if player.isLook then
                            card:SetLocalAngles(cache_vec3:Set(-144, 0, 0))
                        else
                            card:SetLocalAngles(cache_vec3:Set(-90, 0, 0))
                            card.cardTrans.localPosition = cache_vec3:Set(local_pos.x, -GameParam.PrivatePostionHorY, GameParam.PrivatePositionHorZ)
                        end
                    end
                end
                curDealSeat = curDealSeat + 1
                if curDealSeat > room_data.options.player_count then
                    curDealSeat = EMjSeatType.MST_OWNER
                end
            end
        end
    end

    --庄家多摸一张
    local card
    local isBankerDraw = room_data.options.game_mode ~= EnumDefine.GameModeType.Seventeen
    if isBankerDraw then
        if room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
            card = self.gameTable:CreatePurgatoryCard()
        else
            card = self.gameTable:DealFromHeap()
        end
        local dealFlag = 0
        local hands = self.gameTable.handCards[self.gameTable.banker]
        if hands ~= nil then
            dealFlag = hands[init_hand_card_num]
            card:ChangeFlag(dealFlag)
        end
    end
    local isPublicCard = room_data.options.is_public_card

    self.gameTable:UpdateCurOper(self.gameTable.banker)
    --设置王牌位置
    self.gameTable:PlaceWangPai()

    if isPublicCard then
        for chair_id, player in ipairs(self.gameTable.playerChairList) do
            player:SortHandCard(true)
            player:RepositionHandCard(false)
        end
    else
        local ownerPlayer = self.gameTable.playerChairList[self.gameTable.look_chair_id]
        ownerPlayer:SortHandCard(true)
        ownerPlayer:RepositionHandCard(false)
    end

    if isBankerDraw then
        self.gameTable.playerChairList[self.gameTable.banker]:Draw(card)
    end

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local is_guide = game.game_type == EGameType.PlayGuide
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local is_guide_dis_show = guideModel:GetSkipBaoPaiShowAni() 
    -- if not disable_anim then
    --     --显示宝牌相机动画
    --     if is_guide then
    --         --玩牌引导有些引导是不展示这个动画的
    --         if is_guide_dis_show ~= true  then
    --             Event.Brocast(InternalEvt.on_show_baopai_camera_anim)
    --         end
    --     else
    --         Event.Brocast(InternalEvt.on_show_baopai_camera_anim)
    --     end
    -- end
    if not disable_anim then
        --coroutine.wait(0.3)
        local rotate_card_t = 0.3
        SoundManager.Play(EnumDefine.SoundName.GameStartFlipCard, SoundType.GameAct)
        --翻牌
        for _, player in ipairs(self.gameTable.playerChairList) do
            for __, card in ipairs(player.privateList) do
                local cardTrans = card.cardTrans
                local local_pos = cardTrans.localPosition
                player:SetFilpAnimState(false)
                cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), rotate_card_t):OnComplete(function ()
                    player:SetFilpAnimState(true)
                end)
                cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, 0, 0), rotate_card_t)
                if not player.isLook then
                    card:ShowShadow(false)
                end
            end
        end
        coroutine.wait(rotate_card_t)
        for _, player in ipairs(self.gameTable.playerChairList) do
            if not player.isLook then
                for __, card in ipairs(player.privateList) do
                    local cardTrans = card.cardTrans
                    local local_pos = cardTrans.localPosition
                    if isPublicCard then
                        cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(90, 0, 0), rotate_card_t)
                        cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, 0.016, 0.0146), rotate_card_t)
                    else
                        cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), rotate_card_t)
                        cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, 0, 0), rotate_card_t)
                    end
                    if not player.isLook then
                        if isPublicCard then
                            card:ShowShadowBack()
                        else
                            card:ShowShadowBottom()
                        end
                    end
                end
            end
        end

        if isPublicCard then
            coroutine.wait(rotate_card_t)
            self.gameTable:SetIsShareHands(true)
        end
    else
        if isPublicCard then
            self.gameTable:SetIsShareHands(true)
        end
    end
    --发牌完毕
    --指令战，先不需要准备
    local room_data = self.componentOwner:GetEnterRoomData()
    if room_data and not room_data.options.game_mode == EnumDefine.GameModeType.DirectiveWar then
        --指令战在别的地方开始
        self.componentOwner:OnDealEnd()
    else
        self.componentOwner:OnDealEnd(nil,true)
    end
    self.componentOwner:StartGame()
    self:ExeCacheMsgCor(disable_anim)
    self.deal_cor = nil
end

function M:DealSeventeenCor(disable_anim)
    local room_data = self.componentOwner:GetEnterRoomData()
    for seat = 1, room_data.options.player_count do
        local player = self.gameTable.playerChairList[seat]
        for index = 1, GameParam.MTInitHandCountSeventeen do
            local dealFlag = 0
            local hands = self.gameTable.handCards[seat]
            if hands ~= nil then
                dealFlag = hands[index] or 0
            end
            --Deal
            local card = self.gameTable:DealFromHeap()
            if dealFlag ~= 0 then
                card:ChangeFlag(dealFlag)
            end
            player:Deal(card)
            if not disable_anim then
                local local_pos = card.cardTrans.localPosition
                card:SetLocalAngles(cache_vec3:Set(-90, 0, 0))
                card.cardTrans.localPosition = cache_vec3:Set(local_pos.x, -GameParam.PrivatePostionHorY, GameParam.PrivatePositionHorZ)
            end
        end
    end

    for seat = 1, room_data.options.player_count do
        for index = 1, GameParam.MTInitHandCount do
            local dealFlag = 0
            local hands = self.gameTable.seventeenHandCards[seat]
            if hands ~= nil then
                dealFlag = hands[index] or 0
            end
            --Deal
            local card = self.gameTable:DealFromHeap()
            if dealFlag ~= 0 then
                card:ChangeFlag(dealFlag)
            end
            local player = self.gameTable.playerChairList[seat]
            player:DealSeventeen(card)
            if not disable_anim then
                local local_pos = card.cardTrans.localPosition
                card:SetLocalAngles(cache_vec3:Set(-90, 0, 0))
                card.cardTrans.localPosition = cache_vec3:Set(local_pos.x, -GameParam.PrivatePostionHorY, GameParam.PrivatePositionHorZ)
            end
        end
    end

    local ownerPlayer = self.gameTable.playerChairList[self.gameTable.look_chair_id]
    ownerPlayer:SortHandCard(true)
    ownerPlayer:RepositionHandCard(false)
    ownerPlayer:SortSeventeenHandCard()

    self.isBeginDeal = false

    if not disable_anim then
        --coroutine.wait(0.3)
        local rotate_card_t = 0.3
        SoundManager.Play(EnumDefine.SoundName.GameStartFlipCard, SoundType.GameAct)
        --翻牌
        for _, player in ipairs(self.gameTable.playerChairList) do
            for __, card in ipairs(player.privateList) do
                local cardTrans = card.cardTrans
                local local_pos = cardTrans.localPosition
                --player.privateList[i]:DoDealAnim(3)
                cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), rotate_card_t)
                cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, 0, 0), rotate_card_t)
                if not player.isLook then
                    card:ShowShadow(false)
                end
            end

            for __, card in ipairs(player.privateListSeventeen) do
                local cardTrans = card.cardTrans
                local local_pos = cardTrans.localPosition
                --player.privateList[i]:DoDealAnim(3)
                cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), rotate_card_t)
                cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, 0, 0), rotate_card_t)
            end
        end
        coroutine.wait(rotate_card_t)
        for _, player in ipairs(self.gameTable.playerChairList) do
            if not player.isLook then
                for __, card in ipairs(player.privateList) do
                    local cardTrans = card.cardTrans
                    local local_pos = cardTrans.localPosition
                    cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), rotate_card_t)
                    cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, 0, 0), rotate_card_t)
                    card:ShowShadowBottom()
                end
            end

            for __, card in ipairs(player.privateListSeventeen) do
                local cardTrans = card.cardTrans
                local local_pos = cardTrans.localPosition
                cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), rotate_card_t)
                cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, 0, 0), rotate_card_t)
                card:ShowShadowBottom()
            end
        end
    end

    Event.Brocast(InternalEvt.on_deal_end, self.gameTable:GetLookPlayer().privateList, true)
    Event.Brocast(InternalEvt.update_seventeen_hand_cards_page_btn)

    self.gameTable:OnDealEnd(self.componentOwner.startData)

    self.deal_seventeen_cor = nil
end

function M:ExeCacheMsgCor(disable_anim)
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local cacheFun = gameModel:GetCacheMsg()
    while cacheFun ~= nil do
        cacheFun()
        cacheFun = gameModel:GetCacheMsg()
        -- if not disable_anim then
        --     coroutine.wait(0.1)
        -- end
    end
    gameModel:OnStartRecvMsg()
end

function M:ExeCacheMsg()
    coroutine.start(self.ExeCacheMsgCor, self, true)
end

return M