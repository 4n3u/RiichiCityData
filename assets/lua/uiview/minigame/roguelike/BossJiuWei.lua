--boss 影之狐
local Monster   = require "UIView/MiniGame/RogueLike/Monster"
local MoveTrack = require "UIView/MiniGame/RogueLike/MoveTrack"
local FoxFire   = require "UIView/MiniGame/RogueLike/FoxFire"
local FireFoxBullet   = require "UIView/MiniGame/RogueLike/FireFoxBullet"
local M         = class(Monster)

local FireState = {
    Ready = 1,
    Wait  = 2,
    Tip   = 3,
    Heart = 4,
    End   = 5,
}
local CollisionState = {
    Ready     = 1,
    Collision = 2,
    End       = 3,
}

function M:Init()
    self.super.Init(self)
    self.has_right_anim = false
    local go = self:GetTrackGo()
    self.track = MoveTrack.new(go,self)
    self.track:SetActive(false)
    self.orgin_hp = self.hp
    self.cal_total_heart = 0
    local bullet_go = self:GetFireFoxBullet()
    self.foxBullet = FireFoxBullet.new(bullet_go,self)
    self.foxBullet:SetActive(false)
    self.foxBullet:SetTrack(self.track)
    self.foxBullet:SetBoss(self)
    self.radius = 1
    -----
    self.cal_collision_time = 0
    self.collision_cd_time = 2
    self.collision_state = CollisionState.End
    self.collision_speed = 4
    -----
    self.fire_state = FireState.End
    self.wait_to_gen_fire = false
    self.cal_wait_time = 0
    self.fox_fire_list = {}
    self.fox_fire_idx = 0
    --
    self.cal_tip_time = 0
    self.cal_keep_time = 0
    self.fox_fire_keep_time = 1.1
    self.move = true
    self.shoot_dir = nil
    self.aim_pos = nil
    self.hit_alds = {}

end

function M:GetTrackGo()
    local pf_name = "TrackGo"
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
    local go = FunctionUtil.newObject(prefab,nil)
    return go
end

function M:GetFireFoxBullet()
    local pf_name = "FoxFireBullet"
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
    local go = FunctionUtil.newObject(prefab,nil)
    return go
end


function M:GetArm()
    return 0
end

function M:OnUpdate()

    if self.is_pause then
        return
    end

    if not self.is_active then
        return
    end

    if self.can_heart then
        local player_pos = self.player:GetPos()
        local is_less = self:CheckDistanceLess(player_pos,self.radius)
        if is_less then
            self.can_heart = false
            self.player:Heart(self.heart)
        end
    else
        self.cal_heart_time = self.cal_heart_time + Time.deltaTime
        if self.cal_heart_time >= self.heart_cd then
            self.can_heart = true
            self.cal_heart_time = 0
        end
    end

     --跟隨
     if self.move then
        local player_pos = self.player:GetPos()
        local orgin_pos = self.transform.position
        local direction = (player_pos - orgin_pos).normalized
        local new_pos  = orgin_pos + (direction * self.move_speed * Time.deltaTime)
        self.transform.position = new_pos
        return
    end

    --冲撞准备
    if self.collision_state == CollisionState.Ready then
        self.cal_collision_time = self.cal_collision_time + Time.deltaTime
        if self.cal_collision_time >= self.collision_cd_time then 
            --发射子弹
            local orgin_pos = self:GetPos()
            local angle = RogueLikeHelper.GetAngleByDir(self.shoot_dir)
            local rotate = Quaternion.Euler(0, 0, angle)
            self.track:SetActive(false)
            self.foxBullet:SetShootDir(self.shoot_dir)
            self.foxBullet:SetAimPos(self.aim_pos)
            self.foxBullet:SetPos(orgin_pos)
            self.foxBullet:SetActive(true)
            self.foxBullet:PlayFireAnim()
            self.foxBullet:SetRotate(rotate)
            self.foxBullet:Active()
            self.cal_collision_time = 0
            self.collision_state = CollisionState.End
        end
    end

    --等待生成狐火
    if self.wait_to_gen_fire then
        self.cal_wait_time = self.cal_wait_time +  Time.deltaTime
        if self.cal_wait_time >= 2 then
            self.wait_to_gen_fire = false
            self.cal_wait_time = 0
            self:GenFoxFire(5)
        end
    end

    --开始提示
    if self.fire_state == FireState.Tip then
        self.cal_tip_time = self.cal_tip_time + Time.deltaTime
        if self.cal_tip_time >= 1.1 then
            self.cal_tip_time = 0
            self.fire_state = FireState.Heart
            for k,v in pairs(self.fox_fire_list or {}) do
                v:StartAtk()
            end
        end
    end

    --开始计算伤害
    if self.fire_state == FireState.Heart then
        self.cal_keep_time = self.cal_keep_time + Time.deltaTime
        if self.cal_keep_time >= self.fox_fire_keep_time then
            self.fire_state = FireState.End
            self.move = true
            self.cal_keep_time = 0
            for k,v in pairs(self.fox_fire_list or {}) do
                v:Destroy()
            end
            self.fox_fire_list = {}
        else
            --计算伤害
            local player_pos = self.player:GetPos()
            for k,v in pairs(self.fox_fire_list or {}) do
                if v:CheckInPoly(player_pos) then
                   self.player:Heart(self.heart)
                end
            end
        end
    end
end


function M:Hit(arm_type)
    
     --获取伤害值
     SoundManager.PlayWithPath("roguelike", "be_hit", SoundType.UI, false)
     local hear_val = 0
     local arm = self.armMgr:GetArmByType(arm_type)
     local repel = 0
     if arm then
         hear_val = arm:GetBaseHeart()
         repel = arm:GetRepel()
     end

    local now = csharp.DateTime.UtcNow.Ticks  
    self.hit_time_list[arm_type] = now
    self.hp = self.hp - hear_val
    
    self.player:AddScore(self.mtype,self.level,hear_val)
    --飄字傷害
    local heart_pos = self:GetPos()
    self.heartMgr:GenRedHeartTxt(heart_pos,hear_val)


    local ak_type = 0
    local ak_val = 0
    --累计伤害

    local hp_present = self.hp / self.orgin_hp
    ---圆形鬼火
    if hp_present <= 0.9 and hp_present > 0.8 and self.hit_alds[9] == nil then
        ak_type = 2
        ak_val = 9
    end

    if hp_present <= 0.7 and hp_present > 0.6 and self.hit_alds[7] == nil then
        ak_type = 2
        ak_val = 7
    end

    if hp_present <=  0.5 and hp_present > 0.4 and self.hit_alds[5] == nil then
        ak_type = 2
        ak_val = 5
    end

    if hp_present <= 0.3 and hp_present > 0.2 and self.hit_alds[3] == nil then
        ak_type = 2
        ak_val = 3
    end

    if hp_present <= 0.1 and hp_present > 0 and  self.hit_alds[1] == nil then
        ak_type = 2
        ak_val = 1
    end


    if hp_present <= 0.8 and hp_present > 0.7 and self.hit_alds[8] == nil then
        ak_type = 1
        ak_val = 8
    end

    if hp_present <= 0.6 and hp_present > 0.5 and self.hit_alds[6] == nil then
        ak_type = 1
        ak_val = 6
    end

    if hp_present <= 0.4 and hp_present > 0.3 and self.hit_alds[4] == nil then
        ak_type = 1
        ak_val = 4
    end

    if hp_present <= 0.2 and hp_present > 0.1 and self.hit_alds[2] == nil  then
        ak_type = 1
        ak_val = 2
    end

    if ak_type == 1 then
        if self.collision_state == CollisionState.End and self.fire_state == FireState.End then
            self.move = false
            self.collision_state = CollisionState.Ready
            self.wait_to_gen_fire = false
           
            local player_pos = self.player:GetPos()
            local orgin_pos = self:GetPos()
            self.shoot_dir = RogueLikeHelper.GetDir(player_pos,orgin_pos)
            local end_pos = self.track:LinkTo(orgin_pos,player_pos)
            self.track:SetActive(true)
            self.aim_pos = end_pos
            self.hit_alds[ak_val] = true 
        end
    elseif ak_type == 2 then
        if self.fire_state == FireState.End and self.collision_state == CollisionState.End then
            self.move = false
            self.collision_state = CollisionState.End
            self.wait_to_gen_fire = true
            self.hit_alds[ak_val] = true
        end
    end

    --boss怪物死亡
    if self.hp <= 0 then
        self:DoDie()
    else
        self:TryRepel(repel)
    end
end

function M:DoDie()
    self.hp = 0
    self.is_active = false
    self.is_die = true
    self:TryFall()
    self.parent:RemoveMonsterById(self.mtype,self.id)
    self.player:AddKillMonster()
    self:Destroy()    
    Event.Brocast(InternalEvt.roguelike_boss_die)
end


function M:GenFoxFire(count)

  
    local player_pos = self.player:GetPos()
    count = count - 1
    for i = 1,count do
        local gen_pos = nil
        for x = 1,10 do
            local pos = RogueLikeHelper.GetRandomPosInCircle(i)
            pos = pos * 3
            gen_pos = pos
            local is_in_map = self.gameMap:CheckInMap(pos)
            if is_in_map then
                break
            end
        end

        if gen_pos then
            local go = self:GetFireFoxGo()
            local id = self:GetFoxFireId()
            local fox_fire = FoxFire.new(go,id,self)
            local spawn_pos = player_pos + gen_pos
            fox_fire:SetPos(gen_pos)
            fox_fire:Active(true)
            fox_fire:StartTip()
            SoundManager.PlayWithPath("roguelike", "warm_tip", SoundType.UI, false)
            table.insert(self.fox_fire_list,fox_fire)
        end
    end

    --玩家脚下创建一个
    local go = self:GetFireFoxGo()
    local id = self:GetFoxFireId()
    local fox_fire_in_player = FoxFire.new(go,id,self)
    fox_fire_in_player:SetPos(player_pos)
    fox_fire_in_player:Active(true)
    fox_fire_in_player:StartTip()
    table.insert(self.fox_fire_list,fox_fire_in_player)
    SoundManager.PlayWithPath("roguelike", "fire_atk", SoundType.UI, false)
    self.fire_state = FireState.Tip
end

function M:GetFoxFireId()
    self.fox_fire_idx = self.fox_fire_idx + 1
    return self.fox_fire_idx
end

function M:HasFoxFire()
    local count = #self.fox_fire_list
    return count
end

function M:GetFireFoxGo()
    local pf_name = "RedTipGo"
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
    local go = FunctionUtil.newObject(prefab,nil)
    return go
end

function M:Pause()
    self.is_pause = true
    if self.animator then
        self.animator.speed = 0
    end

    if self.foxBullet then
        self.foxBullet:Pause()
    end

    for k,v in pairs(self.fox_fire_list or {}) do
        v:Pause()
    end
end

function M:KeepGoing()
    self.is_pause = false
    if self.animator then
        self.animator.speed = self.anim_speed
    end
    if self.foxBullet then 
        self.foxBullet:KeepGoing()
    end
    for k,v in pairs(self.fox_fire_list or {}) do
        v:KeepGoing()
    end
end

function M:Destroy()
    self.super.Destroy(self)
    if self.track then
        self.track:Destroy()
    end
    for k,v in pairs(self.fox_fire_list or {}) do
        v:Destroy()
    end
    self.fox_fire_list = {}

    if self.foxBullet then
        self.foxBullet:Destroy()
    end
end

return M

