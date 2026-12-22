--[[
    热更 / 重启 Lua 虚拟机后，AssetBundleManager 里有两块状态 C# 的 Clear()/Init() 不会重置：
      1. AssetBundleHelper.sDependenciesCache（静态依赖缓存，换 manifest 后仍是旧表）
      2. AssetBundleManager.AssetBundleToDownType（包 -> 下载类型 的记录）
    这里用反射在 Lua 侧补一次清理。所有调用都包在 pcall 里，失败只打日志，不影响启动。
    调用时机：InitStartUp 里 ResourceMgr:ReLoad() 之后、进游戏之前。
]]

local M = {}

-- BindingFlags.Instance(4) | BindingFlags.NonPublic(32)，直接用数字，避免依赖枚举位运算
local BINDING_INSTANCE_NONPUBLIC = 36

local function info(msg)
    if log then
        log("[ResBundleGuard] " .. msg)
    else
        print("[ResBundleGuard] " .. msg)
    end
end

local function err(msg)
    if logError then
        logError("[ResBundleGuard] " .. msg)
    else
        print("[ResBundleGuard][ERROR] " .. msg)
    end
end

local reflectReady = false
local mABMgr_field, downType_field, clearDepCache_m

local function initReflection()
    if reflectReady then
        return true
    end
    local ok, e = pcall(function()
        require 'tolua.reflection'
        tolua.loadassembly("Assembly-CSharp")

        local ResourceManager_t = typeof("GameFrame.ResourceManager")
        local AssetBundleManager_t = typeof("GameBase.AssetBundleManager")
        local AssetBundleHelper_t = typeof("GameBase.AssetBundleHelper")

        mABMgr_field = tolua.getfield(ResourceManager_t, "mABMgr", BINDING_INSTANCE_NONPUBLIC)
        downType_field = tolua.getfield(AssetBundleManager_t, "AssetBundleToDownType", BINDING_INSTANCE_NONPUBLIC)
        clearDepCache_m = tolua.getmethod(AssetBundleHelper_t, "ClearCacheDependencies")
    end)
    if not ok then
        err("initReflection failed: " .. tostring(e))
        return false
    end
    if mABMgr_field == nil or clearDepCache_m == nil then
        err("initReflection: some members not found, C# side may have changed")
        return false
    end
    print("ResetManagerState");
    reflectReady = true
    return true
end

-- 清空一个 C# Dictionary：优先走 ToLua 的泛型 Dictionary 导出，失败再走反射
local function clearDict(dict)
    if dict == nil then
        return true
    end
    local ok = pcall(function() dict:Clear() end)
    if ok then
        return true
    end
    ok = pcall(function()
        local m = tolua.getmethod(dict:GetType(), "Clear")
        m:Call(dict)
    end)
    return ok
end

function M.ResetManagerState(tag)
    tag = tag or ""
    if not initReflection() then
        return
    end

    -- 1. 静态依赖缓存：换 manifest 后必须清，否则热更前查过依赖的包会一直用旧依赖表
    local ok, e = pcall(function() clearDepCache_m:Call() end)
    if not ok then
        err(tag .. " ClearCacheDependencies failed: " .. tostring(e))
    end

    -- 2. 包 -> 下载类型 的记录，随 bundle 一起重置
    if downType_field ~= nil then
        pcall(function()
            local mgr = mABMgr_field:Get(csharp.ResourceMgr)
            if mgr ~= nil and not clearDict(downType_field:Get(mgr)) then
                err(tag .. " clear AssetBundleToDownType failed")
            end
        end)
    end

    info(tag .. " ResetManagerState done")
end

return M
