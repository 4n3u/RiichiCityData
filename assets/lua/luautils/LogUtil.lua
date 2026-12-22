--[[    Copyright(c) LanwuGame
    Creator     : lgb
    Date        : 5/23/2020 6:26:23 PM
    Comment: 输出日志
]]

LogUtil = {}
local this = LogUtil
this.hasLog = true

-- 全局accountid，username只用于标识bugly, 方便在后台搜索
G_LOG_UID = ""

local cache_common_log_data_queue
local function get_common_data()
    local common_data = {}
    common_data.client_ver = AppInfo.GetFullVersion()
    local os = "windows"
    local Application = UnityEngine.Application
    local RuntimePlatform = UnityEngine.RuntimePlatform
    --const.os_type
    if Application.isEditor then
        os = "windows editor"
    elseif Application.platform == RuntimePlatform.Android then
        os = "android"
    elseif Application.platform == RuntimePlatform.WebGLPlayer then
        os = "webgl"
    elseif Application.platform == RuntimePlatform.WindowsPlayer then
        os = "windows"
    elseif Application.platform == RuntimePlatform.OSXPlayer then
        os = "mac"
    elseif Application.platform == RuntimePlatform.IPhonePlayer then
        os = "ios"
    elseif Application.platform == RuntimePlatform.LinuxPlayer then
        os = "linux"
    else
        os = "ios"
    end
    
    common_data.os = os
    common_data.os_ver = csharp.SystemInfo.deviceModel or ""
    common_data.device_id = csharp.SystemInfo.deviceUniqueIdentifier
    return common_data
end

local function get_cache_log_data()
    if cache_common_log_data_queue == nil and Queue ~= nil then
        cache_common_log_data_queue = Queue.new()
    end
    local cache_data
    if cache_common_log_data_queue ~= nil then
        cache_data = cache_common_log_data_queue:DeQueue()
    end
    if cache_data == nil then
        local common_data = get_common_data()
    
        cache_data = {}
        cache_data.__logs__ = {[1] = common_data}
    end
    local __topic__ = "dev"
    if AppInfo.Environment == EnvType.PROD then
        __topic__ = "release"
    end
    cache_data.__topic__ = __topic__
    return cache_data
end

local function add_cache_log_data(data)
    --发送完成后回收
    if cache_common_log_data_queue ~= nil then
        cache_common_log_data_queue:EnQueue(data)
    end
end

function LogUtil.SetUID(uid)
    G_LOG_UID = uid
end

function LogUtil.log(str, ...)
    if this.hasLog then
        if type(str) == "string" and ... ~= nil then
            str = string.format(str, ...)
        end
        local luaStackStr = debug.traceback(str, 2)
        csharp.Util.Log(luaStackStr)
    end
end

local flow_log_url = "https://hwmaj-client.ap-northeast-1.log.aliyuncs.com/logstores/error-log/track"
local header = {["x-log-apiversion"] = "0.6.0"}
local function flowLog(request, params, params2, params3, url, with_net_error)
    if GameModules ~= nil and not GameModules.CheckHttpReq(request, false) then
        log("flowLog error= %s====%s", request.error, url)
    end
end
-- 错误日志--
function LogUtil.logError(str, ...)
    if type(str) == "string" and ... ~= nil then
        str = string.format("%s:%s:" .. str, AppInfo.Environment, AppInfo.GetFullVersion(), ...)
    end
    -- if G_LOG_UID ~= nil and G_LOG_UID ~= "" then
    --     str = str .. "/uid:" .. G_LOG_UID
    -- end
    str = debug.traceback(str, 2)
    csharp.Util.LogError(str)
    --上传到阿里云
    if HttpUtil ~= nil then
        local data = get_cache_log_data()
        data.__logs__[1].error = str
        data.__logs__[1].user_id = tostring(G_LOG_UID)
        HttpUtil.PostByJson(flow_log_url, data, flowLog,header,true, add_cache_log_data)
    end
end

-- 警告日志--
function LogUtil.logWarn(str, ...)
    if this.hasLog then
        if type(str) == "string" and ... ~= nil then
            str = string.format(str, ...)
        end
        str = debug.traceback(str, 2)
        csharp.Util.LogWarning(str)
    end
end

-- 调试日志--
function LogUtil.logDebug(...)
    if this.hasLog then
        local args = {...}
        local str = ""
        local isTable = false
        for i = 1, #args do
            local msg = args[i]
            if type(msg) == "table" then
                isTable = true
                str = str .. "" .. TableUtil.ToString(msg)
            else
                str = str .. tostring(msg) .. "\t"
            end
        end
        if isTable then
            this.logWarn(string.format("<color=orange>%s</color>", "print_table:"))
        end
        str = str == "" and "nil" or str
        this.logWarn(string.format("<color=orange>%s</color>", str))
    end
end

-- Table日志--
function LogUtil.PrintTable(tbl, level, filteDefault)
    if this.hasLog then
        TableUtil.PrintTable(tbl, level, filteDefault)
    end
end

function LogUtil.logOrange(str, ...)
    if this.hasLog then
        if type(str) == "string" and ... ~= nil then
            str = string.format(str, ...)
        end
        local luaStackStr = debug.traceback(str, 2)
        csharp.Util.Log(string.format("<color=orange>%s</color>", luaStackStr))
    end
end

function LogUtil.logYellow(str, ...)
    if this.hasLog then
        if type(str) == "string" and ... ~= nil then
            str = string.format(str, ...)
        end
        local luaStackStr = debug.traceback(str, 2)
        csharp.Util.Log(string.format("<color=yellow>%s</color>", luaStackStr))
    end
end

return LogUtil