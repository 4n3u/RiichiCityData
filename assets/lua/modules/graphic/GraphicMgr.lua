--一些 图像、shader实现下过管理
---@class GraphicMgr
local M = class()

local Matrix4x4 = UnityEngine.Matrix4x4
local Shader = UnityEngine.Shader
local Application = csharp.Application
local RuntimePlatform = csharp.RuntimePlatform
local Util = csharp.Util
local PlayerPrefs = csharp.PlayerPrefs
local Time = Time
local IsNil = FunctionUtil.IsNil

--特效等显示的等级,根据当前手机CPU 内存进行分类
LODLevel = {
    Low = 1,
    Mid = 2,
    High = 3
}

local LODLevel = LODLevel

local cur_lod_level = LODLevel.High
--是否开启省电模式
local is_save_power = false

function M:Init()
    self:InitLOD()
    log("cur_lod_level %s", cur_lod_level)
    EffectLod.LodLevel = cur_lod_level
end

--暂时只有安卓平台猜区分性能
function M:InitLOD()
    -- body
    if Application.platform == RuntimePlatform.Android then
        if not UnityEngine.SystemInfo.SupportsTextureFormat(Util.GetTextureFormatByInt(51)) then
            --不支持astc的都是低端机
            cur_lod_level = LODLevel.Low
            log("not support astc lod is low")
            return
        end

        if UnityEngine.SystemInfo.graphicsShaderLevel <= 20 then
            --Shader Model 2.0或者以下的都是 低端机
            cur_lod_level = LODLevel.Low
            log("graphic shader level < 2.0, = %s", UnityEngine.SystemInfo.graphicsShaderLevel)
            return
        end

        --内存大小
        local memorySize = UnityEngine.SystemInfo.systemMemorySize
        if memorySize <= 4 * 1024 then
            --4G以下都是低端机
            cur_lod_level = LODLevel.Low
            log("system memory size = %s", memorySize)
            return
        end

        --处理器频率
        local processorFrequency = UnityEngine.SystemInfo.processorFrequency
        log("processorFrequency = %s", processorFrequency)
        if processorFrequency ~= 0 and processorFrequency <= 2200 then
            cur_lod_level = LODLevel.Low
            return
        end
        --核心数
        local processorCount = UnityEngine.SystemInfo.processorCount

        if processorCount <= 4 then
            --4核以下都是低端
            cur_lod_level = LODLevel.Low
            log("processor count = %s", processorCount)
            return
        end
    end
end


function M:GetLODLevel()
    if is_save_power then
        return LODLevel.Low
    end

    return cur_lod_level
end

--根据性能等级 设置lod
function M:SetLOD(lowGo, middleGo)
    local lod_level = self:GetLODLevel()
    if lod_level == LODLevel.Low and not IsNil(lowGo) then
        lowGo:SetActive(false)
    end

    if lod_level == LODLevel.Mid and not IsNil(middleGo) then
        lowGo:SetActive(middleGo)
    end
end

function M:IsSupportASTC()
    if Application.platform == RuntimePlatform.Android then
        if not UnityEngine.SystemInfo.SupportsTextureFormat(Util.GetTextureFormatByInt(51)) then
            return false
        end
    end

    return true
end

return M
