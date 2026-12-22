local GameModules = require "Modules/GameModules"
require "LuaUtils/LocalizationUtil"

InternalEvt.CMD_APPLICATION_PAUSE = "CMD_APPLICATION_PAUSE"
InternalEvt.AudioStateChange = "AudioStateChange"
InternalEvt.ON_DEEPLINK_ACTIVATE = "ON_DEEPLINK_ACTIVATE"
InternalEvt.OnApplicationQuit = "OnApplicationQuit"
InternalEvt.OnApplicationMobileQuit = "OnApplicationMobileQuit"
local RuntimePlatform = UnityEngine.RuntimePlatform
local Application = UnityEngine.Application

Game = {}
local this = Game
local csharp = csharp
local exceptionRecord = {};

function Game.Start()
    --RemoteResLoadMgr.Init()
    --fix steam url
    if AppInfo.Environment == EnvType.PROD then
        csharp.CryptoPrefs.SetInt("disableNetSelect",0);
        --AppInfo.GameAddress = "wss://cn2aws.mahjong-jp.net/connector/ws"
        --AppInfo.WebAddress = "https://cn2aws.mahjong-jp.net"
    end
    
    if Application.platform == RuntimePlatform.WindowsPlayer or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer then
        Application.targetFrameRate = 60
        if WindowsStretch and WindowsStretch.Instance then
            WindowsStretch.Instance:EnableStretch();
        end
    end
    MessageManager.Init()
    GameModules.Init()
    ----- 临时
    local tmpSoundMgr = require "Modules/Sound/SoundManager"
    tmpSoundMgr.Init()
    -- local tmpGameDotModel = require "Models/GameDot/GameDotModel"
    -- tmpGameDotModel.Init()
    --require "Version/ResUpdateMgr"
    ----- 临时
    LocalizationUtil.Init()
    -- if Channel.current.ostype == const.os_type.win and not csharp.Application.isEditor then
    --     GameParam.MjTileResName = "MjTile_PC"
    -- end
    SetGameUpdateFunc(Game.Update)
    SetGameLateUpdateFunc(Game.LateUpdate)
    GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
    MessageManager.SetLogMessage(AppInfo.IsShowLog)
    HttpUtil.SetLogMessage(AppInfo.IsShowLog)
    --
    local event_obj = csharp.Application.deepLinkActivated + Game.OnDeepLinkActivated
    csharp.Application.deepLinkActivated = event_obj
    if not FunctionUtil.IsLuaNil(csharp.Application.absoluteURL) then
        Game.OnDeepLinkActivated(csharp.Application.absoluteURL)
    end
    --FunctionUtil.FixWPacketCacheSize()
    CommonHelper.GameFlowLog("login_start");
    --if AppInfo.triggerUpdater then
        CommonHelper.GameFlowLog("login_update");
    --end
    -- if Application.platform == RuntimePlatform.WindowsPlayer or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer then
    --     csharp.AppMain.IsWantToQuit = false;
    -- end
    LOG.onLogHandler = this.LogMessageReceived;
    if Application.isMobilePlatform then
        AdjustAdapter.TrackEvent("ss784u")--启动应用埋点
    end
end

function Game.Update()
    GameModules.Update()
    HttpUtil.OnUpdate()
    SoundManager.OnUpdate()
end

function Game.LogMessageReceived(condition,stackTrace,type)
    if Application.isEditor then
        return;
    end
    if exceptionRecord[condition] == nil then
        local content = condition .. stackTrace;
        logError(content);
        exceptionRecord[condition] = 1;
    end
end

function Game.WantToQuit()
    -- if Application.platform == RuntimePlatform.WindowsPlayer or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer then
    --     if csharp.AppMain.IsWantToQuit == false then
    --         --(title, ok_cb, cancle_cb, close_cb, ok_txt, cancle_txt, hide_close_btn,hide_cancel)
    --         UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.Exit_Game_Tips, function()
    --             csharp.AppMain.IsWantToQuit = true;
    --             Application.Quit();
    --         end,nil,nil,i18NStr.Exit_Game_OK,i18NStr.Exit_Game_CANCEL,true,false);
    --     end
    -- end
    Event.Brocast(InternalEvt.OnApplicationQuit)
end

function Game.LateUpdate()
    GameModules.LateUpdate()
end

function Game.parseUrlParams(url)
    local params = {}
    local pattern = "(%w+)=([^&]+)"
    local startPos, endPos, paramName, paramValue
    repeat
        startPos, endPos, paramName, paramValue = string.find(url, pattern, endPos)
        if paramName then
            params[paramName] = paramValue
        end
    until not startPos
    return params
end

function Game.OnDeepLinkActivated(url)
    log("OnDeepLinkActivated url %s", url)
    this.absoluteURL = url
    if not FunctionUtil.IsLuaNil(url) and string.find(url, "twitterkit") ~= nil then
        local twitterParam = this.parseUrlParams(url)
        this.twitterParam = twitterParam;
    end
    Event.Brocast(InternalEvt.ON_DEEPLINK_ACTIVATE, url)
end

function Game.OnLevelWasLoaded(level, sceneName, scene)
    GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):OnLevelLoaded(level, sceneName)
    -- if sceneName == SceneType.Main then
    --     --替换登录背景图
    --     local login_bg_go = UnityEngine.GameObject.Find("LoginSceneCanvas/Bg")
    --     if login_bg_go ~= nil then
    --         local bg_img = login_bg_go:GetComponent("Image")
    --         if bg_img ~= nil then
    --             local ResourceMgr = GameFrame.LuaHelper.GetResourceManager()
    --             local tmpSpr = ResourceMgr:LoadSprite("Atlas/Login", "login_bg", false)
    --             bg_img.sprite = tmpSpr
    --         end
    --     end
    -- end
end

function Game.AudioStateChange()
    Event.Brocast(InternalEvt.AudioStateChange)
    --SoundManager.BlueToothChange();
end

function Game.OnApplicationPause(isPause)
    log("OnApplicationPause %s", isPause)
    Time.timeScale = (isPause and 0 or 1)
    -- 游戏业务层不要侦听此消息 
    Event.Brocast(InternalEvt.CMD_APPLICATION_PAUSE, isPause)
end

function Game.OnApplicationQuit()
    Event.Brocast(InternalEvt.OnApplicationMobileQuit)
end

function Game.OutputCurGCCount()
    local count = collectgarbage("count")
    logWarn("cur gc = %s", count)
end

function Game.TestEntry(testStr, params)
    local LuaTestEntry = require "LuaTestEntry"
    LuaTestEntry.Entry(testStr, params)
end

return Game
