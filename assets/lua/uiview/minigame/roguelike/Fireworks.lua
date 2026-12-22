--ins：烟花
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)


function M:Attack()
    local pos_list = self.monsterMgr:GetMonsterGatherPos(self.bullet_count,1)
    for k,pos in pairs(pos_list or {}) do
        local bullet = self.bulletFactory:GetFireWorkBullet()
        local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
        bullet:SetScale(scale)
        bullet:SetPos(pos)
        bullet:Active()
    end
end

return M