--ins yubi
local ArmBase      = require "UIView/MiniGame/RogueLike/ArmBase"
local M            = class(ArmBase)
local cache_vec3   = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    self.atk_time = 0
    local elemsBinder = self.elemsBinder
end

function M:OnLevelUp()
    
end

function M:Attack() 

    self.atk_time = self.atk_time + 1 
    local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    if self.atk_time >= 5 then
        self.atk_time = 0
        scale = Vector3.New(3,3,3)
    end
    local orgin_pos = self:GetPos()
    local atk_dir = self.monsterMgr:GetNearMonsterDirection(orgin_pos)
    if atk_dir == nil then
        return
    end

    local root_angle = RogueLikeHelper.GetAngleByDir(atk_dir)
    local root_rotate = Quaternion.Euler(0, 0, root_angle)

    if self.level == 1 or self.level == 2 then
        local bullet = self.bulletFactory:CreateYuBiBullet()
        bullet:SetRotate(root_rotate)
        bullet:SetPos(orgin_pos)
        bullet:SetShootDir(atk_dir)
        bullet:SetScale(scale)
        bullet:Active()
    end


    if self.level == 3 or self.level == 4 or self.level == 5 then
        local bullet1 = self.bulletFactory:CreateYuBiBullet()
        bullet1:SetPos(orgin_pos)
        bullet1:SetShootDir(atk_dir)
        bullet1:SetRotate(root_rotate)
        bullet1:SetScale(scale)
        bullet1:Active()
        
        local cfg = {

            {
                angle = 180,
            },
        }

        for k,v in pairs(cfg or {}) do
            local new_dir = RogueLikeHelper.GetNewDirByAngle(atk_dir,v.angle)
            local bullet2 = self.bulletFactory:CreateYuBiBullet()
            local angle = RogueLikeHelper.GetAngleByDir(new_dir)
            local rotate = Quaternion.Euler(0, 0, angle)
            bullet2:SetPos(orgin_pos)
            bullet2:SetShootDir(new_dir)
            bullet2:SetRotate(rotate)
            bullet2:SetScale(scale)
            bullet2:Active()
        end
    end


    if self.level == 6 then
        
        local cfg = {

            {
                angle = 180,
            },
            {
                angle = 90,
            },
            {
                angle = -90
            }
        }
        local bullet1 = self.bulletFactory:CreateYuBiBullet()
        bullet1:SetPos(orgin_pos)
        bullet1:SetShootDir(atk_dir)
        bullet1:SetRotate(root_rotate)
        bullet1:SetScale(scale)
        bullet1:Active()
        
        for k,v in pairs(cfg or {}) do
            local new_dir = RogueLikeHelper.GetNewDirByAngle(atk_dir,v.angle)
            local bullet2 = self.bulletFactory:CreateYuBiBullet()
            local angle = RogueLikeHelper.GetAngleByDir(new_dir)
            local rotate = Quaternion.Euler(0, 0, angle)
            bullet2:SetPos(orgin_pos)
            bullet2:SetShootDir(new_dir)
            bullet2:SetRotate(rotate)
            bullet2:SetScale(scale)
            bullet2:Active()
        end
    end
  
end

return M