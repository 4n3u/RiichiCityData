--[[    
    Copyright(c) LanwuGame
    Creator     : 
    Date        : 5/22/2019 6:26:23 PM
    Comment: 判断刘海屏/水滴屏，获取设备屏幕比，设备类型判断
]]
require "Common/define"

--[[
    3d camera FOV
    --17.70753
    --ipad 19.5
]]

local LODLevel = {
    HIGH = 3,
    MID = 2,
    LOW = 1,
}

DeviceManager = {}
local this = DeviceManager
local SystemInfo = UnityEngine.SystemInfo
local RuntimePlatform = csharp.RuntimePlatform
local Application = csharp.Application
local NativeBridge = csharp.NativeBridge

local designWidth = 1920 --开发时分辨率宽
local designHeight = 1080 --开发时分辨率高
local designScale = 1.05
local design2DScale = 1.13
local designOrthographicSize = 0.24;
local designOrthographicSizeForTaiWan = 0.28;
local designMinFiledOfView = 17.70753;
local bestFrameRate = 60;--设备最佳帧率
local middleFrameRate = 60;--中等帧率
local frameConfigs = {
    60,120
}
local preCheckTime = 0
local preTouchTime = 0
local preFrameRateLogTime = 0
InternalEvt.ON_RESOLUTION_CHANGE = "ON_RESOLUTION_CHANGE"
local target_frame_rate_setkey = "target_frame_rate_setkey"

DeviceConfig = {
    IS_WINDOW_CUTOUT = false, --是否刘海屏
    DISPLAY_CUTOUT_VALUE = Vector3(80, 0, 0), --刘海屏UI偏移量(移动端按safeArea计算)
    DISPLAY_CUTOUT_OFFSET = 0.13, --刘海屏DoTween偏移量
    CANVASSIZE_X = 0,
    CANVASSIZE_Y = 0
}

local is_init_reflect = false
local FixScreenRatio_T
local FixScreenRatio_Scale_Fun
local CameraAdapter_T
local CameraAdapter_Adapter_Fun
local GameCameraAdapter_T
local GameCameraAdapter_Adapter_Fun
local function init_reflect()
    if not is_init_reflect then
        is_init_reflect = true
        local BindingFlags = System.Reflection.BindingFlags
        local bitor = BindingFlags.Default | BindingFlags.Instance | BindingFlags.Static  | BindingFlags.NonPublic |  BindingFlags.Public
        require 'tolua.reflection'
        tolua.loadassembly("Assembly-CSharp")
        FixScreenRatio_T = typeof("FixScreenRatio")
        FixScreenRatio_Scale_Fun = tolua.gettypemethod(FixScreenRatio_T, 'Scale', bitor)

        --CameraAdapter_T = typeof("CameraAdapter")
        --CameraAdapter_Adapter_Fun = tolua.gettypemethod(CameraAdapter_T, 'Adapter', bitor)
        --
        --GameCameraAdapter_T = typeof("GameCameraAdapter")
        --GameCameraAdapter_Adapter_Fun = tolua.gettypemethod(GameCameraAdapter_T, 'Adapter', bitor)

    end
end

local function OnCheckResolutionTimer()
    local cur_width = DeviceManager.GetScreenWidth()
    local cur_height = DeviceManager.GetScreenHeight()
    if this.pre_canvas_x ~= cur_width or this.pre_canvas_y ~= cur_height then
        this.pre_canvas_x = cur_width
        this.pre_canvas_y = cur_height
        init_reflect()
        local uiRoot = csharp.GameObject.Find("UIRoot")
        local all_fixscreenratio_comps = uiRoot:GetComponentsInChildren(FixScreenRatio_T, true)
        if all_fixscreenratio_comps ~= nil then
            for i = 0, (all_fixscreenratio_comps.Length - 1) do
                local fixscreeenratio_comp = all_fixscreenratio_comps[i]
                FixScreenRatio_Scale_Fun:Call(fixscreeenratio_comp)
            end
        end
        Event.Brocast(InternalEvt.ON_RESOLUTION_CHANGE)
    end
    if Application.platform == RuntimePlatform.Android then
        if this.startDestoyTime then
            local now = os.time();
            if now - this.startDestoyTime >= 3 then
                this.DestroyVideoCodec();
                this.startDestoyTime = nil;
            end
        end
    end
end

function DeviceManager.GetBestFrameRate()
    print("GetBestFrameRate ",csharp.Screen.currentResolution.refreshRate);
    if Application.platform == RuntimePlatform.Android then
        if csharp.Screen.currentResolution.refreshRate >= 30 then
            if csharp.Screen.currentResolution.refreshRate == 90 then
                return 90
            end
        end
    end
    return bestFrameRate;
end

function DeviceManager.InitLOD()
    if Application.platform == RuntimePlatform.Android then
        require 'tolua.reflection'
        tolua.loadassembly('UnityEngine.CoreModule');
        local t = typeof("UnityEngine.ShadowProjection");
        local instance = tolua.createinstance( t )
        local enumField = tolua.getfield(t,"CloseFit")
        local enum = enumField:Get(instance)
        UnityEngine.QualitySettings.shadowProjection = enum;
        log("init_reflect %s",enum)
    end
    local platform = csharp.Application.platform
    local RuntimePlatform = csharp.RuntimePlatform
    if platform == RuntimePlatform.WindowsPlayer or platform == RuntimePlatform.OSXPlayer
     or platform == RuntimePlatform.WindowsEditor
     or platform == RuntimePlatform.LinuxPlayer
     then
        --PC下 直接都是最高的
        this.lod = LODLevel.HIGH
    elseif Application.platform == RuntimePlatform.Android then
        local SystemInfo = csharp.SystemInfo
        if not SystemInfo.SupportsTextureFormat(csharp.Util.GetTextureFormatByInt(51)) then
            --不支持astc的都是低端机
            this.lod = LODLevel.LOW
            this.SetQualityLevel();
            log("not support astc lod is low")
            return
        end
        
        if SystemInfo.graphicsShaderLevel <= 20  then
            --Shader Model 2.0或者以下的都是 低端机
            this.lod = LODLevel.LOW
            log("graphic shader level < 2.0, = %s", SystemInfo.graphicsShaderLevel)
            this.SetQualityLevel();
            return
        end
    
        --内存大小 CPU频率
        local graphicsMemorySize = SystemInfo.graphicsMemorySize;
        local memorySize = SystemInfo.systemMemorySize
        local processorFrequency = SystemInfo.processorFrequency
        local processorCount = SystemInfo.processorCount
        if memorySize <= 5120 or processorFrequency <= 2200 or processorCount <= 4 then
            --低端机：
            this.lod = LODLevel.LOW
        elseif memorySize >= 8000 and processorFrequency >= 3500 then
            --高端:内存大于6G，频率大于2.5GHZ
            this.lod = LODLevel.HIGH
        else
            this.lod = LODLevel.MID
        end
        print("lod ", memorySize,processorFrequency,processorCount);
    elseif Application.platform == RuntimePlatform.IPhonePlayer then
        this.lod = LODLevel.HIGH
    else
        this.lod = LODLevel.HIGH
    end
    this.SetQualityLevel();
    log("lod %s", this.lod)
end

function DeviceManager.ToggelFrameCheck(state,fps)
    this.enableFrameCheck = state
    if fps then
        Application.targetFrameRate = fps;
    end
end

function DeviceManager.SetQualityLevel()
    UnityEngine.QualitySettings.vSyncCount = 0;
    if this.lod == LODLevel.HIGH then
        if Application.platform == RuntimePlatform.IPhonePlayer or Application.platform == RuntimePlatform.Android  then
            UnityEngine.QualitySettings.antiAliasing = 0;
        else
            UnityEngine.QualitySettings.antiAliasing = 2;
        end
        this.SetGameQuality(EnumDefine.GameQuality.High)
    elseif this.lod == LODLevel.MID then
        UnityEngine.QualitySettings.antiAliasing = 0;
        this.SetGameQuality(EnumDefine.GameQuality.Medium)
    elseif this.lod == LODLevel.LOW then
        UnityEngine.QualitySettings.antiAliasing = 0;
        this.SetGameQuality(EnumDefine.GameQuality.Low)
    end

    print("SetQualityLevel ",UnityEngine.QualitySettings.antiAliasing);
end

function DeviceManager.SetAntiAliasing(lv)
    if lv ~= nil then
        UnityEngine.QualitySettings.antiAliasing = lv;
    end
end

function DeviceManager.AdjustAntiAliasing(isEnter,setFrame)
    if isEnter then
        if this.lod == LODLevel.HIGH then
            if Application.platform == RuntimePlatform.Android  then
                --if this.GetGameQualityLv() == EnumDefine.GameQuality.Low then
                --    this.SetAntiAliasing(2);
                --else
                --    this.SetAntiAliasing(0);
                --end
                Time.fixedDeltaTime = 0.033
            else
                this.SetAntiAliasing(4);
            end
        else
            if Application.platform == RuntimePlatform.IPhonePlayer then
                this.SetAntiAliasing(4);
            else
                --if this.GetGameQualityLv() == EnumDefine.GameQuality.Low then
                --    this.SetAntiAliasing(2);
                --else
                --    this.SetAntiAliasing(0);
                --end
                Time.fixedDeltaTime = 0.033
            end
        end
    else
        Time.fixedDeltaTime = 0.02
        this.SetQualityLevel();
    end
    if setFrame ~= false then
        this.SetFrameRate();
    end
    print("AdjustAntiAliasing ",UnityEngine.QualitySettings.antiAliasing);
end

function DeviceManager.SetFrameRate()
    local frame_index = csharp.CryptoPrefs.GetInt(target_frame_rate_setkey, 0);
    if frame_index == 0 then
        Application.targetFrameRate = DeviceManager.GetBestFrameRate()
    else
        if frameConfigs[frame_index] then
            Application.targetFrameRate = frameConfigs[frame_index];
        end
    end
    if Application.targetFrameRate <= 60 and csharp.Screen.currentResolution.refreshRate > 30 and csharp.Screen.currentResolution.refreshRate <= 90 and Application.platform == RuntimePlatform.Android then
        Application.targetFrameRate = csharp.Screen.currentResolution.refreshRate;
    end
    print("Application.targetFrameRate ",Application.targetFrameRate,csharp.Screen.currentResolution.refreshRate);
end

function DeviceManager.CheckDeviceRefreshRate()
    if Application.platform == RuntimePlatform.Android then
        if this.enableFrameCheck == false then
            return;
        end
        local time = os.time();
        if time - preFrameRateLogTime >= 8 then--每隔8秒记录帧率
            CommonHelper.RecordFPSEvent();
            preFrameRateLogTime = time;
        end
        local needSetFrame = false
        if csharp.Input.touchCount > 0 then
            if time - preTouchTime >= 30 then
                needSetFrame = true;
            end
            preTouchTime = os.time();

        end
        if time - preCheckTime <= 3 and needSetFrame == false then
            return;
        end
        preCheckTime = time;
        local frame_index = csharp.CryptoPrefs.GetInt(target_frame_rate_setkey, 0);
        if CommonHelper.IsInGameScene() == false then
            if needSetFrame == true or (csharp.Application.targetFrameRate ~= csharp.Screen.currentResolution.refreshRate and csharp.Screen.currentResolution.refreshRate > 30) then
                if csharp.Screen.currentResolution.refreshRate >= 120 then
                    if frame_index == 2 then
                        csharp.Application.targetFrameRate = csharp.Screen.currentResolution.refreshRate;
                    else
                        csharp.Application.targetFrameRate = bestFrameRate;
                    end
                else
                    csharp.Application.targetFrameRate = csharp.Screen.currentResolution.refreshRate;
                end
            end
        end
        if CommonHelper.IsInGameScene() == true then
            local frame = middleFrameRate;
            --print("csharp.Application.targetFrameRate CheckDeviceRefreshRate",csharp.Application.targetFrameRate,csharp.Screen.currentResolution.refreshRate,UnityEngine.QualitySettings.vSyncCount);
            if frame_index == 2 or csharp.Screen.currentResolution.refreshRate >= 120 then
                frame = bestFrameRate;
            else
                frame = middleFrameRate;
                UnityEngine.QualitySettings.vSyncCount = 0;
            end
            if csharp.Application.targetFrameRate ~= frame then
                csharp.Application.targetFrameRate = frame;
                this.AdjustAntiAliasing(true,false);
            end
        end
        --print("csharp.Application.targetFrameRate ",csharp.Application.targetFrameRate,csharp.Screen.currentResolution.refreshRate);
    end
end

function DeviceManager.GetFrameRateIndex()
    local frame_index = csharp.CryptoPrefs.GetInt(target_frame_rate_setkey, 1);
    return frame_index
end

function DeviceManager.SetFrameIndex(index)
    csharp.CryptoPrefs.SetInt(target_frame_rate_setkey, index);
    this.SetFrameRate();
end

--检测设备解码的等级
function DeviceManager.CheckVideoCodecLevel()
    if this.vedioCodecLevel ~= nil then
        return;
    end
    if Application.platform == RuntimePlatform.Android then
        this.vedioCodecLevel = 1;
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, "VideoCodec")
        if prefab then
            local instant = FunctionUtil.newObject(prefab);
            local ele = CommonHelper.GetUIElemBinder(instant)
            this.hu_effect_go = instant
            this.videoPlayer = ele.videoPlayer
            this.videoPlayer.errorReceived = this.videoPlayer.errorReceived + function(source,message)
                this.vedioCodecLevel = 0;
                this.startDestoyTime = nil;
                logError("Vedio codec failed "..message);
                this.DestroyVideoCodec();
            end
            this.startDestoyTime = os.time();
            this.videoPlayer:Prepare()
        end
    else
        this.vedioCodecLevel = 1;
    end
end

function DeviceManager.DestroyVideoCodec()
    if this.videoPlayer and FunctionUtil.IsNil(this.hu_effect_go)==false then
        FunctionUtil.destroy(this.hu_effect_go)
        this.videoPlayer = nil
        this.hu_effect_go = nil
        GameModules.ResMgr:UnLoadPrefab(EResType.Effect, "VideoCodec")
    end
end

function DeviceManager.GetCodecLevel()
    return this.vedioCodecLevel or 1;
end

function DeviceManager.GetLOD()
    return this.lod
end

function DeviceManager.CameraAdapter(camera,is2D,gamePlayType,gamePlayMode)
    local normalDesignOrthographicSize = designOrthographicSize;
    if gamePlayMode == EnumDefine.GameModeType.TaiWan or gamePlayType == EnumDefine.GamePlayType.YouYou then
        normalDesignOrthographicSize = designOrthographicSizeForTaiWan;
    end
    if is2D then
        local screenRate =  csharp.Screen.height / csharp.Screen.width;
        local designRate = designHeight / designWidth;
        local ratio = designRate / screenRate;
        camera.orthographicSize = math.max(normalDesignOrthographicSize, normalDesignOrthographicSize / (ratio* design2DScale));
    else
        local screenRate = csharp.Screen.height / csharp.Screen.width;
        local designRate = designHeight / designWidth;

        local rate = designRate / screenRate;
        local fieldOfView = designMinFiledOfView / (rate* designScale);
        camera.fieldOfView = math.max(designMinFiledOfView, fieldOfView);
    end
    --local comp = go:GetComponent("CameraAdapter")
    --if comp ~= nil then
    --    CameraAdapter_Adapter_Fun:Call(comp)
    --end
    --
    --local game_camera_adapter_comp = go:GetComponent("GameCameraAdapter")
    --if game_camera_adapter_comp ~= nil then
    --    GameCameraAdapter_Adapter_Fun:Call(game_camera_adapter_comp)
    --end
end


function DeviceManager.Init()
    --print("DeviceManager.Init ",csharp.Screen.currentResolution.refreshRate);
    this.SetFrameRate();
    DeviceConfig.CANVASSIZE_X = DeviceManager.GetScreenWidth()
    DeviceConfig.CANVASSIZE_Y = DeviceManager.GetScreenHeight()
    log("width %s, height %s", DeviceConfig.CANVASSIZE_X, DeviceConfig.CANVASSIZE_Y)

    DeviceConfig.IS_WINDOW_CUTOUT = DeviceManager.IsDisplayCutout()
    if DeviceManager.IsSafeAreaCutoutPlatform() then
        DeviceConfig.DISPLAY_CUTOUT_VALUE = Vector3(DeviceManager.GetSafeAreaCutoutX(), 0, 0)
    end
    log("cutout %s, %s, safeArea %s, screen %sx%s, platform %s", DeviceConfig.IS_WINDOW_CUTOUT, DeviceConfig.DISPLAY_CUTOUT_VALUE.x, tostring(csharp.Screen.safeArea), csharp.Screen.width, csharp.Screen.height, tostring(Application.platform))
    --DeviceConfig.IS_WINDOW_CUTOUT = true

    --PC平台下 动态监测分辨率变化
    local platform = csharp.Application.platform
    local RuntimePlatform = csharp.RuntimePlatform
    if platform == RuntimePlatform.WindowsPlayer or platform == RuntimePlatform.OSXPlayer
     or platform == RuntimePlatform.WindowsEditor
     or platform == RuntimePlatform.LinuxPlayer
      then
        if this.check_resolution_timer ~= nil then
            this.check_resolution_timer:Stop()
        end
        this.check_resolution_timer = Timer.New(OnCheckResolutionTimer, 0.2, -1, true)
        this.check_resolution_timer:Start()
        this.pre_canvas_x = DeviceConfig.CANVASSIZE_X
        this.pre_canvas_y = DeviceConfig.CANVASSIZE_Y
    end
    this.InitLOD()
    UnityEngine.QualitySettings.skinWeights = UnityEngine.SkinWeights.FourBones

    this.target_frame_rate = csharp.PlayerPrefs.GetInt("target_frame_rate_key", EnumDefine.TargetFrameType.None)
    --初始化最开始帧率
    if this.target_frame_rate == EnumDefine.TargetFrameType.None then
        --使用推荐的
        --if this.lod >= LODLevel.MID then
        --    Application.targetFrameRate = DeviceManager.GetBestFrameRate()
        --end
    else
        --if this.target_frame_rate == EnumDefine.TargetFrameType.Frame60 then
        --    Application.targetFrameRate = DeviceManager.GetBestFrameRate()
        --end
    end
end

function DeviceManager.GetGameQualityLv()
    return csharp.PlayerPrefs.GetInt("game_quality_lv_key", EnumDefine.GameQuality.High)
end

function DeviceManager.SetGameQuality(lv,force)
    local val = csharp.PlayerPrefs.GetInt("game_quality_lv_key")
    if val == 0 or force then
        csharp.PlayerPrefs.SetInt("game_quality_lv_key", lv)
    end
end

--[[
    1:30 
    2:60
]]
function DeviceManager.SetTargetFrameRate(rate)
    if  this.target_frame_rate ~= rate then
        csharp.PlayerPrefs.SetInt("target_frame_rate_key", rate)
        if rate == EnumDefine.TargetFrameType.Frame60 then
            Application.targetFrameRate = DeviceManager.GetBestFrameRate()
        else
            if this.target_frame_rate ~= EnumDefine.TargetFrameType.None then
                Application.targetFrameRate = 30
            end
        end
        this.target_frame_rate = rate
    end
end

function DeviceManager.GetTargetFrameRate()
    return this.target_frame_rate
end


function DeviceManager.GetCurTargetFrameRate()
    if this.target_frame_rate == EnumDefine.TargetFrameType.None then
        if this.lod >= LODLevel.MID then
            return EnumDefine.TargetFrameType.Frame60
        else
            return EnumDefine.TargetFrameType.Frame30
        end
    else
        return this.target_frame_rate
    end
end

function DeviceManager.IsIpad()
    local phoneName = this.RemoveSpaceAndToLower(SystemInfo.deviceModel)
    if string.find(phoneName, "pad", 1) ~= nil then
        return true
    end
    return false
end

function DeviceManager.IsDisplayCutout()
    if this.IsSafeAreaCutoutPlatform() then
        return this.GetSafeAreaCutoutX() > 1
    end
    return false
end
--[[
    取安全区内缩，换算为画布单位(CanvasScaler 1920x1080 按高匹配)。
    Android和iOS统一使用0.65系数；系统已留黑边时safeArea覆盖渲染区域，偏移为0。
    iOS保留启动时竖屏的处理。
]]
local CUTOUT_SAFE_AREA_RATIO = 0.65
--编辑器下 Device Simulator 只模拟 Screen，不模拟 Application.platform，也走safeArea
function DeviceManager.IsSafeAreaCutoutPlatform()
    local platform = Application.platform
    return platform == RuntimePlatform.Android or platform == RuntimePlatform.IPhonePlayer or platform == RuntimePlatform.WindowsEditor or platform == RuntimePlatform.OSXEditor
end

function DeviceManager.GetSafeAreaCutoutX()
    local screen = csharp.Screen
    local safe_area = screen.safeArea
    local width = screen.width
    local height = screen.height
    if Application.platform == RuntimePlatform.Android then
        return math.max(0, safe_area.x, width - safe_area.xMax) * designHeight / height * CUTOUT_SAFE_AREA_RATIO
    end
    local inset = math.max(safe_area.x, width - safe_area.xMax, height - safe_area.yMax)
    return inset * designHeight / math.min(width, height) * CUTOUT_SAFE_AREA_RATIO
end

function DeviceManager.RemoveSpaceAndToLower(str)
    str = string.gsub(str, " ", "")
    return string.lower(str)
end



--ios由于系统权限问题暂时只有12后版本才显示
function DeviceManager.IsSupperSavePhone()
    if csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer then
        -- local deviceName = SystemInfo.deviceModel or ""
        -- local iPhone_support_save_photo = {
        --     iPhone_12_mini = "iPhone13,1",
        --     iPhone_12 = "iPhone13,2",
        --     iPhone_12_Pro = "iPhone13,3",
        --     iPhone_12_Pro_Max = "iPhone13,4",
        --     iPhone13_Mini = "iPhone14,4",
        --     iPhone13 = "iPhone14,5",
        --     iPhone_13_Pro = "iPhone14,2",
        --     iPhone_13_Pro_Max = "iPhone14,3",
        -- }
        -- for _, DeviceName in pairs(iPhone_support_save_photo) do
        --     if string.find(deviceName, DeviceName, 1) ~= nil then
        --         return true
        --     end
        -- end
        return true
    else
        return true
    end
end

-- android 模拟器判断
function DeviceManager.CheckEmulator()
    if Application.platform == RuntimePlatform.Android then
        local result = NativeBridge:NativeCallNoArgs("Emulator")
        log("check emulator %s", result)
        if result == "true" or result == "unknow" then
            return true
        end
    end
    return false
end
------------------------------------------------
function DeviceManager.GetScreen()
    return csharp.Screen
end

--获取屏幕宽
function DeviceManager.GetScreenWidth()
    return csharp.Screen.width
end

--获取屏幕高
function DeviceManager.GetScreenHeight()
    return csharp.Screen.height
end

--获取屏幕比
function DeviceManager.GetScreenRatio()
    local width = this.GetScreenWidth()
    local height = this.GetScreenHeight()
    local screenSolutionRatio = 16 / 9 -- 计算16：9的屏幕比

    local screenRatio = Vector2(1, 1)
    if (width / height) > screenSolutionRatio then
        local ratio = (width / height) / screenSolutionRatio
        screenRatio = Vector2(ratio, 1)
    end

    if (width / height) < screenSolutionRatio then
        local ratio = (height / width) / (9 / 16)
        screenRatio = Vector2(1, ratio)
    end

    return screenRatio
end

--获取屏幕边界数据
local ScreenBound
function DeviceManager.GetScreenBound()
    if ScreenBound == nil then
        ScreenBound = {}
        ScreenBound.left = 0
        ScreenBound.bottom = 0
        ScreenBound.top = this.GetScreenHeight()
        ScreenBound.right = this.GetScreenWidth()
        ScreenBound.width = this.GetScreenWidth()
        ScreenBound.height = this.GetScreenHeight()
        ScreenBound.size = Vector2(this.GetScreenWidth(), this.GetScreenHeight())
        ScreenBound.screenRatio = this.GetScreenRatio()

        ScreenBound.rateW = ScreenBound.width / designWidth
        ScreenBound.rateH = ScreenBound.height / designHeight
    end
    return ScreenBound
end

function DeviceManager.GetUIToWolrdFactor()
    local ScreenBound = DeviceManager.GetScreenBound()
    if ScreenBound.rateW > ScreenBound.rateH then
        --以高适配
        local factor = 1 + ScreenBound.rateW - ScreenBound.rateH
        return ScreenBound.width * factor, ScreenBound.height, 0.001
    else   
        --以宽适配
        local factor =  1 + ScreenBound.rateH - ScreenBound.rateW
        return ScreenBound.width, ScreenBound.height * factor, 0.001
    end
end

--[[
    以宽度为基准适配(ipad等宽屏模式)
]]
function DeviceManager.IsMatchWithWith()
    if Channel.current.ostype == const.os_type.win and Application.platform ~= RuntimePlatform.WindowsEditor then
        --window下不适配
        return
    end
    if Channel.current.ostype == const.os_type.mac or Channel.current.ostype == const.os_type.linux then
        --PC下不适配
        return
    end
    local screenRatio = DeviceManager.GetScreenRatio()
    if screenRatio.x == 1 and screenRatio.y > 1 then
        return true, screenRatio
    end
    return false, screenRatio
end

function DeviceManager.IsMatchWithWithAllPlafrom()
    local screenRatio = DeviceManager.GetScreenRatio()
    if screenRatio.x == 1 and screenRatio.y > 1 then
        return true, screenRatio
    end
    return false, screenRatio
end

--获取当前屏幕缩放比例
function DeviceManager.GetScaleAtScreenSize(rectWid, rectHei)
    local scaleFactor = math.min(csharp.Screen.width / designWidth, csharp.Screen.height / designHeight);
    local wid = rectWid * scaleFactor;
    local height = rectHei * scaleFactor;
    local radio = 1;
    if  wid < csharp.Screen.width then
        wid = UnityEngine.Screen.width;
        radio = (wid / scaleFactor)/rectWid;
    end
    if height < csharp.Screen.height then
        height = UnityEngine.Screen.height;
        radio = (height / scaleFactor)/rectHei;
    end
    return radio
end

return DeviceManager