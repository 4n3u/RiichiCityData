--ins：烟花子弹
local Bullet      = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.keep_time      = 1.04
    self.borth_time     = 0
    self.heart_cd       = 0.2
    self.cur_heart_time = 0
    self.poly           = elemsBinder.poly
end


function M:Fly()
    
    self.borth_time = self.borth_time + Time.deltaTime
    if self.borth_time >= self.keep_time then
        self:Recycle()
        return
    end

    self.cur_heart_time = self.cur_heart_time + Time.deltaTime
    if self.cur_heart_time >= self.heart_cd then
        --判断是否命中敌人
        local monsters = self.monsterMgr:GetMonsterInPolygons({self.poly}) 
        for k,m  in pairs(monsters or {}) do
            local can_hit = m:CheckCanHit(self.arm_type,self.heart_delay)
            if can_hit then
                m:Hit(self.arm_type)
            end
        end
        self.cur_heart_time = 0
    end
end


return M