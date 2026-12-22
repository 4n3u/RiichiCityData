--[[
    初次启动
]]

local FileHelper = GameFrame.FileHelper
local Directory = System.IO.Directory
local File = System.IO.File
local Util = csharp.Util
local Application = UnityEngine.Application
local RuntimePlatform = UnityEngine.RuntimePlatform
local LogFlow = require "Version.LogFlow"
local ResBundleGuard = require "Version/ResBundleGuard"
local M = {}

require "LuaUtils/HttpUtil"
--require "Common/Channel"

function M.Init(on_finish)
    local AppInfo = require "Base/AppInfo"
    --LogFlow.LogFlow("start_up", "release")
    -- 加载config.txt文件
    local configTxt = FileHelper.ReadStreamAssetFile("config.txt")
    if configTxt == nil then
        logError("read config.txt error")
    end
    --全局的App信息
    local configJson = Json.decode(Util.ByteToString(configTxt))
    AppInfo.UpdateByConfig(configJson)

    if AppInfo.GM then
        AppInfo.showAssertDialog = true
        if Application.isEditor then
            DebugTools.IsShowTools(true)
        end
    end
    if AppInfo.GM then
        AppInfo.IsShowLog = true
    end
    LogUtil.hasLog = AppInfo.IsShowLog
    LogUtil.Environment = AppInfo.Environment

    LOG.IsShowAssertDialog = AppInfo.showAssertDialog
    LOG.IsShowLog = AppInfo.IsShowLog
    --设置分辨率
    --if AppInfo.Channel == "steam" then
        --UnityEngine.Screen.SetResolution( math.floor(UnityEngine.Screen.width*0.7), math.floor(UnityEngine.Screen.height*0.7),false);
    --end

    --初次启动时 移动streamassets下的version_num version 文件
    --if FileHelper.ReadStreamAssetFile("version.txt") == nil then
    local DataPath = Util.DataPath
    local BaseDataPath = DataPath.."/Base";
    local SpineDataPath = DataPath.."/Spine";
    --local DataPath = Application.dataPath .. "/../_Data/StreamingAssets"
    if AppInfo.UpdateMode then
        local isFirstStartUp = false
        if not Directory.Exists(DataPath) then
            --editor需要多创建一层目录
            if Application.isEditor then
                local rootDir = Application.dataPath .. "/../_Data"
                if not Directory.Exists(rootDir) then
                    Directory.CreateDirectory(rootDir)
                end
            end
            Directory.CreateDirectory(BaseDataPath)
            Directory.CreateDirectory(SpineDataPath)
            isFirstStartUp = true
        else
            if not Directory.Exists(BaseDataPath) then
                Directory.CreateDirectory(BaseDataPath)
                isFirstStartUp = true
            end
            if not Directory.Exists(SpineDataPath) then
                Directory.CreateDirectory(SpineDataPath)
                isFirstStartUp = true
            end
            if not File.Exists(BaseDataPath .. "/version.txt") then
                isFirstStartUp = true
            else
                local method = tolua.getmethod(typeof(GameFrame.UpdateManager), "CheckVersionFileFine")
                if method then
                    local localData = Util.ReadAllBytes(BaseDataPath .. "/version.txt")
                    local state = GameFrame.UpdateManager.CheckVersionFileFine(localData);
                    --print("BaseDataPath state",state);
                    if state == false then
                        isFirstStartUp = true
                    end
                end
            end
            if not File.Exists(SpineDataPath .. "/version.txt") then
                isFirstStartUp = true
            else
                local method = tolua.getmethod(typeof(GameFrame.UpdateManager), "CheckVersionFileFine")
                if method then
                    local localData = Util.ReadAllBytes(SpineDataPath .. "/version.txt")
                    local state = GameFrame.UpdateManager.CheckVersionFileFine(localData);
                    --print("SpineDataPath state",state);
                    if state == false then
                        isFirstStartUp = true
                    end
                end
            end
            if not File.Exists(SpineDataPath .. "/version_remote.txt") then
                isFirstStartUp = true
            end

            if not File.Exists(DataPath .. "/version_num.txt") then
                isFirstStartUp = true
            end
        end
    
        if isFirstStartUp then
            log("First Enter...")
            --local files =
            --{
            --    [1] = "version.txt",
            --    [2] = "version_num.txt",
            --}
            --FileHelper.MoveStreamAssetsFiles(files, DataPath)
            FileHelper.MoveStreamAssetsFile("version_num.txt",DataPath,"version_num.txt","");
            FileHelper.MoveStreamAssetsFile("version.txt",BaseDataPath,"version.txt","Base");
            if Application.platform == RuntimePlatform.Android then--
                FileHelper.MoveStreamAssetsFile("version.txt",BaseDataPath,"version_remote.txt","Base");
                FileHelper.MoveStreamAssetsFile("version.txt",SpineDataPath,"version_remote.txt","Spine");
            else--兼容旧版本的参数BUG
                local fromPath = Application.streamingAssetsPath .. "/Base/version.txt";
                local dstFilePath = BaseDataPath.."/version_remote.txt";
                File.Copy(fromPath, dstFilePath, true);

                fromPath = Application.streamingAssetsPath .. "/Spine/version.txt";
                dstFilePath = SpineDataPath.."/version_remote.txt";
                File.Copy(fromPath, dstFilePath, true);
            end
            FileHelper.MoveStreamAssetsFile("version.txt",SpineDataPath,"version.txt","Spine");

        end

        AppInfo.subVersion = File.ReadAllText(DataPath .. "/version_num.txt")
        csharp.ResourceMgr:ReLoad()
        --ReLoad() 内部的 Clear()/Init() 不会重置静态依赖缓存，
        --此时 manifest 已是新的、还没有任何业务加载，是唯一需要补清理的时机
        ResBundleGuard.ResetManagerState("InitStartUp")
    end
    -- if not UnityEngine.Application.isEditor then
    --     local files = 
    --     {
    --         [1] = "version.txt",
    --         [2] = "version_num.txt",
    --     }
    --     FileHelper.MoveStreamAssetsFiles(files, csharp.Util.DataPath)
    -- end
    local platform
    if Application.isEditor then
        platform = "pc"
    elseif Application.platform == RuntimePlatform.Android then
        platform = "android"
    elseif Application.platform == RuntimePlatform.WebGLPlayer then
        platform = "WebGL"
    elseif Application.platform == RuntimePlatform.WindowsPlayer then
        platform = "pc"
    elseif Application.platform == RuntimePlatform.OSXPlayer then
        platform = "mac"
    elseif Application.platform == RuntimePlatform.IPhonePlayer then
        platform = "ios"
    elseif Application.platform == RuntimePlatform.LinuxPlayer then
        platform = "linux"
    else
        platform = "unknow"
    end

    --fix steam url
    if AppInfo.Environment == EnvType.PROD then
        --AppInfo.GameAddress = "wss://cn2aws.mahjong-jp.net/connector/ws"
        --AppInfo.WebAddress = "https://cn2aws.mahjong-jp.net"
    end
   -- AppInfo.CheckBestIP(true);

    -- local target_channel = "unknow"
    -- if platform == "android" then
    --     if AppInfo.Channel == "default" then
    --         target_channel = "default"
    --     else
    --         target_channel = "office"
    --     end
    -- elseif platform == "ios" then
    --     target_channel = "default"
    -- elseif platform == "pc" or platform == "Mac" then
    --     target_channel = "office"
    -- end
    --local req_url = string.format("%s/flow/logEvent", AppInfo.GetWebUrl())
    --HttpUtil.PostByJson(req_url, {eventId = 1, param = Json.encode({device_id = csharp.SystemInfo.deviceUniqueIdentifier, platform = platform})}, nil, nil)
    --LogFlow.LogFlow("start_up_end")
    if on_finish ~= nil then
        on_finish()
    end
end

return M