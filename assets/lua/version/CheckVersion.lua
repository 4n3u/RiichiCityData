--[[
    检测版本更新
]]

local CheckVersionView = require "Version/CheckVersionView"
local CheckAssetModule = require "Version/CheckAssetModule"
local LogFlow = require "Version/LogFlow"
local lan_config = CheckVersionView.GetLanConfig()

local UnityDownloadComp = GameFrame.Download.UnityDownloadComp
local GetUpdateFilesTask = GameFrame.GetUpdateFilesTask
local Directory = System.IO.Directory
local File = System.IO.File
local Util = csharp.Util
local Path = System.IO.Path
local UpdateManager = GameFrame.UpdateManager.Instance
local HotResDownloader = GameFrame.Download.HotResDownloader
local VerifyCompressFilesTask = GameFrame.VerifyCompressFilesTask
local UnityWebRequest = UnityEngine.Networking.UnityWebRequest
local UploadHandlerRaw = UnityEngine.Networking.UploadHandlerRaw
local DownloadHandlerBuffer = UnityEngine.Networking.DownloadHandlerBuffer
local RuntimePlatform = UnityEngine.RuntimePlatform
local Application = UnityEngine.Application
local NetworkReachability = UnityEngine.NetworkReachability
local GameObject = UnityEngine.GameObject
local csharp = csharp

local M = {}
local this = M


local function ReleaseShaderRepair(repair)
    if repair.download then
        repair.download.OnComplete = nil
        repair.download:Stop()
        GameObject.Destroy(repair.download.gameObject)
        repair.download = nil
    end
    if repair.request then
        repair.request.onFinished = nil
        repair.request.www:Abort()
        repair.request.www:Dispose()
        GameObject.Destroy(repair.request.gameObject)
        repair.request = nil
    end
end

function M.EnsureBaseShader(phase, onReady)
    if this.shaderRepair then return end
    local path = Util.DataPath .. "/Base/assets_rawres_shader"
    if File.Exists(path) then
        onReady(false)
        return
    end

    local fileName = "assets_rawres_shader.zip"
    local resType = GameFrame.ResDownloadType.Base
    local version = this.version_data.data
    local record = this.res_download_record[resType]
    local repair = {attempt = 0, url = record and record.url or version.HotUpdateUrl}
    this.shaderRepair = repair
    local retry
    local function failed(reason)
        if this.shaderRepair ~= repair or repair.failed then return end
        repair.failed = true
        ReleaseShaderRepair(repair)
        logError("[BaseShaderRepair] failed phase=%s path=%s attempt=%s reason=%s",
            phase, path, repair.attempt, tostring(reason))
        if repair.pending then
            local ok, err = pcall(function()
                -- UpdateLocalVersionItem 会共享远端对象；不能直接将该对象改为 00。
                repair.localFiles:set_Item(fileName, repair.pending)
                UpdateManager:SetLocalVersion(repair.localFiles, resType)
                UpdateManager:UpdateLocalVersionData(resType)
            end)
            if not ok then logError("[BaseShaderRepair] rollback_failed %s", tostring(err)) end
        end
        if repair.downloadStarted then
            local ok, err = pcall(function()
                if File.Exists(path) then File.Delete(path) end
            end)
            if not ok then logError("[BaseShaderRepair] cleanup_failed path=%s error=%s", path, tostring(err)) end
        end
        CheckVersionView.StopTimer()
        CheckVersionView.ShowTips(lan_config.RES_CHECK_FAILED, function()
            this.Destroy()
            Application.Quit()
        end, nil, retry)
    end

    retry = function()
        if this.shaderRepair ~= repair or (repair.attempt > 0 and not repair.failed) then return end
        repair.attempt = repair.attempt + 1
        repair.failed = false
        repair.downloadStarted = false
        local attempt = repair.attempt
        local function active()
            return this.shaderRepair == repair and not repair.failed and repair.attempt == attempt
        end
        local localEntry = UpdateManager:GetLocalFileEntity(fileName, resType)
        local remoteEntry = UpdateManager:GetRemoteFileEntity(fileName, resType)
        if not File.Exists(path) then
            logError("[BaseShaderRepair] missing phase=%s file=%s path=%s localCheck=%s remoteCheck=%s localVersion=%s remoteVersion=%s attempt=%s",
                phase, fileName, path, localEntry and localEntry.check or "unknown",
                remoteEntry and remoteEntry.check or "unknown", tostring(AppInfo.subVersion), tostring(version.MinVersion), attempt)
        end
        CheckVersionView.Show()
        CheckVersionView.ShowVerifyHotres()

        local function downloadFile(bytes)
            if not active() then return end
            local ok, err = pcall(function()
                local entry = repair.remoteEntry
                local remoteFiles
                if not entry then
                    if phase == "post_update" then
                        entry = UpdateManager:GetRemoteFileEntity(fileName, resType)
                    else
                        remoteFiles = GameFrame.UpdateManager.ParseVersion(bytes, repair.url)
                        local found
                        found, entry = remoteFiles:TryGetValue(fileName, nil)
                    end
                end
                assert(entry, "remote_entry_missing")
                assert(entry.check and #entry.check == 32 and not entry.check:find("[^%x]")
                    and entry.md5 == entry.check, "remote_entry_invalid_hash")
                local first = tonumber(tostring(entry.startPos))
                local last = tonumber(tostring(entry.endPos))
                assert(first and last and first >= 0 and last >= first
                    and last - first + 1 == tonumber(tostring(entry.size)), "remote_entry_invalid_range")
                local expectedHash = string.lower(entry.check)
                if remoteFiles then UpdateManager:SetRemoteVersion(remoteFiles, resType) end
                repair.remoteEntry, repair.remoteBytes = entry, bytes
                if not repair.localFiles then
                    repair.localFiles = GameFrame.UpdateManager.ParseVersion(Util.ReadAllBytes(Util.DataPath .. "/Base/version.txt"), repair.url)
                end
                local pending = GameFrame.FileEntity()
                for _, key in ipairs({"fileName", "filePath", "savePath", "fileUrl", "resType", "size", "module", "startPos", "endPos"}) do
                    pending[key] = entry[key]
                end
                pending.check, pending.md5 = "00", "00"
                repair.pending = pending
                repair.localFiles:set_Item(fileName, pending)
                UpdateManager:SetLocalVersion(repair.localFiles, resType)
                UpdateManager:UpdateLocalVersionData(resType)

                -- 独立列表：销毁 HotResDownloader 会 Clear 传入的列表。
                local files = CheckAssetModule.CreateList()
                files:Add(entry)
                local downloader = HotResDownloader.Get()
                repair.download = downloader
                downloader:SetDownloadFiles(files, repair.url, Util.DataPath, resType, true)
                repair.downloadStarted = true
                downloader:StartWithCB(function(isSuccess)
                    if not active() then return end
                    local saved, saveError = pcall(function()
                        assert(isSuccess, "download_failed")
                        assert(File.Exists(path), "missing_after_download")
                        local actualHash = Util.md5file(path)
                        assert(actualHash and string.lower(actualHash) == expectedHash,
                            "hash_mismatch expected=" .. expectedHash .. " actual=" .. tostring(actualHash))
                        UpdateManager:UpdateLocalVersionItem(fileName, resType)
                        UpdateManager:UpdateLocalVersionData(resType)
                        this.write_remote_version_data(bytes, resType)
                    end)
                    if not saved then failed(saveError); return end
                    ReleaseShaderRepair(repair)
                    this.shaderRepair = nil
                    log("[BaseShaderRepair] repaired phase=%s path=%s attempt=%s", phase, path, attempt)
                    onReady(true)
                end)
            end)
            if not ok then failed(err) end
        end

        local ok, err = pcall(function()
            if repair.remoteEntry then
                downloadFile(repair.remoteBytes)
                return
            end
            if phase == "post_update" then
                downloadFile(record.download_version.www.downloadHandler.data)
                return
            end
            local request = UnityDownloadComp.Get()
            repair.request = request
            request:CreateWebRequest()
            request.url = repair.url .. "/base_version.txt"
            local received = false
            request.onFinished = function(www)
                if not active() or received then return end
                received = true
                if www.result == csharp.UnityWebRequest.Result.ConnectionError
                    or www.result == csharp.UnityWebRequest.Result.ProtocolError
                    or www.result == csharp.UnityWebRequest.Result.DataProcessingError then
                    if version.Country == "CN" and version.AliHotUpdateUrl and version.AliHotUpdateUrl ~= "" then
                        repair.url = version.AliHotUpdateUrl
                    end
                    failed("remote_version_request_failed")
                    return
                end
                downloadFile(www.downloadHandler and www.downloadHandler.data)
            end
            request:Download()
        end)
        if not ok then failed(err) end
    end
    retry()
end

function M.FinishVersion(isUpdated)
    if this.versionFinishing then return end
    this.versionFinishing = true
    this.EnsureBaseShader(isUpdated and "post_update" or "same_version", function(repaired)
        if isUpdated then this.write_version_num(this.version_data.data.MinVersion) end
        if isUpdated or repaired then
            this.reload_lua()
        else
            this.OnFinished()
        end
    end)
end

function M.start(on_finish)
    this.versionFinishing = false
    this.version_load_state = 0;
    this.res_load_state = {};
    this.res_download_record = {};
    this.res_download_size = 0;
    this.resLoadWay = 1;
    this.on_finish = on_finish
    --this.ReqCdnUrl();
    if not AppInfo.UpdateMode or not AppInfo.UpdateCheck then
        if on_finish ~= nil then
            on_finish()
            return
        end
    end

    --检测本地是否有domain_name
    --local domain_file_path = Util.DataPath .. "/domain_name.ncc"
    --if File.Exists(domain_file_path) then
    --    local json_str = File.ReadAllText(domain_file_path)
    --    local server_data = Json.decode(json_str)
    --    if server_data.GameAddress ~= nil then
    --        AppInfo.GameAddress = server_data.GameAddress
    --    end
    --
    --    if server_data.WebAddress ~= nil then
    --        AppInfo.WebAddress = server_data.WebAddress
    --    end
    --end
    LogFlow.LogFlow("login_version_acquisition");
    this.isRequestingVersion = false;
    this.versionSuccess = false;
    this.request_version_info()
    csharp.CryptoPrefs.SetInt("domain_name_is_open",0);
end

function M.BestIpCallBack( success,ip,delay,isMax )
    if success == true or isMax then
        if this.isRequestingVersion ~= true and this.versionSuccess ~= true then
            this.request_version_info();
        end
    end
end

function M.Destroy()
    if this.shaderRepair then
        local repair = this.shaderRepair
        this.shaderRepair = nil
        ReleaseShaderRepair(repair)
    end
    if this.request ~= nil then
        GameObject.Destroy(this.request.gameObject)
        this.request = nil
    end

    if this.download_version ~= nil then
        GameObject.Destroy(this.download_version.gameObject)
        this.request = nil
        this.download_version = nil
    end
    CheckVersionView.Hide()
end

function M.OnFinished(is_net_error)
    print("OnFinished ",this.resLoadWay);
    local localData = Util.ReadAllBytes(Util.DataPath .. "/Spine/version.txt")
    local remoteData = Util.ReadAllBytes(Util.DataPath .. "/Spine/version_remote.txt")
    local baseLocalData = Util.ReadAllBytes(Util.DataPath .. "/Base/version.txt")

    local url = this.version_data.data.HotUpdateUrl;
    if this.version_data.data.Country == "CN" and this.version_data.data.AliHotUpdateUrl and this.version_data.data.AliHotUpdateUrl ~= "" then
        url = this.version_data.data.AliHotUpdateUrl;
    end
    csharp.ResourceMgr:SetRemoteVersionData(remoteData,url,GameFrame.ResDownloadType.Spine);
    csharp.ResourceMgr:SetLocalVersionData(localData,url,GameFrame.ResDownloadType.Spine);
    csharp.ResourceMgr:SetLocalVersionData(baseLocalData,url,GameFrame.ResDownloadType.Base);
    local baseRemoteUrl = Util.DataPath .. "/Base/version_remote.txt";
    if not File.Exists(baseRemoteUrl) then--兼容老版本
        logError("reqBaseVersionDataBackUp error  %s",url)
        this.reqBaseVersionDataBackUp(url,function(data)
            this.write_remote_version_data(data,GameFrame.ResDownloadType.Base)
            csharp.ResourceMgr:SetRemoteVersionData(data,url,GameFrame.ResDownloadType.Base);
            this.EnterGame();
        end)
    else
        local baseRemoteData = Util.ReadAllBytes(Util.DataPath .. "/Base/version_remote.txt")
        csharp.ResourceMgr:SetRemoteVersionData(baseRemoteData,url,GameFrame.ResDownloadType.Base);
        this.EnterGame();
    end
end

function M.EnterGame()
    this.Destroy()
    if this.on_finish ~= nil then
        this.on_finish()
    end
end

function M:ReqCdnUrl()
    local download_version = UnityDownloadComp.Get()
    download_version:CreateWebRequest()
    download_version.url = "https://d3qgi0t347dz44.cloudfront.net/release/notice/domain_name.ncc"
    download_version.onFinished = function(www)
        local json_str = www.downloadHandler.text
        log("ReqCdnUrl %s", json_str)
        local server_data = Json.decode(json_str)
        csharp.CryptoPrefs.SetString("domain_name",server_data.domain_name);
        csharp.CryptoPrefs.SetInt("domain_name_is_open",server_data.is_open==true and 1 or 0);
    end
    download_version:Download()
end

--[[
    [const.os_type.default] = "default",
    [const.os_type.android] = "android",
    [const.os_type.ios] = "ios",
    [const.os_type.win] = "pc",
    [const.os_type.webgl] = "WebGL",
    [const.os_type.mac] = "mac",
]]
function M.request_version_info()
    this.isRequestingVersion = true;
    this.versionSuccess = false;
    local os_name = "default"

    if Application.isEditor then
        os_name = "pc"
    elseif Application.platform == RuntimePlatform.Android then
        os_name = "android"
    elseif Application.platform == RuntimePlatform.WebGLPlayer then
        os_name = "WebGL"
    elseif Application.platform == RuntimePlatform.WindowsPlayer then
        os_name = "pc"
    elseif Application.platform == RuntimePlatform.OSXPlayer then
        os_name = "mac"
    elseif Application.platform == RuntimePlatform.IPhonePlayer then
        os_name = "ios"
    elseif Application.platform == RuntimePlatform.LinuxPlayer then
        os_name = "linux"
    else
        os_name = "ios"
    end
    local req_url = string.format("%s/users/checkVersion", AppInfo.GetWebUrl())
    local disableNetSelect = csharp.CryptoPrefs.GetInt("disableNetSelect",0);
    if disableNetSelect == 1 then
        HttpUtil.PostByJson(req_url, {platform = os_name, version = AppInfo.Version, channel = AppInfo.Channel}, M.OnCheckVersion, nil, req_url)
    else
        local ipList = AppInfo.GetCurIpConfigs();
        local bestIpIndex = 0;
        local totalReqCount = #ipList;
        local responseCount = 0;
        for k,v in pairs(ipList) do
            if AppInfo.IsIp(v) then
                req_url = string.format("%s/users/checkVersion", v)
            else
                if AppInfo.Environment == EnvType.DEV then
                    req_url = string.format("%s/users/checkVersion", "http://"..v);
                else
                    req_url = string.format("%s/users/checkVersion", "https://"..v);
                end
            end
            HttpUtil.PostByJson(req_url, {platform = os_name, version = AppInfo.Version, channel = AppInfo.Channel}, function ( request, req_url )
                responseCount = responseCount + 1;
                if this.CheckHttpResultInvalid(request) then
                    if bestIpIndex == 0 and responseCount >= totalReqCount then--全部失败 请求备用
                        M.request_backup_version_info()
                    end
                    AppInfo.InsertNetUnreachIp(req_url);
                else
                    if bestIpIndex == 0 then
                        bestIpIndex = k;
                        AppInfo.SetIPInfo(bestIpIndex);
                        M.OnCheckVersion(request, req_url);
                    end
                end
                print("OnCheckVersion ",req_url,Time.realtimeSinceStartup,bestIpIndex);
            end, nil, req_url)
        end
    end
end

--请求备用IP版本号信息
function M.request_backup_version_info()
    local os_name = "default"
    if Application.isEditor then
        os_name = "pc"
    elseif Application.platform == RuntimePlatform.Android then
        os_name = "android"
    elseif Application.platform == RuntimePlatform.WebGLPlayer then
        os_name = "WebGL"
    elseif Application.platform == RuntimePlatform.WindowsPlayer then
        os_name = "pc"
    elseif Application.platform == RuntimePlatform.OSXPlayer then
        os_name = "mac"
    elseif Application.platform == RuntimePlatform.IPhonePlayer then
        os_name = "ios"
    elseif Application.platform == RuntimePlatform.LinuxPlayer then
        os_name = "linux"
    else
        os_name = "ios"
    end
    local req_url 
    if AppInfo.IsIp(AppInfo.GetBackupIp()) then
        req_url = string.format("%s/users/checkVersion", AppInfo.GetBackupIp())
    else
        if AppInfo.Environment == EnvType.DEV then
            req_url = string.format("%s/users/checkVersion", "http://"..AppInfo.GetBackupIp());
        else
            req_url = string.format("%s/users/checkVersion", "https://"..AppInfo.GetBackupIp());
        end
    end
    print("request_backup_version_info ",req_url);
    HttpUtil.PostByJson(req_url, {platform = os_name, version = AppInfo.Version, channel = AppInfo.Channel}, function ( request, req_url )
        M.OnCheckVersion(request, req_url);
    end, nil, req_url)
end

--[[
    特殊情况，后台获取不到，则去此固定地址拿

]]
function M.GetTestVersionData()
    local version_data = {code = 2000, message = "操作成功"}
    local data = {}
    version_data.data = data
    if (csharp.Application.platform == csharp.RuntimePlatform.Android) then
        data.HotUpdateUrl = "https://d3qgi0t347dz44.cloudfront.net/release/android/backup"
    elseif (csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer) then
        data.HotUpdateUrl = "https://d3qgi0t347dz44.cloudfront.net/release/ios/backup"
    elseif (csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer) then
        --pc
        data.HotUpdateUrl = "https://d3qgi0t347dz44.cloudfront.net/release/pc/backup"
    elseif (csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer) then
        --mac
        data.HotUpdateUrl = "https://d3qgi0t347dz44.cloudfront.net/release/mac/backup"
    elseif (csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer) then
        --linux
        data.HotUpdateUrl = "https://d3qgi0t347dz44.cloudfront.net/release/linux/backup"
    else
        data.HotUpdateUrl = "https://d3qgi0t347dz44.cloudfront.net/release/pc/backup"
    end
    log("GetTestVersionData")
    return version_data
end

function M.OnCheckVersion(request, req_url)
    this.isRequestingVersion = false;
    if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError then
        --尝试重cdn上拿资源
        if not this.update_from_cdn() then
            logError("update_from_cdn_true error %s",req_url)
            CheckVersionView.ShowTips(lan_config.LOGIN_UPDATE_FAILURE_3, function()
                --this.OnFinished(true)
                Application.Quit()
            end, nil, function()
                this.request_version_info(req_url)
            end)
        end
        return 
    end
    this.versionSuccess = true;
    log("OnCheckVersion %s", request.downloadHandler.text)
    local version_data
    if not xpcall_w(function()
        version_data = Json.decode(request.downloadHandler.text)
        AppInfo.SetVersionData(version_data.data);
    end, logError) then

        this.OnFinished()
        logError("OnCheckVersionError %s", request.downloadHandler.text)
        return
    end

    if version_data.code ~= 0 then
        logError("OnGetVersionFinish error %s", version_data.code)
        this.OnFinished(true)
        return
    end
    if version_data.data.IsDefaultDomain == nil then
        AppInfo.isDefaultDomain = true;
    else
        AppInfo.isDefaultDomain = version_data.data.IsDefaultDomain;
    end
    AppInfo.SetCountry(version_data.data.Country);
    --区分整包更新、热更
    --获取远程的热更地址
    if version_data.data.Version ~= AppInfo.Version then
        --下完整包
        LogFlow.LogFlow("login_richiicity_force_update");
        CheckVersionView.Show()
        -- local size = Util.ToByteUnitFormat(tonumber(version_data.data.upgradeSize))
        -- local msg = string.format("检测到有新版本（%sM），是否更新至最新版本？", size)
        -- if (Application.internetReachability == NetworkReachability.ReachableViaCarrierDataNetwork) then
        --     msg = msg + "\n\n<size=30>您正使用移动流量</size>"
        -- end
        -- this.totalSize = size
        local tips = lan_config.NEW_VERSION_TIPS;
        if AppInfo.Channel ~= "default" then
            if AppInfo.Channel == "steam" then
                tips = lan_config.NEW_VERSION_STEAM_TIPS;
            elseif AppInfo.Channel == "qooapp" then
                tips = lan_config.NEW_VERSION_TIPS;
            elseif AppInfo.Channel == "stove" then
                tips = lan_config.NEW_VERSION_STOVE_TIPS;
            elseif AppInfo.Channel == "epic" then
                tips = lan_config.NEW_VERSION_EPIC_TIPS;
            else--官网
                tips = lan_config.NEW_VERSION_OFFICIAL_TIPS;
            end
        end

        CheckVersionView.ShowTips(tips, nil, function()
            log("OpenURL %s", version_data.data.ApkUrl)
            --非google play 包，直接下载更新
            if AppInfo.Channel == "office" and Application.platform == RuntimePlatform.Android then
                this.totalSize = 241 --M
                if version_data.data.ApkSize ~= nil then
                    this.totalSize = version_data.data.ApkSize / 1024
                end
                if Application.internetReachability == NetworkReachability.ReachableViaLocalAreaNetwork then
                    --WIFI
                    this.download_new_version(version_data.data.DownApkUrl)
                else
                    --ReachableViaCarrierDataNetwork,移动流量
                    CheckVersionView.ShowTips(string.format(lan_config.LOGIN_DOWNLOAD_POPUP_TIPS,this.totalSize),function()
                        Application.Quit()
                    end, nil, function() this.download_new_version(version_data.data.DownApkUrl) end,lan_config.LOGIN_DOWNLOAD_POPUP_TITLE)
                end
            else
                if AppInfo.Channel == "steam" or AppInfo.Channel == "stove"  or AppInfo.Channel == "epic" then--steam
                    Application.Quit()
                else
                    Application.OpenURL(version_data.data.ApkUrl)
                end
            end
            -- if Application.platform == RuntimePlatform.Android then
            --     Application.OpenURL("https://play.google.com/store/apps/details?id=com.riichicity.happywoods")
            -- else
            --     Application.OpenURL("itms-apps://itunes.apple.com/jp/app/id1578816591")
            -- end
        end, nil)
        return
    end
    this.version_data = version_data
    print("OnCheckVersionMinVersion ",version_data.data.MinVersion,AppInfo.subVersion);
    if version_data.data.MinVersion == AppInfo.subVersion then
        this.FinishVersion(false)
        return
    end
    --下载热更资源
    this.download_hotres_cor(version_data.data.HotUpdateUrl)
    LogFlow.LogFlow("login_richiicity_hmr");

end

function M.IsCanSelectLoadWay()
    ---老版本不用选择
    if AppInfo.Version == "1.1.5" or AppInfo.Version == "2.2.1" or AppInfo.Version == "2.2.2" or AppInfo.Version == "2.2.3" then
        return false;
    end
    return true;
end

function M.write_version_data(version_bytes, resType)
    File.WriteAllBytes(Util.DataPath .."/"..(resType:ToString()) .. "/version.txt", version_bytes)
end

function M.write_remote_version_data(version_bytes, resType)
    File.WriteAllBytes(Util.DataPath .."/"..(resType:ToString()) .. "/version_remote.txt", version_bytes)
end

function M.write_version_num(subVersion)
    File.WriteAllText(Util.DataPath .. "/version_num.txt", subVersion)
    log("write_version_num %s",subVersion);
    AppInfo.subVersion = subVersion
end

--检测json合法
function M.CheckJsonValid(jsonStr)
    local status, result = pcall(function() return Json.decode(jsonStr) end)
    return status;
end

--检测HTTP请求是否异常
function M.CheckHttpResultInvalid(request)
    if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError then
        return true;
    end
    if request.downloadHandler ~= nil and request.downloadHandler.text ~= nil and request.downloadHandler.text ~= "" then
        return this.CheckJsonValid(request.downloadHandler.text) == false;
    end
    return false;
end

function M.ReCalcTotalSize()
    this.res_download_size = 0;
    for i, download in pairs(this.res_download_record) do
        this.res_download_size = this.res_download_size + download.size;
    end
end

function M.CheckAllVersionReqState(url,resType,download_version)
    local get,val = UpdateManager.startDownloadSize:TryGetValue(resType:ToString(),nil);
    if resType == GameFrame.ResDownloadType.Base then
        val = val - CheckAssetModule.curFilterSize;
        if this.res_download_record[GameFrame.ResDownloadType.Spine] ~= nil then
            local initSize = this.res_download_record[GameFrame.ResDownloadType.Spine].size
            this.res_download_record[GameFrame.ResDownloadType.Spine].size = initSize + CheckAssetModule.curFilterSize;
        end
    else
        if this.res_download_record[GameFrame.ResDownloadType.Base] ~= nil then
            val = val + CheckAssetModule.curFilterSize;
        end
    end
    this.version_load_state = this.version_load_state + 1;
    this.res_download_record[resType] = {download_res_handle=nil,state=0,url=url,resType=resType,download_version=download_version,size=val};
    if this.version_load_state >= 2 then
        local data = this.res_download_record[GameFrame.ResDownloadType.Base];
        local update_luabundles = UpdateManager:FindAllLuaHotres()
        this.update_luabundles = update_luabundles
        local loadResFun = function(type)
            if type == 1 then
                LogFlow.LogFlow("resource_login_minimal_install_download");
            else
                LogFlow.LogFlow("resource_login_full_install_download");
            end
            this.resLoadWay = type
            if this.resLoadWay == 1 then
                for i, v in pairs(this.res_download_record) do
                    if v.resType == GameFrame.ResDownloadType.Base then
                        this.res_download_size = this.res_download_size + v.size;
                    else
                        local fileList = UpdateManager:GetForceUpdateFileEntitys();
                        local fileLen = fileList.Count;
                        for index = 0, fileLen-1 do
                            this.res_download_size = this.res_download_size + fileList[index].size;
                        end
                    end
                end
            else
                for i, v in pairs(this.res_download_record) do
                    this.res_download_size = this.res_download_size + v.size;
                end
            end
            local totalSize = Util.ToByteUnitFormat(this.res_download_size)
            CheckVersionView.ShowDownHotres(totalSize, function()
                local current_size = 0;
                for i, download in pairs(this.res_download_record) do
                    if download.download_res_handle ~= nil then
                        current_size = current_size + download.download_res_handle.CurrentSize;
                    end
                end
                return current_size/this.res_download_size;
            end)
            local isEnough = true;
            if GameFrame.DiskSpaceChecker then
                isEnough = GameFrame.DiskSpaceChecker.IsDiskSpaceLow(this.res_download_size,Util.DataPath)==false;
            end
            if isEnough == false then
                CheckVersionView.ShowTips(lan_config.Resource_download_tab_space,nil,function()
                    Application.Quit();
                end,nil);
                return;
            end
            local get,file_list = UpdateManager.startUpdateFiles:TryGetValue(GameFrame.ResDownloadType.Base:ToString(),nil);
            if this.resLoadWay == 2 and CheckAssetModule.copyResList then
                file_list = CheckAssetModule.copyResList;
            end
            if file_list.Count <= 0 then
                --强制刷新同步远端本地文件
                print("write_remote_version_data");
                this.write_remote_version_data(data.download_version.www.downloadHandler.data, data.resType)
                UpdateManager:UpdateLocalVersionData(data.resType)
                this.CheckAllResDownloadState(data.resType);
                return
            end

            this.res_download_record[data.resType].download_res_handle = this.download_hotfiles(data.url,data.resType,data.download_version)
        end
        local baseSize = 0;
        local spineSize = 0;
        local totalSize = 0;
        if this.res_download_record[GameFrame.ResDownloadType.Base] then
            baseSize = this.res_download_record[GameFrame.ResDownloadType.Base].size
        end
        if this.res_download_record[GameFrame.ResDownloadType.Spine] then
            spineSize = this.res_download_record[GameFrame.ResDownloadType.Spine].size
        end
        totalSize = baseSize + spineSize;
        local totalSizeDesc = Util.ToByteUnitFormat(totalSize);
        local way = csharp.PlayerPrefs.GetInt("select_load_hotres_ways", 0)
        local wifiCheckSize = 200*1024*1024;
        local isSelect = baseSize + spineSize >= wifiCheckSize and spineSize >= wifiCheckSize;
        if isSelect == false or not this.IsCanSelectLoadWay() then
            way = 2;
        end
        if isSelect and way ~= 1 and this.IsCanSelectLoadWay() then
            CheckVersionView.ShowResLoadWay(loadResFun,this.res_download_record);
        else
            local checkSize = totalSize;
            if way == 1 then
                checkSize = baseSize;
            end 
            if Application.internetReachability == NetworkReachability.ReachableViaLocalAreaNetwork or checkSize <= wifiCheckSize then
                --WIFI
                loadResFun(way);
            else
                --ReachableViaCarrierDataNetwork,移动流量
                if way == 1 then
                    totalSizeDesc = Util.ToByteUnitFormat(baseSize);
                end
                CheckVersionView.ShowTips(string.format(lan_config.LOGIN_DOWNLOAD_POPUP_TIPS,totalSizeDesc),nil, function()
                    loadResFun(way);
                end,nil,lan_config.LOGIN_DOWNLOAD_POPUP_TITLE)
            end
        end
        if baseSize + spineSize>= 50*1024*1024 then--热更大于50M 才播放役满动画
            CheckVersionView.ShowYiManAnimation();
        end
    end
end

function M.CheckAllResDownloadState(resType)
    this.res_download_record[resType].state = 1;
    for i, data in pairs(this.res_download_record) do
        if data.state == 0 then
            this.res_download_record[data.resType].download_res_handle = this.download_hotfiles(data.url,data.resType,data.download_version)
            return
        end
    end
    CheckVersionView.StopTimer()
    this.FinishVersion(true)
end

function M.reqBaseVersionDataBackUp(url,callback)
    local download_version = UnityDownloadComp.Get()
    download_version:CreateWebRequest()
    download_version.url = url .. "/base_version.txt"
    download_version.onFinished = function(www)
        if www.result == csharp.UnityWebRequest.Result.ConnectionError or www.result == csharp.UnityWebRequest.Result.ProtocolError  or www.result == csharp.UnityWebRequest.Result.DataProcessingError then
            logError("OnGetVersionBackUpFinish error %s %s", www.error,url)
            CheckVersionView.ShowTips(lan_config.RES_DOWNLOAD_FAILED, function()
                Application.Quit()
            end, nil, function()
                if this.version_data.data.Country == "CN" and this.version_data.data.AliHotUpdateUrl and this.version_data.data.AliHotUpdateUrl ~= "" then
                    url = this.version_data.data.AliHotUpdateUrl;
                end
                this.reqBaseVersionDataBackUp(url)
            end)
            return
        end
        callback(www.downloadHandler.data,url);
    end
    download_version:Download()
end


function M.reqBaseVersionData(url)
    local download_version = UnityDownloadComp.Get()
    download_version:CreateWebRequest()
    download_version.url = url .. "/base_version.txt"
    download_version.onFinished = function(www)
        if www.result == csharp.UnityWebRequest.Result.ConnectionError or www.result == csharp.UnityWebRequest.Result.ProtocolError  or www.result == csharp.UnityWebRequest.Result.DataProcessingError then
            logError("OnGetVersionFinish error %s %s", www.error,url)
            CheckVersionView.ShowTips(lan_config.RES_DOWNLOAD_FAILED, function()
                Application.Quit()
            end, nil, function()
                if this.version_data.data.Country == "CN" and this.version_data.data.AliHotUpdateUrl and this.version_data.data.AliHotUpdateUrl ~= "" then
                    url = this.version_data.data.AliHotUpdateUrl;
                end
                this.reqBaseVersionData(url)
            end)
            return
        end
        local localData = Util.ReadAllBytes(Util.DataPath .. "/Base/version.txt")
        UpdateManager:UpdateHotres(www.downloadHandler.data, localData, url,GameFrame.ResDownloadType.Base);
        local get,file_list = UpdateManager.startUpdateFiles:TryGetValue(GameFrame.ResDownloadType.Base:ToString(),nil);
        CheckAssetModule.filterMouduleAsset(file_list,localData,url);
        this.CheckAllVersionReqState(url,GameFrame.ResDownloadType.Base,download_version);

    end
    download_version:Download()
end

function M.reqSpineVersionData(url)
    local download_version = UnityDownloadComp.Get()
    download_version:CreateWebRequest()
    download_version.url = url .. "/spine_version.txt"
    download_version.onFinished = function(www)
        if www.result == csharp.UnityWebRequest.Result.ConnectionError or www.result == csharp.UnityWebRequest.Result.ProtocolError  or www.result == csharp.UnityWebRequest.Result.DataProcessingError then
            logError("OnGetVersionFinish error %s %s", www.error,url)
            CheckVersionView.ShowTips(lan_config.RES_DOWNLOAD_FAILED, function()
                Application.Quit()
            end, nil, function()
                if this.version_data.data.Country == "CN" and this.version_data.data.AliHotUpdateUrl and this.version_data.data.AliHotUpdateUrl ~= "" then
                    url = this.version_data.data.AliHotUpdateUrl;
                end
                this.reqSpineVersionData(url)
            end)
            return
        end
        local localData = Util.ReadAllBytes(Util.DataPath .. "/Spine/version.txt")
        UpdateManager:UpdateHotres(www.downloadHandler.data, localData, url,GameFrame.ResDownloadType.Spine);
        this.CheckAllVersionReqState(url,GameFrame.ResDownloadType.Spine,download_version);
    end
    download_version:Download()
end

function M.download_hotres_cor(url)
    log("download_hotres_cor url:%s", url)
    CheckVersionView.Show()
    CheckVersionView.ShowDownVersion()
    local DataZipPath = Util.DataZipPath--除多余的zip包
    if  Directory.Exists(DataZipPath) then
        Directory.Delete(DataZipPath, true)
    end
    this.reqBaseVersionData(url);
    this.reqSpineVersionData(url);
end

function M.download_hotfiles(url,resType,download_version)
    local start_download_list;
    if this.resLoadWay == 2 or resType == GameFrame.ResDownloadType.Base then
        local get,load_res_list = UpdateManager.startUpdateFiles:TryGetValue(resType:ToString(),nil);
        if this.resLoadWay == 2 and CheckAssetModule.copyResList and resType == GameFrame.ResDownloadType.Base then
            start_download_list = CheckAssetModule.copyResList
        else
            start_download_list = load_res_list;
        end
    else
        start_download_list = UpdateManager:GetForceUpdateFileEntitys();
    end
    local download_hotres = HotResDownloader.Get()
    local method = tolua.getmethod(typeof(GameFrame.ResourceManager), "SetDownloadRetryCount")
    if method then
        download_hotres:SetDownloadFiles(start_download_list, url, Util.DataPath,resType,true,100000)
    else
        download_hotres:SetDownloadFiles(start_download_list, url, Util.DataPath,resType,true)
    end
    download_hotres:StartWithCB(function(isSuccess)
        if not isSuccess then
            --tips and 重新下载
            CheckVersionView.ShowTips(lan_config.RES_DOWNLOAD_FAILED, function()
                --this.OnFinished()
                Application.Quit()
            end, nil, function()
                this.res_download_record[resType].download_res_handle = this.download_hotfiles(url,resType,download_version)
            end)
            return
        end

        --写入version和version_num文件
        if this.resLoadWay == 2 or resType == GameFrame.ResDownloadType.Base then
            --更新本地版本文件
            --UpdateManager:UpdateVersion(0,resType)
            UpdateManager:UpdateLocalVersionData(resType);
            --this.write_version_data(download_version.www.downloadHandler.data, resType)
        end
        --if resType == GameFrame.ResDownloadType.Spine then
            this.write_remote_version_data(download_version.www.downloadHandler.data, resType)
        --end
        this.CheckAllResDownloadState(resType);
        --if this.update_luabundles.Count > 0 then
        --    --含有lua更新文件 直接重启虚拟机
        --    this.reload_lua()
        --    return
        --end
        --this.OnFinished()
    end)
    return download_hotres;
end

function M.download_new_version(url)
    --UnityDownloadComp 下载整包

    if Application.platform == RuntimePlatform.IPhonePlayer or Application.platform == RuntimePlatform.Android then
        --ios 跳转到网页
        Application.OpenURL(url)
        return
    end

    local download_apk = UnityDownloadComp.Get()
    download_apk:CreateWebRequest()
    download_apk.url = url
    download_apk.www.timeout = 0
    download_apk.onFinished = function(www)
        CheckVersionView.StopTimer()
        if www.result == csharp.UnityWebRequest.Result.ConnectionError or www.result == csharp.UnityWebRequest.Result.ProtocolError  or www.result == csharp.UnityWebRequest.Result.DataProcessingError then
            logError("download_new_version error %s", www.error)
            CheckVersionView.ShowTips(lan_config.NEW_VERSION_TIPS, nil, function()
                this.download_new_version(url)
            end, nil)
            --this.OnFinished()
            return
        end

        local  savaPath = Application.persistentDataPath .. "mahjong.apk"
        if Application.platform == RuntimePlatform.WindowsEditor then
            savaPath = Util.DataPath .. "/../" .. "mahjong.apk"
        end
        if (Util.IsFileExist(savaPath)) then
            File.Delete(savaPath)
        end

        File.WriteAllBytes(savaPath, www.downloadHandler.data)

        CheckVersionView.ShowInstallApk(this.total_size)
        --调用安卓程序安装
        GameFrame.NativeBridge.InstallAPK(savaPath)
        --NativeBridge.Instance.InstallAPK(savaPath)
    end

    download_apk:Download()

    CheckVersionView.ShowDownApk(this.totalSize, function()
        if download_apk ~= nil and download_apk.www.downloadProgress < 1 then
            return download_apk.www.downloadProgress
        else
            return 0
        end
    end)
end

function M.update_from_cdn()
    --只尝试一次
    if not this.is_update_from_cdn then
        this.is_update_from_cdn = true
        local download_version = UnityDownloadComp.Get()
        download_version:CreateWebRequest()
        download_version.url = "https://d3qgi0t347dz44.cloudfront.net/release/notice/domain_name.ncc"
        --download_version.url = "http://test-mahjong-res.oss-cn-shenzhen.aliyuncs.com/domain_name.ncc"
        download_version.onFinished = function(www)
            if www.result == csharp.UnityWebRequest.Result.ConnectionError or www.result == csharp.UnityWebRequest.Result.ProtocolError  or www.result == csharp.UnityWebRequest.Result.DataProcessingError then
                logError("update_from_cdn error %s", www.error)
                CheckVersionView.ShowTips(lan_config.LOGIN_UPDATE_FAILURE_3, function()
                    --this.OnFinished()
                    Application.Quit()
                end, nil, function()
                    this.request_version_info()
                end)
                return
            end
            local json_str = www.downloadHandler.text
            log("update_from_cdn data %s", json_str)
            local server_data = Json.decode(json_str)
            csharp.CryptoPrefs.SetString("domain_name",server_data.domain_name);
            csharp.CryptoPrefs.SetInt("domain_name_is_open",server_data.is_open==true and 1 or 0);
            this.request_backup_version_info()
        end
        download_version:Download()
        return true
    else
        return false
    end
end

function M.SetLoadingBg()
    local FX_NOTICE = GameObject.Find("AppMain/UIRoot/Canvas/FX_NOTICE")
    if FX_NOTICE then
        local MaskPanel = FX_NOTICE.transform:Find("MaskPanel");
        if MaskPanel then
            local MaskImg = MaskPanel:Find("Image");
            if MaskImg then
                MaskImg = MaskImg:GetComponent("Image");
                MaskImg.color = Color.New(0,0,0,1)
                MaskPanel.gameObject:SetActive(true)
            end
        end
    end
end

function M.ResetLoadingBg()
    local FX_NOTICE = GameObject.Find("AppMain/UIRoot/Canvas/FX_NOTICE")
    if FX_NOTICE then
        local MaskPanel = FX_NOTICE.transform:Find("MaskPanel");
        if MaskPanel then
            local MaskImg = MaskPanel:Find("Image");
            if MaskImg then
                MaskImg = MaskImg:GetComponent("Image");
                MaskImg.color = Color.New(0,0,0,0)
                MaskPanel.gameObject:SetActive(false)
            end
        end
    end
end

function M.reload_lua()
    this.Destroy()
    this.SetLoadingBg();
    csharp.ResourceMgr:Clear()
    csharp.luaMgr:ReloadAllCor()
end
return M