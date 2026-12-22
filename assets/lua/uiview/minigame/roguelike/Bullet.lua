--ins：bullet
local TimerTable   = require "Common/TimerTable"
local M              = class()
local cache_vec3     = Vector3.New(0, 0, 0)

function M:ctor(go,id,parent)
    self.go              = go
    self.id              = id
    self.parent          = parent
    self.transform       = go.transform
    self.start_shoot     = false
    self.elemsBinder     = CommonHelper.GetUIElemBinder(go)
    self.shoot_dir       = Vector3.New(0,0,0)
    self.is_destroy_self = false
    self.is_active       = false
    self.transform       = go.transform
    self.speed           = 0
    self.once_num        = 4
    self.keep_time       = 0
    self.arm_type        = nil
    self.arm             = self.parent:GetArm()
    self.monsterMgr      = self.arm.monsterMgr
    self.penetrate       = self.arm.penetrate
    self.heart_delay     = self.arm.heart_delay
    self.cd_time         = 0.2
    self.borth_time      = 0
    self.is_pause        = false
    self.rebound         = self.arm.rebound
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:Init()
    --初始化數值
    local player = self.arm.player
    self.speed = self.arm.speed  
    self.keep_time = self.arm.keep_time 
    self.rebound = self.arm.rebound
end

function M:SetParent(parent_node)
    self.transform.parent = parent_node
end

--朝向一个方向
function M:Forward(dir)

end

function M:SetArmType(arm_type)
    self.arm_type = arm_type
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Active()
    self.is_active = true
end

function M:OnUpdate()
    if self.is_pause then
        return
    end
    if not self.is_active then
        return
    end
    self:Fly()
end

function M:Fly()
    
end

function M:SetLocalPosition(localpos)
    self.transform.localPosition = localpos
end

function M:SetPos(pos)
    self.transform.position = pos
end

function M:GetPos()
    return self.transform.position
end

function M:SetRotate(rotate)
    self.transform.rotation = rotate
end

function M:SetScale(scale)
    self.transform.localScale = scale    
end

function M:IsDestroySelf()
    return self.is_destroy_self
end

function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end

function M:Recycle()
    --回收
    self.penetrate = self.arm.penetrate
    self.borth_time = 0
    self.is_active = false
    self.parent:Recycle(self.id)
end

function M:Destroy()
    self.is_active = false
    self.is_destroy_self = true
    UpdateBeat:Remove(self.OnUpdate, self)
    csharp.GameObject.DestroyImmediate(self.go)
end

return M