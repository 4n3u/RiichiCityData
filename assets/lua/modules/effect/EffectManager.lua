require "Modules/UIView/UIViewHelper"
local TimerTable = require "Common/TimerTable"
local IsNil = FunctionUtil.IsNil
EffectType = {
    UI_FISHCOMBAT = 7,
    UI_COMBAT = 8,
    UI = 9,
    TOP = 10,
}

local SortingLayer = UnityEngine.SortingLayer
local effectType2SortingLayerID = {
    [EffectType.UI_COMBAT] = SortingLayer.NameToID("UI"),
}

---@class EffectManager
local EffectManager = class()

function EffectManager:Init()
    self.timerTable = TimerTable.new()
end

function EffectManager:SetEffectLayerAndParentByType(effectType, effectLayer, effectParent)
    if not self.effectType2Layer then
        self.effectType2Layer = {}
    end

    self.effectType2Layer[effectType] = effectLayer

    if not self.effectType2ParentNode then
        self.effectType2ParentNode = {}
    end

    self.effectType2ParentNode[effectType] = effectParent
end

function EffectManager:GetEffectNodeByType(effectType)
    if not effectType then
        return nil
    end

    local effectRoot = self.effectType2ParentNode[effectType]
    return effectRoot
end

function EffectManager:PlayEffect(effectPath, effectName, effectType, pos, duration)
    local tmpParent = self:GetEffectNodeByType(effectType)

    if IsNil(tmpParent) then
        logError("EffectManager:PlayEffect have not Parent! type -> " .. effectType)
        return
    end

    local tmpLayer = self.effectType2Layer[effectType]
    tmpLayer = tmpLayer or GameLayer.Layer_Default
    duration = duration or -1
    local tmpEffectID = 0
    local tmpSortingLayerID = effectType2SortingLayerID[effectType]

    if tmpSortingLayerID then
        if pos then
            tmpEffectID = csharp.EffectMgr:PlayUIEffect2(effectPath, effectName, duration, tmpParent, pos, tmpLayer, tmpSortingLayerID)
        else
            tmpEffectID = csharp.EffectMgr:PlayUIEffect1(effectPath, effectName, duration, tmpParent, tmpLayer, tmpSortingLayerID)
        end
    else
        if pos then
            tmpEffectID = csharp.EffectMgr:PlayEffect2(effectPath, effectName, duration, tmpParent, pos, tmpLayer)
        else
            tmpEffectID = csharp.EffectMgr:PlayEffect1(effectPath, effectName, duration, tmpParent, tmpLayer)
        end
    end

    return tmpEffectID
end

function EffectManager:PlayEffectWithParent(effectPath, effectName, parent, duration, anchoredPosition, localScale)
    duration = duration or -1
    local tmpEffectID = csharp.EffectMgr:PlayEffect1(effectPath, effectName, duration, parent)
    if tmpEffectID ~= nil then
        local trans = self:GetEffectTrans(tmpEffectID)
        if anchoredPosition ~= nil then
            trans.anchoredPosition = anchoredPosition
        end
        if localScale ~= nil then
            trans.localScale = localScale
        end
    end
    return tmpEffectID
end

function EffectManager:PlayUIEffect1(effectPath, effectName, duration, parent, layerID, sortingLayerID, order)
    local tmpEffectID = csharp.EffectMgr:PlayUIEffect1(effectPath, effectName, duration, parent, layerID, sortingLayerID, order)

    return tmpEffectID
end

function EffectManager:PlayUIEffect2(effectPath, effectName, duration, parent, pos, layerID, sortingLayerID, order)
    local tmpEffectID = csharp.EffectMgr:PlayUIEffect2(effectPath, effectName, duration, parent, pos, layerID, sortingLayerID, order)

    return tmpEffectID
end

function EffectManager:PlayEffectAllArg(effectPath, effectName, duration, parent, pos, rotate, layerID, sortLayerID, order, isAsync)
    local tmpEffectID = csharp.EffectMgr:PlayEffect(effectPath, effectName, duration, parent, pos, rotate, layerID, sortLayerID, order, isAsync)

    return tmpEffectID
end

function EffectManager:DestroyEffect(effectID)
    if not effectID then
        return
    end
    
    csharp.EffectMgr:DestroyEffect(effectID)
end

function EffectManager:ClearAll()
    csharp.EffectMgr:ClearAll()
end

function EffectManager:GetEffectTrans(effectID)
    local tmpEffectObj = csharp.EffectMgr:GetEffectObj(effectID)
    local tmpEffectTrans
    if tmpEffectObj then
        tmpEffectTrans = tmpEffectObj.EffectTrans
    end
    return tmpEffectTrans
end

function EffectManager:SetEffectPosition(effectID, pos, isWorldPos)
    if not pos then
        return
    end
    local tmpEffectObj = csharp.EffectMgr:GetEffectObj(effectID)
    if tmpEffectObj and not IsNil(tmpEffectObj.EffectTrans) then
        if isWorldPos then
            tmpEffectObj.EffectTrans.position = pos
        else
            tmpEffectObj.EffectTrans.localPosition = pos
        end
    end
end

function EffectManager:CacheEffect(name)
    local pool = csharp.ObjPoolMgr:GetPool(name)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, name)
        pool = csharp.ObjPoolMgr:CreatePool(name, 4, prefab)
    end
    local effect_go = csharp.ObjPoolMgr:Get(name)
    if pool ~= nil then
        csharp.ObjPoolMgr:Release(name, effect_go)
    else
        csharp.GameObject.Destroy(effect_go)
    end
end

function EffectManager:GetEffect(name, effect_id)
    local pool = csharp.ObjPoolMgr:GetPool(name)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, name)
        pool = csharp.ObjPoolMgr:CreatePool(name, 4, prefab)
    end

    local go = csharp.ObjPoolMgr:Get(name)
    CommonHelper.SetEffectQuality(go)
    if name == "e3d_christmas" then
        local ele = CommonHelper.GetUIElemBinder(go)
        if ele.spine then
            ele.spine:Initialize(true)
        end
    end

    if name == "e2d_Hupai_Pop_pipi_Fx" then
        local ele = CommonHelper.GetUIElemBinder(go)
        if ele.spine then
            ele.spine:Initialize(true)
        end
    end

    if name == "e3d_lizhi_pp" then
        local ele = CommonHelper.GetUIElemBinder(go)
        if ele then
            ele.liZhi_POP_FX:SetActive(false)
            ele.liZhi_PIPI_FX:SetActive(false)
        end
    end

    local cfg_item = effect_id and Configuration.effect_config[effect_id]
    if cfg_item and cfg_item.isPlaySpine == 1 then
        local ele = CommonHelper.GetUIElemBinder(go)
        if ele.spineList then
            for i=1, #ele.spineList do
                ele.spineList[i]:Initialize(true)
            end
        end
    end
    
    
    return go
end

function EffectManager:DestroyEffectByGo(effectGo, name)
    local pool = csharp.ObjPoolMgr:GetPool(name)
    if pool ~= nil then
        csharp.ObjPoolMgr:Release(name, effectGo)
    else
        csharp.GameObject.Destroy(effectGo)
    end
end

--麻将子宝牌刷光特效
local lightEffResName = "e3d_mjtile_light"
local lightEffStaticResName = "e3d_mjtile_static_light"
local first_light_animator
local first_light_animator_state_info
local light_anim_len
local first_light_t

local animator_type = typeof(csharp.Animator)
local get_component_func = UnityEngine.GameObject.GetComponent

--
function EffectManager:SyncMJLightAnimatorTime(lightGo)
    local animator = get_component_func(lightGo, animator_type)
    animator:Play("Mjlight_vfx_Anima")
    animator:Rebind()
    animator:Update(Time.time)
end

function EffectManager:GetMJLightGo()
    local pool = csharp.ObjPoolMgr:GetPool(lightEffResName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, lightEffResName)
        pool = csharp.ObjPoolMgr:CreatePool(lightEffResName, 16, prefab)
    end
    local lightGo = csharp.ObjPoolMgr:Get(lightEffResName)
    lightGo:SetActive(true)
    local animator = get_component_func(lightGo, animator_type)
    animator:Play("Mjlight_vfx_Anima")
    animator:Rebind()
    animator:Update(Time.time)
    return lightGo
end

function EffectManager:GetMjStaticLightGo()
    local pool = csharp.ObjPoolMgr:GetPool(lightEffStaticResName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, lightEffStaticResName)
        pool = csharp.ObjPoolMgr:CreatePool(lightEffStaticResName, 16, prefab)
    end
    local lightGo = csharp.ObjPoolMgr:Get(lightEffStaticResName)
    lightGo:SetActive(true)
    return lightGo
end

function EffectManager:DestroyMJLightGo(lightGo)
    local pool = csharp.ObjPoolMgr:GetPool(lightEffResName)
    if pool ~= nil then
        csharp.ObjPoolMgr:Release(lightEffResName, lightGo)
    else
        csharp.GameObject.Destroy(lightGo)
    end
end

function EffectManager:DestroyMJStaticLightGo(lightGo)
    local pool = csharp.ObjPoolMgr:GetPool(lightEffStaticResName)
    if pool ~= nil then
        csharp.ObjPoolMgr:Release(lightEffStaticResName, lightGo)
    else
        csharp.GameObject.Destroy(lightGo)
    end
end

function EffectManager:GetEffectConfig(id)
    if id == nil then
        return nil
    end
    local cfg_item = Configuration.effect_config[id]
    return cfg_item
end

function EffectManager:GetEffectTimeById(id)
    if id == nil then
        return 0
    end
    local cfg_item = Configuration.effect_config[id]
    return (cfg_item and cfg_item.time) and cfg_item.time or 0
end

function EffectManager:GetEffectAudioById(id)
    if id == nil then
        return 0
    end
    local cfg_item = Configuration.effect_config[id]
    return (cfg_item and cfg_item.audio) and cfg_item.audio or  "se_he_16001"
end

function EffectManager:GetLiZhiEffectHandAimTypeById(id)
    if id == nil then
        return 1
    end
    local cfg_item = Configuration.effect_config[id]
    return (cfg_item and cfg_item.aimtype ~= 0) and cfg_item.aimtype or 1
end

--飞牌立直（aimtype == 3）：特效挂在牌下随牌飞行播放，游戏内和预览共用
EffectManager.FeipaiLizhi = {
    aim_type = 3,
    anim_name = "outcard_lizhi_feipai",
    delay = 0.2,        --出牌动画开始后多久激活麻将子（激活后在起点不动）
    effect_delay = 0.2,   --麻将子激活后再过多久激活特效并开始飞行（特效挂在麻将子下随牌飞）
    len = 1.0,          --特效本身时长：第二段粒子startDelay 0.45s + 最长lifetime 0.5s ≈ 0.95s，播完立即删除
    local_scale = 0.8,  --与鸣牌特效同款大小位置
    local_pos_y = 0.018,
    --牌飞行：从手node位置(+偏移)沿桌面弧线飞到立直牌位置
    fly_time = 0.3,
    fly_ease = "OutQuad",              --csharp.Ease 枚举名
    fly_curve_power = 0.06,            --桌面上水平弧线的弯曲程度（世界坐标，弧线最远偏离直线的距离），负数弯向另一侧，0为直线
    fly_start_offset = {x = 0, y = 0, z = 0}, --起点偏移（世界坐标；y相对落点高度，起点默认与落点同高贴着桌面）
    fly_start_rot_y = 90,              --起点朝向：在立直牌（横放）朝向基础上绕世界Y轴旋转的角度，飞行中转回横放；方向反了改成-90
    fly_spin_extra = 360,              --飞行中额外多转的角度（与转回方向相同），0为不多转
    --手的固定坐标（本家视角，其他座位绕桌子中心按座位旋转）
    --男女猫手模型朝向/飞牌动画不同（猫手各座位rot比人手少90°），不能用zimo_pos差值换算，按手型分别配置
    hand_world_pos = {
        woman = {x = 0.01, y = 0, z = 0.04},
        man = {x = 0, y = 0, z = -0.05},
        cat = {x = -0.2, y = -0.0162499, z = 0.374},
    },
}

--飞牌立直手的固定坐标（本家视角）：按女手/男手/猫手取
function EffectManager:GetFeipaiHandWorldPos(hand_id, is_cat_hand)
    local pos_cfg = self.FeipaiLizhi.hand_world_pos
    if is_cat_hand then
        return pos_cfg.cat
    end
    local HandID = EnumDefine.HandID
    if hand_id == HandID.Man or hand_id == HandID.ManNew or hand_id == HandID.ManBlackGlove
            or hand_id == HandID.OV_ANZI or hand_id == HandID.KJkaisi then
        return pos_cfg.man
    end
    return pos_cfg.woman
end

function EffectManager:IsFeipaiLizhi(id)
    return self:GetLiZhiEffectHandAimTypeById(id) == self.FeipaiLizhi.aim_type
end

--把飞牌立直特效挂到牌下
function EffectManager:AttachFeipaiLizhiEffect(effectGo, cardTrans)
    local cfg = self.FeipaiLizhi
    local effTrans = effectGo.transform
    FunctionUtil.setParent(effTrans, cardTrans)
    effTrans.localScale = Vector3.New(cfg.local_scale, cfg.local_scale, cfg.local_scale)
    effTrans.localPosition = Vector3.New(0, cfg.local_pos_y, 0)
    effTrans.localRotation = Quaternion.identity
end

--飞牌立直：从 start_world_pos(+偏移) 沿桌面弧线飞到 end_pos，返回主位移 tween
--cardTrans 有父节点时 end_pos 为父节点local坐标；没有父节点时为世界坐标
--牌河等节点的local Y不一定朝上，统一在世界坐标下飞（世界Y朝上），起点高度与落点一致，贴着桌面飞
--调用前 cardTrans 的朝向需已设为立直牌最终朝向（横放），起点会再转 fly_start_rot_y（竖放），飞行中转回横放
function EffectManager:PlayFeipaiCardFly(cardTrans, start_world_pos, end_pos)
    local cfg = self.FeipaiLizhi
    local parent = cardTrans.parent
    local end_world_pos = parent and parent:TransformPoint(end_pos) or end_pos
    local offset = cfg.fly_start_offset
    cardTrans.position = Vector3.New(start_world_pos.x + offset.x, end_world_pos.y + offset.y, start_world_pos.z + offset.z)
    local ease = csharp.Ease[cfg.fly_ease] or csharp.Ease.Linear
    --牌激活后先在起点不动，effect_delay 后与特效同时开始飞行
    local fly_delay = cfg.effect_delay or 0

    --绕世界Y轴累加旋转：起点 = 终点再转 start_rot_y，飞行中转回 start_rot_y 并额外多转 fly_spin_extra，最终仍停在终点朝向
    local start_rot_y = cfg.fly_start_rot_y or 0
    local spin_extra = cfg.fly_spin_extra or 0
    if start_rot_y ~= 0 or spin_extra ~= 0 then
        local dir = start_rot_y >= 0 and 1 or -1
        local add_y = -(start_rot_y + dir * spin_extra)
        cardTrans.rotation = Quaternion.AngleAxis(start_rot_y, Vector3.up) * cardTrans.rotation
        cardTrans:DORotate(Vector3.New(0, add_y, 0), cfg.fly_time, csharp.RotateMode.WorldAxisAdd):SetEase(ease):SetDelay(fly_delay)
    end

    --桌面上的水平弧线：主位移 + 垂直于飞行方向的水平侧移（先偏出去再收回来），用可叠加tween合成
    local start_pos = cardTrans.position
    local move = Vector3.New(end_world_pos.x - start_pos.x, end_world_pos.y - start_pos.y, end_world_pos.z - start_pos.z)
    local tween = cardTrans:DOBlendableMoveBy(move, cfg.fly_time)
    tween:SetEase(ease):SetDelay(fly_delay)

    local curve_power = cfg.fly_curve_power or 0
    local horizontal_len = math.sqrt(move.x * move.x + move.z * move.z)
    if curve_power ~= 0 and horizontal_len > 0.0001 then
        --世界Y轴 叉乘 飞行方向，得到桌面内垂直于飞行方向的方向
        local side = Vector3.New(move.z / horizontal_len * curve_power, 0, -move.x / horizontal_len * curve_power)
        local half_t = cfg.fly_time * 0.5
        cardTrans:DOBlendableMoveBy(side, half_t):SetEase(csharp.Ease.OutQuad):SetDelay(fly_delay)
        cardTrans:DOBlendableMoveBy(Vector3.New(-side.x, 0, -side.z), half_t):SetEase(csharp.Ease.InQuad):SetDelay(fly_delay + half_t)
    end
    return tween
end

--飞牌立直出牌时间线（需在协程中调用，时间均相对出牌动画开始）：
--delay 激活麻将子（不动） -> delay+effect_delay 激活特效并开始飞行 -> 等到 sound_wait_t（之后由外层播出牌音效）
--要求 delay + effect_delay <= sound_wait_t
--返回：特效开始播放的时间
function EffectManager:RunFeipaiLizhiTimeline(sound_wait_t, on_card_show, on_effect_show)
    local cfg = self.FeipaiLizhi
    local effect_t = cfg.delay + cfg.effect_delay

    coroutine.wait(cfg.delay)
    on_card_show()
    coroutine.wait(cfg.effect_delay)
    on_effect_show()
    coroutine.wait(sound_wait_t - effect_t)

    return effect_t
end

function EffectManager:GetLiZhiEffectIsFixedAngle(id)
    if id == nil then
        return false
    end
    local cfg_item = Configuration.effect_config[id]
    return (cfg_item and cfg_item.isFixedAngle == 1) or false
end

return EffectManager
