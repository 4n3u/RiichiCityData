--[[
--]]
Json = require "cjson"
Event = require "events"

require "Base/csharp"
require "Base/functions"
require "Base/AppInfo"
require "LuaUtils/LogUtil"
local RuntimePlatform = UnityEngine.RuntimePlatform
local Application = UnityEngine.Application
local resolution_save_key = "resolution_save_key"
local fullscreen_save_key = "fullscreen_save_key"
local game_name_config = {
    English = "Riichi City",
    Japanese = "麻雀一番街",
    ChineseTraditional = "麻雀一番街",
    ChineseSimplified = "麻雀一番街",
    Korean = "麻雀一番街"
}

function InitGameName()
    if Application.platform == RuntimePlatform.WindowsPlayer then
        local cur_language = csharp.CryptoPrefs.GetString("cur_language_save_key","");
        if cur_language == "" then
            local sys_language = tostring(Application.systemLanguage)
            cur_language = "English"
            if sys_language == "Japanese" then
                cur_language = "Japanese"
            elseif sys_language == "ChineseTraditional" then
                cur_language = "ChineseTraditional"
            elseif sys_language == "ChineseSimplified" then
                cur_language = "ChineseSimplified"
            elseif sys_language == "Korean" then
                cur_language = "Korean"
            end
        end

        local gameName = game_name_config[cur_language]
        if gameName ~= nil and SetWindowText and SetWindowText.Instance then
           SetWindowText.Instance:Change(gameName)
        end
        if WindowsStretch and WindowsStretch.Instance then
            WindowsStretch.Instance:EnableStretch();
        end
    end
end

--主入口函数。从这里开始lua逻辑
function Main()
    log(_VERSION)
    local bg_transList = UnityEngine.Resources.FindObjectsOfTypeAll(typeof(UnityEngine.Canvas))
    local count = bg_transList.Length
    for i=0,count-1 do
        local v = bg_transList[i];
        if v.gameObject.name == "LoginSceneCanvas" then
            v.gameObject:SetActive(true)
            break;
        end
    end
    InitGameName();
    if csharp.Application.platform == csharp.RuntimePlatform.WebGLPlayer then
        require "Common/GlobalRequire"
        require "Game"
        csharp.AppConst.UpdateMode = true
        csharp.UpdateCheck = true
        AppInfo.GameAddress = "dev.mahjong-jp.net/connector"
        AppInfo.WebAddress = "dev.mahjong-jp.net"
        csharp.ResourceMgr:ReLoad()
        Game.Start()
        return
    end
    
    local InitStartUp = require "Version.InitStartUp"
    local CheckVersion = require "Version.CheckVersion"

    
    InitStartUp.Init(function()
        
        CheckVersion.start(
        function()
            require "Common/GlobalRequire"
            require "Game"
            Game.Start()
            -- local test = csharp.CryptoPrefs.GetInt("test", 0)
            -- if test == 1 then
            --     --开始游戏
            --     logError("reload lua vm...")
            --     csharp.ResourceMgr:Clear()
            --     csharp.luaMgr:ReloadAllCor()
            --     csharp.CryptoPrefs.SetInt("test", 2)
            -- else
            --     Game.Start()
            -- end
            --
        end
    )
    
    end)
    -- if Application.platform ~= RuntimePlatform.Android and Application.platform ~= RuntimePlatform.IPhonePlayer then
    --     local resolution = csharp.CryptoPrefs.GetString(resolution_save_key, "")
    --     local full_screen = csharp.CryptoPrefs.GetInt(fullscreen_save_key, 0)
    --     if resolution ~= "" then
    --         SetFullScreen(full_screen==1);
    --     end
    -- end
end


--场景切换通知
function OnLevelWasLoaded(level, sceneName, scene)
    collectgarbage("collect")

    Game.OnLevelWasLoaded(level, sceneName, scene)
end

function OnApplicationQuit()
    Game.OnApplicationQuit()
end

function SetFullScreen(isFullScreen)
    cur_full_screen = isFullScreen and 1 or 0
    csharp.CryptoPrefs.SetInt(fullscreen_save_key, cur_full_screen)
    local maxScreen
    if isFullScreen then
        local datas = GetResolutions()
        maxScreen = datas[1]
        maxScreen.width = TransIntNum(maxScreen.width)
        maxScreen.height = TransIntNum(maxScreen.height)
    else
        local strs = csharp.CryptoPrefs.GetString(resolution_save_key, UnityEngine.Screen.width.."x"..UnityEngine.Screen.height)
        local strs = string.split(strs,"x")
        maxScreen = {}
        maxScreen.width = TransIntNum(strs[1])
        maxScreen.height = TransIntNum(strs[2])
    end
    UnityEngine.Screen.SetResolution(maxScreen.width,maxScreen.height,isFullScreen)
end

function GetResolutions( ... )
    local resolutions = csharp.Screen.resolutions;
    local len = resolutions.Length;
    local result = {};
    local firter = {};
    for i=len-1,0,-1 do
        local resolution = resolutions[i];
        local wid = resolution.width;
        local hei = resolution.height;
        if firter[wid.."_"..hei] == nil then
            table.insert(result,{width=wid,height=hei});
            firter[wid.."_"..hei] = 1;
        end
    end
    return result;
end

function TransIntNum(num)
    local i,j,q,temp
    i = tostring(num)
    j= string.find(i,"%.",1)
    if j~=nil and j~=1 then
        temp = string.sub(num,1,j-1)
    else
        temp = i
    end
    return tonumber(temp)
end
