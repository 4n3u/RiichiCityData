--ins：勾玉
local ArmBase      = require "UIView/MiniGame/RogueLike/ArmBase"
local M            = class(ArmBase)
local cache_vec3   = Vector3.New(0, 0, 0)


function M:Attack() 
    local pos = self.player:GetPos()
    local pos_list = self.monsterMgr:GetMonsterGatherPos(self.bullet_count,0.5)
    for k, pos in pairs(pos_list or {}) do
        local bullet = self.bulletFactory:CreateMagatamaBullet()
        local rotate = RogueLikeHelper.GetRandomRotate(k)
        bullet:SetRotate(rotate)
        bullet:SetPos(pos)
        bullet:Active()
    end
end

return M