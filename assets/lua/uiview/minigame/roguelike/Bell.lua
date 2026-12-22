--ins：铃铛
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    self.bell_go = nil
    local elemsBinder = self.elemsBinder
    local go = self:GetBellGo()
    go.transform.parent = self.transform
    go.transform.localPosition = Vector3.New(0,0,0)
    self.bellBinder = CommonHelper.GetUIElemBinder(go)
    local scale =  Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    go.transform.localScale = scale
    self.bell_go = go
    self.poly = self.bellBinder.poly
end

function M:GetBellGo()
    local pf_name = "BellBulletGo"
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
    local go = FunctionUtil.newObject(prefab,nil)
    return go
end


function M:OnLevelUp()
    local scale =  Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    self.bell_go.transform.localScale = scale
end

function M:RefreshPro()
    self.super.RefreshPro(self)
    local scale =  Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    if self.bell_go then
        self.bell_go.transform.localScale = scale
    end
end

function M:Attack()
    self.go:SetActive(true)
end

function M:StopAttack()
    self.go:SetActive(false)
end

function M:KeepAttack()
    local monsters = self.monsterMgr:GetMonsterInPolygons({self.poly}) 
    for k,m in pairs(monsters or {}) do
        local can_hit = m:CheckCanHit(self.arm_type,self.heart_delay)
        if can_hit then
            m:Hit(self.arm_type) 
        end
    end
end


return M