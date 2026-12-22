require "Unit/Fish/Components/EFishCmptType"
local TimerTable = require "Common/TimerTable"
local Time = Time
local EnumDefine = EnumDefine
local EFishAnimName = EnumDefine.EFishAnimName
--Vector3重用
local cache_vec3 = Vector3.New(0, 0, 0)
local type_FishBehaviour = typeof(FishBehaviour)
local GameModules = GameModules
local Configuration = Configuration

local FishBase = class()

function FishBase:Init(cfgID, srvData)
    local tmpFishShowCfg = Configuration.fish_show[cfgID]

    if not tmpFishShowCfg then
        logError("fish_show_config找不到id -> " .. cfgID)
        return false
    end

    local tmpFishCfg = Configuration.fish[cfgID]

    if not tmpFishCfg then
        logError("fish_config找不到id -> " .. cfgID)
        return false
    end

    self.fishID = cfgID
    self.fishShowCfg = tmpFishShowCfg
    self.fishCfg = tmpFishCfg
    self.srvData = srvData
    self.fishGo = self:Load(tmpFishShowCfg.resname)

    if not self.fishGo then
        return false
    end

    --
    self.lastPlayHitSoundTime = 0
    --是否有对应的打击、死亡特效
    self.hasHitEffect = tmpFishShowCfg.hitEffect and (string.len(tmpFishShowCfg.hitEffect) > 0)
    self.hasDieEffect = tmpFishShowCfg.dieEffect and (string.len(tmpFishShowCfg.dieEffect) > 0)
    self.hasExplodeEffect = tmpFishShowCfg.explodeEffect and tmpFishShowCfg.explodeEffect ~= ""
    self.commonTimer = TimerTable.new()
    self.activeEffectsID = {}
    --

    self.fishGo:SetActive(true)
    self.fishTrans = self.fishGo.transform
    self.fishTrans.localScale = cache_vec3:Set(1, 1, 1)
    self.fishBehaviour = self.fishGo:GetComponent(type_FishBehaviour)
    self.headTrans = self.fishBehaviour.headTrans
    self.fishBehaviour.TagID = srvData.tag_id
    self:InitComponents()
    self:InitFrozen(srvData)

    if self.fishShowCfg.bgm ~= nil and self.fishShowCfg.bgm ~= "" then
        SoundManager.Play(self.fishShowCfg.bgm, SoundType.back, true)
    end
    self:PlayEnterSound()

    return true
end

function FishBase:Update()

end

function FishBase:Release()
    self:ReleaseAllComponent()
    self.commonTimer:Clear()

    -- 
    local tmpEffectMgr = GameModules.EffectMgr

    for _, v in pairs(self.activeEffectsID) do
        if v and v > 0 then
            tmpEffectMgr:DestroyEffect(v)
        end
    end

    self.activeEffectsID = nil
    local tmpPoolName = self.fishShowCfg.resname
    local tmpFishPool = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish):GetFishPool(tmpPoolName)

    if tmpFishPool then
        if not IsNil(self.fishGo) then
            self.fishGo:SetActive(false)
            tmpFishPool:Despawn(self.fishGo.transform)
        end
    else
        destroy(self.fishGo)
    end

    if self.fishShowCfg.bgm ~= nil and self.fishShowCfg.bgm ~= "" then
        CommonHelper.PlayCurrRoomBgm()
    end
end

function FishBase:InitComponents()
    self.pathCmpt = self:AddComponent(EFishCmptType.Path)
    self.animCmpt = self:AddComponent(EFishCmptType.Anim)
    self.paopaoCmpt = self:AddComponent(EFishCmptType.Paopao)
end

function FishBase:InitFrozen(srvData)
    --处理冰冻剩余时间(刚进入房间的时候回收到冰冻的鱼)
    if srvData.forzen_t and srvData.forzen_t > 0 then
        self:StopMove(true)
        self:PlayIceEffect(true, srvData.forzen_t)
        srvData.time = srvData.time + srvData.forzen_t
    end
end

-- 加载资源
function FishBase:Load(resname)
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local tmpFishPool = tmpFishCtrl:GetFishPool(resname, true)
    local tmpFishGo = nil

    if tmpFishPool then
        local tmpFishTrans = tmpFishPool:Spawn(resname)

        if tmpFishTrans then
            tmpFishGo = tmpFishTrans.gameObject
        end
    end

    return tmpFishGo
end

function FishBase:Destroy()
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    tmpFishCtrl:DestroyFish(self.srvData.tag_id)
    self:StopIceEffect()
end

-- 清场
function FishBase:Escape()
    -- if self.isDead or self.netDie then
    --     return
    -- end
    if self.isWaitForDie or self.isDead then
        return
    end

    self.animCmpt:EnableCollider(false)
    local escapeEffect = self.fishShowCfg.escapeEffect
    if escapeEffect ~= nil and escapeEffect ~= "" then
        --self:Destroy()
        self.isEscaping = true
        self.fishGo:SetActive(false)
        local escapeEffectID = GameModules.EffectMgr:PlayEffect(EResType.TimeLine, escapeEffect, EffectType.CombatTop_3D, Vector3.zero)
        self.activeEffectsID.escapeEffectID = escapeEffectID
        local effectTrans = GameModules.EffectMgr:GetEffectTrans(escapeEffectID)
        effectTrans.gameObject:SetActive(false)
        effectTrans.gameObject:SetActive(true)
        local duration = LuaUtil.GetDirectorDuration(effectTrans)
        self.commonTimer:Append(function()
            -- 死亡动画
            self:Destroy()
        end, duration)
    else
        self.isEscaping = true
        self:StopMove(false)
        self.animCmpt:SetAnimSpeed(self.fishShowCfg.outSpeed)
        local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
        local tmpCamera = tmpFishCtrl:GetFish3DCamera()
        local tmpEndPos = csharp.Util.PointToOutScreen(tmpCamera, self.fishTrans, 10, 0, true)
        --local tmpDirection = tmpEndPos - self.fishTrans.position
        --local tmpAngle = Vector3.Angle(tmpDirection, Vector3.right)
        --self.pathCmpt:Set3DFishRot(tmpAngle)
        self.pathCmpt:StartMoveOut(tmpEndPos, 2)
    end
    
end

-- 暂停
function FishBase:StopMove(flag)
    -- 逃离状态下的鱼不能被暂停
    if self.isEscaping and flag then
        return
    end

    self.isPause = flag
    if self.pathCmpt ~= nil then
        self.pathCmpt:Enable(not flag)
    end
end

-- 打击变红
function FishBase:PlayHit(isSelf)
    if isSelf then
        self.animCmpt:RedFade2White()
        self:PlayHitSound()
    end
    
    self:PlayHitAction()
end

-- 播放被击打的音效
function FishBase:PlayHitSound()
    local tmpCfg = self.fishShowCfg

    if tmpCfg.odds2 == 0 then
        return
    end

    local tmpOdds = math.random(0, 99)

    if tmpOdds < tmpCfg.odds2 then
        local tmpCurrTime = Time.time

        if tmpCurrTime - self.lastPlayHitSoundTime >= 8 then
            self.lastPlayHitSoundTime = tmpCurrTime
            SoundManager.Play(tmpCfg.fightSound, SoundType.Fish, false)
        end
    end
end

function FishBase:PlayEnterSound()
    local enterSound = self.fishShowCfg.enterSound
    if enterSound ~= nil and enterSound ~= '' then
        SoundManager.Play(enterSound, SoundType.Fish, false)
    end
end

-- 播放打击动作
function FishBase:PlayHitAction()
    local tmpCfg = self.fishShowCfg

    if tmpCfg.hitMove == 0 then
        return
    end

    if self.isWaitForDie or self.isDead then
        return
    end

    local tmpOdds = math.random(0, 99)

    if tmpOdds < tmpCfg.hitMove then
        self.animCmpt:Play(EFishAnimName.HIT)

        if self.hasHitEffect then
            self.activeEffectsID.hitEffectID = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, self.fishShowCfg.hitEffect, self.fishTrans, 3)
        end
    end
end

-- 等待死亡 鱼实际已死、但要等待某些效果结束后才销毁
function FishBase:WaitForDie()
    self.isWaitForDie = true
    self.animCmpt:EnableCollider(false)
end

--[[
    服务器下发的清理的无效的鱼
]]
function FishBase:ClearInvalid()
    self.isSrvInvalid = true
    self:Escape()
    --self.animCmpt:EnableCollider(false)
end

-- 被杀
function FishBase:BeKill(isKillerExist, isKillBySelf)
    self.isDead = true
    self.pathCmpt:Kill()
    self.animCmpt:EnableCollider(false)
    self:PlayDeadSound()

    if isKillBySelf then
        self:PlayShake()
    end

    if isKillerExist then
        if self.hasDieEffect then
            self.activeEffectsID.dieEffectID = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, self.fishShowCfg.dieEffect, self.fishTrans)
        end

        if self.isShowPaopao then
            SoundManager.Play("ppy_dead", SoundType.Prop, false)
        end
    end
    
    self:PlayDeadAnimation(
        function()
            self:Destroy()
        end
    )
end

-- 播放死亡音效
function FishBase:PlayDeadSound()
    local tmpCfg = self.fishShowCfg

    if tmpCfg.odds1 == 0 then
        return
    end

    local tmpOdds = math.random(0, 99)

    if tmpOdds < tmpCfg.odds1 then
        SoundManager.Play(tmpCfg.dieSound, SoundType.FishDie, false)
    end
end

-- 震动屏幕
function FishBase:PlayShake()
    if self.fishShowCfg.shake == 1 then
        Event.Brocast(InternalEvt.CMD_SHAKE_CAMERA, self.fishShowCfg.duration, self.fishShowCfg.time)
    end
end

-- 死亡动画
function FishBase:PlayDeadAnimation(callback)
    self:StopIceEffect()
    if self.hasExplodeEffect then
        if callback then
            callback()
        end
        return
    end
    local tmpAnimLen = self.animCmpt:Play(EFishAnimName.DIE)
    --tmpAnimLen = tmpAnimLen - 0.2

    if tmpAnimLen <= 0 then
        tmpAnimLen = 1
        self:PlayDeadTween(callback)
        return
    end

    self.commonTimer:Append(function()
        -- 死亡动画
        --self:PlayDeadTween(callback)
        if callback then
            callback()
        end
    end, tmpAnimLen)
end

-- 
function FishBase:PlayDeadTween(callback)
    self.fishTrans:DOScale(cache_vec3:Set(0, 0, 0), 1):OnComplete(
        function()
            if callback then
                callback()
            end
        end
    )
end

function FishBase:PlayIceEffect(elable, time)
    if elable then
        self.is_play_ice_effect = true
        self.fishBehaviour:DoIceEffect(0.6, 0.15, time)
    else
        self:StopIceEffect()
    end
    self.animCmpt:PauseAnim(elable)
end

function FishBase:StopIceEffect()
    if self.is_play_ice_effect then
        self.fishBehaviour:SetIceEffectBuff(false)
        self.is_play_ice_effect = false
    end
end

--region get/set

function FishBase:GetFishID()
    return self.fishID
end

function FishBase:GetFishShowConfig()
    return self.fishShowCfg
end

function FishBase:GetFishConfig()
    return self.fishCfg
end

function FishBase:GetFishTagID()
    return self.srvData.tag_id
end

function FishBase:GetFishGo()
    return self.fishGo
end

function FishBase:GetFishTrans()
    return self.fishTrans
end

function FishBase:SetFishSpawnTime(spawnTime)
    -- log("FishBase:SetFishSpawnTime spawnTime-> %s", spawnTime)
    self.srvData.time = spawnTime
end

function FishBase:GetFishSpawnTime()
    return self.srvData.time
end

function FishBase:GetPaths()
    return self.srvData.path
end

function FishBase:GetIsRepeatPath()
    return self.srvData.expiration_t == nil
end

function FishBase:GetIsEscaping()
    return self.isEscaping
end

function FishBase:GetPosition()
    return self.fishTrans.position
end

--有的鱼可能动作幅度大，真实位置包括了动作的位移
function FishBase:GetRealPosition()
    return self.headTrans.position
end

function FishBase:GetLocalPos()
    return self.fishTrans.localPosition
end

-- 是否无效
function FishBase:IsInvalid()
    return self.isWaitForDie or self.isDead or self.isSrvInvalid
end

function FishBase:IsPaopaoFish()
    if self.paopaoCmpt == nil then
        return false
    end
    return self.paopaoCmpt:IsEnable()
end

function FishBase:GetFishBehaviour()
    return self.fishBehaviour
end

--endregion


--region component call

function FishBase:OnPathFinish()
    self:Destroy()
end

--endregion


--region EC

function FishBase:GetComponent(tableType)
    if not tableType then
        logError("FishBase:AddComponent tableType is Nil!")
        return nil
    end

    if not self.fishComponents then
        self.fishComponents = {}
    end

    local tmpComponent = self.fishComponents[tableType]

    if not tmpComponent then
        local tmpTableType = require(tableType)

        if not tmpTableType then
            logError("FishBase:AddComponent not found lua module!")
            return nil
        end

        tmpComponent = tmpTableType.new()
        self.fishComponents[tableType] = tmpComponent

        if tmpComponent.Init then
            tmpComponent:Init(self)
        end
    end

    return tmpComponent
end

function FishBase:AddComponent(tableType)
    return self:GetComponent(tableType)
end

function FishBase:ReleaseAllComponent()
    if self.fishComponents then
        for _, v in pairs(self.fishComponents) do
            if v.Release then
                v:Release()
            end
        end
    end
end

--endregion

return FishBase