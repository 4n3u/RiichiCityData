--[[
    胡牌特效特殊表现的分发器
    脚本由 effect_config 的 effectScriptName 指定（只填文件名，如 HuEffect_16033），
    文件放在 CustomComp 目录下
    调用方只管调钩子，没配脚本的特效这里全是空操作；
    脚本里报错也不会打断外面的胡牌流程，只打一条 error 日志
]]
---@class HuEffectAction
local M = class()

local SCRIPT_DIR = "ProceStates/Game/HuEffect/CustomComp/"

local function SafeCall(self, fn_name, ...)
    local script = self.script
    local fn = script and script[fn_name]
    if fn == nil then
        return nil
    end
    local ok, ret = pcall(fn, script, ...)
    if not ok then
        logError("HuEffectAction: effect_id=%s %s error: %s", tostring(self.effect_id), fn_name, tostring(ret))
        return nil
    end
    return ret
end

function M:ctor(effect_id, ctx)
    self.effect_id = effect_id
    self.script = nil
    self.finished = false
    if effect_id == nil then
        return
    end
    local effect_cfg = GameModules.EffectMgr:GetEffectConfig(effect_id)
    local script_name = effect_cfg and effect_cfg.effectScriptName
    if script_name == nil or script_name == "" then
        return
    end
    local script_path = SCRIPT_DIR .. script_name
    local ok, ret = pcall(function()
        local script_cls = require(script_path)
        return script_cls.new(effect_id, ctx)
    end)
    if ok then
        self.script = ret
    else
        logError("HuEffectAction: effect_id=%s create script(%s) error: %s", tostring(effect_id), script_path, tostring(ret))
    end
end

function M:OnCreated()
    SafeCall(self, "OnCreated")
end

function M:OnPlayAudio()
    return SafeCall(self, "OnPlayAudio") == true
end

function M:GetWaitOffset()
    return SafeCall(self, "GetWaitOffset") or 0
end

--正常播完；重复调用只生效一次
function M:OnFinish()
    if self.finished then
        return
    end
    self.finished = true
    SafeCall(self, "OnFinish")
end

--没播完就被打断（切场次、退出牌桌、重开预览），一样要让脚本还原现场
function M:Release()
    if self.script then
        if not self.finished then
            self.finished = true
            SafeCall(self, "OnInterrupt")
        end
        SafeCall(self, "Release")
        self.script = nil
    end
    self.effect_id = nil
end

return M
