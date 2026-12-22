--ins：左轮手枪
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    self.is_auto = true --自动索敌
    self.one_dir_count = 4
end

function M:OnLevelUp()
    self:RefreshPro()

    if self.level == 2 or self.level == 3 then
        self.one_dir_count  = self.bullet_count / 2
    end

    if  self.level == 4 then
        self.one_dir_count  = self.bullet_count / 3
    end

    if self.level == 5 then
        self.one_dir_count  = self.bullet_count / 4
    end

    if self.level == 6 then
        self.one_dir_count  = self.bullet_count / 8
    end

end

function M:Attack()


    local monster = self.monsterMgr:GetNearPlayerMonster()
    if monster == nil then
        return
    end

    local player_pos = self.player:GetPos()
    local monster_pos = monster:GetPos()
    local dir = RogueLikeHelper.GetDir(monster_pos,player_pos)
    local shoot_cfg = {}
    if self.level == 1 then
        
        local dirs = RogueLikeHelper.GetRangeDir(dir,self.one_dir_count,4)
        shoot_cfg = {
            {
                dirs = dirs,
                count = self.one_dir_count
            }
        }
    end

    if self.level == 2 or self.level == 3 then
        local dirs1 = RogueLikeHelper.GetRangeDir(dir,self.one_dir_count,4)
        local dirs2 = RogueLikeHelper.GetRangeDir(-dir,self.one_dir_count,4)
        shoot_cfg = {

            {
                dirs = dirs1,
                count = self.one_dir_count
            },
            {
                dirs = dirs2,
                count = self.one_dir_count
            }
        }
    end

    if self.level == 4 then
    
        local dirs1 = RogueLikeHelper.GetRangeDir(dir,self.one_dir_count,4)
        local dirs2 = RogueLikeHelper.GetRangeDir(-dir,self.one_dir_count,4)
        local new_dir = RogueLikeHelper.GetNewDirByAngle(dir,90)
        local dirs3 = RogueLikeHelper.GetRangeDir(new_dir,self.one_dir_count,4)

        shoot_cfg = {
            {
                dirs = dirs1,
                count = self.one_dir_count
            },
            {
                dirs = dirs2,
                count = self.one_dir_count
            },
            {
                dirs = dirs3,
                count = self.one_dir_count
            }
        }
    end

    if self.level == 5 then
        
        local dirs1 = RogueLikeHelper.GetRangeDir(dir,self.one_dir_count,4)
        local dirs2 = RogueLikeHelper.GetRangeDir(-dir,self.one_dir_count,4)
        local new_dir = RogueLikeHelper.GetNewDirByAngle(dir,90)
        local dirs3 = RogueLikeHelper.GetRangeDir(new_dir,self.one_dir_count,4)
        local new_dir2 = RogueLikeHelper.GetNewDirByAngle(dir,-90)
        local dirs4 = RogueLikeHelper.GetRangeDir(new_dir2,self.one_dir_count,4)
        shoot_cfg = {
            {
                dirs = dirs1,
                count = self.one_dir_count
            },
            {
                dirs = dirs2,
                count = self.one_dir_count
            },
            {
                dirs = dirs3,
                count = self.one_dir_count
            },
            {
                dirs = dirs4,
                count = self.one_dir_count
            }
        }
    end


    if self.level == 6 then
        
        local dirs1 = RogueLikeHelper.GetRangeDir(dir,self.one_dir_count,4)
        local dirs2 = RogueLikeHelper.GetRangeDir(-dir,self.one_dir_count,4)
        local new_dir = RogueLikeHelper.GetNewDirByAngle(dir,90)
        local dirs3 = RogueLikeHelper.GetRangeDir(new_dir,self.one_dir_count,4)
        local new_dir2 = RogueLikeHelper.GetNewDirByAngle(dir,-90)
        local dirs4 = RogueLikeHelper.GetRangeDir(new_dir2,self.one_dir_count,4)

        local new_dir3 = RogueLikeHelper.GetNewDirByAngle(dir,45)
        local dirs5 = RogueLikeHelper.GetRangeDir(new_dir3,self.one_dir_count,4)
        local new_dir4 = RogueLikeHelper.GetNewDirByAngle(dir,135)
        local dirs6 = RogueLikeHelper.GetRangeDir(new_dir4,self.one_dir_count,4)

        local new_dir5 = RogueLikeHelper.GetNewDirByAngle(dir,-45)
        local dirs7 = RogueLikeHelper.GetRangeDir(new_dir5,self.one_dir_count,4)
        local new_dir6 = RogueLikeHelper.GetNewDirByAngle(dir,-135)
        local dirs8 = RogueLikeHelper.GetRangeDir(new_dir6,self.one_dir_count,4)

        shoot_cfg = {
            {
                dirs = dirs1,
                count = self.one_dir_count
            },
            {
                dirs = dirs2,
                count = self.one_dir_count
            },
            {
                dirs = dirs3,
                count = self.one_dir_count
            },
            {
                dirs = dirs4,
                count = self.one_dir_count
            },
            {
                dirs = dirs5,
                count = self.one_dir_count
            },
            {
                dirs = dirs6,
                count = self.one_dir_count
            },
            {
                dirs = dirs7,
                count = self.one_dir_count
            },
            {
                dirs = dirs8,
                count = self.one_dir_count
            }
        }
    end

    for k,item in pairs(shoot_cfg or {}) do
        for i = 1,item.count do
            local shoot_dir = item.dirs[i]
            local bullet = self.bulletFactory:CreateRevolverBullet()
            local pos = self:GetPos()
            bullet:SetPos(pos)
            bullet:SetShootDir(shoot_dir)
            bullet:Active()   
        end
    end
end




return M