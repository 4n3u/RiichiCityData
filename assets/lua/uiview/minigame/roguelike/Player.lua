--ins：player

local TimerTable   = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M            = class()
local cache_vec3   = Vector3.New(0, 0, 0)
local Input        = csharp.Input

local PlayerState = {
    Idle = 1,
    Move = 2
}

local sprite_2_state = {
    IdleDown  = 1,
    IdleLeft  = 2,
    IdleRight = 3,
    MoveDown  = 4,
    MoveLeft  = 5,
    MoveRight = 6,
}

--属性列表
local AttrType = {
    Atk         = 1,  --伤害
    Armor       = 2,  --护甲
    MaxHp       = 3,  --最大生命值
    Recover     = 4,  --恢复
    CdTime      = 5,  --冷却时间
    AtkRange    = 6,  --攻击范围
    BulletSpeed = 7,  --子弹速度
    KeepTime    = 8,  --持续时间
    BulletCount = 9,  --子弹数量
    MoveSpeed   = 10, --移动速度
    PickRange   = 11, --拾取范围
    ExpAdd      = 12, --经验加成
    DaMoAdd     = 13, --达摩加成
    Refresh     = 14, --刷新重选
    MultAdd     = 15, --多属性加成
}

function M:ctor(go,role_id,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.prefabLoader          = PrefabLoader.new()
    self.parent                = parent
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.is_game_start         = false
    self.transform             = go.transform
    self.gameMap               = nil
    self.cur_state             = PlayerState.Idle
    self.arms_list             = {}
    self.move_dir              = Vector3.New(1,0,0)
    self.role_id               = role_id
    self.cur_frame             = 1
    self.max_frame             = 6
    self.cal_frame_time        = 0
    self.game_attr_types       = nil

    --玩家base属性
    self.name                  = "" --角色名
    self.heart                 = 0 --伤害加成
    self.armor                 = 0 --护甲
    self.cd_time               = 0 --冷却时间
    self.keep_time             = 0 --持续时间
    self.atk_range             = 0 --攻击范围
    self.bullet_speed          = 1 --飞弹速度
    self.effect_range          = 1 --效果范围
    self.move_speed            = 4 --移动速度
    self.pick_distance         = 2 --拾取范围
    self.exp_add               = 0 --经验加成
    self.gold_add              = 0 --金币加成
    self.reset                 = 0
    self.bullet_num            = 0 --飞弹数量
    self.hp                    = 100
    self.max_hp                = 100
    self.truely_speed          = 4
    self.recover               = 0
    self.cur_recover_time      = 0
    self.max_exp               = 100
    self.exp                   = 0
    self.level                 = 0
    self.sprite_list           = {}
    self.kill_monster_count    = 0
    self.heartMgr              = nil
    self.is_pause              = false
    self.role_cfg              = nil
    self.exp_2_level           = {}
    self.game_addition_list    = {} --加成信息记录
    self.shop_addition_list    = {} --商店的加成記錄
    self.max_level             = 0
    self.gold_count            = 0  --金幣數量
    self.score                 = 0
    self.difficulty            = 0
    self.ticket_move_dir       = nil

    --升级相关
    self.up_per_level          = 0
    self.up_per_val            = 0
    self.up_max_val            = 0
    self.up_bef_level          = 0
    self.up_add_val            = 0
    self.up_add_list           = {}
    self.up_add_id             = nil
    self.is_mobile             = false
    self.cur_refresh_time      = 0
    self.armMgr                = nil
    self.pick_attr             = {}
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.playerSpr = elemsBinder.sprite
    self.is_mobile = csharp.Application.isMobilePlatform

    --初始化玩家属性
    local config = RogueLikeHelper.GetRoleCfg(self.role_id)
    if config then
        self.hp            = config.hp
        self.max_hp        = config.hp
        self.name          = config.name
        self.heart         = config.heart
        self.armor         = config.armor
        self.cd_time       = config.cd_time
        self.keep_time     = config.keep_time
        self.atk_range     = config.atk_range
        self.bullet_speed  = config.bullet_speed
        self.effect_range  = config.effect_range
        self.move_speed    = config.move_speed
        self.pick_distance = (1 + config.pick_range / 100 ) * self.pick_distance
        self.exp_add       = config.exp_add
        self.gold_add      = config.gold_add
        self.reset         = config.reset
        self.bullet_num    = config.bullet_num
        self.recover       = config.recover
        self.role_cfg      = config
        self.truely_speed  = (1 + config.move_speed / 100 ) * self.truely_speed
    
        ---升级
        local up_attr = config.up_attr
        if up_attr and up_attr.attr then

            self.up_per_level          =  up_attr.per_level
            self.up_per_val            = up_attr.per_add
            self.up_max_val            = up_attr.max_add
            self.up_add_id             = up_attr.attr
        end
    end

    local cfgs = RogueLikeHelper.GetAllExpCfg()
    for k,v in pairs(cfgs or {}) do    
        table.insert(self.exp_2_level,v)
    end
    self.max_level = #cfgs
    self:InitRoleFrame()
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:SetDifficulty(difficulty)
    self.difficulty = difficulty

end

function M:SetArmMgr(mgr)
    self.armMgr = mgr
end

function M:InitAttr(shop_addition_list)

    self.shop_addition_list = shop_addition_list
    if self.shop_addition_list[15] then
        local add_mult = self.shop_addition_list[15].addition
        --伤害
        if self.shop_addition_list[1] then
            local orgin = self.shop_addition_list[1].addition
            self.shop_addition_list[1].addition = orgin + add_mult
        else
            self.shop_addition_list[1] = {
                id = 1,
                level = 0,
                addition = add_mult,
            }
        end

        --飞弹速度
        if self.shop_addition_list[7] then
            local orgin = self.shop_addition_list[7].addition
            self.shop_addition_list[7].addition = orgin + add_mult
        else
            self.shop_addition_list[7] = {
                id = 7,
                level = 0,
                addition = add_mult,
            }
        end

        --持续时间
        if self.shop_addition_list[8] then
            local orgin = self.shop_addition_list[8].addition
            self.shop_addition_list[8].addition = orgin + add_mult
        else
            self.shop_addition_list[8] = {
                id = 8,
                level = 0,
                addition = add_mult,
            }
        end

        --攻击范围
        if self.shop_addition_list[6] then
            local orgin = self.shop_addition_list[6].addition
            self.shop_addition_list[6].addition = orgin + add_mult
        else
            self.shop_addition_list[6] =  {
                id = 6,
                level = 0,
                addition = add_mult,
            }
        end

    end

    local hpadd = self:GetShopAddition(3)
    self.hp = self.hp + RogueLikeHelper.roundHalfUp(self.hp * hpadd)
    self.max_hp = self.hp
end

--獲取商城內的加成
function M:GetShopAddition(id)
    local item = self.shop_addition_list[id]
    if item == nil then
        return 0
    end
    return item.addition
end

--獲取遊戲內的加成
function M:GetGameAddition(id)
    local item = self.game_addition_list[id]
    if item == nil then
        return 0
    end
    return item.addition
end

function M:GetPlayerAddition(id)
    local item = self.up_add_list[id]
    if item == nil then
        return 0
    end
    return item.addition
end


function M:GetPickAddition(id)
    local item = self.pick_attr[id]
    if item == nil then
        return 0 
    end
    return item.addition
end

--添加分数
function M:AddScore(mtype,level,hp)
end

--获取分数
function M:GetScore()
    
    local add_score = 0
    if self.difficulty == 1 then
        add_score = 5
    elseif self.difficulty == 2 then
        add_score = 8
    elseif self.difficulty == 3 then
        add_score = 10
    elseif self.difficulty == 4 then
        add_score = 12
    end
    local m_count  = self:GetKillMonsterCount()
    return m_count * add_score
end

function M:GetGameAddList()
    return self.game_addition_list
end

--添加遊戲buff
function M:PushGameAddition(id)
    local item = self.game_addition_list[id]
    if item == nil then
        local cfg = RogueLikeHelper.GetAttrCfgInGame(id,1)
        local item = {
            id = id,
            level = 1,
            addition = cfg.addition,
        }
        self.game_addition_list[id] = item
    else
        local new_lv = item.level + 1
        local cfg = RogueLikeHelper.GetAttrCfgInGame(id,new_lv)
        item.level = new_lv
        item.addition = cfg.addition
    end
    Event.Brocast(InternalEvt.roguelike_attr_update)
end


function M:PushPlayerAdditionByVal(id,val)
    local item = self.up_add_list[id]
    if item == nil then
        local c_item = {
            id = id,
            addition = val
        }
        self.up_add_list[id] = c_item
    else
        item.addition = item.addition + val
    end
    Event.Brocast(InternalEvt.roguelike_player_upattr)
end


function M:PushPickAdditionVal(attr)
    self.pick_attr = attr
    Event.Brocast(InternalEvt.roguelike_player_upattr)
end

--獲取總的加成
function M:GetAddition(id)
    local shop_add = self:GetShopAddition(id)
    local game_add = self:GetGameAddition(id)
    local player_add = self:GetPlayerAddition(id)
    local pick_add = self:GetPickAddition(id)
    return shop_add + game_add + player_add + pick_add
end

--獲取護甲值
function M:GetArmor()
    --具體值
    local addition = self:GetAddition(AttrType.Armor)
    local back_val = self.armor + addition
    return back_val
end

--獲取移動速度
function M:GetMoveSpeed()
    local addition = self:GetAddition(AttrType.MoveSpeed)
    local back_val = self.truely_speed * (1 + addition)
    return back_val
end

--獲取持續時間加成
function M:GetKeepTimeAdd()
    local addition = self:GetAddition(AttrType.KeepTime)
    return addition
end

--獲取子彈速度加成
function M:GetBulletSpeedAdd()
    local addition = self:GetAddition(AttrType.BulletSpeed)
    return addition,self.bullet_speed
end

function M:GetBulletNumAdd()
    local addition = self:GetAddition(AttrType.BulletCount)
    return addition
end

--獲取冷卻時間加成
function M:GetCdTimeAdd()
    local addition = self:GetAddition(AttrType.CdTime)
    return addition
end

--獲取傷害加成
function M:GetHeartAdd()
    local addition = self:GetAddition(AttrType.Atk)
    return addition 
end

--獲取攻擊範圍加成
function M:GetAtkRangeAdd()
    local addition = self:GetAddition(AttrType.AtkRange)
    return addition
end

function M:GetRefreshTimes()

    local addition = self:GetAddition(AttrType.Refresh)
    local reset_count = self.reset + addition
    return reset_count
end

function M:GetHpAdd()
    local addition = self:GetAddition(AttrType.Recover) + self.recover
    return addition
end

function M:InitRoleFrame()
    --加載資源
    self.sprite_list[sprite_2_state.IdleDown] = {}
    for i = 1, 6 do
        local spr_name = "idle_down_0"..i
        local spr = self.uiResLoaderCmptCache:LoadRogueLikeRoleSpr(self.role_id,spr_name)
        table.insert(self.sprite_list[sprite_2_state.IdleDown],spr)
    end

    self.sprite_list[sprite_2_state.IdleLeft] = {}
    for i = 1, 6 do
        local spr_name = "idle_left_0"..i
        local spr = self.uiResLoaderCmptCache:LoadRogueLikeRoleSpr(self.role_id,spr_name)
        table.insert(self.sprite_list[sprite_2_state.IdleLeft],spr)
    end

    self.sprite_list[sprite_2_state.IdleRight] = {}
    for i = 1, 6 do
        local spr_name = "idle_right_0"..i
        local spr = self.uiResLoaderCmptCache:LoadRogueLikeRoleSpr(self.role_id,spr_name)
        table.insert(self.sprite_list[sprite_2_state.IdleRight],spr)
    end

    self.sprite_list[sprite_2_state.MoveLeft] = {}
    for i = 1, 6 do
        local spr_name = "move_left_0"..i
        local spr = self.uiResLoaderCmptCache:LoadRogueLikeRoleSpr(self.role_id,spr_name)
        table.insert(self.sprite_list[sprite_2_state.MoveLeft],spr)
    end

    self.sprite_list[sprite_2_state.MoveRight] = {}
    for i = 1, 6 do
        local spr_name = "move_right_0"..i
        local spr = self.uiResLoaderCmptCache:LoadRogueLikeRoleSpr(self.role_id,spr_name)
        table.insert(self.sprite_list[sprite_2_state.MoveRight],spr)
    end
    self.sprite_list[sprite_2_state.MoveDown] = self.sprite_list[sprite_2_state.IdleDown]
end

function M:GetRoleCfg()
    return self.role_cfg
end

function M:SetHeartMgr(mgr)
    self.heartMgr = mgr
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetGameMap(game_map)
    self.gameMap = game_map
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:GetPickDistance()
    local addition = self:GetAddition(AttrType.PickRange)
    local res = RogueLikeHelper.roundHalfUp(self.pick_distance * (1 + addition))
    return res
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:AddHp(add_hp)
    self.hp = math.min(self.max_hp,self.hp + add_hp) 
    SoundManager.PlayWithPath("roguelike", "rec_hp", SoundType.UI, false)
end

function M:AddGold(add_gold)
    self.gold_count = self.gold_count + add_gold
end

function M:GetGoldCount()
    return self.gold_count
end

function M:GetLastGoldCount()
    local add = self:GetAddition(AttrType.DaMoAdd)
    return RogueLikeHelper.roundHalfUp(self.gold_count  * (1 + add))
end

function M:GetHp()
    return self.hp
end

function M:GetExp()
    return self.exp
end

function M:GetMaxExp()
    return self.max_exp
end

function M:GetMaxHp()
    return self.max_hp
end

function M:GetLevel()
    return self.level
end

function M:GetHpSpr()
    
    local elemsBinder = self.elemsBinder
    return elemsBinder.hp
end

function M:GetKillMonsterCount()
    return self.kill_monster_count
end

function M:AddExp(exp)
    local addition = self:GetAddition(AttrType.ExpAdd)
    local add_exp = RogueLikeHelper.roundHalfUp(exp * (1 + addition))
    self.exp = self.exp + add_exp
    local new_level = self.level
    for i = self.level + 1,self.max_level do
        local cfg = self.exp_2_level[i]
        if self.exp >= cfg.total_exp then
            new_level = cfg.level
        end
    end

    if self.level ~= new_level then        
        --判断是否升级
        if new_level - self.up_bef_level >= self.up_per_level then
            if self.up_add_val < self.up_max_val then
                self:PushPlayerAdditionByVal(self.up_add_id,self.up_per_val)
                self.up_add_val = self.up_add_val + self.up_per_val
                self.up_bef_level = new_level
            end
        end
    end
    self.level = new_level
end

function M:AddKillMonster()

    if self.hp <= 0 then
        return
    end

    self.kill_monster_count = self.kill_monster_count + 1
end

--受傷
function M:Heart(heart_val)
    if self.hp <= 0 then
        return
    end
    local pos = self:GetPos()
    local arom = self:GetArmor()
    local truely_heart = heart_val - arom 
    truely_heart = math.max(0,truely_heart)
    self.heartMgr:GenWhiteHeartTxt(pos,truely_heart)
    self.hp = self.hp - truely_heart
    if self.hp <= 0 then
        --玩家死亡
        Event.Brocast(InternalEvt.roguelike_player_die)
    end
    SoundManager.PlayWithPath("roguelike", "player_hit", SoundType.UI, false)
end

--是否能受傷
function M:CheckCanHeart()
    local can_heart = false
    return can_heart
end

function M:SetMoveDir(ticket_move_dir)
    self.ticket_move_dir = ticket_move_dir
end

function M:OnUpdate()

    if self.is_pause then
        return
    end

    if not self.is_game_start then
        return
    end

    local move_dir = nil
    if self.is_mobile then
        if self.ticket_move_dir then
            move_dir = Vector3.New(self.ticket_move_dir.x,self.ticket_move_dir.y,0).normalized
        end
    else
        --Axis
        local horizontal = Input.GetAxisRaw("Horizontal")
        local vertical = Input.GetAxisRaw("Vertical")
        --移动
        move_dir = Vector3.New(horizontal, vertical, 0).normalized
    end
    if move_dir then
        
        if (move_dir.magnitude >= 0.1) then
            self.cur_state = PlayerState.Move      
            self.move_dir = move_dir  
            local pos = self:GetPos()
            local move_speed = self:GetMoveSpeed()
            local add_pos = move_dir * move_speed * Time.deltaTime
            local new_pos = pos + add_pos
            new_pos = self.gameMap:GetPlayerMoveBoundPos(new_pos)
            self.transform.position = new_pos
        else
            self.cur_state = PlayerState.Idle
        end
    end

    self.cal_frame_time = self.cal_frame_time + Time.deltaTime
    if self.cal_frame_time >= 0.15 then
        self.cal_frame_time = 0
        self.cur_frame = self.cur_frame + 1
        if self.cur_frame > 6 then
            self.cur_frame = 1
        end
    end

    --待機
    if self.cur_state == PlayerState.Idle then
        local spr = nil
        if math.abs(self.move_dir.x) > math.abs(self.move_dir.y) then
            if self.move_dir.x > 0 then
                spr = self.sprite_list[sprite_2_state.IdleRight][self.cur_frame]
            else
                spr = self.sprite_list[sprite_2_state.IdleLeft][self.cur_frame]
            end
        else
            spr = self.sprite_list[sprite_2_state.IdleDown][self.cur_frame]
        end
        self.playerSpr.sprite = spr
    else
        local spr = nil
        if math.abs(self.move_dir.x) > math.abs(self.move_dir.y) then
            if self.move_dir.x > 0 then
                spr = self.sprite_list[sprite_2_state.MoveRight][self.cur_frame]
            else
                spr = self.sprite_list[sprite_2_state.MoveLeft][self.cur_frame]
            end
        else
            spr = self.sprite_list[sprite_2_state.MoveDown][self.cur_frame]
        end
        self.playerSpr.sprite = spr
    end

    --生命回復
    self.cur_recover_time = self.cur_recover_time + Time.deltaTime
    if self.cur_recover_time >= 1 then
        local rec = self:GetHpAdd()
        self.hp = self.hp + rec
        local cal_hp = math.min(self.max_hp,self.hp)
        self.hp = cal_hp
        self.cur_recover_time = 0
    end
end


function M:GetMoveDir()
    return self.move_dir
end

function M:GetMoveDirIsHor()
    if math.abs(self.move_dir.x) > math.abs(self.move_dir.y) then
        return true
    else
        return false
    end
end

function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end

function M:Append(arm)
    table.insert(self.arms_list,arm)
end

function M:StartGame()
    self.is_game_start = true
end

function M:Restart()
    UpdateBeat:Remove(self.OnUpdate, self)
    self:SetPos(Vector3.New(0,0,0))
    self.is_game_start = true 
    self.is_pause = false
    self.exp_2_level = {}
    self.game_addition_list = {}
    self.pick_attr = {}
    self.max_level = 0
    self.gold_count = 0  --金幣數量
    self.kill_monster_count = 0
    self.exp = 0
    self.level = 0
    self.score = 0
    self.up_bef_level          = 0
    self.up_add_val            = 0
    self.up_add_list           = {}
    self.cur_refresh_time      = 0
    self:Init()
end

--随机返回没有满级的属性
function M:GetRandomAttrs()
    self.cur_refresh_time = self.cur_refresh_time + 1
    local base_attr = {}
    local count = 0
    for k,v in pairs(self.game_addition_list or {}) do
        count = count + 1
        local max_level = RogueLikeHelper.GetAttrMaxLevelInGame(v.id)
        if v.level < max_level then
            local new_level = v.level + 1
            local cfg = RogueLikeHelper.GetAttrCfgInGame(v.id,new_level)
            table.insert(base_attr,{type = 2,val = v.id,old_val = v.addition,new_val = cfg.addition,is_new = false,level = v.level})
        end
    end

    if count >= 4 then
        local res_attrs = RogueLikeHelper.GetRandomUnFallBack(base_attr,3)
        return res_attrs
    end

    local attr = {}
    if self.game_attr_types == nil then
        self.game_attr_types = RogueLikeHelper.GetAttrCfgTypesInGame()
    end
    for k,id in pairs(self.game_attr_types or {}) do
        local cache_item = self.game_addition_list[id]
        if cache_item then
            local max_lv = RogueLikeHelper.GetAttrMaxLevelInGame(id)
            if cache_item.level < max_lv then
                local new_level = cache_item.level + 1
                local cfg = RogueLikeHelper.GetAttrCfgInGame(id,new_level)
                table.insert(attr,{type = 2,val = id ,old_val = cache_item.addition,new_val = cfg.addition,is_new = false,level = cache_item.level})
            end
        else
            local cfg = RogueLikeHelper.GetAttrCfgInGame(id,1)
            table.insert(attr,{val = id,type = 2,old_val = 0,new_val = cfg.addition,is_new = true,level = 0})
        end
    end
    local attrs = RogueLikeHelper.GetRandomUnFallBack(attr,3)

    local evo_attr_item = nil
    if self.cur_refresh_time <= 1 then

        if self.difficulty == 1 or self.difficulty == 2 then
            local arms_list = self.armMgr:GetArmList() or {}
            local arm = arms_list[1]
            if arm then
                local attr_evo = arm:GetEvolution()
                local cfg = RogueLikeHelper.GetAttrCfgInGame(attr_evo,1)
                if cfg then
                    local item = {
                        val = attr_evo,
                        type = 2,
                        old_val = 0,
                        new_val = cfg.addition,
                        level = 0,
                        is_new = true
                    }
                    evo_attr_item = item
                end
            end
        end
    end
    return attrs,evo_attr_item
end

function M:GetTotalAttrs()
    local res = {}
    for k,v in pairs(self.game_addition_list or {}) do
        local item = {
            type = 2,
            id = k,
            level = v.level
        }
        table.insert(res,item)
    end
    return res
end

function M:Destroy()
    
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M