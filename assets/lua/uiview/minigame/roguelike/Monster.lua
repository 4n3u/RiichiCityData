--ins：monster

local TimerTable    = require "Common/TimerTable"
local PrefabLoader  = require "Modules/Resource/PrefabLoader"
local BulletFactory = require "UIView/MiniGame/RogueLike/BulletFactory"
local M             = class()
local cache_vec3    = Vector3.New(0, 0, 0)

--monster 状态
local StateType = {
    None   = 0,
    Idle   = 1,
    Follow = 2,
    Attack = 3,
    Die    = 4,
}

function M:ctor(go,mtype,id,level,parent)
    self.go                    = go
    self.parent                = parent
    self.id                    = id
    self.mtype                 = mtype
    self.level                 = level
    self.is_active             = false
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.player                = nil
    self.distance              = 100
    self.transform             = go.transform
    self.cur_state             = StateType.None
    self.as_aim_ald            = false  --已被当成目标 
    self.is_die                = false
    self.move_dir              = Vector3.New(0,0,0)
    self.is_start_pepel        = false
    self.hit_time_list         = { } --记录伤害的列表
    self.goodsMgr              = parent.goodsMgr
    self.heartMgr              = parent:GetHeartMgr()
    self.armMgr                = parent:GetArmMgr()
    self.diff                  = parent:GetDiff()
    self.heart_cd              = 1
    self.can_heart             = true
    self.cal_heart_time        = 0 
    self.poly                  = nil
    self.gameMap               = nil
    self.is_pause              = false
    --怪物属性
    self.remote         = false
    self.hp             = 0 --生命值
    self.move_speed     = 0--移动速度
    self.heart          = 0 --攻击伤害
    self.exp            = 0 --经验值
    self.fall           = {} --掉落
    self.resistance     = 0 --击退抗性
    self.has_right_anim = true
    self.animator       = self.elemsBinder.animator
    self.anim_speed     = 1
    self.atk_range      = 3 --攻擊範圍
    self.cur_atk_time   = 0
    self.is_story_level = false
    self.be_rep_pos     = nil  -- 被擊退
    self.bulletFactory  = BulletFactory.new(go,self,self)
    self.jingying       = false
    self.uiCamera       = GameModules.UIMgr:GetCamera()
    self.gameCamera     = self.parent:GetGameCamera()
    self.spriteRender   = self.go:GetComponent(typeof(csharp.SpriteRenderer))
    self.radius         = 0.2
end

function M:Init()
    local elemsBinder = self.elemsBinder
    local config = RogueLikeHelper.GetMonsterCfg(self.mtype,self.level)
    --初始化怪物属性
    if config then     
        self.hp         = config.hp
        self.remote     = config.remote == 1
        self.move_speed = config.move_speed
        self.heart      = config.heart
        self.exp        = config.exp
        self.fall       = config.fall
        self.resistance = config.resistance
    end
    self.cur_state = StateType.None
    self.is_die = false
    self.go:SetActive(true)
    self.poly = elemsBinder.poly
    self.hit_time_list = {}
    self.cal_heart_time = 0
    self.is_start_pepel = false
    self.is_story_level = self.parent:GetIsStoryLevel()
    self.be_rep_pos = nil
    self.can_heart = true
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:GetRadius()
    return self.radius
end

function M:SetJingYing(jy)
    self.jingying = jy
end


function M:GetJingYing()
    return self.jingying
end

function M:SetPlayer(player)
    self.player = player
end

function M:GetPlayer()
    return self.player
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetGoodsMgr()
    return self.goodsMgr
end

function M:SetGameMap(gameMap)
    self.gameMap = gameMap
end

function M:SetPos(pos)
    self.transform.position = pos
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:GetLevel()
    return self.level
end

function M:GetType()
    return self.mtype
end

function M:GetId()
    return self.id
end

function M:SetId(id)
    self.id = id
end

function M:GetIsDie()
    return self.is_die
end

function M:GetDistance()
    local posa = self.player:GetPos()
    local posb = self:GetPos()
    local dis = RogueLikeHelper.GetDistance(posa,posb)
    return dis
end

function M:GetNearMonster()
    local next_monster = self.parent:GetMonsterNearMonster(self)
    return next_monster
end

function M:Active(flag)
    self.is_active = flag
    self.cur_state = StateType.Follow
end

function M:Hit(arm_type)

    SoundManager.PlayWithPath("roguelike", "be_hit", SoundType.UI, false)
    --获取伤害值
    local hear_val = 0
    local arm = self.armMgr:GetArmByType(arm_type)
    local repel = 0
    if arm then
        hear_val = arm:GetBaseHeart() 
        repel = arm:GetRepel()
    else
        log("空武器类型")
    end
    local now = csharp.DateTime.UtcNow.Ticks   
    self.hit_time_list[arm_type] = now
    self.hp = self.hp - hear_val
    --飄字傷害
    local heart_pos = self:GetPos()
    self.heartMgr:GenRedHeartTxt(heart_pos,hear_val)
    --怪物死亡
    if self.hp <= 0 then
       self:DoDie(arm_type)
    else
        self:TryRepel(repel)
    end
end

function M:Pause()
    self.is_pause = true
    if self.animator then
        self.animator.speed = 0
    end
    self.bulletFactory:Pause()
end

function M:KeepGoing()
    self.is_pause = false
    if self.animator then
        self.animator.speed = self.anim_speed
    end
    self.bulletFactory:KeepGoing()
end

--嘗試掉落
function M:TryFall(arm_type)
    local next_fall = nil
    if self.is_story_level then
        for k,v in pairs(self.fall) do
            --劇情官咖不掉落達摩
            if v.id ~= 4 then
                local can_fall = RogueLikeHelper.GetRandomTrue(v.rate)
                if can_fall then
                    local pos = self:GetPos()
                    local x = math.random(100,200) / 500
                    local y = math.random(100,200) / 500
                    pos.x = pos.x + x
                    pos.y = pos.y + y 
                    if arm_type == 15 and (v.id == 1 or v.id == 2 or v.id == 3) then
                        next_fall = v
                    end
                    self.goodsMgr:Fall(v.id,pos,1)
                end
            end
        end
    else
        for k,v in pairs(self.fall) do
            if v.id then
                local can_fall = RogueLikeHelper.GetRandomTrue(v.rate)
                if can_fall then
                    local pos = self:GetPos()
                    local x = math.random(100,200) / 500
                    local y = math.random(100,200) / 500
                    pos.x = pos.x + x
                    pos.y = pos.y + y 
                    if arm_type == 15 and (v.id == 1 or v.id == 2 or v.id == 3) then
                        next_fall = v
                    end
                    self.goodsMgr:Fall(v.id,pos,1)
                end
            end
        end
    end

    --多掉落一個
    if next_fall then
        local pos = self:GetPos()
        local x = math.random(100,200) / 500
        local y = math.random(100,200) / 500
        pos.x = pos.x + x
        pos.y = pos.y + y 
        self.goodsMgr:Fall(next_fall.id,pos,1)
    end
end

--嘗試擊退
function M:TryRepel(repel_dis)
    if repel_dis == nil or repel_dis <= 0 then
        return
    end
    local move_dir = -self.move_dir
    local offset = move_dir * (repel_dis - self.resistance)
    local pos = self:GetPos()
    local new_pos = pos + offset
    self.be_rep_pos = new_pos
end

function M:OnUpdate()

    if self.is_pause then
        return
    end

    if not self.is_active then
        return 
    end

    if self.be_rep_pos then
        --擊退
        self:SetPos(self.be_rep_pos)
        self.be_rep_pos = nil
        return
    end

    self:CheckInScreen()

    if self.remote then
        local player_pos = self.player:GetPos()
        local orgin_pos = self.transform.position
        local direction = (player_pos - orgin_pos).normalized
        local dis = RogueLikeHelper.GetDistance(player_pos,orgin_pos)
        if dis <= self.atk_range then
            --是否在攻擊範圍呢
            --準備攻擊
            self.cur_state = StateType.Idle
            self.cur_atk_time = self.cur_atk_time + Time.deltaTime
            if self.cur_atk_time >= 1 then
                local bullet = self.bulletFactory:GetMonsterBullet()
                bullet:SetPos(orgin_pos)
                bullet:SetPlayer(self.player)
                bullet:SetShootDir(direction)
                bullet:SetHeartVal(self.heart)
                bullet:Active()
                self.cur_atk_time = 0
            end
        else
            local new_pos  = orgin_pos + (direction * self.move_speed * Time.deltaTime)
            local new_pos  = orgin_pos + (direction * self.move_speed * Time.deltaTime)
            self.transform.position = new_pos
            self.move_dir = direction
            self.cur_state = StateType.Follow
        end
    else
        local player_pos = self.player:GetPos()
        local orgin_pos = self.transform.position
        local direction = (player_pos - orgin_pos).normalized
        local new_pos  = orgin_pos + (direction * self.move_speed * Time.deltaTime)
        self.transform.position = new_pos
        self.move_dir = direction
        if self.can_heart then
            local is_less = self:CheckDistanceLess(player_pos,0.1)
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
    end
    self:UpdateAnimtorState()
end

function M:UpdateAnimtorState()

    if self.animator == nil then
        return
    end

    if self.cur_state == StateType.Idle then
        self.animator:SetInteger("dir",0)
    else
        local spr = nil
        if math.abs(self.move_dir.x) > math.abs(self.move_dir.y) then
            if self.move_dir.x > 0 then
             if not self.has_right_anim then
                self.animator:SetInteger("dir",3)
                self.transform.localScale = Vector3.New(-1,1,1)
             else
                self.animator:SetInteger("dir",2)
             end
            else
                self.animator:SetInteger("dir",3)
                if not self.has_right_anim then 
                    self.transform.localScale = Vector3.New(1,1,1)
                end
            end
        else
            self.animator:SetInteger("dir",1)
        end
    end
end

--击退
function M:Pepel(dis)
    local pe_dir = -self.move_dir
    local pe_offset = pe_dir * dis
    local orgin_pos = self:GetPos()
    local new_pos = orgin_pos + pe_offset
    self.transform.position = new_pos
    self.is_start_pepel = true
end

--怪物直接死亡
function M:DoDie(arm_type) 
    self.hp = 0
    self.is_active = false
    self.is_die = true
    self.be_rep_pos = false
    self:TryFall(arm_type)
    self.player:AddKillMonster()
    self.player:AddScore(self.mtype,self.level)
    self.go:SetActive(false)
    UpdateBeat:Remove(self.OnUpdate, self)
    local ok = self.parent:Recycle(self.mtype,self.level,self.id)
    if not ok then
        self:Destroy()
    end
end

function M:DoDieDontRec()
    
    self.hp = 0
    self.is_active = false
    self.is_die = true
    self.be_rep_pos = false
    self:TryFall(nil)
    self.player:AddKillMonster()
    self.player:AddScore(self.mtype,self.level)
    self.go:SetActive(false)
    UpdateBeat:Remove(self.OnUpdate, self)
end

--获取上一次伤害的时间
function M:GetLastHitTypeTime(arm_type)
    local val = self.hit_time_list[arm_type]
    if val then
        return val
    end
    return nil
end

--判断是否可以受击
function M:CheckCanHit(arm_type,cd_time)
    if self.is_die then
        return false
    end

    if self.be_rep_pos then
        return false
    end

    local last_hit_time = self:GetLastHitTypeTime(arm_type)
    if last_hit_time then
        local now_time = csharp.DateTime.UtcNow.Ticks
        if now_time and last_hit_time and cd_time then
            if (now_time - last_hit_time) / 10000000  >= cd_time then
                return true
            else
                return false
            end
        end
        
    else
        return true
    end
end

--檢查距離是否小於
function M:CheckDistanceLess(pos,dis)
    local orgin_pos = self:GetPos()
    local cal_dis = Vector3.Distance(orgin_pos,pos)
    if cal_dis <= dis then
        return true
    end
    return false
end

--是否在包围盒内
function M:CheckInPoly(pos)
    local over_lap = self.poly:OverlapPoint(pos)
    return over_lap
end


function M:PauseBullet()
    self.bulletFactory:Pause()
end

function M:KeepBullet()
    self.bulletFactory:KeepGoing()
end

function M:DestoryBullet()
    self.bulletFactory:Destroy()
end

function M:CheckInScreen()
    local pos = self:GetPos()
    local screenPos = self.gameCamera:WorldToScreenPoint(pos)
    screenPos.z = 0
    local worldPos = self.uiCamera:ScreenToWorldPoint(screenPos)
    local radius = self.radius
    local viewportPos = self.uiCamera:WorldToViewportPoint(worldPos)

    if (viewportPos.x >= 0 and viewportPos.x <= 1 and viewportPos.y >= 0 and viewportPos.y <= 1) then
        if self.animator then
            self.animator.enabled = true
        end
        if self.spriteRender then
            self.spriteRender.enabled = true
        end
        return true
    else
        if self.animator then
            self.animator.enabled = false
        end 
        if self.spriteRender then
            self.spriteRender.enabled = false
        end
    end
    return false
end

function M:Destroy()
    self.is_active = false
    UpdateBeat:Remove(self.OnUpdate, self)
    csharp.GameObject.DestroyImmediate(self.go)
    self.bulletFactory:Destroy()
end

return M