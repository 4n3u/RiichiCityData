--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/18 20:41:27
    Comment: z炸弹河豚处理类
]]
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local CryptoPrefs = csharp.CryptoPrefs
local Input = csharp.Input
local Ease = csharp.Ease
local LoopType = csharp.LoopType
local fish_hetun_guide_key = "fish_hetun_guide_key"
local TimerTable = require "Common/TimerTable"

function M:ctor()

end

function M:Init(fish_net, victim, tmpFishBehaviour, is_self, cb_fun)
    self.fish_net = fish_net
    self.victim = victim
    self.fish_hetun = tmpFishBehaviour
    self.is_self = is_self
    self.cb_fun = cb_fun

    self.fishCamera = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish):GetFish3DCamera()
    self.timerTable = TimerTable.new()
    self:ShowGuide()

    self.fish_hetun:StopMove(true)
    self.fish_hetun:WaitForDie()

    self:CreateCountDown()
end

function M:Release()
    self:HideGuide()
    self:DestroyEffectQuan()

    if self.HetunZhuanTween ~= nil then
        self.HetunZhuanTween:Kill()
        self.HetunZhuanTween = nil
    end

    if self.explode_effect_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.explode_effect_id)
        self.explode_effect_id = nil
    end

    if self.hentun_cor ~= nil then
        coroutine.stop(self.hentun_cor)
        self.hentun_cor = nil
    end

    if self.fish_hetun ~= nil then
        self.fish_hetun:Destroy()
        self.fish_hetun = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    -- if self.show_countdown_timer ~= nil then
    --     self.show_countdown_timer:Stop()
    --     self.show_countdown_timer = nil
    -- end
    --self:StopExplodeTimer()
    
    self:InvokeCB()
end

function M:StopExplodeTimer()
    if self.explode_timer ~= nil then
        self.explode_timer:Stop()
        self.explode_timer = nil
    end
end

function M:InvokeCB()
    if self.cb_fun ~= nil then
        self.cb_fun(self)
        self.cb_fun = nil
    end
end

function M:ShowGuide()
    if self.is_self and CryptoPrefs.GetInt(fish_hetun_guide_key) == 0 then
        CryptoPrefs.SetInt(fish_hetun_guide_key, 1)
        self.guide_effect_id = GameModules.EffectMgr:PlayEffect("Effect", "effect_hetun_yindao", EffectType.CombatTop_2D)
        local effect_trans = GameModules.EffectMgr:GetEffectTrans(self.guide_effect_id)
        effect_trans.localPosition = Vector3.zero
    end
end

function M:HideGuide()
    if self.guide_effect_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.guide_effect_id)
        self.guide_effect_id = nil
    end
end

function M:Update()
    if self.is_self and self.canClick and Input.GetMouseButton(0) then
        --local abc = self.effect2.transform.localScale.x
        --todo:
        local curState = 4
        -- if abc > 1 then
        --     self.curState = 5
        -- end
        GameModules.ModelMgr:GetModel(EModelType.Func):ReqHeTunBomb(self.fish_net.uid)
        self.canClick = false
        self:StopExplodeTimer()
        self:PlayHeTunExplodeEffect()
    end
end

function M:DestroyEffectQuan()
    if self.effect_quan_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.effect_quan_id)
        self.effect_quan_id = nil
    end
end

function M:CreateCountDown()
    local hetun_trans = self.fish_hetun:GetFishTrans()

    self.HetunZhuanTween = hetun_trans:DORotate(cache_vec3:Set(0, 0, -360), 0.8)
    self.HetunZhuanTween:SetUpdate(true)
    self.HetunZhuanTween:SetEase(Ease.Linear)
    self.HetunZhuanTween:SetLoops(-1, LoopType.Incremental)

    self.effect_quan_id = GameModules.EffectMgr:PlayEffect("Effect", "Effect_HeTun_Quan", EffectType.CombatTop_2D)
    local effect_trans = GameModules.EffectMgr:GetEffectTrans(self.effect_quan_id)
    effect_trans.position = hetun_trans.position
    local myState = 3
    effect_trans.localScale = cache_vec3:Set(myState * 0.6 + 0.7, myState * 0.6 + 0.7, myState * 0.6 + 0.7)
    local daoshu_node = effect_trans:Find("hetun_daoshu")
    self.daoshu_node = daoshu_node.gameObject
    self.daoshu_node:SetActive(false)

    --2s后显示倒数
    self.show_countdown_timer = self.timerTable:Append(function()
        if self.is_self then
            self.canClick = true
        end
        self.daoshu_node:SetActive(true)
        self.show_countdown_timer = nil

        --5s后没有点击，直接爆炸
        self.explode_timer = self.timerTable:Append(function()
            self.canClick = false
            self:PlayHeTunExplodeEffect()
            self.explode_timer = nil
        end, 5, 1)
        --self.explode_timer:Start()
    end, 2, 1)
end

--[[
    河豚爆炸处理协程
]]
local function HeTunEffectCor(self)
    local hetun_pos = self.fishCamera:WorldToScreenPoint(self.fish_hetun:GetPosition())

    self:DestroyEffectQuan()
    self.HetunZhuanTween:Kill()
    self.HetunZhuanTween = nil

    --河豚播放死亡动画
    local animLen = self.fish_hetun.animCmpt:Play("Die")
    coroutine.wait(animLen)

    -- 河豚自身有带分数
    if self.victim.score > 0 then
        Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, self.fish_net, self.victim.score, self.fish_hetun)
    end

    self.fish_hetun:BeKill(true, self.is_self)
    self.fish_hetun = nil
    SoundManager.Play("zdht_dead", SoundType.Prop, false)

    coroutine.wait(0.8)
    self.explode_effect_id = GameModules.EffectMgr:PlayEffect("Effect", "hetunchuanci", EffectType.CombatTop_3D)

    coroutine.wait(0.8)
    GameModules.EffectMgr:DestroyEffect(self.explode_effect_id)
    self.explode_effect_id = nil

    self:KillFish(hetun_pos)
    self.hentun_cor = nil
end

function M:PlayHeTunExplodeEffect()
    if self.hentun_cor ~= nil then
        logError("PlayHeTunExplodeEffect again ? ...")
    end
    self:HideGuide()
    self.hentun_cor = coroutine.start(HeTunEffectCor, self)
end

--[[
    河豚炸鱼 hetun_pos:屏幕坐标
]]
function M:KillFish(hetun_pos)
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local ScreenBound = DeviceManager.GetScreenBound()
    local fishCamera = tmpFishCtrl:GetFish3DCamera()
    local target = {}
    local factor = self.fish_net.factor

    local add = 0
    local state = 4
    local state1 = 2
    if state == 4 then
        add = 500
    else
        if state1 == 2 then
            add = 800
        else
            add = 650
        end
    end

    tmpFishCtrl:LoopFishes(function(v)
        if not v:IsInvalid() and v:GetFishConfig().type == 1 then
            local fish_local_pos = self.fishCamera:WorldToScreenPoint(v:GetPosition())
            local abc = fish_local_pos.x
            local cdf = fish_local_pos.y
            if hetun_pos.x - add < abc and abc < hetun_pos.x + add then
                if hetun_pos.y - add < cdf and cdf < hetun_pos.y + add then
                    local tmpInfo = {id = v:GetFishConfig().id, tag_id = v:GetFishTagID()}
                    table.insert(target, tmpInfo)
                end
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
    log("zhadanhetun kill fish %s", TableUtil.ToString(msg))
end

function M:OnFuncIDFishNet(fish_net)
    log("OnFuncIDFishNet = %s", TableUtil.ToString(fish_net))
    --可能是乌龟队长最后的爆炸网
    if fish_net.net_id ~= self.victim.net_id then
        return
    end

    local fishes = fish_net.fishes
    local factor = fish_net.factor
    local total_score = 0

    if fishes ~= nil then
        local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
        for i, v in ipairs(fishes) do
            total_score = total_score + (v.score * factor)
            local tmpFish = tmpFishCtrl:GetFishBehaviour(v.tag_id)
            if tmpFish then
                tmpFish:BeKill(true, self.is_self)
                Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, fish_net, v, tmpFish)
            end
        end
    end

    --爆奖 底盘动画
    if total_score > 0 then
        log("zhadan plate total_score:%s, id:%s", total_score, self.victim.id)
        Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, fish_net.uid, self.victim.id, total_score, 0)
    end

    self:InvokeCB()
end


return M