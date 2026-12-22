--ins：燈籠子彈
local Bullet      = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    local elemsBinder = self.elemsBinder
    self.keep_time  = self.arm.keep_time
    self.borth_time = 0
    self.poly       = elemsBinder.poly
end

function M:Fly()
    self.borth_time = self.borth_time + Time.deltaTime
    if self.borth_time >= self.keep_time then
        self:Recycle()
        return
    end
    --判断是否命中敌人
    local monster_list = self.monsterMgr:GetMonsterInPolygons({self.poly})
    for k,m in pairs(monster_list or {}) do
        local can_hit = m:CheckCanHit(self.arm_type,self.heart_delay)
        if can_hit then
            m:Hit(self.arm_type)
        end
    end
end


return M