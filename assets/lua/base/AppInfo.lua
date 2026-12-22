AppInfo = {}
local AppConst = GameFrame.AppConst
EnvType = 
{
    PROD = "PROD",
    DEV = "DEV",
    TEST = "TEST",
}
--[[
网络请求 次数 取平均值
]]
local Ping_Count = 4
local Max_timeout = 999
local Default_Priority_Time = 25 --ms
local Default_JP_Priority_Delay = 0.8 --百分比
local Default_JP_Priority_Time = 40--ms 其他地区延迟
local this = AppInfo
--[[
13.112.183.79 对应 jp.mahjong-jp.net
16.162.37.240 对应hk.mahjong-jp.net
cn2aws.mahjong-jp.net
cn2aws.riichimj.com
]]
this.ipConfigs = {"cn2aws.mahjong-jp.net","cn2aws.sanbeiman.com","13.112.183.79","aga-alb.mahjong-jp.net"};--{"awscn2.mahjong-jp.com","jp.mahjong-jp.net","hk.mahjong-jp.net","dunu5s1vzgz6j.cloudfront.net"};--IP节点配置"jp.mahjong-jp.net","awscn2.mahjong-jp.com","dunu5s1vzgz6j.cloudfront.net",
this.devIpConfigs = {"dev.mahjong-jp.net"};--测试服
this.backupIp = "8.133.207.82"--备用线路
this.unreachNetIpList = {};--网络访问不能到达的ip列表
this.versionData = nil;
this.cdnDynamicDomain = nil;
this.ipRequestDelay = {};
this.ipRequestTimes = {};
this.startReqTime = 0;
this.ipTimesCallback = nil;
this.ipTimesSingleCallback = nil;
this.ipTimesCallbackSelf = nil;
this.hasGotIP = false;
this.bestIP = "";
this.disableNetSelect = false;
this.isDefaultDomain = false;
this.country = "";
this.Channel = "default"
this.HotUpdateMode = 0
--资源名称，只用来判断跟热更资源相关配置
this.UpdateChannel = "default"
this.ChannelCode = "GF0SN10000"
this.EnableInstallApk = false
--快速登录的渠道号
this.FastChannelCode = ""
this.GameAddress = "ws://dev.mahjong-jp.net/connector/ws"
this.WebAddress = "http://dev.mahjong-jp.net"
this.UpdateUrl = ""

this.Visitor = true
this.GM = true
this.clientIp = ""

this.Version = "1.1.1"
this.Environment = EnvType.TEST
--每次打包时候用svn的最好提交数字作为子版本号,通过配置到后台传入
this.subVersion = "7216900"

this.showAssertDialog = false
this.IsShowLog = false


this.UpdateMode = AppConst.UpdateMode
this.UpdateCheck = AppConst.UpdateCheck

this.isGameDotEnable = false
this.triggerUpdater = false--是否触发版本更新

-- 登陆地址
function this.GetGameAdress()
    return this.GameAddress
end

function this.SetCountry(country)
    this.country = country
end

function this.GetCountry()
    return this.country
end

function this.GetBackupIp()
    if this.Environment == EnvType.DEV then
        return this.devIpConfigs[1];
    end
    local domain_name = csharp.CryptoPrefs.GetString("domain_name","");
    local is_open = csharp.CryptoPrefs.GetInt("domain_name_is_open",0);
    if domain_name ~= "" and is_open == 1 then
        return domain_name;
    end
    return this.backupIp;
end


function this.InsertNetUnreachIp( ip )
    ip = string.gsub(ip,"https://","");
    ip = string.gsub(ip,"http://","");
    ip = string.gsub(ip,"/users/checkVersion","");
    table.insert(this.unreachNetIpList,ip);
end

function this.SetMainlandDomain(ip)
    log("SetMainlandDomain1 %s",ip);
    if ip ~= "" and ip ~= nil then
        if this.Environment == EnvType.DEV then
            this.devIpConfigs[1]=ip;
            log("SetMainlandDomain2 %s",this.devIpConfigs[1]);
        else
            this.ipConfigs[1]=ip;
        end
        for i, v in ipairs(this.devIpConfigs) do
            log("SetMainlandDomain3 %s",v);
        end
    end
end

function this.GetNetUnreachIpList( ... )
    return this.unreachNetIpList;
end

function this.GetVersionData()
    return this.versionData
end

function this.SetVersionData( data )
    this.versionData = data
    if this.versionData ~= nil and this.versionData.MainlandDomain ~= nil then
        this.SetMainlandDomain(this.versionData.MainlandDomain);
    end
    if this.versionData.HotUpdateMode then
        this.HotUpdateMode = this.versionData.HotUpdateMode;
    end
end

function this.GetWebUrl()
    return this.WebAddress
end

function this.GetIpDelayInfo( ... )
    return this.ipRequestDelay
end

function this.IsDevIp( ip )
    if ip ~= nil and string.find(ip,"dev") ~= nil then
        return true
    end
    return false
end

function this.IsIp( address )
    local point = string.find(address, "%a", 1); --是否包含字符
    if point == nil then
        return true;
    end
    return false;

end

function this.GetCurIpConfigs( ... )
    if this.Environment == EnvType.DEV then
        return this.devIpConfigs;
    end
    return this.ipConfigs;
end

function this.SetIPInfo( index )
    local ipList = this.GetCurIpConfigs();
    local ip = ipList[index];
    if ip ~= nil then
        if this.Environment ~= EnvType.DEV then
            if this.IsIp(ip) then
                this.WebAddress = ip;
            else
                this.WebAddress = "https://"..ip;
            end
            this.GameAddress = "wss://"..ip.."/connector/ws";
        else
            if this.IsIp(ip) then
                this.WebAddress = ip;
            else
                this.WebAddress = "http://"..ip;
            end
            if this.IsDevIp(ip) then
                this.GameAddress = "ws://"..ip.."/connector/ws"
            else
                this.GameAddress = "wss://"..ip.."/connector/ws"
            end
        end
    elseif index == -1 then
        ip = this.GetBackupIp();
        if this.IsIp(ip) then
            this.WebAddress = ip;
        else
            this.WebAddress = "https://"..ip;
        end
        this.GameAddress = "wss://"..ip.."/connector/ws";
    end
end

function this.GetIpIndex(ip)
    local ipList = this.GetCurIpConfigs();
    for k,v in pairs(ipList) do
        if v == ip then
            return k;
        end
    end
end

function this.IPReturnCallback(_ip,needChange)
    local curBestIp;
    local curMinTime=9999999;
    local reachCount = 0;
    local bestIpData = nil;
    local curReturnIp = nil;
    for ip, v in pairs(this.ipRequestTimes) do
        if ip == _ip then
            curReturnIp = v;
        end
        if v.count >= Ping_Count then
            if v.average < curMinTime then
                curMinTime = v.average;
                curBestIp = ip;
                bestIpData = v;
            end
            reachCount = reachCount + 1;
        end
    end
    if this.ipTimesSingleCallback ~= nil and curReturnIp ~= nil then
        local is_success = curReturnIp.average < Max_timeout;
        if this.ipTimesCallbackSelf ~= nil then
            this.ipTimesSingleCallback(this.ipTimesCallbackSelf,is_success,_ip,curReturnIp.average,false);
        else
            this.ipTimesSingleCallback(is_success,_ip,curReturnIp.average,false);
        end
    end
    local ipList = this.GetCurIpConfigs();

    if reachCount >=1 and bestIpData ~= nil and bestIpData.average < Max_timeout and this.hasGotIP == false then
        this.bestIP = curBestIp;
        this.hasGotIP = true;
        if needChange then
            local httpPre = "https://";
            local wbPre = "wss://";
            if this.Environment == EnvType.DEV then
                httpPre = "http://";
                if this.IsDevIp(this.bestIP) then
                    wbPre = "ws://";
                else
                    wbPre = "wss://";
                end
            end
            if this.IsIp(this.bestIP) then
                this.WebAddress = this.bestIP;
            else
                this.WebAddress = httpPre..this.bestIP;
            end
            this.GameAddress = wbPre..this.bestIP.."/connector/ws";
            csharp.CryptoPrefs.SetInt("net_select_index", this.GetIpIndex(this.bestIP));
        end

        if this.ipTimesCallback ~= nil then
            if this.ipTimesCallbackSelf ~= nil then
                this.ipTimesCallback(this.ipTimesCallbackSelf,true,this.bestIP,curMinTime,true);
            else
                this.ipTimesCallback(true,this.bestIP,curMinTime,true);
            end
        end
    elseif reachCount >= #ipList and this.hasGotIP == false then--全部失败
        this.hasGotIP = true;
        if needChange then
            if this.Environment == EnvType.PROD then
                this.bestIP = this.GetBackupIp();
                this.SetIPInfo(-1);
            else
                this.bestIP = this.GetBackupIp();
                this.SetIPInfo(-1);
            end
            if this.ipTimesCallback ~= nil then
                if this.ipTimesCallbackSelf ~= nil then
                    this.ipTimesCallback(this.ipTimesCallbackSelf,false,this.bestIP,Max_timeout,true);
                else
                    this.ipTimesCallback(false,this.bestIP,Max_timeout,true);
                end
            end
            csharp.CryptoPrefs.SetInt("net_select_index", 1);
        end
    end
end

--是否CN优先权
function this.CheckCNPriority( ip )
    if ip == this.GetCurIpConfigs()[1] and this.isDefaultDomain == false and this.country == "CN" then--第一条线路 是国内的话 减延迟
        return true
    end
    return false
end

function this.CheckEnableIPDelay()
    if this.isDefaultDomain == false and this.country == "CN" then
        return true
    end
    return false
end

--是否JP优先权
function this.CheckJPPriority( ip )
    if ip == this.GetCurIpConfigs()[4] and this.isDefaultDomain == false and this.country ~= "CN" then--第4条线路 是非国内的话 减延迟
        return true
    end
    return false
end

function this.CheckEnableJPIPDelay()
    if this.isDefaultDomain == false and this.country ~= "CN" then
        return true
    end
    return false
end

function this.ReqSingleIpByIndex(index,callBack)
    local ipList = this.GetCurIpConfigs();
    local ip = ipList[index];
    if this.CheckCNPriority(ip) == false then
        ip = ipList[4];
        if ip ~= nil then
            if this.CheckJPPriority(ip) == false then
                callBack();
                return;
            end
        else
            callBack();
            return;
        end
    end
    local httpPre = "https://";
    local wbPre = "wss://";
    if this.Environment == EnvType.DEV then
        httpPre = "http://";
        wbPre = "ws://";
    end
    local link = httpPre..ip.."/ping";
    if this.IsIp(ip) then
        link = ip.."/ping";
    end
    HttpUtil.PostByJsonNoCoroutine(link, nil, function ( request, params, params2, params3, url, with_net_error,elapse_time )
        if this.CheckHttpResultInvalid(request) then
            logError("ReqSingleIpByIndex error %s",link)
            callBack(false)
        else
            callBack(true)
        end
    end,{},ip,nil,0);
end

function this.ReqIP(ip,link,needChange,delay)
    if delay == nil then
        delay = 0;
    end
    if this.ipRequestTimes[ip] == nil then
        this.ipRequestTimes[ip] = {count=0,average=0,time=0,reqTime=Time.realtimeSinceStartup+delay};
    else
        this.ipRequestTimes[ip].reqTime = Time.realtimeSinceStartup+delay;
    end
    HttpUtil.PostByJsonNoCoroutine(link, nil, function ( request, params, params2, params3, url, with_net_error,elapse_time )
        this.ipRequestTimes[params].count = this.ipRequestTimes[params].count + 1;
        if this.ipRequestTimes[params].count == 1 then--去掉第一次
            this.ipRequestTimes[params].time = 0;
            this.ReqIP(params,link,needChange,delay);
            return;
        end
        if this.CheckHttpResultInvalid(request) then
            this.ipRequestTimes[params].time = this.ipRequestTimes[params].time + Max_timeout;
        else
            --log("ipRequestTimes %s %s",params,Time.realtimeSinceStartup - this.ipRequestTimes[params].reqTime);
            local time = elapse_time;--Time.realtimeSinceStartup - this.ipRequestTimes[params].reqTime;
            if this.CheckCNPriority(params) then--第一条线路 是国内的话 减延迟
                time = time - Default_Priority_Time/1000;
            end
            if this.CheckJPPriority(params) then--第4条线路 是非国内的话 减延迟
                time = time*Default_JP_Priority_Delay;
            end
            this.ipRequestTimes[params].time = this.ipRequestTimes[params].time + time;
        end
        if this.ipRequestTimes[params].count < Ping_Count then
            this.ReqIP(params,link,needChange,delay);
        else
            local totalCount = Ping_Count-1;
            if totalCount <= 0 then
                totalCount = 1;
            end
            this.ipRequestTimes[params].average = this.ipRequestTimes[params].time / totalCount;
            this.IPReturnCallback(params,needChange);
        end
    end,{},ip,nil,delay);
end

--检测json合法
function this.CheckJsonValid(jsonStr)
    local status, result = pcall(function() return Json.decode(jsonStr) end)
    return status;
end

--检测HTTP请求是否异常
function this.CheckHttpResultInvalid(request)
    if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError then
        return true;
    end
    if request.downloadHandler ~= nil and request.downloadHandler.text ~= nil and request.downloadHandler.text ~= "" then
        return this.CheckJsonValid(request.downloadHandler.text) == false;
    end
    return false;
end


--[[
    通过平均值 获取最佳网速
]]
function this.CheckBestIPByAverage(needChange,callBack,singleCallback,_self)
    this.disableNetSelect = csharp.CryptoPrefs.GetInt("disableNetSelect",0);
    if this.disableNetSelect == 1 then
        if callBack ~= nil then
            local ipList = this.GetCurIpConfigs();
            if _self ~= nil then
                callBack(_self,true,ipList[1],0,true);
            else
                callBack(true,ipList[1],0,true);
            end
        end
        return;
    end
    this.unreachNetIpList = {};
    this.ipRequestTimes = {};
    this.bestIP = "";
    this.hasGotIP = false;
    this.ipTimesCallback = callBack;
    this.ipTimesSingleCallback = singleCallback;
    this.ipTimesCallbackSelf = _self;
    local ipList = this.GetCurIpConfigs();
    print("CheckBestIPByAverag1e ",TableUtil.ToString(this.versionData));
    local httpPre = "https://";
    local wbPre = "wss://";
    if this.Environment == EnvType.DEV then
        httpPre = "http://";
        wbPre = "ws://";
    end
    for k,v in pairs(ipList) do
        local link = httpPre..v.."/ping";
        if this.IsIp(v) then
            link = v.."/ping";
        end
        local delay = 0;
        if this.CheckEnableIPDelay() then
            if this.CheckCNPriority(v) ~= true then
                delay = Default_Priority_Time/1000;
            end
        end
        if this.CheckEnableJPIPDelay() then
            if this.CheckJPPriority(v) ~= true then
                delay = Default_JP_Priority_Time/1000;
            end
        end
        this.ReqIP(v,link,needChange,delay);
    end
end

function this.CheckBestIP(needChange,callBack,_self)
    this.disableNetSelect = csharp.CryptoPrefs.GetInt("disableNetSelect",0);
    if this.disableNetSelect == 1 then
        if callBack ~= nil then
            local ipList = this.GetCurIpConfigs();
            if _self ~= nil then
                callBack(_self,true,ipList[1],0,true);
            else
                callBack(true,ipList[1],0,true);
            end
        end
        return;
    end
    this.ipRequestDelay = {};
    this.startReqTime = Time.realtimeSinceStartup;
    this.bestIP = "";
    local requestCount = 0;
    local responseCount = 0;
    local ipList = this.ipConfigs;
    local httpPre = "https://";
    local wbPre = "wss://";
    if this.Environment == EnvType.DEV then
        ipList = this.devIpConfigs;
        httpPre = "http://";
        wbPre = "ws://";
    end
    --print("CheckBestIP ",Time.realtimeSinceStartup);
    for k,v in pairs(ipList) do
        requestCount = requestCount + 1;
        local link = httpPre..v.."/ping";
        if this.IsIp(v) then
            link = v.."/ping";
        end
        HttpUtil.PostByJsonNoCoroutine(link, nil, function ( request, params, params2, params3, url, with_net_error )
            responseCount = responseCount + 1; 
            local isSuccess = true;
            if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError then
                isSuccess = false;
                this.ipRequestDelay[v] = 999;
            else
                this.ipRequestDelay[v] = Time.realtimeSinceStartup - this.startReqTime;
                if this.bestIP == "" then
                    this.bestIP = v;
                    if needChange then
                        if this.IsIp(this.bestIP) then
                            this.WebAddress = this.bestIP;
                        else
                            this.WebAddress = httpPre..this.bestIP;
                        end
                        if this.Environment == EnvType.DEV then
                            if this.IsDevIp(this.bestIP) ~= true then
                                wbPre = "wss://";
                            end
                        end
                        this.GameAddress = wbPre..this.bestIP.."/connector/ws";
                        csharp.CryptoPrefs.SetInt("net_select_index", this.GetIpIndex(this.bestIP));
                    end
                end
            end
           -- print("ipRequestDelay ",v,this.ipRequestDelay[v],Time.realtimeSinceStartup);
            if responseCount >= requestCount then--都失败 用默认
                if this.bestIP == "" then
                    if needChange then
                        if this.Environment == EnvType.PROD then
                            this.bestIP = this.GetBackupIp();
                            this.SetIPInfo(-1);
                        else
                            this.bestIP = this.GetBackupIp();
                            this.SetIPInfo(-1);
                        end
                        
                        csharp.CryptoPrefs.SetInt("net_select_index", 1);
                    end
                else

                end
            end
            if callBack ~= nil then
                if _self ~= nil then
                    callBack(_self,isSuccess,v,this.ipRequestDelay[v],responseCount >= requestCount);
                else
                    callBack(isSuccess,v,this.ipRequestDelay[v],responseCount >= requestCount);
                end
            end
        end, {});
    end
end


-- 获得当前 WebIps
function this.SetWebIps(ip, port)
    this.WebIp = ip
    this.WebPort = port or this.WebPort
end

function this.SetGameAddress(address)
    this.GameAddress = address
end

function this.UpdateByConfig(jsonData)
    this.Channel = jsonData.Channel
    this.UpdateChannel = jsonData.UpdateChannel
    this.ChannelCode = jsonData.ChannelCode
    this.FastLoginCode = jsonData.FastLoginCode
    this.UpdateMode = jsonData.UpdateMode
    this.UpdateCheck = jsonData.UpdateCheck
    this.UpdateUrl = jsonData.UpdateUrl

    this.GM = jsonData.GM
    this.Visitor = jsonData.Visitor
    this.Environment = jsonData.Environment
    this.GameAddress = jsonData.GameAddress
    this.WebAddress = jsonData.WebAddress
    this.Version = jsonData.Version
    --this.GamePort = jsonData.GamePort
    -- this.WebIp = jsonData.WebIp
    -- this.WebPort = jsonData.WebPort

    AppConst.UpdateMode = this.UpdateMode
    AppConst.UpdateCheck = this.UpdateCheck
    --test
    --this.UpdateMode = false
    --AppConst.UpdateMode = this.UpdateMode
    
end

function this.GetFullVersion()
    return string.format("%s.%s", this.Version, this.subVersion)
end

return this