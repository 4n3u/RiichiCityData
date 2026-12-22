--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/4 19:10:21
    Comment: 邮箱注册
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
local needReturnFlag = csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer or csharp.Application.isEditor  or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer



function M:ctor()
end

function M:OnInit(viewGo)
    self.inputTimerTable = TimerTable.new()
    self.timerTable = TimerTable.new()
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.registBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.registRoot)
    self.setPasswordBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.setPasswordRoot)
end

function M:OnShow()
    self.curStage = 1
    self:SwitchPanel(false,true)
    local SDKModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    self.SDKModel = SDKModel
    self.registBinder.codeBtn:SetActive(true)
    CommonHelper.GameFlowLog("login_register_verification_clickable");
    self.registBinder.codeCD:SetActive(false)
    self.registBinder.accountTips.text = ""

    self.pass_eye_show = false
    self.account_eye_show = true
    self:TryListenPCReturnKey()
    self:RefreshAccountEye()
    self:RefreshPassEye()
    CommonHelper.GameFlowLog("login_email_popup_display");
end

--订阅事件
function M:OnInitEvent()
    local registBinder = self.registBinder
    UITools.AddSelfClickHandle(self, registBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, registBinder.emailRegistBtn, self.OnClickEmailRegist)
    UITools.AddSelfClickHandle(self, registBinder.codeBtn, self.OnClickCode)

    UITools.AddSelfButtonClick(self, registBinder.accountInputBtn, self.accountInputBtn)
    UITools.AddSelfButtonClick(self, registBinder.passwordInputBtn, self.passwordInputBtn)
    --UITools.AddSelfClickHandle(self, registBinder.codeBtn, self.OnClickCode)
    

    local setPasswordBinder = self.setPasswordBinder
    UITools.AddSelfClickHandle(self, setPasswordBinder.closeBtn, self.OnClickPasswordClose)
    UITools.AddSelfClickHandle(self, setPasswordBinder.retBtn, self.OnClickRet)
    UITools.AddSelfClickHandle(self, setPasswordBinder.okBtn, self.OnClickOk)

    

    

    
    
    UITools.AddSelfClickHandle(self,registBinder.eyeAccountBtn,self.OnClickEyeAccountBtn)
    UITools.AddSelfClickHandle(self,setPasswordBinder.eyePassBtn,self.OnClickEyePasswordBtn)

    Event.AddSelfListener(self, NetEvt.sendEmailCode, self.OnSendEmailCode)
    Event.AddSelfListener(self, NetEvt.emailVerify, self.OnEmailVerify)
    Event.AddSelfListener(self, NetEvt.emailRegister, self.OnEmailRegister)

   
end

function M:accountInputBtn( ... )
    CommonHelper.GameFlowLog("login_register_input_email_click");
end

function M:passwordInputBtn( ... )
    CommonHelper.GameFlowLog("login_register_input_code_click");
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

function M:OnClickEmailRegist()
    
    local registBinder = self.registBinder
    CommonHelper.GameFlowLog("login_email_register_click");
    local code_str = registBinder.passwordInput.text
    if code_str == nil or code_str == "" or utf8.len(code_str) ~= 6 then
        CommonHelper.ShowTips(i18NStr.EMAIL_REGIST_CODE_INVALID)
        return
    end
    self.regist_code = code_str
    self.SDKModel:emailVerify(self.regist_email, code_str, EnumDefine.VerifyCode.Register)

end

function M:OnClickCode()
    CommonHelper.GameFlowLog("login_register_verification_click");
    local registBinder = self.registBinder
    local email = registBinder.accountInput.text
    if email == nil or email == "" then
        CommonHelper.ShowTips(i18NStr.EMAIL_INPUT_ACCOUNT_EMPTY)
        return
    end
    if not LuaUtil.CheckEmail(email) then
        CommonHelper.ShowTips(i18NStr.LOGIN_EMAIL_INVALID)
        return
    end
    self.regist_email = email
    self.SDKModel:sendEmailCode(email, EnumDefine.VerifyCode.Register)
end

function M:OnClickPasswordClose()
    self:SwitchPanel(false)
end

function M:OnClickRet()
    self:SwitchPanel(false)
end

function M:OnClickOk()
    CommonHelper.GameFlowLog("login_email_login_click");
    CommonHelper.GameFlowLog("login_register_confirm_click");
    local setPasswordBinder = self.setPasswordBinder
    local password = setPasswordBinder.passwordInput.text
    if password == nil or password == "" then
        CommonHelper.ShowTips(i18NStr.EMAIL_INPUT_PASSWORD_EMPTY)
        return
    end
    local password_len = utf8.len(password)
    if password_len < 6 or password_len > 12 then
        CommonHelper.ShowTips(i18NStr.EMIAL_PASSWORD_INVALID)
        return
    end

    --含有空格
    if string.find(password," ") ~= nil then
        CommonHelper.ShowTips(i18NStr.EMIAL_PASSWORD_INVALID)
        return 
    end

    --带有中文
    if LuaUtil.HasChineseStr(password) then
        CommonHelper.ShowTips(i18NStr.EMIAL_PASSWORD_INVALID)
        return 
    end

    self.SDKModel:emailRegister(self.regist_email, self.regist_code, password)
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

    --self.uiElemsBinder.registRoot:SetActive(not is_set_password)
    --self.uiElemsBinder.setPasswordRoot:SetActive(is_set_password)

    local registBinder = self.registBinder
    registBinder.codeBtn:SetActive(true)
    CommonHelper.GameFlowLog("login_register_verification_clickable");
    registBinder.codeCD:SetActive(false)
    if is_set_password == true then

    else
        CommonHelper.GameFlowLog("login_register_popup_display");
    end
end

function M:OnCDTimer()
    local registBinder = self.registBinder
    registBinder.codeCDTxt.text = string.format("%ss", self.cd_time)
    self.cd_time = self.cd_time - 1
    if self.cd_time < 0 then
        registBinder.codeBtn:SetActive(true)
        CommonHelper.GameFlowLog("login_register_verification_clickable");
        registBinder.codeCD:SetActive(false)
    end
end

function M:OnSendEmailCode(data, req_data)
    
    if not GameModules.CheckHttpCode(data, false) then
        self.registBinder.accountTips.text = i18NStr["error_code_" .. data.code]
        return
    end
    self.registBinder.accountTips.text = ""
    --registBinder.codeBtn:SetActive(false)
    --registBinder.codeCD:SetActive(true)
    local registBinder = self.registBinder
    registBinder.codeBtn:SetActive(false)
    registBinder.codeCD:SetActive(true)
     CommonHelper.GameFlowLog("login_register_verification_unclickable");
    self.timerTable:StopAll()
    self.timerTable:Append(self.OnCDTimer, 1, 60, self)
    self.cd_time = 60
    self:OnCDTimer()
end

function M:OnEmailVerify(data, req_data)
    self.timerTable:StopAll()
    self:SwitchPanel(true)
end

function M:OnEmailRegister(data, req_data)
    --注册成功直接登录（在LoginView里面处理了）
end

--pc端回车键事件
function M:TryListenPCReturnKey()

    if not needReturnFlag then
        return
    end
    self.inputTimerTable:Append(function()
       if csharp.Input.GetKeyUp(csharp.KeyCode.Return) then
        if self.curStage == 1 then
            self:OnClickEmailRegist()
        else
            self:OnClickOk()
        end
       end
    end, 0,-1)
end


function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local registBinder = self.registBinder
    registBinder.titleTxt.text = i18NStr.EMAIL_REGIST_TITLE
    registBinder.accountInput.placeholder.text = i18NStr.LOGIN_PLACEHOLDER_ACCOUNT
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
