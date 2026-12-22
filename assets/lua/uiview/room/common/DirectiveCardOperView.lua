--[[
    %@des
]]
local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local Util = csharp.Util
local cardHeight = 636;
local rotation_offset = 10.5;
local self_rotation_offset = 10;
local release_card_distance = 500;
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DirectiveCardOperViewBinder
---@field cardList UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type DirectiveCardOperViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.prefabLoader = PrefabLoader.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.directiveGroupBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.directiveGroupBtn)
    ---@type DirectiveCardBase[]
    self.cardList = {};
    ---@type DirectiveCardBase[]
    self.cardDic = {};
    self.enter_room_data = nil
    self.is_my_turn = false
    self.is_expand = false
    self.is_init = false
    self.playing_anim = false
    self.timerTable = nil
    self.firstCardWorldPos = nil
end

function M:OnShow(enter_room_data)
    self.timerTable = TimerTable.new()
    self.enter_room_data = enter_room_data
    if enter_room_data.options.game_mode == EnumDefine.GameModeType.DirectiveWar then
        local directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
        directiveMiddleModel:SetDirectiveGroupInfo(self.directiveGroupBinder)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local directiveGroupBinder = self.directiveGroupBinder
    UITools.AddSelfClickHandle(self, directiveGroupBinder.go, self.OnClickDirectiveGroup)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tingTipsBtn, self.OnClickTingTips)
    Event.AddSelfListener(self, InternalEvt.update_action_list, self.OnUpdateActionList)
    Event.AddSelfListener(self, InternalEvt.refresh_directive_group_info, self.RefreshDirectiveGroupInfo)
    Event.AddSelfListener(self, InternalEvt.show_action_directive_out_card,self.OnOutCard)
    Event.AddSelfListener(self, InternalEvt.update_directive_effect_ui,self.OnUpdateDirectiveEffectUI)
    Event.AddSelfListener(self, InternalEvt.push_new_directive_card,self.OnPushNewDirectiveCard)
    Event.AddSelfListener(self, InternalEvt.show_game_end, self.OnGameEnd)
    Event.AddSelfListener(self, InternalEvt.on_enter_room, self.OnEnterRoom)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
    Event.AddSelfListener(self, NetEvt.cmd_command_game_use_card, self.OnCmdCommandGameUseCard)
    Event.AddSelfListener(self, InternalEvt.on_deal_end, self.OnDealEnd)
    Event.AddSelfListener(self, InternalEvt.on_global_point_down, self.OnGlobalPointDown)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:CreateCardInfo()
    for i = 1, self.cardCount do
        local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
        ---@type UnityEngine.GameObject
        local cardGo = FunctionUtil.newObject(card_pf,self.uiElemsBinder.cardList)
        local directiveCard = DirectiveCardBase.new(cardGo,self.uiResLoaderCmptCache,self);
        directiveCard.cardIndex = i;
        directiveCard:SetActive(true)
        local cardTrans = cardGo.transform;
        cardTrans.localScale = Vector3.New(1, 1, 1);
        cardTrans.localRotation = Quaternion.Euler(0, 0, 0);
        table.insert(self.cardList, directiveCard);
        self.cardDic[cardGo] = directiveCard;
        UITools.AddSelfOnDrag(self, cardGo, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
        UITools.AddSelfClickHandle(self, cardGo, self.OnClick);
        local card_data = self:GetPlayerCardData(i)
        directiveCard:SetCardDisplay(card_data);
    end
    self:SortCard();
end

function M:GetPlayerCardData(index)
    local look_player = self:GetLookPlayer()
    local data = look_player:GetPlayerDirectiveByIndex(index)
    return data
end

function M:PushNewCard(origin_count,card_data)

    local truely_idx = 1 + origin_count
    local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
    local cardGo = FunctionUtil.newObject(card_pf,self.uiElemsBinder.cardList)
    local directiveCard = DirectiveCardBase.new(cardGo,self.uiResLoaderCmptCache,self);
    directiveCard.cardIndex = truely_idx
    directiveCard:SetActive(true)
    local cardTrans = cardGo.transform
    cardTrans.localScale = Vector3.New(1, 1, 1)
    cardTrans.localRotation = Quaternion.Euler(0, 0, 0);
    table.insert(self.cardList, directiveCard)
    self.cardDic[cardGo] = directiveCard
    UITools.AddSelfOnDrag(self, cardGo, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    UITools.AddSelfClickHandle(self, cardGo, self.OnClick)
    directiveCard:SetCardDisplay(card_data)             
    self:SortCard();
end

function M:SortCard()
    local cardCount = #self.cardList;
    local radius = cardHeight*2.2;
    local totalAngle = (cardCount-1)*rotation_offset/2;
    local startAngle = -totalAngle*math.pi/180;
    local endAngle = totalAngle*math.pi/180;
    local selfAngle = (cardCount-1)*self_rotation_offset/2;
    local upVerctor = Vector3.New(0, radius, 0);

    local pos = Vector3.New(0, -(radius-cardHeight)+48, 0);
    self.uiElemsBinder.cardList.localPosition = pos;

    for i = 1, cardCount do
        local card = self.cardList[i];
        local transform = card.go.transform;
        ---@type UnityEngine.RectTransform
        local rectTran = card.go.transform:GetComponent("RectTransform");
        local angle = Mathf.Lerp(startAngle,endAngle,(i-1)/(math.max(1,cardCount-1)));
        local pos = Vector3.New(math.sin(angle)*upVerctor.y, math.cos(angle)*upVerctor.y, 0);
        local rotation = Quaternion.Euler(0, 0, Mathf.Lerp(selfAngle,-selfAngle,(i-1)/math.max(1,(cardCount-1))));
        self.cardList[i]:SetOrinPos(pos);
        self.cardList[i]:InitOriWorldPos();
        self.cardList[i]:SetOrinLocalRotation(rotation);
    end
end

function M:OnClickMask()
    if self.curDragCard then
        return
    end
    SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.UI)
    if self.curSelectCard then
        if self.curSelectCard.go then
            self.curSelectCard:ResetOrinPos()
            self.curSelectCard:ResetOrinLocalRotation()
            self.curSelectCard = nil
            return
        end
    end
    if self.is_expand then
        self:OnClickDirectiveGroup()
    end
end

function M:OnClick(target)
    local card = self.cardDic[target];
    if card == self.curDragCard then
        return;
    end
    SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.UI)
    local tran = target.transform;
    tran:DOKill();
    local dst = card.orinLocalPos+Vector3.New(0,200,0);
    if self.curSelectCard == card then
        tran:DOLocalMove(self.curSelectCard.orinLocalPos,0.2):OnComplete(function()

        end)
        Event.Brocast(InternalEvt.directive_cancel_check_card,self.curSelectCard );
        self.curSelectCard = nil
    else
        tran:DOLocalMove(dst,0.2):OnComplete(function()

        end)
        if self.curSelectCard ~= nil then
            if self.curSelectCard.go then
                self.curSelectCard:ResetOrinPos();
            end
        end
        self.curSelectCard = card;
        local card_data = self:GetPlayerCardData(card.cardIndex)
        Event.Brocast(InternalEvt.directive_check_card , card_data);
    end
end

---@param eventData UnityEngine.EventSystems.PointerEventData
function M:OnDrag(eventData)
    local b,startPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.cardList, eventData.pressPosition)
    local a,nowPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.cardList, eventData.position)
    local offset = nowPos - startPos;
    offset.z = 0;
    local pos = self.curTouchPos + offset;
    eventData.pointerDrag.transform.localPosition = pos;
    self.curLocalPos = pos;
end

function M:OnBeginDrag(eventData)

    --clean ctrl go
    if self.curDragCard then
        if self.curDragCard.go then
            self.curDragCard:ResetOrinPos()
            self.curDragCard:ResetOrinLocalRotation()
            self.curDragCard = nil
        end
    end
    if self.curSelectCard then
        if self.curSelectCard.go then
            self.curSelectCard:ResetOrinPos()
            self.curSelectCard:ResetOrinLocalRotation()
            self.curSelectCard = nil
        end
    end
    self.curTouchPos = eventData.pointerDrag.transform.localPosition;
    self.curDragCard = self.cardDic[eventData.pointerDrag.gameObject];
    eventData.pointerDrag.transform.localRotation = Quaternion.Euler(0,0,0);
end

function M:OnEndDrag(eventData)

    local card = self.cardDic[eventData.pointerDrag.gameObject];
    local curPos = eventData.pointerDrag.transform.localPosition;
    local dis = Vector2.Distance(card.orinLocalPos, curPos);
    --这个不可用
    local can_use = false
    if card then
        can_use = card:GetCanUse()
    end

    if dis >= release_card_distance and self.is_my_turn and can_use  then
        local CardIndex = card.cardIndex - 1
        local ToUserID = nil
        local ToCategory = nil
        local card_data = self:GetPlayerCardData(card.cardIndex)
        if card_data then
            local card_id = card_data.card
            if card_id == 4001 then
                --第六感
                local gameTable = self:GetGameTable()
                if gameTable == nil then
                    return
                end
                card:PlayAnim(EnumDefine.DirCardAnimType.CardOut)
                local enter_room_data = self.enter_room_data
                local look_chair_id = gameTable:GetLookChairID()
                local _,player_ids = self:GetUseCondition(card_data.card)
                UIHelper.ShowView(UIViewDef.DirectiveSelectPlayer,enter_room_data,look_chair_id,player_ids,function(select_user_id)
                    if select_user_id == nil or not self.is_my_turn then
                        self:ResetDragCard()
                        return
                    end
                    --正常出牌  
                    self.curDragCard = nil
                    Event.Brocast(InternalEvt.directive_out_card ,CardIndex,select_user_id,nil,nil)
                end)
            elseif card_data.card == 4003 then
                card:PlayAnim(EnumDefine.DirCardAnimType.CardOut)
                --反制干扰
                local gameTable = self:GetGameTable()
                if gameTable == nil then
                    return
                end
                local enter_room_data = self.enter_room_data
                local look_chair_id = gameTable:GetLookChairID()
                local _,player_ids = self:GetUseCondition(card_data.card)
                UIHelper.ShowView(UIViewDef.DirectiveSelectPlayer,enter_room_data,look_chair_id,player_ids,function(select_user_id)
                    if select_user_id == nil or not self.is_my_turn then
                        self:ResetDragCard()
                        return
                    end
                    local player_data = self:GetPlayerData(select_user_id)
                    if player_data == nil and not self.is_my_turn then
                        self:ResetDragCard()
                        return
                    end
                    local chair_id = player_data.position_at + 1
                    local directive_state_data = gameTable:GetDirectiveStateByChairId(chair_id)
                    if directive_state_data then
                        UIHelper.ShowView(UIViewDef.DirectiveWreck,enter_room_data,directive_state_data,function (to_category,to_card_idx)
                            if to_card_idx == nil then
                                self:ResetDragCard()
                            else
                                self.curDragCard = nil
                                Event.Brocast(InternalEvt.directive_out_card ,CardIndex,select_user_id,to_category,to_card_idx - 1)
                            end
                        end)
                    end
                end)
            else
                card:PlayAnim(EnumDefine.DirCardAnimType.CardOut)
                --正常出牌
                self.curDragCard = nil
                Event.Brocast(InternalEvt.directive_out_card ,CardIndex,nil,nil,nil)
            end
        end

    else
        card:ResetOrinPos();
        card:ResetOrinLocalRotation();
        self.curDragCard = nil;
    end
end

function M:OnClose()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    for k,card in pairs(self.cardList or {}) do
        card:Destroy()
    end
    self.cardList = {}
end

--界面销毁
function M:OnDestroy()

end

function M:GetCanUseNum()
    local use_num = 0
    for k,card in pairs(self.cardList or {}) do
        if card:GetCanUse() then
            use_num = use_num + 1
        end
    end
  return use_num
end

function M:OnClickTingTips()
    UIHelper.ShowView(UIViewDef.DirectiveTingTip)
end

function M:OnClickDirectiveGroup()

    local uiElemsBinder = self.uiElemsBinder
    local directiveGroupBinder = self.directiveGroupBinder
    local gameTable = self:GetGameTable()
    if gameTable == nil then
        return
    end
    local lookPlayer = gameTable:GetLookPlayer()
    if not lookPlayer:GetReadyHandDirectiveCard() then
        return
    end

    if self.playing_anim then
        return
    end

    self.is_expand = not self.is_expand
    if self.is_expand then
        directiveGroupBinder.directiveNew:SetActive(false)
        directiveGroupBinder.open:SetActive(true)
        directiveGroupBinder.light:SetActive(false)
        uiElemsBinder.cardList.gameObject:SetActive(true)
        if lookPlayer and not self.is_init then
            self.cardCount = lookPlayer:GetDirectiveNum();
            self:CreateCardInfo();
            self.is_init = true
        end
        --刷新一下可用牌的数据
        for k,card in ipairs(self.cardList or {}) do
            local card_data = card:GetData()
            local can_use,_  = self:GetUseCondition(card_data.card)
            if can_use then
                card:SetCanUse(true)
            else
                card:SetCanUse(false)
            end
        end

        local spawn_pos = nil 
        --刷新牌的动画
        self.playing_anim  = true
        for idx,card in ipairs(self.cardList or {}) do
            local spawn_pos = nil
            if idx - 1 >= 1 then
                 spawn_pos = self.cardList[idx - 1]:GetExpandOpenPos()
            else
                 spawn_pos = self.cardList[idx]:GetExpandOpenPos()
            end

            card:SetActive(false)
            card:DoCardExpand(spawn_pos,0.1,0.08 * idx,function ()
                if idx == #self.cardList then
                    self.playing_anim = false 
                end
            end)
            card:SetActive(true)
            card:PlayAnim(EnumDefine.DirCardAnimType.CardGroupOpen,idx * 0.1)
            card:PlayAudioEff("cardgroup_open")
        end
        if #self.cardList <= 0 then
            self.playing_anim = false
        end
    else

        local can_use_num = self:GetCanUseNum()
        for k,card in ipairs(self.cardList or {}) do
            card:SetCanUse(false)
        end
        local spawn_pos = nil
        self.playing_anim  = true
        for idx, card in ipairs(self.cardList or {}) do
            if spawn_pos == nil then
                spawn_pos = card:GetExpandOpenPos()
            end
            card:PlayAnim(EnumDefine.DirCardAnimType.CardGroupClose,(idx - 1) * 0.1)
            card:DoCardClose(spawn_pos,0.2 * (idx - 1),0,function()
                if idx == #self.cardList then
                    directiveGroupBinder.open:SetActive(false)
                    uiElemsBinder.cardList.gameObject:SetActive(false)
                    self.playing_anim = false    
                end
            end)
            card:PlayAudioEff("cardgroup_close")
        end
        if #self.cardList <= 0 then
            directiveGroupBinder.open:SetActive(false)
            uiElemsBinder.cardList.gameObject:SetActive(false)
            self.playing_anim = false
        end
        if self.is_my_turn then
            if can_use_num >= 1 then
                directiveGroupBinder.light:SetActive(true)
            else
                directiveGroupBinder.light:SetActive(false)
            end         
        else
            directiveGroupBinder.light:SetActive(false)
        end
    end
end

function M:ResetDragCard()
    if self.curDragCard then
        if self.curDragCard.go then
            self.curDragCard:SetActive(true)
            self.curDragCard:PlayAnim(EnumDefine.DirCardAnimType.CardInfo)
            self.curDragCard:ResetOrinPos()
            self.curDragCard:ResetOrinLocalRotation()
        end
        self.curDragCard = nil
    end
end

function M:OnUpdateActionList(actions, isShow, isMyTurn,can_use_cards)

    local directiveGroupBinder = self.directiveGroupBinder
    self.is_my_turn = isMyTurn
    self.can_use_cards = can_use_cards
    if not self.is_my_turn then
        UIHelper.HideView(UIViewDef.DirectiveSelectPlayer)
        UIHelper.HideView(UIViewDef.DirectiveWreck)
        directiveGroupBinder.light:SetActive(false)
        --不返回卡组
        -- self:ResetDragCard()
    else
        directiveGroupBinder.light:SetActive(false)
    end
    --刷新可以操作的牌的表现
    self:RefreshUseDisplay()
end

function M:RefreshUseDisplay()

    local directiveGroupBinder = self.directiveGroupBinder
    if self.is_expand then
        for k,card in ipairs(self.cardList or {}) do
            local card_data = card:GetData()
            local can_use,_  = self:GetUseCondition(card_data.card)
            if can_use then
                card:SetCanUse(true)
            else
                card:SetCanUse(false)
            end
        end
    else
        if self.can_use_cards and #self.can_use_cards > 0 then
            directiveGroupBinder.light:SetActive(true)
        else
            directiveGroupBinder.light:SetActive(false)
        end
    end
end

function M:GetUseCondition(card_id)
    local can_use = false
    local to_user_ids = nil
    for k,v in pairs(self.can_use_cards or {}) do
        local card_info = v.card_info
        if card_info then
            if card_info.card == card_id then
                can_use = true
                to_user_ids = v.to_user_ids
                break
            end
        end
    end
    return can_use,to_user_ids
end

--刷新new，数量，等各种信息
function M:RefreshDirectiveGroupInfo()
    --缓存卡组binder
    --指令战
    --刷新指令数量
    local directiveGroupBinder = self.directiveGroupBinder
    if self.enter_room_data.options.game_mode == EnumDefine.GameModeType.DirectiveWar then
        -- directiveGroupBinder.go:SetActive(true)
        local look_player = self:GetLookPlayer()
        if look_player then
            local num = look_player:GetDirectiveNum()
            directiveGroupBinder.directiveNum.text = num
        end
    else
        directiveGroupBinder.go:SetActive(false)
    end
end

function M:GetLookPlayer()
    local gameTable = self:GetGameTable()
    if gameTable == nil then
        return
    end
    local look_player = gameTable:GetLookPlayer()
    return look_player
end

function M:OnOutCard(look_chair_id,chair_id,action,action_data)
    if look_chair_id ~= chair_id then
        return
    end
    --移除这张牌
    local find_idx = nil
    for k,card in ipairs(self.cardList or {}) do
        if card:GetCardIdx() == action_data.card_index + 1 and find_idx == nil then
            find_idx = k
            local go = card:GetGo()
            self.cardDic[go] = nil
            card:DestroyGo()
            card:Destroy()
            --如果这个卡已经被移除了
            if self.curSelectCard and self.curSelectCard.go == nil then
                self.curSelectCard = nil
            end
            if self.curDragCard and self.curDragCard.go == nil then
                self.curDragCard = nil
            end
        end
        --重新建立index
        if find_idx and k > find_idx then
            local origin_idx = card:GetCardIdx()
            card:SetCardIdx(origin_idx - 1)
        end
    end
    if find_idx then
        table.remove(self.cardList,find_idx)
    end
    --重新排序
    self:SortCard()
    self:RefreshDirectiveGroupInfo()
end

function M:OnUpdateDirectiveEffectUI(look_chair_id,chair_id,data)
    if look_chair_id ~= chair_id then
        return
    end
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if data.ting_tip ~= nil then
        uiElemsBinder.tingTipsBtn:SetActive(data.ting_tip)
    end
end

--创建新的卡
function M:OnPushNewDirectiveCard(look_chair_id,chair_id,data)
    if look_chair_id ~= chair_id then
        return
    end
    --如果初始化了，就加入到牌组里面
    local new_card_ins = nil
    if self.is_init then
        local uiElemBinder = self.uiElemsBinder
        local origin_count = #self.cardList
        --创建新牌
        self:PushNewCard(origin_count,data)
    end

    self:RefreshDirectiveGroupInfo()
    --刷新newTag
    if self.is_expand then
        
    else
        --如果没展开
        local directiveGroupBinder = self.directiveGroupBinder
        directiveGroupBinder.directiveNew:SetActive(true)
    end
end

function M:OnGameEnd()
    --禁用操作
    for k,card in pairs(self.cardList or {}) do
        card:SetCanUse(false)
    end
    self:ResetCardGroup()
    self.uiElemsBinder.tingTipsBtn:SetActive(false)
end

function M:OnEnterRoom()
    --断线重连进来的(需要重新展开)
    self:ResetCardGroup()
end

function M:ResetCardGroup()
    self.is_expand = false
    self.is_init = false
    local uiElemsBinder = self.uiElemsBinder
    local directiveGroupBinder = self.directiveGroupBinder
    directiveGroupBinder.open:SetActive(false)
    uiElemsBinder.cardList.gameObject:SetActive(false)
    for k,card in ipairs(self.cardList or {}) do
        card:DestroyGo()
    end
    self.curSelectCard = nil
    self.cardList = {}
    self.cardDic = {}
    self.playing_anim = false
end

function M:OnGameStart()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tingTipsBtn:SetActive(false)
    if self.is_expand then
        self:OnClickDirectiveGroup()
    end
end

function M:OnCmdCommandGameUseCard(data)

    if data == nil then
        return
    end
    local gameTable = self:GetGameTable()
    if gameTable == nil then
        return
    end
    local look_chair_id = gameTable:GetLookChairID()
    local user_id = data.user_id
    local curPlayer = self:GetPlayerData(user_id)
    if curPlayer == nil then
        return
    end
    local chair_id = curPlayer.position_at + 1
    --操作者本身
    if chair_id == look_chair_id then
        self.can_use_cards = data.can_use_cards or {}
        self:RefreshUseDisplay()
    end
end

function M:OnDealEnd(privateList)
    local uiElemsBinder = self.uiElemsBinder
    if privateList == nil then
        return 
    end
    if self.firstCardWorldPos then
        uiElemsBinder.directiveGroupBtn:SetActive(true)
        return
    end
    local firstCard = privateList[1]
    local proceNormalRoom = GameModules.ProceMgr:GetCurrProce()
    local gameNormal = proceNormalRoom:GetGame()
    local camera3D = gameNormal.lockCamera
    local uiCamera = GameModules.UIMgr:GetCamera()
    local screenPos = camera3D:WorldToScreenPoint(firstCard:GetWorldPos())
    screenPos.z = 3
    local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
    self.firstCardWorldPos = worldPos
   
    uiElemsBinder.directiveGroupBtn.transform.position = self.firstCardWorldPos
    if uiElemsBinder.directiveGroupBtnRtf then
        local orgin_pos = uiElemsBinder.directiveGroupBtnRtf.anchoredPosition
        uiElemsBinder.directiveGroupBtnRtf.anchoredPosition = Vector3:Set(58,orgin_pos.y,0)
    end
    uiElemsBinder.directiveGroupBtn:SetActive(true)
end

function M:OnGlobalPointDown(is_touch_ui)
    if is_touch_ui then
        return
    end
    self:OnClickMask()
end

function M:GetGameTable()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local gameTable = game:GetGameTable()
        return gameTable
    end
    return nil
end

function M:GetPlayerData(user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        local data = game:GetPlayerData(user_id)
        return data
    end
    return nil
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    for k,v in pairs(self.cardList or {}) do
        v:UpdateLanguage()
    end
end

return M
