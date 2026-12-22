--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2021/11/4 19:10:21
    Comment: 账号绑定
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local needReturnFlag = csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer or csharp.Application.isEditor or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer


function M:ctor()
    
end

function M:OnInit(viewGo)
    self.inputTimerTable = TimerTable.new()
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    self.registBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.registRoot)
    self.setPasswordBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.setPasswordRoot)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow()

    self:SwitchPanel(false,true)
    local SDKModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    self.SDKModel = SDKModel
    self.registBinder.codeBtn:SetActive(true)
    self.registBinder.codeCD:SetActive(false)
    self.registBinder.accountTips.text = ""
    self.pass_eye_show = false
    self.account_eye_show = true
    self:TryListenPCReturnKey()
end

--订阅事件
function M:OnInitEvent()
    local registBinder = self.registBinder
    UITools.AddSelfClickHandle(self, registBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, registBinder.emailRegistBtn, self.OnClickEmailRegist)
    UITools.AddSelfClickHandle(self, registBinder.codeBtn, self.OnClickCode)

    local setPasswordBinder = self.setPasswordBinder
    UITools.AddSelfClickHandle(self, setPasswordBinder.closeBtn, self.OnClickPasswordClose)
    UITools.AddSelfClickHandle(self, setPasswordBinder.retBtn, self.OnClickRet)
    UITools.AddSelfClickHandle(self, setPasswordBinder.okBtn, self.OnClickOk)

    Event.AddSelfListener(self, NetEvt.sendEmailCode, self.OnSendEmailCode)
    Event.AddSelfListener(self, NetEvt.emailVerify, self.OnEmailVerify)
    Event.AddSelfListener(self, NetEvt.bindEmail, self.OnBindEmail)


    UITools.AddSelfClickHandle(self,registBinder.eyeAccountBtn,self.OnClickEyeAccountBtn)
    UITools.AddSelfClickHandle(self,setPasswordBinder.eyePassBtn,self.OnClickEyePasswordBtn)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--绑定面板点击确定回调

function M:OnClickEmailRegist()
    local registBinder = self.registBinder
    --registBinder.accountInput
    local code_str = registBinder.passwordInput.text
    if code_str == nil or code_str == "" or utf8.len(code_str) ~= 6 then
        registBinder.accountTips.text = i18NStr.EMAIL_REGIST_CODE_INVALID
        return
    end
    registBinder.accountTips.text = ""
    self.regist_code = code_str
    local email = self.regist_email
    self.SDKModel:emailVerify(self.regist_email, code_str, EnumDefine.VerifyCode.BindEmail)
end

function M:OnClickCode()
    local registBinder = self.registBinder
    local email = registBinder.accountInput.text
    if email == nil or email == "" then
        self.registBinder.accountTips.text = i18NStr.EMAIL_INPUT_ACCOUNT_EMPTY
        return
    end
    self.registBinder.accountTips.text = ""

    if not LuaUtil.CheckEmail(email) then
        self.registBinder.accountTips.text = i18NStr.LOGIN_EMAIL_INVALID
        return
    end
    self.registBinder.accountTips.text = ""

    self.regist_email = email
    local lan_code = LocalizationUtil.GetLanguageCode()
    self.playerModel:sendEmailCode(email,EnumDefine.VerifyCode.BindEmail,lan_code)
end

function M:OnClickPasswordClose()
    self:SwitchPanel(false)
end

function M:OnClickRet()
    self:SwitchPanel(false)
end

function M:OnClickOk()
    local setPasswordBinder = self.setPasswordBinder
    local password = setPasswordBinder.passwordInput.text
    if password == nil or password == "" then
        setPasswordBinder.passTip.text = i18NStr.EMAIL_INPUT_PASSWORD_EMPTY
        return
    end
    
    local password_len = utf8.len(password)
    if password_len < 6 or password_len > 12 then
        setPasswordBinder.passTip.text = i18NStr.EMIAL_PASSWORD_INVALID
        return
    end
    
    --含有空格
    if string.find(password," ") ~= nil then
        setPasswordBinder.passTip.text = i18NStr.EMIAL_PASSWORD_INVALID
        return 
    end

    --带有中文
    if LuaUtil.HasChineseStr(password) then
        setPasswordBinder.passTip.text = i18NStr.EMIAL_PASSWORD_INVALID
        return 
    end

    setPasswordBinder.passTip.text = ""
    
    local email = self.regist_email
    local code = self.regist_code

    ---do something...
    local md5_pass = csharp.Util.md5(password)
    self.playerModel:bindEmail(email,code,md5_pass)
end

function M:SwitchPanel(is_set_password,isShow)
    self.curStage = is_set_password and 2 or 1
    if self.curStage == 1 then
        if isShow then
            self.uiElemsBinder.registRoot:SetActive(true)
            self.uiElemsBinder.setPasswordRoot:SetActive(false)
        else
            self.uiElemsBinder.setPasswordRootAnimator:Play("CloseSwitch_common")
            self.timerTable:Append(function()
                self.uiElemsBinder.registRoot:SetActive(true)
                self.uiElemsBinder.setPasswordRoot:SetActive(false)
                self.uiElemsBinder.registRootAnimator:Play("OpenSwitch_common")
            end,0.2,1)
        end
    elseif self.curStage == 2 then
        self.uiElemsBinder.registRootAnimator:Play("CloseSwitch_common")
        self.timerTable:Append(function()
            self.uiElemsBinder.registRoot:SetActive(false)
            self.uiElemsBinder.setPasswordRoot:SetActive(true)
            self.uiElemsBinder.setPasswordRootAnimator:Play("OpenSwitch_common")
        end,0.2,1)
    end

    local registBinder = self.registBinder
    registBinder.codeBtn:SetActive(true)
    registBinder.codeCD:SetActive(false)
end

function M:OnCDTimer()
    local registBinder = self.registBinder
    registBinder.codeCDTxt.text = string.format("%ss", self.cd_time)
    self.cd_time = self.cd_time - 1
    if self.cd_time < 0 then
        registBinder.codeBtn:SetActive(true)
        registBinder.codeCD:SetActive(false)
    end
end

function M:OnSendEmailCode(data, req_data)
    if not GameModules.CheckHttpCode(data, false) then
        self.registBinder.accountTips.text = i18NStr["error_code_" .. data.code]
        return
    end
    CommonHelper.ShowTips(i18NStr.SEND_BIND_EMAIL_SUCCESS)
    self.registBinder.accountTips.text = ""
    local registBinder = self.registBinder
    registBinder.codeBtn:SetActive(false)
    registBinder.codeCD:SetActive(true)
    self.timerTable:StopAll()
    self.timerTable:Append(self.OnCDTimer, 1, 60, self)
    self.cd_time = 60
    self:OnCDTimer()
end

function M:OnEmailVerify(data, req_data)
    self.timerTable:StopAll()
    self:SwitchPanel(true)
end

function M:OnBindEmail(data,req_data)
    
    CommonHelper.ShowTips(i18NStr.BIND_SUCCESS_TIP)
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    local last_login_type = loginModel:GetLastLoginType()
    if last_login_type == EnumDefine.UserTokenType.Twitter then
        loginModel:SetLastLoginType(EnumDefine.UserTokenType.Email)
    end
    self:Close()
end

function M:OnClickEyeAccountBtn()
    self.account_eye_show = not self.account_eye_show
    self:RefreshAccountEye()
end
 
 
function M:OnClickEyePasswordBtn()
    self.pass_eye_show = not self.pass_eye_show
    self:RefreshPassEye()
end

function M:RefreshAccountEye()
    local accountEle =  CommonHelper.GetUIElemBinder(self.registBinder.eyeAccountBtn)
    accountEle.eyeOpen:SetActive(self.account_eye_show)
    accountEle.eyeClose:SetActive(not self.account_eye_show)
    local passct = self.account_eye_show and csharp.InputField.ContentType.Standard or csharp.InputField.ContentType.Password
    self.registBinder.accountInput.contentType  = passct
    self.registBinder.accountInput:ForceLabelUpdate()
end

function M:RefreshPassEye()

    local passEle =  CommonHelper.GetUIElemBinder(self.setPasswordBinder.eyePassBtn)
    passEle.eyeOpen:SetActive(self.pass_eye_show)
    passEle.eyeClose:SetActive(not self.pass_eye_show)
    local passct = self.pass_eye_show and csharp.InputField.ContentType.Standard or csharp.InputField.ContentType.Password
    self.setPasswordBinder.passwordInput.contentType  = passct
    self.setPasswordBinder.passwordInput:ForceLabelUpdate()
end


--pc端回车键事件
function M:TryListenPCReturnKey()

    if not needReturnFlag then
        return
    end
    self.inputTimerTable:Append(function()
       if csharp.Input.GetKeyUp(csharp.KeyCode.Return) then
        local uiElemsBinder = self.uiElemsBinder
        if uiElemsBinder.registRoot.activeSelf then
            self:OnClickEmailRegist()
        else
            self:OnClickOk()
        end
       end
    end, 0,-1)
end


function M:UpdateLanguage()
  
    local registBinder = self.registBinder
    registBinder.titleTxt.text = i18NStr.TO_BIND_MAIL
    registBinder.accountInput.placeholder.text = i18NStr.INPUT_BIND_EMAIL
    registBinder.passwordInput.placeholder.text = i18NStr.LOGIN_PLACEHOLDER_CODE
    registBinder.regist_txt.text = i18NStr.EMAIL_REGIST_BTN_NAME
    registBinder.codeName.text = i18NStr.LOGIN_BTN_CODE_NAME

    local setPasswordBinder = self.setPasswordBinder
    setPasswordBinder.titleTxt.text = i18NStr.EMAIL_SETPASSWORD_TITLE
    setPasswordBinder.passwordInput.placeholder.text = i18NStr.LOGIN_PLACEHOLDER_SETPASSWORD
    setPasswordBinder.ret_txt.text = i18NStr.REGIST_SETPASSWORD_BTN_RET
    setPasswordBinder.ok_txt.text = i18NStr.REGIST_SETPASSWORD_BTN_OK
end

return M
