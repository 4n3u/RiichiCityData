--ins：heartTxt
local M            = class()
local cache_vec3   = Vector3.New(0, 0, 0)

function M:ctor(go,id,parent)
    self.go                    = go
    self.parent                = parent
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.id                    = id
    self.is_active             = false
    self.transform             = go.transform
    self.cur_time              = 0
    self.keep_time             = 0.5
    self.heart_speed           = 0.2
    self.aim_pos               = nil
    self.color_tag             = 0
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:SetAimPos(pos)
    self.aim_pos = pos
end

function M:OnUpdate()
    if not self.is_active then
        return
    end

    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.keep_time then
        self.is_active = false
        self.cur_time = 0
        self:SetActive(false)
        self.parent:Recycle(self.id,self.color_tag)
    else
        local aim_pos  = self.aim_pos
        local orgin_pos = self.transform.position
        local direction = (aim_pos - orgin_pos).normalized
        local new_pos  = orgin_pos + (direction * self.heart_speed * Time.deltaTime)
        self.transform.position = new_pos
    end
end

function M:GetId()
    return self.id
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetColor(color,tag)
    local elemsBinder = self.elemsBinder
    -- elemsBinder.heartTxt.color = color
    self.color_tag = tag
end

function M:SetPos(pos)
    self.transform.position = pos
    if self.aim_pos == nil then
        self.aim_pos = Vector3.New(pos.x,pos.y + 0.1,pos.z)
    end
end

function M:Active()
    self.is_active = true 
end

function M:GetPos()
    local pos = self.transform.position
    return pos
end

function M:SetVal(val)
    val = math.abs(val)
    local elemsBinder = self.elemsBinder
    elemsBinder.heartTxt.text = "-"..math.floor(val)
end

function M:Destroy()
    self.is_active = false
    UpdateBeat:Remove(self.OnUpdate, self)
    csharp.GameObject.DestroyImmediate(self.go)
end

return M