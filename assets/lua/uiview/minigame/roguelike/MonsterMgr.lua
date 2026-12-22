--ins：monster mgr

local TimerTable   = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local Monster      = require "UIView/MiniGame/RogueLike/Monster"
local BossFox      = require "UIView/MiniGame/RogueLike/BossFox"
local BossJiuWei   = require "UIView/MiniGame/RogueLike/BossJiuWei"
local M            = class()

--怪物实例
local MonsterInClass = {
    [1]  = Monster,
    [2]  = Monster,
    [3]  = Monster,
    [4]  = Monster,
    [5]  = Monster,
    [6]  = Monster,
    [7] = BossFox,
    [8] = BossJiuWei,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.prefabLoader          = PrefabLoader.new()
    self.parent                = parent
    self.container             = nil
    self.id                    = nil
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.monster_list          = {}
    self.monster_temps         = {} --怪物模板
    self.free_monster_list     = {} --monster对象池
    self.spawn_idx             = 0
    self.player                = nil
    self.goodsMgr              = nil
    self.level_cfg             = nil
    self.cur_time              = 0
    self.total_run_time        = 0
    self.keep_cfg              = nil
    self.heartMgr              = nil
    self.armMgr                = nil
    self.gameMap               = nil
    self.is_pause              = false 
    self.is_last_wave          = false  ---是否最後一波
    self.level                 = nil
    self.is_story_level        = false
    self.difficulty            = 1
    self.show_boss_tip         = false
    self.show_boos_tip_count   = 0 
    self.show_boss_tip_time    = 0
    self.is_game_over          = false
    self.gameCamera            = nil
end

function M:SetGameCamera(c)
    self.gameCamera = c
end

function M:GetGameCamera()
    return self.gameCamera
end

function M:InitGame(level,difficulty)
    local elemsBinder = self.elemsBinder
    self.container = elemsBinder.go.transform
    self.level = level
    self.difficulty = difficulty
    local config = RogueLikeHelper.GetLevelCfg(level,difficulty)
    if config then
        --保持的配置
        self.level_cfg = config
        self.keep_cfg = self.level_cfg[1]
        self.is_story_level = config[1].story_level == 1
    else
        local config = RogueLikeHelper.GetLevelCfg(level,1)
        self.level_cfg = config
        self.keep_cfg = self.level_cfg[1]
    end
    --创建怪物
    self:TryReplenishMonster()
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:GetDiff()
    return self.difficulty
end

function M:GetIsStoryLevel()
    return self.is_story_level
end

function M:GetIsLastRound()
    return self.is_last_round
end

function M:OnUpdate()

    if self.is_pause then
        return
    end

    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= 1 then
        local last_time = self.keep_cfg.time
        self.total_run_time = self.total_run_time + 1
        local last_keep = nil
        for k,v in pairs(self.level_cfg or {}) do
            if self.total_run_time >= v.time then
                last_keep = v
                if k == #self.level_cfg then
                    self.is_last_wave = true
                end
            end
        end
        self.keep_cfg = last_keep
        self:TryReplenishMonster()

        if self.is_last_wave and self.show_boos_tip_count <= 0 then
            self.show_boos_tip_count = self.show_boos_tip_count + 1
            Event.Brocast(InternalEvt.roguelike_boss_tip,true)
            self.show_boss_tip = true
            self.show_boss_tip_time = 0
        end
        self.cur_time = 0
    end

    if self.show_boss_tip then
        self.show_boss_tip_time = self.show_boss_tip_time + Time.deltaTime
        if self.show_boss_tip_time >= 1 then
            self.show_boss_tip_time = 0
            self.show_boss_tip = false
            Event.Brocast(InternalEvt.roguelike_boss_tip,false)
        end
    end

    --最後一波怪
    if self.is_last_wave then
        local is_rep_ok = true
        for i = 1,6 do
            local v = self.keep_cfg["waves"..i]
            if v and v.id then
                local monster_cfg = RogueLikeHelper.GetMonsterCfg(v.id,v.level)
                if monster_cfg and monster_cfg.jingying == 1 then
                    local m_count = self:GetMonsterCountByType(v.id,v.level)
                    local rep_count = v.count - m_count
                    if rep_count > 0 then
                        is_rep_ok = false
                        break
                    end
                end
            end
        end

        if is_rep_ok then
            --判斷怪物是不是死完了
            local count = 0 
            for i = 1,6 do
                local m_count = self:GetJingYingCount(i)
                count = count + m_count
            end

            --判斷boss是否不是死亡了
            local boss1 = self:GetMonstersByType(7)
            local boss2 = self:GetMonstersByType(8)
            count = count + #boss1 + #boss2
            if count <= 0 then
                --遊戲結束
                Event.Brocast(InternalEvt.roguelike_game_pass)
                ---@type DreamFoxModel
                local dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
                dreamFoxModel:OnPassGame(self.level)
                self.is_game_over = true
            end
        end
    end
end

function M:RefreshGenTime()
    self.gen_time = os.time()
end

--重开
function M:Restart()
    self.cur_time = 0
    self.is_last_wave = false
    self.is_pause = false
    self.total_run_time = 0
    --销毁所有怪物
    for k,list in pairs(self.monster_list or {}) do
        for _,m in pairs(list or {} ) do
           m:Destroy()
        end
    end

    --销毁
    for k,list in pairs(self.free_monster_list or {}) do
        for _,m in pairs(list or {}) do
            m:Destroy()
        end
    end

    self.show_boos_tip_count = 0
    self.show_boss_tip = false
    self.show_boss_tip_time = 0
    self.free_monster_list = {}
    self.monster_list = {}
    self.keep_cfg = self.level_cfg[1]
    self.is_game_over = false
    self:TryReplenishMonster()
    Event.Brocast(InternalEvt.roguelike_boss_tip,false)
end

function M:Pause()
    self.is_pause = true
    for k,list in pairs(self.monster_list or {}) do
        for _,m in pairs(list or {}) do
            m:Pause()
        end
    end

    for k,list in pairs(self.free_monster_list or {}) do
        for _,m in pairs(list or {}) do
            m:PauseBullet()
        end
    end
end

function M:KeepGoing()
    self.is_pause = false
    for k,list in pairs(self.monster_list or {}) do
        for _,m in pairs(list or {}) do
            m:KeepGoing()
        end
    end

    for k,list in pairs(self.free_monster_list or {}) do
        for _,m in pairs(list or {}) do
            m:KeepGoing()
        end
    end
end

function M:SetGameMap(map)
    self.gameMap = map
end

function M:GetGameMap()
    return self.gameMap
end

function M:SetHeartMgr(mgr)
    self.heartMgr = mgr
end

function M:GetHeartMgr()
    return self.heartMgr
end

function M:SetArmMgr(mgr)
    self.armMgr = mgr
end

function M:GetArmMgr()
    return self.armMgr
end

function M:SetLevelCfg(level_cfg)
    self.level_cfg = level_cfg
end

function M:SetPlayer(player)
    self.player = player
end

function M:SetGoodsMgr(mgr)
    self.goodsMgr = mgr
end

function M:CreateMonster(monster_type,level,pos)

    
    local key = string.format("%s_%s",monster_type,level)
    local list = self.free_monster_list[key]
    if list and list[1] then
        local monster_ins = list[1]
        table.remove(list,1)
        if self.monster_list[monster_type] == nil then
            self.monster_list[monster_type] = {}
        end
        table.insert(self.monster_list[monster_type],monster_ins)
        monster_ins:Init()
        monster_ins:SetPos(pos)
        monster_ins:Active(true)
        if self.is_pause then
            monster_ins:Pause()
        end
        return monster_ins
    else
        local go = self:GetMonsterGo(monster_type,level)
        if go == nil then
            return
        end
        local m_cfg = RogueLikeHelper.GetMonsterCfg(monster_type,level)
        local monster_id = self:GetMonsterId()
        local ins_class = MonsterInClass[monster_type]
        local monster_ins = ins_class.new(go,monster_type,monster_id,level,self)
        monster_ins:SetPos(pos)
        monster_ins:SetPlayer(self.player)
        monster_ins:SetGameMap(self.gameMap)
        monster_ins:Init()

        --精英
        if m_cfg.jingying == 1 then
            monster_ins:SetJingYing(true)
        else
            monster_ins:SetJingYing(false)
        end

        if self.monster_list[monster_type] == nil then
            self.monster_list[monster_type] = {}
        end
        table.insert(self.monster_list[monster_type],monster_ins)
        monster_ins:Active(true)

        if self.is_pause then
            monster_ins:Pause()
        end

        return monster_ins
    end
end

--移除怪物
function M:RemoveMonsterById(mtype,id)
    local item = nil
    local monsters = self.monster_list[mtype]
    for k,v in ipairs(monsters or {}) do
        local f_id = v:GetId()
        if f_id == id then
            table.remove(monsters,k)
            item = v
            break
        end
    end
    return item
end

function M:GetMonsterId()
    self.spawn_idx = self.spawn_idx + 1
    return self.spawn_idx
end

--獲取怪物go
function M:GetMonsterGo(monster_type,level)
    --创建实例
    local is_jingying = false
    local monster_cfg = RogueLikeHelper.GetMonsterCfg(monster_type,level)
    local key = string.format("%s_%s",monster_type,level)
    local temp_go = self.monster_temps[key]
    local go = nil
    if temp_go == nil then
        local pf_name = "Monster"..monster_type
        if monster_cfg.jingying == 1 then
            pf_name = pf_name.."_red"
            is_jingying = true
        end
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
        self.monster_temps[key] = prefab
        temp_go = prefab
    end
    local go = FunctionUtil.newObject(temp_go,self.container)
    go.transform.position = Vector3.New(0,0,0)
    return go
end

function M:GetMonstersByType(m_type)
    local find_list = self.monster_list[m_type] or {}
    return find_list
end

function M:GetMonsterById(monster_type,id)
    local monsters = self.monster_list[monster_type]
    for k,v in pairs(monsters or {}) do
        if v:GetId() == id then
            return v
        end
    end
    return nil
end

--从近到远返回怪物列表
function M:GetMonsterListByDistace()

    local link_monsters = {}
    for k,list in pairs(self.monster_list or {}) do
        for k,v in pairs(list or {}) do
            table.insert(link_monsters,v)
        end
    end

    table.sort(link_monsters,function (a,b)
        local dis_a = a:GetDistance()
        local dis_b = b:GetDistance()
        return dis_a < dis_b
    end)
    return link_monsters
end

--返回最近的一个monster
function M:GetNearPlayerMonster()
    local list = self:GetMonsterListByDistace() or {}
    return list[1],list
end

--获取一个怪的相邻最近的怪
function M:GetMonsterNearMonster(monster)
    local id = monster:GetId()
    local pos = monster:GetPos()
    local near_monster = nil
    local min_dis = 100

    local link_monster = {}
    for k,list in pairs(self.monster_list or {}) do
        for _,m in pairs(list or {}) do
            table.insert(link_monster,m)
        end
    end    
    
    for k,v in pairs(link_monster or {}) do
        if v:GetId() ~= id then
            local m_pos = v:GetPos()
            local dis = RogueLikeHelper.GetDistance(pos,m_pos)
            if dis < min_dis then
                min_dis = dis
                near_monster = v
            end
        end
    end
    return near_monster
end

--获取最近的怪的方向
function M:GetNearMonsterDirection(origin_pos)
    local monster = self:GetNearPlayerMonster()
    if monster == nil then
        return 
    end
    local pos = monster:GetPos()
    local dir = RogueLikeHelper.GetDir(pos,origin_pos)
    return dir
end

--攻击这个范围内的怪
function M:GetMonsterInPolygons(polys)
    local res_list = {}
    for k,v in pairs(polys or {}) do
        for _,list in pairs(self.monster_list or {}) do
            for _,m in pairs(list or {}) do
                local m_pos = m:GetPos()
                if v:OverlapPoint(m_pos) then
                    table.insert(res_list,m)
                end
            end
        end
    end
    return res_list
end

--返回一个范围半径的怪
function M:GetRadiusMonsters(pos,radius)
    local back_list = {}
    for k,list in pairs(self.monster_list or {}) do
        for _,v in pairs(list or {}) do
            local m_pos = v:GetPos()
            local dis = RogueLikeHelper.GetDistance(m_pos,pos)
            if radius >= dis then
                table.insert(back_list,v)
            end
        end
    end
    return back_list
end

--返回距离pos小于dis的怪物列表
function M:GetMonsterByPos(pos,bullet_radius)

    local back_list = {}
    for k,list in pairs(self.monster_list or {}) do
        for k,v in pairs(list or {}) do
            local m_pos = v:GetPos()
            local min_dis = v:GetRadius() + bullet_radius
            local dis = RogueLikeHelper.GetDistance(m_pos,pos)
            if dis <= min_dis then
                table.insert(back_list,v)
            end
        end
    end
    return back_list
end

--返回一个怪物的方向范围
function M:GetNearMonsterDir(pos,deg)
    local list = {
        Vector3.New(0.5,0.3,0),
        Vector3.New(0.5,0.5,0),
        Vector3.New(0.5,0.7,0),
        Vector3.New(0.5,0.9,0)
    }
    return list
end

--返回怪物的聚集點方向n個
function M:GetMonsterGatherDir(pos,count,radius)
    local back_res = self:GetMonsterGatherPos(count,radius)
    local back_dir = {}
    for k,m_pos in pairs(back_res or {}) do
        local dir = RogueLikeHelper.GetDir(pos,m_pos)
        table.insert(back_dir,dir)
    end
    return back_dir
end

--返回怪物的聚集點位置n個
function M:GetMonsterGatherPos(count,radius)
    local back_res = {}
    local maxCount = 0
    local mid_list = {}
    local link_monster = {}
    for k,list in pairs(self.monster_list or {}) do
        for _,v in pairs(list or {} ) do
            table.insert(link_monster,v)
        end
    end

    --遍歷所有怪
    for _,m in pairs(link_monster or {}) do
        local jihe = 0
        local count = 0
        local m_pos1 = m:GetPos()
        for _,mc in pairs(link_monster or {}) do
            local m_pos2 = mc:GetPos()
            local m_id = mc:GetId()
            local dis = RogueLikeHelper.GetDistance(m_pos1,m_pos2)
            if dis <= radius then
                count = count + 1
                jihe = jihe + m_id
            end     
        end

        if count > 0 then
            local item = {
                count = count,
                position = m_pos1,
            }
            local key = jihe + count
            mid_list[key] = item
        end
    end

    --整理
    local cal_list = {}
    for k,v in pairs(mid_list or {}) do
        table.insert(cal_list,v)
    end

    --排序
    table.sort(cal_list,function (a,b)
        return a.count > b.count
    end)

    if #cal_list > 0 then
        --循環取值
        local idx = 0
        for i = 1,count do
            idx = idx + 1
            if idx >= #cal_list then
                idx = 1
            end
            local pos = cal_list[idx].position
            table.insert(back_res,pos)
        end
    end

    return back_res
end

--返回怪物生成的count個坐標位置
function M:GetGenMonsterPos(radius,count)
    local pos_list = {}
    return pos_list
end

--返回某個怪物類型的數量
function M:GetMonsterCountByType(monster_type,level)
    local monsters = self.monster_list[monster_type] or {}
    local count = 0
    for k,v in pairs(monsters or {}) do
        if v:GetLevel() == level then
            count = count + 1 
        end
    end
    return count
end

function M:GetMonsterCountByTypeUpperLevel(monster_type,level)
    local monsters = self.monster_list[monster_type] or {}
    local count = 0
    for k,v in pairs(monsters or {}) do
        if v:GetLevel() >= level then
            count = count + 1 
        end
    end
    return count
end

function M:GetJingYingCount(monster_type)
    local monsters = self.monster_list[monster_type] or {}
    local count = 0
    for k,v in pairs(monsters or {}) do
        if v:GetJingYing() then
            count = count + 1
        end
    end
    return count
end


--嘗試補充怪物
function M:TryReplenishMonster()

    local gen_list = {}
    for i = 1,6 do
        local v = self.keep_cfg["waves"..i]
        if v and v.id then
            local m_count = self:GetMonsterCountByType(v.id,v.level)
            local rep_count = v.count - m_count
            if rep_count > 0 then
                local item = { id = v.id,count = rep_count,level = v.level }
                table.insert(gen_list,item)
            end
        end
    end
    --補充怪物
    local player_pos = self.player:GetPos()
    for k,v in pairs(gen_list or {}) do
        for i = 1,v.count do
            local gen_pos = nil
            --嘗試10次
            for x = 1,40 do
                local pos = RogueLikeHelper.GetRandomPosInCircle(i)
                pos = pos * 10
                gen_pos = pos + player_pos
                local is_in_map = self.gameMap:CheckInMapInner(gen_pos)
                if is_in_map then
                    break
                else
                    gen_pos = nil
                end
            end

            if gen_pos then 
                local level = v.level
                local m_type = v.id
                self:CreateMonster(m_type,level,gen_pos)
            else
                for x = 1,40 do
                    local pos = RogueLikeHelper.GetRandomPosInCircle(i)
                    pos = pos * 5
                    gen_pos = pos
                    local is_in_map = self.gameMap:CheckInMapInner(gen_pos)
                    if is_in_map then
                        break
                    else
                        gen_pos = nil
                    end
                end

                if gen_pos then
                    local level = v.level
                    local m_type = v.id
                    self:CreateMonster(m_type,level,gen_pos)
                end
            end
        end
    end
end


--获取两个向量区间的怪物列表
function M:GetDirMonsters(dira,dirb)

end

--杀死全地图的怪物
function M:KillAllMonsters()
    for k,list in pairs(self.monster_list or {}) do
        for _,m in pairs(list or {}) do
            if m.is_active then
                m:DoDieDontRec()
            end
        end
    end
    self.monster_list = {}
end

function M:Recycle(monster_type,level,id)
    local item = self:RemoveMonsterById(monster_type,id)
    local key = string.format("%s_%s",monster_type,level)
    if item then
        if self.free_monster_list[key] == nil then
            self.free_monster_list[key] = {}
        end
        table.insert(self.free_monster_list[key],item)
        return true
    end
    return false
end

function M:SetTotalTime(time)
    self.total_run_time  = time
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
    for type,list in pairs(self.monster_list or {}) do
        for k,v in pairs(list or {}) do
            v:Destroy()
        end
    end
    for type,list in pairs(self.free_monster_list or {}) do
        for k,v in pairs(list or {}) do
            v:Destroy()
        end
    end
    self.free_monster_list = {}
    self.monster_list = {}
end

return M