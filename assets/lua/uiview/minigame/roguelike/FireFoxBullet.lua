--ins：狐火子弹
local M          = class()
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(go,parent)
    self.go              = go
    self.parent          = parent
    self.transform       = go.transform
    self.elemsBinder     = CommonHelper.GetUIElemBinder(go)
    self.shoot_dir       = Vector3.New(0,0,0)
    self.is_active       = false
    self.speed           = 12
    self.is_arrive       = false
    self.aim_pos         = nil
    self.is_pause        = false
    self.player          = nil
    self.poly            = nil
    self.animator        = nil
    self.track           = nil
    self.boss            = nil
    self.keep_time       = 3
    self.cur_time        = 0
    self:Init()
end

function M:Init()

    self.animator = self.elemsBinder.animator
    self.poly = self.elemsBinder.poly
    self.player = self.parent:GetPlayer()
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:SetTrack(track)
    self.track = track
end

function M:SetShootDir(dir)
    self.move_dir = dir
end

function M:SetAimPos(aimpos)
    self.aim_pos = aimpos
    self.is_arrive = false
end

function M:GetIsArrive()
    return self.is_arrive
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

function M:PlayFireAnim()
    self.animator:Play("fox_fire")

end

function M:ActiveHeartGo()
    local elemsBinder = self.elemsBinder


end

function M:SetBoss(boss)
    self.boss = boss
end


function M:OnUpdate()

    if self.is_pause then
        return
    end
    if not self.is_active then
        return
    end
    
    local next_pos = self.move_dir * self.speed * Time.deltaTime
    local new_pos = self.transform.position + next_pos
    self.transform.position = new_pos

    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.keep_time then
        self.is_active = false
        self.is_arrive = true
        self.track:SetActive(false)
        self.animator:Play("fox_miss")
        self.cur_time = 0
        self.boss.atk_state = 3
        self.boss.move = true
        self:SetActive(false)
    else
        --判断有没有命中玩家
        local player_pos = self.player:GetPos()
        if self.poly:OverlapPoint(player_pos) then
            self.player:Heart(self.parent.heart)
        end
    end
end

function M:Active()
    self.is_active = true
    self.cur_time = 0
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Pause()
    self.is_pause = true
    if self.animator then
        self.animator.speed = 0
    end
end

function M:KeepGoing()
    self.is_pause = false
    if self.animator then
        self.animator.speed = 1
    end
end

function M:Destroy()
    self.is_active = false
    UpdateBeat:Remove(self.OnUpdate, self)
    csharp.GameObject.DestroyImmediate(self.go)
end


return M