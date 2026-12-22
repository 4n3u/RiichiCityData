--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:26:17
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local aim_times = 20
local role_boss = {
    [11] = true,
    [12] = true,
    [13] = true,
} 

local lightColor = Color.New(1, 1, 1, 1)   
local redColor = Color.New(255 / 255,144 / 255, 144 / 255, 1) 
local cache_vec3 = Vector3.New(0, 0, 0)
local BossEffectType = {
    Normal = "normal",
    Heart = "heart",
    Die = "die",
}

--动态的
local random_enter_msg = {}
local random_healthy_msg_90_100 = {}
local random_healthy_msg_40_90 = {}
local random_healthy_msg_0_40 = {}
local attack_down = nil
local random_attack_start_msg = {
    "ACT_FA_BATTLE_001",
    "ACT_FA_BATTLE_002",
    "ACT_FA_BATTLE_003",
    "ACT_FA_BATTLE_004"
}

local attack_effect_msg = {
    "ACT_FA_BATTLE_005",
    "ACT_FA_BATTLE_006",
    "ACT_FA_BATTLE_007",
    "ACT_FA_BATTLE_008"
}

local effect_sound = {
    "effect_wv_sword",
    "effect_wv_fire",
    "effect_wv_lighting",
    "effect_wv_wind",
}

local no_magic_msg = "ACT_FA_BATTLE_009"

local get_enter_msg = function()
    local enter_idx = math.random(1,#random_enter_msg)
    local key = random_enter_msg[enter_idx]
    return key
end

local get_health_msg =function(health)

    local list = random_healthy_msg_0_40
    if health >= 0.9 then
        list = random_healthy_msg_90_100
    elseif health >= 0.4 and health < 0.9 then
        list = random_healthy_msg_40_90
    end
    local random_idx = math.random(1,#list)
    return list[random_idx]
end

local get_attack_msg = function()

    local random_atk_idx = math.random(1,#random_attack_start_msg)
    local key = random_attack_start_msg[random_atk_idx]
    return key,random_atk_idx
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.whiteLoverModel = GameModules.ModelMgr:GetModel(EModelType.WhiteLoverModel)
    self.action_list_view = SimpleListView.new(uiElemsBinder.actionContent, uiElemsBinder.actionItem, self.OnInitActionItem, self.OnUpdateActionItem, self)
    self.show_action_list = {}
    self.free_action_list = {} --准备要播放的action
    self.boss_effect_cor = nil
    self.boss_hp_cor = nil
    self.main_cor = nil
    self.level_data = nil
    self.activity_id = nil
    self.boss_idx = nil
    self.boss_config = nil
    self.cur_magic_num = nil
    self.effect_id = nil
end

function M:OnShow(activity_id,level_data,boss_idx)
    self.timerTable = TimerTable.new()
    self.boss_idx = boss_idx
    self.activity_id = activity_id
    self.level_data = level_data
    self:RefreshBaseInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.attackBtn, self.OnClickAtk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.win, self.OnClickWin)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickGoods)
    
    Event.AddSelfListener(self, NetEvt.fantasyAdvFight, self.OnFantasyAdvFight) 
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnItemUpdate)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    SoundManager.StopAudioByType(SoundType.BackLiZhi)
    if not SoundManager.IsPlayActBgMusic("bgm_event_whiteLover") then
        SoundManager.PlayWithPath(EResType.Audios_whitelover, "bgm_event_whiteLover", SoundType.back, true)
    end  
end

--界面销毁
function M:OnDestroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopBossEffectCor()
    self:StopBossHpCor()
    self:StopMainCor()
end

function M:OnClickClose()
    self:Close()
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local level_data = self.level_data
    local total = level_data.bossHitPoints
    local bef_val = level_data.bossCurHitPoints
    local home_data = self.whiteLoverModel:GetMainPageData()
    local magicCrystal =  self.bagpackModel:GetItemNum(10071)
    self.cur_magic_num = magicCrystal
    local aft_val = level_data.bossCurHitPoints - magicCrystal * 10
    --初始化配置
    local boss_cfg = Configuration.boss_config[self.boss_idx]
    self.boss_config = boss_cfg
    if boss_cfg then
        random_enter_msg = boss_cfg.random_enter_msg
        random_healthy_msg_90_100 = boss_cfg.random_healthy_msg_90_100
        random_healthy_msg_40_90 = boss_cfg.random_healthy_msg_40_90
        random_healthy_msg_0_40 = boss_cfg.random_healthy_msg_0_40
        attack_down = boss_cfg.attack_down
        --播放bgm
        self:PlayActBGM(boss_cfg.bgm)
        --特殊boss
        if boss_cfg.show_hp then
            total = boss_cfg.show_hp
            bef_val = boss_cfg.show_hp - (level_data.bossHitPoints - level_data.bossCurHitPoints)
            local l_num = math.min(level_data.bossCurHitPoints,magicCrystal * 10)
            aft_val = bef_val - l_num
        end
    end

    local cur_health = bef_val / total
    uiElemsBinder.bg.sprite = csharp.ResourceMgr:LoadSprite("StoryImg", boss_cfg.war_scene, true)
    uiElemsBinder.hpSliderBef.fillAmount = cur_health
    uiElemsBinder.hpSliderAfter.fillAmount = aft_val / total
    uiElemsBinder.bossName.text = i18NStr[boss_cfg.boss_name]

    if level_data.type == 2 then
        uiElemsBinder.title.text = string.format("EX.%s",level_data.level - 17)
    else
        uiElemsBinder.title.text = string.format("EP.%s",level_data.level)
    end

    self:OnItemUpdate()
    uiElemsBinder.bossHp.text = CommonHelper.SplitNumberByChar(bef_val,3,",")
    --哪一种boss
    local boss_id = level_data.boss

    if role_boss[boss_id] then
        local go = uiElemsBinder["boss"..boss_id]
        go:SetActive(true)
        uiElemsBinder.boss.gameObject:SetActive(false)
    else
        local boss_name = string.format("boss_%s_%s",boss_id,BossEffectType.Normal)
        uiElemsBinder.boss.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle",boss_name)
        uiElemsBinder.boss.gameObject:SetActive(true)
    end

    --首次无伤进入 
    if total == bef_val then
        local key = get_enter_msg()
        table.insert(self.show_action_list,i18NStr[key])
        self.action_list_view:UpdateListData(self.show_action_list)
    end

    --健康状态
    local health_key = get_health_msg(cur_health)
    self:PlayAction(i18NStr[health_key])
end

function M:OnInitActionItem(item_info)

end

function M:OnUpdateActionItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.msg.text = data
end

--攻击
function M:OnClickAtk()
    --是否足够魔力
    CommonHelper.GameFlowLog("activity_FA_attack_click",self.level_data.level)
    if self.cur_magic_num  <= 0 then
        self:PlayAction(i18NStr[no_magic_msg])
        return 
    end
    --SEND
    self.whiteLoverModel:fantasyAdvFight(self.activity_id,self.level_data.level) 
end

function M:OnClickWin()
    self:Close()
end

function M:OnClickGoods(go)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10071, num = 1}, go.transform.position)
end

function M:PlayActBGM(bg_name)
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name, SoundType.back, true)
    end     
end

function M:PlayAction(msg)
    local cur_msg_len = #self.free_action_list
    table.insert(self.free_action_list,msg)
    if cur_msg_len <= 0 then
        local first_item = self.free_action_list[1]
        table.remove(self.free_action_list,1)
        self:PushActionInfo(first_item)
    end
end

function M:PushActionInfo(msg)
    self.timerTable:Append(function()
        --隐藏动画
        if self.show_action_list == nil then
            self.show_action_list = {}
         end
         table.insert(self.show_action_list,msg)
         self.action_list_view:UpdateListData(self.show_action_list)   
         csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.actionContent)  
         self.uiElemsBinder.scrollView.verticalNormalizedPosition = 0
         if #self.free_action_list > 0 then
            local cur_item = self.free_action_list[1]
            table.remove(self.free_action_list,1)
            self:PushActionInfo(cur_item)
        end
    end,1,1)
end

function M:CleanActionInfo()
    self.show_action_list = {}
    self.action_list_view:UpdateListData(self.show_action_list)
end

function M:OnFantasyAdvFight(data,req_data)
    --刷新界面显示
    if data then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.animRoot:Play("out_anim")
        self:StopMainCor()
        self.main_cor = coroutine.start(self.PlayMainEffect,self,data)
    end
end

function M:OnItemUpdate()
    --刷新数据
    local uiElemsBinder = self.uiElemsBinder
    local num = self.bagpackModel:GetItemNum(10071)
    uiElemsBinder.currencyNum.text = CommonHelper.SplitNumberByChar(num,3,",")
end

function M:PlayMainEffect(data)

    coroutine.wait(0.5)
    local uiElemsBinder = self.uiElemsBinder
    local key,atk_idx = get_attack_msg()
    local boss_name = i18NStr[self.boss_config.boss_name]
    local action_msg = string.format(i18NStr[key],boss_name)
    self:PlayAction(action_msg)
    --boss 血量
    --剩余 魔法值
    -- uiElemsBinder.currencyNum.text = CommonHelper.SplitNumberByChar(data.magicCrystal,3,",")
    self:OnItemUpdate()
    --效果
    self.cur_magic_num = self.bagpackModel:GetItemNum(10071)
    local atk_precent = data.atk / self.level_data.bossHitPoints

    --特殊怪
    if self.boss_config.show_hp then
        atk_precent = data.atk / self.boss_config.show_hp
    end

    local atk_eff_idx = 4
    if atk_precent < 0.1 then
        atk_eff_idx = 1
    elseif atk_precent >= 0.1 and atk_precent < 0.5 then
        atk_eff_idx = 2
    elseif atk_precent >= 0.5 and atk_precent < 1.0 then
        atk_eff_idx = 3
    end

    local boss_trans =  uiElemsBinder.boss.transform
    local level_data = self.level_data
    local boss_id = self.level_data.boss
    if role_boss[boss_id] then
        boss_trans = uiElemsBinder["boss"..boss_id].transform
    end

    
    uiElemsBinder.bossAni:Play("Boss_Hit_common")  
    self.effect_id = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_whitelover_"..atk_idx,boss_trans,3,cache_vec3:Set(0,0,0),cache_vec3:Set(2,2,2))
    SoundManager.PlayWithPath(EResType.Audios_whitelover, effect_sound[atk_idx], SoundType.RoleAct)
    --播放音效
    self:SwitchBossColor(BossEffectType.Heart)
    self:SwitchBossEffect(BossEffectType.Heart)

    local form_num = level_data.bossCurHitPoints
    local to_num = data.bossCurHitPoints
    local total_num = level_data.bossHitPoints
    if self.boss_config.show_hp then
        form_num = self.boss_config.show_hp - (level_data.bossHitPoints - level_data.bossCurHitPoints)
        to_num = self.boss_config.show_hp - (level_data.bossHitPoints - data.bossCurHitPoints)
        total_num = self.boss_config.show_hp
    end

    self:SliderRun(form_num,to_num,total_num,function()

        --是否是特殊的boss
        
        if self.boss_config.special_boss and data.bossCurHitPoints <= 0 then
            --关闭
            coroutine.wait(0.5)
            uiElemsBinder.blackMask.gameObject:SetActive(true)
            --黑屏
            csharp.Util.DOTweenFloatTo(function(x)
                local color = Color.New(0,0,0,x)
                uiElemsBinder.blackMask.color = color
            end,0,1,0.5)
            coroutine.wait(0.5)
            self:OnClickClose()
        else
            local key = attack_effect_msg[atk_eff_idx]
            local color_atk = string.format("<color=#F49354>%s</color>",data.atk)
            local msg = string.format(i18NStr[key], color_atk)
            self:PlayAction(msg)
            if data.bossCurHitPoints <= 0 then
                --Vectory!!!
                SoundManager.PlayWithPath(EResType.Audios_whitelover, "effect_wv_victory", SoundType.RoleAct)
                -- uiElemsBinder.animRoot:Play("Battle_Results")
                self:PlayAction(i18NStr[attack_down])
                self:SwitchBossEffect(BossEffectType.Die)
                uiElemsBinder.win:SetActive(true)
                coroutine.wait(0.5)
                if role_boss[boss_id] then
                    uiElemsBinder.bossAni.gameObject:SetActive(false)
                end
            else
                uiElemsBinder.animRoot:Play("into_anim")
                uiElemsBinder.bossAni:Play("Boss_idle_common")  
                self:SwitchBossColor(BossEffectType.Normal)
                self:SwitchBossEffect(BossEffectType.Normal)
            end       
        end     
    end)   
end

function M:SwitchBossEffect(effect_type)
    self:StopBossEffectCor()    
    self.boss_effect_cor = coroutine.start(self.BossEffect, self,effect_type)
end

function M:BossEffect(effect_type)
    local boss_id = self.level_data.boss 
    local uiElemsBinder = self.uiElemsBinder
    if role_boss[boss_id] then
        --角色
        local go = uiElemsBinder["boss"..boss_id]
        local ele = CommonHelper.GetUIElemBinder(go)
        if effect_type == BossEffectType.Die then
            ele.face1.gameObject:SetActive(false)
            ele.face2.gameObject:SetActive(true)
        elseif effect_type == BossEffectType.Heart  then
            ele.face1.gameObject:SetActive(false)
            ele.face2.gameObject:SetActive(true)
            coroutine.wait(1)
            ele.face1.gameObject:SetActive(true)
            ele.face2.gameObject:SetActive(false)
        else
            ele.face1.gameObject:SetActive(true)
            ele.face2.gameObject:SetActive(false)
        end
    else
        if effect_type == BossEffectType.Die then
            local boss_name_1 = string.format("boss_%s_%s",boss_id,effect_type)
            uiElemsBinder.boss.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle",boss_name_1)
        else
            local boss_name_1 = string.format("boss_%s_%s",boss_id,effect_type)
            local boss_name_2 = string.format("boss_%s_%s",boss_id,BossEffectType.Normal)
            uiElemsBinder.boss.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle",boss_name_1)
            coroutine.wait(1)
            uiElemsBinder.boss.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle",boss_name_2)
        end
    end
end

function M:SwitchBossColor(effect_type)
    local boss_id = self.level_data.boss 
    local uiElemsBinder = self.uiElemsBinder
    local color = effect_type == BossEffectType.Heart and redColor or lightColor
    if role_boss[boss_id] then
        local go = uiElemsBinder["boss"..boss_id]
        local ele = CommonHelper.GetUIElemBinder(go)
        if ele then
            ele.face1.color = color
            ele.face2.color = color
            ele.boss.color =color
        end
    else
        uiElemsBinder.boss.color = color
    end
end

function M:AnimSlider(from ,to,max,call_back)
    self:StopBossHpCor()
    self.boss_hp_cor = coroutine.start(self.SliderRun,self,from,to,max,call_back)
end

function M:SliderRun(from,to,max,call_back)
    local uiElemsBinder = self.uiElemsBinder
    local step = (to - from) / aim_times
    local cur_val = from
    for i = 1,aim_times do
        if i == aim_times then
            uiElemsBinder.hpSliderBef.fillAmount = to / max
            uiElemsBinder.bossHp.text = CommonHelper.SplitNumberByChar(to,3,",")
            if call_back then
                call_back()
            end
        else
            cur_val = cur_val + step
            uiElemsBinder.hpSliderBef.fillAmount = cur_val / max
            uiElemsBinder.bossHp.text = CommonHelper.SplitNumberByChar(math.floor(cur_val),3,",")
        end
        coroutine.wait(0.01)
    end
end


function M:StopMainCor()

    if self.main_cor then
       coroutine.stop(self.main_cor)
       self.main_cor = nil
    end
end

function M:StopBossEffectCor()
    if self.boss_effect_cor then
        coroutine.stop(self.boss_effect_cor)
        self.boss_effect_cor = nil
    end
end

function M:StopBossHpCor()
    if self.boss_hp_cor then
        coroutine.stop(self.boss_hp_cor)
        self.boss_hp_cor = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

end

return M
