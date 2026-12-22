--ins：符咒子彈
local Bullet      = require "UIView/MiniGame/RogueLike/Bullet"
local M          = class(Bullet)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.keep_time  = 2
    self.borth_time = 0
    self.poly       = elemsBinder.poly
    self.atk_range  = 2
end

function M:Fly()
    self.borth_time = self.borth_time + Time.deltaTime
    if self.borth_time >= self.keep_time then
        self.elemsBinder.go:SetActive(false)
        self:Recycle()
        return
    end
    --判断是否命中敌人
    local orgin_pos = self:GetPos()
    local monster_list = self.monsterMgr:GetRadiusMonsters(orgin_pos,self.atk_range)
    for k,m in pairs(monster_list or {}) do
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



return M