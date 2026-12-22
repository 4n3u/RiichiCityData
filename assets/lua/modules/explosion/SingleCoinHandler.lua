--[[
    单个金币动画
]]

--Vector3重用
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_color = Color.New(1, 1, 1, 1)
local TimerTable = require "Common/TimerTable"
local timer_table = TimerTable.new()
local DOTween = csharp.DOTween
local Ease = csharp.Ease
local GameModules = GameModules
local EffectType = EffectType
local ECtrlType = ECtrlType

local M = class()

function M:ctor(data)

end

local function OnTimerFun(self)
    -- body
    --logWarn("SingleCoinHandler OnTimerFun")
    self:OnHandleEnd()
end

--[[
    单个金币跳动 动画
]]
function M:Play(src_pos, dst_pos, eff_path, eff_name, sacle_time, move_time)
    -- sacle_time = 0
    -- move_time = 1.8
    local effectMgr = GameModules.EffectMgr
    local effectID = effectMgr:PlayEffect(eff_path, eff_name, EffectType.CombatTop_2D)

    local coin_trans = effectMgr:GetEffectTrans(effectID)
    coin_trans.position = src_pos
    coin_trans.localScale = cache_vec3:Set(1, 1, 1)
    coin_trans.localEulerAngles = cache_vec3:Set(0, 0, 0)

    local seq = DOTween.Sequence()
    local coin_scale_tween = coin_trans:DOScale(cache_vec3:Set(1, 1, 1), sacle_time)
    local coin_move_tween = coin_trans:DOMove(dst_pos, move_time)
    coin_move_tween:SetEase(Ease.Linear)
    seq:Append(coin_scale_tween)
    seq:Append(coin_move_tween)
    self.seq = seq
    seq:PlayForward()

    self.effectID = effectID

    --logWarn("SingleCoinHandler PlayForward")

    self.timer = timer_table:Append(OnTimerFun, sacle_time + move_time, 1, self)
end

function M:OnHandleEnd()
    self:Destroy()
end

function M:Destroy()
    if self.effectID ~= nil then
        local effectMgr = GameModules.GetModule(EGameModuleType.EffectMgr)
        effectMgr:DestroyEffect(self.effectID)
        self.effectID = nil
    end

    if self.seq ~= nil then
        self.seq:Kill()
        self.seq = nil
    end

    if self.timer ~= nil then
        self.timer:Stop()
        self.timer = nil
    end
    --logWarn("SingleCoinHandler Destroy")
end

return M