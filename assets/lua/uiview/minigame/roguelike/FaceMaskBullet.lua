--ins：面具
local Bullet      = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.move_dir   = Vector3.New(0,0,0)
    self.keep_time  = 2
    self.borth_time = 0
    self.poly = elemsBinder.poly
end

function M:SetShootDir(dir)
    self.move_dir = dir
end

function M:Fly()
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