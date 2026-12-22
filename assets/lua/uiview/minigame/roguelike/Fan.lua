--ins：扇子
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    self.atk_effect = "win_atk"
end
function M:Attack()
    local pos = self.player:GetPos()
    local bullet = self.bulletFactory:GetFanBullet()
    local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    bullet:SetScale(scale)
    bullet:SetPos(pos)
    bullet:Active()
end


return M