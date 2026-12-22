--ins：回旋镖
local Bullet      = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    local elemsBinder = self.elemsBinder
    self.move_dir   = Vector3.New(0,0,0)
    self.borth_time = 0
    self.rotate_speed = 100
end

function M:SetShootDir(dir)
    self.move_dir = dir
end

function M:Fly()

    self.borth_time = self.borth_time + Time.deltaTime
    if self.borth_time >= self.keep_time then
        self:Recycle()
        return
    end

    --不断旋转
    self.transform:Rotate(Vector3.New(0,0,1) * self.rotate_speed * Time.deltaTime)

    local next_pos = self.move_dir * self.speed * Time.deltaTime
    local new_pos = self.transform.position + next_pos
    self.transform.position = new_pos
    -- --判断是否命中敌人
    local monsters = self.monsterMgr:GetMonsterByPos(new_pos,0.2)
    for k,m in pairs(monsters or {}) do
        local can_hit = m:CheckCanHit(self.arm_type,self.heart_delay)
        if can_hit then
            m:Hit(self.arm_type)
            self.rebound = self.rebound - 1
            if self.rebound <= 0 then
                self:Recycle()
            else
                --否则反弹
                self.move_dir = - self.move_dir
            end
        else
            self.rebound = self.rebound - 1
            if self.rebound <= 0 then
                self:Recycle()
            else
                --否则反弹
                self.move_dir = - self.move_dir
            end
        end
    end   
end


return M