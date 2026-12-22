local TimerTable = require "Common/TimerTable"
local QipaoyuComponent = class()
local DOTween = csharp.DOTween

function QipaoyuComponent:Init()
    self.timerTable = TimerTable.new()
    self.dotween_list = list:new()
end

function QipaoyuComponent:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_FUNC_ID_FISH_NET, self.OnQipaoyuDie)
end

function QipaoyuComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function QipaoyuComponent:Release()
    self.timerTable:Clear()
    self.timerTable = nil
    
    for _, tween in ilist(self.dotween_list) do
        tween:Kill()
    end

    self.dotween_list:clear()
    self.dotween_list = nil
end

function QipaoyuComponent:OnQipaoyuDie(data)
    local func_id = data.func_id
    if func_id ~= const.all_func_id.fish_kill_all then
        return
    end
    
    local startpos = Vector3.zero
    local score
    local fishes = data.fishes
    local uid = data.uid
    local paopaoyu

    local fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local effectMgr = GameModules.EffectMgr
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    
    --找出鱼王
    for i, v in ipairs(fishes) do
        local behaviour = fishCtrl:GetFishBehaviour(v.tag_id)
        if behaviour then
            if behaviour:IsPaopaoFish() then
                startpos = behaviour:GetPosition()
                break
            end
        else
            if uid == playerModel:GetUserID() then
                --只有自己的情况才打印，别人打死，可能是鱼不同步造成的，这种情况在逻辑上是存在的
                logError("QipaoyuComponent.OnQipaoyuDie behaviour is nil v.tag_id = %s", v.tag_id)
            end
        end
    end
    
    SoundManager.Play("ppy_dead", SoundType.FishDie, false)
    for k, v in ipairs(fishes) do
        score = v.score
        local behaviour = fishCtrl:GetFishBehaviour(v.tag_id)
        if behaviour then
            if not behaviour:IsPaopaoFish() then
                behaviour:StopMove(true)
                behaviour:WaitForDie()
                local effectID1 = effectMgr:PlayEffect("Effect", "effect_paopao_qipao", EffectType.CombatTop_3D)
                local qipaoEffect1 = effectMgr:GetEffectTrans(effectID1)
                --"Effect/paopaoyu_eff"
                -- local qipaoEffect1 =
                --     EffectManager.ShowEffect(
                --     PrefabPathName.Effect.paopaoyu_eff,
                --     "effect_paopao_qipao",
                --     EffectType.Effect3D_down
                -- )
                local effectID2 = effectMgr:PlayEffect("Effect", "effect_paopao_bao", EffectType.CombatTop_3D)
                local qipaoEffect2 = effectMgr:GetEffectTrans(effectID2)
                -- local qipaoEffect2 =
                --     EffectManager.ShowEffect(
                --     PrefabPathName.Effect.paopaoyu_eff,
                --     "effect_paopao_bao",
                --     EffectType.Effect3D_down
                -- )
                --behaviour:SetQipaoPos(qipaoEffect1, qipaoEffect2)

                local pos3D = behaviour:GetPosition()
                --local pos3D = self.transform.position
                qipaoEffect1.position = pos3D
                qipaoEffect2.position = pos3D

                qipaoEffect1.gameObject:SetActive(false)
                qipaoEffect2.gameObject:SetActive(false)

                local effectID3 = effectMgr:PlayEffect("Effect", "effect_paopao_fly", EffectType.CombatTop_2D)
                local fly = effectMgr:GetEffectTrans(effectID3)
                -- local fly =
                --     EffectManager.ShowEffect(
                --     PrefabPathName.Effect.paopaoyu_eff,
                --     "effect_paopao_fly",
                --     EffectType.Effect2D_combat
                -- )
                fly.position = startpos
                local sequence = DOTween.Sequence()
                local l_node = self.dotween_list:push(sequence)
                sequence:Append(fly:DOMove(behaviour:GetPosition(), 1))
                sequence:AppendCallback(
                    function()
                        qipaoEffect1.gameObject:SetActive(true)
                        fly.gameObject:SetActive(false)
                    end
                )
                sequence:Append(fly.transform:DOScale(Vector3.one, 0.5))
                sequence:AppendCallback(
                    function()
                        qipaoEffect2.gameObject:SetActive(true)
                    end
                )
                sequence:Append(fly.transform:DOScale(Vector3.one, 1))
                sequence:AppendCallback(
                    function()
                        effectMgr:DestroyEffect(effectID1)
                        effectMgr:DestroyEffect(effectID2)
                        effectMgr:DestroyEffect(effectID3)
                        
                        self:TemKillFish(behaviour, v, uid, data)
                        self.dotween_list:remove(l_node)
                    end
                )

                
            else
                paopaoyu = behaviour
                self:TemKillFish(behaviour, v, uid, data)
            end
        end
    end

    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local info = tmpGameTableModel:GetPlayerInfo(uid)
    if info == nil then
        logError("OnQipaoyuDie info is nil uid = %s", uid)
        return
    end

    
    if #fishes > 0 then
        Event.Brocast(InternalEvt.ON_EXPLOSION_PAOPAO, data, paopaoyu, 2.5)
    else
        Event.Brocast(InternalEvt.ON_EXPLOSION_PAOPAO, data, paopaoyu, 0)
    end
end

-- 延时杀鱼
function QipaoyuComponent:TemKillFish(behaviour, fishdata, uid, data)
    Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, data, fishdata, behaviour)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local tmpIsKillBySelf = (data.uid == tmpPlayerModel:GetUserID())
    behaviour:BeKill(true, tmpIsKillBySelf)
end


return QipaoyuComponent