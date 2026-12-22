
local BulletCollider = BulletCollider
local Time = UnityEngine.Time
local Random = UnityEngine.Random
local IsNil = IsNil
local bullet_config = Configuration.bullet
local cache_vec3 = Vector3.New(0, 0, 0)
local GameModules = GameModules
-- 边界
local bound = DeviceManager.GetScreenBound()
-- 默认子弹速度;
local default_speed = 3
local BulletNormal = class()

local EBulletState = {
    Normal = 1, -- 正常
    Trace = 2, -- 追踪
}

function BulletNormal:Init(data)
    local tmpBulletCfgItem = bullet_config[data.bulletID]
    self.bulletGo = self:Load(tmpBulletCfgItem.resName)

    if not self.bulletGo then
        return false
    end

    self.data = data
    self.speed = default_speed
    self.bulletCfg = tmpBulletCfgItem
    self.bulletGo:SetActive(true)
    local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
    self.bulletCamera = tmpBulletCtrl:GetBulletCamera()
    local tmpBulletRootTrans = tmpBulletCtrl:GetBulletRootTrans()
    self.deepth = tmpBulletRootTrans.transform.position.z

    local tmpBulletTrans = self.bulletGo.transform
    self.bulletTrans = tmpBulletTrans
    tmpBulletTrans:SetParent(tmpBulletRootTrans.transform)
    tmpBulletTrans.position = self.data.emission
    tmpBulletTrans.localScale = cache_vec3:Set(1, 1, 1)
    tmpBulletTrans.rotation = Quaternion.FromToRotation(Vector3.up, self.data.direction)
    local euler = tmpBulletTrans.localEulerAngles
    tmpBulletTrans.localEulerAngles = cache_vec3:Set(0, 0, euler.z)

    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    self.bulletCollider = tmpBulletTrans:Find("collider"):GetComponent(typeof(BulletCollider))
    self.bulletCollider:SetCameras(self.bulletCamera, tmpFishCtrl:GetFish3DCamera())
    self:InitCollidedHandle()

    if self.data.lock_fish_id and tmpFishCtrl:IsFishExist(self.data.lock_fish_id) then
        self:ChangeState(EBulletState.Trace)
    else
        self:ChangeState(EBulletState.Normal)
    end

    return true
end

function BulletNormal:Update()
    self:UpdateMove()

    if self.currState == EBulletState.Trace then
        self:UpdateTrace()
    end
end

function BulletNormal:Release()
    local tmpPool = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet):GetBulletPool(self.bulletCfg.resName)

    if tmpPool then
        if not IsNil(self.bulletGo) then
            self.bulletGo:SetActive(false)
            tmpPool:Despawn(self.bulletGo.transform)
        end
    else
        destroy(self.bulletGo)
    end
end

--region get/set
function BulletNormal:GetIsSelf()
    return self.data.owner
end

function BulletNormal:GetBulletID()
    return self.data.bulletID
end
--endregion

function BulletNormal:Load(resname)
    local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
    local tmpBulletPool = tmpBulletCtrl:GetBulletPool(resname, true)
    local tmpBulletGo = nil

    if tmpBulletPool then
        local tmpBulletTrans = tmpBulletPool:Spawn(resname)

        if tmpBulletTrans then
            tmpBulletGo = tmpBulletTrans.gameObject
        end
    end

    return tmpBulletGo
end

function BulletNormal:Destroy()
    local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
    tmpBulletCtrl:DestroyBullet(self.data.id)
end

function BulletNormal:ChangeState(state)
    if self.currState == state then
        return
    end

    self.currState = state

    if state == EBulletState.Normal then
        self.bulletCollider.EnableCollide = true
    elseif state == EBulletState.Trace then
        self.bulletCollider.EnableCollide = false
    end
end

function BulletNormal:InitCollidedHandle()
    self.bulletCollider:AttachColliderListener(function(fishTagID)
        self:HitFish(fishTagID)
    end)
end

function BulletNormal:UpdateMove()
    local tmpBulletTrans = self.bulletTrans

    if IsNil(tmpBulletTrans) then
        return
    end

    local pos = tmpBulletTrans.position + self.data.direction * self.speed * Time.deltaTime
    tmpBulletTrans.position = cache_vec3:Set(pos.x, pos.y, self.deepth)

    if self.currState == EBulletState.Normal then
        self:CalculateDirection()
    end
end

function BulletNormal:UpdateTrace()
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)

    --如果有锁定鱼
    if tmpFishCtrl:IsFishExist(self.data.lock_fish_id) then
        --如果距离到了
        if self:CalculateBool() then
            self:HitFish(tonumber(self.data.lock_fish_id))
        else
            --判断子弹已经超过屏幕，直接爆，并且直接当打中了鱼
            local bulletScreenPos = self.bulletCamera:WorldToScreenPoint(self.bulletTrans.position)
            local x = bulletScreenPos.x
            local y = bulletScreenPos.y

            if x <= bound.left or x >= bound.right or y <= bound.bottom or y >= bound.top then
                self:HitFish(tonumber(self.data.lock_fish_id), true)
            end
        end
    else
        --由于某些异常， 或者鱼游出了屏幕 导致鱼已经不存在了 把子弹碰撞加回来
        self:ChangeState(EBulletState.Normal)
    end
end

-- 计算子弹前进的方向
function BulletNormal:CalculateDirection()
    local tmpBulletTrans = self.bulletTrans
    local bulletScreenPos = self.bulletCamera:WorldToScreenPoint(tmpBulletTrans.position)
    local x = bulletScreenPos.x
    local y = bulletScreenPos.y

    if x <= bound.left or x >= bound.right or y <= bound.bottom or y >= bound.top then
        local newDir = self.direction
        -- 计算新的方向
        if x <= bound.left then
            newDir = Vector3.Reflect(self.data.direction, Vector3.left)
            x = bound.left
        elseif y <= bound.bottom then
            newDir = Vector3.Reflect(self.data.direction, Vector3.down)
            y = bound.bottom
        elseif x >= bound.right then
            newDir = Vector3.Reflect(self.data.direction, Vector3.right)
            x = bound.right
        elseif y >= bound.top then
            newDir = Vector3.Reflect(self.data.direction, Vector3.up)
            y = bound.top
        end

        -- 重置位置，防止操作边界异常
        local resetPosition = self.bulletCamera:ScreenToWorldPoint(cache_vec3:Set(x, y, 0))
        cache_vec3:Set(resetPosition.x, resetPosition.y, self.deepth)
        tmpBulletTrans.position = cache_vec3
        self.data.direction = newDir
        tmpBulletTrans.rotation = Quaternion.FromToRotation(Vector3.up, self.data.direction)
        local euler = tmpBulletTrans.localEulerAngles
        tmpBulletTrans.localEulerAngles = cache_vec3:Set(0, 0, euler.z)
    end
end

--bool
function BulletNormal:CalculateBool()
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    -- 如果fishobj不存在，返回false
    local tmpFishBehaviour = tmpFishCtrl:GetFishBehaviour(self.data.lock_fish_id)
    
    if not tmpFishBehaviour then
        return false
    end

    local tmpFishPosition = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):Pos3DTo2D(tmpFishBehaviour:GetRealPosition())
    local tmpBulletTrans = self.bulletTrans

    if self.data.seat and self.data.seat > 2 then
        if math.abs(self.data.direction.x) < 0.9 then
            return tmpBulletTrans.position.y <= tmpFishPosition.y + 0.01
        else
            return math.abs(tmpBulletTrans.position.x - tmpFishPosition.x) < 0.1
        end
    else
        if math.abs(self.data.direction.x) < 0.9 then
            return tmpBulletTrans.position.y >= tmpFishPosition.y - 0.01
        else
            return math.abs(tmpBulletTrans.position.x - tmpFishPosition.x) < 0.1
        end
    end
end

function BulletNormal:HitFish(fishTagID, ignoreShotEffect)
    -- 是自己发射的子弹才会通知服务器打中鱼
    if self.data.owner then
        local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
        tmpBulletCtrl:ReqBulletHitFish(fishTagID, self.data.factor, self.data.func_id)
    end

    -- 播放爆炸动画
    if not ignoreShotEffect and self.bulletCfg.ShotEffect > 0 then
        local tmpEffectName = self.bulletCfg.hitFxName
        local tmpEffectMgr = GameModules.EffectMgr
        local tmpEffectID = tmpEffectMgr:PlayEffect(EResType.Effect, tmpEffectName, EffectType.Bullet_Normal_2D, nil, 0.5)
        tmpEffectMgr:SetEffectPosition(tmpEffectID, self.bulletTrans.position, true)
    end

    -- 播放鱼被打中的效果，通知鱼被打到
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    tmpFishCtrl:HitFish(fishTagID, self.data.owner)
    self:Destroy()
end

return BulletNormal