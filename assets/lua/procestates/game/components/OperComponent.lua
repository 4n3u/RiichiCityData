local M = class()
local csharp = csharp
local GameModules = GameModules
local CommonHelper = CommonHelper

local isMobilePlatform = csharp.Application.isMobilePlatform
local Application = csharp.Application
local Input = csharp.Input
local TouchPhase = TouchPhase
local Util = csharp.Util
local Time = Time
local Physics = UnityEngine.Physics
local cache_vec3 = Vector3.New(0, 0, 0)
local TimerTable = require "Common.TimerTable"

local type_LuaDataBinderComp = typeof(csharp.LuaDataBinderComp)
local touch_out_distance = 140

function M:Init(gameNormal)

    local rato = 1080 / csharp.Screen.height
    touch_out_distance = 140 / rato

    self.lockCamera = gameNormal:GetLockCamera()
    self.gameTable = gameNormal:GetGameTable()
    self.componentOwner = gameNormal
    
    csharp.EventHandlerComp.s_onDrag = function(eventHandler, eventData)
        self:OnDrag(eventHandler, eventData)
    end
    csharp.EventHandlerComp.s_onBeginDrag = function(eventHandler, eventData)
        self:OnBeginDrag(eventHandler, eventData)
    end
    csharp.EventHandlerComp.s_onEndDrag = function(eventHandler, eventData)
        self:OnEndDrag(eventHandler, eventData)
    end
    csharp.EventHandlerComp.s_onPointerEnter = function(eventHandler, eventData)
        self:OnPointerEnter(eventHandler, eventData)
    end
    csharp.EventHandlerComp.s_onPointerExit = function(eventHandler, eventData)
        self:OnPointerExit(eventHandler, eventData)
    end
    csharp.EventHandlerComp.s_onPointerClick = function(eventHandler, eventData)
        self:OnPointerClick(eventHandler, eventData)
    end
    csharp.EventHandlerComp.s_onPointerDown = function(eventHandler, eventData)
        self:OnPointerDown(eventHandler, eventData)
    end
    
    csharp.EventHandlerComp.s_onPointerUp = function(eventHandler, eventData)
        self:OnPointerUp(eventHandler, eventData)
    end

    self.startOperate = false
    self.isPlayingClickAudio = false
    -- if not csharp.Application.isMobilePlatform then
    --     LateUpdateBeat:Add(self.OnUpdate, self)
    -- end
    
    -- local EmptyClickGo = csharp.GameObject.Find("LockCamera/EmptyClick")
    -- local handler = EmptyClickGo:GetComponent("EventHandlerComp")
    -- handler.onPointerClick = function(eventHandler, eventData)
    --     --点击了空白位置
    --     self:OnClickEmpty()
    -- end
    self:UpdateLiPai()
    self.out_card_list = nil
    self.timerTable = TimerTable.new()
    self.mousePosTimerTable = TimerTable.new()
    
end


function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.on_deal_end, self.OnDealEnd)
    Event.AddSelfListener(self, InternalEvt.on_out_card, self.OnOutCard)
    Event.AddSelfListener(self, InternalEvt.on_do_action_end, self.OnDoActionEnd)
    Event.AddSelfListener(self, InternalEvt.update_ting_info, self.OnUpdateTingInfo)

    --Event.AddSelfListener(self, NetEvt.cmd_game_action_brc, self.OnCMDGameActionBrc)
    Event.AddSelfListener(self, InternalEvt.on_lizhi_select_out_card, self.OnLiZhiSelectOutCard)
    Event.AddSelfListener(self, InternalEvt.on_xuangao_ting_select_out_card, self.OnXuanGaoTingSelectOutCard)
    Event.AddSelfListener(self, InternalEvt.on_ak_xuangao_ting_select_out_card, self.OnAKXuanGaoTingSelectOutCard)
    Event.AddSelfListener(self,InternalEvt.on_youyou_xuangao_ting_select_out_card,self.OnYouYouXuanGaoTingSelectOutCard)


    Event.AddSelfListener(self, InternalEvt.on_directive_select_out_card, self.OnDirectiveLizhiOutCard)

    Event.AddSelfListener(self, InternalEvt.on_click_oper, self.OnClickOper)

    Event.AddSelfListener(self, InternalEvt.on_click_lizhi_ret, self.OnClickLiZhiRet)

    Event.AddSelfListener(self, InternalEvt.update_operate_set, self.OnUpdateOperateSet)
    --Event.AddSelfListener(self, InternalEvt.on_draw_card, self.OnDrawCard)

    Event.AddSelfListener(self, InternalEvt.on_global_point_down, self.OnGlobalPointDown)
    Event.AddSelfListener(self, InternalEvt.on_reset_operate_set, self.UpdateLiPai)
    
    Event.AddSelfListener(self, InternalEvt.wait_auto_moqie_ing, self.OnAutoMoQieIng)
    Event.AddSelfListener(self, InternalEvt.recv_current_action_tips, self.OnRecvCurrentActionTips)
    Event.AddSelfListener(self, InternalEvt.show_game_end, self.OnShowGameEnd)
    Event.AddSelfListener(self, InternalEvt.CMD_APPLICATION_PAUSE, self.OnCMDApplicationPause)

    Event.AddSelfListener(self, NetEvt.rsp_game_action, self.OnRSPGameAction)
    Event.AddSelfListener(self, InternalEvt.directive_out_card, self.OnDirectiveOutCard)
    Event.AddSelfListener(self,InternalEvt.on_player_sort_card, self.OnPlayerSortCard)
    Event.AddSelfListener(self, NetEvt.cmd_action_start,self.OnCmdActionStart)

    Event.AddSelfListener(self, InternalEvt.update_seventeen_hand_cards_page_btn, self.OnUpdateSeventeenHandCardsPageBtn)
    --悠悠麻将跳过操作
    Event.AddSelfListener(self, InternalEvt.on_youyou_opt_skip, self.OnDoActionEnd)
    Event.AddSelfListener(self, NetEvt.cmd_in_card_brc, self.OnDoActionEnd)
    Event.AddSelfListener(self,InternalEvt.player_play_action_done,self.OnPlayerPlayActionDone)
    Event.AddSelfListener(self,InternalEvt.on_bleed_select_zimo_card,self.OnBleedSelectZimoCard)
    Event.AddSelfListener(self, InternalEvt.on_purgatory_select_zimo_card, self.OnPurgatorySelectZiMoCard)


end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    csharp.EventHandlerComp.s_onDrag = nil
    csharp.EventHandlerComp.s_onBeginDrag = nil
    csharp.EventHandlerComp.s_onEndDrag = nil
    csharp.EventHandlerComp.s_onPointerEnter = nil
    csharp.EventHandlerComp.s_onPointerExit = nil
    csharp.EventHandlerComp.s_onPointerClick = nil
    csharp.EventHandlerComp.s_onPointerDown = nil

    -- if not csharp.Application.isMobilePlatform then
    --     LateUpdateBeat:Remove(self.OnUpdate, self)
    -- end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.mousePosTimerTable ~= nil then
        self.mousePosTimerTable:Clear()
        self.mousePosTimerTable = nil
    end
    self.isPlayingClickAudio = false
    self.curErrorTime = 0
end

function M:Reset()
    self.purgatoryZiMoCandidates = nil
    self.is_li_zhi = false
    self.is_select_lizhi = false
    self.is_select_tianhe_card = false
    self.waitingServer = false
    self.lastMousePos = nil
    self.selectCard = nil
    self.reqOutCard = nil
    self.isPlayingClickAudio = false
    self:ClearLiZhiInfo()
    self:ClearTingTips()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
end

--是否按下
local function IsTouchUp()
    if isMobilePlatform then
        if Input.touchCount > 0 then
            local touch_phase = Input.GetTouch(0).phase
            --if touch_phase ~= TouchPhase.Ended and touch_phase ~= TouchPhase.Canceled then
            if touch_phase == TouchPhase.Ended then
                return true
            end
        else
            return Input.GetMouseButtonUp(0)
        end
    else
        --在电脑上
        --return Input.GetMouseButton(0)
        return Input.GetMouseButtonUp(0)
    end

    return false
end

local function IsTouchDown()
    if isMobilePlatform then
        if Input.touchCount > 0 then
            local touch_phase = Input.GetTouch(0).phase
            if touch_phase == TouchPhase.Began then
                return true
            end
        else
            return Input.GetMouseButtonDown(0)
        end
    else
        --在电脑上
        return Input.GetMouseButtonDown(0)
    end

    return false
end


function M:ReqOutCard(player, card, isAuto)
    --引导出牌
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local is_guide = game.game_type == EGameType.PlayGuide
    if is_guide then
        Event.Brocast(InternalEvt.guide_out_card,card)
        return 
    end

    if card and card:IsYouFlag() then
        --you牌只能打出
        return
    end
    
    if self.componentOwner:GetIsSelectAction() and not self.is_select_lizhi and not isAuto
        and not self.is_select_xuangao_ting and not self.purgatoryZiMoCandidates then
        logWarn("Must Select action first!")
        return false
    end
    self.isPlayingClickAudio = false
    self.timerTable:Clear()
    ---@type NormalGameModel
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local room_data = self.componentOwner:GetEnterRoomData()
    local game_mode = room_data.options.game_mode
    local toIndex = player:GetMoveIndexByOutCard(card)
    --logWarn("toIndex:%s", toIndex)
    local is_li_zhi = false
    --之前选择过立直操作
    local li_zhi_operate = EMjLiZhiOperate.Normal
    if self.is_select_lizhi then
        is_li_zhi = true
        if self.lizhi_action_info.action == EMjActionType.ActionKaiLiZhi then
            li_zhi_operate = EMjLiZhiOperate.KaiLiZhi
        end
    end

    if not is_li_zhi and player:GetIsLiZhi() and game_mode ~= EnumDefine.GameModeType.Seventeen then
        if card ~= player.lastDrawCard then
            logWarn("is lizhi can't change card!")
            return false
        end
    end

    local is_xuangao_ting = false
    if self.is_select_xuangao_ting then
        is_xuangao_ting = true
    end

    if not is_xuangao_ting and player:GetIsXuanGaoTing() then
        if card ~= player.lastDrawCard then
            logWarn("is xuangaoting can't change card!")
            return true
        end
    end

    if game_mode == EnumDefine.GameModeType.AK2P then
        normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, is_li_zhi, li_zhi_operate,false,is_xuangao_ting)
    elseif game_mode == EnumDefine.GameModeType.YouYou then
        normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, is_li_zhi, li_zhi_operate,false,false,is_xuangao_ting)
    elseif game_mode == EnumDefine.GameModeType.Seventeen then
        if not player:GetIsLiZhi() and not is_li_zhi then
            return false
        else
            normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, is_li_zhi, li_zhi_operate,is_xuangao_ting)
        end
    elseif game_mode == EnumDefine.GameModeType.Bleed then
        if card:IsUniFlag() then
            CommonHelper.ShowTips(i18NStr.Fury_Waves_Error_3)
            return
        end

        if self.is_select_tianhe_card then
           --选择天和的牌
           GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(EMjActionType.ActionZiMo, card:GetFlag())
        else
            normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, is_li_zhi, li_zhi_operate,is_xuangao_ting)
        end

    elseif game_mode == EnumDefine.GameModeType.Purgatory then
        local flag = card:GetFlag()
        if not player:CanPurgatoryDiscard(flag) then
            return false
        end
        if self.purgatoryZiMoCandidates then
            if isAuto or self.waitingServer or card:IsDisable()
                or TableUtil.IndexOf(self.purgatoryZiMoCandidates, card) == -1 then
                return false
            end
            self.waitingServer = true
            player.purgatoryInfo.selectedZiMoCard = card
            card:BackToSrcPos(true)
            Event.Brocast(InternalEvt.on_click_oper, EMjActionType.ActionZiMo, {
                action = EMjActionType.ActionZiMo,
                card = flag
            })
            return true
        end
        normalGameModel:ReqOutCard(flag, card:GetIndexOfSet(), toIndex, is_li_zhi, li_zhi_operate, is_xuangao_ting)
    else
        normalGameModel:ReqOutCard(card:GetFlag(), card:GetIndexOfSet(), toIndex, is_li_zhi, li_zhi_operate,is_xuangao_ting)
    end

    if is_li_zhi then
        self.is_li_zhi = true
    end
    
    if is_xuangao_ting then
        self.is_xuangao_ting = true
    end

    self.gameTable:OnLocalPlayerReqOutCard()
    self.waitingServer = true
    self.reqOutCard = card
    --出牌后立即隐藏
    if self.reqOutCard ~= nil then
        self.reqOutCard:ShowCard(false)
    end

    --判断是否非法出牌  点击牌的时候，如果恰好是该牌的正中央，那么可能有问题
    local room_data = self.componentOwner:GetEnterRoomData()
    local game_play = room_data and room_data.options.game_play
    if game_play == EnumDefine.GamePlayType.Rank and not csharp.Application.isMobilePlatform then
        ---@type NormalGameModel
        local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        local operateSet = normalGameModel:GetOperateSet()
        local isAuto = true
        if operateSet and operateSet[4] ~= nil then
            isAuto = operateSet[4]
        end
        if not isAuto then
            local curMousePos = Input.mousePosition
            local curPos = self.lockCamera:ScreenToWorldPoint(cache_vec3:Set(curMousePos.x, curMousePos.y, curMousePos.z))
            local curCardPos = card.cardTrans.position
            local posXoffest = curPos.x - curCardPos.x
            if self.curErrorTime == nil then
                self.curErrorTime = 0
            end
            if posXoffest >= -0.002 and posXoffest <= 0.002 then
                self.curErrorTime = self.curErrorTime + 1
                if self.curErrorTime >= 5 then
                    self.curErrorTime = 0
                    normalGameModel:ReqMouseAbnormal()
                    --logError("检测到鼠标瞬移！！！")
                end
            else
                self.curErrorTime = 0
            end
        end
    end

    return true
end

 function M:OnUpdate()
    if self.waitingServer or not self.startOperate then
        return
    end

    if self.drag_card == nil then
        return
    end
    local mousePos = Input.mousePosition
    local curPos = self.lockCamera:ScreenToWorldPoint(cache_vec3:Set(mousePos.x, mousePos.y, self.screenPoint.z - 0.1))
    self.drag_card.cardTrans.position = curPos
end

function M:OnDrag(eventHandler, eventData)
    if self.waitingServer or not self.startOperate then
        return
    end
    if self.drag_card == nil then
        return
    end
    local curCard = eventHandler.luaTable
    local cardTrans = curCard.cardTrans
    if self.screenPoint == nil then
        return
    end

    local curPos = self.lockCamera:ScreenToWorldPoint(cache_vec3:Set(eventData.position.x, eventData.position.y, self.screenPoint.z - 0.1))
    cardTrans.position = curPos
    self.is_draging = true
    if self.isLiPai then
        return
    end

    local isLookPlayerOutCard = false
    local curPlayer = self.gameTable:GetCurOperPlayer()
    if curPlayer ~= nil and curPlayer == self.lockPlayer then
        --轮到出牌阶段
        isLookPlayerOutCard = true
    end

    local end_screen_pos = self.lockCamera:WorldToScreenPoint(curCard.cardTrans.position)
    local drag_distance = end_screen_pos.y  - self.screenPoint.y

    --修改ing
    if isLookPlayerOutCard and (drag_distance > touch_out_distance) then

        return
    end
    --手牌变动
    local cur_hand_card_num = #self.lockPlayer.privateList 
    if self.handCount ~= cur_hand_card_num then 
        self.handCount = cur_hand_card_num
        self.hand_cards = {}
        for _, card in ipairs(self.lockPlayer.privateList) do
            if card ~= curCard then
                table.insert(self.hand_cards, card)
            end
        end
    end

    local curCardPosX = cardTrans.position.x
    local curCardPosLeft = curCardPosX - GameParam.MjCardW / 2
    local curCardPosRight = curCardPosX + GameParam.MjCardW / 2
    local delta = eventData.delta
    if delta.x == 0 then
        return
    end
    
    local curIdx = 0
    local moveDir = 0

     --向右移动
    if delta.x > 0 then
        for idx = 1, self.handCount - 1 do
            local card = self.hand_cards[idx]
            local posX = card.cardTrans.position.x
            local posLeft = posX - GameParam.MjCardW / 2
            if curCardPosRight > posLeft then
                curIdx = idx
            else
                break
            end

        end
        curIdx = curIdx + 1
        moveDir = 1
    else
        for idx = self.handCount - 1, 1, -1 do
            local card = self.hand_cards[idx]
            local posX = card.cardTrans.position.x
            local posRight = posX + GameParam.MjCardW / 2
            if curCardPosLeft < posRight then
                curIdx = idx
            else
                break
            end
        end
        moveDir = -1
    end

    if curIdx ~= self.preIndex and self.preMoveDir ~= moveDir then
        self.preMoveDeltaX = moveDir
        self.preIndex = curIdx
        --log("curIdx:%s", curIdx)
        local beginPosX = 0
        cache_vec3:Set(0, 0, 0)
        local privateCount = self.handCount
        local room_data = self.componentOwner:GetEnterRoomData()
        if room_data and room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
            local total_x = GameParam.MjCardW * (GameParam.MTInitHandCountTaiWan)
            beginPosX = total_x  - privateCount * GameParam.MjCardW
        end

        for i = 1, self.handCount - 1 do
            local card = self.hand_cards[i]
            if curIdx == 0 then
                cache_vec3.x = GameParam.MjCardW * (i) + beginPosX
            elseif i < curIdx then
                cache_vec3.x = GameParam.MjCardW * (i - 1) + beginPosX
            elseif i > curIdx then
                cache_vec3.x = GameParam.MjCardW * (i) + beginPosX
            else
                --i == curIdx
                if delta.x > 0 then
                    cache_vec3.x = GameParam.MjCardW * (i) + beginPosX
                else
                    cache_vec3.x = GameParam.MjCardW * (i) + beginPosX
                end
                
            end
            card.cardTrans.localPosition = cache_vec3
        end
    end

end

function M:OnBeginDrag(eventHandler, eventData)

    local is_exchane_card = self.gameTable:IsBleedExchange()
    if is_exchane_card then
        return
    end

    local is_wait_exchange = self.gameTable:IsWaitExchangeCard()
    if is_wait_exchange then
        return
    end

    self.is_draging = false
    local curCard = eventHandler.luaTable
    self.start_drag_pos = curCard.cardTrans.position
    if self.waitingServer or not self.startOperate then
        return
    end
    --某些情况下出牌时 按住牌不松，会导致牌出完后 还能响应事件
    if not curCard.is_lock_view then
        return
    end
    if curCard:IsOutCard() then
        return
    end
    if self.selectCard ~= curCard then
        log("OnBeginDrag selectCard and curCard not eq")
        if self.point_down_card ~= self.selectCard then
            log("OnBeginDrag point_down_card ~= selectCard")
        end
        if self.selectCard == nil then
            log("OnBeginDrag selectCard is nil")
        end
    end
    
    if self.selectCard ~= nil then
        --self.selectCard:UnSelect()
        self.selectCard.isUp = false
        self.selectCard = nil
    end
    --local worldPos = eventData.pointerCurrentRaycast.worldPosition
    --local screenPos = self.lockCamera:WorldToScreenPoint(worldPos)
    self.lockPlayer = self.gameTable:GetLocalPlayer()
   
    self.preIndex = -1
    self.preMoveDir= 0
    --初始化用于拖动排序的手牌
    self.hand_cards = {}
    self.handCount = #self.lockPlayer.privateList
    for _, card in ipairs(self.lockPlayer.privateList) do
        if card ~= curCard then
            table.insert(self.hand_cards, card)
        end
    end
    self.startPos = eventData.position
    local curPlayer = self.gameTable:GetCurOperPlayer()
    
    if curPlayer ~= nil and curPlayer == self.lockPlayer then
        --轮到出牌阶段
        self.isOutCard = true
    else
        self.isOutCard = false
    end
    curCard:KillTweens()
    self.drag_card = curCard
    self.start_screen_pos = self.lockCamera:WorldToScreenPoint(curCard.cardTrans.position)
    log("start_screen_pos = %s", self.start_screen_pos.y)

    Event.Brocast(InternalEvt.on_update_select_card, curCard)
    --禁用其他手牌事件
    -- if GameParam.OperOutCardType == EMjOperOutCardType.SingleClick and not csharp.Application.isMobilePlatform then
    --     for _, card in ipairs(self.lockPlayer.privateList) do
    --         if card ~= curCard then
    --             card.dataBinder.boxCollider.enabled = false
    --         end
    --     end
    -- end
end

function M:OnEndDrag(eventHandler, eventData)
    
    local is_exchane_card = self.gameTable:IsBleedExchange()
    if is_exchane_card then
        return
    end

    local is_wait_exchange = self.gameTable:IsWaitExchangeCard()
    if is_wait_exchange then
        return
    end

    self.is_draging = false
    local curCard = eventHandler.luaTable
    if self.waitingServer or not self.startOperate then
        if self.drag_card then
            self.drag_card:BackToSrcPos()
        end
        return
    end
    
    if self.drag_card == nil then
        return
    end
    
    self.drag_card = nil
    Event.Brocast(InternalEvt.on_update_select_card, nil)
    if curCard:IsOutCard() then
        return
    end
    
    if self.isOutCard then
        local end_screen_pos = self.lockCamera:WorldToScreenPoint(curCard.cardTrans.position)
        local drag_distance = end_screen_pos.y  - self.screenPoint.y
        if drag_distance > touch_out_distance then
            
            if not self:ReqOutCard(self.lockPlayer, curCard) then
                curCard:BackToSrcPos()
                if self.in_ting_info ~= nil then
                    Event.Brocast(InternalEvt.show_hu_cards_tips, false)
                end
            end
        else
           
            local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
            if not operateSet[EMjOperateType.Li] then
                --手动理牌
                
                if curCard then
                    
                    self:HandSortCard(curCard)
                end
            else
                
                curCard:BackToSrcPos()
                if self.in_ting_info ~= nil then
                    Event.Brocast(InternalEvt.show_hu_cards_tips, false)
                end
            end
        end
        return
    end
   
    local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
    if operateSet[EMjOperateType.Li] then

        curCard:ResetUpCount()
        local room_data = self.componentOwner:GetEnterRoomData()
        if room_data and ( room_data.options.game_mode == EnumDefine.GameModeType.TaiWan or room_data.options.game_play == EnumDefine.GamePlayType.YouYou) then
            self.lockPlayer:RepositionHandCard(true, false)

        else
            self.lockPlayer:RepositionHandCard(true, true)
        end
        return
    end

    self:HandSortCard(curCard)
end


function M:HandSortCard(curCard)


    local preIndexOfSet = curCard:GetIndexOfSet()
    if self.preIndex <= 0 then
        self.preIndex = 1
    end
    if preIndexOfSet ~= self.preIndex then
        curCard:ResetUpCount()
        table.remove(self.lockPlayer.privateList, preIndexOfSet)
        
        local insert_idx = self.preIndex
        for i = insert_idx,1,-1 do
            if #self.lockPlayer.privateList + 1 >= i then               
                insert_idx = i
                break
            end
        end
        table.insert(self.lockPlayer.privateList, insert_idx, curCard)

        for _, card in ipairs(self.lockPlayer.privateList) do
            card:SetIndexOfSet(_)
        end
        self.lockPlayer:RepositionHandCard(true, false)
    else
        curCard:BackToSrcPos()
    end
end


function M:OnPointerEnter(eventHandler, eventData)
    local is_exchange = self.gameTable:IsBleedExchange()
    if is_exchange then
        return
    end

    local is_wait_exchange = self.gameTable:IsWaitExchangeCard()
    if is_wait_exchange then
        return
    end


    eventData:Use()
    local curCard = eventHandler.luaTable
    if curCard == nil then
        return
    end
    if not self.startOperate then
        return
    end
    if GameParam.OperOutCardType ~= EMjOperOutCardType.SingleClick and not csharp.Application.isMobilePlatform then
        return
    end
    if self.drag_card ~= nil then
        return
    end
    if curCard:IsOutCard() then
        return
    end
    if self.point_down_card ~= nil then
        if self.selectCard == nil then
            self.selectCard = curCard
            self.selectCard:OnClick()
            Event.Brocast(InternalEvt.on_update_select_card, self.selectCard)
            log("OnPointerEnter selectCard is nil")
        else
            log("OnPointerEnter point_dow ret")
        end
        return
    end
    if self.selectCard ~= nil and self.selectCard ~= curCard then
        self.selectCard:UnSelect()
    end
    if self.selectCard ~= curCard then
        self.selectCard = curCard
        self.selectCard:OnClick()
    elseif self.selectCard == curCard then
        local localPlayer = self.gameTable:GetLocalPlayer()
        local curPlayer = self.gameTable:GetCurOperPlayer()
        if localPlayer == curPlayer then
            self.selectCard:AddUpCount()
        else
            self.selectCard:UnSelect()
            self.selectCard = nil
            if self.in_ting_info ~= nil then
                Event.Brocast(InternalEvt.show_hu_cards_tips, false)
            end
        end
    end
    if self.isPlayingClickAudio ~= true then
        self.isPlayingClickAudio = true
        --SoundManager.Play(EnumDefine.SoundName.GameClickCard, SoundType.UI)
        CommonHelper.PlayTiPaiAudio();
        self.timerTable:Append(function()
            self.isPlayingClickAudio = false
        end, 0.03, 1)
    end
    self:ShowTingTips()
    Event.Brocast(InternalEvt.on_update_select_card, self.selectCard)
end

function M:OnPointerExit(eventHandler, eventData)
    local is_exchange = self.gameTable:IsBleedExchange()
    if is_exchange then
        return
    end

    local is_wait_exchange = self.gameTable:IsWaitExchangeCard()
    if is_wait_exchange then
        return
    end


    eventData:Use()
    local curCard = eventHandler.luaTable
    if curCard == nil then
        return
    end
    if not self.startOperate then
        return
    end
    if curCard:IsOutCard() then
        return
    end
    if GameParam.OperOutCardType ~= EMjOperOutCardType.SingleClick and not csharp.Application.isMobilePlatform then
        return
    end

    if self.point_down_card ~= nil then
        log("OnPointerExit point down ret")
        return
    end
    if self.drag_card ~= nil then
        return
    end
    local selectCard = self.selectCard
    if selectCard ~= nil and (self.selectCard ~= curCard or not csharp.Application.isMobilePlatform ) then
        selectCard:UnSelect()
        self.selectCard = nil
    end

    if self.in_ting_info ~= nil and self.selectCard == nil then
        Event.Brocast(InternalEvt.show_hu_cards_tips, false)
    end
    if self.selectCard == nil then
        Event.Brocast(InternalEvt.on_update_select_card, nil)
    end
end

function M:OnPointerClick(eventHandler, eventData)
    --等待换牌的过程中
    local is_wait_exchange = self.gameTable:IsWaitExchangeCard()
    if is_wait_exchange then
        return
    end
    --选牌做交换
    local is_exchange = self.gameTable:IsBleedExchange()
    if is_exchange then
        local lookPlayer = self.gameTable:GetLookPlayer()
        local curCard = eventHandler.luaTable
        if curCard == nil then
            return
        end

        if curCard:IsUniFlag() then
            return
        end


        if curCard.isUp then
            curCard:MoveDown()
            lookPlayer:RemoveExchangeCard(curCard)
        else
            local is_full = lookPlayer:IsFullExchangeCard()
            if is_full then
                return
            end
            curCard:MoveUp()
            lookPlayer:AddExchangeCard(curCard)
        end
        return
    end
    local curCard = eventHandler.luaTable
    if curCard == nil then
        return
    end
    if not self.startOperate then
        return
    end
    self.point_down_card = nil
    if GameParam.OperOutCardType == EMjOperOutCardType.SingleClick and self.drag_card == nil and IsTouchUp() then
        if self.waitingServer then
            return
        end
        local curCard = eventHandler.luaTable
        local localPlayer = self.gameTable:GetLocalPlayer()
        local curPlayer = self.gameTable:GetCurOperPlayer()
        if curPlayer ~= nil and curPlayer == localPlayer and curCard ~= nil then
            self:ReqOutCard(localPlayer, curCard)
        end        
    end
end

function M:OnPointerDown(eventHandler, eventData)


    local is_exchange = self.gameTable:IsBleedExchange()
    if is_exchange then
        return
    end

    local is_wait_exchange = self.gameTable:IsWaitExchangeCard()
    if is_wait_exchange then
        return
    end
    if IsTouchDown() == false then
        return
    end
    eventData:Use()
    local curCard = eventHandler.luaTable
    if curCard == nil then
        return
    end
    if not self.startOperate then
        return
    end

    if curCard:IsOutCard() then
        return
    end
    self.screenPoint = self.lockCamera:WorldToScreenPoint(curCard.cardTrans.position)
    --某些情况下出牌时 按住牌不松，会导致牌出完后 还能响应事件
    if not curCard.is_lock_view then
        return
    end

    if GameParam.OperOutCardType == EMjOperOutCardType.SingleClick and not csharp.Application.isMobilePlatform  then
        self.point_down_card = curCard
        if self.selectCard ~= nil then
            if self.selectCard ~= curCard then
                self.selectCard:UnSelect()
                self.selectCard = curCard
                self.selectCard:OnClick()
                Event.Brocast(InternalEvt.on_update_select_card, self.selectCard)
            end
        end
        return
    end

    local localPlayer = self.gameTable:GetLocalPlayer()
    if self.selectCard ~= nil then
        if self.waitingServer then
            return
        end

        local curPlayer = self.gameTable:GetCurOperPlayer()
        if curPlayer == nil and self.gameTable.curOutCard == nil then
            logError("CurOperPlayer is nil and last out card is nil")
        end
        if curPlayer ~= nil and curPlayer == localPlayer and self.selectCard == curCard and IsTouchDown() then
            if GameParam.OperOutCardType == EMjOperOutCardType.DoubleClick  then--PC 平台的双击出牌
                --print("OnPointer ",Input.GetMouseButtonDown(0),Input.touchCount);
                if not csharp.Application.isMobilePlatform then
                    self:ReqOutCard(localPlayer, self.selectCard)
                elseif csharp.Application.isMobilePlatform and Input.GetMouseButtonDown(0) and Input.touchCount <= 0 then--兼容移动端 蓝牙鼠标
                    self:ReqOutCard(localPlayer, self.selectCard)
                end
            end
        else
            if self.selectCard ~= curCard then
                self.selectCard:UnSelect()
                self.selectCard = curCard
                self.selectCard:OnClick()
                self:ShowTingTips()
            else
                if not csharp.Application.isMobilePlatform then
                    self.selectCard:UnSelect()
                    self.selectCard = nil
                    if self.in_ting_info ~= nil then
                        Event.Brocast(InternalEvt.show_hu_cards_tips, false)
                    end
                end
            end
        end
    else
        self.selectCard = curCard
        self.selectCard:OnClick()
        if self.waitingServer then
            return
        end
        self:ShowTingTips()
    end
   
    --SoundManager.Play(EnumDefine.SoundName.GameClickCard, SoundType.UI)
    CommonHelper.PlayTiPaiAudio();
    Event.Brocast(InternalEvt.on_update_select_card, self.selectCard)
end

function M:OnPointerUp(eventHandler, eventData)
    local is_exchange = self.gameTable:IsBleedExchange()
    if is_exchange then
        return
    end

    local is_wait_exchange = self.gameTable:IsWaitExchangeCard()
    if is_wait_exchange then
        return
    end

    local curCard = eventHandler.luaTable
    if curCard == nil then
        return
    end
    if not self.startOperate then
        return
    end
    --log("OnPointerUp %s", curCard:GetFlag())
    if GameParam.OperOutCardType == EMjOperOutCardType.SingleClick and not csharp.Application.isMobilePlatform  then
        self.point_down_card = nil
    end
    if curCard:IsOutCard() then
        return
    end
    if  csharp.Application.isMobilePlatform  then--移动平台的 单机 双击出牌
        local localPlayer = self.gameTable:GetLocalPlayer()
        if self.selectCard ~= nil then
            if self.waitingServer then
                return
            end
            local curPlayer = self.gameTable:GetCurOperPlayer()
            if curPlayer == nil and self.gameTable.curOutCard == nil then
                logError("CurOperPlayer is nil and last out card is nil")
            end
            if curPlayer ~= nil and curPlayer == localPlayer and self.selectCard == curCard and IsTouchUp() then
                if GameParam.OperOutCardType == EMjOperOutCardType.DoubleClick then
                    if self.selectCard.upCount > 1 then
                        self:ReqOutCard(localPlayer, self.selectCard)
                    end
                else
                    self:ReqOutCard(localPlayer, self.selectCard)
                end

            end
        end
    end
end

function M:OnClickEmpty()
    log("OperComp OnClickEmpty")
    if not self.startOperate then
        return
    end
    if self.selectCard ~= nil then
        if not self.selectCard:IsOutCard() then
            self.selectCard:UnSelect()
        end
        self.selectCard = nil
        Event.Brocast(InternalEvt.on_update_select_card, self.selectCard)
        if self.in_ting_info ~= nil then
            Event.Brocast(InternalEvt.show_hu_cards_tips, false)
        end
    end
end

--[[
    点击到了手牌也算是UI
]]
function M:OnGlobalPointDown(is_click_ui)
    if not is_click_ui then
        self:OnClickEmpty()
        GameModules.UIMgr:PlayClickEffect()
    else
        local selectGo = csharp.EventSystem.current.currentSelectedGameObject
        if not FunctionUtil.IsNil(selectGo) then
            if selectGo.tag == "MjTile" or selectGo.tag == "UnPlayClickEffect" then
                --logWarn("click mj tile")sBtn
            else
                --logWarn("click %s", selectGo.tag)
                GameModules.UIMgr:PlayClickEffect()
                self:OnClickEmpty()
            end
        end
    end
end

function M:ShowTingTips()

    if self.in_ting_info ~= nil and self.selectCard ~= nil then
        --显示立直提示
        local isFind = false
        local player = self.componentOwner:GetLookPlayer()
        for _, info in ipairs(self.in_ting_info) do
            if (info.discard_card & 0xFF) == self.selectCard:GetRealFlag() then
                local lizhi_type = nil 
                if self.lizhi_action_info then
                    lizhi_type = self.lizhi_action_info.action 
                end
                local need_add_val = 0
                local flag = self.selectCard:GetFlag()
                local real_flag = info.discard_card & 0xFF
                if real_flag == 5 or real_flag == 21 or real_flag == 37 then
                    if info.is_discard_bao then
                        --如果当前的数据是用打宝牌算的，此时打宝牌的话不+1,打非宝牌的话+1
                        if not GameHelper.IsChiBaoPai(flag) then
                            need_add_val = 1
                        end
                    else
                        --如果当前的数据是用非宝牌算的，此时打宝牌的话-1
                        if GameHelper.IsChiBaoPai(flag) then
                            need_add_val = -1
                        end
                    end
                  end
                Event.Brocast(InternalEvt.show_hu_cards_tips, true, info, player:GetIsLiZhi(), self.is_select_lizhi,lizhi_type,need_add_val)
                isFind = true
                break
            end
        end
        if not isFind then
            Event.Brocast(InternalEvt.show_hu_cards_tips, false)
        end
    end
end

function M:ClearTingTips()
    local room_data = self.componentOwner:GetEnterRoomData()
    local game_mode = room_data.options.game_mode
    --ki
    if self.in_ting_info ~= nil or game_mode == EnumDefine.GameModeType.Seventeen then
        self.in_ting_info = nil
        Event.Brocast(InternalEvt.show_hu_cards_tips, false)
        Event.Brocast(InternalEvt.show_hand_card_tips_arrow, false)
    end
end

function M:ClearLiZhiInfo()
    if self.is_select_lizhi then
        self.is_select_lizhi = false
        self.lizhi_action_info = nil
        local player = self.componentOwner:GetLookPlayer()
        for _, card in ipairs(player.privateList) do
            card:SetDisable(false)
        end
        player:ClearPurgatoryLiZhiCandidates()
    end
end

function M:CleanXuanGaoTingInfo()
    if self.is_select_xuangao_ting then
        self.is_select_xuangao_ting = false
        local player = self.componentOwner:GetLookPlayer()
        for _,card in ipairs(player.privateList) do
            card:SetDisable(false)
        end
        --chiti add 
        if GameHelper.IsActionChi(player.lastAction) and player.last_chi_flag then
            player:UpdateHandsState(player.lastAction,player.last_chi_flag)
        end

        if self.out_card_list then
            local player = self.componentOwner:GetLookPlayer()
            player:RefreshDisableCards(self.out_card_list)
            self.out_card_list = nil
        end
    end
end

-- function M:OnCMDGameActionBrc(data)
--     self.waitingServer = false
--     if self.reqOutCard == self.selectCard then
--         self.selectCard = nil
--         self.reqOutCard = nil
--     end
--     self:ClearLiZhiInfo()
--     self:ClearTingTips()
--     self:CleanXuanGaoTingInfo()
-- end

function M:OnGameStart()
    --self.localPlayer = self.gameTable:GetLocalPlayer()
    --self:Reset()
    self.is_li_zhi = false
    self.is_xuangao_ting = false
    self.is_select_lizhi = false
    self.is_select_xuangao_ting = false
    self.is_select_tianhe_card = false
    self.selectCard = nil
    self.reqOutCard = nil
    self.isPlayingClickAudio = false
    self.waitingServer = false
    self:ClearLiZhiInfo()
    self:ClearTingTips()
    self:CleanXuanGaoTingInfo()
    if self.timerTable ~= nil then
        self.timerTable:StopAll()
    end
    --self:StarMousePosTimer()
end

function M:StarMousePosTimer()
    if self.mousePosTimerTable == nil then
        return
    end
    if csharp.Application.isMobilePlatform then
        return
    end
    self.mousePosTimerTable:Clear()
    self.mousePosTimerTable:Append(function()
        self.lastMousePos = Input.mousePosition
    end,0.03,-1)
end

function M:OnDealEnd()
    local banerPlayer = self.gameTable:GetBanker()
    local localPlayer = self.gameTable:GetLocalPlayer()
    --庄家等到OnRecvCurrentActionTips 服务器通知后才能操作，避免提前出牌
    if banerPlayer:GetChairID() ~= localPlayer:GetChairID() then
        self.startOperate = true
    end
    
    self:Reset()
end

function M:OnOutCard(cur_chair_id, card, action_data, out_card)
    self.waitingServer = false
    self.isOutCard = false
    local localPlayer = self.gameTable:GetLocalPlayer()
    local local_chair_id = localPlayer:GetChairID()
    if cur_chair_id == local_chair_id then
        if self.selectCard ~= nil then
            if self.selectCard ~= out_card then
                self.selectCard:UnSelect()
            end
            self.selectCard = nil
        end
        --显示牌
        if out_card ~= self.reqOutCard and self.reqOutCard ~= nil then
            self.reqOutCard:ShowCard(true)
        end
        self.reqOutCard = nil
        Event.Brocast(InternalEvt.on_update_select_card)
    end

    --local lockPlayer = self.gameTable:GetLocalPlayer()
    if cur_chair_id == local_chair_id and self.drag_card ~= nil then
        if self.gameTable.lastOutCard == self.drag_card then
            self.drag_card = nil
        end
    end

    self:ClearLiZhiInfo()
    self:ClearTingTips()
    self:CleanXuanGaoTingInfo()
end

function M:OnDoActionEnd(chaird_id, action_data)

    self:ClearLiZhiInfo()
    self:ClearTingTips()
    self:CleanXuanGaoTingInfo()
end

function M:OnPlayerPlayActionDone()
    --打牌了

end

function M:OnBleedSelectZimoCard(flag)
    self.is_select_tianhe_card = flag
end

function M:OnPurgatorySelectZiMoCard(candidates)
    self.purgatoryZiMoCandidates = candidates
end

function M:OnLiZhiSelectOutCard(action_info)

    local room_data = self.componentOwner:GetEnterRoomData()
    local game_mode = room_data.options.game_mode
    --记录可以出牌的列表
    self.out_card_list = action_info.out_card_list
    self.is_select_lizhi = true
    if action_info.in_ting_info ~= self.in_ting_info and game_mode ~= EnumDefine.GameModeType.Seventeen and game_mode ~= EnumDefine.GameModeType.YouYou then
        logError("OnLiZhiSelectOutCard in_ting_info is modify?")
    end
    local player = self.componentOwner:GetLookPlayer()
    --local hands = GetHandsByPrivateList(player.privateList)
    local out_card_to_info = {}

    if game_mode == EnumDefine.GameModeType.AK2P then
        for _, info in ipairs(action_info.in_ting_info or {}) do
            if info.ak_can_li_zhi then
                out_card_to_info[info.discard_card] = info
            end
        end
    else
        for _, info in ipairs(action_info.in_ting_info or {}) do
            out_card_to_info[info.discard_card] = info
        end
    end
    
    local oper_cards = {}
    for _, card in ipairs(player.privateList) do
        if game_mode == EnumDefine.GameModeType.Seventeen then
            table.insert(oper_cards, card)
        else
            --不能出的牌置暗
            if out_card_to_info[card:GetRealFlag()] == nil then
                card:SetDisable(true)
            else
                table.insert(oper_cards, card)
            end
        end
    end

    self.lizhi_action_info = action_info
    self:ShowTingTips()
    if game_mode == EnumDefine.GameModeType.Purgatory then
        player:SetPurgatoryLiZhiCandidates(action_info.in_ting_info or {})
    end
end

function M:OnXuanGaoTingSelectOutCard(action_info)

    self.is_select_xuangao_ting = true
    if action_info.in_ting_info ~= self.in_ting_info then
        logError("OnXuanGaoTingSelectOutCard in_ting_info is modify?")
    end
    local player = self.componentOwner:GetLookPlayer()
    local out_card_to_info = {}
    for _, info in ipairs(action_info.in_ting_info or {}) do
        out_card_to_info[info.discard_card] = info
    end
    
    local oper_cards = {}
    for _, card in ipairs(player.privateList) do
        --不能出的牌置暗
        if out_card_to_info[card:GetRealFlag()] == nil then
            card:SetDisable(true)
        else
            table.insert(oper_cards, card)
        end
    end
end

function M:OnAKXuanGaoTingSelectOutCard(action_info)
    self.is_select_xuangao_ting = true
    if action_info.in_ting_info ~= self.in_ting_info then
        logError("OnAKXuanGaoTingSelectOutCard in_ting_info is modify?")
    end
    local player = self.componentOwner:GetLookPlayer()
    local out_card_to_info = {}
    for _, info in ipairs(action_info.in_ting_info or {}) do
        if info.ak_can_xuan_ting then
            out_card_to_info[info.discard_card] = info
        end
    end

    local oper_cards = {}
    for _, card in ipairs(player.privateList) do
        --不能出的牌置暗
        if out_card_to_info[card:GetRealFlag()] == nil then
            card:SetDisable(true)
        else
            table.insert(oper_cards, card)
        end
    end
end

function M:OnYouYouXuanGaoTingSelectOutCard(action_info)

    --收到听牌提示
    self.is_select_xuangao_ting = true
    self.out_card_list = action_info.out_card_list

    if action_info.in_ting_info ~= self.in_ting_info then
        -- logError("OnAKXuanGaoTingSelectOutCard in_ting_info is modify?")
    end
    local player = self.componentOwner:GetLookPlayer()
    local out_card_to_info = {}
    for _, info in ipairs(action_info.in_ting_info or {}) do
        out_card_to_info[info.discard_card] = info
    end

    local oper_cards = {}
    for _, card in ipairs(player.privateList) do
        --不能出的牌置暗
        if out_card_to_info[card:GetRealFlag()] == nil then
            card:SetDisable(true)
        else
            card:SetDisable(false)
            table.insert(oper_cards, card)
        end
    end
end


function M:OnDirectiveLizhiOutCard()
    --指令战进去模切状态后，不能出的牌变灰
    local player = self.componentOwner:GetLookPlayer()
    for _, card in ipairs(player.privateList) do
        --不能出的牌置暗
        if card ~= player.lastDrawCard then
            card:SetDisable(true)
        end
    end
end

function M:OnClickOper(actionType, actionInfo)
    if actionType == EMjActionType.ActionCheck then
        self:ClearLiZhiInfo()
        self:CleanXuanGaoTingInfo()
    end
end


function M:OnClickLiZhiRet()
    self:ClearLiZhiInfo()
    self:CleanXuanGaoTingInfo()
    self:OnClickEmpty()
end

function M:OnUpdateSeventeenHandCardsPageBtn()
    self:OnClickEmpty()
end

function M:OnUpdateTingInfo(data)

    self.is_can_lizhi = data.is_can_lizhi
    if data.in_ting_info ~= nil and data.in_ting_info ~= "" and #data.in_ting_info > 0 then
        self.in_ting_info = data.in_ting_info

        local player = self.componentOwner:GetLookPlayer()
        --local hands = GetHandsByPrivateList(player.privateList)
        local out_card_to_info = {}

        local room_data = self.componentOwner:GetEnterRoomData()
        local game_mode = room_data.options.game_mode

        if game_mode == EnumDefine.GameModeType.AK2P then
            -- 有可立直或宣告听，则排除无役的牌
            for _, info in ipairs(data.in_ting_info) do
                if (data.is_can_lizhi and info.ak_can_li_zhi) or (data.is_ak_can_xuan_gao_ting and info.ak_can_xuan_ting) then
                    out_card_to_info[info.discard_card] = info
                end
            end
            -- 否则按照原规则显示
            if next(out_card_to_info) == nil then
                for _, info in ipairs(data.in_ting_info) do
                    out_card_to_info[info.discard_card] = info
                end
            end
        else
            for _, info in ipairs(data.in_ting_info) do
                out_card_to_info[info.discard_card] = info
            end
        end
        -- 更新听牌提示；逃杀的箭头只显示在可打出的手牌上。
        local isPurgatory = game_mode == EnumDefine.GameModeType.Purgatory
        local oper_cards = {}
        for _, card in ipairs(player.privateList) do
            -- 逃杀同牌值的手牌可能有一部分被牌组保留，按每张牌的禁用状态筛选。
            if out_card_to_info[card:GetRealFlag()] ~= nil and (not isPurgatory or not card:IsDisable()) then
                table.insert(oper_cards, card)
            end
        end
        --显示听牌信息的箭头
        self.timerTable:Append(function()
            if self.in_ting_info ~= nil then
                Event.Brocast(InternalEvt.show_hand_card_tips_arrow, true, self.componentOwner:GetLockCamera(), oper_cards)
            end
        end, GameParam.GangInCardDelay, 1)
    else
        self.in_ting_info = nil
    end

    --推荐出牌
    if data.recommend_card and  type(data.recommend_card) ~= "userdata" and #data.recommend_card > 0 then
        Event.Brocast(InternalEvt.on_update_recommend_out_cards,true,data.recommend_card,data.in_ting_info)
    else
        Event.Brocast(InternalEvt.on_update_recommend_out_cards,false)
    end

    --牌的向听列表
    if data.diff_ting_map then
        local player = self.componentOwner:GetLookPlayer()
        if player then
            player:SetXiangTingList(data.diff_ting_map)
            log("the diff_ting_map is %s",TableUtil.ToString(data.diff_ting_map))
        end
    end
end

function M:UpdateLiPai()
    local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
    self.isLiPai = operateSet[EMjOperateType.Li]
end

function M:OnUpdateOperateSet(t)
    if t == EMjOperateType.Li then
        self:UpdateLiPai()
    end
end

function M:OnAutoMoQieIng()
    self.waitingServer = true
end

function M:OnRecvCurrentActionTips(data)
    local is_hua_flag = GameHelper.IsHuaCard(data.in_card)
    if is_hua_flag then
        --花牌要强制补花，不可操作
        self.startOperate = false
    else
        self.startOperate = true
        if self.waitingServer then
            self.waitingServer = false
        end
    end

    if data.is_self_in_card then
        --手动摸牌进来
        self:OnDoActionEnd()
    end
end

--操作变更
function M:OnCmdActionStart(data)
    local user_id = data.user_id
    local playerData = self.componentOwner:GetPlayerData(user_id)
    if playerData ~= nil then
        local chair_id = playerData.position_at + 1
        local look_chair_id = self.gameTable:GetLookChairID()
        if chair_id == look_chair_id then
            self.startOperate = true
        end
    end
end


function M:OnShowGameEnd()
 
    if self.drag_card ~= nil then
        local eventHandler = {
            luaTable = self.drag_card
        }
        self:OnEndDrag(eventHandler,{})
        self.drag_card = nil
    end

    self.startOperate = false
    
    if self.selectCard ~= nil then
        self.selectCard:UnSelect()
        self.selectCard = nil
    end
end

function M:OnRSPGameAction(success)
    if not success then
        if self.purgatoryZiMoCandidates then
            self.gameTable:GetLocalPlayer().purgatoryInfo.selectedZiMoCard = nil
        end
        self.waitingServer = false
        if self.reqOutCard ~= nil then
            self.reqOutCard:ShowCard(true)
        end
    end

end

function M:OnPlayerSortCard()
    if self.selectCard ~= nil then
        self.selectCard = nil
    end
end

function M:OnDirectiveOutCard(CardIndex,ToUserID,ToCategory,ToCardIndex)
    if CardIndex == nil then
        log("Out Card Idx is nil")
        return
    end
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    normalGameModel:ReqCommandGameUseCard(CardIndex,ToUserID,ToCategory,ToCardIndex)
end


function M:OnCMDApplicationPause(isPause)
    if self.drag_card ~= nil then
        self.drag_card:BackToSrcPos(true)
        self.drag_card = nil
    end
    
end

return M
