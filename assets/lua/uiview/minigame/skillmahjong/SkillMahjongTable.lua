--桌子
local TablePlayer  = require "UIView/MiniGame/SkillMahjong/TablePlayer"
local Card         = require "ProceStates/Game/Unit/Card"

local BalatroRoomActionType = {
    Check  		= 1,  --模切
    InCard  	= 2,  --摸牌
    OutCard 	= 3,  --出牌
    AnGang  	= 4,  --暗杠
    ZiMo 		= 5,  --自摸
    ChiHu 		= 6,  --吃糊
}

local M = class()

function M:ctor(uiResLoaderCmptCache,parent)
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.players              = {}
    self.mjTableGo            = nil
    self.elemsBinder          = nil
    self.tableBinder          = nil
    self.sceneRootGo          = nil
    self.mainCameraGo         = nil
    self.mainCamera           = nil
    self.mainCameraTrans      = nil
    self.lockCamera           = nil
    self.lockCameraGo         = nil
    self.lookPrivateNode      = nil
    self.disable_bao_light    = false
    self.arrowGo              = nil
    self.my_user_id           = nil
    self.is_release           = false
end

function M:Init()
   
    local mjTableGo = csharp.GameObject.Find("Mj_Table")
    local elemsBinder = CommonHelper.GetUIElemBinder(mjTableGo)
    local sceneRootGo = csharp.GameObject.Find("MjSceneRoot")
    local sceneElemsBinder = CommonHelper.GetUIElemBinder(sceneRootGo)
    self.arrowGo = sceneElemsBinder.arrowTips.gameObject
    self.tableBinder = elemsBinder
    self.elemsBinder = sceneElemsBinder
    self.mjTableGo = mjTableGo
    self.sceneRootGo = sceneRootGo
    self.mainCameraGo = csharp.GameObject.Find("MainCamera")
    self.mainCamera = self.mainCameraGo:GetComponent(typeof(csharp.Camera))
    self.mainCameraTrans = self.mainCameraGo.transform
    local LockCameraGo = csharp.GameObject.Find("LockCamera")
    self.lockCamera = LockCameraGo:GetComponent(typeof(csharp.Camera))
    self.lockCameraGo = LockCameraGo
    self.lookPrivateNode = elemsBinder.lookPrivateNode
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:UpdateArrow(false)
    self:ResetTableShow()
    self:CreatePlayer()
    self:InitEvent()
    self:OnResolutionChange()
end

function M:InitEvent()
    Event.AddSelfListener(self, InternalEvt.on_handcard_build_complate, self.OnHandCardBuildComplate)    
    Event.AddSelfListener(self, InternalEvt.on_skill_table_item_trigger, self.OnSkillTableItemTrigger)
    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
    --屏蔽
    -- csharp.EventHandlerComp.s_onPointerDown = function(eventHandler, eventData)
    --     self:OnPointerDown(eventHandler, eventData)
    -- end
    -- csharp.EventHandlerComp.s_onPointerUp = function(eventHandler, eventData)
    --     self:OnPointerUp(eventHandler, eventData)
    -- end

    -- csharp.EventHandlerComp.s_onPointerExit = function(eventHandler, eventData)
    --     self:OnPointerExit(eventHandler, eventData)
    -- end
    
end

function M:UnInitEvent()
    -- csharp.EventHandlerComp.s_onPointerExit = nil
    -- csharp.EventHandlerComp.s_onPointerDown = nil
    -- csharp.EventHandlerComp.s_onPointerUp   = nil
    Event.RemoveSelfListener(self)
end


function M:OnPointerDown(eventHandler, eventData)
    eventData:Use()
    local curCard = eventHandler.luaTable
    if curCard == nil then
        return
    end
    local startPos = eventData.position
    startPos.z = 0
    Event.Brocast(InternalEvt.on_hold_card_info_trigger,1,startPos,curCard)
end

function M:OnPointerUp(eventHandler, eventData)
    Event.Brocast(InternalEvt.on_hold_card_info_trigger,2)
end

function M:OnPointerExit(eventHandler, eventData)
    Event.Brocast(InternalEvt.on_hold_card_info_trigger,3)
end

function M:OnHandCardBuildComplate(items,bao_list)
    local items = items
    for k,item in pairs(items or {}) do
        local card = self:DealFromHeap()
        card:ChangeFlag(item.card)
        card:SetPoint(item.point)
        card:SetCurBindEffect(item.effect)
        card:SetId(item.id)
        self.players[1]:Deal(card)
        self:TryShowBaoPaiLight(card)
    end

    for i = 1,13 do
        local card = self:DealFromHeap()
        self.players[3]:Deal(card)
    end

    self.players[1]:RefreshBaoPaiLight(bao_list)
    self.players[3]:RefreshBaoPaiLight(bao_list)
end

function M:OnResolutionChange()
    DeviceManager.CameraAdapter(self.lockCamera,true,nil,nil)
    DeviceManager.CameraAdapter(self.mainCamera,false,nil,nil)
end

function M:OnSkillTableItemTrigger()
    local bao_list = self.skillMahjongModel:GetBaoList()
    for _,player in pairs(self.players or {}) do
        player:RefreshBaoPaiLight(bao_list)
    end
end

function M:ResetTableShow()
    local elemsBinder = self.elemsBinder
end

function M:CreatePlayer()
    local tableBinder = self.tableBinder
    local player_mine = TablePlayer.new(tableBinder.playerNodes[1],1,self)
    player_mine:SetChairId(1)
    local player_opp  = TablePlayer.new(tableBinder.playerNodes[3],3,self)
    player_opp:SetChairId(3)
    self.players[1] = player_mine
    self.players[3] = player_opp
    --主视角
    self.players[1]:SetCameraLock(true, tableBinder.lookPrivateNode)
end

function M:DealFromHeap()
    local card = Card.new()
    card:Init(0)
    card.disable_bao_light = self.disable_bao_light
    return card
end

function M:GetPlayer(index)
    local player = self.players[index]
    return player
end

function M:GetPlayerByUserId(user_id)
    if user_id == self.my_user_id then
        return self.players[1]
    end
    return self.players[3]
end

function M:DoAction(data,draw_call_back)

    if self.is_release then
        return
    end

    local player = self.players[3]
    local oper_idx = 3
    local otherPlayer = self.players[1]
    if data.actionUid == self.my_user_id then
        player = self.players[1]
        otherPlayer = self.players[3]
        oper_idx = 1
    end
    local is_lizhi = data.isLiZhi


    local card_data = data.card
    local actionType = data.actionType
    if actionType == BalatroRoomActionType.Check then
        --跳过

    end
    
    if actionType == BalatroRoomActionType.InCard then
        --摸牌
        local elemsBinder = self.elemsBinder
        local card = self:DealFromHeap()
        card:ChangeFlag(card_data.card)
        card:SetCurBindEffect(card_data.effect)
        card:SetPoint(card_data.point) 
        card:SetId(card_data.id)
        player:Draw(card)
        if oper_idx == 1 then            
            self:TryShowBaoPaiLight(card)
        end
        self:UpdateCurOper(oper_idx)
        if draw_call_back then
            draw_call_back(data.actionUid)
        end
    end

    if actionType == BalatroRoomActionType.OutCard then
        --出牌
        local card = player:Play(card_data.card,nil,is_lizhi)
        self:TryShowBaoPaiLight(card)
        SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)
    end

    if actionType == BalatroRoomActionType.AnGang then
        --暗杠
        local removeList = player:AnGang(card_data.card)
        self:UpdateCurOper(oper_idx)
    
        local list = {removeList[2],removeList[3]}
        for k,card in pairs(list or {}) do
            self:TryShowBaoPaiLight(card)
        end
        SoundManager.Play(EnumDefine.SoundName.GameChiPengGang, SoundType.GameAct)
    end

    if actionType == BalatroRoomActionType.ZiMo then
        --自摸
        local card = player:GetLastDrawCard()
        local back_card = player:ZiMo(card,card_data.card)
        self:TryShowBaoPaiLight(back_card)
        player:MoveToZimoNode(back_card)
    end
    
    if actionType == BalatroRoomActionType.ChiHu then
        --吃糊
        local card = otherPlayer:GetLastOutCard()
        if card then
            player:ChiHu(card)
            card:SetBleedChongDisplay(true)
        end
    end
end

function M:TryShowBaoPaiLight(card)
    if card == nil then
        return
    end
    local is_bao_card = false
    local bao_list = self.skillMahjongModel:GetBaoList()
    
    for k,flag in pairs(bao_list or {}) do
        if card:GetRealFlag() == flag then
            is_bao_card = true
            break
        end
    end
    if is_bao_card then
        card:ShowBaoPaiLight() 
        if card.lightGo ~= nil then
            GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
        end
    else
        --是不是chibao
        local flag = card:GetFlag()
        if flag ~= 0 and GameHelper.IsChiBaoPai(flag) then
            card:ShowBaoPaiLight() 
            if card.lightGo ~= nil then
                GameModules.EffectMgr:SyncMJLightAnimatorTime(card.lightGo)
            end
        end
    end
end

function M:UpdateCurOper(idx)
    local elemsBinder = self.elemsBinder
    for k,go in pairs(elemsBinder.lightTips or {}) do
        if k == idx then
            go:SetActive(true)
        else
           go:SetActive(false)
        end
    end
end

function M:UpdateArrow(flag,card)
    if not flag then
        self.arrowGo:SetActive(false)
        return
    end
    self.arrowGo:SetActive(true)
    local show_pos = card:GetWorldPos()
    self.arrowGo.transform.position = show_pos
end

function M:UpdateScoreByUserId(user_id,new_score)
    local elemsBinder = self.elemsBinder
    local seat_idx = 3
    if self.my_user_id == user_id then
        seat_idx = 1
    end
    local player = self.players[seat_idx]
    player:SetCurScore(new_score)
end

function M:Reset()
    --重置 gameTable player
    for _,player in pairs(self.players or {}) do
        player:Reset()
    end
end

function M:UpdateWg()
    for _,player in pairs(self.players or {}) do
        player:UpdateAllTileWG()
    end
end

function M:Release()
    self.is_release = true
    self:UnInitEvent()
    for _,player in pairs(self.players or {}) do
        player:Release()
    end
    csharp.ObjPoolMgr:DestroyAll()
    if csharp.ObjPoolMgr.RootTrans ~= nil then
        csharp.GameObject.Destroy(csharp.ObjPoolMgr.RootTrans.gameObject)
    end

    self.players = {}
end

return M
