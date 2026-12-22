local M           = class()
local RhythmPoint = require "UIView/SkinGame/Ydx/RhythmPoint"
local TimerTable  = require "Common/TimerTable"
local DOTween    = csharp.DOTween

local cache_vec3 = Vector3.New(0, 0, 0)

local HitType = {
    Normal   = 1, --普通位置
    Weakness = 2, --弱点位置
}

local RondBelong = {

    Empty    = 1, --空
    Rhythm   = 2, --音符
    Opponent = 3, --对手施法
    Wait     = 4,
    Back     = 5, --等待返回
}


local MaxHeart  = 30
local RhyWith   = 159
local RhyHeight = 159

local OffSET_DISTANCE = 159
local QTE_TIME          = 2
local BACK_TIME         = 4
local Kill_Display_Time = 1
local Gen_Rhy_Time      = 0.2
local TOTAL_HP = 90

local NextEvent = {
    ReIdle     = 1,
    GenRhy     = 2,
    QteSuccess = 3,
    Start      = 4,
    PlayerWin  = 5,
    PlayerDie  = 6,
}

local SEffectType = {
    AttackNormal  = 1,
    AttackWekness = 2,
    BaDao         = 3,
    ZhanBai       = 4,
    ChaoFeng      = 5,
    BaoYi         = 6,
}


local AEffectType = {

    Enter      = 1,
    Normal     = 2,
    Weakness1  = 3,
    QteClick   = 4,
    QteSuccess = 5,
    QteFail    = 6,
    GenRty     = 7,
}

local Hall_Focus_Time = 1
local Hall_Back_Time  = 1

---绑定在角色spine上的玩法
function M:ctor(rootBinder,rhyNode,parent)
    self.parent             = parent
    self.rootBinder         = rootBinder
    self.rhyNode            = rhyNode
    self.timerTable         = nil
    self.skeleton           = nil
    self.spineEle           = nil
    self.gameEle            = nil
    self.spineInteractive   = nil
    self.is_play_disaplay   = false
    self.is_game_start      = false
    self.is_mobile          = false
    self.uiCamera           = nil
    self.rhy_temp_go        = nil
    self.pos_temp_go        = nil
    self.container          = nil
    self.boss_hp            = TOTAL_HP
    self.player_hp          = 3
    self.gens_count         = 0
    self.cur_heart          = 0 --当前受到的伤害值
    self.go_list            = {}
    self.free_list          = {}
    self.weakness_list      = {}
    self.normalMask         = nil
    self.rhythm_point_count = 5
    self.rhythm_point_list  = {}
    self.cur_cal_time       = 0 --用来计时
    self.cur_stage          = 1 --当前的阶段
    self.gen_update         = false
    self.cur_round          = RondBelong.Empty
    self.pos_list           = {}
    self.cal_pos_list       = {}
    self.delegate           = nil
    self.is_play_disaplay   = false
    self.spawn_phy_timer    = nil
    self.display_kill_timer = nil
    self.delay_timer        = nil
    self.complate_animation_next = 0
    self.trigger_skeleton = nil
    self.flowerBinder     =  nil
    self.bladeFXforce     = nil
    self.bladeFXbase       = nil
    self.bOSSskillFX       = nil
    self.interactiveModel  = nil
    self.user_id           = 0
end

function M:SetSpineBinder(spineEle)
    self.spineEle = spineEle
    self.gameEle = CommonHelper.GetUIElemBinder(self.rhyNode)
    self.normalMask = spineEle.normalMask
    --初始化弱点位置
    for k,v in pairs(self.spineEle.weakness) do
        table.insert(self.weakness_list,v)
    end
    self.skeleton = spineEle.skeleton

    self.delegate = function (trarck)
        self:OnAnimationComplete(trarck)
    end

    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete + self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.flowerBinder = spineEle.triggerBinder
    self.trigger_skeleton = spineEle.triggerBinder.skeleton
    self:Init()
end

function M:GameStart()

    --强制重置角色的位置
    self.trigger_skeleton.AnimationState:SetAnimation(1,"hua-kai",false)
    self.flowerBinder.bihe_fx:SetActive(false)
    self.flowerBinder.zhanfang_fx:SetActive(true)
    self.is_game_start = true
    self.skeleton.AnimationState:SetAnimation(0,"1/IDLE",true)
    if not self.gen_update then
        UpdateBeat:Add(self.OnUpdate, self)
        self.gen_update = true
    end
    self:PlayEffect(AEffectType.Enter)
end


function M:GetIsGameStart()
    return self.is_game_start
end


function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:Init()
    local gameEle = self.gameEle
    self.timerTable = TimerTable.new()
    self.rhy_temp_go = gameEle.rhy_temp_go
    self.pos_temp_go = gameEle.pos_temp_go
    self.container = gameEle.rtf
    local size = self.container.sizeDelta
    self.pos_list = {}
    local item_x = math.floor(size.x / RhyWith)
    local item_y = math.floor(size.y / RhyHeight) 
    for x = 1,item_x do
        for y = 1,item_y do
            local pos = Vector3.New( (x - 1) * RhyWith ,- (y - 1) * RhyHeight,0 )
            table.insert(self.pos_list,pos)
        end
    end
    self.cal_pos_list = self.pos_list
    self.is_mobile = csharp.Application.isMobilePlatform 
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.bladeFXforce = self.rootBinder.bladeFXforce
    self.bladeFXbase = self.rootBinder.bladeFXbase
    self.bOSSskillFX = self.rootBinder.bOSSskillFX
    self.interactiveModel = GameModules.ModelMgr:GetModel(EModelType.InteractiveModel)
    self.user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    log("the user_id is %s",self.user_id)
end

function M:Reset()
    
end

function M:OnUpdate()

    if self.is_game_start then

        if self.cur_round == RondBelong.Wait then
            return
        end

        if self.cur_round == RondBelong.Back then
            self.cur_cal_time = self.cur_cal_time + Time.deltaTime
            if self.cur_cal_time >= BACK_TIME then
                self:CheckQteFail()
                self.cur_round = RondBelong.Wait
                self.bOSSskillFX:SetActive(false)
                if self.player_hp > 0 and self.boss_hp > 0 then
                    self.cur_round = RondBelong.Empty
                end
            end 
        end

        if self.cur_round == RondBelong.Rhythm then
            --开始计时
            self.cur_cal_time = self.cur_cal_time + Time.deltaTime
            if self.cur_cal_time >= QTE_TIME then
                local is_finish = true
                for k,v in pairs(self.rhythm_point_list or {}) do
                    --未被清除的播放消失动画
                    if v.is_active then
                        v:Miss()
                        is_finish = false
                    end
                end

                if not is_finish then
                    self.cur_round = RondBelong.Back
                    ---//
                    --未完成，数值先更新
                    self.cur_heart = self.cur_heart - 10
                    self.boss_hp = self.boss_hp + 10
                    self.player_hp = self.player_hp - 1
                    --失败马上播语音
                    self:PlayEffect(AEffectType.QteFail)
                end
            end

            --检测是否点击
            if self.is_mobile then
                --移动端
                local checkPoints = {}
                if csharp.Input.touchCount <= 0 then
                    return
                end
                for i = 0,csharp.Input.touchCount - 1 do
                    local pos = csharp.Input.GetTouch(i).position
                    table.insert(checkPoints,pos)
                end
                --判断是否点中
                for k,ins in pairs(self.rhythm_point_list or {}) do
                    local is_active = ins:GetIsActive()
                    if is_active then
                        for _,pos in pairs(checkPoints or {}) do
                            pos.z = 0
                            local world_pos = self.uiCamera:ScreenToWorldPoint(pos)
                            local is_overlap = ins:CheckOverlapPoint(world_pos)
                            if is_overlap then
                                ins:Trigger()
                                self:PlayEffect(AEffectType.QteClick)
                                self:CheckQteSuccess()
                            end
                        end
                    end
                end
            else
                --PC端
                if csharp.Input.GetMouseButtonDown(0) then
                    local pos = csharp.Input.mousePosition
                    pos.z = 0
                    local world_pos = self.uiCamera:ScreenToWorldPoint(pos)
                    for k,ins in pairs(self.rhythm_point_list or {}) do
                        local is_active = ins:GetIsActive()
                        if is_active then
                            local is_overlap = ins:CheckOverlapPoint(world_pos)
                            if is_overlap then
                                ins:Trigger()      
                                self:PlayEffect(AEffectType.QteClick)
                                self:CheckQteSuccess()
                            end
                        end
                    end
                end
            end

        elseif self.cur_round == RondBelong.Empty then
            
            if self.is_mobile then
                --移动端
                local is_hit_weakness = false
                local checkPoints = {}
                if csharp.Input.touchCount <= 0 then
                    return
                end
                local pos = csharp.Input.GetTouch(0).position
                local world_pos = self.uiCamera:ScreenToWorldPoint(pos)
                for k,v in pairs(self.weakness_list or {}) do
                    if v:OverlapPoint(world_pos) then
                        is_hit_weakness = true
                        break
                    end
                end

                if is_hit_weakness then--PC
                    self:PlayerAttack(HitType.Weakness,world_pos)
                else
                    if self.normalMask:OverlapPoint(world_pos) then
                        self:PlayerAttack(HitType.Normal,world_pos)
                    end
                end
            else
                --PC端
                if csharp.Input.GetMouseButtonDown(0) then
                    local is_hit_weakness = false
                    local pos = csharp.Input.mousePosition
                    pos.z = 0
                    local world_pos = self.uiCamera:ScreenToWorldPoint(pos)

                    for k,v in pairs(self.weakness_list or {}) do
                        if v:OverlapPoint(world_pos) then
                            is_hit_weakness = true
                            break
                        end
                    end
                    if is_hit_weakness then
                        self:PlayerAttack(HitType.Weakness,world_pos)
                    else
                        if self.normalMask:OverlapPoint(world_pos) then
                            self:PlayerAttack(HitType.Normal,world_pos)
                        end
                    end
                end
            end
        end
    end
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:GetOrCreateGo()
    
    local free_go = self.free_list[1]
    if free_go == nil then
        local go = FunctionUtil.newObject(self.rhy_temp_go,self.container)
        free_go = go
    else
        table.remove(self.free_list,1)
    end
    table.insert(self.go_list,free_go)
    return free_go
end


function M:GenRhythmPoints()

    --随机种子
    math.randomseed(os.time())
    --重置pos
    self.cal_pos_list = self.pos_list
    self.rhythm_point_list = {}
    for i = 1,self.rhythm_point_count do
        local go = self:GetOrCreateGo()
        local r_point = RhythmPoint.new(go,self)
        r_point:SetActive(true)
        r_point:Init()
        local rd_pos = self:GetRandomPos()
        r_point:SetAnchorPos(rd_pos)
        r_point:Floating(QTE_TIME)
        table.insert(self.rhythm_point_list,r_point)
    end
    self.gens_count = self.gens_count + 1
end

function M:GetRandomPos()
    local idx = math.random(1,#self.cal_pos_list)
    local aim_pos = self.cal_pos_list[idx]
    local new_pos_list = {}
    for k,pos in pairs(self.cal_pos_list or {}) do
        local dis = Vector3.Distance(pos, aim_pos)
        if dis >= OffSET_DISTANCE * 2 then
            table.insert(new_pos_list,pos)
        end
    end
    self.cal_pos_list = new_pos_list
    return aim_pos
end

--Player攻击
function M:PlayerAttack(hit_type,pos)

    local random_x = math.random(0,180)
    self.cur_round = RondBelong.Wait
    local anim_name = ""
    if hit_type == HitType.Normal then
        local heart = math.min(MaxHeart - self.cur_heart,10)
        self.boss_hp = self.boss_hp - heart
        self.cur_heart = self.cur_heart + heart
        anim_name = string.format("%s/SHOUJI1",self.cur_stage)
        self:PlaySoundEff(SEffectType.AttackNormal)
        self.bladeFXbase:SetActive(false)
        self.bladeFXbase:SetActive(true)
        self.bladeFXbase.transform.position = pos
        self.bladeFXbase.transform.localRotation = Quaternion.Euler(0,0,random_x)
        self:PlayEffect(AEffectType.Normal)

        CommonHelper.GameFlowLog("skin_ur_yuandaoxue_putong_attack_click")
    else
        local heart = math.min(MaxHeart - self.cur_heart,20)
        self.boss_hp = self.boss_hp - heart  
        self.cur_heart = self.cur_heart + heart
        anim_name = string.format("%s/SHOUJI2",self.cur_stage)
        self:PlaySoundEff(SEffectType.AttackWekness)
        self.bladeFXforce:SetActive(false)
        self.bladeFXforce:SetActive(true)
        self.bladeFXforce.transform.position = pos
        self.bladeFXforce.transform.localRotation = Quaternion.Euler(0,0,0)
        self:PlayEffect(AEffectType.Weakness)
        CommonHelper.GameFlowLog("skin_ur_yuandaoxue_ruodian_attack_click")
    end    

    local gen_rhy = false
    if self.cur_heart >= MaxHeart or self.boss_hp <= 0 then
        if self.cur_stage == 1 then
            self.rhythm_point_count = 3 
        end
        if self.cur_stage == 2 then
            self.rhythm_point_count = 4
        end
        if self.cur_stage == 3 then
            self.rhythm_point_count = 5
        end
        --生成节奏点
        gen_rhy = true
    end
    --
    if gen_rhy then
        self.complate_animation_next = NextEvent.GenRhy
    else
        self.complate_animation_next = NextEvent.ReIdle
    end
    self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
    self:RefreshDisplay()
end

function M:ChangeToRthythm()
    self:RecycleRhythmPoints()
    self:GenRhythmPoints()
    self.cur_cal_time = 0
    self.cur_round = RondBelong.Rhythm
    CommonHelper.GameFlowLog("skin_ur_yuandaoxue_QTE_chufa")
end

function M:RecycleRhythmPoints()
    --生成节奏点
    for k,v in pairs(self.rhythm_point_list or {}) do
        v:SetActive(false)
        v:Destroy()
    end
    for k,go in pairs(self.go_list or {}) do
        table.insert(self.free_list,go)
    end
    self.go_list = {}
end

function M:CheckQteSuccess()
    local is_finish = self:CheckFinish()
    if is_finish then
        self:PlayHallBack()
        self.cur_heart = 0 --重置
        self.cur_round = RondBelong.Wait
        ---在抬起手指瞬间出现“斩”字样（毛笔字），在极短的转场后屏幕回复正常，boss完成爆衣，露出害羞吃痛的表情，刀重新收入鞘中
        self.rootBinder.effCut:SetActive(true)
        --打断音频
        SoundManager.StopAudioByType(SoundType.Voice)

        self:StopKillTimer()
        self.display_kill_timer = self.timerTable:Append(function ()
            self.rootBinder.effCut:SetActive(false)
        end,Kill_Display_Time,1)

        self.cur_stage = self.cur_stage + 1
        if self.cur_stage >= 4 then
            --boss播放战败动画：
            CommonHelper.GameFlowLog("skin_ur_yuandaoxue_zhanbai_chufa")
            self.complate_animation_next = NextEvent.PlayerWin
            self.skeleton.AnimationState:SetAnimation(0,"3/zhanbai",false)
            self:PlaySoundEff(SEffectType.ZhanBai)
            self:PlayHallZhanBai()
        else

            self.complate_animation_next = NextEvent.QteSuccess
            local anim_name = string.format("%s/%s_%s",self.cur_stage - 1,self.cur_stage - 1,self.cur_stage)
            self:PlaySoundEff(SEffectType.BaoYi)
            self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        end
        self:PlayEffect(AEffectType.QteSuccess)
    end
end

function M:CheckQteFail()
    local is_finish = self:CheckFinish()
    if not is_finish then
        --一道刀光划过屏幕，玩家减少一颗心，在极短的转场后屏幕回复正常，boss露出嘲讽的微笑，刀重新收入鞘中
        --数值结算
        self.cur_round = RondBelong.Wait
        self:RefreshDisplay()
        if self.player_hp <= 0 then
            --boss摇头叹气，发出语音表示嘲讽
            self.complate_animation_next = NextEvent.PlayerDie
            local anim_name = string.format("%s/CHAOFENG",self.cur_stage)
            self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
            self:PlaySoundEff(SEffectType.ChaoFeng)
            CommonHelper.GameFlowLog("skin_ur_yuandaoxue_chaofeng_chufa")
        end
    end
end

function M:OnAnimationComplete(track)

    if track.TrackIndex == 0 then
        self.is_play_disaplay = false

        if self.complate_animation_next ~= NextEvent.GenRhy then
            local anim_name = string.format("%s/IDLE",self.cur_stage)
            self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
        end

        --重新回到idle
        if self.complate_animation_next == NextEvent.ReIdle then
            self.cur_round = RondBelong.Empty
        end

        --生成节奏点
        if self.complate_animation_next == NextEvent.GenRhy then
            local to_anim_name = string.format("%s/BADAO",self.cur_stage)
            self.skeleton.AnimationState:SetAnimation(0,to_anim_name,false)
            self.cur_round = RondBelong.Rhythm
            self:PlaySoundEff(SEffectType.BaDao)
            self:PlayEffect(AEffectType.GenRty)
            --播放缩放动画
            self:PlayHallFocus()
            self:ChangeToRthythm()
        end

        --qte结束
        if self.complate_animation_next == NextEvent.QteSuccess then
            self.cur_round = RondBelong.Empty
        end
    
        --玩家死亡
        if self.complate_animation_next == NextEvent.PlayerDie then
            self.cur_round = RondBelong.Wait
            self:GameEnd()
        end
    
        --玩家胜利
        if self.complate_animation_next == NextEvent.PlayerWin then
            self.cur_round = RondBelong.Wait
            self:GameEnd()
        end

        --重新开始
        if self.complate_animation_next == NextEvent.Start then
            self.cur_round = RondBelong.Empty
        end   

        self.complate_animation_next = nil
    else
        --do something
    end
end

function M:GetAnimName(name)
    local truely_anim = string.format("%s/%s",self.cur_stage,name)
    return truely_anim
end

function M:RefreshDisplay()
    self.parent:RefreshDisplay(self.boss_hp,self.player_hp)
end

function M:CheckFinish()

    local is_finish = true
    for _,p in pairs(self.rhythm_point_list or {}) do
        if p.is_active then
            is_finish = false
            break
        end
    end
    return is_finish
end

--game--end--
function M:GameEnd()

    self.is_game_start = false
    UpdateBeat:Remove(self.OnUpdate, self)
    self.trigger_skeleton.AnimationState:SetAnimation(1,"hua-bi",false)
    self.flowerBinder.bihe_fx:SetActive(true)
    self.flowerBinder.zhanfang_fx:SetActive(false)
    if self.delegate then
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete - self.delegate
        self.skeleton.AnimationState.Complete = Complete
        self.delegate = nil
    end

    SoundManager.StopAudioByType(SoundType.Voice)
    local anim_name = string.format("%s/IDLE",self.cur_stage)
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)

    --缓存角色状态
    self.interactiveModel:SetCacheInfo(self.user_id,10014,1001405,0,"skeleton","IDLE",self.cur_stage)
    self:StopKillTimer()
    self:StopDelayTimer()
    self:PlayHallBack()
    self:ResetAnim()
    --close skin game
    SoundManager.StopAudioByType(SoundType.UI)
    Event.Brocast(InternalEvt.skin_game_trigger,false,1001405)
end

function M:StopKillTimer()
    if self.display_kill_timer then
        self.display_kill_timer:Stop()
        self.display_kill_timer = nil
    end
end


function M:PlaySoundEff(eff_t)

    local sound_name = ""
    if eff_t == SEffectType.AttackNormal then
        sound_name = "7007"
    end

    if eff_t == SEffectType.AttackWekness then
        sound_name = "7009"
    end

    if eff_t == SEffectType.BaDao then
        if self.cur_stage == 1 then
            sound_name = "8101"
        end
        if self.cur_stage == 2 then
            sound_name = "8102"
        end
        if self.cur_stage == 3 then
            sound_name = "8103"
        end
    end

    if eff_t == SEffectType.BaoYi then
        if self.cur_stage == 2 then
            sound_name = "4004"
        end
        
        if self.cur_stage == 3 then
            sound_name = "3005"
        end
    end

    if eff_t == SEffectType.ZhanBai then
        sound_name = "3004"
    end

    if eff_t == SEffectType.ChaoFeng then
        sound_name = "3002"
    end
    SoundManager.PlayWithRole(10014,1001405,0,sound_name, SoundType.Voice)
end

function M:PlayEffect(effect_type)

    local eff_name = "enter_game"
    if effect_type == AEffectType.Enter then
        eff_name = "enter_game"
    end

    if effect_type == AEffectType.GenRty then
        eff_name = "genrty"
    end

    if effect_type == AEffectType.Normal then
        local idx = math.random(1,3)
        eff_name = "normal"..idx
    end

    if effect_type == AEffectType.Weakness then
        local idx = math.random(1,3)
        eff_name = "weakness"..idx
    end

    if effect_type == AEffectType.QteClick then
        eff_name = "qteclick"
    end

    if effect_type == AEffectType.QteFail then
        eff_name = "qtefail"
    end

    if effect_type == AEffectType.QteSuccess then
        SoundManager.StopAudioByType(SoundType.UI)
        eff_name = "qtesuccess"
    end

    SoundManager.PlayWithPath("skingameydx", eff_name, SoundType.UI)
end

function M:ResetAnim()
    
    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView == nil then
        return
    end
    hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalOut",0,1)
    hallView.uiElemsBinder.roleAnimator:Play("RoleNode_Normal",0,1)
end


function M:PlayHallZhanBai()

    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView == nil then
        return
    end
    hallView.uiElemsBinder.hallAnimator:Play("Fail_1001405",0,0)
end

function M:PlayHallFocus()

    self.bOSSskillFX:SetActive(false)
    self.bOSSskillFX:SetActive(true)
    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView == nil then
        return
    end
    hallView.uiElemsBinder.hallAnimator:Play("Focus_1001405",0,0)
    hallView.uiElemsBinder.roleAnimator:Play("RoleNode_1001405Shock",0,0)
end

function M:PlayHallBack()

    self.cur_round = RondBelong.Wait
    self.bOSSskillFX:SetActive(false)
    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView == nil then
        return
    end
    hallView.uiElemsBinder.roleAnimator:Play("RoleNode_Normal",0,1)
    hallView.uiElemsBinder.hallAnimator:Play("Focus_1001405", 0, 0.83)
    self:StopDelayTimer()
    self.delay_timer = self.timerTable:Append(function ()        
        --还有操作的可能
        if self.player_hp > 0 and self.boss_hp > 0 then
            self.cur_round = RondBelong.Empty
        end
    end,0.5,1)
end

return M