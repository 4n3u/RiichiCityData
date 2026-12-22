local MultiToggleComp =  require "UIView.Common.MultiToggleComp"

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local function isDMMAndroid()
    return AppInfo.Channel == ChannelName.dmm
        and csharp.Application.platform == csharp.RuntimePlatform.Android
end

local tab_clolors = {
    Color.New(39 / 255, 76 / 255, 117 / 255, 1),
    Color.New(1, 1, 1, 1),
}

local idx_to_view = {
    [1] = UISubViewDef.GameSetNormal,
    [2] = UISubViewDef.GameSetSound,
    [3] = UISubViewDef.GameSetMatch,
    [4] = UISubViewDef.GameSetShowRole,
    [5] = UISubViewDef.GameSetAccount,
    [6] = UISubViewDef.GameSetDownload
}

local tabGameLog = {
    "setting_general",
    "setting_sound",
    "setting_game",
    "setting_rolehide",
    "setting_account",
    "setting_download",
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.customerSystemModel  = GameModules.ModelMgr:GetModel(EModelType.CustomerSystemModel)    
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
end

function M:OnShow(idx,subType,param,fromType)
    self.fromType = fromType or EnumDefine.SettingFromType.Other
    if idx == nil then
        idx = 1
    end
    self:OnTabChange(idx)
    self.tab_comp:SetSelect(idx)
    --设置打点
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallSetting)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    --为0获取所有角色列表
    playerModel:getRoleInfo(0)
    if subType ~= nil then
        if UIViewDef[subType] ~= nil then
            UIHelper.ShowView(UIViewDef[subType],param,fromType);
        end
    end
    self:OnMsgUnReadUpdate()
    self:CheckKoreanTag()
    self:RefreshDMMVisibility()
    CommonHelper.GameFlowLog("aciton_settings")
end

function M:CheckKoreanTag()
    if CommonHelper.IsStoveOrDisplayGrac() then
        self.uiElemsBinder.commonKoreanGameWarning:SetActive(true);
    else
        self.uiElemsBinder.commonKoreanGameWarning:SetActive(false);
    end
end

--订阅事件
function M:RefreshDMMVisibility()
    if AppInfo.Channel ~= ChannelName.dmm then
        return
    end

    self.uiElemsBinder.mailboxBtn.gameObject:SetActive(false)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.switchAccount, self.OnClickSwitchAccount)
    UITools.AddSelfClickHandle(self, uiElemsBinder.questionBtn, self.OnClickQuestion)
    UITools.AddSelfClickHandle(self, uiElemsBinder.giftBtn, self.OnClickGiftBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.clauseBtn, self.OnClickClauseBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mailboxBtn, self.OnClickMailboxBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitGameBtn, self.OnClickExitGame)
    Event.AddSelfListener(self, InternalEvt.on_guide_click_event, self.OnGuideClickEvent)
    Event.AddSelfListener(self, NetEvt.msg_unread_update, self.OnMsgUnReadUpdate)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

--[[function M:OnClickSwitchAccount()
    CommonHelper.ShowMessageBoxBtn2(i18NStr.SET_CHANGE_ACCOUNT_TIPS, nil, function()
        ServerConnecter.StopConnect()
        GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
    end)
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType();
    if pre_proce_type == EProceStateType.Hall then
        CommonHelper.GameFlowLog("mainpage_logout");
    end
end]]

function M:OnTabChange(idx, pre_select_idx)
    self.cur_select_tab_idx = idx
    if pre_select_idx ~= nil then
        self:CloseChildView(idx_to_view[pre_select_idx])
        --self.uiElemsBinder.panels[pre_select_idx]:SetActive(false)
    end
    self:ShowChildView(self.uiElemsBinder.childTrans, idx_to_view[idx],self.fromType)
    if AppInfo.Channel == ChannelName.dmm then
        self.uiElemsBinder.mailboxBtn.gameObject:SetActive(false)
    elseif idx_to_view[idx] == UISubViewDef.GameSetAccount then
        self.uiElemsBinder.mailboxBtn.gameObject:SetActive(false)
    else
        self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local user_data =  self.playerModel:GetUserData()
        self.uiElemsBinder.mailboxBtn.gameObject:SetActive(user_data.email == "")
    end
    CommonHelper.GameFlowLog(tabGameLog[idx], self.fromType)
end

function M:OnClickQuestion()

    if isDMMAndroid() then
        UIHelper.ShowView(UIViewDef.PrivacyPop, true)
        return
    end

    UIHelper.ShowView(UIViewDef.Contact,true)
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType();
    if pre_proce_type == EProceStateType.Hall then
        CommonHelper.GameFlowLog("mainpage_feedback");
    end
end

function M:OnClickGiftBtn()
    UIHelper.ShowView(UIViewDef.RedeemCode)
    CommonHelper.GameFlowLog("aciton_account_gift_code")
end

function M:OnClickClauseBtn()
    UIHelper.ShowView(UIViewDef.PrivacyPop)
end

function M:OnClickMailboxBtn()
    UIHelper.ShowView(UIViewDef.EmailBind)
end

function M:OnClickExitGame()
    if csharp.Application.isEditor then
        return
    end
    UIHelper.ShowView(UIViewDef.ReconnectConfirm,i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
        UnityEngine.Application.Quit()
    end)
    CommonHelper.GameFlowLog("setting_exit",self.fromType) 
    CommonHelper.GameFlowLog("aciton_settings_exit_click")
    --CommonHelper.ShowConfirm(i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
    --    csharp.Application.Quit()
    --end)
end


function M:OnGuideClickEvent(event_type)
    --TODO 新手引导后续待改
    if event_type == EnumDefine.GuideEvent.OpenFanType then
        self.tab_comp:SetSelect(2)
        self:OnTabChange(2,1)
    end
end

function M:OnMsgUnReadUpdate(_)
    local unread_count = self.customerSystemModel:GetUnReadMsgCount()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.redPoint:SetActive(unread_count > 0)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)

    local tab_names = {}
    tab_names[1] = i18NStr["SETTINGS_TAB_GENERAL"]
    tab_names[2] = i18NStr["SETTINGS_TAB_AUDIO"]
    tab_names[3] = i18NStr["SETTINGS_TAB_MATCH"]
    tab_names[4] = i18NStr["SETTINGS_CHARACTER_DISPLAY"]
    tab_names[5] = i18NStr["SETTINGS_TAB_ACCOUNT"]
    tab_names[6] = i18NStr["Resource_download_tab"]
    self.tab_comp:UpdateName(tab_names)
    uiElemsBinder.exitGameTxt.text = i18NStr.SETTINGS_Exit_Game
    uiElemsBinder.titleName.text = i18NStr.SET_TITLE
    uiElemsBinder.switchAccountTxt.text = i18NStr.SETTINGS_ACCOUNT_EMAIL
    uiElemsBinder.versionTxt.text = string.format(i18NStr.SET_CUR_VERSION, AppInfo.GetFullVersion())
    self:CheckKoreanTag()
end

return M
