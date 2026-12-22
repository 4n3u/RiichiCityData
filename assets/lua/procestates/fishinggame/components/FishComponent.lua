require("Models/Fish/FishModel")
InternalEvt.SMALL_BOSS_ESCAPE = "SMALL_BOSS_ESCAPE"

local FishComponent = class()

function FishComponent:Init(owner)
    self.componentOwner = owner
    local tmpRootNodeCmpt = self.componentOwner:GetComponent(EFishingGameCmptType.RootNode)
    self.fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    self.fishCtrl:SetFish3DCamera(tmpRootNodeCmpt:GetFish3dCamera())
    self.fishCtrl:SetFish3DRoot(tmpRootNodeCmpt:GetFish3DRootTrans())
    self.fishCtrl:Start()
end

function FishComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.S2C_SPAWN_FISH, self.OnNetEvtSpawnFish)
    --Event.AddSelfListener(self, NetEvt.S2C_FISH_CHANGE, self.OnNetEvtFishChange)
    Event.AddSelfListener(self, NetEvt.S2C_FISH_ARRAY_COMING, self.OnNetEvtFishArrayComing)
    Event.AddSelfListener(self, NetEvt.S2C_FISH_ARRAY_FINISH, self.OnNetEvtFishArrayFinish)
    Event.AddSelfListener(self, NetEvt.S2C_SPAWN_FISH_ARRAY, self.OnNetEvtSpawnFishArray)
    Event.AddSelfListener(self, NetEvt.S2C_SPAWN_SMALL_BOSS, self.OnNetEvtSpawnSmallBoss)
    Event.AddSelfListener(self, NetEvt.S2C_SMALL_BOSS_ESCAPE, self.OnNetEvtSmallBossEscape)
    Event.AddSelfListener(self, NetEvt.S2C_SPEC_BULLET_SCORE, self.OnNetEvtSpecBulletScore)
    Event.AddSelfListener(self, NetEvt.S2C_FISH_RUN_AWAY, self.OnNetEvtFishRunAway)
end

function FishComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function FishComponent:Release()
    self.fishCtrl:Clear()
end

function FishComponent:Update()
    self.fishCtrl:Update()
end

function FishComponent:OnNetEvtSpawnFish(data)
end

function FishComponent:OnNetEvtFishChange(data)
    -- local tmpBehaviour = self.fishCtrl:GetFishBehaviour(data.tag_id)

    -- if tmpBehaviour and tmpBehaviour.FishStateChange then
    --     tmpBehaviour:FishStateChange(data.change_id, data.fish)
    -- end
end

function FishComponent:OnNetEvtFishArrayComing(data)
    SoundManager.Play("fish_group", SoundType.Sence, false)
end

function FishComponent:OnNetEvtFishArrayFinish(data)
end

function FishComponent:OnNetEvtSpawnFishArray(data)
end

function FishComponent:OnNetEvtSpawnSmallBoss(data)
end

function FishComponent:OnNetEvtSmallBossEscape(tag_id)
    self.fishCtrl:ClearoutFish(tag_id)
    Event.Brocast(InternalEvt.SMALL_BOSS_ESCAPE, tag_id)
end

function FishComponent:OnNetEvtSpecBulletScore(data)
    -- if data.total_gold then
    --     data.total_gold = tonumber(data.total_gold)
    -- end

    -- self.fishCtrl:Bomb(data)
end

function FishComponent:OnNetEvtFishRunAway(data)
    self.fishCtrl:ClearoutSomeFish(data.tags)
end

return FishComponent