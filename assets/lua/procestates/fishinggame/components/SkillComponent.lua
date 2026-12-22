local TimerTable = require "Common/TimerTable"
local ESkillType = EnumDefine.ESkillType
local SkillComponent = class()

local skill_type_2_sound_name = {
    [ESkillType.lock] = "item_mz",
    [ESkillType.frozen] = "item_ice",
    [ESkillType.call] = "item_zh",
    [ESkillType.double] = "item_fb",
    [ESkillType.frenzy] = "item_kb",
    [ESkillType.speed] = "item_kb",
}

function SkillComponent:Init(owner)
    self.componentOwner = owner
    self.skillModelCache = GameModules.ModelMgr:GetModel(EModelType.Skill)
    self.battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    self.fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    self.skillsEffect = {}
    self.skillsTimer = {}

    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = tmpPlayerModel
    self.selfUIDCache = tmpPlayerModel:GetUserID()

    self:InitSkills()
end

function SkillComponent:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.SYNC_SKILL_EFFECT, self.OnInnerEvtSkillEffect) -- 同步技能的效果
    Event.AddSelfListener(self, InternalEvt.SYNC_SKILL_END, self.OnInnerEvtSkillEnd) -- 同步技能结束
end

function SkillComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function SkillComponent:Release()
    for _, v in pairs(self.skillsTimer) do
        v:Clear()
    end
end

function SkillComponent:Update()
    if self.skillModelCache:IsSkillPlaying(self.selfUIDCache, ESkillType.lock) then
        self:SkillLockUpdate()
    end

    self:CheckFrozenInvalid()
end

-- 技能开始
function SkillComponent:OnInnerEvtSkillEffect(uid, data)
    self:PlaySkill(uid, data)
end

-- 技能结束
function SkillComponent:OnInnerEvtSkillEnd(uid, skill_type)
    self:StopSkill(uid, skill_type)
end

-- 初始技能
function SkillComponent:InitSkills()
    log("SkillComponent:InitSkills")
    local tmpPlayersInfo = GameModules.ModelMgr:GetModel(EModelType.GameTable):GetPlayersInfo()
    local tmpCurrTime = CommonHelper.GetCurrSrvTime()

    for i, v in pairs(tmpPlayersInfo) do
        for _, skillType in pairs(ESkillType) do
            local tmpInfo = self.skillModelCache:GetSkillInfo(v.uid, skillType)
            log("SkillComponent:InitSkills type-> %s  skill_end_time-> %s  now-> %s", skillType, tmpInfo.skill_end_time, tmpCurrTime)

            if self.skillModelCache:IsSkillPlaying(v.uid, skillType) then
                self:PlaySkill(v.uid, self.skillModelCache:GetSkillInfo(v.uid, skillType))
            end
        end
    end

    -- 冰冻
    if self.skillModelCache:GetFrozenEndTime() > CommonHelper.GetCurrSrvTime() then
        self:SkillFrozenApply(true)
    end
end

-- 释放技能
function SkillComponent:PlaySkill(uid, data)
    if data.skill_type == ESkillType.lock then
        self:SkillLockApply(uid, true)
    elseif data.skill_type == ESkillType.frozen then
        self:SkillFrozenApply(true)
    elseif data.skill_type == ESkillType.call then
        self:SkillCallFishApply(uid, true, data.tag_ids)
    elseif data.skill_type == ESkillType.double then
        self:SkillDoubleApply(uid, true)
    elseif data.skill_type == ESkillType.frenzy then
        self:SkillFrenzyApply(uid, true)
    elseif data.skill_type == ESkillType.speed then
        self:SkillSpeedApply(uid, true, data.add_speed)
    end

    -- 自己释放技能才播音效
    if self.selfUIDCache == uid then
        SoundManager.Play(skill_type_2_sound_name[data.skill_type], SoundType.Prop, false)
    end
end

-- 停止技能
function SkillComponent:StopSkill(uid, skill_type)
    if skill_type == ESkillType.lock then
        self:SkillLockApply(uid, false)
    --elseif data.skill_type == ESkillType.frozen then

    elseif skill_type == ESkillType.call then
        self:SkillCallFishApply(uid, false)
    elseif skill_type == ESkillType.double then
        self:SkillDoubleApply(uid, false)
    elseif skill_type == ESkillType.frenzy then
        self:SkillFrenzyApply(uid, false)
    elseif skill_type == ESkillType.speed then
        self:SkillSpeedApply(uid, false)
    end
end

-- 锁定
function SkillComponent:SkillLockApply(uuid, enable)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    if uuid ~= tmpPlayerModel:GetUserID() then
        return
    end

    self:StopEffect(ESkillType.lock, 1)

    if enable then
        local tmpLockEffectTrans = self:PlayeEffect(ESkillType.lock, 1, "effect_miaozhun", EffectType.Bullet_Hight_2D)
        tmpLockEffectTrans.localScale = Vector3(15, 15, 15)
        tmpLockEffectTrans:DOScale(Vector3.one, 1)
    else
    end
end

function SkillComponent:SkillLockUpdate()
    local tmpIsLockedFishInvalid = true
    local tmpLockedFishID = self.skillModelCache:GetLockedFishID()
    local tmpFishCtrl = self.fishCtrl
    local tmpFishBehaviour

    if tmpLockedFishID then
        tmpFishBehaviour = tmpFishCtrl:GetFishBehaviour(tmpLockedFishID)

        if tmpFishBehaviour and not tmpFishBehaviour:IsInvalid() then
            tmpIsLockedFishInvalid = false
        end
    end

    if tmpIsLockedFishInvalid then
        tmpLockedFishID = tmpFishCtrl:SelectHighScoreFish()
        self.skillModelCache:SetLockedFishID(tmpLockedFishID)
        tmpFishBehaviour = tmpFishCtrl:GetFishBehaviour(tmpLockedFishID)
    end

    local tmpLockEffectTrans = self:GetEffectTrans(ESkillType.lock, 1)

    if not IsNil(tmpLockEffectTrans) then
        local tmpPos = self.battleCtrl:Pos3DTo2D(tmpFishBehaviour:GetRealPosition())
        tmpLockEffectTrans.position = tmpPos
    end
end

-- 冻结
function SkillComponent:SkillFrozenApply(enable)
    if self.isFrozenDisplayEnable == enable then
        return
    end

    self.isFrozenDisplayEnable = enable

    local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)
    local tmpCD = tmpSkillModel:GetSelfSkillCD(ESkillType.frozen)

    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    tmpFishCtrl:FrozenAllFish(enable, tmpCD)

    for i = 1, 5 do
        self:StopEffect(ESkillType.frozen, i)
    end

    if enable then
        -- local tmpEffectTrans = self:PlayeEffect(ESkillType.frozen, 1, "effect_ice_bg", EffectType.Bg_2D)
        -- FunctionsHelper.StrenchUIPlane(tmpEffectTrans.gameObject)
        local tmpEffectTrans = self:PlayeEffect(ESkillType.frozen, 2, "effect_bingdong02", EffectType.Bullet_Low_2D)
        tmpEffectTrans.position = Vector3(0, 0, 5)
        tmpEffectTrans = self:PlayeEffect(ESkillType.frozen, 3, "effect_bingdong02", EffectType.Bullet_Low_2D)
        tmpEffectTrans.position = Vector3(1, 0.5, 5)
        tmpEffectTrans = self:PlayeEffect(ESkillType.frozen, 4, "effect_bingdong02", EffectType.Bullet_Low_2D)
        tmpEffectTrans.position = Vector3(-1.3, -0.5, 5)
        self:PlayeEffect(ESkillType.frozen, 5, "effect_bingdong01_new", EffectType.CombatTop_3D)
    else
    end
end

-- 检测冻结是否过期
function SkillComponent:CheckFrozenInvalid()
    if not self.isFrozenDisplayEnable then
        return
    end

    local tmpSrvTimeModel = GameModules.ModelMgr:GetModel(EModelType.SrvTime)
    local timeNow = tmpSrvTimeModel:GetCurrentTime()

    if self.skillModelCache:GetFrozenEndTime() > timeNow then
        return
    end

    self:SkillFrozenApply(false)
end

-- 召唤
function SkillComponent:SkillCallFishApply(uuid, enable, tag_ids)
    if enable then
        local tmpTimer = self.skillsTimer[ESkillType.call]

        if not tmpTimer then
            tmpTimer = TimerTable.new()
            self.skillsTimer[ESkillType.call] = tmpTimer
        end

        -- 鱼实例化要下一帧 所以等待0.01s
        tmpTimer:Append(function() 
            local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
            local tmpFishBehaviour = tmpFishCtrl:GetFishBehaviour(tag_ids[1])

            if not tmpFishBehaviour then
                return
            end

            log("SkillComponent:SkillCallFishApply id-> " .. tag_ids[1])
            local tmpEffectTrans = self:PlayeEffect(ESkillType.call, 1, "fazhen", EffectType.Bg_2D, 4)
            local mat = tmpEffectTrans.gameObject:GetComponent("Image")
            csharp.Util.SetFade(mat, 0.01, 1)
            tmpFishBehaviour:StopMove(true)
            local tmpFishTrans = tmpFishBehaviour:GetFishTrans()
            
            if IsNil(tmpFishTrans) then
                return
            end

            tmpEffectTrans.position = tmpFishBehaviour:GetPosition()

            tmpTimer:Append(function()
                csharp.Util.SetFade(mat, 1)
                tmpFishTrans:DOScale(Vector3.one, 1)
            end, 3)

            tmpTimer:Append(function()
                tmpFishBehaviour:StopMove(false)
            end, 4)
        end, 0.01)
    else

    end
end

-- 翻倍
function SkillComponent:SkillDoubleApply(uuid, enable)
    log("SkillComponent:SkillDoubleApply uuid-> %s enable-> %s", uuid, enable)
    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local tmpTurret = tmpBattleCtrl:GetTurretByUID(uuid)

    if tmpTurret then
        local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
        local tmpLocalChairID = tmpGameTableCtrl:GetLocalChairIDByUID(uuid)
        self:StopEffect(ESkillType.frenzy, tmpLocalChairID)

        if enable then
            local tmpEffectTrans = self:PlayeEffect(ESkillType.frenzy, tmpLocalChairID, "effect_paotakuangbao_0903", EffectType.CombatTop_2D)
            local tmpPos = tmpTurret:GetTurretBodyPosition()
            tmpEffectTrans.position = tmpPos

            -- if tmpSeatID > 2 then
            --     tmpEffectTrans.localPosition = Vector3(0, -120, 0)
            --     tmpEffectTrans.localEulerAngles = Vector3(0, 0, 180)
            -- else
            --     tmpEffectTrans.localPosition = Vector3(0, 120, 0)
            --     tmpEffectTrans.localEulerAngles = Vector3.zero
            -- end
        else
        end
    end
end

-- 狂暴
function SkillComponent:SkillFrenzyApply(uuid, enable)
    --local tmpPlayerComponent = self.componentOwner:GetComponent(EFishingGameCmptType.Player)
    --tmpPlayerComponent:ChangeTurret(uuid)
end

-- 加速
function SkillComponent:SkillSpeedApply(uuid, enable, add_speed)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    if uuid ~= tmpPlayerModel:GetUserID() then
        return
    end

    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local tmpTurretid = tmpGameTableModel:GetTurretID(uuid)
    local tmpFireInterver = Configuration.cannon[tmpTurretid].ShotSpeed

    if enable then
        local tmpSkillSpeed = add_speed / 100 + 1
        tmpFireInterver = tmpFireInterver / tmpSkillSpeed
    end

    log("SkillComponent:SkillSpeedApply tmpFireInterver-> " .. tmpFireInterver)
    GameModules.CtrlMgr:GetCtrl(ECtrlType.BattleOper):SetFireInterver(tmpFireInterver)
    
    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local tmpTurret = tmpBattleCtrl:GetTurretByUID(uuid)

    if tmpTurret then
        tmpTurret:ChangeSpeed(tmpFireInterver)
    end
end

function SkillComponent:PlayeEffect(skillType, effectIdx, effectName, effectType, duration)
    local tmpSkillEffects = self.skillsEffect[skillType]

    if not tmpSkillEffects then
        tmpSkillEffects = {}
        self.skillsEffect[skillType] = tmpSkillEffects
    end

    local tmpEffectID = GameModules.EffectMgr:PlayEffect(EResType.Effect, effectName, effectType, nil, duration)
    local tmpEffectTrans = GameModules.EffectMgr:GetEffectTrans(tmpEffectID)

    if not tmpSkillEffects[effectIdx] then
        tmpSkillEffects[effectIdx] = {}
    end

    tmpSkillEffects[effectIdx].effectID = tmpEffectID
    tmpSkillEffects[effectIdx].effectTrans = tmpEffectTrans

    return tmpEffectTrans
end

function SkillComponent:GetEffectTrans(skillType, effectIdx)
    local tmpSkillEffects = self.skillsEffect[skillType]

    if tmpSkillEffects and tmpSkillEffects[effectIdx] then
        return tmpSkillEffects[effectIdx].effectTrans
    end
end

function SkillComponent:StopEffect(skillType, effectIdx)
    local tmpSkillEffects = self.skillsEffect[skillType]

    if tmpSkillEffects and tmpSkillEffects[effectIdx] then
        local tmpEffectID = tmpSkillEffects[effectIdx].effectID
        GameModules.EffectMgr:DestroyEffect(tmpEffectID)
        tmpSkillEffects[effectIdx].effectID = 0
        tmpSkillEffects[effectIdx].effectTrans = nil
    end
end

return SkillComponent