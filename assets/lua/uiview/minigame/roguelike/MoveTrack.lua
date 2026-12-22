--ins：运动轨迹

local TimerTable   = require "Common/TimerTable"
local M            = class()
function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.transform   = go.transform
    self.trackBg     = nil
    self.arrow       = nil
    self.dir         = nil
    self.aim_pos     = nil
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.trackBg = elemsBinder.trackBg
    self.arrow = elemsBinder.arrow
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

--链接两个点
function M:LinkTo(start_pos,end_pos)
    local elemsBinder = self.elemsBinder
    local dis = RogueLikeHelper.GetDistance(start_pos,end_pos)
    self.transform.position = start_pos
    local dir = RogueLikeHelper.GetDir(end_pos,start_pos)
    self.dir = dir
    local angle = Mathf.Atan2(dir.y, dir.x) * Mathf.Rad2Deg
    self.transform.rotation = Quaternion.Euler(0, 0, angle)
    self.aim_pos = end_pos
    dis = math.max(16,dis)
    self.trackBg.size = Vector2.New(1, dis)
    self.arrow.size = Vector2.New(1, dis)
    local back_end_pos = Vector3.New(dir.x * dis,dir.y * dis ,0)
    return (back_end_pos + start_pos)
end

--获得方向
function M:GetDir()
    return self.dir
end

function M:GetAimPos()
    return self.aim_pos
end

function M:Destroy()
    csharp.GameObject.DestroyImmediate(self.go)
end

return M