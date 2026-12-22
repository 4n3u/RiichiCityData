--ins：破魔矢
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)


function M:Attack()
    --获取玩家移动方向
    local is_hor = self.player:GetMoveDirIsHor()
    local pos_list = self:GetVerticlePos(is_hor,self.bullet_count)
    for i = 1,self.bullet_count do
        local pos = pos_list[i]
        local move_dir = self.player:GetMoveDir()
        local bullet = self.bulletFactory:CreateDemonBullet()
        local angle = RogueLikeHelper.GetAngleByDir(move_dir)
        local rotate = Quaternion.Euler(0, 0, angle)
        bullet:SetShootDir(move_dir)
        bullet:SetPos(pos)
        bullet:SetRotate(rotate)
        bullet:Active()
    end
end

--获取分布
function M:GetVerticlePos(is_hor,count)
    local pos_list = {}
    local origin_pos = self.player:GetPos()
    if is_hor then
        local offset_y = 0.2
        local dey = (offset_y * count) / 2
        for i  = 1, count do
            local new_pos = origin_pos + Vector3.New(0,offset_y * i,0)
            new_pos.y = new_pos.y - dey
            table.insert(pos_list,new_pos)
        end    
    else
        local offset_x = 0.2
        local dex = (offset_x * count) / 2
        for i  = 1, count do
            local new_pos = origin_pos + Vector3.New(offset_x * i,0,0)
            new_pos.x = new_pos.x - dex
            table.insert(pos_list,new_pos)
        end    
    end
    return pos_list
end

return M