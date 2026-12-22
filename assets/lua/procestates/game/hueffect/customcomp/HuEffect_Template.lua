--[[
    模板
    胡牌特效的特殊表现
    用法：拷一份改名成 HuEffect_<特效id>，再把文件名填到 effect_config 对应特效的 effectScriptName
    预览和局内分开实现，局内再按玩法分；加新玩法只加一张 SceneHandler 表，互不影响

    ctx = {
+        scene          = HuEffectScene.Preview,
+        view           = self,
+        effect_go      = self.effect_go,
+        aim_go         = aim,
+        world_pos      = hu_world_pos,
+        uiElemsBinder  = uiElemsBinder,
+        sceneEleBinder = self.sceneEleBinder,
+        cameraAnimator = self.cameraAnimator,
+        timerTable     = self.timerTable,
+    }
]]
local HuEffectBase = require("ProceStates/Game/HuEffect/HuEffectBase")
local HuEffectScene = require("ProceStates/Game/HuEffect/HuEffectScene")

local M = class(HuEffectBase)

--各场景的实现，缺哪个钩子就不写，默认走基类的空实现
local SceneHandler = {}

function M:Init()
    self.handler = SceneHandler[self.ctx.scene]
    --挂到特效上的回调，Release 时要断掉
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
        --可用：ctx.effect_go / ctx.aim_go / ctx.world_pos / ctx.cameraAnimator
        --      ctx.uiElemsBinder / ctx.sceneEleBinder / ctx.timerTable
        --local ele = CommonHelper.GetUIElemBinder(ctx.effect_go)
    end,

    OnFinish = function(self, ctx)
        --TODO 预览结束时的还原（镜头等）
        --ctx.cameraAnimator:Play("CameraStatic")
    end,
}

--------------------------------------------------
-- 局内：普通玩法（ShowActionComponent）
--------------------------------------------------
SceneHandler[HuEffectScene.GameNormal] =
{
    OnCreated = function(self, ctx)
        --可用：ctx.effect_go / ctx.card_go / ctx.hu_card / ctx.world_pos
        --      ctx.camera_effect / ctx.componentOwner / ctx.timerTable / ctx.action
        --      ctx.player / ctx.is_big_hu
        --番数、役种等业务数据用 HuEffectHelper 取，不要往 ctx 加字段：
        --local HuEffectHelper = require("ProceStates/Game/HuEffect/HuEffectHelper")
        --local info = HuEffectHelper.GetWinInfo(ctx)
        --local ele = CommonHelper.GetUIElemBinder(ctx.effect_go)
        --ctx.camera_effect:PlayAnimation("xxx")
        --self.event_trigger = ele.eventTrigger
        --self.event_trigger.luaFunc = function(event_idx) ... end
    end,

    OnFinish = function(self, ctx)
        --TODO 局内结束时的还原
        --ctx.camera_effect:PlayAnimation("MainCamera_Default")
    end,
}

--------------------------------------------------
-- 局内：血流玩法（BleedRongDisplayCor / BleedZiMoDisplayCor）
-- 需要时再接
--------------------------------------------------
--SceneHandler[HuEffectScene.GameBleed] = { ... }

return M
