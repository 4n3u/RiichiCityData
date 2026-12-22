--[[
--]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local LoginResourceLoadManager = require "UIView.Login.LoginResourceLoadMgr"
local cjson = require "cjson"
local csharp = csharp
local Application = csharp.Application
local RuntimePlatform = csharp.RuntimePlatform
---@class LoginView
local M = class(UIViewBase)
local CryptoPrefs = csharp.CryptoPrefs

local first_login = true
local twitter_login_data_key = "twitter_login_data_key"
local login_select_agree_key = "login_select_agree_key"

local line_login_data_key = "line_login_data_key"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"

local needReturnFlag = csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer or csharp.Application.isEditor or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer
local UnityDownloadComp = GameFrame.Download.UnityDownloadComp

local BASE_WEIGHT = 2462
local BASE_HEIGHT = 1440
local MAX_ADJUST_COUNT = 5;
function M:ctor()


end


-- 启动事件--
function M:OnInit(obj)
    self.isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.hallPopModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
    self.timerTable = TimerTable.new()
    self.inputTimerTable = TimerTable.new()
    self.loginResourceLoadManager = LoginResourceLoadManager.new();
    self.loginResourceLoadManager:Init(self)
    local uiElemsBinder = self.uiElemsBinder
    self.getAdidCount = 0;
    self.getAdidSuccess = false;
    if csharp.AppleAuthManager.IsCurrentPlatformSupported then
        csharp.LoginSdkManager.OnAppleReLogin = function(code)
            self:OnAppleReLogin(code)
        end
        csharp.LoginSdkManager.OnAppleSuccess = function(appleUserId, credential)
            self:OnAppleSuccess(appleUserId, credential)
        end
        csharp.LoginSdkManager.OnAppleLastLoginSuccess = function(appleUserId, IdentityToken)
            self:OnAppleLastLoginSuccess(appleUserId, IdentityToken)
        end
    end

    local select_agree = CryptoPrefs.GetInt(login_select_agree_key, 1)
    -- 默认勾选
    self.agree_toggle = UIToggleComp.new(uiElemsBinder.agreeCheck, select_agree == 1, nil, function(is_select)
        if is_select then
            CryptoPrefs.SetInt(login_select_agree_key, 1)
            CommonHelper.GameFlowLog("login_privacyterms_of_service_agree");
        else
            CryptoPrefs.SetInt(login_select_agree_key, 0)
            CommonHelper.GameFlowLog("login_privacyterms_of_service_dissagree");
        end
    end)
    self.gmElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.gmPanel)
    self.platform1Binder = CommonHelper.GetUIElemBinder(uiElemsBinder.platform1)
    self.platform2Binder = CommonHelper.GetUIElemBinder(uiElemsBinder.platform2)
    self.emailBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.emailNode)
    --保存device id 方便后续添加白名单
    self.gmElemsBinder.passwordInput.text = NativeHelper.GetDeviceId()

    self.buttonPointDown = uiElemsBinder.titleTxt.gameObject:GetComponent("ButtonPointDown")
    self.buttonPointDown.onPressUp = function(elapseTime)
        self:OnOutBtnPressUp(elapseTime)
    end

    CommonHelper.GameLogShowView(EnumDefine.LogViewID.Login, first_login)
    first_login = false
    uiElemsBinder.test_tips:SetActive(AppInfo.Environment ~= EnvType.PROD)
    AppInfo.disableNetSelect = csharp.CryptoPrefs.GetInt("disableNetSelect", 0);
    if AppInfo.disableNetSelect == 1 then
        uiElemsBinder.netSelectBtn:SetActive(false);
    else
        uiElemsBinder.netSelectBtn:SetActive(true);
    end
    --if AppInfo.Channel == ChannelName.stove then
    --    uiElemsBinder.lanSelectBtn:SetActive(false);
    --else
    --    uiElemsBinder.lanSelectBtn:SetActive(true);
    --end
    --CommonHelper.StrenchUIPlane(uiElemsBinder.spineBg, 1, 1)
    --只有高度适配的情况下才缩放（资源长度是比较长的）
    -- local screenRatio = DeviceManager.GetScreenRatio()
    -- if screenRatio.x < screenRatio.y then
    --     local ratio = screenRatio.y * 0.9
    --     if ratio < 1 then
    --         ratio = 1
    --     end
    --     uiElemsBinder.spineBg.transform.localScale = Vector3(ratio, ratio, 1)
    -- end

    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        self.spine_bg_pos = Vector3.New(0, 0, 0)
        FixedUpdateBeat:Add(self.OnAcceleration, self)
        --if Channel.current.ostype == const.os_type.android then
        --    local uid = AdjustAdapter.GetAdid();
        --    CommonHelper.GameFlowLog("login_main_guest_device_id_android", uid, NativeHelper.GetDeviceId(), "");
        --end
    else
        --local uid = CommonHelper.GetUniqueDeviceId();
        --CommonHelper.GameFlowLog("login_main_guest_device_id", uid, NativeHelper.GetDeviceId(), "");
    end

    if self.isPcPlatform then
        self.eventSystem = csharp.EventSystem.current
        UpdateBeat:Add(self.OnKeyCodeUpdate, self)
    end
    ---初始获取adjustid
    AdjustAdapter.GetAdid();
end

function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.autoLoginBtn, self:GetClickLoginCB(self.OnClickAutoLogin, nil))
    UITools.AddSelfButtonClick(self, uiElemsBinder.registTxt, self:GetClickLoginCB(self.OnClickEmailRegist, EnumDefine.LogBtnID.EmailRegist))
    UITools.AddSelfClickHandle(self, uiElemsBinder.forgetTxt, self.OnClickFindPassword)

    local platform1Binder = self.platform1Binder
    UITools.AddSelfClickHandle(self, platform1Binder.visitorBtn, self:GetClickLoginCB(self.OnVisitorLogin, EnumDefine.LogBtnID.LoginGuest))
    UITools.AddSelfClickHandle(self, platform1Binder.signInWithAppleButton, self:GetClickLoginCB(self.OnSignWithApple, EnumDefine.LogBtnID.LoginApple))
    UITools.AddSelfClickHandle(self, platform1Binder.facebookLoginBtn, self:GetClickLoginCB(self.OnClickFaceBookLogin, EnumDefine.LogBtnID.LoginFaceBook))
    UITools.AddSelfClickHandle(self, platform1Binder.lineLoginBtn, self:GetClickLoginCB(self.OnClickLineLogin, EnumDefine.LogBtnID.LoginLine))
    UITools.AddSelfClickHandle(self, platform1Binder.googleLoginBtn, self:GetClickLoginCB(self.OnClickGoogleLogin, EnumDefine.LogBtnID.LoginGoogle))
    UITools.AddSelfClickHandle(self, platform1Binder.twitterLoginBtn, self:GetClickLoginCB(self.OnClickTwitterLogin, EnumDefine.LogBtnID.LoginTwitter))
    UITools.AddSelfClickHandle(self, platform1Binder.emailLoginBtn, self.OnClickToEmailBtn)

    local platform2Binder = self.platform2Binder
    UITools.AddSelfClickHandle(self, platform2Binder.steamLoginButton, self:GetClickLoginCB(self.OnClickSteamLogin, EnumDefine.LogBtnID.LoginSteam))
    UITools.AddSelfClickHandle(self, platform2Binder.stoveLoginButton, self:GetClickLoginCB(self.OnClickStoveLogin, EnumDefine.LogBtnID.LoginStove))
    UITools.AddSelfClickHandle(self, platform2Binder.visitorBtn, self:GetClickLoginCB(self.OnVisitorLogin, EnumDefine.LogBtnID.LoginGuest))
    UITools.AddSelfClickHandle(self, platform2Binder.emailLoginBtn, self.OnClickToEmailBtn)

    local emailBinder = self.emailBinder
    UITools.AddSelfClickHandle(self, emailBinder.emailRegistBtn, self:GetClickLoginCB(self.OnClickEmailRegist, EnumDefine.LogBtnID.EmailRegist))
    UITools.AddSelfClickHandle(self, emailBinder.emailLoginBtn, self:GetClickLoginCB(self.OnClickEmailLogin, EnumDefine.LogBtnID.EmailRegist))
    UITools.AddSelfClickHandle(self, emailBinder.eyeAccountBtn, self.OnClickEyeAccountBtn)
    UITools.AddSelfClickHandle(self, emailBinder.eyePasswordBtn, self.OnClickEyePasswordBtn)
    UITools.AddSelfInputValueChangeHandle(self, emailBinder.passwordInput.gameObject, self.OnPasswordInputChange)
    UITools.AddSelfClickHandle(self, emailBinder.forgetPassword.gameObject, self.OnClickFindPassword)
    UITools.AddSelfButtonClick(self, emailBinder.closeBtn, self.OnClickEmailClose)

    UITools.AddSelfButtonClick(self, emailBinder.accountInputBtn, self.accountInputBtn)
    UITools.AddSelfButtonClick(self, emailBinder.passwordInputBtn, self.passwordInputBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.agreeTxt.gameObject, self.OnClickAgreement)
    UITools.AddSelfClickHandle(self, uiElemsBinder.privateTxt.gameObject, self.OnClickPrivacy)
    UITools.AddSelfClickHandle(self, uiElemsBinder.comUsBtn, self.OnClickComUs)
    UITools.AddSelfClickHandle(self, uiElemsBinder.switchBtn, self.OnClickSwitch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.netSelectBtn, self.OnClickNetSelect)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lanSelectBtn, self.OnClickLanSelect)
    UITools.AddSelfClickHandle(self, uiElemsBinder.repairBtn, self.OnRepairBtn)

    local gmElemsBinder = self.gmElemsBinder
    UITools.AddSelfClickHandle(self, gmElemsBinder.versionInputBtn, self.OnClickVersionBtn)
    UITools.AddSelfClickHandle(self, gmElemsBinder.serverInputBtn, self.ShowServerIPPanel)
    UITools.AddSelfClickHandle(self, gmElemsBinder.gmInputBtn, self.ShowGMIPPanel)
    UITools.AddSelfClickHandle(self, gmElemsBinder.passwordInputBtn, self.ShowGMPanel)
    UITools.AddSelfClickHandle(self, gmElemsBinder.cleanCache, self.ClearCache);
    UITools.AddSelfClickHandle(self, gmElemsBinder.enableNetSelect, self.EnableNetSelect);
    if gmElemsBinder.tabs then
        local tabs = MultiToggleComp.new(gmElemsBinder.tabs, 1, { Color.New(0, 0, 0, 1), Color.New(0, 0, 0, 1) }, self.OnChangeSvrTab, self)
    end

    UITools.AddSelfInputValueChangeHandle(self, gmElemsBinder.serverInput.gameObject, self.ChangeServer)
    UITools.AddSelfInputValueChangeHandle(self, gmElemsBinder.gmInput.gameObject, self.ChangeWeb)
    UITools.AddSelfInputValueChangeHandle(self, gmElemsBinder.tokenIDInput.gameObject, self.ChangeTokenID)
    UITools.AddSelfInputValueChangeHandle(self, gmElemsBinder.accountIDInput.gameObject, self.ChangeAccountID)

    -- 注册事件
    Event.AddSelfListener(self, InternalEvt.SDK_GET_SESSION, self.OnSDKGetSession)
    Event.AddSelfListener(self, InternalEvt.ON_TOKEN_LOGIN_RESULT, self.OnTokenLoginResult)
    Event.AddSelfListener(self, InternalEvt.CMD_LOGIN_CALLBACK, self.OnLoginCallback)
    Event.AddSelfListener(self, InternalEvt.ON_TOKEN_LOGIN_EXPIRE, self.OnTokenLoginExpire)
    Event.AddSelfListener(self, InternalEvt.ON_EMAIL_LOGIN_RESULT, self.OnEmailLoginResult)
    Event.AddSelfListener(self, InternalEvt.ON_TOKEN_LOGIN_FAIL, self.OnTokenLoginFail)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnNetLoginBack)
    Event.AddSelfListener(self, NetEvt.getLastLogin, self.OnGetLastLogin)
    Event.AddSelfListener(self, NetEvt.getLobbyBgm, self.OnGetLobbyBgm)

    Event.AddSelfListener(self, InternalEvt.on_change_server_ip, self.OnChangeServerIp)
    Event.AddSelfListener(self, InternalEvt.on_change_web_ip, self.OnChangeWebIp)

    Event.AddSelfListener(self, NetEvt.emailRegister, self.OnEmailRegister)
    Event.AddSelfListener(self, NetEvt.resetEmailPasswd, self.OnResetEmailPasswd)

    Event.AddSelfListener(self, InternalEvt.on_login_load_server_data, self.OnLoginLoadServerData)
    Event.AddSelfListener(self, InternalEvt.on_login_switch, self.OnClickSwitch)
    Event.AddSelfListener(self, InternalEvt.on_login_tween, self.OnLoginTween)
    Event.AddSelfListener(self, InternalEvt.on_login_res_load, self.OnLoginResourceCheck)
    --Event.AddSelfListener(self, NetEvt.stopServingNotice, self.OnStopServingNotice)
end

function M:accountInputBtn(...)
    CommonHelper.GameFlowLog("login_email_input_account_click");
end

function M:passwordInputBtn(...)
    CommonHelper.GameFlowLog("login_email_input_password_click");
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnNetSelect()
    log("OnNetSelect")
    UIHelper.HideView(UIViewDef.Waiting)
end

function M:TryGetAdjustId()
    for i = 1, 5 do
        self.getAdidCount = i;
        local uid = AdjustAdapter.GetAdid();
        if uid ~= nil and uid ~= "" then
            logError("TryGetAdjustIdSuccess %s %s",i,uid);
            self.getAdidSuccess = true;
            UIHelper.HideView(UIViewDef.Waiting)
            self:OnSDKGetSession(true);
            return;
        end
        coroutine.wait(1);
    end
    --获取不到也得强制登录
    self.getAdidSuccess = true;
    logError("TryGetAdjustIdFail");
    UIHelper.HideView(UIViewDef.Waiting)
    self:OnSDKGetSession(true);

end

function M:GetAdId()
    UIHelper.ShowView(UIViewDef.Waiting)
    coroutine.start(self.TryGetAdjustId,self);
end

function M:OnShow()
    self.isPlayBgm = false
    self.isLoginTweening = false;
    GameModules.UIMgr:DisableTimeCheck()
    self.uiElemsBinder.slider:SetActive(false)
    UIHelper.ShowView(UIViewDef.Waiting, true)
    ---@type LoginModel
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    self.loginModel = loginModel
    AppInfo.ReqSingleIpByIndex(1,function()
        AppInfo.CheckBestIPByAverage(true, self.OnNetSelect, nil, self)
    end)
    local uiElemsBinder = self.uiElemsBinder
    self.uiElemsBinder.repairBtn:SetActive(true)
    CommonHelper.GameFlowLog("login_visit");
    uiElemsBinder.versionTxt.text = AppInfo.GetFullVersion()
    self:InitGM()
    self.timerTable:Append(function()
        --延迟.5s显示，显示背景
        self:InitLoginType()
    end, 0.1, 1)

    self.re_sign_in_with_apple = false
    --GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):stopServingNotice()
    --local poster = csharp.GameObject.Find("LoginSceneCanvas/Bg")
    --if poster ~= nil then
    --    local loadNoDependResComp = poster:GetComponent("LoadNoDependResComp")
    --    loadNoDependResComp:LoadRes()
    --end

    self.pass_eye_show = false
    self.account_eye_show = true

    self:TryListenPCReturnKey()
    self:RefreshAccountEye()
    self:RefreshPasswordEye()
    self.gmElemsBinder.versionInput.text = "5123"

    local defaultGalleryBgId = 38001
    local now = CommonHelper.GetCurrSrvTime()
    if now >= 1728950400 and now <= 1731509999  then
        defaultGalleryBgId = 38008
    end

    ---当前强制显示的画廊ID KD联动
    CommonHelper.GalleryForceSet(38024);
    local galleryBgId = csharp.PlayerPrefs.GetInt(PrefsKey.GALLERY_BG_ITEM_ID, defaultGalleryBgId)
    galleryBgId = CommonHelper.GetRandomGalleryId(galleryBgId);
    local item_cfg = Configuration.item_config[galleryBgId]
    if item_cfg == nil then
        galleryBgId = defaultGalleryBgId
    end

    --加载bg2
    local bg_trans = csharp.GameObject.Find("LoginSceneCanvas/Bg")
    if bg_trans ~= nil then
        local raw = bg_trans:GetComponent("RawImage")
        if raw then
            raw.texture = csharp.ResourceMgr:LoadTexture("StartUpBg", string.format("gallery_bg_%s", galleryBgId))
        end

        local rtf = bg_trans:GetComponent("RectTransform")
        if rtf then
            rtf.sizeDelta = Vector3.New(3256, 1440, 0)
            rtf.anchoredPosition = Vector3.New(0, 0, 0)
        end
    end

    local galleryBg = self.uiResLoaderCmptCache:LoadPrefab(EResType.Gallery, string.format("gallery_%s", galleryBgId))
    if galleryBg == nil then
        galleryBgId = defaultGalleryBgId;
        galleryBg = self.uiResLoaderCmptCache:LoadPrefab(EResType.Gallery, string.format("gallery_%s", galleryBgId))
    end

    self.galleryBg = FunctionUtil.newObject(galleryBg, self.uiElemsBinder.galleryBg.transform)
    self.galleryUIElemsBinder = CommonHelper.GetUIElemBinder(self.galleryBg.gameObject)
    LocalizationUtil.UpdateUILanguage(self.galleryUIElemsBinder)
    self.uiElemsBinder.progressRect.sizeDelta = Vector2(self.uiElemsBinder.loginSlider.transform.rect.width,self.uiElemsBinder.progressRect.sizeDelta.y)

    --切换到邮箱登录
    if self.hallPopModel:GetPopEmialLogin() then
        self.hallPopModel:SetPopEmialLogin(false)
        self:OnClickToEmailBtn()
        FunctionUtil.SetCanvasGroupAlpha(self.uiElemsBinder.selectLoginNodeCv,0)
    end

    --判断登录黑边尺寸
    self:RefreshSkillMaskAreaUD()
    self:RefreshSkillMaskAreaLR()

    if galleryBgId == EnumDefine.BgmBindGallery.Anni3 then
        self.isPlayBgm = true
        SoundManager.PlayBgMusic(EnumDefine.SoundName.BGVielle)
    end
    loginModel:ReqLobbyBgm(self.ViewGo)
end

function M:OnGetLobbyBgm(viewGo, bgmName)
    if self.isPlayBgm or not self.IsShow or self.ViewGo ~= viewGo then
        return
    end

    self.isPlayBgm = true
    local track = EnumDefine.LoginSrcDefine.LoginBgm
    if bgmName and SoundManager.IsAudioExists(bgmName) then
        local loaded, clip = pcall(SoundManager.GetSound, bgmName)
        if loaded and clip then
            track = bgmName
        end
    end
    SoundManager.PlayBgMusic(track)
end


function M:RefreshSkillMaskAreaLR()
    local uiElemsBinder = self.uiElemsBinder
    local leftArea = uiElemsBinder.leftArea
    local rightArea = uiElemsBinder.rightArea
    if leftArea == nil or rightArea == nil or FunctionUtil.IsNil(leftArea) or FunctionUtil.IsNil(rightArea) then
        return
    end

    local rootWeight = uiElemsBinder.rootRect.rect.width
    local needMask = rootWeight > BASE_WEIGHT
    leftArea.gameObject:SetActive(needMask)
    rightArea.gameObject:SetActive(needMask)
    if not needMask then
        return
    end

    local areaWeight = (rootWeight - BASE_WEIGHT) * 0.5
    areaWeight = math.max(0, areaWeight)

    leftArea.anchorMin = Vector2.New(0, 0)
    leftArea.anchorMax = Vector2.New(0, 1)
    leftArea.pivot = Vector2.New(0, 0.5)
    leftArea.anchoredPosition = Vector2.New(0, 0)
    leftArea.sizeDelta = Vector2.New(areaWeight, 0)

    rightArea.anchorMin = Vector2.New(1, 0)
    rightArea.anchorMax = Vector2.New(1, 1)
    rightArea.pivot = Vector2.New(1, 0)
    rightArea.anchoredPosition = Vector2.New(0, 0)
    rightArea.sizeDelta = Vector2.New(areaWeight, 0)
end

function M:RefreshSkillMaskAreaUD()
    local uiElemsBinder = self.uiElemsBinder
    local upArea = uiElemsBinder.upArea
    local downArea = uiElemsBinder.downArea
    if upArea == nil or downArea == nil or FunctionUtil.IsNil(upArea) or FunctionUtil.IsNil(downArea) then
        return
    end

    local rootHeight = uiElemsBinder.rootRect.rect.height
    local needMask = rootHeight > BASE_HEIGHT
    upArea.gameObject:SetActive(needMask)
    downArea.gameObject:SetActive(needMask)
    if not needMask then
        return
    end

    local areaHeight = (rootHeight - BASE_HEIGHT) * 0.5
    areaHeight = math.max(0, areaHeight)

    upArea.anchorMin = Vector2.New(0, 1)
    upArea.anchorMax = Vector2.New(1, 1)
    upArea.pivot = Vector2.New(0.5, 1)
    upArea.anchoredPosition = Vector2.New(0, 0)
    upArea.sizeDelta = Vector2.New(0, areaHeight)

    downArea.anchorMin = Vector2.New(0, 0)
    downArea.anchorMax = Vector2.New(1, 0)
    downArea.pivot = Vector2.New(0.5, 0)
    downArea.anchoredPosition = Vector2.New(0, 0)
    downArea.sizeDelta = Vector2.New(0, areaHeight)
end


function M:InitGM()
    local gmElemsBinder = self.gmElemsBinder
    gmElemsBinder.passwordInput.gameObject:SetActive(false)
    self.uiElemsBinder.gmPanel.gameObject:SetActive(AppInfo.GM)

    local PlayerPrefs = csharp.PlayerPrefs
    local ip = PlayerPrefs.GetString("player_ip")
    if ip ~= "" then
        gmElemsBinder.serverInput.text = ip
        self:ChangeServer(nil, ip)
    end
    local accountID = PlayerPrefs.GetString("accountID")
    if accountID ~= "" then
        gmElemsBinder.accountIDInput.text = accountID
    end

    local tokenID = PlayerPrefs.GetString("tokenID")
    if tokenID ~= "" and tokenID ~= "n/a" then
        gmElemsBinder.tokenIDInput.text = tokenID
    end
    local netSelectState = CryptoPrefs.GetInt("disableNetSelect", 0);
    if netSelectState == 0 then
        self.gmElemsBinder.enableNetSelectText.text = "禁用网络最优选择";
    else
        self.gmElemsBinder.enableNetSelectText.text = "启用网络最优选择";
    end

    if AppInfo.Environment == EnvType.DEV and AppInfo.GM then
        -- UIHelper.ShowView(UIViewDef.GMNew)
    end
end

function M:ClearCache(...)
    csharp.CryptoPrefs.DeleteAll();
    print('ClearCache')
end

function M:EnableNetSelect(...)
    local netSelectState = CryptoPrefs.GetInt("disableNetSelect", 0);
    if netSelectState == 0 then
        AppInfo.disableNetSelect = 1;
        self.gmElemsBinder.enableNetSelectText.text = "启用网络最优选择";
        CryptoPrefs.SetInt("disableNetSelect", 1);
    else
        AppInfo.disableNetSelect = 0;
        self.gmElemsBinder.enableNetSelectText.text = "禁用网络最优选择";
        CryptoPrefs.SetInt("disableNetSelect", 0);
    end
end

function M:OnChangeSvrTab(idx, pre_idx)
    local cfgs = {
        [1] = {
            WebAddress = "",
            GameAddress = "",
        },
        [2] = {
            WebAddress = "http://dev.mahjong-jp.net",
            GameAddress = "ws://dev.mahjong-jp.net/connector/ws",
        },
        [3] = {
            WebAddress = "http://pre.mahjong-jp.net",
            GameAddress = "ws://pre.mahjong-jp.net/connector/ws",
        },
        [4] = {
            WebAddress = "https://cn2aws.mahjong-jp.net",
            GameAddress = "wss://cn2aws.mahjong-jp.net/connector/ws",
        },
    }
    if idx == 1 then
        return
    end
    local cfg = cfgs[idx]
    if cfg then
        AppInfo.GameAddress = cfg.GameAddress
        AppInfo.WebAddress = cfg.WebAddress
    end
end

function M:ShowLastLoginTag(isServer, _last_login_type)
    local last_login_type = self.loginModel:GetCacheLastLoginType()
    if _last_login_type ~= nil then
        last_login_type = _last_login_type
    end
    if last_login_type ~= EnumDefine.UserTokenType.Unknown then
        self.uiElemsBinder.lastLogin.gameObject:SetActive(true)
        local RuntimePlatform = csharp.RuntimePlatform
        local cur_platform = Application.platform
        local node = nil;
        local platform1Binder = self.platform1Binder
        local platform2Binder = self.platform2Binder
        local pos;
        if cur_platform == RuntimePlatform.Android or cur_platform == RuntimePlatform.IPhonePlayer then
            pos = Vector3(177, -22, 0);
            if last_login_type == EnumDefine.UserTokenType.Email then
                node = platform1Binder.emailLoginBtn
            elseif last_login_type == EnumDefine.UserTokenType.Line then
                node = platform1Binder.lineLoginBtn
            elseif last_login_type == EnumDefine.UserTokenType.Google then
                node = platform1Binder.googleLoginBtn
            elseif last_login_type == EnumDefine.UserTokenType.FaceBook then
                node = platform1Binder.facebookLoginBtn
            elseif last_login_type == EnumDefine.UserTokenType.Twitter then
                node = platform1Binder.twitterLoginBtn
            elseif last_login_type == EnumDefine.UserTokenType.Apple then
                node = platform1Binder.signInWithAppleButton
            elseif last_login_type == EnumDefine.UserTokenType.Guest or last_login_type == EnumDefine.UserTokenType.GuestGuid then
                node = platform1Binder.visitorBtn
            end
        else
            pos = Vector3(225.3, 33.7, 0);
            if last_login_type == EnumDefine.UserTokenType.Email then
                node = platform2Binder.emailLoginBtn
            elseif last_login_type == EnumDefine.UserTokenType.Steam then
                node = platform2Binder.steamLoginButton
            elseif last_login_type == EnumDefine.UserTokenType.Stove then
                node = platform2Binder.stoveLoginButton
            elseif last_login_type == EnumDefine.UserTokenType.Guest or last_login_type == EnumDefine.UserTokenType.GuestGuid then
                node = platform2Binder.visitorBtn
            end
        end
        if node ~= nil then
            self.uiElemsBinder.lastLogin:SetParent(node.transform)
            self.uiElemsBinder.lastLogin.localPosition = pos;
        else
            self.uiElemsBinder.lastLogin.gameObject:SetActive(false)
        end
        local twitter = self.loginModel:GetCacheTwitterBtnState();
        self.platform1Binder.twitterLoginBtn.gameObject:SetActive(twitter == 1);
    else
        self.uiElemsBinder.lastLogin.gameObject:SetActive(false)
        if isServer ~= true then
            local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
            sdkModel:getLastLogin();
        end

    end
end

function M:InitLoginType()
    local uiElemsBinder = self.uiElemsBinder
    local platform1Binder = self.platform1Binder
    local platform2Binder = self.platform2Binder
    local emailBinder = self.emailBinder
    local last_login_type = self.loginModel:GetLastLoginType()
    if AppInfo.Channel == ChannelName.dmm and last_login_type ~= EnumDefine.UserTokenType.DMM then
        last_login_type = EnumDefine.UserTokenType.DMM
        self.loginModel:SetLastLoginType(last_login_type)
    end
    log("InitLoginType last_login_type %s", last_login_type)
    --自动填充之前记录的秘密  玩家可以手动清理可以清理掉
    --uiElemsBinder.emailNode:SetActive(false)
    self.is_auto_fill_password = false
    if last_login_type == EnumDefine.UserTokenType.Unknown then
        CommonHelper.GameFlowLog("login_main_popup_display");
        uiElemsBinder.center:SetActive(true)
        uiElemsBinder.autoLoginRoot:SetActive(false)
        uiElemsBinder.bottomNode:SetActive(true)
        local RuntimePlatform = csharp.RuntimePlatform
        local cur_platform = Application.platform
        if cur_platform == RuntimePlatform.WindowsPlayer
                or cur_platform == RuntimePlatform.WindowsEditor
                or cur_platform == RuntimePlatform.WebGLPlayer
                or Application.platform == RuntimePlatform.OSXPlayer
                or Application.platform == RuntimePlatform.LinuxPlayer
        then
            uiElemsBinder.platform1:SetActive(false)
            uiElemsBinder.platform2:SetActive(true)
            if AppInfo.Channel == ChannelName.steam then
                platform2Binder.steamLoginButton:SetActive(true)
                log("steam %s", SteamManager.TicketToken)
            else
                platform2Binder.steamLoginButton:SetActive(false)
            end
            if AppInfo.Channel == ChannelName.stove then
                platform2Binder.stoveLoginButton:SetActive(true)
            else
                platform2Binder.stoveLoginButton:SetActive(false)
            end
        elseif cur_platform == RuntimePlatform.Android then
            uiElemsBinder.platform1:SetActive(true)
            uiElemsBinder.platform2:SetActive(false)
            platform1Binder.signInWithAppleButton:SetActive(false)
            platform1Binder.googleLoginBtn:SetActive(true)
            if AppInfo.Channel == ChannelName.qooapp or AppInfo.Channel == ChannelName.onestore or  AppInfo.Channel == ChannelName.dmm then
                platform1Binder.googleLoginBtn:SetActive(false)
                if AppInfo.Channel == ChannelName.qooapp then
                    QooappOpenSDK.SetLan(LocalizationUtil.GetLanguageCode2())
                end
            end
        elseif cur_platform == RuntimePlatform.IPhonePlayer then
            uiElemsBinder.platform1:SetActive(true)
            uiElemsBinder.platform2:SetActive(false)
            if csharp.AppleAuthManager.IsCurrentPlatformSupported then
                platform1Binder.signInWithAppleButton:SetActive(true)
            else
                platform1Binder.signInWithAppleButton:SetActive(false)
            end
            platform1Binder.googleLoginBtn:SetActive(false)
        else
            logError("not support platform %s", cur_platform)
        end
        local email_login_record = GameModules.ModelMgr:GetModel(EModelType.SDK):GetEmailRecord()
        if email_login_record ~= nil and email_login_record[1] ~= nil then
            emailBinder.accountInput.text = email_login_record[1].email
            emailBinder.passwordInput.text = email_login_record[1].password
            self.is_auto_fill_password = true
        end
        self.uiElemsBinder.switchBtn:SetActive(false)
        self:ShowLastLoginTag();
    elseif last_login_type == EnumDefine.UserTokenType.Email then
        local email_login_record = GameModules.ModelMgr:GetModel(EModelType.SDK):GetEmailRecord()
        if email_login_record == nil or email_login_record[1] == nil then
            logError("login record is nil")
            return
        end
        emailBinder.accountInput.text = email_login_record[1].email
        emailBinder.passwordInput.text = email_login_record[1].password
        uiElemsBinder.center:SetActive(false)
        uiElemsBinder.autoLoginRoot:SetActive(true)
    else
        uiElemsBinder.center:SetActive(false)
        uiElemsBinder.autoLoginRoot:SetActive(true)
    end
    self:SetShortWelcomeTip(last_login_type)
    if AppInfo.Channel == ChannelName.dmm then
        uiElemsBinder.center:SetActive(false)
        uiElemsBinder.switchBtn:SetActive(false)
        uiElemsBinder.autoLoginRoot:SetActive(true)
    end
end

function M:SetShortWelcomeTip(last_login_type)

    local show_name = ""
    if last_login_type == EnumDefine.UserTokenType.Unknown then
        show_name = ""
    elseif last_login_type == EnumDefine.UserTokenType.DMM then
        show_name = CryptoPrefs.GetString("last_login_user_name", "")
        local dmmModel = GameModules.ModelMgr:GetModel(EModelType.DMMGamesSDK)
        if (show_name == nil or show_name == "") and dmmModel ~= nil then
            show_name = dmmModel:GetWelcomeName()
        end
    else
        show_name = CryptoPrefs.GetString("last_login_user_name", "")
    end

    if show_name == nil or show_name == "" then
        self.uiElemsBinder.welcomeNode:SetActive(false)
        return ""
    end

    local len = utf8.len(show_name)
    if len > 20 then
        local tb = {}
        for char in string.gmatch(show_name, "[%z\1-\127\194-\244][\128-\191]*") do
            table.insert(tb, char)
        end
        local start_str = ""
        for i = 1, 10 do
            start_str = start_str .. tb[i]
        end
        local end_str = ""
        for i = #tb - 5, #tb do
            end_str = end_str .. tb[i]
        end
        show_name = string.format("%s*****%s", start_str, end_str)
    end

    local sprite_cfg = {
        [EnumDefine.UserTokenType.FaceBook] = "login_up_icon_facebook",
        [EnumDefine.UserTokenType.Email] = "login_up_icon_email",
        [EnumDefine.UserTokenType.Guest] = "login_up_icon_guest",
        [EnumDefine.UserTokenType.GuestGuid] = "login_up_icon_guest",
        [EnumDefine.UserTokenType.Line] = "login_up_icon_line",
        [EnumDefine.UserTokenType.Twitter] = "login_up_icon_twitter",
        [EnumDefine.UserTokenType.Steam] = "login_up_icon_steam",
        [EnumDefine.UserTokenType.Apple] = "login_up_icon_apple",
        [EnumDefine.UserTokenType.Google] = "login_up_icon_google",
        [EnumDefine.UserTokenType.Stove] = "denglu_icon_stove",
    }

    local sprite_name = sprite_cfg[last_login_type]
    if last_login_type == EnumDefine.UserTokenType.DMM then
        if Application.platform == RuntimePlatform.Android then
            sprite_name = "login_up_icon_dmmAndroid"
        else
            sprite_name = "login_up_icon_dmmPC"
        end

        if self.uiResLoaderCmptCache:LoadAtlasSpr("Login", sprite_name) == nil then
            sprite_name = "login_up_icon_guest"
        end
      end
      if sprite_name then
          self.uiElemsBinder.welComeIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Login", sprite_name)
          self.uiElemsBinder.welComeIcon:SetNativeSize()
      end
      self.uiElemsBinder.welcomeNode:SetActive(true)
      self.uiElemsBinder.welcomeName.text = show_name
      self.uiElemsBinder.welcomeTxt.text = i18NStr.LOGIN_WELCOME
  end

function M:ChangeTokenID()
    local tmpTokenID = self.gmElemsBinder.tokenIDInput.text
    csharp.PlayerPrefs.SetString("tokenID", tmpTokenID)
    CommonHelper.SetUniqueDeviceId(tmpTokenID);
    --GameModules.ModelMgr:GetModel(EModelType.Login):SetTokenID(tmpTokenID)
end

function M:ChangeAccountID()
    local tmpAccountID = self.gmElemsBinder.accountIDInput.text
    csharp.PlayerPrefs.SetString("accountID", tmpAccountID)
    --GameModules.ModelMgr:GetModel(EModelType.Login):SetOpenID(tmpAccountID)
end

function M:OnClickToEmailBtn()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.platform1:SetActive(false)
    uiElemsBinder.platform2:SetActive(false)
    uiElemsBinder.bottomNode:SetActive(false)
    self.uiElemsBinder.selectLoginNodeAnimator:Play("")
    self.uiElemsBinder.selectLoginNodeAnimator:Play("CloseSwitch_common")
    self.timerTable:Append(function()
        uiElemsBinder.emailNode:SetActive(true)
        self.uiElemsBinder.emailNodeAnimator:Play("OpenSwitch_common")
    end, 0.2, 1)
end

function M:OnClickEmailClose()
    self:InitLoginType()
    self.uiElemsBinder.emailNodeAnimator:Play("CloseSwitch_common")
    self.timerTable:Append(function()
        self.uiElemsBinder.emailNode:SetActive(false)
        self.uiElemsBinder.selectLoginNodeAnimator:Play("OpenSwitch_common")
    end, 0.2, 1)
end

----------------Login---------------
-- 游客登陆
function M:OnVisitorLogin()
    --Event.Brocast(NetEvt.NET_CMD_LOGIN_BACK, nil)
    CommonHelper.GameFlowLog("login_main_guest_click");
    self:ReqInitSession()
    if AppInfo.Channel == ChannelName.dmm then
        self.login_type = EnumDefine.UserTokenType.DMM
    else
        self.login_type = EnumDefine.UserTokenType.Guest
    end
    
end

function M:OnSignWithApple()
    local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.Apple)
    if cacheData ~= nil and cacheData.token ~= nil then
        --CommonHelper.ShowTips("Apple Cache Login ")
        self:OnAppleLastLoginSuccess(cacheData.id, cacheData.token)
        return ;
    end
    if self.loginModel:CheckLoginTokenNeedLogOut(EnumDefine.UserTokenType.Apple) then
        csharp.LoginSdkMgr:ClearCache()
    end
    --先尝试快速登录
    csharp.LoginSdkMgr:AttemptLastLogin()
    CommonHelper.GameFlowLog("login_main_apple_click");

    --csharp.LoginSdkMgr:AttemptQuickLogin()
    --csharp.LoginSdkMgr:SignInWithApple()
end

function M:OnClickSteamLogin(...)
    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.Steam;
    CommonHelper.GameFlowLog("login_main_steam_click");

end

function M:OnClickStoveLogin()
    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.Stove;
    CommonHelper.GameFlowLog("login_main_steam_click");
end

function M:OnClickDMMLogin()
    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.DMM;
    --CommonHelper.GameFlowLog("login_main_steam_click");
end

function M:OnClickFaceBookLogin()
    CommonHelper.GameFlowLog("login_main_facebook_click");
    local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.FaceBook)
    if cacheData ~= nil and cacheData.token ~= nil then
        --CommonHelper.ShowTips("FaceBook Cache Login ")
        self:OnFaceBookLoginSuccess(cacheData.token)
        return ;
    end
    if self.loginModel:CheckLoginTokenNeedLogOut(EnumDefine.UserTokenType.FaceBook) then
        csharp.FaceBookSdk.RemoveAccessToken()
    end
    if csharp.FB.IsInitialized then
        csharp.FB.ActivateApp()
        self:FaceBookLoginByRecord()
    else
        --init
        csharp.FaceBookSdk.Init(function()
            self:FaceBookLoginByRecord()
        end,
                function(isUnityShutDown)

                end)
    end
end

function M:ClearLineCache()
    CryptoPrefs.SetString(line_login_data_key, "")
end

function M:OnClickLineLogin()
    CommonHelper.GameFlowLog("login_main_line_click");
    local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.Line)
    if cacheData ~= nil and cacheData.token ~= nil then
        --CommonHelper.ShowTips("Line Cache Login ")
        self:OnLineLoginSuccess(cacheData.token)
        return ;
    end
    if self.loginModel:CheckLoginTokenNeedLogOut(EnumDefine.UserTokenType.Line) then
        Line.LineSDK.LineSDK.Instance:Logout(function()
            log("line logout success!")
        end)
        self.is_line_login_expire = true
        self:ClearLineCache()
    end
    if self.is_line_login_expire then
        self:LineLogin()
        return
    end
    --ios下需要调用
    if Channel.current.ostype == const.os_type.ios then
        --android sdk自己会缓存
        local cache_data = CryptoPrefs.GetString(line_login_data_key, "")
        if cache_data ~= "" then
            --有缓存尝试缓存登录
            local line_login_data = Json.decode(cache_data)
            self:OnLineLoginSuccess(line_login_data.token)
            return
        end
        if csharp.LineSdkMgr.GetCurrentToken() == nil then
            self:LineLogin()
            return
        end
    end

    csharp.LineSdkMgr.AttemptLastLogin(function(storedToken)
        self:OnLineLoginSuccess(storedToken.Value)
    end,
            function()
                self:LineLogin()
            end)
end

function M:OnClickGoogleLogin()
    local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.Google)
    if cacheData ~= nil and cacheData.token ~= nil then
        --CommonHelper.ShowTips("Google Cache Login ")
        self.google_token = cacheData.token
        self:ReqInitSession()
        self.login_type = EnumDefine.UserTokenType.Google
        return ;
    end
    if self.loginModel:CheckLoginTokenNeedLogOut(EnumDefine.UserTokenType.Google) then
        csharp.NativeBridge.GoggleSignOut(function()
            print("goggle sign out success");
        end);
    end
    csharp.NativeBridge.GoogleSignIn(function(json_str)
        CommonHelper.GameFlowLog("login_main_google_click");
        log("GoogleSignIn %s", json_str)
        if json_str ~= nil and json_str ~= "" then
            local accountData = Json.decode(json_str)
            self.google_token = accountData.tokenId
            self:ReqInitSession()
            self.login_type = EnumDefine.UserTokenType.Google
        end
    end)
end

function M:ClearTwitterCache()
    CryptoPrefs.SetString(twitter_login_data_key, "")
end

function M:OnClickTwitterLogin()
    local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.Twitter)
    if cacheData ~= nil and cacheData.token ~= nil then
        local twitter_login_data = {}
        twitter_login_data.saveTime = os.time()
        twitter_login_data.token = cacheData.token
        twitter_login_data.secret = cacheData.secret
        twitter_login_data.id = ""
        twitter_login_data.userName = ""
        --CommonHelper.ShowTips("Twitter Cache Login ")
        self:OnTwitterLoginSuccess(twitter_login_data)
        return ;
    end
    if self.loginModel:CheckLoginTokenNeedLogOut(EnumDefine.UserTokenType.Twitter) then
        self:ClearTwitterCache()
    end
    local cache_data = CryptoPrefs.GetString(twitter_login_data_key, "")
    if cache_data ~= "" then
        --有缓存尝试缓存登录
        local twitter_login_data = Json.decode(cache_data)
        self:OnTwitterLoginSuccess(twitter_login_data)
        return
    end
    CommonHelper.GameFlowLog("login_main_twitter_click");
    csharp.Twitter.Init()
    csharp.Twitter.LogIn(function(session)
        --success
        --保证在主线程中执行
        self.timerTable:Append(function()
            local twitter_login_data = {}
            twitter_login_data.saveTime = os.time()
            twitter_login_data.token = session.authToken.token
            twitter_login_data.secret = session.authToken.secret
            twitter_login_data.id = session.id
            twitter_login_data.userName = session.userName
            CryptoPrefs.SetString(twitter_login_data_key, Json.encode(twitter_login_data))
            self:OnTwitterLoginSuccess(twitter_login_data)
        end, 0, 1)
    end, function(error)
        if Game.twitterParam ~= nil and Game.twitterParam.token ~= nil then
            local twitter_login_data = {}
            twitter_login_data.saveTime = os.time()
            twitter_login_data.token = Game.twitterParam.token
            twitter_login_data.secret = Game.twitterParam.secret
            twitter_login_data.id = 0
            twitter_login_data.userName = Game.twitterParam.userName
            CryptoPrefs.SetString(twitter_login_data_key, Json.encode(twitter_login_data))
            self:OnTwitterLoginSuccess(twitter_login_data)
        else
            self.timerTable:Append(function()
                logError("TwitteruseTwitterParam Fail %s, %s", error.code, error.message)
                -- CommonHelper.ShowTips(error.message)
                --推特登录引导优化 7.10(http://jira.foobargame.com:8080/browse/HW-18525)
                UIHelper.ShowView(UIViewDef.Contact,false,i18NStr.account_security_remind_twitter_login_title,i18NStr.account_security_remind_twitter_login_fail_desc)
            end, 0, 1)
        end
        self.timerTable:Append(function()
            logError("Twitter Login Fail use twitterParam %s, %s", error.code, error.message)
        end, 0, 1)
    end)
end

function M:OnClickAutoLogin()
    local last_login_type = self.loginModel:GetLastLoginType()
    if last_login_type == EnumDefine.UserTokenType.Apple then
        self:OnSignWithApple()
    elseif last_login_type == EnumDefine.UserTokenType.FaceBook then
        self:OnClickFaceBookLogin()
    elseif last_login_type == EnumDefine.UserTokenType.Google then
        self:OnClickGoogleLogin()
    elseif last_login_type == EnumDefine.UserTokenType.Guest or last_login_type == EnumDefine.UserTokenType.GuestGuid then
        self:OnVisitorLogin()
    elseif last_login_type == EnumDefine.UserTokenType.Steam then
        self:OnClickSteamLogin()
    elseif last_login_type == EnumDefine.UserTokenType.Stove then
        self:OnClickStoveLogin()
    elseif last_login_type == EnumDefine.UserTokenType.Line then
        self:OnClickLineLogin()
    elseif last_login_type == EnumDefine.UserTokenType.Twitter then
        self:OnClickTwitterLogin()
    elseif last_login_type == EnumDefine.UserTokenType.Email then
        self:OnClickEmailLogin()
    elseif last_login_type == EnumDefine.UserTokenType.DMM then
        self:OnClickDMMLogin();
    else
        logError("unsupport login type %s", last_login_type)
        if AppInfo.Channel == ChannelName.dmm then
            self.loginModel:SetLastLoginType(EnumDefine.UserTokenType.DMM)
        else
            self.loginModel:SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        end
        self:InitLoginType()
    end
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.LoginAuto)
end

function M:OnClickEmailRegist()
    CommonHelper.GameFlowLog("login_emai_verification_code");
    CommonHelper.GameFlowLog("login_main_email_click");
    if not self:AgreementCheckAndTip() then
        return
    end
    UIHelper.ShowView(UIViewDef.EmailRegist)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.EmailRegist)
end

function M:OnClickEmailLogin()
    local uiElemsBinder = self.uiElemsBinder
    local emailBinder = self.emailBinder
    local account = emailBinder.accountInput.text
    local password = emailBinder.passwordInput.text

    if not self:AgreementCheckAndTip() then
        return
    end
    if account == nil or account == "" then
        CommonHelper.ShowTips(i18NStr.EMAIL_INPUT_ACCOUNT_EMPTY)
        return
    end
    if password == nil or password == "" then
        CommonHelper.ShowTips(i18NStr.EMAIL_INPUT_PASSWORD_EMPTY)
        return
    end
    if not LuaUtil.CheckEmail(account) then
        CommonHelper.ShowTips(i18NStr.LOGIN_EMAIL_INVALID)
        return
    end
    CommonHelper.GameFlowLog("login_main_email_click");
    self.login_type = EnumDefine.UserTokenType.Email
    self.email_account = account
    self.email_password = password
    self:ReqInitSession()
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.LoginEmail)
end

function M:OnClickFindPassword()
    CommonHelper.GameFlowLog("login_emai_retrieve_password");
    --UIHelper.ShowView(UIViewDef.EmailFindPassword)
    UIHelper.ShowView(UIViewDef.LoginAccountFind);
end

function M:GetDMMPolicyUrl(isPrivacy)
    if AppInfo.Channel ~= ChannelName.dmm then
        return nil
    end
    return isPrivacy and "https://dmg.mahjong-jp.com/privacyPolicy" or "https://dmg.mahjong-jp.com/termsofService"
end

function M:OnClickAgreement()
    CommonHelper.GameFlowLog("login_user_agreement_terms");
    local dmmUrl = self:GetDMMPolicyUrl(false)
    if dmmUrl ~= nil then
        csharp.Application.OpenURL(dmmUrl)
        return
    end
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        csharp.Application.OpenURL("https://www.mahjong-jp.com/termsofService")
    elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
        csharp.Application.OpenURL("https://www.mahjong-jp.com/tc/termsofService")
    else
        csharp.Application.OpenURL("https://www.mahjong-jp.com/en/termsofService")
    end
end

function M:OnClickPrivacy()
    CommonHelper.GameFlowLog("login_privacy_policy");
    local dmmUrl = self:GetDMMPolicyUrl(true)
    if dmmUrl ~= nil then
        csharp.Application.OpenURL(dmmUrl)
        return
    end
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        csharp.Application.OpenURL("https://www.mahjong-jp.com/privacyPolicy")
    elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
        csharp.Application.OpenURL("https://www.mahjong-jp.com/tc/privacyPolicy")
    else
        csharp.Application.OpenURL("https://www.mahjong-jp.com/en/privacyPolicy")
    end

end

function M:OnClickComUs()
    UIHelper.ShowView(UIViewDef.Contact)
end

function M:OnClickSwitch()
    CommonHelper.GameFlowLog("login_switch_account_click");
    GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
    self:InitLoginType()

end

function M:OnClickNetSelect(...)
    UIHelper.ShowView(UIViewDef.NetSelect)
end

function M:OnClickLanSelect()
    UIHelper.ShowView(UIViewDef.LanSelect)
end

function M:OnRepairBtn()
    UIHelper.ShowView(UIViewDef.CheckRepairResource)
end

function M:ReqInitSession()
    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqInitSession()
    --打开loading界面
    local last_login_type = self.loginModel:GetLastLoginType()
    if last_login_type == EnumDefine.UserTokenType.Unknown then
        UIHelper.ShowView(UIViewDef.Waiting, true)
    else
        UIHelper.ShowView(UIViewDef.Waiting, false)
    end
end

function M:OnSDKGetSession(success)
    if not success then
        UIHelper.HideView(UIViewDef.Waiting)
        return
    end
    --安卓端要获取adjustID
    if Channel.current.ostype == const.os_type.android and self.getAdidSuccess == false then
        self:GetAdId();
        return;
    end
    --csharp.PlayerPrefs.SetString("player_ip", tostring(self.gmElemsBinder.serverInput.text))
    local login_type = self.login_type
    if login_type == EnumDefine.UserTokenType.Guest or login_type == EnumDefine.UserTokenType.GuestGuid then
        local tokenID = csharp.PlayerPrefs.GetString("tokenID")
        if tokenID == nil or tokenID == "" or tokenID == "n/a" then
            --随机生成
            tokenID = UnityEngine.SystemInfo.deviceUniqueIdentifier
            if tokenID == nil or tokenID == "" or tokenID == "n/a" then
                tokenID = LuaUtil.RandomStr(15)
            end
            csharp.PlayerPrefs.SetString("tokenID", tokenID)
        end

        log("tokenID:%s", tokenID)
        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(tokenID, login_type)
    elseif login_type == EnumDefine.UserTokenType.Steam then
        print("SteamManager.TicketToken ", SteamManager.TicketToken)
        local steam_token = SteamManager.TicketToken
        local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.Steam)
        if cacheData ~= nil and cacheData.token ~= nil and steam_token == cacheData.token then
            --CommonHelper.ShowTips("Steam Cache Login ")
            steam_token = cacheData.token;
        else
            self.loginModel:ClearCacheLoginToken(EnumDefine.UserTokenType.Steam);
        end
        if SteamManager.TicketToken ~= nil then
            CommonHelper.GameFlowLog("login_steam");
            GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(steam_token, login_type)
        else
            logError("SteamManager.TicketToken is nil %s", AppInfo.Channel)
            self:OnTokenLoginFail()
        end
    elseif login_type == EnumDefine.UserTokenType.Stove then
        ---@type StovePCSDKModel
        local stovePCSDKModel = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK);
        local stove_token     = stovePCSDKModel:GetToken();
        print("stove_token ", stove_token)
        local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.Stove)
        if cacheData ~= nil and cacheData.token ~= nil and stove_token == cacheData.token then
            --CommonHelper.ShowTips("Steam Cache Login ")
            stove_token = cacheData.token;
        else
            self.loginModel:ClearCacheLoginToken(EnumDefine.UserTokenType.Stove);
        end
        if stove_token ~= "" and stove_token ~= nil then
            CommonHelper.GameFlowLog("login_stove");
            local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
            sdkModel:CheckNewAccount(stove_token, login_type,nil,nil,function(state)
                if state == false then
                    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(stove_token, login_type)
                else
                    CommonHelper.ShowMessageBoxBtn2(i18NStr.STOVE_LOGIN_CONIFRM,function()
                        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(stove_token, login_type)
                    end,nil,i18NStr.STOVE_LOGIN_CONIFRM_BUTTON1,i18NStr.STOVE_LOGIN_CONIFRM_BUTTON2,nil,true);
                end
            end);
        else
           -- self:OnTokenLoginFail()
            stovePCSDKModel:SetLoginCallBack(self.OnClickStoveLogin,self);
        end
    elseif login_type == EnumDefine.UserTokenType.Email then
        if self.email_account == nil or self.email_password == nil then
            logError("On EMail login token is nil")
            return
        end
        log("email_account:%s, %s", self.email_account, self.email_password)
        GameModules.ModelMgr:GetModel(EModelType.SDK):emailLogin(self.email_account, self.email_password)
    elseif login_type == EnumDefine.UserTokenType.FaceBook then
        if self.facebook_token == nil then
            logError("On Facebook login token is nil")
            return
        end
        log("facebook_token:%s", self.facebook_token)
        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(self.facebook_token, login_type)
    elseif login_type == EnumDefine.UserTokenType.Apple then
        if self.appleUserId == nil then
            logError("On Apple login apple_credential is nil")
            return
        end
        --IdentityToken
        --csharp.Util.ByteToString(IdentityToken)
        log("User:%s, identity:%s", self.appleUserId, self.apple_identity_token)
        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(self.apple_identity_token, login_type, nil, self.appleUserId)
    elseif login_type == EnumDefine.UserTokenType.Line then
        if self.line_access_token == nil then
            logError("On line login line_access_token is nil")
            return
        end
        log("line_access_token:%s", self.line_access_token)
        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(self.line_access_token, login_type)
    elseif login_type == EnumDefine.UserTokenType.Google then
        if self.google_token == nil then
            logError("On google login google_token is nil")
            return
        end
        log("google_token:%s", self.google_token)
        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(self.google_token, login_type)
    elseif login_type == EnumDefine.UserTokenType.Twitter then
        local twitter_login_data = self.twitter_login_data
        if twitter_login_data == nil then
            logError("on twitter login data is nil")
        end
        log("twitter token:%s,%s", twitter_login_data.token, twitter_login_data.secret)
        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(twitter_login_data.token, login_type, twitter_login_data.secret)
    elseif login_type == EnumDefine.UserTokenType.DMM then
        ---@type DMMGamesSDKModel
        local DMMGamesSDKModel = GameModules.ModelMgr:GetModel(EModelType.DMMGamesSDK);
        local dmm_token, dmm_id,viewerId = DMMGamesSDKModel:GetServerLoginParams();
         
        print("dmm_tokenviewerId ", dmm_token,dmm_id,viewerId)
        local cacheData = self.loginModel:GetCacheLoginTokenData(EnumDefine.UserTokenType.DMM)
        if cacheData ~= nil and cacheData.token ~= nil and dmm_token==cacheData.token and viewerId == cacheData.id then
            --dmm_token = cacheData.token;
            --dmm_id = cacheData.secret;
            --viewerId = cacheData.id;
        else
            self.loginModel:ClearCacheLoginToken(EnumDefine.UserTokenType.DMM);
        end
        if dmm_token ~= "" and dmm_token ~= nil then
            GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(dmm_token, login_type,dmm_id,viewerId)
        else
            DMMGamesSDKModel:SetLoginCallBack(self.ContinueDMMLogin, self);
        end
    else
        logError("not process login_type %s", login_type)
    end

end

function M:ContinueDMMLogin()
    ---@type DMMGamesSDKModel
    local DMMGamesSDKModel = GameModules.ModelMgr:GetModel(EModelType.DMMGamesSDK)
    local dmm_token, dmm_id = DMMGamesSDKModel:GetServerLoginParams()
  
    print("continue dmm_token ", dmm_token, dmm_id)

    if dmm_token ~= nil and dmm_token ~= "" then
        GameModules.ModelMgr:GetModel(EModelType.SDK):ReqTokenLogin(dmm_token, EnumDefine.UserTokenType.DMM, dmm_id)
    else
        logError("ContinueDMMLogin dmm_token is empty")
        UIHelper.HideView(UIViewDef.Waiting)
    end
end

function M:OnTokenLoginResult()
    UIHelper.HideView(UIViewDef.Waiting)
end

-- 登陆回调
function M:OnLoginCallback(msg)
    self.uiElemsBinder.waiting.gameObject:SetActive(false)
    if self.waitTimer ~= nil then
        self.waitTimer:Stop()
        self.waitTimer = nil
    end

    if msg then
        CommonHelper.ShowTips(msg)
        --GameDotModel.GMGameDot(WebGameDot.EnterGameFailed)
    else
        --GameDotModel.GMGameDot(WebGameDot.EnterGameSuccess)
    end
end

function M:OnTokenLoginExpire(login_type)
    if self.login_type ~= login_type then
        logError("login type not eq ? %s, %s", self.login_type, login_type)
    end
    log("OnTokenLoginExpire login_type %s", login_type)
    local is_auto_login = false
    if login_type == EnumDefine.UserTokenType.Apple then
        if csharp.PlayerPrefs.HasKey("AppleUserId") then
            is_auto_login = true
        end
        csharp.LoginSdkMgr:ClearCache()
    elseif login_type == EnumDefine.UserTokenType.FaceBook then
        if csharp.PlayerPrefs.HasKey("FaceBookAccessTokenKey") then
            is_auto_login = true
        end
        csharp.FaceBookSdk.RemoveAccessToken()
    elseif login_type == EnumDefine.UserTokenType.Google then
    elseif login_type == EnumDefine.UserTokenType.Twitter then
        if CryptoPrefs.GetString(twitter_login_data_key, "") ~= "" then
            is_auto_login = true
        end
        self:ClearTwitterCache()
    elseif login_type == EnumDefine.UserTokenType.Line then
        Line.LineSDK.LineSDK.Instance:Logout(function()
            log("line logout success!")
        end)
        self.is_line_login_expire = true
        self:ClearLineCache()
    elseif login_type == EnumDefine.UserTokenType.Steam then
        --csharp.GameObject.DestroyImmediate(SteamManager.Instance.gameObject);
        --local ins = SteamManager.Instance;
    end
    self.loginModel:ClearCacheLoginToken(login_type)
    if is_auto_login then
        self:OnClickAutoLogin()
    else
        --重新显示登录选择界面
        if AppInfo.Channel == ChannelName.dmm then
            self.loginModel:SetLastLoginType(EnumDefine.UserTokenType.DMM)
        else
            self.loginModel:SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        end
        self:InitLoginType()
    end
end

function M:OnEmailLoginResult(success)
    self:OnTokenLoginResult()
    if not success then
        --显示输入邮箱和密码界面
        self.loginModel:SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        self:InitLoginType()
    end
end

function M:OnTokenLoginFail()
    self.loginModel:SetLastLoginType(EnumDefine.UserTokenType.Unknown)
    self:InitLoginType()
end

function M:OnGetLastLogin(data)
    if data and data.tokenType then
        self:ShowLastLoginTag(true, data.tokenType)
    end
    if data and data.isAdidTwitter ~= nil then
        self.platform1Binder.twitterLoginBtn.gameObject:SetActive(data.isAdidTwitter);
        self.loginModel:SetCacheTwitterBtnState(data.isAdidTwitter == true and 1 or 0);
    end
end

function M:OnNetLoginBack()
    -- if need_save_login_toggle then
    -- 	LuaFramework.CryptoPrefs.SetInt(login_toggle_key, 1)
    -- end
    self.loginModel:SetLastLoginType(self.login_type)
end

function M:OnDestroy()
    self.galleryUIElemsBinder = nil
    csharp.PlayerPrefs.SetString("player_ip", tostring(self.gmElemsBinder.serverInput.text))
    csharp.PlayerPrefs.SetString("player_web_ip", tostring(self.gmElemsBinder.gmInput.text))
end

function M:OnPasswordInputChange(go, text)
    log("OnPasswordInputChange %s", text)
    if self.is_auto_fill_password then
        self.is_auto_fill_password = false
        local uiElemsBinder = self.uiElemsBinder
        local emailBinder = self.emailBinder
        local account_str = emailBinder.accountInput.text
        local password_str = emailBinder.passwordInput.text
        GameModules.ModelMgr:GetModel(EModelType.SDK):SaveEmailRecord(account_str, password_str)
    end
end

function M:ChangeServer(go, text)
    csharp.PlayerPrefs.SetString("player_ip", text)
    if text == nil or text == "" then
        return
    end
    AppInfo.SetGameAddress(text)
end

function M:ChangeWeb(go, text)
    csharp.PlayerPrefs.SetString("player_web_ip", text)
    if text == nil or text == "" then
        return
    end
    local address = string.split(text, " ")
    AppInfo.SetWebIps(address[1], address[2] or "8000")
end

-- ServerIP
function M:ShowServerIPPanel()
    UIHelper.ShowView(UIViewDef.ServerIp)
end

-- GMIP
function M:ShowGMIPPanel()
    UIHelper.ShowView(UIViewDef.WebIp)
end

-- self.uiElemsBinder.gmPanel
function M:ShowGMPanel()
    if self.gmElemsBinder.passwordInput.text == "happywoods666666" then
        self.uiElemsBinder.gmPanel.gameObject:SetActive(true)
        self.gmElemsBinder.passwordInput.gameObject:SetActive(false)
        --self.uiElemsBinder.customerBtn.gameObject:SetActive(true)
        UIEntryModel.OpenCustomerView()
    else
        --self.gmElemsBinder.passwordInput.textComponent.color = Color.red
        self.gmElemsBinder.passwordInput.text = "密码错误，拒绝访问!"
    end

end

function M:RefreshAccountEye()
    local uiElemsBinder = self.uiElemsBinder
    local emailBinder = self.emailBinder
    local accountEle = CommonHelper.GetUIElemBinder(emailBinder.eyeAccountBtn)
    accountEle.eyeOpen:SetActive(self.account_eye_show)
    accountEle.eyeClose:SetActive(not self.account_eye_show)
    local accountct = self.account_eye_show and csharp.InputField.ContentType.Standard or csharp.InputField.ContentType.Password
    emailBinder.accountInput.contentType = accountct
    emailBinder.accountInput:ForceLabelUpdate()
end

function M:RefreshPasswordEye()
    local uiElemsBinder = self.uiElemsBinder
    local emailBinder = self.emailBinder
    local passEle = CommonHelper.GetUIElemBinder(emailBinder.eyePasswordBtn)
    passEle.eyeOpen:SetActive(self.pass_eye_show)
    passEle.eyeClose:SetActive(not self.pass_eye_show)
    local passct = self.pass_eye_show and csharp.InputField.ContentType.Standard or csharp.InputField.ContentType.Password
    emailBinder.passwordInput.contentType = passct
    emailBinder.passwordInput:ForceLabelUpdate()
end

function M:OnClickEyeAccountBtn()

    self.account_eye_show = not self.account_eye_show
    self:RefreshAccountEye()
end

function M:OnClickEyePasswordBtn()
    self.pass_eye_show = not self.pass_eye_show
    self:RefreshPasswordEye()
end

function M:OnClickVersionBtn(go)
    local version_str = self.gmElemsBinder.versionInput.text
    AppInfo.subVersion = version_str
    self.uiElemsBinder.versionTxt.text = AppInfo.GetFullVersion()
end

function M:GetClickLoginCB(cb, log_btn_id)
    local fun = function()
        --self:CheckGameVersion(cb)
        if log_btn_id ~= nil then
            CommonHelper.GameLogClickBtn(log_btn_id)
        end
        local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
        if sdkModel:IsAgreementPopup() then
            UIHelper.ShowView(UIViewDef.AgreementPopup, function()
                cb(self)
            end)
        else
            cb(self)
        end
        -- if not self:AgreementCheckAndTip() then
        --     return
        -- end
    end
    return fun
    --return cb
end

function M:AgreementCheckAndTip()
    if not self.agree_toggle:IsSelect() then
        CommonHelper.ShowTips(i18NStr.LOGIN_AGREEMENT_TIPS)
        return false
    end
    return true
end

function M:OnOutBtnPressUp(elapseTime)
    log("OnOutBtnPressUp elapseTime = %s", elapseTime)
    if elapseTime > 30 then
        self.gmElemsBinder.passwordInput.gameObject:SetActive(true)
    end
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.inputTimerTable ~= nil then
        self.inputTimerTable:Clear()
        self.inputTimerTable = nil
    end
    self.is_line_login_expire = nil
    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        FixedUpdateBeat:Remove(self.OnAcceleration, self)
    end
    self.isLoginTweening = false;
    UpdateBeat:Remove(self.OnKeyCodeUpdate, self)
end

function M:OnChangeServerIp(ip)
    AppInfo.SetGameAddress(ip)
    self.gmElemsBinder.serverInput.text = ip
end

function M:OnChangeWebIp(text)
    local address = string.split(text, " ")
    AppInfo.SetWebIps(address[1], address[2] or "8000")
    self.gmElemsBinder.gmInput.text = text
end

--region -- apple login
--[[
    点击登录失败后返回
    AuthorizationErrorCode
    1000:Unknown
    1001:Canceled
    1002:InvalideResponse
    1003:NotHandled
    1004:Failed

    nil:CredentialState Revoked/NotFound
]]
function M:OnAppleReLogin(code)
    log("OnAppleReLogin %s", code)
    --1000:需要去设置中授权
    if code == 1001 or code == 1000 then
        --user canceled
        return
    end
    --self.uiElemsBinder.signInWithAppleButton:SetActive(true)
    csharp.LoginSdkMgr:SignInWithApple()
    --需要使用SignInWithApple重新登录
    self.re_sign_in_with_apple = true
end

--[[
    登录成功
]]
function M:OnAppleSuccess(appleUserId, credential)
    CommonHelper.GameFlowLog("login_apple");
    self.appleUserId = appleUserId
    self.apple_identity_token = csharp.Util.ByteToString(credential.IdentityToken)
    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.Apple
end

--[[
    使用上次存储的信息登录成功
]]
function M:OnAppleLastLoginSuccess(appleUserId, IdentityToken)
    CommonHelper.GameFlowLog("login_apple");
    self.appleUserId = appleUserId
    self.apple_identity_token = IdentityToken

    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.Apple
end
--endregion apple login

--region facebook login
--尝试使用上次记录登录
function M:FaceBookLoginByRecord()
    CommonHelper.GameFlowLog("login_facebook");
    csharp.FaceBookSdk.AttemptLastLogin(function(access_token)
        -- body
        self:OnFaceBookLoginSuccess(access_token.TokenString)
    end,
            function()
                --没有记录，直接登录
                self:FaceBookLogin()
            end)
end

function M:FaceBookLogin()
    csharp.FaceBookSdk.FBLogin(function(access_token)
        self:OnFaceBookLoginSuccess(access_token.TokenString)
    end,
            function(isCancel, errorInfo)
                if not isCancel then
                    --local message = GlobalData.Language == 0 and "Facebook login failed, please check your account" or "Facebook登录失败,请检查您的账号"
                    CommonHelper.ShowTips(i18NStr.LOGINVIEW_FB_LOGIN_FAILED_TIPS)
                    logWarn("fb login failed %s", errorInfo)
                end
            end)
end

function M:OnFaceBookLoginSuccess(TokenString)
    log("OnFaceBookLoginSuccess token = %s", TokenString)
    self.facebook_token = TokenString

    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.FaceBook
end
--endregion facebook login

--region line sdk

function M:LineLogin()
    csharp.LineSdkMgr.LineLogin({ "profile", "openid" }, function(login_result)
        self:OnLineLoginSuccess(login_result.AccessToken.Value)
        --ios下sdk自带的的缓存没用，手动加缓存
        if Channel.current.ostype == const.os_type.ios then
            local line_login_data = {}
            line_login_data.saveTime = os.time()
            line_login_data.expires_in = login_result.AccessToken.ExpiresIn
            line_login_data.token = login_result.AccessToken.Value
            CryptoPrefs.SetString(line_login_data_key, Json.encode(line_login_data))
        end
    end,
            function(error)
                CommonHelper.ShowTips(error.Message)
            end)
end

function M:OnLineLoginSuccess(access_token)
    CommonHelper.GameFlowLog("login_line");
    self.line_access_token = access_token
    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.Line
end
--endregion

--region Twitter
function M:OnTwitterLoginSuccess(data)
    CommonHelper.GameFlowLog("login_twitter");
    self.twitter_login_data = data
    self:ReqInitSession()
    self.login_type = EnumDefine.UserTokenType.Twitter
end
--endregion

--邮箱注册完成后
function M:OnEmailRegister(data, req_data)
    self.login_type = EnumDefine.UserTokenType.Email
    self.email_account = req_data.email
    self.email_password = req_data.src_passwd
    self:ReqInitSession()
end

function M:OnResetEmailPasswd(data, req_data)
    local uiElemsBinder = self.uiElemsBinder
    local emailBinder = self.emailBinder
    emailBinder.accountInput.text = req_data.email
    --重新输入一次密码
    emailBinder.passwordInput.text = ""
    --uiElemsBinder.passwordInput.text = req_data.passwd
end

function M:OnLoginLoadServerData(is_start)
    if is_start then
        UIHelper.ShowView(UIViewDef.Waiting, true)
    else
        UIHelper.HideView(UIViewDef.Waiting)
    end
end

function M:TryListenPCReturnKey()
    if not needReturnFlag then
        return
    end

    self.inputTimerTable:Append(function()

        if csharp.Input.GetKeyUp(csharp.KeyCode.Return) or csharp.Input.GetKeyUp(csharp.KeyCode.KeypadEnter) then
            local account = self.emailBinder.accountInput.text
            local pass = self.emailBinder.passwordInput.text

            local show_find = GameModules.UIMgr:IsViewShow(UIViewDef.EmailFindPassword.viewName)
            local show_reg = GameModules.UIMgr:IsViewShow(UIViewDef.EmailRegist.viewName)
            local show_find = GameModules.UIMgr:IsViewShow(UIViewDef.LoginAccountFind.viewName)
            local story_show = GameModules.UIMgr:IsViewShow(UIViewDef.StoryInterpretation.viewName)

            if show_find or show_reg or show_find or story_show then
                return
            end
            self:OnClickEmailLogin()
        end
    end, 0, -1)
end

local speed = 5
local max_move_distance = 50
local max_move_distance_h = 25
function M:OnAcceleration()
    if self.galleryUIElemsBinder and self.galleryUIElemsBinder.spineBg then
        --移动平台下动力感应
        local acceleration = csharp.Input.acceleration
        local spine_bg_pos = self.spine_bg_pos
        spine_bg_pos.x = spine_bg_pos.x + acceleration.x * speed
        spine_bg_pos.y = spine_bg_pos.y + acceleration.y * speed
        if spine_bg_pos.x > max_move_distance_h then
            spine_bg_pos.x = max_move_distance_h
        elseif spine_bg_pos.x < -max_move_distance_h then
            spine_bg_pos.x = -max_move_distance_h
        end
        if spine_bg_pos.y > max_move_distance then
            spine_bg_pos.y = max_move_distance
        elseif spine_bg_pos.y < -max_move_distance then
            spine_bg_pos.y = -max_move_distance
        end
        local spineBg = self.galleryUIElemsBinder.spineBg
        spineBg.localPosition = spine_bg_pos
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleTxt.text = i18NStr.LOGIN_TITLE
    uiElemsBinder.versionName.text = i18NStr.LOGIN_VERSION
    uiElemsBinder.agreeTxt.text = i18NStr.LOGIN_AGREEMENT
    uiElemsBinder.privateTxt.text = i18NStr.LOGIN_PRIVACY
    if CommonHelper.IsStoveOrDisplayGrac() then
        uiElemsBinder.gracRoot:SetActive(true)
    else
        uiElemsBinder.gracRoot:SetActive(false)
    end
    --uiElemsBinder.registTxt.text = i18NStr.LOGIN_TO_REGIST

    local emailBinder = self.emailBinder
    emailBinder.regist_txt.text = i18NStr.LOGIN_EMAIL_REGIST
    emailBinder.login_txt.text = i18NStr.LOGIN_EMAIL_LOGIN
    emailBinder.accountInput.placeholder.text = i18NStr.LOGIN_PLACEHOLDER_ACCOUNT
    emailBinder.passwordInput.placeholder.text = i18NStr.LOGIN_PLACEHOLDER_PASSWORD
    emailBinder.forgetPassword.text = i18NStr.LOGIN_FORGET_PASSWORD

    local platform1Binder = self.platform1Binder
    local platform2Binder = self.platform2Binder
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.bottomNode.transform)
    if self.galleryUIElemsBinder then
        LocalizationUtil.UpdateUILanguage(self.galleryUIElemsBinder)
    end
end

function M:OnKeyCodeUpdate()
    ---tab健切换操作栏
    if self.eventSystem.currentSelectedGameObject ~= nil and csharp.Input.GetKeyDown(csharp.KeyCode.Tab) then
        local selectObj = self.eventSystem.currentSelectedGameObject
        if selectObj == self.emailBinder.accountInputBtn.gameObject then
            self.eventSystem:SetSelectedGameObject(self.emailBinder.passwordInputBtn.gameObject)
        end
    end
end

function M:OnLoginResourceCheck(callBack)
    self.loginResourceLoadManager:CheckResourceLoad(callBack);
end

function M:OnLoginTween(callback)
    if self.isLoginTweening then
        return
    end
    self.isLoginTweening = true
    local loginSlider = self.uiElemsBinder.loginSlider
    self.uiElemsBinder.slider:SetActive(true)
    self.uiElemsBinder.center:SetActive(false)
    self.uiElemsBinder.autoLoginRoot:SetActive(false)
    loginSlider.value = 0
    self.uiElemsBinder.stateLable.text = i18NStr.Resource_download_tips_2;
    csharp.Util.DOTweenFloatTo(function(x)
        loginSlider.value = x
    end, 0.7, 1, 1):OnComplete(function()
        --self.isLoginTweening = false
        if callback then
            callback()
        end
    end)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.ReconnectConfirm,i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
        UnityEngine.Application.Quit()
    end)
end

return M
