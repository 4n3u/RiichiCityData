--[[
    启动前打点，主要是整个游戏未启动前(Game未初始化)
]]
local M = {}
local Application = UnityEngine.Application
local RuntimePlatform = UnityEngine.RuntimePlatform
local SystemInfo = UnityEngine.SystemInfo

local game_flow_config = {
    start_up = {
        f1 = "1",
        f2 = "1",
        f3 = "1",
        f4 = "1",
        f5 = "1",
    },
    start_up_end = {
        f1 = "2",
        f2 = "2",
        f3 = "2",
        f4 = "2",
        f5 = "2",
    },
    login_richiicity_display={
        f1 = "1010",
        f2 = "0",
        f3 = "0",
        f4 = "0",
        f5 = "0",
    },
    login_version_acquisition={
        f1 = "1010",
        f2 = "0",
        f3 = "0",
        f4 = "0",
        f5 = "1",
    },
    login_richiicity_hmr={
        f1 = "1010",
        f2 = "0",
        f3 = "0",
        f4 = "0",
        f5 = "2",
    },
    login_richiicity_force_update={
        f1 = "1010",
        f2 = "0",
        f3 = "0",
        f4 = "0",
        f5 = "3",
    },
    resource_login_minimal_install_download={
        f1 = "2080",
        f2 = "0",
        f3 = "0",
        f4 = "0",
        f5 = "1",
    },
    resource_login_full_install_download={
        f1 = "2080",
        f2 = "0",
        f3 = "0",
        f4 = "0",
        f5 = "2",
    },

}

local function flowLog(request, params, params2, params3, url, with_net_error)
    if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError  then
        logError("LogFlow error %s", request.error)
    end
end

local flow_log_url = "https://hwmaj-client.ap-northeast-1.log.aliyuncs.com/logstores/flow-log/track"
local header = {["x-log-apiversion"] = "0.6.0"}
function M.LogFlow(key, __topic__)
    local common_data = {}
    if __topic__ == nil then
        __topic__ = "dev"
        if AppInfo.Environment == EnvType.PROD then
            __topic__ = "release"
        end
    end

    common_data.client_ver = AppInfo.GetFullVersion()

    local platform = 3
    local os = "windows"
    if Application.isEditor then
        platform = 3
        os = "windows"
    elseif Application.platform == RuntimePlatform.Android then
        platform = 1
        os = "android"
    elseif Application.platform == RuntimePlatform.WebGLPlayer then
        platform = 4
        os = "WebGL"
    elseif Application.platform == RuntimePlatform.WindowsPlayer then
        os = "windows"
        platform = 3
    elseif Application.platform == RuntimePlatform.OSXPlayer then
        os = "mac"
        platform = 5
    elseif Application.platform == RuntimePlatform.IPhonePlayer then
        platform = 2
        os = "ios"
    elseif Application.platform == RuntimePlatform.LinuxPlayer then
        platform = 6
        os = "linux"
    else
        os = "unknow"
        platform = 0
    end
    platform = tostring(platform)

    common_data.os = os
    common_data.platform = platform
    common_data.os_ver = SystemInfo.deviceModel or ""
    common_data.device_id = SystemInfo.deviceUniqueIdentifier

    local cfg_item = game_flow_config[key]
    for k, v in pairs(cfg_item) do
        common_data[k] = v
    end

    local log_data = {[1] = common_data}

    local data = {__logs__ = log_data, __topic__ = __topic__}
    log(Json.encode(data))
    HttpUtil.PostByJson(flow_log_url, data, flowLog, header)
end




return M