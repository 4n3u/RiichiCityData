local TimerTable = require "Common/TimerTable"
local EffectTable = require "Common/EffectTable"
local BulletComponent = class()

function BulletComponent:Init(entity)
    local x, y, z = DeviceManager.GetUIToWolrdFactor()
    BulletCollider.SetUIToWorldFactor(x, y, z)

    local tmpRootNodeCmpt = entity:GetComponent(EFishingGameCmptType.RootNode)
    self.bulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
    self.bulletCtrl:Start()
    self.bulletCtrl:SetBulletRootTrans(tmpRootNodeCmpt:GetBullet2DNormalTrans())
    self.bulletCtrl:SetBulletCamera(tmpRootNodeCmpt:GetBullet2DCamera())

    self.timerTable = TimerTable.new()
    self.effectTable = EffectTable.new()
end

function BulletComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.C2S_USE_SPEC_BULLET, self.OnNetEvtOnUseBomb)
    Event.AddSelfListener(self, NetEvt.S2C_SPEC_BULLET_SCORE, self.OnNetEvtOnBombGet)
end

function BulletComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function BulletComponent:Update()
    self.bulletCtrl:Update()
end

function BulletComponent:Release()
    self.bulletCtrl:Clear()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    
    if self.effectTable ~= nil then
        self.effectTable:Clear()
        self.effectTable = nil
    end
end

function BulletComponent:OnUseBomb(uid, data)
    local fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local my_uid = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    if data.fishes ~= nil then
        local fish_net_data = {uid = uid}
        for _, victim in ipairs(data.fishes) do
            local behaviour = fishCtrl:GetFishBehaviour(victim.tag_id)
            if behaviour ~= nil then
                behaviour:WaitForDie()
            end
        end
        self.timerTable:Append(function()
            for _, victim in ipairs(data.fishes) do
                local behaviour = fishCtrl:GetFishBehaviour(victim.tag_id)
                if behaviour ~= nil then
                    Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, fish_net_data, victim, behaviour)
                    behaviour:BeKill(true, my_uid == uid)
                end
            end
        end, 3.5, 1)
    end

    Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, uid, nil, data.gold, 4.5, data.id)

    SoundManager.Play("item_bomb", SoundType.Prop, false)
    local item_id = data.id
    if item_id > 8 then
        item_id = item_id - 5
    end
    local effectMgr = GameModules.EffectMgr
    local boom_effect_id = effectMgr:PlayEffect("Effect", "effect_dantou_L"..item_id, EffectType.CombatTop_2D)
    local boom_effect_trans = effectMgr:GetEffectTrans(boom_effect_id)
    boom_effect_trans.localPosition = Vector3.zero
    self.effectTable:Append(boom_effect_id)
    self.timerTable:Append(function()  self.effectTable:Destroy(boom_effect_id) end, 4.5, 1)
end

-- 使用弹头
function BulletComponent:OnNetEvtOnUseBomb(data)
    local my_uid = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    self:OnUseBomb(my_uid, data)
end

-- 别人弹头使用
function BulletComponent:OnNetEvtOnBombGet(data)
    self:OnUseBomb(data.uid, data)
end

return BulletComponent