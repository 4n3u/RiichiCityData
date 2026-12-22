--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/18 14:41:27
    Comment: 闪电鳗处理逻辑
]]

local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()

end

function M:Init(fish_net, victim, tmpFishBehaviour, is_self, cb_fun)
    self.fish_net = fish_net
    self.victim = victim
    self.fish_shandianman = tmpFishBehaviour
    self.is_self = is_self
    self.cb_fun = cb_fun

    self:PlayShandianmanDieEffect()
    
    if is_self then
        self:KillFish()
    end
end

function M:Release()
    if self.shake_tweens ~= nil then
        for _, tween in pairs(self.shake_tweens) do
            tween:Kill()
        end
        self.shake_tweens = nil
    end

    local effectMgr = GameModules.EffectMgr
    if self.shandianlian ~= nil then
        for _, id in pairs(self.shandianlian) do
            effectMgr:DestroyEffect(id)
        end
        self.shandianlian = nil
    end

    if self.shandian ~= nil then
        for _, id in pairs(self.shandian) do
            effectMgr:DestroyEffect(id)
        end
        self.shandian = nil
    end

    if self.effect_cor ~= nil then
        coroutine.stop(self.effect_cor)
        self.effect_cor = nil
    end

    if self.kill_fishes ~= nil then
        local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
        for i, v in pairs(self.kill_fishes) do
            local tmpFishBehaviour = tmpFishCtrl:GetFishBehaviour(v.tag_id)
            if tmpFishBehaviour ~= nil and v.tag_id ~= self.victim.tag_id then
                tmpFishBehaviour:BeKill(true, self.is_self)
            end
        end
        self.kill_fishes = nil
    end

    if self.fish_shandianman ~= nil then
        self.fish_shandianman:Destroy()
        self.fish_shandianman = nil
    end
    self:InvokeCB()
end

function M:InvokeCB()
    if self.cb_fun ~= nil then
        self.cb_fun(self)
        self.cb_fun = nil
    end

end

function M:PlayShandianmanDieEffect()
    --闪电鳗暂停
    self.fish_shandianman:StopMove(true)
    self.fish_shandianman:WaitForDie()
    --播放死亡动画
    self.fish_shandianman.animCmpt:Play("Die")
end

--[[
    闪电鳗电鱼
]]
function M:KillFish()
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local ScreenBound = DeviceManager.GetScreenBound()
    local fishCamera = tmpFishCtrl:GetFish3DCamera()
    local target = {}
    local factor = self.fish_net.factor

    tmpFishCtrl:LoopFishes(function(v)
        if not v:IsInvalid() and v:GetFishConfig().type == 1 and not v:IsPaopaoFish() then
            local diepos = fishCamera:WorldToScreenPoint(v:GetPosition())
            local abc = diepos.x
            local cdf = diepos.y

            if abc >= ScreenBound.left and abc <= ScreenBound.right and cdf >= ScreenBound.bottom and
                    cdf <= ScreenBound.top
             then
                local tmpInfo = {id = v:GetFishConfig().id, tag_id = v:GetFishTagID()}
                table.insert(target, tmpInfo)
            end
        end
    end)

    local msg = {
        net_type = const.fish_net_type.spec,
        factor = factor,
        fishes = target,
        func_id = self.victim.func_id,
        net_id = self.victim.net_id
    }

    GameModules.ModelMgr:GetModel(EModelType.GameTable):ReqFishNet(msg)
    log("shandianman kill fish %s", TableUtil.ToString(msg))
end

local function OnShandianEffectCor(self, fish_net)
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local effectMgr = GameModules.EffectMgr
    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local fishes = fish_net.fishes
    self.kill_fishes = fishes

    local shandianlian = {}
    local shandian = {}
    local shake_tweens = {}
    local fromGo = self.fish_shandianman:GetFishGo()
    local from_pos = battleCtrl:Pos3DTo2D(fromGo.transform.position, 1)

    self.shake_tweens = shake_tweens
    self.shandianlian = shandianlian
    self.shandian = shandian

    local waitTime = 0.6 * #fishes
    for i, v in ipairs(fishes) do
        coroutine.wait(0.6)

        local target = tmpFishCtrl:GetFishBehaviour(v.tag_id)
        if target and v.tag_id ~= self.victim.tag_id then
            local fish_config = target:GetFishConfig()
            target:StopMove(true)
            target:WaitForDie()
            --shake_tweens[i] = target:GetFishTrans():DOShakePosition(waitTime, cache_vec3:Set(30, 30, 0))
            shandianlian[i] = effectMgr:PlayEffect("Effect", "shandianlian", EffectType.CombatTop_2D)
            shandian[i] = effectMgr:PlayEffect("Effect", "beAttactshandian", EffectType.CombatTop_2D)

            local shandian_trans = effectMgr:GetEffectTrans(shandian[i])
            local shandianlian_trans = effectMgr:GetEffectTrans(shandianlian[i])

            local target_pos = battleCtrl:Pos3DTo2D(target:GetFishTrans().position, 1)
            shandian_trans.position = target_pos
            shandian_trans.localScale = cache_vec3:Set(fish_config.type, fish_config.type, fish_config.type)

            local dir
            if target_pos.y < from_pos.y then
                dir = target_pos - from_pos
            else
                dir = from_pos - target_pos
            end
            dir:SetNormalize()
            local distance = Vector3.Distance(target_pos, from_pos)
            local angle = Vector3.Angle(Vector3.left, dir)
            shandianlian_trans.localEulerAngles = cache_vec3:Set(0, 0, angle)
            shandianlian_trans.sizeDelta = Vector2.New(distance * 540, 216)
            shandianlian_trans.position = (target_pos + from_pos) / 2
            --csharp.Util.ShandianLian(target:GetFishGo(), fromGo, shandianlian_trans.gameObject)
            SoundManager.Play("sdm_dead", SoundType.Fish, false)
            fromGo = target:GetFishGo()
            from_pos = target_pos
        end
    end
    -- 播放1.5s
    coroutine.wait(1)
    
    self.effect_cor = nil
    --播放金币效果
    for i, v in pairs(fishes) do
        local tmpFishBehaviour = tmpFishCtrl:GetFishBehaviour(v.tag_id)
        if tmpFishBehaviour ~= nil and v.tag_id ~= self.victim.tag_id then
            tmpFishBehaviour:BeKill(true, self.is_self)
            Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, fish_net, v, tmpFishBehaviour)
        end
    end
    self.kill_fishes = nil

    self:InvokeCB()
    self:Release()
end

function M:OnFuncIDFishNet(fish_net)
    local fishes = fish_net.fishes
    local factor = fish_net.factor
    local total_score = 0

    if fishes ~= nil then
        local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
        for i, v in ipairs(fishes) do
            total_score = total_score + (v.score * factor)
            local tmpFish = tmpFishCtrl:GetFishBehaviour(v.tag_id)
            if tmpFish then
                tmpFish:StopMove(true)
                tmpFish:WaitForDie()
            end
        end
    end

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local chair_id = gameTable:GetChairIdByUid(fish_net.uid)

    local waitTime = 0.6 * #fishes + 2
    Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, fish_net.uid, self.victim.id, total_score, waitTime)

    self.total_score = total_score
    self.effect_cor = coroutine.start(OnShandianEffectCor, self, fish_net)
end


return M