--ins：bullet 工廠

local TimerTable      = require "Common/TimerTable"
local RevolverBullet  = require "UIView/MiniGame/RogueLike/RevolverBullet"
local ColoredBullet   = require "UIView/MiniGame/RogueLike/ColoredBullet"
local DemonBullet     = require "UIView/MiniGame/RogueLike/DemonBullet"
local YuZhiBullet     = require "UIView/MiniGame/RogueLike/YuzhiBullet"
local YuBiBullet      = require "UIView/MiniGame/RogueLike/YuBiBullet"
local YuShouBullet    = require "UIView/MiniGame/RogueLike/YuShouBullet"
local BoomerangBullet = require "UIView/MiniGame/RogueLike/BoomerangBullet"
local FaceMaskBullet  = require "UIView/MiniGame/RogueLike/FaceMaskBullet"
local MagatamaBullet  = require "UIView/MiniGame/RogueLike/MagatamaBullet"
local FireworkBullet  = require "UIView/MiniGame/RogueLike/FireWorkBullet"
local FanBullet       = require "UIView/MiniGame/RogueLike/FanBullet"
local CharmBullet     = require "UIView/MiniGame/RogueLike/CharmBullet"
local StaffBullet     = require "UIView/MiniGame/RogueLike/StaffBullet"
local LanternBullet   = require "UIView/MiniGame/RogueLike/LanternBullet"
local MonsterBullet   = require "UIView/MiniGame/RogueLike/MonsterBullet"

local M               = class()
local cache_vec3      = Vector3.New(0, 0, 0)

function M:ctor(go,parent)
    self.go                    = go
    self.parent                = parent
    self.bullet_list           = {}
    self.free_bullet_gos       = {}
    self.bullet_temps          = {}
    self.free_bullet_list      = {} --空閒的子彈
    self.gen_idx               = 0
    self:Init()
end

function M:Init()

end

function M:CreateRevolverBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("RevolverBullet")
        local bullet = RevolverBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(1)
        table.insert(self.bullet_list,bullet)
        return bullet
    end
end


function M:CreateColoredBallBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("ColoredBalls")
        local bullet = ColoredBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(2)
        table.insert(self.bullet_list,bullet)
        return bullet
    end
end

function M:CreateDemonBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:SetActive(true)
        item:Init()
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("DemonBullet")
        local bullet = DemonBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(3)
        table.insert(self.bullet_list,bullet)
        return bullet
    end
end

function M:CreateYuZhiBullet()

    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("YuZhiBullet")
        local bullet = YuZhiBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(4)
        table.insert(self.bullet_list,bullet)
        return bullet
    end
end


function M:GetLanternBullet()

    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("LanternBullet")
        local bullet = LanternBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(6)
        table.insert(self.bullet_list,bullet)
        return bullet 
    end
end


function M:CreateYuBiBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("YuBiBullet")
        local bullet = YuBiBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(7)
        table.insert(self.bullet_list,bullet)
        return bullet
    end
end

function M:CreateYuShouBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("YuShouBullet")
        local bullet = YuShouBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(8)
        table.insert(self.bullet_list,bullet)
        return bullet    
    end
end

function M:CreateBoomerangBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("BoomerangBullet")
        local bullet = BoomerangBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(9)
        table.insert(self.bullet_list,bullet)
        return bullet 
    end

end

function M:CreateFaceMaskBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("FaceMaskBullet")
        local bullet = FaceMaskBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(10)
        table.insert(self.bullet_list,bullet)
        return bullet  
    end
end

function M:CreateMagatamaBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("MagatamaBullet")
        local bullet = MagatamaBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(11)
        table.insert(self.bullet_list,bullet)
        return bullet 
    end
  
end

function M:GetFireWorkBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("FireworkBullet")
        local bullet = FireworkBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(12)
        table.insert(self.bullet_list,bullet)
        return bullet 
    end
end

function M:GetFanBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("FanBullet")
        local bullet = FanBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(14)
        table.insert(self.bullet_list,bullet)
        return bullet 
    end
end

function M:GetCharmBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("CharmBullet")
        local bullet = CharmBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(14)
        table.insert(self.bullet_list,bullet)
        return bullet 
    end
end

function M:GetStaffBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("StaffBullet")
        local bullet = StaffBullet.new(go,id,self)
        bullet:Init()
        bullet:SetArmType(16)
        table.insert(self.bullet_list,bullet)
        return bullet 
    end
end

function M:GetMonsterBullet()
    local item = self.free_bullet_list[1] 
    if item then
        item:Init()
        item:SetActive(true)
        table.remove(self.free_bullet_list,1)
        table.insert(self.bullet_list,item)
        return item
    else
        local id = self:GetBulletId()
        local go = self:GetBulletGo("MonsterBullet")
        local bullet = MonsterBullet.new(go,id,self)
        bullet:Init()
        table.insert(self.bullet_list,bullet)
        return bullet 
    end
end

function M:GetBulletGo(bullet_name)
    local tmp_go = self:GetBulletTemp(bullet_name) 
    local go = FunctionUtil.newObject(tmp_go,nil)
    return go
end

function M:GetBulletTemp(bullet_name)
    local temp = self.free_bullet_gos[bullet_name]
    if temp then
        return temp
    end
    local pf = GameModules.ResMgr:LoadPrefab("RogueLike", bullet_name) 
    self.free_bullet_gos[bullet_name] = pf
    return pf
end

function M:Pause()
    for k,v in pairs(self.bullet_list or {}) do
        v:Pause()
    end
end

function M:KeepGoing()
    for k,v in pairs(self.bullet_list or {}) do
        v:KeepGoing()
    end
end

function M:GetArm()
    return self.parent
end

function M:GetMonster()
    return self.parent
end

function M:GetBulletId()
    self.gen_idx = self.gen_idx + 1
    return self.gen_idx
end

--回收
function M:Recycle(id)
    local item = nil
    for idx,v in ipairs(self.bullet_list or {}) do
        if v.id == id then
            item = v
            table.remove(self.bullet_list,idx)
            break
        end
    end
    --回收
    if item then 
        item:SetActive(false)
        table.insert(self.free_bullet_list,item)
    end
end

--銷毀
function M:Destroy()
    for k,v in pairs(self.bullet_list or {}) do
        if not v:IsDestroySelf() then
            v:Destroy()
        end
    end
    self.bullet_list = {}
end

return M