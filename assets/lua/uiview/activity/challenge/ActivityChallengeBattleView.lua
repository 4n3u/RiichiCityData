--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/9 16:47:08
    Comment: 燃魂 战斗界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local phase_to_res_name = {
    [0] = "blazingsoul_icon_lvc",
    [1] = "blazingsoul_icon_lvb",
    [2] = "blazingsoul_icon_lva",
    [3] = "blazingsoul_icon_lvs",
}

local npc_type_2_res_name = {
    [0] = { --决斗擂台
        [0] = "blazingsoul_head_boss_0_0", --C
        [1] = "blazingsoul_head_boss_0_1", --B
        [2] = "blazingsoul_head_boss_0_2",
        [3] = "blazingsoul_head_boss_0_3",
        [4] = "blazingsoul_head_boss_0_4",
    },
    [1] = {--荣耀擂台
        [0] = "blazingsoul_head_boss_1_0", --C
        [1] = "blazingsoul_head_boss_1_1", --B
        [2] = "blazingsoul_head_boss_1_2",
        [3] = "blazingsoul_head_boss_1_3",
        [4] = "blazingsoul_head_boss_1_4",
    }
}

local arenaPhase ={
    C  = 0,
    B  = 1,
    A  = 2,
    S  = 3,
    SS = 4,
}

local npc_anim_name = {
    [0] = { --决斗擂台
        "1wan",
        "3wan",
        "6wan",
        "9wan",
    },
    [1] = { 
        "1suo",
        "3suo",
        "6suo",
        "9suo",
    },
}

local skill_color_normal = Color.New(90 / 255, 1, 63 / 255, 1)
local skill_color_gray = Color.New(140 / 255, 140 / 255, 140 / 255, 1)

local boxer_effect_pos = {
    e2d_boxer_atk_01 = Vector2(681, 0),
    e2d_boxer_atk_02 = Vector2(450, 100),
    e2d_boxer_atk_03 = Vector2(-300, 50),
    e2d_boxer_atk_03_hold = Vector2(-387, 69),

    e2d_flickers_moves = Vector2(-307, -420), --移动
}

local boss_effect_pos = {
    e2d_boss_atk_01 = Vector2(-1511, 0),
    e2d_furious = Vector2(-50, 312),--狂暴
    e2d_vertigo = Vector2(55, 280),--眩晕
    e2d_vertigo_boss = Vector2(55, 340),--眩晕

    e2d_flickers_moves = Vector2(133, -557), --移动
}

local boxer_effect_scale = 2.173913
local boss_effect_scale = 2

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.auto_toggle = UIToggleComp.new(uiElemsBinder.autoBtn, true, nil, function(is_select)
        self:OnAuToggle(is_select)
    end)
    self.myNodeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.myNode)
    self.enemyNodeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.enemyNode)
    self.prefabLoader = PrefabLoader.new()

    local BlazingSoulGame = require "BlazingSoul.BlazingSoulGame"
    local game = BlazingSoulGame.new()
    self.game = game
    game:Init()
    local skill_binders = {}
    for idx, skillGo in ipairs(uiElemsBinder.skill_list) do
        skill_binders[idx] = CommonHelper.GetUIElemBinder(skillGo)
    end
    self.skill_binders = skill_binders
end

function M:OnShow(activity_data, rival_info, arenaType)
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.rival_info = rival_info
    local challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
    self.challengeModel = challengeModel
    challengeModel:arenaRoomInfo(activity_data.activityId, arenaType, rival_info.phase)
    self.arenaType = arenaType
    self.is_game_start = false

    local enemyNodeBinder = self.enemyNodeBinder
    local level_img_res = phase_to_res_name[rival_info.phase]
    if level_img_res ~= nil then
        enemyNodeBinder.levelImg.gameObject:SetActive(true)
        enemyNodeBinder.levelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChallengeBattle, level_img_res)
    else
        enemyNodeBinder.levelImg.gameObject:SetActive(false)
    end
    
    enemyNodeBinder.mjTile.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChallengeRivalHead, npc_type_2_res_name[arenaType][rival_info.phase])
    local my_hero = self.game:CreateUnit(1, "blazingsoul_boxer", self.myNodeBinder.roleNode)
    self.my_hero = my_hero
    local npc_res_name = "blazingsoul_npc"
    if rival_info.phase == arenaPhase.SS then
        npc_res_name = "blazingsoul_boss"
        enemyNodeBinder.nameTxt.text = i18NStr.ACT_BATTLE_ENEMY_BOSS_NAME
        if arenaType == 0 then
            self.anim_idx = 3
        else
            self.anim_idx = 2
        end
        enemyNodeBinder.headImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChallengeBattle, "blazingsoul_head_boss_02")
    else
        enemyNodeBinder.nameTxt.text = i18NStr.ACT_BATTLE_ENEMY_NAME
        self.anim_idx = npc_anim_name[arenaType][rival_info.phase + 1]
        enemyNodeBinder.headImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChallengeBattle, "blazingsoul_head_boss_01")
    end
    local enemy_hero = self.game:CreateUnit(2, npc_res_name, self.enemyNodeBinder.roleNode)
    self.enemy_hero = enemy_hero
    self.enemy_hero:SetAnimSuffix(self.anim_idx)
    self.enemy_hero:PlayAnim("idle")
    self.uiElemsBinder.turnNum.text = 1
    
    challengeModel:ClearUnFinishInfo()
    for i = 1, 3 do
        self.myNodeBinder["skillNum" .. i].gameObject:SetActive(false)
    end
    for i = 1, 3 do
        self.enemyNodeBinder["skillNum" .. i].gameObject:SetActive(false)
    end

    local is_auto_fight =  csharp.PlayerPrefs.GetInt(PrefsKey.blazingsoul_auto_battle, 0)
    if is_auto_fight == 1 then
        self.auto_toggle:SetSelect(true)
        self.is_auto_fight = true
    else
        self.auto_toggle:SetSelect(false)
        self.is_auto_fight = false
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    for _, skillGo in ipairs(uiElemsBinder.skill_list) do
        UITools.AddSelfClickHandle(self, skillGo, self.OnClickSkill, _)
        UITools.AddSelfLongPressHandle(self, skillGo, self.OnLongressSkill, _)
    end

    Event.AddSelfListener(self, NetEvt.arenaRoomInfo, self.OnArenaRoomInfo)
    Event.AddSelfListener(self, NetEvt.arenaRoomFight, self.OnArenaRoomFight)
    Event.AddSelfListener(self, NetEvt.arenaRoomQuitFight, self.OnArenaRoomQuitFight)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.game ~= nil then
        self.game:Release()
        self.game = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.fight_anim_cor ~= nil then
        coroutine.stop(self.fight_anim_cor)
        self.fight_anim_cor = nil
    end
    self.is_play_fight_anim = nil
    self.is_req_fight = nil
    --主动刷新下主也信息
    self.challengeModel:arenaMainPageInfo(self.activity_data.activityId)
    self.challengeModel:arenaInfo(self.activity_data.activityId, self.arenaType)
    if self.boss_stun_effect_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.boss_stun_effect_id)
        self.boss_stun_effect_id = nil
        self.boss_stun_effect = nil
    end
    if self.boss_rampage_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.boss_rampage_id)
        self.boss_rampage_id = nil
        self.boss_rampage_effect = nil
    end
    if self.auto_battle_timer ~= nil then
        self.auto_battle_timer:Stop()
        self.auto_battle_timer = nil
    end
    UIHelper.HideView(UIViewDef.ActivityChallengeSkillEff)
    UIHelper.HideView(UIViewDef.ActivityChallengeShowTurn)
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:OnAuToggle(is_select)
    self.is_auto_fight = is_select
    if is_select then
        csharp.PlayerPrefs.SetInt(PrefsKey.blazingsoul_auto_battle, 1)
    else
        csharp.PlayerPrefs.SetInt(PrefsKey.blazingsoul_auto_battle, 0)
    end
    if not self.is_game_start then
        return
    end
    if self.is_auto_fight and not self.is_play_fight_anim and not self.is_req_fight then
        if self.auto_battle_timer ~= nil then
            self.auto_battle_timer:Stop()
            self.auto_battle_timer = nil
        end
        self.auto_battle_timer = Timer.New(function()
            self.auto_battle_timer = nil
            if self.is_auto_fight and not self.is_play_fight_anim and not self.is_req_fight then
                self:CheckAutoFight()
            end
        end, 0.5, 1, true)
        self.auto_battle_timer:Start()
    end
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.ActivityChallengeExit,function()
        self.challengeModel:arenaRoomQuitFight(self.activity_data.activityId, self.room_info.roomId)
    end)
    --self:Close()
end

function M:OnClickSkill(go, idx)
    if not self.is_game_start or self.is_req_fight then
        return
    end
    if not self.is_auto_fight and not self.is_play_fight_anim then
        local actPoints = self.room_info.arenaUserRoomInfo.actPoints
        local skill_infos = self.room_info.arenaUserSkills
        local use_skill_info
        for _, skill_info in ipairs(skill_infos) do
            if skill_info.skill == idx then
                use_skill_info = skill_info
                break
            end
        end
        if actPoints < use_skill_info.needActPoints then
            --行动点不足
            CommonHelper.ShowTips(i18NStr.ACT_BATTLE_POINTS_LIMIT)
            return
        end
        self.use_skill_id = idx
        self:ReqFight()
    end
end

function M:OnLongressSkill(go, idx)
    if not self.is_game_start or self.is_play_fight_anim or self.is_req_fight then
        return
    end

    if not self.is_auto_fight and not self.is_play_fight_anim then
        local actPoints = self.room_info.arenaUserRoomInfo.actPoints
        local skill_infos = self.room_info.arenaUserSkills
        local use_skill_info
        for _, skill_info in ipairs(skill_infos) do
            if skill_info.skill == idx then
                use_skill_info = skill_info
                break
            end
        end

        UIHelper.ShowView(UIViewDef.ActivityChallengeOper, idx, self.room_info, function()
            if actPoints < use_skill_info.needActPoints then
                --行动点不足
                CommonHelper.ShowTips(i18NStr.ACT_BATTLE_POINTS_LIMIT)
                return
            end
            self.use_skill_id = idx
            self:ReqFight()
        end, function()
    
        end)
    end
end

function M:UpdateMyNode()
    local elemsBinder = self.myNodeBinder
    local user_info = self.room_info.arenaUserRoomInfo
    elemsBinder.actionNum.text = user_info.actPoints
    elemsBinder.hp.text = string.format("%s / %s", user_info.curHitPoints, user_info.hitPoints)
    elemsBinder.fightingNum.text = user_info.atk
    elemsBinder.progress.fillAmount = user_info.curHitPoints / user_info.hitPoints
    -- for i = 1, 3 do
    --     elemsBinder["skillNum" .. i].gameObject:SetActive(false)
    -- end
end

function M:UpdateEnemyNode(is_not_update_hp)
    local elemsBinder = self.enemyNodeBinder
    local user_info = self.room_info.arenaBossRoomInfo
    elemsBinder.hp.text = string.format("%s / %s", user_info.curHitPoints, user_info.hitPoints)
    if not is_not_update_hp then
        elemsBinder.fightingNum.text = user_info.atk
    end
    elemsBinder.progress.fillAmount = user_info.curHitPoints / user_info.hitPoints
    -- for i = 1, 3 do
    --     elemsBinder["skillNum" .. i].gameObject:SetActive(false)
    -- end
end

function M:ReqFight()
    --防止重复请求
    if self.is_req_fight then
        return
    end
    self.is_req_fight = true
    self.challengeModel:arenaRoomFight(self.activity_data.activityId, self.room_info.roomId, self.use_skill_id)
end

--[[
    行动点大于等于3，且剩余血量大于50%释放技能（碎星）
    行动点大于等于3，且剩余血量小于等于50%释放技能（吸血）
    行动点大于等于1，且小于3时释放技能（怒拳）
    1:怒拳2:碎星3:吸血
]]
function M:AuToSelectSkill()
    local actPoints = self.room_info.arenaUserRoomInfo.actPoints
    local hpp = self.room_info.arenaUserRoomInfo.curHitPoints / self.room_info.arenaUserRoomInfo.hitPoints
    if actPoints >= 3 then
        if hpp > 0.5 then
            self.use_skill_id = 2
        else
            self.use_skill_id = 3
        end
    else
        if actPoints >= 1 then
            self.use_skill_id = 1
        end
    end
end

--[[
     struct arenaSkillConfig
    {
        0 require arenaSkill skill;             // 技能
        1 require int        needActPoints;     // 消耗的行动点数
        2 require double     damageCoefficient; // 伤害系数
        3 require double     stunProb;          // 眩晕的几率
        4 require int        stunRound;         // 眩晕的回合
        5 require double     reviveRatio;       // 恢复生命比例
    };
]]
function M:UpdateSkillInfo()
    local skill_infos = self.room_info.arenaUserSkills
    local actPoints = self.room_info.arenaUserRoomInfo.actPoints
    for _, skill_info in ipairs(skill_infos) do
        local skill_binder = self.skill_binders[skill_info.skill]
        if skill_binder ~= nil then
            skill_binder.numTxt.text = skill_info.needActPoints
        end
        local res_name
        if actPoints >= skill_info.needActPoints then
            res_name = string.format("blazingsoul_btn_skill_0%s", skill_info.skill)
            skill_binder.numTxt.color = skill_color_normal
        else
            res_name = string.format("blazingsoul_btn_skill_0%s_una", skill_info.skill)
            skill_binder.numTxt.color = skill_color_gray
        end
        skill_binder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChallengeRole, res_name)
    end
end

function M:ShowTurnEff(idx)
    UIHelper.HideView(UIViewDef.ActivityChallengeShowTurn)
    UIHelper.ShowView(UIViewDef.ActivityChallengeShowTurn, idx)
end

function M:CheckAutoFight()
    --10S后自动请求
    self.use_skill_id = nil
    if self.is_auto_fight then
        --自动选择技能
        self:AuToSelectSkill()
        self:ReqFight()
    end
end

function M:PlaySkillNumAnimator(animator)
    animator.gameObject:SetActive(false)
    animator.gameObject:SetActive(true)
    animator:Play("NumericalFloat")
    animator:Update(0)
end

function M:CreateRampageEffect()
    --狂暴状态
    if self.boss_rampage_effect == nil then
        self.boss_rampage_id = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_furious", self.enemy_hero:GetEffectBone(), -1, boss_effect_pos.e2d_furious, cache_vec3:Set(boss_effect_scale, boss_effect_scale, boss_effect_scale))
        self.boss_rampage_effect = GameModules.EffectMgr:GetEffectTrans(self.boss_rampage_id)
    end
end

function M:CreateStunEffect()
    if self.boss_stun_effect == nil then
        local pos = boss_effect_pos.e2d_vertigo
        if self.rival_info.phase == arenaPhase.SS then
            pos = boss_effect_pos.e2d_vertigo_boss
        end
        self.boss_stun_effect_id = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_vertigo", self.enemy_hero:GetEffectBone(), -1, pos, cache_vec3:Set(4, 4, 4))
        self.boss_stun_effect = GameModules.EffectMgr:GetEffectTrans(self.boss_stun_effect_id)
    end
end

function M:ShowFightAnimCor(data, req_data)
    local boss_info = self.room_info.arenaBossRoomInfo
    local user_info = self.room_info.arenaUserRoomInfo
    local uiElemsBinder = self.uiElemsBinder
    local myNodeBinder = self.myNodeBinder

    --播放特效
    local anim_skill = 1
    if req_data.skill ~= nil and req_data.skill > 1 then
        UIHelper.HideView(UIViewDef.ActivityChallengeSkillEff)
        UIHelper.ShowView(UIViewDef.ActivityChallengeSkillEff, req_data.skill)
        anim_skill = req_data.skill
        coroutine.wait(1)
    end

    for _, skillGo in ipairs(uiElemsBinder.skill_list) do
        skillGo:SetActive(false)
    end
    uiElemsBinder.autoBtn:SetActive(false)
    
    --播放位移特效
    GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_flickers_moves", self.my_hero:GetTransform(), 1, boxer_effect_pos.e2d_flickers_moves, cache_vec3:Set(boxer_effect_scale, boxer_effect_scale, boxer_effect_scale))
    SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "move", SoundType.RoleAct)
    
    --播放攻击动作
    self.my_hero:ChangeParent(uiElemsBinder.roleNodeFront)
    local conver_anim_idx = anim_skill
    local attack_effect_name = "e2d_boxer_atk_01"
    local anim_time_scale = 1
    local effect_wait_t = 0.3
    local behit_wait_t = 0.5 --受击动画播放时间
    local atk_sound_wait_t = 0
    if anim_skill == 1 then
        --整体加速
        anim_time_scale = 1.5
        behit_wait_t = 0.4
    elseif anim_skill == 2 then
        conver_anim_idx = 3
        attack_effect_name = "e2d_boxer_atk_03"
        atk_sound_wait_t = 0.08
    elseif anim_skill == 3 then
        conver_anim_idx = 2
        attack_effect_name = "e2d_boxer_atk_02"
    end
    self.my_hero:PlayAnim("atk" .. conver_anim_idx, nil, anim_time_scale)

    if anim_skill == 2 then
        --蓄力音效
        SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "suixing", SoundType.FanType)
    end
    coroutine.wait(0.03)
    cache_vec3:Set(boxer_effect_scale, boxer_effect_scale, boxer_effect_scale)
    if anim_skill == 2 then
        --SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "suixing", SoundType.FanType)
        --蓄力特效 
        GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_boxer_atk_03_hold", self.my_hero:GetTransform(), 1, boxer_effect_pos.e2d_boxer_atk_03_hold, cache_vec3)
    end
    self.my_hero:UpdatePos(cache_vec3:Set(360, 0, 0))
    if atk_sound_wait_t > 0 then
        coroutine.wait(atk_sound_wait_t)
    end
    SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "atk", SoundType.GameAct)

    cache_vec3:Set(boxer_effect_scale, boxer_effect_scale, boxer_effect_scale)
    if anim_skill == 2 then
        effect_wait_t = 0.44
        cache_vec3:Set(3, 3, 3)
    elseif anim_skill == 3 then
        cache_vec3:Set(3, 3, 3)
    end
    coroutine.wait(effect_wait_t - atk_sound_wait_t)
    
    --播放攻击特效
    GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, attack_effect_name, self.my_hero:GetTransform(), 1, boxer_effect_pos[attack_effect_name], cache_vec3)
    --受攻击方播放受击动画
    coroutine.wait(behit_wait_t - effect_wait_t)
    self.enemy_hero:PlayAnim("hit")
    --播放对方掉血飘字
    local skillNum = self.enemyNodeBinder.skillNum1
    local skillNumAnimator = self.enemyNodeBinder.skillNumAnimator1
    if data.arenaUserFightInfo.isCri then
        --爆击用红色
        skillNum = self.enemyNodeBinder.skillNum3
        skillNumAnimator = self.enemyNodeBinder.skillNumAnimator3
        skillNum.text = string.format("%s", data.arenaUserFightInfo.atk)
    else
        skillNum.text = string.format("-%s", data.arenaUserFightInfo.atk)
    end
    
    self:PlaySkillNumAnimator(skillNumAnimator)
    --吸血
    local skill_infos = self.room_info.arenaUserSkills
    local use_skill_info
    for _, skill_info in ipairs(skill_infos) do
        if req_data.skill == skill_info.skill then
            use_skill_info = skill_info
            break
        end
    end
    
    --回血 显示固定数值
    local skillNum2
    if use_skill_info ~= nil and use_skill_info.reviveRatio > 0 then
        local revive_num = math.floor(use_skill_info.reviveRatio * user_info.hitPoints + 0.5)
        if data.arenaUserFightInfo.revive ~= nil and revive_num < data.arenaUserFightInfo.revive then
            revive_num = data.arenaUserFightInfo.revive
        end
        skillNum2 = self.myNodeBinder.skillNum2
        skillNum2.text = string.format("+%s", revive_num)
        self:PlaySkillNumAnimator(self.myNodeBinder.skillNumAnimator2)
    end
    --暴击

    --隐藏飘字
    -- self.timerTable:Append(function()
    --     skillNum.gameObject:SetActive(false)
    --     if skillNum2 ~= nil then
    --         skillNum2.gameObject:SetActive(false)
    --     end
    -- end, 1, 1, true)

     --更新hp
    boss_info.curHitPoints = boss_info.curHitPoints - data.arenaUserFightInfo.atk
    if boss_info.curHitPoints < 0 then
        boss_info.curHitPoints = 0
    end
    local revive = data.arenaUserFightInfo.revive
    if revive ~= nil and revive > 0 then
        user_info.curHitPoints = user_info.curHitPoints + revive
        --不能超过当前生命值
        if user_info.curHitPoints > user_info.hitPoints then
            user_info.curHitPoints = user_info.hitPoints
        end
    end
    self:UpdateMyNode()
    self:UpdateEnemyNode(true)
    --self.enemyNodeBinder.fightingNum.text = data.arenaBossFightInfo.rawAtk

    --恢复位置
    local reset_pos_t = 0.2
    if anim_skill == 1 then
        reset_pos_t = 0.03
    elseif anim_skill == 2 then
        reset_pos_t = 0.32
    elseif anim_skill == 3 then
        reset_pos_t = 0.3
    end
    coroutine.wait(reset_pos_t)
    self.my_hero:UpdatePos(cache_vec3:Set(0, 0, 0))

    coroutine.wait(1 - reset_pos_t)
    self.my_hero:ChangeParent(myNodeBinder.roleNode)
    if data.arenaBossFightInfo.isRampage then
        self:CreateRampageEffect()
        self.boss_rampage_effect.gameObject:SetActive(true)
        self.enemyNodeBinder.fightingNum.text = data.arenaBossFightInfo.rawAtk
    else
        if self.boss_rampage_effect ~= nil then
            self.boss_rampage_effect.gameObject:SetActive(false)
        end
        --更新下攻击力
        self.enemyNodeBinder.fightingNum.text = data.arenaBossFightInfo.rawAtk
    end
    
    if boss_info.curHitPoints <= 0 then
        --boss已经死亡
    elseif data.arenaBossFightInfo.isStun then
        self:CreateStunEffect()
        self.boss_stun_effect.gameObject:SetActive(true)
        --对方回合
        self:ShowTurnEff(2)
        --处于眩晕中
        
        coroutine.wait(1.5)
    else
        if self.boss_stun_effect ~= nil then
            self.boss_stun_effect.gameObject:SetActive(false)
        end
        --对方回合
        self:ShowTurnEff(2)
        coroutine.wait(1.5)

        --播放位移特效
        GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_flickers_moves", self.enemy_hero:GetTransform(), 1, boss_effect_pos.e2d_flickers_moves, cache_vec3:Set(-boss_effect_scale, boss_effect_scale, boss_effect_scale))
        SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "move", SoundType.RoleAct)
        --对方攻击动画
        self.enemy_hero:PlayAnim("atk")
        coroutine.wait(0.03)
        self.enemy_hero:UpdatePos(cache_vec3:Set(-260, 0, 0))
        SoundManager.PlayWithPath(EResType.Audios_blazingsoul, "atk", SoundType.GameAct)
        local behit_wait_t = 0.5
        local effect_wait_t = 0.3
        coroutine.wait(effect_wait_t)
        GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_boss_atk_01", self.enemy_hero:GetTransform(), 1, boss_effect_pos.e2d_boss_atk_01, cache_vec3:Set(3, 3, 3))
        --受攻击方播放受击动画
        coroutine.wait(behit_wait_t - effect_wait_t)
        self.my_hero:PlayAnim("hit")
        --掉血飘字
        local skillNum = self.myNodeBinder.skillNum1
        local skillNumAnimator = self.myNodeBinder.skillNumAnimator1
        if data.arenaBossFightInfo.isCri then
            skillNum = self.myNodeBinder.skillNum3
            skillNumAnimator = self.myNodeBinder.skillNumAnimator3
        end
        skillNum.text = string.format("-%s", data.arenaBossFightInfo.atk)
        self:PlaySkillNumAnimator(skillNumAnimator)

        --隐藏飘字
        -- self.timerTable:Append(function()
        --     skillNum.gameObject:SetActive(false)
        -- end, 1, 1, true)

        user_info.curHitPoints = user_info.curHitPoints - data.arenaBossFightInfo.atk
        if user_info.curHitPoints < 0 then
            user_info.curHitPoints = 0
        end
        self:UpdateMyNode()

        local reset_pos_t = 0.2
        coroutine.wait(reset_pos_t)
        self.enemy_hero:UpdatePos(cache_vec3:Set(0, 0, 0))
        coroutine.wait(1 - reset_pos_t)
    end
   
    self.uiElemsBinder.turnNum.text = self.room_info.round
    for _, skillGo in ipairs(uiElemsBinder.skill_list) do
        skillGo:SetActive(true)
    end
    uiElemsBinder.autoBtn:SetActive(true)
    if not data.isGameEnd then
        --重新开始我的回合
        self:ShowTurnEff(1)

        coroutine.wait(1.5)
        self.is_play_fight_anim = false
        --去掉眩晕特效
        if self.boss_stun_effect ~= nil then
            self.boss_stun_effect.gameObject:SetActive(false)
        end
        coroutine.wait(0.5)
        self.fight_anim_cor = nil
        --记录一lun
        self:CheckAutoFight()
    else
        --
        self.is_play_fight_anim = false
        self.is_game_start = false
        if data.isWin then
            self.my_hero:PlayAnim("win")
            self.enemy_hero:PlayAnim("failure")
        else
            self.my_hero:PlayAnim("failure")
            self.enemy_hero:PlayAnim("win")
        end
        coroutine.wait(0.5)
        UIHelper.ShowView(UIViewDef.ActivityChallengeResult, data, self.room_info, function()
            self:Close()
        end)
        self.fight_anim_cor = nil
    end
    
    -- for i = 1, 3 do
    --     self.myNodeBinder["skillNum" .. i].gameObject:SetActive(false)
    -- end
    -- for i = 1, 3 do
    --     self.enemyNodeBinder["skillNum" .. i].gameObject:SetActive(false)
    -- end
end

function M:OnArenaRoomInfo(data, req_data, is_fail)
    if is_fail then
        self:Close()
        return
    end
    self.room_info = data
    self:UpdateMyNode()
    self:UpdateEnemyNode()
    self:UpdateSkillInfo()
    self.uiElemsBinder.turnNum.text = self.room_info.round

    if data.arenaBossRoomInfo.isRampage then
        self:CreateRampageEffect()
    end
    if data.arenaBossRoomInfo.isStun then
        self:CreateStunEffect()
    end

    self.timerTable:Append(function()
        --获取信息后立马开始我的回合
        self:ShowTurnEff(1)
    end, 0.5, 1, true)
    self.timerTable:Append(function()
        self.is_game_start = true
        self:CheckAutoFight()
    end, 1.5, 1, true)
end

--[[
     struct arenaRoomFightResult
    {
        0 require bool               isGameEnd;          // 游戏是否结束
        1 require bool               isWin;              // 是否赢了，游戏结束才有意义
        2 require arenaUserFightInfo arenaUserFightInfo; // 玩家战斗信息
        3 require arenaBossFightInfo arenaBossFightInfo; // boss战斗信息
    };
]]
function M:OnArenaRoomFight(data, req_data, is_net_error)
    self.is_req_fight = false
    if is_net_error then
        return
    end
    --更新信息
   local user_info = self.room_info.arenaUserRoomInfo
    user_info.actPoints = data.arenaUserFightInfo.actPoints
    if not data.isGameEnd then
        self.room_info.round = self.room_info.round + 1
    end

    self:UpdateMyNode()
    self:UpdateEnemyNode(true)
    self:UpdateSkillInfo()
    if self.fight_anim_cor ~= nil then
        coroutine.stop(self.fight_anim_cor)
    end
    self.fight_anim_cor = coroutine.start(self.ShowFightAnimCor, self, data, req_data)
    self.is_play_fight_anim = true
    if self.boss_stun_effect ~= nil then
        if not data.arenaBossFightInfo.isStun then
            self.boss_stun_effect.gameObject:SetActive(false)
        end
    end
    if self.boss_rampage_effect ~= nil then
        --boss死亡后 延迟还原
        if not data.isGameEnd then
            if not data.arenaBossFightInfo.isRampage then
                self.boss_rampage_effect.gameObject:SetActive(false)
            end
            self.enemyNodeBinder.fightingNum.text = data.arenaBossFightInfo.rawAtk
        end
    end
end

function M:OnArenaRoomQuitFight()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    local myNodeBinder = self.myNodeBinder
    local enemyNodeBinder = self.enemyNodeBinder
    myNodeBinder.nameTxt.text = i18NStr.role_name_20003
    
    self.auto_toggle:UpdateName({i18NStr.ACT_BATTLE_AUTOBATTLE})
    uiElemsBinder.turnName.text = i18NStr.ACT_BATTLE_TURN_NAME
end

return M
