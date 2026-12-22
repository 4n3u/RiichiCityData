--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/6 14:53:45
    Comment: steam活动
]]
--local TimerTable = require "Common/TimerTable"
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

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.award_binders = {}
    for _, awardGo in ipairs(uiElemsBinder.award_list) do
        self.award_binders[_] = CommonHelper.GetUIElemBinder(awardGo)
        awardGo:SetActive(false)
        UITools.AddSelfClickHandle(self, awardGo, self.OnClickAward, _)
    end
    uiElemsBinder.gotBtn:SetActive(false)
end

function M:OnShow(activity_data)
    --self.timerTable = TimerTable.new()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    activityModel:userSteamProgress(activity_data.activityId)
    self.activity_data = activity_data
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.goBtn, self.OnClickGoTo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.receiveBtn, self.OnClickReceive)
    UITools.AddSelfButtonClick(self, uiElemsBinder.bg1, self.OnClickBg1)
    UITools.AddSelfButtonClick(self, uiElemsBinder.bg2, self.OnClickBg2)
    UITools.AddSelfButtonClick(self, uiElemsBinder.bg3, self.OnClickBg3)
    UITools.AddSelfButtonClick(self, uiElemsBinder.bg4, self.OnClickBg4)

    Event.AddSelfListener(self, NetEvt.userSteamProgress, self.OnUserSteamProgress)
    Event.AddSelfListener(self, NetEvt.receiveSteamAward, self.OnReceiveSteamAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickAward(go, idx)
    local award = self.progress_data.awards[idx]
    UIHelper.ShowView(UIViewDef.ItemTips, award, go.transform.position)
end

function M:OnClickGoTo(go)
    if self.progress_data ~= nil then
        --csharp.Application.OpenURL(self.progress_data.linkUrl)
        CommonHelper.OpenURL(self.progress_data.linkUrl)
    end
end

function M:OnClickReceive()
    self.activityModel:receiveSteamAward(self.activity_data.activityId)
end

function M:OnClickBg1()
    if self.progress_data ~= nil then
        CommonHelper.OpenURL(self.progress_data.linkUrl)
    end
end

function M:OnClickBg2()
    if self.progress_data ~= nil then
        CommonHelper.OpenURL(self.progress_data.linkUrl)
    end
end

function M:OnClickBg3()
    if self.progress_data ~= nil then
        CommonHelper.OpenURL(self.progress_data.linkUrl)
    end
end

function M:OnClickBg4()
    if self.progress_data ~= nil then
        CommonHelper.OpenURL(self.progress_data.linkUrl)
    end
end

function M:OnUserSteamProgress(data, req_data)
    local uiElemsBinder = self.uiElemsBinder
    self.progress_data = data
    for _, award in ipairs(data.awards) do
        local binder = self.award_binders[_]
        uiElemsBinder.award_list[_]:SetActive(true)
        ItemHelper.UpdateItemData(binder, award, self.uiResLoaderCmptCache)
        binder.icon.transform.localScale = Vector3(0.8, 0.8, 0.8)
    end
    uiElemsBinder.receiveBtn.gameObject:SetActive(data.status ~= EnumDefine.TaskStatus.Received)
    uiElemsBinder.gotBtn:SetActive(data.status == EnumDefine.TaskStatus.Received)
end

function M:OnReceiveSteamAward(data, req_data)
    self.progress_data.status = EnumDefine.TaskStatus.Received
    self.uiElemsBinder.receiveBtn.gameObject:SetActive(false)
    self.uiElemsBinder.gotBtn:SetActive(true)
    CommonHelper.ShowReward(self.progress_data.awards)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
