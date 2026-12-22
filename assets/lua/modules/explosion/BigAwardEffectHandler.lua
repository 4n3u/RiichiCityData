--[[
    爆大奖效果
]]

local cache_vec3 = Vector3.New(0, 0, 0)
local cache_color = Color.New(1, 1, 1, 1)
local TimerTable = require "Common/TimerTable"
local timer_table = TimerTable.new()
local DOTween = csharp.DOTween
--特效节点的缓存 effect_name -> list
local effect_cache_tab = {}

--爆奖动画都是在这个路径下,  且命名规则统一
local effect_path = "Effect"
--local effect_name_prefix = "effect_jinbi_"
local effect_name_prefix = "E2D_bigward_"


local M = class()

local function GetEffectCache(key)
    local cache_list = effect_cache_tab[key]
    if cache_list == nil then
        return
    end
    return cache_list:pop()
end

local function SetEffectCache(key, info)
    local cache_list = effect_cache_tab[key]
    if cache_list == nil then
        cache_list = list:new()
        effect_cache_tab[key] = cache_list
    end

    info.trans.gameObject:SetActive(false)
    cache_list:push(info)
end

local function InitEffectInfo(effect_trans, effectID)
    -- body
    local effect_info = {}
    effect_info.trans = effect_trans
    effect_info.num_trans = effect_trans:Find("Text")
    effect_info.num_txt = effect_info.num_trans:GetComponent("Text")
    effect_info.effectID = effectID

    return effect_info
end

local function DoTweenAnim(effect_info, seq)
    local t1 = effect_info.trans:DOScale(cache_vec3:Set(1, 1, 1), 1)
    local t2 = effect_info.num_trans:DOScale(cache_vec3:Set(1.3, 1.3, 1.3), 0.5)
    local t3 = effect_info.num_trans:DOScale(cache_vec3:Set(1, 1, 1), 0.5)

    seq:Append(t1)
    seq:Append(t2)
    seq:Append(t3)

    return 2
end

--结束动画
local function DoTweenAnimFinish(effect_info, seq)
    -- body
    local t = effect_info.trans:DOScale(cache_vec3:Set(0.3, 0.3, 0.3), 0.5)
    seq:Append(t)
    return 0.5
end

function M:ctor(data)

end

function M:CreateEffect(reward_type, start_num, add_num)
    local effect_name
    if reward_type == 0 then
        effect_name = effect_name_prefix .. "1"
    else
        effect_name = effect_name_prefix .. reward_type
    end

    local effect_info = GetEffectCache(effect_name)
    if effect_info == nil then
        local effectMgr = GameModules.EffectMgr
        local effectID = effectMgr:PlayEffect(effect_path, effect_name, EffectType.CombatTop_2D)
        local effect_trans = effectMgr:GetEffectTrans(effectID)
        effect_info = InitEffectInfo(effect_trans, effectID)
        effect_info.cache_key = effect_name
    else
        effect_info.trans.gameObject:SetActive(true)
    end
    
    local effect_trans = effect_info.trans
    effect_trans.localPosition = cache_vec3:Set(0, 0, 0)

    table.insert(self.effect_info_tab, effect_info)
    effect_info.idx = #self.effect_info_tab

    --滚动数字
    csharp.Util.RollText(start_num, start_num + add_num, 1, effect_info.num_txt , false)
    --todo: shake_camera_fun(1.5, 1)
    --SoundManager.Play(string.format("ui_reward_%s", i), SoundType.UI, false)
    
    return effect_info
end

local function OnPlayCor(self)
    local reward_type = self.reward_type
    local show_num = self.show_num

    local seq = DOTween.Sequence()
    --总时长
    local duratioin = 0

    local last_effect_info
    local last_num = 0
    for i = 1, reward_type do
        local add_num = show_num / reward_type
        local effect_info = self:CreateEffect(reward_type, last_num, add_num)
        local d1 = DoTweenAnim(effect_info, seq)
        duratioin = duratioin + d1
        SoundManager.Play("ui_reward_" .. i, SoundType.UI)
        last_num = last_num + add_num
        coroutine.wait(d1)
        table.remove(self.effect_info_tab, effect_info.idx)
        if i == reward_type then
            last_effect_info = effect_info
        else
            SetEffectCache(effect_info.cache_key, effect_info)
        end
        
    end

    --最终结束
    if last_effect_info ~= nil then
        local d2 = DoTweenAnimFinish(last_effect_info, seq)
        duratioin = duratioin + d2
        SoundManager.Play("ui_reward_s", SoundType.UI)
        coroutine.wait(d2)
        SetEffectCache(last_effect_info.cache_key, last_effect_info)
    end

    self:OnHandleEnd()
end

local function OnDelayTimer(self)
    self.delay_timer = nil
    self:OnStartPlay()
end

function M:OnStartPlay()
    self.cor = coroutine.start(OnPlayCor, self)
end

--[[
    配置表里面配置的 RewardType
]]
function M:Play(delay_time, reward_type, show_num, cb_fun, cb_param)

    self.effect_info_tab = {}
    self.reward_type = reward_type
    self.show_num = show_num
    self.cb_fun = cb_fun
    self.cb_param = cb_param

    if delay_time ~= nil and delay_time > 0 then
        self.delay_timer = timer_table:Append(OnDelayTimer, delay_time, 1, self)
    else
        self:OnStartPlay()
    end

end

function M:OnHandleEnd()
    if self.cb_fun ~= nil then
        self.cb_fun(self.cb_param)
        self.cb_fun = nil
    end

    self:Destroy()
end

function M:Destroy()
    if self.cor ~= nil then
        coroutine.stop(self.cor)
        self.cor = nil
    end

    if self.delay_timer ~= nil then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end

    if self.effect_info_tab ~= nil then
        for __, effect_info in ipairs(self.effect_info_tab) do
            SetEffectCache(effect_info.cache_key, effect_info)
        end
        self.effect_info_tab = nil 
    end
end

--统一清理缓存资源
local function Clear()
    for __, effect_info in pairs(effect_cache_tab) do
        local effectMgr = GameModules.GetModule(EGameModuleType.EffectMgr)
        effectMgr:DestroyEffect(effect_info.effectID)
    end
    effect_cache_tab = {}
end
return {new = M.new, Clear = Clear}