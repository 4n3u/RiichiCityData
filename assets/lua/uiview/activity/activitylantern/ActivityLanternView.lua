--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityLanternViewBinder
---@field lanternGuessPanel UnityEngine.GameObject
---@field lanternGroupPanel UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject

function M:OnBindVariable()
    ---@type ActivityLanternViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.tabBinders = {}
    for i,tabItem in pairs(self.uiElemsBinder.tabList) do
        self.tabBinders[i] = CommonHelper.GetUIElemBinder(tabItem)
        --UITools.AddSelfClickHandle(self, self.tabBinders[i].tabClick, self.OnClickTabClick,i)
    end
    self.curSelectTab = 1
    ---@type ActivityLanternModel
    self.activityLanternModel = GameModules.ModelMgr:GetModel(EModelType.ActivityLanternModel)
    ---@type PayModel
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.guessView = self:CreateChildView(nil, UISubViewDef.ActivityLanternGuess, uiElemsBinder.lanternGuessPanel)
    self.groupView = self:CreateChildView(nil, UISubViewDef.ActivityLanternGroup, uiElemsBinder.lanternGroupPanel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ActivityLantern)
    if activity_data and activity_data.isShowSpecial then
        self.curSelectTab = 2
    else
        self.curSelectTab = 1
    end
    self:UpdateTabState()
    self:OnClickTabClick(nil,self.curSelectTab)
    self.payModel:getExchangeRate()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTips)

    for i,tabItem in pairs(self.uiElemsBinder.tabList) do
        local tabBinder = self.tabBinders[i]
        UITools.AddSelfClickHandle(self, tabBinder.tabClick, self.OnClickTabClick,i)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateTxtStyle(rot, sizeDelta)
    for _, elemsBinder in ipairs(self.tabBinders) do
        if elemsBinder.btnName ~= nil then
            local name_trans = elemsBinder.btnName.transform
            name_trans.localEulerAngles = rot
            name_trans.sizeDelta = sizeDelta
            local name_trans2 = elemsBinder.btnNameLight.transform
            name_trans2.localEulerAngles = rot
            name_trans2.sizeDelta = sizeDelta
        end
    end
end

function M:UpdateTabSelectState()
    for i,tabBinder in pairs(self.tabBinders) do
        tabBinder.btn_select:SetActive(self.curSelectTab == i)
        tabBinder.btnName.gameObject:SetActive(self.curSelectTab ~= i)
        tabBinder.btnNameLight.gameObject:SetActive(self.curSelectTab == i)
    end
end

function M:UpdateTabState()
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        self:UpdateTxtStyle(Vector3.New(0, 0, 90), Vector2.New(172, 65))
    elseif LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        self:UpdateTxtStyle(Vector3.New(0, 0, 0), Vector2.New(50, 180))
    else
        self:UpdateTxtStyle(Vector3.New(0, 0, 0), Vector2.New(65, 172))
    end
end

function M:UpdateView()
    if self.curSelectTab == 1 then
        CommonHelper.GameFlowLog("lantern_fair_riddles_display")
        self.guessView:Show()
    elseif self.curSelectTab == 2 then
        CommonHelper.GameFlowLog("lantern_fair_teamup_draw_click")
        self.groupView:Show()
    end
end

function M:OnClickTabClick(go,index)
    self.curSelectTab = index
    self:UpdateTabSelectState()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.lanternGuessPanel:SetActive(index == 1)
    uiElemsBinder.lanternGroupPanel:SetActive(index == 2)
    self:UpdateView()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTips()
    UIHelper.ShowView(UIViewDef.ActivityLanternRule,self.curSelectTab)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    --[[local groupBinder = CommonHelper.GetUIElemBinder(self.lanternGroupPanel)
    local guessBinder = CommonHelper.GetUIElemBinder(self.lanternGuessPanel)
    LocalizationUtil.UpdateUILanguage(groupBinder)
    LocalizationUtil.UpdateUILanguage(guessBinder)]]
end

return M
