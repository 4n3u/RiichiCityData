--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/14 14:41:27
    Comment: 乌龟队长逻辑处理
]]

local M = class()

local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local TortoiseBullet = require "ProceStates/FishingGame/Components/SpecialFish/Tortoise/TortoiseBullet"
local Ease = csharp.Ease
local RotateMode = csharp.RotateMode
local EVfxGoldSrcType = EnumDefine.EVfxGoldSrcType
local vfx_gold_time = 30

local GameStage = {
    Init = 1, --初始炮台阶段
    WaitEmission = 2, --等待发射阶段
    BulletCollider = 3, --子弹碰撞阶段
    BulletExplosion = 4, --子弹爆炸
    Finish = 4, --结束
}

function M:ctor()

end

function M:Init(fish_net, victim, fish, root_trans, is_self, cb_fun)
    self.fish_net = fish_net
    self.victim = victim
    self.fish = fish
    self.cb_fun = cb_fun
    self.is_self = is_self
    self.root_trans = root_trans
    self.stage = GameStage.Init
    self.total_score = 0
    
    self.timerTable = TimerTable.new()
    self.battleOperCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.BattleOper)
    fish:BeKill(true, is_self)

    self.timerTable:Append(self.CreateTurret, 2, 1, self)

end

function M:Release()
    CommonHelper.RemoveVfxGoldByUIDAndSrcType(self.fish_net.uid, EVfxGoldSrcType.TortoiseCaptain)

    if self.tortoiseGoMoveTween ~= nil then
        self.tortoiseGoMoveTween:Kill()
        self.tortoiseGoMoveTween = nil
    end

    if self.effect_id_change ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.effect_id_change)
        self.effect_id_change = nil
    end

    if self.effect_id_limit ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.effect_id_limit)
        self.effect_id_limit = nil
    end

    if self.guide_effect_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.guide_effect_id)
        self.guide_effect_id = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.tortoiseGo ~= nil then
        destroy(self.tortoiseGo)
        self.tortoiseGo = nil
    end

    if self.bullet ~= nil then
        self.bullet:Release()
        self.bullet = nil
    end
end

--创建炮台
function M:CreateTurret()

    Event.Brocast(InternalEvt.SET_TURRET_ACTIVE, self.fish_net.uid, false)
    self.prefabLoader = PrefabLoader.new()

    local perfab = self.prefabLoader:Load(EResType.Effect, "tortoise")
    if not perfab then
        logError("TortoiseCaptainHandle:CreateTurret Turret Not Loaded!-> tortoise")
        return
    end

    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:GetLocalChairIDByUID(self.fish_net.uid)
    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local tortoiseGo = newObject(perfab, self.root_trans)
    self.tortoiseGo = tortoiseGo

    SoundManager.Play("gdz_00dead", SoundType.Fish, false)

    local factor = 1
    local fishPos = self.fish:GetPosition()
    
    local pos = battleCtrl:Pos3DTo2D(fishPos, 0)
    local scale = tortoiseGo.transform.localScale
    if tmpLocalChairID > 2 then
        scale = Vector3(scale.x, scale.y * -1, scale.z)
        factor = -1
    end
    tortoiseGo.transform.position = pos
    tortoiseGo.transform.localScale = scale

    local dest = self.root_trans.position

    local offset = 0.4 * factor
    local dest = dest + Vector3(0, offset, 0)
    self.tortoiseGoMoveTween = tortoiseGo.transform:DOMove(dest, 1)
    self.tortoiseGoMoveTween:SetDelay(1):OnComplete(
        function()
            self.tortoiseGoMoveTween = nil
            -- 结束换炮效果
            local effectID1 = GameModules.EffectMgr:PlayEffect("Effect", "effect_gui_huanpao", EffectType.CombatTop_2D)
            local huanpao = GameModules.EffectMgr:GetEffectTrans(effectID1)
            self.effect_id_change = effectID1
            --3s后销毁
            self.timerTable:Append(function()
                if self.effect_id_change ~= nil then
                    GameModules.EffectMgr:DestroyEffect(self.effect_id_change)
                    self.effect_id_change = nil
                end
            end, 3)

            huanpao.transform.position = dest
            local tuowei = tortoiseGo.transform:Find("guiketuowei")
            tuowei.gameObject:SetActive(false)

            -- 添加旋转
            local torcfg = Configuration.function_penetration[1]
            local rottime = torcfg.shock_rotation
            local img = tortoiseGo.transform:Find("guike")
            img.transform:DOLocalRotate(Vector3(0, 0, -360), rottime, RotateMode.FastBeyond360):SetLoops(-1):SetEase(
                Ease.Linear
            )
            SoundManager.Play("gdz_01fire", SoundType.Fish, true)

            local xuanzhaun = tortoiseGo.transform:Find("effect_gui_guike")
            xuanzhaun.gameObject:SetActive(true)

            -- 倒计时
            self:TortoiseTimeLaunch()
            if self.is_self then
                -- 引导
                self:StartTortoiseGuide()
                -- 可以发射
                self.fire_ready = true
            end

            self.stage = GameStage.WaitEmission
        end
    )
end

-- 倒计时发射
function M:TortoiseTimeLaunch()
    self.timerTable:Append(
        function()
            local effectID1 = GameModules.EffectMgr:PlayEffect("Effect", "effect_gui_limit", EffectType.CombatTop_2D)
            local effect = GameModules.EffectMgr:GetEffectTrans(effectID1)
            effect.transform:SetParent(self.root_trans)
            effect.transform.localPosition = Vector3.zero
            self.effect_id_limit = effectID1
            self.timerTable:Append(function()
                if self.effect_id_limit ~= nil then
                    GameModules.EffectMgr:DestroyEffect(self.effect_id_limit)
                    self.effect_id_limit = nil
                end
            end, 5)
        end,
        5
    )

    -- 自动发射
    self.timerTable:Append(
        function()
            local turret = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):GetTurretByUID(self.fish_net.uid)
            local angle = 0
            if turret then
                angle = turret:GetAngle()
            end

            if self.is_self then
                self:ReqStartShot(angle)
            else
                --todo: 5s内还未发射， 要自动帮同桌发射？
                self.timerTable:Append(function()
                    logError("not launch in 2s ?")
                end, 5, 1)
                --logError("not fire_ready %s", self.fire_ready)
            end
        end,
        10
    )
end

-- 开始发射乌龟队长
function M:ReqStartShot(angle)
    --请求服务器发射乌龟队长
    local funcModel = GameModules.ModelMgr:GetModel(EModelType.Func)
    funcModel:ReqPenetrationShoot(self.victim.net_id, angle)
    self.is_req_shot = true
end

function M:RespExplosion(data)
    if data.fish_tag_id ~= self.victim.tag_id then
        logError("Tortoise OnPenetraionConn tag:%s,%s", data.fish_tag_id, self.victim.tag_id)
    end
   if self.bullet ~= nil then
        self.bullet:WatiExplode(data)
   else
        logError("RespExplosion bullet is nil data = %s", TableUtil.ToString(data))
   end 

   self.explosion_data = data
end

--[[
    发射子弹
]]
function M:Emission(angle)
    local pos = self.root_trans.position
    local torobj = self.tortoiseGo
    torobj.transform.localRotation = Quaternion.Euler(0, 0, angle)

    local emsiobj = torobj.transform:Find("body/emission")
    local direction = Vector3.Normalize(emsiobj.position - torobj.transform.position)

    local data = {}
    data.direction = direction
    data.emission = pos
    data.owner = self.is_self

    self.shotData = data

    -- 构造子弹
    local perfab = self.prefabLoader:Load(EResType.Effect, "effect_tortoise")
    if not perfab then
        logError("TortoiseCaptainHandle:CreateTurret Emission Not Loaded!-> effect_tortoise")
        return
    end
    local bullet_root = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet):GetBulletRootTrans()
    local obj = newObject(perfab, bullet_root)
    local bullet = TortoiseBullet.new(obj, self.shotData, self.fish_net, self.victim, function()
        self.OnBulletFinished(self)
    end, function()
        self.stage = GameStage.BulletExplosion
    end)
    self.bullet = bullet
    self:OnTortoiseShot()
    self.stage = GameStage.BulletCollider
end

--[[
    乌龟队长，收到发射消息后，播放特效，销毁炮台
]]
function M:OnTortoiseShot()
    SoundManager.Stop("gdz_01fire", true)
    Event.Brocast(InternalEvt.SET_TURRET_ACTIVE, self.fish_net.uid, true)
    destroy(self.tortoiseGo)
    self.tortoiseGo = nil
end

-- 引导
function M:StartTortoiseGuide()
    local tmpEffectID = GameModules.EffectMgr:PlayEffect(EResType.Effect, "effect_gui_yindao", EffectType.Bullet_Normal_2D)
    self.guide_effect_id = tmpEffectID
    local effectTrans = GameModules.EffectMgr:GetEffectTrans(tmpEffectID)
    effectTrans.localPosition = Vector3.zero

    self.timerTable:Append(function()
        self:DestroyGuide()
    end, 3)
end

function M:DestroyGuide()
    if self.guide_effect_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.guide_effect_id)
        self.guide_effect_id = nil
    end
end

-- 乌龟队长,子弹爆炸结束
function M:OnBulletFinished()
    self.stage = GameStage.Finish
    self.bullet = nil
    self:Release()
    self:InvokeCB()
end

function M:Update()
    if self.stage == GameStage.WaitEmission then
        if not self.is_req_shot and self.is_self then
            local tmpIsPress = self.battleOperCtrl:IsPress()
            if tmpIsPress then
                local touchAngle = self.battleOperCtrl:GetTouchAngle()
                self:ReqStartShot(touchAngle)
                self:DestroyGuide()
            end
        end
    elseif self.stage == GameStage.BulletCollider then
        if self.bullet ~= nil then
            self.bullet:Update()
        end
    end
    
end

--[[
    只有表现结束，且 收到服务器最后爆炸网的消息后， 才出发最后回调， 整个生命周期结束
]]
function M:InvokeCB()
    if not self.is_explode or self.stage ~= GameStage.Finish then
        return
    end

    if self.cb_fun ~= nil then
        self.cb_fun(self)
        self.cb_fun = nil
    end
end

--[[
    只处理自己的， 有可能是黑洞鱼
]]
function M:OnFuncIDFishNet(fish_net)
    local func_id = fish_net.func_id
    local net_id = fish_net.net_id
    local factor = fish_net.factor

    --是否是穿透功能
    local is_penetration = func_id == self.victim.func_id and net_id == self.victim.net_id
    --判断是否进入了爆炸阶段， 是爆炸网
    local is_explosion = false
    if not is_penetration and self.explosion_data ~= nil then
        is_explosion = self.explosion_data.func_id == func_id and net_id == self.explosion_data.net_id
    end

    if not is_penetration and not is_explosion then
        return
    end

    local fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    if is_penetration then
        --正常穿透
        local total_num = 0
        for _, v in ipairs(fish_net.fishes) do
            total_num = total_num + v.score * factor
            local tmpFishBehaviour = fishCtrl:GetFishBehaviour(v.tag_id)
            if tmpFishBehaviour ~= nil then
                tmpFishBehaviour:BeKill(true, self.is_self)
                Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, fish_net, v, tmpFishBehaviour)
                
            end
        end

        self.total_score = self.total_score + total_num

        --增加临时金币(显示上先扣除)
        if total_num > 0 then
            CommonHelper.AddVfxGold(fish_net.uid, EVfxGoldSrcType.TortoiseCaptain, total_num, vfx_gold_time)
        end
        
    elseif is_explosion then
        --最后的爆炸网
        CommonHelper.RemoveVfxGoldByUIDAndSrcType(fish_net.uid, EVfxGoldSrcType.TortoiseCaptain)

        for _, v in ipairs(fish_net.fishes) do
            self.total_score = self.total_score + v.score * factor
            local tmpFishBehaviour = fishCtrl:GetFishBehaviour(v.tag_id)
            if tmpFishBehaviour ~= nil then
                tmpFishBehaviour:BeKill(true, self.is_self)
                Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, fish_net, v, tmpFishBehaviour)
            end
        end

        Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, fish_net.uid, self.victim.id, self.total_score, 0)
        self.is_explode = true
        self:InvokeCB()
    end
end

--[[
    报错的情况下销毁,（服务器发送了错误状态码）
]]
function M:OnError()
    self:Release()
    if self.cb_fun ~= nil then
        self.cb_fun(self)
        self.cb_fun = nil
    end
end

return M
