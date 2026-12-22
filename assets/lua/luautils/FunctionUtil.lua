--[[
    一些unity方法的lua封装
]]
FunctionUtil = {}
local FunctionUtil = FunctionUtil
local GameObject = csharp.GameObject

local RectTransformUtility = UnityEngine.RectTransformUtility
function FunctionUtil.WorldToRelativeLocalPos(camera, worldPoint, relativeCamera, relativeRectTrans)
    local screenPoint = RectTransformUtility.WorldToScreenPoint(camera, worldPoint)
    local _, localPoint =
        RectTransformUtility.ScreenPointToLocalPointInRectangle(relativeRectTrans, screenPoint, relativeCamera, nil)

    return localPoint
end

function FunctionUtil.ScreenPointToLocalPointInRectangle(rectTrans, screenPoint)
    local localPos = Vector2.New(0, 0, 0)
    local b, pos = RectTransformUtility.ScreenPointToLocalPointInRectangle(rectTrans, screenPoint, GameModules.UIMgr:GetCamera(), localPos)
    return b, pos
end

-------------------------- C#接口 --------------------------
-- 判断C#对象是否为nil 统一接口
function FunctionUtil.IsNil(obj)
    return nil == obj or System.Object.Equals(obj, nil)
end

function FunctionUtil.IsLuaNil(data)
    if data == nil or data == Json.null or data == "" then
        return true
    else
        return false
    end
end

function FunctionUtil.IsReleaseAndroid()
    return true;
    --return  UnityEngine.Application.platform==UnityEngine.RuntimePlatform.Android and UnityEngine.SystemInfo.graphicsDeviceID ~= 0;
end

-- 查找对象--
function FunctionUtil.find(str)
    return GameObject.Find(str)
end

function FunctionUtil.destroy(obj)
    if not FunctionUtil.IsNil(obj) then
        GameObject.Destroy(obj)
    end
end

function FunctionUtil.newObject(prefab, parent)
    if FunctionUtil.IsNil(prefab) then
        return
    end
    local obj
    if parent then
        obj = GameObject.Instantiate(prefab, parent)
    else
        obj = GameObject.Instantiate(prefab)
    end

    if obj then
        obj.gameObject:SetActive(true)
    end
    return obj
end

--设置父类
function FunctionUtil.setParent(item, parent,isLocal)
    item.transform:SetParent(parent.transform)
    item.transform.position = Vector3.zero
    item.transform.localEulerAngles = Vector3.zero
    item.transform.localScale = Vector3.one
    if isLocal then
        item.transform.localPosition = Vector3.zero
    end
end

------------------------------------------------------------
function FunctionUtil.AudioClipToBytes(audioClip, position)
    --local samples = self.audioClip.samples
    -- local samples = position
    -- local channels = audioClip.channels
    -- channels = 1
    -- local len = samples * channels
    -- local float_data = System.Array.CreateInstance(typeof("System.Single"), len)
    -- audioClip:GetData(float_data, 0)
    -- return FunctionUtil.ConvertAudioClipDataToInt16ByteArray(float_data)
    return csharp.AudioHelper.AudioToByte(audioClip, position)
end

--临时不能热更的反射接口,后续整包可以考虑替换
local maxFloatValue = 32767
local BitConverter = System.BitConverter
function FunctionUtil.ConvertAudioClipDataToInt16ByteArray(data)
    -- require 'tolua.reflection'
    -- tolua.loadassembly("Assembly-CSharp")
    -- local BindingFlags = System.Reflection.BindingFlags
    -- --local BindingFlags = require 'System.Reflection.BindingFlags'
    -- local t = typeof(csharp.AudioHelper)
    -- local func = tolua.gettypemethod(t, "ConvertAudioClipDataToInt16ByteArray", BindingFlags.NonPublic | BindingFlags.Static, nil, {typeof('System.Single[]')}, nil)
    -- --local func = tolua.gettypemethod(t, "ConvertAudioClipDataToInt16ByteArray", BindingFlags.NonPublic | BindingFlags.Static)
    -- local bytes = func:Call(data) 
    -- return bytes
    return csharp.AudioHelper.ConvertAudioClipDataToInt16ByteArray(data)
end

function FunctionUtil.Convert16BitByteArrayToAudioClipData(bytes)
    
    local len = bytes.Length
    -- local size = len
    -- local byte_buffer = csharp.ByteBuffer.New()
    -- byte_buffer:WriteInt(size)
    -- byte_buffer:WriteBytes(bytes)

    -- require 'tolua.reflection'
    -- tolua.loadassembly("Assembly-CSharp")
    -- local BindingFlags = System.Reflection.BindingFlags
    -- local t = typeof(csharp.AudioHelper)
    -- local types = {typeof('System.Byte[]'), typeof('System.Int32'), typeof('System.Int32')}
    -- local func = tolua.gettypemethod(t, "Convert16BitByteArrayToAudioClipData", BindingFlags.NonPublic | BindingFlags.Static, nil, types, nil)
    -- return func:Call(byte_buffer:ToBytes(), 0, len)
    return csharp.AudioHelper.Convert16BitByteArrayToAudioClipDataNoLen(bytes, 0, len)
end


function FunctionUtil.BytesToBase64String(bytes)
    -- require 'tolua.reflection'
    -- tolua.loadassembly("Assembly-CSharp")
    -- local BindingFlags = System.Reflection.BindingFlags
    -- local t =  typeof("System.Convert")
    -- local types = {typeof('System.Byte[]')}
    -- local func = tolua.gettypemethod(t, "ToBase64String", BindingFlags.Public | BindingFlags.Static, nil, types, nil)
    -- return func:Call(bytes)
    return csharp.Util.BytesToBase64String(bytes)
end

function FunctionUtil.Base64StringToBytes(str)
    -- require 'tolua.reflection'
    -- tolua.loadassembly("Assembly-CSharp")
    -- local BindingFlags = System.Reflection.BindingFlags
    -- local t =  typeof("System.Convert")
    -- local types = {typeof('System.String')}
    -- local func = tolua.gettypemethod(t, "FromBase64String", BindingFlags.Public | BindingFlags.Static, nil, types, nil)
    -- return func:Call(str)
    return csharp.Util.Base64StringToBytes(str)
end

function FunctionUtil.ClearWebSocket()
    local BindingFlags = System.Reflection.BindingFlags
    local bitor = BindingFlags.SetProperty | BindingFlags.GetProperty | BindingFlags.Instance  | BindingFlags.NonPublic

    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")
    
    local NetworkManager_t = typeof("GameFrame.NetworkManager")
    local channel_field = tolua.getfield(NetworkManager_t, "channel", bitor)
    local channel = channel_field:Get(csharp.networkMgr)
    if channel == nil then
        return
    end

    local WebSocketChannel_t = typeof("WebSocketChannel")
    local readCallback_field = tolua.getfield(WebSocketChannel_t, "readCallback", bitor)
    readCallback_field:Set(channel, nil)
    log("ClearWebSocket")
end

function FunctionUtil.FixWPacketCacheSize()
    local BindingFlags = System.Reflection.BindingFlags
    local bitor = BindingFlags.SetProperty | BindingFlags.GetProperty | BindingFlags.Static  | BindingFlags.NonPublic

    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")

    local t =  typeof(GameFrame.WPacket)
    local cacheBytes_field = tolua.getfield(t, "cacheBytes", bitor)

    local byte_t = typeof("System.Byte")
    local bytes = System.Array.CreateInstance(byte_t, 8 * 1024 * 1024)
    cacheBytes_field:Set(nil, bytes)
end

function FunctionUtil.split2(input, delimiter)
    if type(delimiter) ~= "string" or #delimiter <= 0 then
        return
    end
    local start = 1
    local arr = {}
    while true do
        local pos = string.find(input, delimiter, start, true)
        if not pos then
            break
        end
        if start ~= pos then
            table.insert (arr, string.sub (input, start, pos - 1))
        end
        start = pos + string.len (delimiter)
    end
    table.insert (arr, string.sub (input, start))
    
    return arr
end

-- --[[
--     记录，在firebase后台查看 相关异常的时候会输出
-- ]]
-- function FunctionUtil.FirebaseCrashlyticsLog(logStr)
--     require 'tolua.reflection'
--     tolua.loadassembly("Firebase.Crashlytics")

--     local BindingFlags = System.Reflection.BindingFlags

--     local Crashlytics_t = typeof("Firebase.Crashlytics.Crashlytics")
--     local types = {typeof('System.String')}
--     local func = tolua.gettypemethod(Crashlytics_t, "Log", BindingFlags.Public | BindingFlags.Static, nil, types, nil)
--     func:Call(logStr)
-- end

-- --[[
--     记录logError
-- ]]
-- function FunctionUtil.FirebaseCrashlyticsLogException(errorStr)
--     require 'tolua.reflection'
--     tolua.loadassembly("Firebase.Crashlytics")

--     local BindingFlags = System.Reflection.BindingFlags

--     local Crashlytics_t = typeof("Firebase.Crashlytics.Crashlytics")
--     local Exception_t = typeof('System.Exception')
--     local Exception_ctor = tolua.getconstructor(Exception_t, typeof('System.String'))
--     local exception = Exception_ctor:Call(errorStr)
--     local types = {Exception_t}
--     local func = tolua.gettypemethod(Crashlytics_t, "LogException", BindingFlags.Public | BindingFlags.Static, nil, types, nil)
--     func:Call(exception)
-- end

-- function FunctionUtil.FirebaseCrashlyticsSetUserId(identifier)
--     require 'tolua.reflection'
--     tolua.loadassembly("Firebase.Crashlytics")

--     local BindingFlags = System.Reflection.BindingFlags

--     local Crashlytics_t = typeof("Firebase.Crashlytics.Crashlytics")
--     local types = {typeof('System.String')}
--     local func = tolua.gettypemethod(Crashlytics_t, "SetUserId", BindingFlags.Public | BindingFlags.Static, nil, types, nil)
--     func:Call(identifier)
-- end

function FunctionUtil.GetSpineAnimationName(obj)
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")
    local Animation_t = typeof("Spine.Animation")
    local property = tolua.getproperty(Animation_t, "Name")
    local name = property:Get(obj, nil)
    property:Destroy()

    return name
end

function FunctionUtil.GetSpineAnimationDuration(obj)
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")
    local Animation_t = typeof("Spine.Animation")
    local property = tolua.getproperty(Animation_t, "Duration")
    local duration = property:Get(obj, nil)
    property:Destroy()

    return duration
end

function FunctionUtil.GetSpineAnimationDuration2(animtion_state, animation_name)
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")
    local AnimationStateData_t = typeof("Spine.AnimationStateData")
    local SkeletonData_t = typeof("Spine.SkeletonData")
    local Animation_t = typeof("Spine.Animation")
   

    local SkeletonData_property = tolua.getproperty(AnimationStateData_t, 'SkeletonData')
    local skeletonData = SkeletonData_property:Get(animtion_state.Data, nil)

    local FindAnimation_fun = tolua.getmethod(SkeletonData_t, 'FindAnimation', typeof('System.String'))
    local animation = FindAnimation_fun:Call(skeletonData, animation_name)
    if animation == nil then
        return
    end
    local Duration_property = tolua.getproperty(Animation_t, 'Duration')
    local duration = Duration_property:Get(animation, nil)

    Duration_property:Destroy()
    SkeletonData_property:Destroy()
    FindAnimation_fun:Destroy()

    return duration
end

local assetbundle_mgr
local IsBundleLoaded_fun
local getSortedDependencies;
function FunctionUtil.IsBundleLoaded(assetBundleName)
    local BindingFlags = System.Reflection.BindingFlags
    local bitor = BindingFlags.Instance  | BindingFlags.NonPublic

    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")

    if assetbundle_mgr == nil then
        local ResourceManager_t = typeof("GameFrame.ResourceManager")
        bitor = BindingFlags.Instance  | BindingFlags.NonPublic | BindingFlags.GetProperty | BindingFlags.SetProperty
        local mABMgr_field = tolua.getfield(ResourceManager_t, "mABMgr", bitor)
        assetbundle_mgr = mABMgr_field:Get(csharp.ResourceMgr)
        mABMgr_field:Destroy()
    end

    if IsBundleLoaded_fun == nil then
        local AssetBundleManager_t = typeof("GameBase.AssetBundleManager")
        bitor = BindingFlags.Instance  | BindingFlags.Public
        IsBundleLoaded_fun = tolua.getmethod(AssetBundleManager_t, 'IsBundleLoaded', typeof('System.String'))
    end
    
    local is_loaded = IsBundleLoaded_fun:Call(assetbundle_mgr, assetBundleName)
    
    return is_loaded
end

--[[
    Base 和 Spine 两套 manifest 共用 C# 里同一个静态依赖缓存 AssetBundleHelper.sDependenciesCache，
    它只按包名做 key。两套产物里存在同名但依赖不同的包（例如 uiblur_current 材质包），
    先被哪一套查过，另一套就会拿到错误的依赖表，导致该加载的 shader 包没加载、该计数的没计数。
    对策：凡是走 Spine 类型的加载、卸载、依赖查询，前后各清一次缓存，让两种类型都只按自己的 manifest 计算。
    缓存只是 GetAllDependencies 的备忘录，清掉不影响正确性，Base 下次查询会重算。
]]
local clearCacheDependencies
local clearCacheDependenciesFailed = false
function FunctionUtil.ClearCacheDependencies()
    if clearCacheDependenciesFailed then
        return
    end
    local ok, err = pcall(function()
        if clearCacheDependencies == nil then
            require 'tolua.reflection'
            tolua.loadassembly("Assembly-CSharp")
            local AssetBundleHelper_t = typeof("GameBase.AssetBundleHelper")
            clearCacheDependencies = tolua.getmethod(AssetBundleHelper_t, 'ClearCacheDependencies')
        end
        clearCacheDependencies:Call()
    end)
    if not ok then
        clearCacheDependenciesFailed = true
        logError("FunctionUtil.ClearCacheDependencies failed: %s", tostring(err))
    end
end

function FunctionUtil.IsSpineResType(resType)
    --EResType 定义在 Modules/Resource/ResourceManager.lua，Game.Start 之前可能还没加载
    return EResType ~= nil and resType == EResType.Spine
end

--needGuard 为真时在 fn 前后各清一次依赖缓存，否则直接透传
local function callWithDepGuard(needGuard, fn, ...)
    if not needGuard then
        return fn(...)
    end
    FunctionUtil.ClearCacheDependencies()
    local ret = table.pack(fn(...))
    FunctionUtil.ClearCacheDependencies()
    return table.unpack(ret, 1, ret.n)
end

--csharp.ResourceMgr:LoadPrefab 的替代入口，Spine 类型自动带缓存保护
function FunctionUtil.LoadPrefabWithDepGuard(resType, name)
    local isSpine = FunctionUtil.IsSpineResType(resType)
    local prefab = callWithDepGuard(isSpine, function()
        return csharp.ResourceMgr:LoadPrefab(resType, name)
    end)
    if isSpine then
        --皮肤 spine 可能刚把 Spine 目录的 shader 包带进内存，趁它在内存时给它常驻计数
        FunctionUtil.PinSpineShaderBundle()
    end
    return prefab
end

--csharp.ResourceMgr:UnLoadWithCount 的替代入口，Spine 类型自动带缓存保护
function FunctionUtil.UnLoadWithDepGuard(resType, name, count)
    return callWithDepGuard(FunctionUtil.IsSpineResType(resType), function()
        csharp.ResourceMgr:UnLoadWithCount(resType .. "/" .. name, count or 1)
    end)
end

--[[
    shader 包常驻。
    Base 和 Spine 两套产物里 uiblur_current 材质包同名但依赖不同：Base 副本引用 assets_rawres_shader，
    Spine 副本引用 assets_rawres_shader_maskeduiblur。mLoadedBundles 按名字去重，谁先加载就都用谁的副本，
    但两边持有者只给自己那个 shader 包计数，另一边的 shader 包一旦被 LRU 淘汰，驻留的材质就变成
    Hidden/InternalErrorShader（粉屏）。让这两个 shader 包的引用计数永远不归零即可，不依赖哪个副本驻留。
    加计数只用导出的接口：Base 走 LoadAsset 同步 +1；Spine 走 LoadBundleAsync，但只在包已在内存时调，
    此时它只是 ++RefCount 立即返回，不会发起异步请求。两者都没有配对的卸载。
]]
local BASE_SHADER_BUNDLE_PATH = "Assets/RawRes/shader"          --对应包名 assets_rawres_shader
local SPINE_SHADER_BUNDLE = "assets_rawres_shader_maskeduiblur"  --只存在于 Spine 目录
local baseShaderPinned = false
local spineShaderPinned = false

--Base 的 shader 文件夹包：LoadAsset(path, name, false) 的包名就是 path，同步加载，+1 永不归还
function FunctionUtil.PinBaseShaderBundle()
    if baseShaderPinned or not AppInfo.UpdateMode then
        return
    end
    csharp.ResourceMgr:LoadAsset(BASE_SHADER_BUNDLE_PATH, "MaskedUIBlur", false)
    baseShaderPinned = true
end

--[[
    Spine 的 MaskedUIBlur 单包。导出接口里只有 LoadBundleAsync 能按包名加 Spine 类型加载，
    但它在包已经在内存时只是 ++RefCount 立即返回，不会发起任何异步请求。
    因此只在包已在内存时调用（皮肤 spine 加载完之后），效果等同于同步加一次永不归还的计数。
]]
function FunctionUtil.PinSpineShaderBundle()
    if spineShaderPinned or not AppInfo.UpdateMode then
        return
    end
    if not FunctionUtil.IsBundleLoaded(SPINE_SHADER_BUNDLE) then
        return
    end
    csharp.ResourceMgr:LoadBundleAsync(SPINE_SHADER_BUNDLE, GameFrame.ResDownloadType.Spine)
    spineShaderPinned = true
end

function FunctionUtil.GetSortedDependencies(assetBundleName,type)
    if getSortedDependencies == nil then
        require 'tolua.reflection'
        tolua.loadassembly("Assembly-CSharp")
        local AssetBundleHelper_t = typeof("GameBase.AssetBundleHelper")
        getSortedDependencies = tolua.getmethod(AssetBundleHelper_t, 'GetSortedDependencies', typeof('System.String'), typeof('GameFrame.ResDownloadType'))
    end
    if type == nil then
        type = GameFrame.ResDownloadType.Base;
    end
    return callWithDepGuard(type == GameFrame.ResDownloadType.Spine, function()
        return getSortedDependencies:Call(assetBundleName,type)
    end)
end

function FunctionUtil.GetCanvasGroupAlphaProperty()
    require 'tolua.reflection'
    --tolua.loadassembly("Assembly-CSharp")
    tolua.loadassembly("UnityEngine.UIModule")
    local CanvasGroup_t = typeof("UnityEngine.CanvasGroup")
    local property = tolua.getproperty(CanvasGroup_t, "alpha")
    --local duration = property:Set(obj, alpha)
    --property:Destroy()

    return property
end

function FunctionUtil.SetCanvasGroupAlpha(obj, alpha)
    require 'tolua.reflection'
    --tolua.loadassembly("Assembly-CSharp")
    tolua.loadassembly("UnityEngine.UIModule")
    local CanvasGroup_t = typeof("UnityEngine.CanvasGroup")
    local property = tolua.getproperty(CanvasGroup_t, "alpha")
    property:Set(obj, alpha, nil)
    property:Destroy()
end

function FunctionUtil.SetCanvasGroupBlocksRaycasts(obj, blocksRaycasts)
    require 'tolua.reflection'
    --tolua.loadassembly("Assembly-CSharp")
    tolua.loadassembly("UnityEngine.UIModule")
    local CanvasGroup_t = typeof("UnityEngine.CanvasGroup")
    local property = tolua.getproperty(CanvasGroup_t, "blocksRaycasts")
    property:Set(obj, blocksRaycasts, nil)
    property:Destroy()
end

function FunctionUtil.GetCanvasGroupBlocksRaycasts(obj)
    require 'tolua.reflection'
    --tolua.loadassembly("Assembly-CSharp")
    tolua.loadassembly("UnityEngine.UIModule")
    local CanvasGroup_t = typeof("UnityEngine.CanvasGroup")
    local property = tolua.getproperty(CanvasGroup_t, "blocksRaycasts")
    local blocksRaycasts = property:Get(obj, nil)
    property:Destroy()

    return blocksRaycasts
end

function FunctionUtil.SetOutLineColor(obj, color)
    require 'tolua.reflection'
    tolua.loadassembly("UnityEngine.UI")
    local ShadowCmp = typeof("UnityEngine.UI.Shadow")
    local property = tolua.getproperty(ShadowCmp, "effectColor")
    property:Set(obj, color,nil)
    property:Destroy()
end

--设置slot的alpha 值
function FunctionUtil.SetSoltAlpha(obj,alpha)
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")
    local Slot = typeof("Spine.Slot")
    local property = tolua.getproperty(Slot, "A")
    property:Set(obj, alpha,nil)
    property:Destroy()
end

--设置CameraAdapter Rect
function FunctionUtil.SetCameraAdapterRect(obj,rect)
    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")
    local CameraAdapter = typeof("CameraAdapter")
    local field = tolua.getfield(CameraAdapter, "startRect")
    field:Set(obj, rect)
    field:Destroy()
end

--设置CameraAdapter isKeepViewX
function FunctionUtil.SetCameraAdapterKeepX(obj,flag)
    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")
    local CameraAdapter = typeof("CameraAdapter")
    local field = tolua.getfield(CameraAdapter, "isKeepViewX")
    field:Set(obj, flag)
    field:Destroy()
end

function FunctionUtil.SetCameraAdapterKeepRect(obj,flag)
    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")
    local CameraAdapter = typeof("CameraAdapter")
    local field = tolua.getfield(CameraAdapter, "isUpdateViewRect")
    field:Set(obj, flag)
    field:Destroy()
end

---help ! keepAnimatorStateOnDisable
function FunctionUtil.SetKeepAnimatorStateOnDisable(obj,flag)
    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")
    local Animator = typeof(csharp.Animator)
    local property = tolua.getproperty(Animator, "keepAnimatorStateOnDisable")
    property:Set(obj, flag,nil)
    property:Destroy()
end

function FunctionUtil.SetNavMode(nav,mode)
    require 'tolua.reflection'
    tolua.loadassembly("UnityEngine.UI")
    local Navigation = typeof("UnityEngine.UI.Navigation")
    local property = tolua.getproperty(Navigation, "mode")
    local ModeEnum = typeof("UnityEngine.UI.Navigation+Mode")
    local back_mode = System.Enum.ToObject(ModeEnum, mode)
    property:Set(nav, back_mode,nil)
    property:Destroy()
end

function FunctionUtil.CreateMultSkins(ins_name,skin_list)
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")
    local SkinClass = typeof("Spine.Skin")
    local ctor_func = tolua.getconstructor(SkinClass, typeof('System.String'))
    local ins = ctor_func:Call(ins_name)
    local func = tolua.getmethod(SkinClass, 'AddSkin', SkinClass)
    for k,skin in pairs(skin_list or {}) do
        func:Call(ins,skin)
    end
    ctor_func:Destroy()
    func:Destroy()
    return ins
end

function FunctionUtil.GetSpineSkins(skeletonData,name_list)
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")
    local SkeletonData = typeof("Spine.SkeletonData")
    local findfunc = tolua.getmethod(SkeletonData, 'FindSkin', typeof('System.String'))
    local skins = {}
    for k,name in pairs(name_list or {}) do
        local skin = findfunc:Call(skeletonData, name)
        if skin then
            table.insert(skins,skin)
        end
    end
    findfunc:Destroy()
    return skins
end


function FunctionUtil.SetMix(animationState,fromName, toName,duration)
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")
    local AnimationStateData_t = typeof("Spine.AnimationStateData")
    local SetMix_fun = tolua.getmethod(AnimationStateData_t, 'SetMix', typeof('System.String'), typeof('System.String'), typeof('System.Single'))
    SetMix_fun:Call(animationState.Data, fromName, toName,duration)
    SetMix_fun:Destroy()
    return
end

function FunctionUtil.GetSoundMgrAudioSourceById(id)
    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")
    local BindingFlags = System.Reflection.BindingFlags
    local SoundManagerType = typeof("GameFrame.SoundManager")
    local filed = tolua.getfield(SoundManagerType, "_sourceIdToSourceDic", BindingFlags.NonPublic | BindingFlags.Instance)
    local sourceIdToSourceDic = filed:Get(csharp.soundMgr)  
    filed:Destroy()
    return sourceIdToSourceDic:get_Item(id)
end


return FunctionUtil
