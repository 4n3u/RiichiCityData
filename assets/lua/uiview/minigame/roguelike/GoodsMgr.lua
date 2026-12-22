--ins：goods mgr
--管理掉落

local Goods      = require "UIView/MiniGame/RogueLike/Goods"
local M          = class()
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.parent                = parent
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.container             = nil
    self.free_goods_go         = {}
    self.goods_temps           = {}
    self.fall_goods_list       = {}
    self.monsterMgr            = nil
    self.goods_idx             = 0
    self.player                = nil
    self.pick_list             = {}
    self.fall_list             = {}
    self.is_active             = false
    self.is_pause              = false
    self.free_goods_list       = {}
    self.game_time             = 0
    self.cur_time              = 0
    self.level                 = 0
    self.diff                  = 0
    self.gameMap               = nil
    self.pick_c_time           = 0
    self.pick_keep_time        = 0
    self.is_game_over          = false
    self:Init()
end


function M:Init()
    local elemsBinder = self.elemsBinder
    self.container = elemsBinder.go.transform
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:SetPlayer(player)
    self.player = player
end

function M:GetPlayer()
    return self.player
end

function M:SetGameMap(map)
    self.gameMap = map
end

function M:SetMonsterMgr(mgr)
    self.monsterMgr = mgr
end

function M:OnUpdate()

    if self.is_pause then
        return
    end

    if not self.is_active then
        return
    end

    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= 1 then
        self.cur_time = 0
        self.game_time = self.game_time + 1
        local kill_monster = self.player:GetKillMonsterCount()
        for k,v in pairs(self.fall_list or {}) do
            if not v.fall_ald then
                if self.game_time >= v.time and kill_monster >= v.kill_monster then
                    --掉落
                    local player_pos = self.player:GetPos()
                    --開始掉落
                    if v.falls and v.falls.id then
                        local fall_pos = nil
                        for _ = 1,20 do
                            local rd_pos = RogueLikeHelper.GetRandomPosInCircle(_)
                            rd_pos = rd_pos * v.fall_radius
                            fall_pos = rd_pos + player_pos
                            local in_game = self.gameMap:CheckInMap(fall_pos)
                            if in_game then
                                break
                            else
                                fall_pos = nil
                            end
                        end
                        if fall_pos == nil then
                            for _ = 1,20 do
                                local rd_pos = RogueLikeHelper.GetRandomPosInCircle(_)
                                rd_pos = rd_pos * v.fall_radius / 2
                                fall_pos = rd_pos + player_pos
                                local in_game = self.gameMap:CheckInMap(fall_pos)
                                if in_game then
                                    break
                                else
                                    fall_pos = nil
                                end
                            end
                        end

                        if fall_pos == nil then
                            fall_pos = player_pos
                        end

                        if v.falls.id == 9 then
                            CommonHelper.ShowTips(i18NStr.act_3anniv_game_tip_046)
                        end
                        self:Fall(v.falls.id,fall_pos,1)
                        v.fall_ald = true
                    end
                    break
                end
            end
        end
    end

    if self.pick_keep_time > 0 then        
        self.pick_c_time = self.pick_c_time + Time.deltaTime
        if self.pick_c_time >= self.pick_keep_time then
            self.player:PushPickAdditionVal({})
            self.pick_c_time = 0
            self.pick_keep_time = 0
        end
    end
end

--設置掉落
function M:SetFall(level,diff)
    self.level = level
    self.diff = diff
    self.fall_list = {}
    local back_list = RogueLikeHelper.GetFallCfg(level,diff)
    for k,v in pairs(back_list or {}) do
        local item = TableUtil.CloneTable(v)
        item.fall_ald = false --是否已經掉落
        table.insert(self.fall_list,item)
    end
end

--掉落
function M:Fall(id,pos,bei)
    local item = self.free_goods_list[1]
    if item then
        item:Refresh(id)
        item:SetPos(pos)
        item:SetActive(true)
        table.insert(self.fall_goods_list,item)
        table.remove(self.free_goods_list,1)
    else
        local go = self:GetGoodsGo()
        if go == nil then
            return
        end
        local gen_id = self:GetGoodsId()
        local goods = Goods.new(go,id,gen_id,self.uiResLoaderCmptCache,self)
        goods:Init()
        goods:SetPos(pos)
        goods:SetAddBei(bei)
        table.insert(self.fall_goods_list,goods)
    end
end

--捡起
function M:Pick(pick_cfg,add_bei)


    local id = pick_cfg.id
    if self.pick_list[id] == nil then
        self.pick_list[id] = {
            count = 0
        }
    end

    local orgin_count = self.pick_list[id].count
    local new_count = orgin_count + 1
    self.pick_list[id].count = new_count

    --效果
    self.player:AddExp(pick_cfg.add_exp * add_bei)
    self.player:AddHp(pick_cfg.add_hp)
    self.player:AddGold(pick_cfg.add_gold)

    if pick_cfg.id == 7 then
        --吸取地图内所有经验球
        self:PickAllExpGoods()
    end

    if pick_cfg.id == 8 then
        --使满足条件的武器超进化
        Event.Brocast(InternalEvt.roguelike_level_up,nil,true)
    end 
    
    if pick_cfg.id == 9 then
        --灵火
        --特殊剧情关卡中精英怪掉落，玩家拾取时击杀当前屏幕内所有怪物
        Event.Brocast(InternalEvt.roguelike_game_pickfire,self.level)
        ---@type DreamFoxModel
        local dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
        dreamFoxModel:OnPickFire(self.level)
        self.monsterMgr:KillAllMonsters()
    end

    if pick_cfg.id == 5 then
        local attrs = {
            [7] = {
                id = 7,
                addition = pick_cfg.speed_add,
            },
            [1] = {
                id = 1,
                addition = pick_cfg.heart_add,
            },
            [6] = {
                id = 6,
                addition = pick_cfg.range_add
            },
        }
        self.pick_c_time = 0
        self.pick_keep_time = pick_cfg.keep_time
        self.player:PushPickAdditionVal(attrs)
    end


    if self.level == 5 then
        if self.pick_list[9] then
            if self.pick_list[9].count >= 2 then
                --游戏通关
                Event.Brocast(InternalEvt.roguelike_game_pass)
                ---@type DreamFoxModel
                local dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
                dreamFoxModel:OnPassGame(self.level)
                self.is_game_over = true
            end
        end
    end

    if self.level == 6 then
        if self.pick_list[9] then
            if self.pick_list[9].count >= 3 then
                --游戏通关
                Event.Brocast(InternalEvt.roguelike_game_pass)
                ---@type DreamFoxModel
                local dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
                dreamFoxModel:OnPassGame(self.level) 
                self.is_game_over = true
            end
        end
    end


    SoundManager.PlayWithPath("roguelike", "pick_goods", SoundType.UI, false)
end

function M:PickAllExpGoods()
    for k,g in pairs(self.fall_goods_list or {}) do
        if g.is_active and g.start_pick == false and (g.id == 1 or g.id == 2 or g.id == 3) then
            g:Pick()
        end
    end
end

--获取某个掉落的数量
function M:GetPickGoodsCount(id)
    local item = self.pick_list[id]
    if item == nil then
        return 0
    end
    return item.count
end

--創建掉落的id
function M:GetGoodsId()
    self.goods_idx = self.goods_idx + 1
    return self.goods_idx
end

function M:GetGoodsGo()
    local pf_name = "Goods"
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
    local go = FunctionUtil.newObject(prefab)
    return go
end

function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end

function M:StartGame()
    self.is_active = true
end

--重新開始遊戲
function M:Restart()
    self.is_game_over = false
    self.is_active = true
    self.is_pause = false
    self.game_time = 0
    self.cur_time = 0
    self.pick_list = {}
    for k,v in pairs(self.fall_goods_list or {}) do
        v:Destroy()
    end

    for k,v in pairs(self.fall_list or {}) do
        v.fall_ald = false
    end
    
    self.fall_goods_list = {}
end

function M:SetGameTime(time)
   self.game_time = time 
end

function M:RemoveGoods(id)
    local item = nil
    for k,v in ipairs(self.fall_goods_list or {}) do
        if v:GetGenId() == id then
            item = v
            table.remove(self.fall_goods_list,k)
            break
        end
    end
    if item then
        item:SetActive(false)
        table.insert(self.free_goods_list,item)
    end
end

function M:Destroy()
    self.is_active = false
    for k,v in pairs(self.fall_goods_list or {}) do
        v:Destroy()
    end
    for k,v in pairs(self.free_goods_list or {}) do
        v:Destroy()
    end
    self.free_goods_list = {}
    self.fall_goods_list = {}
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M