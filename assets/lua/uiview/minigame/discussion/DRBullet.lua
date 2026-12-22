local M = class()

--instane:DR 言弹

local Speed = 15

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.idx = 0
    self.is_fire = false
    self.elemBinder = nil
    self.aim_pos = nil
    self.origin_pos = nil
    self.is_turn_around = false
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    FixedUpdateBeat:Add(self.OnUpdate, self)
end

function M:SetIdx(idx)
    self.idx = idx
end

function M:GetIdx()
    return self.idx
end

function M:SetSprite(spr)
    local elemBinder = self.elemBinder 
    if elemBinder.spriteRenderer == nil then
        return
    end
    spriteRenderer.sprite = spr
end

function M:SetOriginPos(pos)
    self.go.transform.position = pos
    self.origin_pos = pos
end

function M:GetWidth()
    local elemBinder = self.elemBinder 
    if elemBinder.spriteRenderer == nil then
        return
    end
    local bounds = spriteRenderer.bounds
    local width = bounds.size.x
    return width
end

function M:Fire(aim_pos,turn_around)
    if aim_pos == nil then
        return
    end
    self.is_fire = true
    self.aim_pos = aim_pos
    if turn_around then
        --反弹
        self.is_turn_around = true
    else
        self.is_turn_around = false
    end
end

function M:OnUpdate()
    if self.is_fire then
        local direction = self.aim_pos - self.go.transform.position
        if direction ~= Vector3.zero then
            self.go.transform.position = Vector3.MoveTowards(self.go.transform.position, self.aim_pos, Speed * Time.deltaTime);
            self.go.transform.rotation = Quaternion.LookRotation(direction)
        else
            self.is_fire = false
            self.aim_pos = nil
            self.parent:MoveDone(self,self.is_turn_around)
        end
    end
end

function M:Stop()
    self.is_fire = false
    FixedUpdateBeat:Remove(self.OnUpdate, self)
end

function M:Reset()
    self.go.transform.position = self.origin_pos
end

function M:Destory()
    self:Stop()
end

return M