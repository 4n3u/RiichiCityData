local diebyShandianman = {name = "shandianmanDie", types = EffectType.Effect3D_down, duration = 5}
local miniReward = {name = "effect_jinbi_little", types = EffectType.Effect2D_top, duration = 2}
local bombReward = {name = "effect_jinbi_bomb", types = EffectType.Effect2D_top, duration = 2}
local ExDieEffectComponent = class()

function ExDieEffectComponent:Init(entity)
    self.entity = entity
    self.battleCtrlCache = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
end

function ExDieEffectComponent:Release()
    self.entity = nil
    self.battleCtrlCache = nil
end

function ExDieEffectComponent:PlayEffectMiniReward()
    local tmpFishShowCfg = self.entity:GetFishShowConfig()

    if tmpFishShowCfg.miniReward ~= 1 then
        return
    end

    local tmpFishPos = self.entity:GetPosition()
    local tmpUIPos = self.battleCtrlCache:Pos3DTo2D(tmpFishPos)
    GameModules.EffectMgr:PlayEffect(EResType.Effect, "E3D_Reward_Gold_001", EffectType.CombatTop_3D, tmpFishPos, 2)
    -- local tmpUICamera = GameModules.UIMgr:GetCamera()
    -- local tmpMidleCanvas = GameModules.UIMgr:GetNodeTransByLayer(UILAYER.MIDLE)
    -- local localPos =
    --     FunctionUtil.WorldToRelativeLocalPos(
    --         self.camera2D,
    --         self.transform.position,
    --         tmpUICamera,
    --         tmpMidleCanvas
    --     )
    -- GameModules.EffectMgr:PlayEffect(EResType.Effect, fishCommonEffect.miniReward.name, 
    --     fishCommonEffect.miniReward.types, localPos, fishCommonEffect.miniReward.duration)
end

function ExDieEffectComponent:PlayEffectBombReward()
    -- todo

    -- local tmpFishPos = self.entity:GetPosition()
    -- local tmpUICamera = GameModules.UIMgr:GetCamera()
    -- local tmpMidleCanvas = GameModules.UIMgr:GetNodeTransByLayer(UILAYER.MIDLE)
    -- local tmpPos = FunctionUtil.WorldToRelativeLocalPos(
    --         self.camera2D,
    --         tmpFishPos,
    --         tmpUICamera,
    --         tmpMidleCanvas
    --     )
    -- GameModules.EffectMgr:PlayEffect(EResType.Effect, bombReward.name, bombReward.types, tmpPos, bombReward.duration)
end

-- 
function ExDieEffectComponent:PlayEffectKillBySandianman()
    local tmpFishPos = self.entity:GetPosition()
    GameModules.EffectMgr:PlayEffect(EResType.Effect, diebyShandianman.name, diebyShandianman.types, tmpFishPos)
end

return ExDieEffectComponent