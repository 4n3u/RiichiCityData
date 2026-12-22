csharp = {}
local this = csharp

--DOTWEEN
this.DOTween = DG.Tweening.DOTween
this.Ease = DG.Tweening.Ease
this.RotateMode = DG.Tweening.RotateMode
this.LoopType = DG.Tweening.LoopType
this.PathType = DG.Tweening.PathType
this.PathMode = DG.Tweening.PathMode

--UnityEngine
this.Application = UnityEngine.Application
this.Input = UnityEngine.Input
this.KeyCode = UnityEngine.KeyCode
this.Cursor = UnityEngine.Cursor
this.CursorMode = UnityEngine.CursorMode
this.PlayerPrefs = UnityEngine.PlayerPrefs
this.Screen = UnityEngine.Screen
this.RuntimePlatform = UnityEngine.RuntimePlatform
this.Cursor = UnityEngine.Cursor
this.CursorMode = UnityEngine.CursorMode
this.SystemInfo = UnityEngine.SystemInfo
this.WWW = UnityEngine.WWW
this.GameObject = UnityEngine.GameObject
this.SceneManager = UnityEngine.SceneManagement.SceneManager
this.Animator = UnityEngine.Animator
this.Camera = UnityEngine.Camera
this.UnityWebRequest = UnityEngine.Networking.UnityWebRequest
this.NetworkReachability = UnityEngine.NetworkReachability
this.RenderTexture = UnityEngine.RenderTexture
this.EventSystem = UnityEngine.EventSystems.EventSystem
this.SpriteRenderer = UnityEngine.SpriteRenderer
this.ScreenCapture = UnityEngine.ScreenCapture
this.DateTime = System.DateTime
this.TimeSpan = System.TimeSpan
this.TimeZone = System.TimeZone
this.SystemLanguage = UnityEngine.SystemLanguage
this.File = System.IO.File
this.Touch = UnityEngine.Touch
this.TouchPhase = UnityEngine.TouchPhase
this.InputField = UnityEngine.UI.InputField
--this.ContentType = this.InputField.ContentType
this.RectTransformUtility = UnityEngine.RectTransformUtility
this.AudioClip = UnityEngine.AudioClip

this.Util = GameFrame.Util
this.UEncrypt = GameFrame.UEncrypt
this.DESEncrypt = GameFrame.DESEncrypt
this.AppConst = GameFrame.AppConst
this.LuaHelper = GameFrame.LuaHelper
this.ByteBuffer = GameFrame.ByteBuffer
this.GetTimeString = GameFrame.Util.GetTimeString
this.gameMgr = GameFrame.LuaHelper.GetGameManager()
this.soundMgr = GameFrame.LuaHelper.GetSoundManager()
this.networkMgr = GameFrame.LuaHelper.GetNetManager()
this.ResourceMgr = GameFrame.LuaHelper.GetResourceManager()
this.luaMgr = GameFrame.LuaHelper.GetLuaManager()
this.EffectMgr = GameFrame.GameModules.EffectMgr
this.NativeBridge = GameFrame.NativeBridge
this.UpdateManager = GameFrame.UpdateManager
this.CryptoPrefs = GameFrame.CryptoPrefs
this.UIUtility = GameFrame.UIUtility
this.AsynLoadSceneGlobe = GameFrame.AsynLoadSceneGlobe
this.Download = GameFrame.Download
this.AssetsDownload = GameFrame.AssetsDownload
this.ObjPoolMgr = GameFrame.GameModules.ObjPoolMgr
this.LuaDataBinderComp = LuaDataBinderComp
this.EventHandlerComp = EventHandlerComp
this.CameraLookAt = CameraLookAt
this.GlobalPointHanderComp = GlobalPointHanderComp
this.ScreenCaptureComp = ScreenCaptureComp
this.IAPMgr = GameFrame.GameModules.IAPMgr
this.AnimEventTrigger = AnimEventTrigger
this.UIBlurBg = UIBlurBg
this.ButtonPointDown = ButtonPointDown
this.AudioHelper = AudioHelper
this.Microphone = UnityEngine.Microphone

--sdk
this.AppleAuthManager = AppleAuth.AppleAuthManager
this.LoginSdkManager = GameFrame.LoginSdkManager
this.LoginSdkMgr = GameFrame.GameModules.LoginSdkMgr
this.FaceBookSdk = GameFrame.FaceBookSdk
this.FB = Facebook.Unity.FB
this.FireBaseManager = GameFrame.GameModules.FireBaseMgr
this.LineSdkMgr = GameFrame.LineSdkMgr
this.ByteBuffer = GameFrame.ByteBuffer
this.AppMain = GameFrame.AppMain
--twitter
this.Twitter = TwitterKit.Unity.Twitter
this.FB = Facebook.Unity.FB
-- Adjust 的绑定不在本表里, 统一走 Helper/AdjustAdapter.lua。
-- 该模块内部按包版本分流: 老包取 com.adjust.sdk 命名空间, 新包走裸全局 AdjustBridge。
-- 本文件在启动期由 Main.lua 直接 require, 这里不碰 com 顶层表也就没有崩溃风险。

--音乐
csharp.Koreographer = SonicBloom.Koreo.Koreographer
--helper
this.XChartHelper = XChartHelper

-- this.PoolManager = PathologicalGames.PoolManager
-- this.PrefabPool = PathologicalGames.PrefabPool

this.DebugTools = DebugTools

this.FirebaseAnalytics = Firebase.Analytics.FirebaseAnalytics
this.RegexHypertext = Hypertext.RegexHypertext
this.HyperlinkText = HyperlinkText

return csharp