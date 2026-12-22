--ins：玉枝
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Attack()
    --玉枝
    local monster = self.monsterMgr:GetNearPlayerMonster()
    if monster then
        local m_pos = monster:GetPos()
        local o_pos = self:GetPos()  
        local dir = RogueLikeHelper.GetDir(m_pos,o_pos)
        local dirs = RogueLikeHelper.GetRangeDir(dir,self.bullet_count,8)
        for i = 1,self.bullet_count do
            local bullet = self.bulletFactory:CreateYuZhiBullet()
            local dir = dirs[i]     
            bullet:SetShootDir(dir)
            bullet:SetPos(o_pos)
            bullet:Active()       
        end
    end
end

return M