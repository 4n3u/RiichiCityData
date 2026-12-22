--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/1/5 12:13:19
    Comment: 活動主界面
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local FruitItem = require "UIView/Activity/SummerLive/FruitItem"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local aim_times = 20

local FruitType = {
    Normal = 1, --普通
    Bomb = 2, --炸弹
    Pomegranate = 3 --石榴
}

local CobomTime = 0.4 --COMBO检测间隔（数值越大，combo达成越容易）
local MaxComboTime = 25 --最大COMBO数（影响到进度条)
local SPAWN_TIME_START = 1500 --生成最小间隔（毫秒）
local SPAWN_TIME_END = 3000 --生成最大间隔（毫秒）
local ProbabilityFa = 8  --发的概率 (?%)
local ProbabilityZaDan = 10 --炸弹的概率 (?%)
local MaxDoraCut = 50 --dora最大切割数

local FruitCfg = {
    Dong = {
        type = FruitType.Normal,
        score = 1,
        go = "fruitItemDong",
        boom = "fruitBoomDong",
        R = 0.25
    },
    Nan = {
        type = FruitType.Normal,
        score = 1,
        go = "fruitItemNan",
        boom = "fruitBoomNan",
        R = 0.25
    },
    Bei = {
        type = FruitType.Normal,
        score = 1,
        go = "fruitItemBei",
        boom = "fruitBoomBei",
        R = 0.25
    },
    Xi = {
        type = FruitType.Normal,
        score = 1,
        go = "fruitItemXi",
        boom = "fruitBoomXi",
        R = 0.25
    },
    Fa = {
        type = FruitType.Normal,
        score = 5,
        go = "fruitItemFa",
        boom = "fruitBoomFa",
        R = 0.25
    },
    ZaDan = {
        type = FruitType.Bomb,
        score = -10,
        go = "bomb",
        R = 0.2
    },
    Dora = {
        type = FruitType.Pomegranate,
        score = 1,
        go = "pomegranateItem",
        R = 0.3
    }
}

local regularly_fruit_list = {
    FruitCfg.Bei,
    FruitCfg.Nan,
    FruitCfg.Xi,
    FruitCfg.Dong,
}

local get_random_regularly_fruit = function()
    local rd = math.random(1,100)
    if rd <= ProbabilityFa then
        return FruitCfg.Fa
    else
        local idx = math.random(1,#regularly_fruit_list)
        return regularly_fruit_list[idx]
    end
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.spawnBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.spawnNode)
    self.testItem = nil
    self.uiCamera = nil
    self.bg_go = nil
    self.parent_root = nil
    self.inner_root = nil
    self.fruit_list = {}
    self.is_game_start = false
    self.is_game_over = false
    self.knife_light_go = nil --刀光
    self.activity_id = nil --活动id
    self.is_boom_go = nil
    --cor
    self.game_loop_cor_list = {} --游戏循环1
    self.effect_cor = nil --效果cor
    self.shake_cor = nil
    self.progress_cor = nil
    self.init_pos = nil
    self.init_inner_pos = nil

    -- 计时器
    self.count_down_timer = nil --倒计时
    self.pomegranate_timer = nil --倒计时
    self.combo_timer = nil --连击定时器
    self.combo_show_timer = nil --连击展示定时器
    self.show_end_timer = nil --结束延迟定时器
    self.gravity_timer = nil --重力定时器
    self.dora_hit_timer = nil
    --一些游戏状态
    self.total_combo_num = 0
    self.totoal_score = 0
    self.spawn_time1 = SPAWN_TIME_START
    self.spawn_time2 = SPAWN_TIME_END
    self.combo_count = 0 --combo次数
    self.cur_game_time = 60 --一场游戏60s
    self.pomegranate_show_time = 0
    self.cur_reward_create_time = 0 --当前奖励轮次数
    self.max_reward_create_time = 0 --最大奖励轮次数
    self.is_check_cut = false
    self.cut_socre_list = {} --切割的分数
    self.is_shake_over = true
    self.boom_after_time = {
        [1] = 0,
        [2] = 0,
        [3] = 0,
        [4] = 0,
        [5] = 0,
        [6] = 0
    }
    self.faster_speed = 1
    self.pomegranate_item = nil
end

function M:OnShow(activity_id)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animRoot:SetActive(false)
    --创建刀光
    self.activity_id = activity_id
    self.timerTable = TimerTable.new()
    self.showerTable = TimerTable.new()
    self.otherTable = TimerTable.new()
    self.delayTable = TimerTable.new()

    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.parent_root = uiElemsBinder.spawnNode.transform
    self.inner_root =  uiElemsBinder.inner.transform
    self.knife_light_go = uiElemsBinder.knife_light_go
    self.fruit_boom_go = uiElemsBinder.fruit_boom
    self.fruit_boom_big_go = uiElemsBinder.fx_bloomBig
    self.bomb_boom_go = uiElemsBinder.bloom_effect
    self.knife_cut_go = uiElemsBinder.cut_effect
    self.dis_boom_go = uiElemsBinder.disBoom
    self.bg_go = uiElemsBinder.bg
    self.init_pos = self.parent_root.position 
    self.init_inner_pos = self.inner_root.position 

    ----
    self.orign2 = self.bg_go.transform.position
    self.orign = self.inner_root.transform.position


    --TEST调用外部配置
    -- local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    -- if tostring(my_user_id) == "111034255" or tostring(my_user_id) == "119146737" or tostring(my_user_id) == "118173746" then
    --     local path = "F:/FruitCfg/cfg.lua"
    --     local  file = io.open(path, "r")
    --     io.input(file)
    --     local str_tb = io.read("*a")
    --     local stringToTable = function(str)
    --        local _result = loadstring(str)
    --        return _result()
    --     end
    --     local newtb = stringToTable(str_tb)
    --     SPAWN_TIME_START = newtb.SPAWN_TIME_START
    --     SPAWN_TIME_END = newtb.SPAWN_TIME_END
    --     MaxComboTime = newtb.MaxComboTime
    --     CobomTime = newtb.CobomTime
    --     ProbabilityFa = newtb.ProbabilityFa
    --     ProbabilityZaDan = newtb.ProbabilityZaDan
    --     MaxDoraCut = newtb.MaxDoraCut or 50
    -- end

    FixedUpdateBeat:Add(self.OnUpdate, self)
    UIHelper.ShowView(UIViewDef.ActivitySummerLiveGameStart, self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.summerLiveGameStart, self.OnSummerLiveGameStart)
    Event.AddSelfListener(self, InternalEvt.summerLiveGameExit, self.OnSummerLiveGameExit)
    Event.AddSelfListener(self, InternalEvt.summerLiveGameReSet, self.OnSummerLiveGameReSet)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.showerTable then
        self.showerTable:Clear()
        self.showerTable = nil
    end

    if self.otherTable then
        self.otherTable:Clear()
        self.otherTable = nil
    end

    if self.delayTable then
        self.delayTable:Clear()
        self.delayTable = nil
    end

    self:StopComboShowTimer()
    self:StopComboTimer()
    self:StopCountDownTimer()
    self:StopPomegranateTimer()
    self:StopShowEndTimer()
    self:StopGravityTimer()
    self:StopDoraHitTimer()
    self:RemoveAllGameLoopCor()
    self:RemoveEffectCor()
    self:RemoveShakeCor()
    self:RemoveProgressCor()
    FixedUpdateBeat:Remove(self.OnUpdate, self)
    self.summerLiveModel:liveRedPoint(self.activity_id)
    --销毁所有物体
    self:ClearAllItem()
end

function M:RemoveAllGameLoopCor()
    for k,cor in pairs(self.game_loop_cor_list or {}) do
        coroutine.stop(cor)
    end
    self.game_loop_cor_list = {}
end

function M:RemoveGameLoopCor(idx)
    if self.game_loop_cor_list[idx] then
       coroutine.stop(cor)
       self.game_loop_cor_list[idx] = nil
    end
end

function M:RemoveEffectCor()
    if self.effect_cor then
        coroutine.stop(self.effect_cor)
        self.effect_cor = nil
    end
end

function M:RemoveShakeCor()
    if self.shake_cor then
        coroutine.stop(self.shake_cor)
        self.shake_cor = nil
    end
end

function M:RemoveProgressCor()
    if self.progress_cor then
        coroutine.stop(self.progress_cor)
        self.progress_cor = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
   
    UIHelper.HideView(UIViewDef.ActivitySummerLiveMain)
    self:Close()
end

function M:OnUpdate()
    --刀光跟随手
    if self.knife_light_go and self.is_game_over == false then
        local t_pos = nil
        if csharp.Application.isMobilePlatform then
            if csharp.Input.touchCount > 0 then
               local touch = csharp.Input.GetTouch(0)
               local touch_position = touch.position
               touch_position.z = 0
               t_pos = self.uiCamera:ScreenToWorldPoint(touch_position)
            end
        else
            if csharp.Input.GetMouseButton(0) and csharp.Util.IsPointerOverUIObject() then
                local mousePosition = csharp.Input.mousePosition
                mousePosition.z = 0
                t_pos = self.uiCamera:ScreenToWorldPoint(mousePosition)
            end
        end      

        if t_pos then
            self.knife_light_go:SetActive(true) 
            self.knife_light_go.transform.position = t_pos
            self.is_check_cut = true
        else
            self.knife_light_go:SetActive(false) 
            self.is_check_cut = false
        end
    else
        self.is_check_cut = false
    end
end

function M:GetRandomSpwanPos(f_type,cor_idx,is_center)
    math.randomseed(os.time() * cor_idx)
    local uiElemsBinder = self.uiElemsBinder
    if f_type == FruitType.Pomegranate then
        if is_center then
            local aim = uiElemsBinder.spawnends[3]
            return aim.transform.position,3
        else
            local idx = math.random(1,2)
            local aim = uiElemsBinder.spawnends[idx]
            return aim.transform.position,idx
        end
    else
        local idx = math.random(1,#uiElemsBinder.spawns)
        local aim = uiElemsBinder.spawns[idx]
        return aim.transform.position,idx
    end
end

function M:GameStart()
    self.is_game_start = true
    self:ReSetGravity()
    self.game_loop_cor_list[1] = coroutine.start(self.GameLoopCor,self,1)
    self.game_loop_cor_list[2] = coroutine.start(self.GameLoopCor,self,2)
    self.game_loop_cor_list[3] = coroutine.start(self.GameLoopCor,self,3)
    self.game_loop_cor_list[4] = coroutine.start(self.GameLoopCor,self,4)
    self.game_loop_cor_list[5] = coroutine.start(self.GameLoopCor,self,5)
    self.game_loop_cor_list[6] = coroutine.start(self.GameLoopCor,self,6)
    self:StopCountDownTimer()
    self:StartCountDown()
end

function M:StartCountDown()
    self.count_down_timer = self.timerTable:Append(function()
        self.cur_game_time = self.cur_game_time - 1
        if self.cur_game_time >= 60 then
            self.uiElemsBinder.gameTime.text = "01:00"
        elseif self.cur_game_time >= 10 then
            self.uiElemsBinder.gameTime.text = string.format("00:%s",self.cur_game_time)
        elseif self.cur_game_time >= 0 then
            self.uiElemsBinder.gameTime.text = string.format("00:0%s",self.cur_game_time)
        else
            self:StopCountDownTimer()
        end
    end,1,60)
end


function M:GameLoopCor(idx)

    local cor_idx = idx
    while self.is_game_start do
        local f_type = FruitType.Normal
        local time_st = csharp.DateTime.UtcNow.Ticks
        math.randomseed(time_st)
        local fruit_cfg = get_random_regularly_fruit()
        local random_idx = math.random(1,100)
        if random_idx <= ProbabilityZaDan then
            f_type = FruitType.Bomb
            fruit_cfg = FruitCfg.ZaDan
        end

        --生成dora
        if self.total_combo_num / MaxComboTime >= 1 and cor_idx == 1 then
            self.is_game_start = false
            self:RemoveProgressCor()
            self.uiElemsBinder.power.fillAmount = 0
            self.uiElemsBinder.power_FX:SetActive(false)
            self.total_combo_num = 0 
            self:StopCountDownTimer()
            coroutine.wait(1.6)     
            f_type = FruitType.Pomegranate
            fruit_cfg = FruitCfg.Dora
            local temp_go = self:GetTempGo(fruit_cfg)
            local go = FunctionUtil.newObject(temp_go,self.inner_root)
            local pos,idx = self:GetRandomSpwanPos(f_type,cor_idx)
            local fruit_item = FruitItem.new(go,idx,fruit_cfg,self)
            self.pomegranate_item = fruit_item 
            fruit_item:SetPos(pos)
            fruit_item:Fly()
            self:SlowGravity()
            table.insert(self.fruit_list,fruit_item)
            self:PomegranateAppear()
            return 
        end

        --倒计时结束生成的dora 
        if self.cur_game_time <= 0 and cor_idx == 1 then
            self.is_game_start = false
            coroutine.wait(1.6)  
            f_type = FruitType.Pomegranate
            fruit_cfg = FruitCfg.Dora
            local temp_go = self:GetTempGo(fruit_cfg)
            local go = FunctionUtil.newObject(temp_go,self.inner_root)
            local pos,idx = self:GetRandomSpwanPos(f_type,cor_idx,true)   
            local fruit_item = FruitItem.new(go,idx,fruit_cfg,self)
            self.pomegranate_item = fruit_item 
            fruit_item:SetPos(pos)
            fruit_item:Fly()
            table.insert(self.fruit_list,fruit_item)
            self:PomegranateAppear()
            return 
        end

        if self.boom_after_time[cor_idx] <= 0 then
            local temp_go = self:GetTempGo(fruit_cfg)
            local go = FunctionUtil.newObject(temp_go,self.inner_root)
            local pos,idx = self:GetRandomSpwanPos(f_type,cor_idx)
            local fruit_item = FruitItem.new(go,idx,fruit_cfg,self)
            fruit_item:SetPos(pos)
            fruit_item:Fly()
            table.insert(self.fruit_list,fruit_item)
        else
            self.boom_after_time[cor_idx] = self.boom_after_time[cor_idx] - 1
        end
        local next_time = math.random(self.spawn_time1,self.spawn_time2) / 1000 * self.faster_speed
        coroutine.wait(next_time)     
    end
end

function M:GetTempGo(cfg)
    local spawnBinder = self.spawnBinder
    return spawnBinder[cfg.go]
end

function M:StopComboShowTimer()
    if self.combo_show_timer then
        self.combo_show_timer:Stop()
        self.combo_show_timer = nil
    end
end

function M:StopComboTimer()
    if self.combo_timer then
        self.combo_timer:Stop()
        self.combo_timer = nil
    end
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StopPomegranateTimer()
    if self.pomegranate_timer then
        self.pomegranate_timer:Stop()
        self.pomegranate_timer = nil
    end
end

function M:StopShowEndTimer()

    if self.show_end_timer then
        self.show_end_timer:Stop()
        self.show_end_timer = nil
    end
end

function M:StopGravityTimer()
    if self.gravity_timer then
        self.gravity_timer:Stop()
        self.gravity_timer = nil
    end
end

function M:StopDoraHitTimer()

    if self.dora_hit_timer then
        self.dora_hit_timer:Stop()
        self.dora_hit_timer = nil
    end
end


function M:SetGameOver()

    local uiElemsBinder = self.uiElemsBinder
    self:StopDoraHitTimer()
    if self.cur_game_time <= 0 then
        self.is_game_over = true
        self.is_game_start = false
        self:StopPomegranateTimer()
        self:StopShowEndTimer()  
        self.show_end_timer = self.otherTable:Append(function()
            UIHelper.ShowView(UIViewDef.ActivitySummerLiveGameEnd,self.activity_id,self.totoal_score)
        end,2,1)
    else
        self:StopPomegranateTimer()
        self.parent_root.position = self.init_pos 
        self.inner_root.position = self.init_inner_pos
        self.pomegranate_show_time = 0
        self:StopShowEndTimer()
        self.show_end_timer = self.otherTable:Append(function()
            self:GameStart()
        end,1,1)
    end

    self.dora_hit_timer = self.otherTable:Append(function()
        uiElemsBinder.doraHit:SetActive(false)
    end,0.4,1)
end

function M:ResetUIAndState()
    self:ClearAllItem()
    --ui 状态清理
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameTime.text = "01:00"
    uiElemsBinder.score.text = "0"
    self:RemoveProgressCor()
    uiElemsBinder.power.fillAmount = 0
    uiElemsBinder.power_FX:SetActive(false)
    uiElemsBinder.animRoot:SetActive(true)

    self.parent_root.position = self.init_pos 
    self.inner_root.position = self.init_inner_pos
    -- 状态重置掉
    self.totoal_score = 0
    self.combo_count = 0 
    self.cur_game_time = 60 
    self.total_combo_num = 0
    self.pomegranate_show_time = 0
    self.is_check_cut = false
    self.pomegranate_item = nil
    self.cut_socre_list = {}
    self.is_game_start = true
    self.is_game_over = false
end

function M:OnSummerLiveGameStart()

    self:StopCountDownTimer()
    self:ResetUIAndState()
    self:RemoveEffectCor()
    self:RemoveAllGameLoopCor()
    SoundManager.PlayWithPath(EResType.Audios_summerLive, "kaishi", SoundType.UI)
    self.effect_cor = coroutine.start(self.GameReady,self)
end

function M:GameReady()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameReadyNode:SetActive(true)
    coroutine.wait(2)
    uiElemsBinder.gameReadyNode:SetActive(false)
    self:GameStart()
end

function M:OnSummerLiveGameExit()
    self:Close()
end

function M:OnSummerLiveGameReSet()
    self.uiElemsBinder.animRoot:SetActive(false)
    UIHelper.ShowView(UIViewDef.ActivitySummerLiveGameStart,self.activity_id)
end


function M:StartProgress(aim_val)

    self:RemoveProgressCor()
    self.progress_cor = coroutine.start(self.MoveProgress,self,aim_val)
end

function M:MoveProgress(aim_val)
    local uiElemsBinder = self.uiElemsBinder
    local from = uiElemsBinder.power.fillAmount
    local to = aim_val
    local step = (to - from) / aim_times
    local cur_val = from
    for i = 1,aim_times do
        if i == aim_times then
            uiElemsBinder.power.fillAmount = aim_val
        else
            cur_val = cur_val + step
            uiElemsBinder.power.fillAmount = cur_val
        end
        coroutine.wait(0.01)
    end

    if uiElemsBinder.power.fillAmount >= 1 then
        uiElemsBinder.power_FX:SetActive(true)
    else
        uiElemsBinder.power_FX:SetActive(false)
    end
end


----------------------------------------一些公开方法----------------------------------------
---
function M:GetDisBoomGo()
    return self.dis_boom_go
end

function M:GetPomegranateDesPos()
    local aim = self.uiElemsBinder.spawnends[3]
    return aim.transform.position
end

function M:GetMaxDoraCut()
    return MaxDoraCut
end

function M:PomegranateAppear()
    self:StopPomegranateTimer()
    self.pomegranate_timer = self.showerTable:Append(function()
        self.pomegranate_show_time = self.pomegranate_show_time + 1
        if self.pomegranate_show_time >= 5 then
            --恢复重力
            --游戏结束
            self:ReSetGravity()
            if self.pomegranate_item and self.pomegranate_item.is_boom == false then
                self.pomegranate_item:PlayPomegranateBoom()
                self.pomegranate_item:DisGravity()
                self.pomegranate_item:DestroySelf(0.8)
                self.pomegranate_item = nil
                self:SetGameOver()
            end
        end
    end,1,6)
end

function M:SlowGravity()
    UnityEngine.Physics.gravity = cache_vec3:Set(0,0,0)
end

function M:ReSetGravity()
    UnityEngine.Physics.gravity = cache_vec3:Set(0,-3.0,0)
end

function M:DaleyResetGravity()
    self:StopGravityTimer()
    self:SlowGravity()
    self.gravity_timer = self.otherTable:Append(function()
        self:ReSetGravity()
    end,1,1)
end


function M:GetBoomGo(cfg)
    local spawnBinder = self.spawnBinder
    if cfg.type == FruitType.Normal then
        return spawnBinder[cfg.boom]
    end
    return nil
end

function M:GetParent()
    return self.inner_root
end

function M:GetKnifePos()

    local pos = self.knife_light_go.transform.position
    pos.z = 0
    return pos
end

function M:AddScore(score,f_type,hit)
    if self.is_game_over then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    --dora
    if f_type == FruitType.Pomegranate then

        uiElemsBinder.doraHit:SetActive(true)
        if self.pomegranate_item and self.pomegranate_item.is_boom == false then
           local pos = self.pomegranate_item:GetPos()
           uiElemsBinder.doraHit.transform.position = pos
        end

        if hit >= 10 then
            uiElemsBinder.hitNum1.gameObject:SetActive(true)
            uiElemsBinder.hitNum2.gameObject:SetActive(true)
            local count = math.floor(hit / 1 % 10)
            local count2 = math.floor(hit / 10 % 10)
            uiElemsBinder.hitNum1.sprite = self:GetNumSprite(count2)
            uiElemsBinder.hitNum2.sprite = self:GetNumSprite(count)
        else
            uiElemsBinder.hitNum1.gameObject:SetActive(true)
            uiElemsBinder.hitNum2.gameObject:SetActive(false)
            uiElemsBinder.hitNum1.sprite = self:GetNumSprite(hit)
        end

        self.totoal_score = self.totoal_score + score
        self.totoal_score = math.max(self.totoal_score,0)
        uiElemsBinder.score.text = self.totoal_score
        return
    end
    table.insert(self.cut_socre_list,score)

    if self.combo_timer == nil then

        self.combo_timer = self.timerTable:Append(function()    
            local is_show_combo = false
            local has_boom = false
            for k,v in pairs(self.cut_socre_list or {}) do
                if v <  0 then
                    has_boom = true
                    break
                end
            end

           if #self.cut_socre_list >= 3 and has_boom == false then
                --这里进入combo 
                self.combo_count = self.combo_count + #self.cut_socre_list
                local add_score = 0
                for k,s in pairs(self.cut_socre_list or {}) do
                    add_score = add_score + s
                end
                add_score = add_score * 2
                self.totoal_score = self.totoal_score + add_score
                if #self.cut_socre_list >= 10 then
                    local total = #self.cut_socre_list
                    local count = math.floor(total / 1 % 10)
                    local count2 = math.floor(total / 10 % 10)
                    uiElemsBinder.comboNum4.sprite = self:GetNumSprite(count)
                    uiElemsBinder.comboNum1.sprite = self:GetNumSprite(count2)
                    uiElemsBinder.comboNum2.sprite = self:GetNumSprite(count)
                    uiElemsBinder.comboNum3.sprite = self:GetNumSprite(count2)
                    uiElemsBinder.comboNum3.gameObject:SetActive(true)
                    uiElemsBinder.comboNum4.gameObject:SetActive(true)
                else
                    uiElemsBinder.comboNum1.sprite = self:GetNumSprite(#self.cut_socre_list)
                    uiElemsBinder.comboNum2.sprite = self:GetNumSprite(#self.cut_socre_list)
                    uiElemsBinder.comboNum3.gameObject:SetActive(false)
                    uiElemsBinder.comboNum4.gameObject:SetActive(false)
                end
            
                is_show_combo = true
                self.cut_socre_list = {}

                self.total_combo_num = self.total_combo_num + self.combo_count
                self:StartProgress(self.total_combo_num / MaxComboTime)
            else
                local add_score = 0
                for k,s in pairs(self.cut_socre_list or {}) do
                    add_score = add_score + s
                end
                self.totoal_score = math.max(self.totoal_score + add_score,0)
                self.cut_socre_list = {}
                self.combo_count = 0
            end

            uiElemsBinder.score.text = self.totoal_score

            if is_show_combo then
                uiElemsBinder.combo:SetActive(true)
                self:StopComboShowTimer()
                --combo 显示1s
                self.combo_show_timer = self.delayTable:Append(function()
                uiElemsBinder.combo:SetActive(false)
                self.combo_count = 0
                end,0.8,1)
            end
            self:StopComboTimer()
        end,CobomTime,1)
    end
end

function M:ClearAllItem()
    for k,v in pairs(self.fruit_list or {}) do
        if v and v.is_boom == false then
            v:DestroySelf()
            v:StopTimer()
        end
    end
    self.fruit_list = {}
end

function M:GetIsCheckCut()
    return self.is_check_cut
end

function M:GetNumSprite(num)
    local num = math.min(9,num)
    if num <= 9 then
        local name = "activity_starlivesummer_game_shuzi_"..num
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySLGame",name)
        return spr
    end
end

--相机特写
function M:CameraFcore(pos)


end

--相机抖动
function M:CameraShakeSmall()
    self:RemoveShakeCor()
    self.shake_cor = coroutine.start(self.Shake, self,10,10)
end

function M:CameraShakeBig()
    self:RemoveShakeCor()
    self.shake_cor = coroutine.start(self.Shake, self,10,10)  
end

function M:Shake(x,y)
    
    local go = self.inner_root
    local bg_go = self.bg_go
    local orign2 = self.orign2
    local orign = self.orign
    local wait_time = 0.01
    for i = 1,10 do
        local posx = math.random(-x,y) / 1000
        local posy = math.random(-x,y) / 1000
        local pos = cache_vec3:Set(orign.x + posx,orign.y + posy,orign.z)
        local pos2 = cache_vec3:Set(orign2.x + posx,orign2.y + posy,orign2.z)
        bg_go.transform.position = pos2
        go.transform.position = pos
        coroutine.wait(wait_time)
    end
    bg_go.transform.position = orign2
    go.transform.position = orign
end

function M:GetFruitBoomEffect()

    return self.fruit_boom_go
end

function M:GetFruitBoomEffectBig()
    return self.fruit_boom_big_go
end

function M:GetZaDanEffect()

    return self.bomb_boom_go
end

function M:GetKnifeCutGo()
    return self.knife_cut_go
end

function M:SetBoomAfter()
    local idx = 1
    for k,v in pairs(self.game_loop_cor_list or {}) do
        self.boom_after_time[idx] = 1
        idx = idx + 1
    end
end

function M:SetFasterSpeed(speed)
   self.faster_speed = speed
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.theScore.text = i18NStr.STAR_ACT_THE_GET_SCORE
    uiElemsBinder.liveTitle.text = i18NStr.STAR_ACT_THE_TITLE
end

return M
