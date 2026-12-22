--ins：黑子太刀
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local Sword      = require "UIView/MiniGame/RogueLike/Sword"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)


local level2sword = {

    [1] = {
        Vector3.New(1,0,0),
        Vector3.New(-1,0,0),
    },
    [2] = {
        Vector3.New(1,0,0),
        Vector3.New(-1,0,0),
    },
    [3] = {
        Vector3.New(1,0,0),
        Vector3.New(-1,0,0),
        Vector3.New(0,1,0),
        Vector3.New(0,-1,0),
    },
    [4] = {
        Vector3.New(1,0,0),
        Vector3.New(-1,0,0),
        Vector3.New(0,1,0),
        Vector3.New(0,-1,0),
    },
    [5] = {
        Vector3.New(1,0,0),
        Vector3.New(-1,0,0),
        Vector3.New(0,1,0),
        Vector3.New(0,-1,0),
    },
    [6] = {
        Vector3.New(1,0,0),
        Vector3.New(-1,0,0),
        Vector3.New(1,1,0),
        Vector3.New(1,-1,0),
        Vector3.New(-1,1,0),
        Vector3.New(-1,-1,0),
    },
}

function M:Init()
    self.super.Init(self)
    self.sword_list = {}
    self.check_polygons = {}
    self.atk_effect = "sword_atk"
    self:GenSword()
end


function M:RefreshPro()
    self.super.RefreshPro(self)
    local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    for k,sword in pairs(self.sword_list or {}) do
        sword:SetScale(scale)
    end
end

function M:GenSword()

    local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    local dirs = level2sword[self.level]
    for i = 1,self.bullet_count do
        local pos = self:GetPos()
        local dir = dirs[i]
        local angle = Mathf.Atan2(dir.y, dir.x) * Mathf.Rad2Deg
        local rotate = Quaternion.Euler(0, 0, angle)
        local sword = self.sword_list[i]
        if sword then
            sword:SetRotate(rotate)
            sword:SetScale(scale)
        else
            local go = self:GetSwordGo()
            local sword = Sword.new(go,i,self)
            sword:SetPos(pos)
            sword:SetParent(self.go.transform)
            sword:SetRotate(rotate)
            sword:SetScale(scale)
            sword:SetActive(true)
            table.insert(self.sword_list,sword)
            table.insert(self.check_polygons,sword:GetPoly())
        end
    end
end

function M:OnLevelUp()
    self:GenSword()
end

function M:GetSwordGo()
    local pf_name = "TaiSwordGo"
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
    local go = FunctionUtil.newObject(prefab,nil)
    return go
end

function M:Attack()
    self.go:SetActive(true)
end

function M:KeepAttack()
    local monsters = self.monsterMgr:GetMonsterInPolygons(self.check_polygons)
    for k,m in pairs(monsters or {}) do
        local can_hit  = m:CheckCanHit(self.arm_type,self.heart_delay)
        if can_hit then
            m:Hit(self.arm_type)
        end
    end
end

function M:StopAttack()
    self.go:SetActive(false)
end

function M:Pause()
    self.is_pause = true
    for k,v in pairs(self.sword_list or {}) do
        v:Pause()
    end
end

function M:KeepGoing()
    self.is_pause = false
    for k,v in pairs(self.sword_list or {}) do
        v:KeepGoing()
    end
end


function M:Destroy()
    self.super.Destroy(self)
    for k,v in pairs(self.sword_list or {}) do
        v:Destroy()
    end
    self.sword_list = {}
end

return M