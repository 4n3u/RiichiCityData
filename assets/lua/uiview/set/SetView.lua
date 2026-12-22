--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/9 18:57:48
    Comment: 设置界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIToggleComp =  require "UIView.Common.UIToggleComp"

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(246 / 255, 241 / 255, 1, 1),
    Color.New(134 / 255, 165 / 255, 235 / 255, 1),
}

local idx_to_view = {
    [1] = UISubViewDef.SetBase,
    [2] = UISubViewDef.FanYi,
    [3] = UISubViewDef.GameRule,
    [5] = UISubViewDef.SetRoleSound,
    [4] = UISubViewDef.Privacy,
    [6] = UISubViewDef.BindAccount
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")

    local uiElemsBinder = self.uiElemsBinder
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
end

function M:OnShow(idx)
    --self.timerTable = TimerTable.new()
    if idx == nil then
        idx = 1
    end
    self:OnTabChange(idx)
    self.tab_comp:SetSelect(idx)
    --设置打点
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallSetting)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.switchAccount, self.OnClickSwitchAccount)
    UITools.AddSelfClickHandle(self, uiElemsBinder.questionBtn, self.OnClickQuestion)
    UITools.AddSelfClickHandle(self, uiElemsBinder.newPlayerBtn, self.OnClickNewPlayer)

    Event.AddSelfListener(self, InternalEvt.on_guide_click_event, self.OnGuideClickEvent)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

 function M:OnClickClose()
     self:Close()
 end

function M:OnClose()
    Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.SettingClose)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickSwitchAccount()
    CommonHelper.ShowMessageBoxBtn2(i18NStr.SET_CHANGE_ACCOUNT_TIPS, nil, function()
        ServerConnecter.StopConnect()
        GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
    end)
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType();
    if pre_proce_type == EProceStateType.Hall then
        CommonHelper.GameFlowLog("mainpage_logout");
    end
end

function M:OnTabChange(idx, pre_select_idx)
    self.cur_select_tab_idx = idx
    if pre_select_idx ~= nil then
        self:CloseChildView(idx_to_view[pre_select_idx])
        --self.uiElemsBinder.panels[pre_select_idx]:SetActive(false)
    end
    self:ShowChildView(self.uiElemsBinder.childTrans, idx_to_view[idx])
end

function M:OnClickQuestion()
    UIHelper.ShowView(UIViewDef.Contact)
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType();
    if pre_proce_type == EProceStateType.Hall then
        CommonHelper.GameFlowLog("mainpage_feedback");
    end
end




function M:OnClickNewPlayer()

    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType();
    if pre_proce_type ~= EProceStateType.Hall then
        local tip = i18NStr.GUIDE_CANNOT_ENTER_1
        if pre_proce_type == EProceStateType.Guide then
            tip =  i18NStr.GUIDE_CANNOT_ENTER_2
        end
        CommonHelper.ShowTips(tip)
        return 
    end
    CommonHelper.ShowConfirm(i18NStr.SET_CHECK_GUIDE_TIPS, function()
        self:Close()
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartGameTeaching()
    end)

    if pre_proce_type == EProceStateType.Hall then
        CommonHelper.GameFlowLog("mainpage_tutorial");
    end
end

function M:OnGuideClickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.OpenFanType then
        self.tab_comp:SetSelect(2)
        self:OnTabChange(2,1)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder

    local tab_names = {}
    for i = 1, 6 do
        tab_names[i] = i18NStr["SET_TAB_NAME_" .. i]
    end
    self.tab_comp:UpdateName(tab_names)

    uiElemsBinder.titleName.text = i18NStr.SET_TITLE
    uiElemsBinder.switchAccountTxt.text = i18NStr.SET_SWITCH_ACCOUNT
    uiElemsBinder.versionTxt.text = string.format(i18NStr.SET_CUR_VERSION, AppInfo.GetFullVersion())
end

return M
