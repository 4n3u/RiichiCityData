local M = class()
local Tool = require "UIView/MiniGame/MemoryOfRain/Tool"
local cache_vec3 = Vector3.New(0, 0, 0)

--instane:地块
function M:ctor(go,parent)
    self.static_idx = 0
    self.dynamic_idx = 0
    self.go = go
    self.parent = parent
    self.disable = false
    self.ele = CommonHelper.GetUIElemBinder(go)
    self:InitEvent()
end

function M:InitEvent()
    UITools.AddSelfClickHandle(self,self.go,self.OnClickSelect) 
end

function M:OnClickSelect()
    if not self.disable then
        self.parent:SelectTiled(self.static_idx,self.dynamic_idx,true)
    end
end

function M:SetStaticIdx(idx)
    self.static_idx = idx
    self.ele.num.text = ""-- self.static_idx
end

function M:GetStaticIdx()
    return self.static_idx
end

function M:GetDynamicIdx()
    return self.dynamic_idx
end

function M:SetDynamicIdx(idx)
    self.dynamic_idx = idx
end

function M:SetTiledDisplay(spr)
    self.ele.tiled.sprite = spr
end

function M:GetPos()
    return self.go.transform.position
end

function M:SetDisable(flag)
    self.disable = flag
end

function M:GetDisable()
    return self.disable
end


return M