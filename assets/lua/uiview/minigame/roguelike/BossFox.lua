--boss 影之狐
local Monster      = require "UIView/MiniGame/RogueLike/Monster"
local MoveTrack    = require "UIView/MiniGame/RogueLike/MoveTrack"
local FireFoxBullet   = require "UIView/MiniGame/RogueLike/FireFoxBullet"


local M = class(Monster)


local AtkState = {
    Ready  = 1,
    Atking = 2,
    AtkEnd = 3,
}

function M:Init()
    self.super.Init(self)
    local go = self:GetTrackGo()
    self.has_right_anim = false
    self.track = MoveTrack.new(go,self)
    self.track:SetActive(false)
    self.orgin_hp = self.hp
    self.cal_total_heart = 0
    self.atk_state = AtkState.AtkEnd
    self.atk_time = 2
    self.cal_atk_time = 0
    self.atk_speed = 4
    self.radius = 0.7
    local bullet_go = self:GetFireFoxBullet()
    self.foxBullet = FireFoxBullet.new(bullet_go,self)
    self.foxBullet:SetActive(false)
    self.foxBullet:SetTrack(self.track)
    self.foxBullet:SetBoss(self)
    self.move = true
    self.shoot_dir = nil
    self.aim_pos = nil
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
        local new_pos = orgin_pos + (direction * self.move_speed * Time.deltaTime)
        self.transform.position = new_pos
        return
    end

    --预备
    if self.atk_state == AtkState.Ready then
        self.cal_atk_time = self.cal_atk_time + Time.deltaTime
        if self.cal_atk_time >= self.atk_time then
            self.cal_atk_time = 0
            self.atk_state = AtkState.Atking
            local player_pos = self.player:GetPos()
            local orgin_pos = self:GetPos()
            --发射子弹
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

    --累计伤害
    self.cal_total_heart = self.cal_total_heart + hear_val
    local persend = self.cal_total_heart / self.orgin_hp
    if persend >= 0.25 then
        if self.atk_state == AtkState.AtkEnd then
            self.atk_state = AtkState.Ready
            self.move = false
            local player_pos = self.player:GetPos()
            local orgin_pos = self:GetPos()
            self.shoot_dir = RogueLikeHelper.GetDir(player_pos,orgin_pos)
            local end_pos = self.track:LinkTo(orgin_pos,player_pos)
            self.aim_pos = end_pos
            self.track:SetActive(true)
        end
        self.cal_total_heart = 0
    end
    --boss怪物死亡
    if self.hp <= 0 then
        self:DoDie()
    else
        self:TryRepel(repel)
    end
end

function M:Pause()
    self.is_pause = true
    if self.animator then
        self.animator.speed = 0
    end
    if self.foxBullet then
        self.foxBullet:Pause()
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
end


function M:DoDie()
    self.hp = 0
    self.is_active = false
    self.is_die = true
    self:TryFall()
    self.parent:RemoveMonsterById(self.mtype,self.id)
    self.track:Destroy()
    self.player:AddKillMonster()
    self:Destroy()   
    Event.Brocast(InternalEvt.roguelike_boss_die)
end

function M:Destroy()
    self.super.Destroy(self)
    if self.track then
        self.track:Destroy()
    end
    if self.foxBullet then
        self.foxBullet:Destroy()
    end

end

return M

