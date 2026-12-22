--[[
    16033 胡牌特效（Hu_KJlinkage_FX）的特殊表现
    Animator（binder 的 anim）有两套动画，默认状态是 Base：
        满贯以上 -> 必播 Special
        否则     -> 50% 播 Special
]]
local HuEffectBase = require("ProceStates/Game/HuEffect/HuEffectBase")
local HuEffectScene = require("ProceStates/Game/HuEffect/HuEffectScene")
local HuEffectHelper = require("ProceStates/Game/HuEffect/HuEffectHelper")

local M = class(HuEffectBase)

local ANIM_BASE = "Hu_KJlinkage_Base_FX"
local ANIM_SPECIAL = "Hu_KJlinkage_Special_FX"
local SPECIAL_RATE = 0.5    --没到满贯时播 Special 的概率

local AUDIO_BASE = "se_he_16033_1"
local AUDIO_SPECIAL = "se_he_16033_2"

--预览每次播放都会新建一个 HuEffectAction 实例，轮换计数只能放模块级
local preview_play_idx = 0

local function PlayAnim(ele, anim_name)
    if ele == nil or ele.anim == nil then
        return
    end
    ele.anim:Play(anim_name, 0, 0)
end

--is_big_hu 为 true 必播 Special，否则按概率
local function PlayHuAnim(ele, is_big_hu)
    local anim_name = ANIM_BASE
    local sound_name = AUDIO_BASE
    if is_big_hu or math.random() < SPECIAL_RATE then
        anim_name = ANIM_SPECIAL
        sound_name = AUDIO_SPECIAL
    end
    PlayAnim(ele, anim_name)
    SoundManager.Play(sound_name, SoundType.GameAct)
end

--预览不走概率，Base / Special 轮流播
local function PlayPreviewAnim(ele)
    preview_play_idx = preview_play_idx + 1

    PlayAnim(ele, preview_play_idx % 2 == 1 and ANIM_BASE or ANIM_SPECIAL)
    SoundManager.Play(preview_play_idx % 2 == 1 and AUDIO_BASE or AUDIO_SPECIAL, SoundType.GameAct)
end

local function SetHuCardPos(ele, world_pos)
     for i=1, #ele.huCardPosList do
        local tr = ele.huCardPosList[i]
        tr.position = world_pos
    end
end

local SceneHandler = {}

function M:Init()
    self.handler = SceneHandler[self.ctx.scene]
    self.event_trigger = nil
end

function M:OnCreated()
    local handler = self.handler
    if handler and handler.OnCreated then
        handler.OnCreated(self, self.ctx)
    end
end

function M:OnPlayAudio()
    local handler = self.handler
    if handler and handler.OnPlayAudio then
        return handler.OnPlayAudio(self, self.ctx) == true
    end
    return false
end

function M:GetWaitOffset()
    local handler = self.handler
    if handler and handler.GetWaitOffset then
        return handler.GetWaitOffset(self, self.ctx) or 0
    end
    return 0
end

function M:OnFinish()
    local handler = self.handler
    if handler and handler.OnFinish then
        handler.OnFinish(self, self.ctx)
    end
end

function M:Release()
    if self.event_trigger then
        self.event_trigger.luaFunc = nil
        self.event_trigger = nil
    end
    self.handler = nil
    self.super.Release(self)
end

--------------------------------------------------
-- 预览（TableEquipPreviewView）
--------------------------------------------------
SceneHandler[HuEffectScene.Preview] =
{
    OnCreated = function(self, ctx)
        local ele = CommonHelper.GetUIElemBinder(ctx.effect_go)
        if ele then
            ele.selfObj.transform.position = Vector3.New(0, 0, 0)
            PlayPreviewAnim(ele)
            SetHuCardPos(ele, ctx.world_pos)
        end
    end,

    OnFinish = function(self, ctx)
        
    end,

    OnPlayAudio = function(self, ctx)
        return true
    end,
}

--------------------------------------------------
-- 局内：普通玩法（ShowActionComponent）
--------------------------------------------------
SceneHandler[HuEffectScene.GameNormal] =
{
    OnCreated = function(self, ctx)
        local ele = CommonHelper.GetUIElemBinder(ctx.effect_go)
        if ele then
            ele.selfObj.transform.position = Vector3.New(0, 0, 0)
            PlayHuAnim(ele, HuEffectHelper.IsBigHu(ctx))
            SetHuCardPos(ele, ctx.world_pos)
        end
    end,

    OnFinish = function(self, ctx)

    end,

    OnPlayAudio = function(self, ctx)
        return true
    end,
}

return M
