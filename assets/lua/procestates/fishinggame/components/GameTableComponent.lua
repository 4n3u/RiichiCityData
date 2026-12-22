local GameTableComponent = class()

function GameTableComponent:Init()
    GameModules.ModelMgr:GetModel(EModelType.GameTable) --防止未初始
    self.gameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    self.fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    self.battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)

    self.gameTableCtrl:Start()
    csharp.PathMgr.s_upSideDown = self.gameTableCtrl:GetIsNeedUpSideDown()
end

function GameTableComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.C2S_FISH_NET, self.OnNetEvtFishNet)
    Event.AddSelfListener(self, NetEvt.S2C_TABLE_EAT_FISH, self.OnNetEvtTableEatFish)
    Event.AddSelfListener(self, NetEvt.S2C_TABLE_CLEAR_FISH, self.OnNetEvtTableClearFish)
    Event.AddSelfListener(self, NetEvt.S2C_TABLE_SYNC_EVENT, self.OnNetEvtTableSyncEvent)
end

function GameTableComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function GameTableComponent:Release()
    self.gameTableCtrl:Clear()
end

function GameTableComponent:OnNetEvtTableEatFish(data)
    -- local fish = self.fishCtrl:GetFishBehaviour(data.eat_id)
    -- local boss = self.fishCtrl:GetFishBehaviour(data.tag_id)
    -- if fish and boss then
    --     boss:PlayEat(data, fish)
    -- end
end

function GameTableComponent:OnNetEvtTableClearFish(data)
    self.fishCtrl:ClearoutAllFish()
end

function GameTableComponent:OnNetEvtTableSyncEvent(data)
    if data.fish_nets then
        self.fishCtrl:SyncFishNetEvents(data.fish_nets)
    end

    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local tmpTurret = self.battleCtrl:GetTurretByUID(data.uid)

    if tmpTurret then
        tmpTurret:SyncFire(data)
    end
end

function GameTableComponent:OnNetEvtFishNet(data)
    local code = data.error_code
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)

    if not GameModules.CheckErrorCodeOK(code) then
        logWarn("RoomView.OnFishNet  %s", GameModules.ErrorCodeMsg(code))
        if GameModules.CheckIsErrorCode(code, "net_is_empty") or GameModules.CheckIsErrorCode(code, "net_invalid") then
            if (not tmpGameRoomModel:IsSoulStoneRoom()) then
                tmpPlayerModel:SetGoldAndDiamond(data.total_gold, data.total_diamond)
            else
                tmpPlayerModel:SetEnergyAndDiamond(data.total_gold, data.total_diamond)
            end
        end
    end

    local bagModel = GameModules.ModelMgr:GetModel(EModelType.Bag)
    --BossReward 判断物品掉落 hwj
    local nPlayingUid = data.uid or 0
    local nSeat = self.gameTableCtrl:GetLocalChairIDByUID(nPlayingUid)
    local tmpSelfLocalChairID = self.gameTableCtrl:GetSelfLocalChairID()

    for key, victim in pairs(data.fishes or {}) do
        if victim.must_show and victim.choose_show then
            if nSeat == tmpSelfLocalChairID then
                victim.items = {}
            end
        else
            --将获得的道具加入背包
            --todo: 是否需要延迟刷新显示处理?
            if nSeat == tmpSelfLocalChairID then
                if victim.items ~= nil then
                    bagModel:AddItems(victim.items)
                end
            end
        end
    end

    self.fishCtrl:KillFish(data)
end

return GameTableComponent
