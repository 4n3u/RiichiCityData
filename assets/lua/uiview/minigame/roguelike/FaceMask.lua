
--ins：面具
local ArmBase      = require "UIView/MiniGame/RogueLike/ArmBase"
local M            = class(ArmBase)
local cache_vec3   = Vector3.New(0, 0, 0)


function M:Init()
    self.super.Init(self)
    local elemsBinder = self.elemsBinder
    self.rotation_speed = 200
    self.radius = 2
    self.rotate_dir = Vector3.New(0,0,1)
    self.face_mask_list = {}
    self.container = elemsBinder.rt
    self:CreateFaceMask()
    self.in_level_up = false
end

--创建面具
function M:CreateFaceMask()

    for k,v in pairs(self.face_mask_list or {}) do
        v:Destroy()
     end
     
     self.face_mask_list = {}
     self.transform.localRotation = Quaternion.Euler(0, 0, 0)
     -- 刷新表现
     local dirs = {}
     if self.bullet_count == 1 then
         local dir = Vector3.New(1,0,0)
         table.insert(dirs,dir)
     end
 
     if self.bullet_count == 2 then
     
         local dir = Vector3.New(1,0,0)
         local dir2 = RogueLikeHelper.GetNewDirByAngle(dir,180)
         table.insert(dirs,dir)
         table.insert(dirs,dir2)
     end
 
     if self.bullet_count == 3 then
         local dir = Vector3.New(0,1,0)
         local dir2 = RogueLikeHelper.GetNewDirByAngle(dir,120)
         local dir3 = RogueLikeHelper.GetNewDirByAngle(dir,-120)
         table.insert(dirs,dir)
         table.insert(dirs,dir2)
         table.insert(dirs,dir3)
     end
 
     if self.bullet_count == 4 then        
         local dir = Vector3.New(1,0,0)
         local dir2 = RogueLikeHelper.GetNewDirByAngle(dir,90)
         local dir3 = RogueLikeHelper.GetNewDirByAngle(dir,180)
         local dir4 = RogueLikeHelper.GetNewDirByAngle(dir,-90)
         table.insert(dirs,dir)
         table.insert(dirs,dir2)
         table.insert(dirs,dir3)
         table.insert(dirs,dir4)
     end
 
 
     if self.bullet_count == 5 then
 
         local dir = Vector3.New(1,0,0)
         local dir2 = RogueLikeHelper.GetNewDirByAngle(dir,72)
         local dir3 = RogueLikeHelper.GetNewDirByAngle(dir,72 * 2 )
         local dir4 = RogueLikeHelper.GetNewDirByAngle(dir,-72)
         local dir5 = RogueLikeHelper.GetNewDirByAngle(dir,-72 * 2)
         table.insert(dirs,dir)
         table.insert(dirs,dir2)
         table.insert(dirs,dir3)
         table.insert(dirs,dir4)
         table.insert(dirs,dir5)
     end
 
     if self.bullet_count == 6 then
         local dir = Vector3.New(1,0,0)
         local dir2 = RogueLikeHelper.GetNewDirByAngle(dir,60)
         local dir3 = RogueLikeHelper.GetNewDirByAngle(dir,60 * 2 )
         local dir4 = RogueLikeHelper.GetNewDirByAngle(dir,-60)
         local dir5 = RogueLikeHelper.GetNewDirByAngle(dir,-60 * 2)
         local dir6 = RogueLikeHelper.GetNewDirByAngle(dir,-60 * 3)
         table.insert(dirs,dir)
         table.insert(dirs,dir2)
         table.insert(dirs,dir3)
         table.insert(dirs,dir4)
         table.insert(dirs,dir5)
         table.insert(dirs,dir6)
     end
 
     for k,v in pairs(dirs or {}) do
         local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
         local dir = v
         local pos = dir * self.radius 
         local bullet = self.bulletFactory:CreateFaceMaskBullet()
         bullet:SetParent(self.container)
         bullet:SetLocalPosition(pos)
         bullet:Active()
         bullet:SetScale(scale)
         table.insert(self.face_mask_list,bullet)
     end
end

function M:OnLevelUp()
    --刷新属性
    self:RefreshPro()
    self:CreateFaceMask()
end

function M:RefreshPro()
    self.super.RefreshPro(self)
    local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    for k,v in pairs(self.face_mask_list or {}) do
        v:SetScale(scale)
    end
end


function M:OnUpdate()
    if not self.is_active then
        return
    end
    if self.is_pause then
        return
    end
    local center_pos = self.player:GetPos()
    self.transform:RotateAround(center_pos, self.rotate_dir, self.rotation_speed * Time.deltaTime)
end



return M