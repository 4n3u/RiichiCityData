--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/11/3 10:29:56
    Comment: 账号删除流程
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local link_color = Color.New(56 / 255,192 / 255,232 / 255)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local panelBinders = {}
    self.panelBinders = panelBinders
    for idx, panelGo in ipairs(uiElemsBinder.panels) do
        panelBinders[idx] = CommonHelper.GetUIElemBinder(panelGo)
    end
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    for idx, panelGo in ipairs(uiElemsBinder.panels) do
        if idx == 1 then
            panelGo:SetActive(true)
        else
            panelGo:SetActive(false)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    local pane1Binder = self.panelBinders[1]
    UITools.AddSelfButtonClick(self, pane1Binder.copyBtn, self.OnClickCopyBtn, 1)
    UITools.AddSelfButtonClick(self, pane1Binder.cancleBtn, self.OnClickCancle)
    UITools.AddSelfButtonClick(self, pane1Binder.startBtn, self.OnClickStartBtn, 1)
    UITools.AddSelfColorClick(self, pane1Binder.contentTxt, self.OnClickContentURL, link_color, "38C0E8")

    local pane2Binder = self.panelBinders[2]
    UITools.AddSelfButtonClick(self, pane2Binder.cancleBtn, self.OnClickCancle)
    UITools.AddSelfButtonClick(self, pane2Binder.startBtn, self.OnClickStartBtn, 2)
    self.panel2_toggle = UIToggleComp.new(pane2Binder.checkBox, false, nil, nil, self)

    local pane3Binder = self.panelBinders[3]
    UITools.AddSelfButtonClick(self, pane3Binder.cancleBtn, self.OnClickCancle)
    UITools.AddSelfButtonClick(self, pane3Binder.startBtn, self.OnClickStartBtn, 3)
    self.panel3_toggle = MultiToggleComp.new(pane3Binder.toggles, 1, nil, nil, self)

    local pane4Binder = self.panelBinders[4]
    UITools.AddSelfButtonClick(self, pane4Binder.startBtn, self.OnClickStartBtn, 4)

    Event.AddSelfListener(self, NetEvt.applyCancelAccount, self.OnApplyCancleAccount)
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
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    --UIHelper.HideView(UIViewDef.GameSet)
end

function M:OnClickCopyBtn(go, idx)
    csharp.NativeBridge.CopyTextToClipboard(i18NStr.ACCOUNT_DELETE_OFFICE_EMAIL)
    CommonHelper.ShowTips(i18NStr.NOTICE_COPY_EMAIL_TIPS)
end

function M:OnClickCancle()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    --UIHelper.HideView(UIViewDef.GameSet)
end

function M:OnClickContentURL()
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        csharp.Application.OpenURL("https://www.mahjong-jp.com/privacyPolicy")
    else
        csharp.Application.OpenURL("https://www.mahjong-jp.com/en/privacyPolicy")
    end
end

function M:OnClickStartBtn(go, idx)
    local uiElemsBinder = self.uiElemsBinder
    if idx == 2 then
        --检测checkbox有没有勾选
        if not self.panel2_toggle:IsSelect() then
            CommonHelper.ShowTips(i18NStr.DELETE_ACCOUNT_CHECKBOX_UNSELECT)
            return
        end
        --更新下一个panel
        local pane3Binder = self.panelBinders[3]
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local user_data =  playerModel:GetUserData()
        if user_data.email == nil or user_data.email == "" then
            pane3Binder.bandEmailInput.placeholder.text = i18NStr.ACCOUNT_DELETE_UNBIND_EMAIL
            pane3Binder.bandEmailInput.text = ""
            pane3Binder.bandEmailInput.interactable = false
            self.src_band_email = nil
        else
            self.src_band_email = user_data.email
        end
    end
    if idx == 3 then
        local pane3Binder = self.panelBinders[3]
        self.is_charge = self.panel3_toggle:GetSelectIdx() == 1
        self.band_email = pane3Binder.bandEmailInput.text
        self.contack_email = pane3Binder.contackEmailInput.text
        self.delete_reason = pane3Binder.reasonInput.text
        if self.src_band_email ~= nil then
            if self.band_email == nil or self.band_email == "" then
                CommonHelper.ShowTips(i18NStr.ACCOUNT_DELETE_BAND_EMAIL_EMPTY)
                return
            end
        end
        if self.contack_email == nil or self.contack_email == "" then
            CommonHelper.ShowTips(i18NStr.ACCOUNT_DELETE_CONTACT_EMAIL_EMPTY)
            return
        end
        if not LuaUtil.CheckEmail(self.contack_email) then
            CommonHelper.ShowTips(i18NStr.ACCOUNT_DELETE_CONTACT_EMAIL_ERR)
            return
        end

        --下一个显示4，刷新下email
        local pane4Binder = self.panelBinders[4]
        pane4Binder.mail_url_txt.text = self.contack_email

        GameModules.ModelMgr:GetModel(EModelType.SDK):applyCancelAccount(self.is_charge, self.band_email, self.contack_email, self.delete_reason)
        return
    end

    if idx == 4 then
        self:Close()
    else
        --[[uiElemsBinder.panels[idx]:SetActive(false)
        uiElemsBinder.panels[idx + 1]:SetActive(true)]]
        --播放动画
        uiElemsBinder.panelsAnimator[idx]:Play("CloseSwitch_common")
        self.timerTable:Append(function()
            uiElemsBinder.panels[idx + 1]:SetActive(true)
            uiElemsBinder.panels[idx]:SetActive(false)
            uiElemsBinder.panelsAnimator[idx + 1]:Play("OpenSwitch_common")
        end,0.2,1)
    end
end

function M:OnApplyCancleAccount(data, req_data)
    if data.status == EnumDefine.UserStatus.ApplyReject then
        --拒绝了
        local content = string.format(i18NStr.ACCOUNT_DELETE_STAT2, data.cancelContactEmail)
        UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, nil, i18NStr.COMMON_NAME_OK)
        self:Close()
    else
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.panels[3]:SetActive(false)
        uiElemsBinder.panels[4]:SetActive(true)
        local pane4Binder = self.panelBinders[4]
        pane4Binder.contentTxt2.text = DateUtil.TransDefaultTime(i18NStr.ACCOUNT_DELETE_STEP4_2,data.cancelEndAt)
    end
    
end

function M:UpdateLanguage()
    local pane1Binder = self.panelBinders[1]
    pane1Binder.titleTxt.text = i18NStr.ACCOUNT_DELETE_STEP1_TITLE
    pane1Binder.contentTxt.text = i18NStr.ACCOUNT_DELETE_STEP1_1
    pane1Binder.contentTxt2.text = i18NStr.ACCOUNT_DELETE_STEP1_2
    pane1Binder.mail_url_txt.text = i18NStr.ACCOUNT_DELETE_OFFICE_EMAIL
    pane1Binder.cancleBtnTxt.text = i18NStr.COMMON_NAME_QUXIAO
    pane1Binder.startBtnTxt.text = i18NStr.ACCOUNT_DELETE_START


    local pane2Binder = self.panelBinders[2]
    pane2Binder.titleTxt.text = i18NStr.ACCOUNT_DELETE_STEP2_TITLE
    pane2Binder.contentTxt.text = i18NStr.ACCOUNT_DELETE_STEP2_1
    pane2Binder.contentTxt2.text = DateUtil.TransLocalTimeByStr(i18NStr.ACCOUNT2_DELETE_STEP2_2)
    pane2Binder.contentTxt3.text = i18NStr.ACCOUNT2_DELETE_STEP2_4
    pane2Binder.cancleBtnTxt.text = i18NStr.COMMON_NAME_QUXIAO
    pane2Binder.startBtnTxt.text = i18NStr.ACCOUNT_DELETE_NEXT_STEP
    pane2Binder.checkTxt.text = i18NStr.ACCOUNT_DELETE_STEP2_CHECK

    local pane3Binder = self.panelBinders[3]
    pane3Binder.titleTxt.text = i18NStr.ACCOUNT_DELETE_STEP3_TITLE
    for i = 1, 6 do
        local key = "contentTxt" .. i
        if i == 1 then
            key = "contentTxt"
        end
        pane3Binder[key].text = i18NStr["ACCOUNT_DELETE_STEP3_" .. i]
    end
    pane3Binder.cancleBtnTxt.text = i18NStr.COMMON_NAME_QUXIAO
    pane3Binder.startBtnTxt.text = i18NStr.ACCOUNT_DELETE_SUBMIT
    pane3Binder.checkTxt1.text = i18NStr.ACCOUNT_DELETE_CHECK_1
    pane3Binder.checkTxt2.text = i18NStr.ACCOUNT_DELETE_CHECK_2
    pane3Binder.reasonInput.placeholder.text = i18NStr.ACCOUNT_DELETE_INPUT_PLACEHOLDER_REASON
    pane3Binder.bandEmailInput.placeholder.text = i18NStr.ACCOUNT_DELETE_INPUT_PLACEHOLDER_BANDEMAIL
    pane3Binder.contackEmailInput.placeholder.text = i18NStr.ACCOUNT_DELETE_INPUT_PLACEHOLDER_CONTACKEMAIL

    local pane4Binder = self.panelBinders[4]
    pane4Binder.titleTxt.text = i18NStr.ACCOUNT_DELETE_STEP4_TITLE
    pane4Binder.startBtnTxt.text = i18NStr.ACCOUNT_DELETE_START
    pane4Binder.contentTxt.text = i18NStr.ACCOUNT_DELETE_STEP4_1
    pane4Binder.contentTxt3.text = i18NStr.ACCOUNT2_DELETE_STEP4_3
end

return M
