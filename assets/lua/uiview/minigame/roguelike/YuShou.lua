--ins：御守
local ArmBase      = require "UIView/MiniGame/RogueLike/ArmBase"
local M            = class(ArmBase)
local cache_vec3   = Vector3.New(0, 0, 0)


function M:Attack()


    if self.level == 6 then
        local monster = self.monsterMgr:GetNearPlayerMonster()
        if monster then
            local player_pos = self.player:GetPos()
            local monster_pos = monster:GetPos()
            local dir = RogueLikeHelper.GetDir(monster_pos,player_pos)
            local dirs = RogueLikeHelper.GetRangeDirMiddle(dir,self.bullet_count / 2,20)

            for i = 1,self.bullet_count / 2 do
                local v = dirs[i]
                local bullet = self.bulletFactory:CreateYuShouBullet()
                local pos = self:GetPos()
                bullet:SetPos(pos)
                bullet:SetShootDir(v)
                bullet:Active()
            end

            local dir2 = -dir
            local dirs2 = RogueLikeHelper.GetRangeDirMiddle(dir2,self.bullet_count / 2,20)
            for i = 1,self.bullet_count / 2 do
                local v = dirs2[i]
                local bullet = self.bulletFactory:CreateYuShouBullet()
                local pos = self:GetPos()
                bullet:SetPos(pos)
                bullet:SetShootDir(v)
                bullet:Active()
            end
        end
    else
        local monster = self.monsterMgr:GetNearPlayerMonster()
        if monster then
            local player_pos = self.player:GetPos()
            local monster_pos = monster:GetPos()
            local dir = RogueLikeHelper.GetDir(monster_pos,player_pos)
            local dirs = RogueLikeHelper.GetRangeDirMiddle(dir,self.bullet_count,20)
            for i = 1,self.bullet_count do
                local v = dirs[i]
                local bullet = self.bulletFactory:CreateYuShouBullet()
                local pos = self:GetPos()
                bullet:SetPos(pos)
                bullet:SetShootDir(v)
                bullet:Active()
            end
        end
    end
end

return M