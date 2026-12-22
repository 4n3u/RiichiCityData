require "Unit/Turret/Components/ETurretCmptType"
local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local TimerTable = require "Common/TimerTable"
local cannon_config = Configuration.cannon
local s_no_flip_y_scale = Vector3.New(1, 1, 1)
local s_flip_y_scale = Vector3.New(1, -1, 1)
local cache_vec3 = Vector3.New(0, 0, 0)
local ESkillType = EnumDefine.ESkillType
local TurretBase = class(SimpleComponentEntity)

local AnimatorState = {
    Enter = 0,-- 进入动画
    Idle = 1,-- 待机动画
    Attack = 2,-- 攻击动画
    RampageAttack = 3,-- 狂暴攻击动画
    RampageIdle = 4,-- 狂暴待机动画
    Switch = 5 -- 转换动画
}

function TurretBase:Init(turret_data, func_id)
    local tmpCannonCfg = cannon_config[turret_data.id]

    if not tmpCannonCfg then
        logError("cannon_config 找不到id -> %s", turret_data.id)
        return false
    end

    local tmpTurretGo = self:Load(tmpCannonCfg.PrejectName)

    if not tmpTurretGo then
        logError("TurretBase:Init Turret Not Loaded!-> %s", tmpCannonCfg.PrejectName)
        return false
    end

    local tmpTurretTrans = tmpTurretGo.transform
    self.func_id = func_id
    self.turretData = turret_data
    self.cannonCfg = tmpCannonCfg
    self.turretGo = tmpTurretGo
    self.turretTrans = tmpTurretTrans
    self.bodyTrans = tmpTurretTrans:Find("body")
    self.emissionTrans = self.bodyTrans:Find("emission")
    self.timerTable = TimerTable.new()
    self:InitComponents()

    -- 初始化炮台倍率
    self:ChangeSpeed(self.cannonCfg.ShotSpeed)
    self:UpdateMultiple(self.turretData.cannon_multiple)
    self:UpdateState(AnimatorState.Enter)

    return true
end

function TurretBase:Release()
    destroy(self.turretGo)

    if self.prefabLoader then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--region get/set

function TurretBase:GetTurretTrans()
    return self.turretTrans
end

function TurretBase:GetTurretBodyPosition()
    return self.bodyTrans.position
end

function TurretBase:GetCannonCfg()
    return self.cannonCfg
end

function TurretBase:GetMultiple()
    return self.turretData.multiple
end
--endregion

function TurretBase:Load(resname)
    if not self.prefabLoader then
        self.prefabLoader = PrefabLoader.new()
    end
    
    local tmpPrefab = self.prefabLoader:Load(EResType.Turret, resname)

    if not tmpPrefab then
        return
    end

    return newObject(tmpPrefab)
end

function TurretBase:InitComponents()
    self.animCmpt = self:GetComponent(ETurretCmptType.Anim)
end

function TurretBase:SetParent(parentTrans)
    if self.turretTrans and parentTrans then
        self.turretTrans:SetParent(parentTrans, false)
        self.turretTrans.localPosition = Vector3.zero
    end
end

function TurretBase:FlipY(flag)
    self.turretTrans.localScale = (flag and s_flip_y_scale or s_no_flip_y_scale) 
end

function TurretBase:SetAngle(angle)
    angle = angle or 0

    self.bodyTrans.localRotation = Quaternion.Euler(0, 0, angle)
end

function TurretBase:GetAngle()
    local euler = self.bodyTrans.localEulerAngles
    return euler.z
end

-- 更新炮台倍率
function TurretBase:UpdateMultiple(multiple)
    self.turretData.multiple = multiple

    if not self.multipleText then
        local tmpNegtive = self.turretTrans:Find("TurretInfo/powernegtive"):GetComponent("Text")
        local tmpPositive = self.turretTrans:Find("TurretInfo/positivepower"):GetComponent("Text")
        tmpNegtive.gameObject:SetActive(self.turretData.seatID > 2)
        tmpPositive.gameObject:SetActive(self.turretData.seatID <= 2)

        if self.turretData.seatID > 2 then
            self.multipleText = tmpNegtive
        else
            self.multipleText = tmpPositive
        end
    end

    self.multipleText.text = multiple or 1
end

function TurretBase:ChangeSpeed(speed)
    self.shotSpeed = speed
end

function TurretBase:UpdateState(state)
    local tmpAnimName
    local tmpAnimSpeed

    if state == AnimatorState.Enter then
        tmpAnimName = self.cannonCfg.Enter
    elseif state == AnimatorState.Attack then
        tmpAnimName = self.cannonCfg.Attack
        tmpAnimSpeed = self.shotSpeed
    elseif state == AnimatorState.RampageAttack then
        tmpAnimName = self.cannonCfg.Rampage
        tmpAnimSpeed = self.shotSpeed
    elseif state == AnimatorState.RampageIdle then
        tmpAnimName = self.cannonCfg.RampageIdle
    elseif state == AnimatorState.Switch then
        tmpAnimName = self.cannonCfg.Switch
    else
        tmpAnimName = self.cannonCfg.Idle
    end

    self.animCmpt:Play(tmpAnimName, tmpAnimSpeed)
end

-- 根据角度发射子弹
function TurretBase:OpenFire(angle)
    local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
    local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)
    local bID = tmpBulletCtrl:GetBulletID(tmpSkillModel:IsSelfSkillPlaying(ESkillType.double),
        tmpSkillModel:IsSelfSkillPlaying(ESkillType.frenzy))

    -- 限制发射
    local isLimitFire = tmpBulletCtrl:IsSelfLimitActiveBullet()

    if isLimitFire then
        CommonHelper.ShowTips("子弹超过上限")
        -- self:UpdateState(AnimatorState.Idle)
        return
    end

    self:FireEffect()
    -- 播放 攻击 音效
    SoundManager.Play(self.cannonCfg.FireSound, SoundType.Fire, false, false)

    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable) 
    local bulletID = tmpBulletCtrl:GenerateBulletUID()
    local playInfo = tmpGameTableModel:GetSelfInfo()

    if tmpSkillModel:IsSelfSkillPlaying(ESkillType.lock) then
        tmpGameTableModel:ReqFire(angle, bID, tmpSkillModel:GetLockedFishID())
    else
        tmpGameTableModel:ReqFire(angle, bID)
    end

    local direction = Vector3.Normalize(self.emissionTrans.position - self.bodyTrans.position)

    -- 构造子弹信息
    local bullet = {}
    bullet.id = bulletID
    bullet.owner = true
    bullet.direction = direction
    bullet.emission = self.emissionTrans.position
    bullet.ownerPosition = playInfo.position
    bullet.bulletID = bID
    bullet.factor = self.turretData.multiple
    bullet.func_id = self.func_id

    if tmpSkillModel:IsSelfSkillPlaying(ESkillType.lock) then
        bullet.lock_fish_id = tmpSkillModel:GetLockedFishID()
    end

    tmpBulletCtrl:Emission(bullet)

    return true
end

-- 同步其他玩家发炮
function TurretBase:SyncFire(data)
    local interval = data.interval / 1000
    local fires = data.fires or {}

    for i, v in ipairs(fires) do
        local delay = (i - 1) * interval

        self.timerTable:Append(function()
            local angle = v.rot or 0
            self.bodyTrans.localRotation = Quaternion.Euler(0, 0, angle)
            self:FireEffect()
            local direction = Vector3.Normalize(self.emissionTrans.position - self.bodyTrans.position)
            local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
            local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
            local playerInfo = tmpGameTableModel:GetPlayerInfo(data.uid)
            local bulletID = tmpBulletCtrl:GenerateBulletUID(data.uid)

            -- 如果其他玩家存在，同步子弹
            if playerInfo then
                local bullet = {}
                bullet.id = bulletID
                bullet.owner = false
                bullet.direction = direction
                bullet.emission = self.emissionTrans.position
                bullet.ownerPosition = playerInfo.chair_id
                bullet.elapsed_time = 0
                bullet.create_time = 0
                bullet.bulletID = tonumber(v.bullet_id)

                if v.lock_fish_id then
                    bullet.lock_fish_id = v.lock_fish_id
                    bullet.seat = self.seatID
                end

                -- 构造子弹信息
                local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
                tmpBulletCtrl:Emission(bullet)
            end
        end, delay)
    end
end

function TurretBase:FireEffect()
    local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)

    if tmpSkillModel:IsSelfSkillPlaying(ESkillType.frenzy) then
        -- 如果 是狂暴
        self:UpdateState(AnimatorState.RampageAttack)
        self.timerTable:Append(
            function()
                self:UpdateState(AnimatorState.RampageIdle)
            end,
            self.shotSpeed
        )
    else
        self:UpdateState(AnimatorState.Attack)
    end
    
    if self.cannonCfg.HaveGunFire == 0 then
        return
    end

    local tmpEffectName = self.cannonCfg.fireFxName
    local tmpFireEffectID = GameModules.EffectMgr:PlayEffect(EResType.Effect, tmpEffectName, EffectType.Bullet_Hight_2D, nil, 1)
    local tmpFireEffectTrans = GameModules.EffectMgr:GetEffectTrans(tmpFireEffectID)
    tmpFireEffectTrans.position = self.emissionTrans.position
    tmpFireEffectTrans.localRotation = self.bodyTrans.localRotation

    -- if self.seatID > 2 then
    --     tmpFireEffectTrans.localRotation =
    --         Quaternion.Euler(0, 0, 180 - self.bodyTrans.localRotation.eulerAngles.z)
    -- else
    --     tmpFireEffectTrans.localRotation = self.bodyTrans.localRotation
    -- end
end

-- 转换狂暴状态动画
function TurretBase:SwitchAnimation(turnToRampage)
    local tmpSwitchSpeed = self.cannonCfg.SwitchSpeed
    
    if turnToRampage then
        -- 普通转狂暴
        self:UpdateState(AnimatorState.Switch)
        self.timerTable:Append(
            function()
                self:UpdateState(AnimatorState.RampageIdle)
            end,
            tmpSwitchSpeed
        )
    else
        -- 狂暴转普通
        self:UpdateState(AnimatorState.Switch)
    end
end

function TurretBase:SetActive(b)
    self.turretGo:SetActive(b)
end

return TurretBase