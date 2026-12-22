--ins：彩球子弹
local Bullet      = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)


function M:Init()
    self.super.Init(self)
    self.left_rebound = 2
    self.keep_time = self.arm.keep_time
    self.borth_time = 0
    self.follow_monster = nil
    self.pepel_dis = 0.5
end

function M:FollowMonster(monster)
    self.follow_monster = monster
end

function M:Fly()
    --自动索敌
    self.borth_time = self.borth_time + Time.deltaTime
    if self.borth_time >= self.keep_time then
        self:Recycle()
        return
    end
    
    if self.follow_monster and (not self.follow_monster:GetIsDie()) then
        local monster_pos = self.follow_monster:GetPos()
        local orgin_pos = self.transform.position
        local direction = (monster_pos - orgin_pos).normalized
        local new_pos  = orgin_pos + (direction * self.speed * Time.deltaTime)
        self.transform.position = new_pos
        local dis = Vector3.Distance(new_pos,monster_pos)
        if dis <= 0.1 then
            --伤害
            local next_monster = self.follow_monster:GetNearMonster()
            self.follow_monster:Hit(self.arm_type)
            self.left_rebound = self.left_rebound - 1
            if self.left_rebound <= 0 then
                self:Destroy()
            else
                --寻找下一个怪
                if next_monster then
                    self.follow_monster = next_monster
                else
                    --没有，销毁
                    self:Destroy()
                end
            end
        end
    else
        --追踪的怪物死了
        --寻找新的怪
        local monster = self.monsterMgr:GetNearPlayerMonster()
        if monster and monster:GetIsDie() == false then
            self.follow_monster = monster
        end
    end
end

return M