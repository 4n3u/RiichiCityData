--ins：符咒
local ArmBase    = require "UIView/MiniGame/RogueLike/ArmBase"
local M          = class(ArmBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init()
    self.super.Init(self)
    local elemsBinder = self.elemsBinder
    local go = self:GetCharmGo()
    go.transform.parent = self.transform
    go.transform.localPosition = Vector3.New(0,0,0)
    self.charmBinder = CommonHelper.GetUIElemBinder(go)
    local scale =  Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    go.transform.localScale = scale
    self.charm_go = go
    self.poly = self.charmBinder.poly
    self.borth_time = 0
    self.start_atk = true
    self.atk_effect = "charm_atk"
    self:Attack()
    self:PlayAttackEffect()
end

function M:GetCharmGo()
    local pf_name = "CharmGo"
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
    local go = FunctionUtil.newObject(prefab,nil)
    return go
end

function M:OnLevelUp()
    local scale = Vector3.New(self.atk_range,self.atk_range,self.atk_range)
    self.charm_go.transform.localScale = scale
end

function M:Attack()
    self.go:SetActive(true)   
end

function M:KeepAttack()
    local elemsBinder = self.elemsBinder
    local player_pos = self.player:GetPos()
    local monster_list = self.monsterMgr:GetMonsterInPolygons({self.poly})
    for k,m in pairs(monster_list or {}) do
        local can_hit = m:CheckCanHit(self.arm_type,self.heart_delay)
        if can_hit then
            m:Hit(self.arm_type) 
        end
    end
end

function M:StopAttack()
    self.go:SetActive(false)
end

return M