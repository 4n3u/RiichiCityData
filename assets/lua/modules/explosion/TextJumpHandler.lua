--[[
    金币数字跳动动画，在鱼死亡的位置
]]

--Vector3重用
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_color = Color.New(1, 1, 1, 1)
local TimerTable = require "Common/TimerTable"
local timer_table = TimerTable.new()
local DOTween = csharp.DOTween
local GameModules = GameModules
local ECtrlType = ECtrlType
local EffectType = EffectType

local M = class()

function M:ctor(data)
end

local function OnTimerFun(self)
    self:OnHandleEnd()
end


--[[
    播放数字缩放和向上的Tween动画
]]
function M:Play(cointxt_name, txt_str, txt_color, src_pos, show_baoji, scale_vec3, move_y, scale_time, move_time)
    local effectMgr = GameModules.EffectMgr
    local effectID = effectMgr:PlayEffect("Effect", cointxt_name, EffectType.CombatTop_2D)
    local coin_txt_trans = effectMgr:GetEffectTrans(effectID)
    local txt_lbl = coin_txt_trans:GetComponent("Text")

    txt_lbl.text = txt_str
    txt_lbl.color = txt_color
    coin_txt_trans.position = src_pos
    --coin_txt_trans.localScale = cache_vec3:Set(1, 1, 1)
    coin_txt_trans.localScale = cache_vec3:Set(0, 0, 0)
    coin_txt_trans.localEulerAngles = cache_vec3:Set(0, 0, 0)

    --爆击
    local coin_baoji_trans = coin_txt_trans:Find("effect_coin_baoji")
    coin_baoji_trans.gameObject:SetActive(show_baoji)

    local seq = DOTween.Sequence()
    local txt_scale_tween = coin_txt_trans:DOScale(scale_vec3, scale_time)
    --local txt_move_tween = coin_txt_trans:DOMoveY(move_y, move_time)
    local scale_in_time = 0.2
    local txt_scale_in_tween = coin_txt_trans:DOScale(cache_vec3:Set(0, 0, 0), scale_in_time)

    seq:Append(txt_scale_tween)
    --seq:Append(txt_move_tween)
    seq:AppendInterval(move_time)
    seq:Append(txt_scale_in_tween)
    seq:PlayForward()

    self.effectID = effectID
    self.seq = seq
    self.timer = timer_table:Append(OnTimerFun, scale_time + move_time + scale_in_time, 1, self)

end

function M:OnHandleEnd()
    self:Destroy()
end

function M:Destroy()
    if self.effectID ~= nil then
        local effectMgr = GameModules.EffectMgr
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
end

return M