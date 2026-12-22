--ins：彩球
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)


function M:OnLevelUp()
    self:RefreshPro()
end

function M:Attack()
    for i = 1,self.bullet_count do
        local _,monsters = self.monsterMgr:GetNearPlayerMonster()
        if monsters then
            local bullet = self.bulletFactory:CreateColoredBallBullet()
            local monster = monsters[i]
            if monster == nil then
                monster = _
            end
            local pos = self:GetPos()
            bullet:SetPos(pos)
            bullet:FollowMonster(monster)
            bullet:Active()
        end
    end
end

return M