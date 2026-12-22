--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/14 18:32:27
    Comment: 乌龟队长子弹, 穿透功能的子弹， 穿透固定次数后，服务器推送爆炸
]]

local M = class()

local BulletCollider = BulletCollider
local Time = Time
local const = const
local RotateMode = csharp.RotateMode
local Ease = csharp.Ease
local cache_vec3 = Vector3.New(0, 0, 0)
local TimerTable = require "Common/TimerTable"

local bound = DeviceManager.GetScreenBound()
function M:ctor(obj, shotData, fish_net, victim, cb_fun, explosion_cb_fun)
    self.shotData = shotData
    self.fish_net = fish_net
    self.victim = victim
    self.direction = shotData.direction
    self.cb_fun = cb_fun
    self.explosion_cb_fun = explosion_cb_fun

    

    local config = Configuration.function_penetration[1]
    self.config = config
    -- 起始速度
    self.speed = self.config.base_speed
    -- 穿透间隔
    self.penetration = {
        enable = true,
        interval = self.config.penetration_interval,
        counter = 0
    }

    self.timerTable = TimerTable.new()

    self:Init(obj)
end

function M:Init(obj)
    self.gameObject = obj
    --self.gameObject.name = "tortoise"
    self.transform = obj.transform
    local bulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
    self.bulletCamera = bulletCtrl:GetBulletCamera()
    local tmpBulletRootTrans = bulletCtrl:GetBulletRootTrans()
    self.deepth = tmpBulletRootTrans.transform.position.z

    self.shotData.emission.z = self.deepth
    self.transform.position = self.shotData.emission

    self.transform.localScale = Vector3(1, 1, 1)
    self.transform.localEulerAngles = Vector3(0, 0, 0)

    self.transform.rotation = Quaternion.FromToRotation(Vector3.up, self.shotData.direction)

    local euler = self.transform.localEulerAngles
    self.transform.localEulerAngles = Vector3(0, 0, euler.z)

    self.effect = {
        fly = self.transform:Find("effect_gui_guike"),
        warning = self.transform:Find("effetc_gui_yubaozha")
    }

    self.effect.fly.gameObject:SetActive(true)

    self:SetRotate()
    local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
    self.bulletCamera = tmpBulletCtrl:GetBulletCamera()

    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    self.bulletCollider = self.transform:Find("Collider"):GetComponent(typeof(BulletCollider))
    self.bulletCollider:SetCameras(self.bulletCamera, tmpFishCtrl:GetFish3DCamera())
    self.bulletCollider.EnableCollide = true

    self.bulletCollider:AttachColliderListener(function(fishTagID)
         -- 等待爆炸，不在碰撞鱼
         if self.wait_explosion then
            return
        end

        -- 是自己发射的子弹才会通知服务器打中鱼
        if self.shotData.owner then
            self:ReqHitFish(fishTagID)
        end

        -- 播放子弹撞击动画
        self:PlayHitEffect()

        -- 播放鱼被打中的效果，通知鱼被打到
        --local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
        tmpFishCtrl:HitFish(fishTagID, self.shotData.owner)
        
    end, true)

end

function M:Update()
    -- 时间间隔
    if not self.penetration.enable then
        if self.penetration.counter < self.penetration.interval then
            self.penetration.counter = self.penetration.counter + Time.deltaTime
        else
            self.penetration.enable = true
            self.penetration.counter = 0
        end
    end

    local pos = self.transform.position + self.shotData.direction * self.speed * Time.deltaTime
    cache_vec3:Set(pos.x, pos.y, self.deepth)
    self.transform.position = cache_vec3
    self:CalculateDirection()
end

-- 撞击特效
function M:PlayHitEffect()
    local tmpEffectMgr = GameModules.EffectMgr
    local tmpEffectID = tmpEffectMgr:PlayEffect(EResType.Effect, "effect_gui_zhuangji", EffectType.Bullet_Normal_2D, nil, 1)
    tmpEffectMgr:SetEffectPosition(tmpEffectID, self.transform.position, true)
end

-- 击中鱼
function M:ReqHitFish(fishTagID)
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local fishBehaviour = tmpFishCtrl:GetFishBehaviour(fishTagID)
    local cfgid = tmpFishCtrl:GetFishID(fishTagID)
    local fish_cfg = Configuration.fish[cfgid]

    if fishBehaviour ~= nil then
        fishBehaviour:PlayHit(self.shotData.owner)
    end
    log("HitFish = %s, enable:%s,count:%s", fishTagID, self.penetration.enable, self.penetration.counter)
    -- 屏蔽type ~= 1的鱼
    if fish_cfg.type ~= 1 then
        return
    end

    -- 根据配置表的穿透间隔发射
    if self.penetration.enable then
        self.penetration.enable = false
        local msg = {
            net_type = const.fish_net_type.spec,
            net_id = self.victim.net_id,
            factor = self.fish_net.factor,
            fishes = {
                {
                    id = cfgid,
                    tag_id = fishTagID,
                    score = 0
                }
            },
            func_id = self.victim.func_id,
            count = 1
        }
        log("tortoisebullet hit fish = %s", TableUtil.ToString(msg))
        GameModules.ModelMgr:GetModel(EModelType.GameTable):ReqFishNet(msg)
    end
end

-- 计算子弹前进的方向
function M:CalculateDirection()
    local bulletScreenPos = self.bulletCamera:WorldToScreenPoint(self.transform.position)
    local x = bulletScreenPos.x
    local y = bulletScreenPos.y

    if x <= bound.left or x >= bound.right or y <= bound.bottom or y >= bound.top then
        local hasChange = false
        local newDir = self.direction
        -- 计算新的方向
        if x <= bound.left then
            newDir = Vector3.Reflect(self.shotData.direction, Vector3.left)
            x = bound.left
            hasChange = true
        elseif y <= bound.bottom then
            newDir = Vector3.Reflect(self.shotData.direction, Vector3.down)
            y = bound.bottom
            hasChange = true
        elseif x >= bound.right then
            newDir = Vector3.Reflect(self.shotData.direction, Vector3.right)
            x = bound.right
            hasChange = true
        elseif y >= bound.top then
            newDir = Vector3.Reflect(self.shotData.direction, Vector3.up)
            y = bound.top
            hasChange = true
        end

        -- 改变方向，震屏
        if hasChange then
            Event.Brocast(InternalEvt.CMD_SHAKE_CAMERA, 1, 1)
        end

        SoundManager.Play("gdz_02hit", SoundType.Fish, false, false)

        -- 重置位置，防止操作边界异常
        local resetPosition = self.bulletCamera:ScreenToWorldPoint(Vector3(x, y, 0))
        resetPosition = Vector3(resetPosition.x, resetPosition.y, self.deepth)
        self.transform.position = resetPosition

        self.shotData.direction = newDir
        self.transform.rotation = Quaternion.FromToRotation(Vector3.up, self.shotData.direction)

        local euler = self.transform.localEulerAngles
        self.transform.localEulerAngles = Vector3(0, 0, euler.z)
    end
end

--设置旋转
function M:SetRotate()
    local body = self.transform:Find("body")

    local rottime = self.config.shock_rotation
    if self.wait_explosion then
        rottime = self.config.base_rotation
        if self.tweenRotate then
            self.tweenRotate:Kill(true)
            self.tweenRotate = nil
        end

        body.transform:DOLocalRotate(Vector3(0, 0, -360), rottime, RotateMode.FastBeyond360):SetLoops(-1):SetEase(
            Ease.Linear
        )
    else
        self.tweenRotate =
            body.transform:DOLocalRotate(Vector3(0, 0, -360), rottime, RotateMode.FastBeyond360):SetLoops(-1):SetEase(
            Ease.Linear
        )
    end
end

--[[
    即将爆炸, 服务器发送
    func_penetration_conn 55 {          # 穿透弹衔接
    request {
        uid 0 : string              # 玩家ID
        func_id 1 : integer         # 穿透功能衔接的功能id
        net_id 2 : integer          # 穿透功能衔接的net_id
        fishid 3 : integer          # 鱼id
        fish_tag_id 4 : integer     # 标识唯一一条鱼的id
    }
}
]]
function M:WatiExplode(data)
    self.wait_explosion = true
    self.speed = self.config.decay_speed
    if not IsNil(self.effect.fly) then
        self.effect.fly.gameObject:SetActive(false)
    end
    if not IsNil(self.effect.warning) then
        self.effect.warning.gameObject:SetActive(true)
    end

    self:SetRotate()

    local decaytime = self.config.decay_time
    self.timerTable:Append(
        function()
            self:DestroyBullet()

            if self.explosion_cb_fun ~= nil then
                self.explosion_cb_fun(self)
                self.explosion_cb_fun = nil
            end

            local pos = self.transform.position
            self.effect_id_baozha = GameModules.EffectMgr:PlayEffect(EResType.Effect, "effect_gui_baozha", EffectType.Bullet_Normal_2D)
            local explode_trans = GameModules.EffectMgr:GetEffectTrans(self.effect_id_baozha)
            explode_trans.position = pos

            SoundManager.Play("gdz_03boom", SoundType.Fish, false)

            Event.Brocast(InternalEvt.CMD_SHAKE_CAMERA, 3, 1)

            --4s后销毁爆炸特效
            self.timerTable:Append(function()
                if self.effect_id_baozha ~= nil then
                    GameModules.EffectMgr:DestroyEffect(self.effect_id_baozha)
                    self.effect_id_baozha = nil
                end
                --整个生命周期结束
                self:OnFinish()
            end, 4)

            if self.shotData.owner then
                -- 2s 后发送爆炸网
                self.timerTable:Append(function()
                    local msg = 
                    {
                        net_type = const.fish_net_type.spec,
                        net_id = data.net_id,
                        factor = self.fish_net.factor,
                        fishes = {},
                        func_id = data.func_id,
                        count = 1
                    }

                    local scripts = GameModules.ModelMgr:GetModel(EModelType.Func):GetExplodeFishes()
                    for i, v in ipairs(scripts) do
                        local fishData = {
                            id = v:GetFishConfig().id,
                            tag_id = v:GetFishTagID(),
                            score = 0
                        }

                        table.insert(msg.fishes, fishData)
                    end

                    log("tortoise explode request = %s", TableUtil.ToString(msg))
                    GameModules.ModelMgr:GetModel(EModelType.GameTable):ReqFishNet(msg)
                end, 2)
                
            end

        end,
        decaytime
    )
end


-- 销毁子弹
function M:DestroyBullet()
    -- log("tortoise finished")
    self.is_destroy_bullet = true
    destroy(self.gameObject)
end

--
function M:OnFinish()
    if  self.cb_fun ~= nil then
        self.cb_fun()
        self.cb_fun = nil
    end

    self:Release()
end

-- 销毁子弹
function M:Release()
    -- log("tortoise destroy view")
    if not self.is_destroy_bullet then
        self:DestroyBullet()
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.effect_id_baozha ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.effect_id_baozha)
        self.effect_id_baozha = nil
    end
end

return M

