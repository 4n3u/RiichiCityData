--ins：武器基类
local BulletFactory = require "UIView/MiniGame/RogueLike/BulletFactory"
local M             = class()

local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(go,arm_type,level,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.transform            = go.transform
    self.arm_type             = arm_type
    self.player               = nil
    self.is_active            = false
    self.gameMap              = nil
    self.monsterMgr           = nil
    self.level                = level
    self.cur_time             = 0
    self.is_auto              = false
    self.arm_icon             = "arm_1"
    self.default_level        = 1

    --属性start
    self.bullet_count         = 1 --子弹数量
    self.base_heart           = 0 --基础伤害
    self.speed                = 0 --速度
    self.cd_time              = 0 --冷却时间
    self.repel                = 0 --击退
    self.heart_delay          = 0 --碰撞延迟
    self.atk_range            = 0 --攻击半径
    self.ballistic_interval   = 0 --弹道间隔
    self.recover              = 0 --每次攻击固定回血
    self.penetrate            = 0 --穿透
    --属性end

    self.atk_effect           = nil
    self.evolution            = 0 --进化所需属性
    self.is_pause             = false
    self.bulletFactory        = BulletFactory.new(go,self)
    self.start_atk            = false
    self.cal_borth            = 0
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:GetBulletFactory()
    return self.bulletFactory
end

function M:Init()
    local elemsBinder = self.elemsBinder

end

function M:GetPos()
    return self.go.transform.position
end

function M:GetArmType()
    return self.arm_type
end

function M:GetBaseHeart()
    return self.base_heart
end

function M:GetRepel()
    return self.repel
end

function M:GetEvolution()
    return self.evolution
end

function M:GetHearDelay()
    return self.heart_delay
end

function M:SetIsActive(flag)
    self.is_active = flag
end

function M:GetIcon()
    return self.arm_icon
end

function M:GetLevel()
    return self.level
end

function M:GetIsActive()
    return self.is_active
end

function M:BindPlayer(player)
    self.player = player
end

function M:BindGameMap(map)
    self.gameMap = map
end

function M:BindMonsterMgr(monsterMgr)
    self.monsterMgr = monsterMgr
end

function M:Pause()
    self.is_pause = true
    self.bulletFactory:Pause()
end

function M:KeepGoing()
    self.is_pause = false
    self.bulletFactory:KeepGoing()
end

function M:Reset()
    self.level = self.default_level
    self:RefreshPro()
    self.is_pause = false
    self:KeepGoing()
    self.bulletFactory:Destroy()
end

--刷新属性
function M:RefreshPro()

    local arm_cfg = RogueLikeHelper.GetArmCfgBy(self.arm_type,self.level)
    local range_add = self.player:GetAtkRangeAdd()
    local keep_add = self.player:GetKeepTimeAdd()
    local heart_add = self.player:GetHeartAdd()

    local cd_time_add = self.player:GetCdTimeAdd() --冷卻加成
    local speed_add,player_speed = self.player:GetBulletSpeedAdd()
    local bullet_add = self.player:GetBulletNumAdd()

    local cur_speed = arm_cfg.speed
    local cur_cd_time = arm_cfg.cd_time 
    local cur_heart = arm_cfg.base_heart
    local cur_keep_time = arm_cfg.keep_time 
    local cur_atk_range = arm_cfg.atk_range
    local cur_bullet_num = arm_cfg.bullet_num

    
    --什麼武器受什麼屬性的影響
    
    local effect_ids = RogueLikeHelper.GetArmAssociationAttr(self.arm_type)
    for k,v in pairs(effect_ids or {}) do
        --傷害
        if v == 1 then
            cur_heart = RogueLikeHelper.roundHalfUp(cur_heart * (1 + heart_add))
        end

        --冷卻時間
        if v == 5 then
            cur_cd_time = cur_cd_time - cur_cd_time * cd_time_add
        end

        --攻擊範圍
        if v == 6 then
            cur_atk_range = cur_atk_range  * (1 +  range_add)
        end

        --飞弹速度
        if v == 7 then
            cur_speed = cur_speed * (1 + speed_add) + player_speed
        end

        --持续时间
        if v == 8 then
            cur_keep_time = cur_keep_time * (1 + keep_add)
        end

        --飛彈數量飞弹数量（固定数值）
        if v == 9 then
            cur_bullet_num = cur_bullet_num + bullet_add
        end
    end

    if arm_cfg then
        self.bullet_count       = cur_bullet_num
        self.base_heart         = cur_heart
        self.speed              = cur_speed
        self.rebound            = arm_cfg.rebound
        self.cd_time            = cur_cd_time
        self.keep_time          = cur_keep_time
        self.heart_delay        = arm_cfg.heart_delay
        self.penetrate          = arm_cfg.penetrate
        self.atk_range          = cur_atk_range
        self.repel              = arm_cfg.repel
        self.ballistic_interval = arm_cfg.ballistic_interval
        self.recover            = arm_cfg.recover
        self.evolution          = arm_cfg.evolution
    end
end

function M:PlayAttackEffect()

    if self.atk_effect then 
        SoundManager.PlayWithPath("roguelike", self.atk_effect, SoundType.UI, false)
    end
end

--等级提升
function M:LevelUp()
    if self.level >= 6 then
        return
    end
    self.level = self.level + 1
    --裡面刷新cd
    self.cur_time = self.cd_time
    self:RefreshPro()
    self:OnLevelUp()
    Event.Brocast(InternalEvt.roguelike_arm_update)
end

--设置武器等级
function M:SetLevel(level)
    self.level = level
    self:RefreshPro()
end

function M:Addition(cfg)
    self:OnAddition(cfg)
end

function M:OnLevelUp()
    log("等级提升：%s",self.level)
end

function M:OnAddition(cfg)
    log("屬性加成 %s",TableUtil.ToString(cfg))
end

function M:OnUpdate()
    if self.is_pause then
        return
    end
    if not self.is_active then
        return
    end
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.cd_time then
        self.cur_time = 0
        self.start_atk = true
        self.cal_borth = 0
        self:Attack()
        self:PlayAttackEffect()
    end
    if self.start_atk then
        self.cal_borth = self.cal_borth + Time.deltaTime
        if self.cal_borth >= self.keep_time then
           self.start_atk = false 
           self:StopAttack()
           self.cal_borth = 0
        else
            self:KeepAttack()
        end
    end
end

function M:GetHeart()
    local res = self.base_heart * self.bullet_count * self.cd_time
    return res
end

function M:GetUpHeart()
    return 0 
end

function M:Attack()    

end

function M:KeepAttack()
    

end

function M:StopAttack()
    
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
    self.bulletFactory:Destroy()
    csharp.GameObject.DestroyImmediate(self.go)
end

return M