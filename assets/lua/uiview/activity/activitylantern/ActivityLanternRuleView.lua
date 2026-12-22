--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityLanternRuleViewBinder
---@field closeBtn ButtonAnimation
---@field titleTxt UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field activity1View UnityEngine.GameObject
---@field activity2View UnityEngine.GameObject
---@field roleHeadGo UnityEngine.GameObject
---@field noneImg UnityEngine.GameObject
---@field rewardRecordItem UnityEngine.GameObject
---@field rewardRecordLayout UnityEngine.RectTransform
---@field activity1Scroll UnityEngine.UI.ScrollRect
---@field activity2Scroll UnityEngine.UI.ScrollRect
---@field contentTxtTime2 UnityEngine.UI.Text
---@field contentTxtTime1 UnityEngine.UI.Text
---@field specialRoleList UnityEngine.RectTransform
---@field normalRoleList UnityEngine.RectTransform
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type ActivityLanternRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.tabBinders = {}
    for i,tabItem in pairs(self.uiElemsBinder.tabList) do
        self.tabBinders[i] = CommonHelper.GetUIElemBinder(tabItem)
    end
    self.curSelectTab = 1
    ---@type ActivityLanternModel
    self.activityLanternModel = GameModules.ModelMgr:GetModel(EModelType.ActivityLanternModel)

    self.specialPackRoleList = SimpleListView.new(self.uiElemsBinder.specialRoleList, self.uiElemsBinder.roleHeadGo, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.normalRoleList = SimpleListView.new(self.uiElemsBinder.normalRoleList, self.uiElemsBinder.roleHeadGo, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.rewardRecordList = SimpleListView.new(self.uiElemsBinder.rewardRecordLayout, self.uiElemsBinder.rewardRecordItem, self.OnInitRewardRecord, self.OnUpdateRewardRecord, self)
end

function M:OnShow(select_tab)
    self.curSelectTab = select_tab or 1
    self:UpdateTabState()
    self:OnClickTabClick(nil,self.curSelectTab)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)

    for i,tabItem in pairs(self.uiElemsBinder.tabList) do
        local tabBinder = self.tabBinders[i]
        UITools.AddSelfClickHandle(self, tabBinder.tabClick, self.OnClickTabClick,i)
    end

    Event.AddSelfListener(self, NetEvt.lanternQuizAwardFlow, self.OnLanternQuizAwardFlow)  --放在规则页面
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateView()
    self.uiElemsBinder.activity1View:SetActive(self.curSelectTab == 1)
    self.uiElemsBinder.activity2View:SetActive(self.curSelectTab == 2)
    if self.curSelectTab == 1 then
        self.activityLanternModel:lanternQuizAwardFlow()
    elseif self.curSelectTab == 2 then
        self.specialPackRoleList:UpdateListData(self.activityLanternModel:GetActivityRoleRateCfg(true))
        self.normalRoleList:UpdateListData(self.activityLanternModel:GetActivityRoleRateCfg())
    end
end


function M:OnInitRoleHead(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.roleHeadGo, self.OnClickRoleHead, item_info)
end

function M:OnClickRoleHead(go,item_info)
    local roleId = item_info.data
    UIHelper.ShowView(UIViewDef.Role,roleId)
end

function M:OnUpdateRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local roleId = data
    elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(roleId, 0,0, self.uiResLoaderCmptCache)
end

function M:OnInitRewardRecord(item_info)
    local elemsBinder = item_info.elemsBinder
    --UITools.AddSelfClickHandle(self, elemsBinder.bgNormal, self.OnClickShopItem, item_info)
end

function M:OnUpdateRewardRecord(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    ---@type lanternQuizAwardFlow
    local recordData = data
    elemsBinder.indexText.text = data_idx
    local date = DateUtil.FormatUnixTime2Date(recordData.CreateTime)
    elemsBinder.timeText.text = string.format("%s-%s-%s %s:%s:%s",self:AddZeroNum(date.year),self:AddZeroNum(date.month),self:AddZeroNum(date.day),self:AddZeroNum(date.hour),self:AddZeroNum(date.minute),self:AddZeroNum(date.second))
    local item_cfg = Configuration.item_config[recordData.ItemId]
    elemsBinder.rewardIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    elemsBinder.rewardIcon:SetNativeSize()
    elemsBinder.rewardNum.text = "x"..recordData.Count
end

function M:AddZeroNum(num)
    num = tonumber(num)
    local resultStr
    if num and num >= 0 and num < 10 then
        resultStr = "0"..num
    else
        resultStr = tostring(num)
    end
    return resultStr
end


function M:OnLanternQuizAwardFlow()
    ---@type lanternQuizAwardFlow[]
    local recordData = self.activityLanternModel:GetLanternQuizAwardFlow()
    if recordData and #recordData > 0 then
        self.uiElemsBinder.rewardListLayout.gameObject:SetActive(true)
        self.uiElemsBinder.noneImg:SetActive(false)
        self.rewardRecordList:UpdateListData(recordData)
    else
        self.uiElemsBinder.rewardListLayout.gameObject:SetActive(false)
        self.uiElemsBinder.noneImg:SetActive(true)
    end

end

function M:OnClickTabClick(go,index)
    self.curSelectTab = index
    self:UpdateTabSelectState()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.activity1View:SetActive(index == 1)
    uiElemsBinder.activity2View:SetActive(index == 2)
    uiElemsBinder.titleTxt.text = index == 1 and i18NStr.LANTERN_RIDDLES_RULE_POPUP_TITLE or i18NStr.LANTERN_TEAM_UP_DRAW_RULE_POPUP_TITLE
    self:UpdateView()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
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

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.contentTxtTime1.text = DateUtil.TransLocalTimeByStr(i18NStr.LANTERN_RIDDLES_TIME)
    self.uiElemsBinder.contentTxtTime2.text = DateUtil.TransLocalTimeByStr(i18NStr.LANTERN_TEAM_UP_DRAW_TIME)
end

return M
