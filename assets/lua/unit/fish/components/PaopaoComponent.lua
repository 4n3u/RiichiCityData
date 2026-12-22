
local paopaoeff = {name = "effect_paopao_body", types = EffectType.Effect3D_down, duration = -1}

local PaopaoComponent = class()

function PaopaoComponent:Init(entity)
    self.entity = entity
end

function PaopaoComponent:Release()
    if self.paopaoEffectID then
        GameModules.EffectMgr:DestroyEffect(self.paopaoEffectID)
        self.paopaoEffectID = nil
    end
end

function PaopaoComponent:Enable(relationID)
    self.isEnable = true
    self.relationID = relationID

    if not self.paopaoEffectID then
        local tmpFishTrans = self.entity:GetFishTrans()
        self.paopaoEffectID = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, paopaoeff.name, tmpFishTrans)
        local effectTrans = GameModules.EffectMgr:GetEffectTrans(self.paopaoEffectID)
        effectTrans.localPosition = Vector3.zero
        csharp.Util.SetLayer(effectTrans.gameObject, tmpFishTrans.gameObject.layer)
    end
end

--region get/set

function PaopaoComponent:IsEnable()
    return self.isEnable or false
end

function PaopaoComponent:GetRelationID()
    return self.relationID or 0
end

--endregion

return PaopaoComponent