--ins：灯笼
local ArmBase      = require "UIView/MiniGame/RogueLike/ArmBase"
local M            = class(ArmBase)
local cache_vec3   = Vector3.New(0, 0, 0)


function M:Attack()
   local player_pos = self.player:GetPos()
   for i = 1,self.bullet_count do
        local gen_pos = nil
        for x = 1,10 do
            local pos = RogueLikeHelper.GetRandomPosInCircle(i)
            pos = pos * 3 + player_pos
            gen_pos = pos 
            local is_in_map = self.gameMap:CheckInMap(pos)
            if is_in_map then
                break
            end
        end
        if gen_pos then
            local bullet = self.bulletFactory:GetLanternBullet()
            local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
            bullet:SetScale(scale)
            bullet:SetPos(gen_pos)
            bullet:Active()
        end
   end
end

function M:Destroy()
    self.super.Destroy(self)
end

return M