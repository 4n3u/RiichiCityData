HttpUtil = {}
local TimerTable = require "Common/TimerTable"
local this = HttpUtil
local timerTable = TimerTable.new()
local Uri = System.Uri
local Util = csharp.Util
local UnityWebRequest = csharp.UnityWebRequest
local WWW = csharp.WWW
local coroutine = coroutine
local Json = Json

local UnityWebRequest = UnityEngine.Networking.UnityWebRequest
local UploadHandlerRaw = UnityEngine.Networking.UploadHandlerRaw
local DownloadHandlerBuffer = UnityEngine.Networking.DownloadHandlerBuffer
local Updates = {};
local filterAESUrl = {
    ["getRoomData"]=1,
};

function this.InsertUpdate(request,backFunc, params, params2, params3, url, with_net_error)
    table.insert(Updates, {request=request,backFunc=backFunc,params=params,params2=params2,params3=params3,url=url,with_net_error=with_net_error})
end

function this.RemoveUpdate(request)
    for i, update in pairs(Updates) do
        if update == request then
            table.remove(Updates, i)
            break;
        end
    end
end

function this.OnUpdate()
    local len = #Updates;
    for i = len, 1,-1 do
        local update = Updates[i];
        if update.request.isDone then
            update.backFunc(update.request,update.params, update.params2, update.params3, update.url, update.with_net_error)
            table.remove(Updates, i)
        end
    end
end

function this.DownloadImage(url, handler, cbFunc, param)
    --https://www.baidu.com/img/bd_logo1.png
    local co = coroutine.start(HttpUtil.OnCoDownloadImage, url, handler, cbFunc, param)
    return co
end

function this.OnCoDownloadImage(url, handler, cbFunc, param)
    -- log("downImage url: "..url)
    if url and url ~= "" then
        local www = WWW(Uri.EscapeUriString(url))

        coroutine.www(www)

        cbFunc(handler, www, param)
    end
end

------------------------------  GET  ----------------------------------------------
function this.GetByJson(url, data, backFunc, headers)
    return coroutine.start(this.RequestByJsonCor, UnityWebRequest.kHttpVerbGET, url, data, backFunc, headers)
end

------------------------------  POST  ----------------------------------------------

local function DefaultPostRSP(request, params, backFunc, with_http_error, url, with_net_error)
    if GameModules.CheckHttpReq(request, true) then
        local ret_txt = request.downloadHandler.text
        request:Dispose();
        log("DefaultPostRSP ret = %s:%s", url, ret_txt)
        local ret_data = Json.decode(ret_txt)
        local is_process_error_code = false
        if ret_data.code == ErrorCode.ErrWsBreak then
            --自动断线重连
            logError("DefaultPostRSP ErrWsBreak")
            ServerConnecter.StopConnect()
            ServerConnecter.ReconnectGame()
            return
        end

        local show_toast = true
        if ret_data.code == ErrorCode.ErrVersionLow then
            --版本号过低
            CommonHelper.ShowMessageBoxBtn1(i18NStr["error_code_6"], function()
                csharp.Application.Quit()
            end)
            is_process_error_code = true
            show_toast = false
        end
        if ret_data.code == ErrorCode.ErrorActivityEnd then
            if CommonHelper ~= nil then
                CommonHelper.OnActivityEnd(params)
            end
        end
        --处理停服
        if GameModules.ProcessStopSeverCode(ret_data) then
            is_process_error_code = true
        end


        if not GameModules.CheckProtocolLegality(ret_data,ret_txt) then
            CommonHelper.ShowTips(i18NStr["error_code_4"]);
            return;
        end

        if not this.HttpEncryptDataPass(ret_data,ret_txt,url) then
            CommonHelper.ShowTips(i18NStr["error_code_4"]);
            return;
        end

        if with_http_error then
            if backFunc ~= nil then
                backFunc(ret_data, params)
            end
        else
            if GameModules.CheckHttpCode(ret_data, show_toast) then
                if backFunc ~= nil then
                    backFunc(ret_data, params)
                end
            else
                if params ~= nil and params.errorBackFun ~= nil then
                    params.errorBackFun(params);
                end
            end
        end
        if not is_process_error_code and ret_data.code ~= 0 then
            --上报错误码
            local param_str = TableUtil.ToStr(params) or ""
            if ret_data.code ~= nil then
                CommonHelper.GameFlowLog("event_http_req_error", string.format("url:%s, ret_data:%s, params:%s", url, ret_txt, param_str), ret_data.code)
            else
                CommonHelper.GameFlowLog("event_http_req_error", string.format("url:%s, ret_data:%s, params:%s", url, ret_txt, param_str), 0)
            end
        end
    else
        log("DefaultPostRSP error= %s====%s", request.error, url)
        local param_str = TableUtil.ToStr(params) or ""
        CommonHelper.GameFlowLog("event_http_net_error", string.format("url:%s,error:%s, params:%s", url, request.error, param_str))
        if with_net_error then
            if backFunc ~= nil then
                backFunc(nil, params, true)
            end
        end
        request:Dispose();
    end
end

function this.HttpEncryptDataPass(ret_data,ret_txt,url)
    local encrypt_data = ret_data.analysis_data;
    local cmd;
    if url then
        cmd = string.split(url,'/');
        cmd = cmd[#cmd];
    end
    if encrypt_data == nil and ret_data.data ~= nil and filterAESUrl[cmd] == nil then
        logError("CheckProtocolEncrypt_data error:%s", ret_txt);
        return false;
    else
        if ret_data.data ~= nil then
            if cmd and filterAESUrl[cmd] then
                return true;
            end
            local data = csharp.UEncrypt.AESDecryptByStr(encrypt_data, "idpwepjzsjbg18sdf25as4bsefls944a");
            data = Json.decode(data);
            ret_data.data = data.data;
        end
        return true;
    end
end

function this.PostByJsonNoCoroutine(url, data, backFunc, headers, params, send_finish,delayTime)
    --if delayTime == nil or delayTime <= 0 then
    --    this.RequestByJson(UnityWebRequest.kHttpVerbPOST, url, data, backFunc, headers, params, nil, nil, nil, nil, send_finish)
    --else
    --    local _time = Time.realtimeSinceStartup
    --    timerTable:Append(function()
    --        print(url," time:",Time.realtimeSinceStartup - _time);
    --        this.RequestByJson(UnityWebRequest.kHttpVerbPOST, url, data, backFunc, headers, params, nil, nil, nil, nil, send_finish)
    --    end, delayTime, 1)
    --end
    coroutine.start(this.RequestByJson, UnityWebRequest.kHttpVerbPOST, url, data, backFunc, headers, params, nil, nil, nil, nil, send_finish,delayTime);
end

--[[
    with_http_error:自己处理http错误码
]]
function this.MjGamePost(url, data, backFunc, params, with_http_error, disable_ui, with_net_error)
    local req_url = string.format("%s/%s", AppInfo.GetWebUrl(), url)
    log("MjGamePost "..req_url);
    this.PostByDefaultHeader(req_url, data, DefaultPostRSP, params, backFunc, with_http_error, disable_ui, with_net_error)
end

function this.getDataTypeByUrl(url)
    local cmd;
    if url then
        cmd = string.split(url,'/');
        cmd = cmd[#cmd];
        if filterAESUrl[cmd] == 1 then
            return 0;
        else
            return 1;
        end
    end
    return 0;
end

function this.PostByDefaultHeader(url, data, backFunc, params, params2, params3, disable_ui, with_net_error)
    local data_type = this.getDataTypeByUrl(url);
    local headers = GameModules.ModelMgr:GetModel(EModelType.SDK):GetReqHeader(data_type)
    if disable_ui then
       -- GameModules.UIMgr:ShowMask(true)
        UIHelper.ShowView(UIViewDef.Waiting)
    end
    return coroutine.start(this.RequestByJsonCor, UnityWebRequest.kHttpVerbPOST, url, data, backFunc, headers, params, params2, params3, disable_ui, with_net_error)
end

--UnityWebRequest
function this.PostByJson(url, data, backFunc, headers, params, send_finish)
    return coroutine.start(this.RequestByJsonCor, UnityWebRequest.kHttpVerbPOST, url, data, backFunc, headers, params, nil, nil, nil, nil, send_finish)
end

--打印网络数据 发送和接受的数据
local is_log_message_data = true
function this.SetLogMessage(b)
    is_log_message_data = b
end
local flow_log_url = "https://hwmaj-client.ap-northeast-1.log.aliyuncs.com/logstores/flow-log/track"
local flow_error_log_url = "https://hwmaj-client.ap-northeast-1.log.aliyuncs.com/logstores/error-log/track"
--[[
    method:UnityWebRequest.kHttpVerbPOST
]]
function this.RequestByJsonCor(method, url, data, backFunc, headers, params, params2, params3, disable_ui, with_net_error, send_finish)

    local request = UnityWebRequest.New(url, method)
    request.disposeDownloadHandlerOnDispose = true;
    request.disposeUploadHandlerOnDispose = true;
    log("RequestByJsonCor method = %s, url:%s, method:%s", method, url, request.method)
    if data ~= nil then
        local jsonStr = Json.encode(data)
        if is_log_message_data then
            log("url:%s,data:%s", url, jsonStr)
        end
        local binData = Util.GetStrBytes(jsonStr)
        local uploadHandler = UploadHandlerRaw.New(binData)
        uploadHandler.contentType = "application/json"
        request.uploadHandler = uploadHandler
    end
    request.downloadHandler = DownloadHandlerBuffer.New()
    --request:SetRequestHeader("Content-Type", "application/json;charset=utf-8")
    --request:SetRequestHeader("Access-Control-Allow-Origin", "*")
    if headers ~= nil then
        for key, header in pairs(headers) do
            --log("set request header %s:%s", key, header)
            request:SetRequestHeader(key, header)
            -- if header == "Cookie" then
            --     request:SetRequestHeader("TestParams", header)
            -- else
            --     request:SetRequestHeader(key, header)
            -- end

        end
        if data ~= nil then
            request:SetRequestHeader("Content-Type", "application/json")
            request:SetRequestHeader("Accept", "application/json")
            -- if is_log_message_data then
            --     log("set content-type application/json")
            -- end
        end
    end
    request.method = method
    request.timeout = 15
    local req_start_t = Time.realtimeSinceStartup
    request:SendWebRequest()
    if send_finish ~= nil then
        send_finish(data)
    end
    coroutine.www(request)
    if disable_ui then
        UIHelper.HideView(UIViewDef.Waiting)
        --GameModules.UIMgr:ShowMask(false)
    end
    local elapse_time = Time.realtimeSinceStartup - req_start_t
    if CommonHelper ~= nil and flow_log_url ~= url and flow_error_log_url ~= url then
        if elapse_time >= 0.3 and elapse_time < 0.7 then
            log("http delay %s", elapse_time)
            CommonHelper.GameFlowLog("event_http_delay", 300,url)
        end
        if elapse_time >= 0.7 and elapse_time < 1 then
            log("http delay %s", elapse_time)
            CommonHelper.GameFlowLog("event_http_delay", 700,url)
        end
        if elapse_time >= 1 then
            log("http delay %s", elapse_time)
            CommonHelper.GameFlowLog("event_http_delay", elapse_time,url)
        end
    end

    if nil ~= backFunc then
        backFunc(request, params, params2, params3, url, with_net_error)
    end
    request:Dispose();
end

function this.RequestByJson(method, url, data, backFunc, headers, params, params2, params3, disable_ui, with_net_error, send_finish,delayTime)

    local request = UnityWebRequest.New(url, method)
    request.disposeDownloadHandlerOnDispose = true;
    request.disposeUploadHandlerOnDispose = true;
    log("RequestByJson method = %s, url:%s, method:%s", method, url, request.method)
    if data ~= nil then
        local jsonStr = Json.encode(data)
        if is_log_message_data then
            log("url:%s,data:%s", url, jsonStr)
        end
        local binData = Util.GetStrBytes(jsonStr)
        local uploadHandler = UploadHandlerRaw.New(binData)
        uploadHandler.contentType = "application/json"
        request.uploadHandler = uploadHandler
    end
    request.downloadHandler = DownloadHandlerBuffer.New()
    if headers ~= nil then
        for key, header in pairs(headers) do
            request:SetRequestHeader(key, header)
        end
        if data ~= nil then
            request:SetRequestHeader("Content-Type", "application/json")
            request:SetRequestHeader("Accept", "application/json")
        end
    end
    request.method = method
    request.timeout = 15
    local req_start_t = Time.realtimeSinceStartup
    request:SendWebRequest()
    if send_finish ~= nil then
        send_finish(data)
    end
    coroutine.www(request)
    local elapse_time = Time.realtimeSinceStartup - req_start_t
    if delayTime ~= nil and delayTime > 0 then
        coroutine.wait(delayTime);
    end

    if nil ~= backFunc then
        backFunc(request, params, params2, params3, url, with_net_error,elapse_time)
    end
    --this.InsertUpdate(request,backFunc, params, params2, params3, url, with_net_error,req_start_t)
end

function this.CookieToStr(tbl)
    local str = ""
    for key, v in pairs(tbl) do
        if v ~= nil then
            str = str .. key .. "=" ..v ..";"
        end
    end
    return str
end

return

