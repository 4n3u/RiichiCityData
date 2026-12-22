--ins：破魔矢子弹
local Bullet     = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)


function M:Init()
    self.super.Init(self)
    self.move_dir =  Vector3.New(0,0,0)
    self.borth_time = 0
    self.pepel_dis = 0.5
end

function M:SetShootDir(dir)
    self.move_dir = dir
end


function M:SetRotate(rotate)
    self.transform.rotation = rotate
end

function M:Fly()

    self.borth_time = self.borth_time + Time.deltaTime
    if self.borth_time >= self.keep_time then
        self:Recycle()
        return
    end

    local next_pos = self.move_dir * self.speed * Time.deltaTime
    local new_pos = self.transform.position + next_pos
    self.transform.position = new_pos
    --判断是否命中敌人
    local monsters = self.monsterMgr:GetMonsterByPos(new_pos,0)
    for k,m in pairs(monsters or {}) do
        local can_hit = m:CheckCanHit(self.arm_type,self.heart_delay)
        if can_hit then 
            if self.penetrate == -1 then
                m:Hit(self.arm_type)
            else
                if self.penetrate >= 0 then
                    m:Hit(self.arm_type)
                    self.penetrate = self.penetrate - 1
                    if self.penetrate <= -1 then
                        self:Recycle()
                        break
                    end
                end
            end
        end
    end
end

return M