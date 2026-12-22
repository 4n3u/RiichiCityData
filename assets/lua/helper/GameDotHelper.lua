--[[    Copyright(c) LanwuGame
    Creator     : lgb
    Date        : 5/23/2020 6:26:23 PM
    Comment: 处理登陆前后/资源下载等打点
]]
GameDotHelper = {}

function GameDotHelper.NewGameDot(nType)

    if not AppInfo.isGameDotEnable then
        return
    end
    local url = string.format("http://%s:%d/game_manager/TslogServlet", AppInfo.WebIp, AppInfo.WebPort)

    local HttpReqInfo = HttpReqInfo:init()
    HttpReqInfo:add("cmd", "login_before")

    local uniqueid = UnityEngine.SystemInfo.deviceUniqueIdentifier
    if Application.platform == RuntimePlatform.Android then
        uniqueid = NativeBridgeInst:GetDeviceId()
    end

    local param_tab = {
        cmd = "login_before",
        channel_id = AppInfo.Channel,
        type = nType,
        platform_name = UnityEngine.Application.platform:ToInt(),
        system_info = UnityEngine.SystemInfo.operatingSystem,
        device_name = UnityEngine.SystemInfo.deviceModel,
        unique_id = uniqueid,
        use_astc = UnityEngine.SystemInfo.SupportsTextureFormat(Util.GetTextureFormatByInt(51))
        --use_astc = UnityEngine.SystemInfo.SupportsTextureFormat(UnityEngine.TextureFormat.ASTC_RGBA_8x8)
    }

    --HttpReqInfo:add("param", string.format("{\"channel_id\": \"%s\", \"type\": \"%d\", \"time\": \"%d\"}", Channel.current.code, nType, os.time()));
    HttpReqInfo:add("param", Json.encode(param_tab))
    HttpReqInfo.bUseMD5 = false

    HttpUtil.postReq(
            url,
            HttpReqInfo,
            function(data)
                if data.error == nil and data.json ~= nil then
                    log("打点数据::" .. TableUtil.ToString(data))
                    if data.json.login_notice ~= nil and #data.json.login_notice > 0 then
                        return
                    end

                    if data.json.error_code ~= 0 then
                        logWarn(string.format("打点Post失败 error_code:: %d", data.json.error_code))
                    end
                else
                    logWarn("打点Post失败 error::" .. tostring(data.error))
                end
            end,
            nil,
            nil
    )
end

return GameDotHelper