--ins：法杖
local ArmBase      = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    self.atk_effect = "light_atk"
end

function M:Attack()

    local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    local gen_pos_list = self.monsterMgr:GetMonsterGatherPos(self.bullet_count,self.atk_range)
    for k,pos in pairs(gen_pos_list or {}) do
        local bullet = self.bulletFactory:GetStaffBullet()
        pos.y = pos.y - 1
        bullet:SetPos(pos)
        bullet:SetScale(scale)
        bullet:Active()
    end
end

return M