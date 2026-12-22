--ins：回旋镖
local ArmBase      = require "UIView/MiniGame/RogueLike/ArmBase"
local M            = class(ArmBase)
local cache_vec3   = Vector3.New(0, 0, 0)


function M:Attack()
    
    local monster = self.monsterMgr:GetNearPlayerMonster()
    if monster == nil then
        return
    end
    local player_pos = self.player:GetPos()
    local monster_pos = monster:GetPos()
    local dir = RogueLikeHelper.GetDir(monster_pos,player_pos)
    local shoot_cfgs = {}
    local move_dir = dir
    if self.level == 1 then
        shoot_cfgs = {
            {
                dir = move_dir,
                count = 1
            }
        }
    end

    if self.level == 2 or self.level == 3 then
        shoot_cfgs = {

            {
                dir = move_dir,
                count = 1
            },
            {
                dir = - move_dir,
                count = 1,
            }
        }
    end

    if self.level == 4 or self.level == 5 then
        local new_dir = RogueLikeHelper.GetNewDirByAngle(move_dir,90)
        shoot_cfgs = {
            {
                dir = move_dir,
                count = 1,
            },
            {
                dir = - move_dir,
                count = 1,
            },
            {
                dir = new_dir,
                count = 1,
            }
        }
    end

    if self.level == 6 then
        local new_dir = RogueLikeHelper.GetNewDirByAngle(move_dir,60)
        local new_dir2 = RogueLikeHelper.GetNewDirByAngle(move_dir,120)
        local new_dir3 = RogueLikeHelper.GetNewDirByAngle(move_dir,-60)
        local new_dir4 = RogueLikeHelper.GetNewDirByAngle(move_dir,-120)
        shoot_cfgs = {
            {
                dir = move_dir,
                count = 1,
            },
            {
                dir = - move_dir,
                count = 1,
            },
            {
                dir = new_dir,
                count = 1,
            },
            {
                dir = new_dir2,
                count = 1,
            },
            {
                dir = new_dir3,
                count = 1,
            },
            {
                dir = new_dir4,
                count = 1,
            }
        }
    end

    for k,item in pairs(shoot_cfgs or {}) do
        local bullet = self.bulletFactory:CreateBoomerangBullet()
        local pos = self:GetPos()
        bullet:Init()
        bullet:SetPos(pos)
        bullet:SetShootDir(item.dir)
        bullet:Active()
    end
end

return M