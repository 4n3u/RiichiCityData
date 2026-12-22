--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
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
---@class GHLinkageSignViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field shareRewardTips UnityEngine.GameObject
---@field shareBtn UnityEngine.GameObject
---@field dayTextImg UnityEngine.UI.Image
---@field daysImg UnityEngine.UI.Image
---@field activityTimeText UnityEngine.UI.Text
---@field shareMsgConentText UnityEngine.UI.Text
---@field daysImg UnityEngine.UI.Image
---@field shareRewardImg UnityEngine.UI.Image
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type GHLinkageSignViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rewardItemBindrList = {}
    for index,itemGo in pairs(self.uiElemsBinder.rewardItemList) do
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        UITools.AddSelfClickHandle(self, binder.itemIcon.gameObject, self.OnClickRewradItem2, index)
        UITools.AddSelfClickHandle(self, binder.itemClick, self.OnClickRewradItem, index)
        UITools.AddSelfClickHandle(self, binder.rewardClick, self.OnClickRewradItem, index)
        table.insert(self.rewardItemBindrList,binder)
    end

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activityData)
    self.activityData = activityData
    self.timerTable = TimerTable.new()
    --"<color=#ee3238> %s</color>"
--[[    local startHM = string.format(" %s",DateUtil.FormatServerTimeHM(self.activityData.startTime))
    local endHM = string.format(" %s",DateUtil.FormatServerTimeHM(self.activityData.receiveEndTime))
    local time_desc = string.format(i18NStr.ACTIVITY_IMAGE_TIME,DateUtil.FormatServerTime3(self.activityData.startTime)..startHM,DateUtil.FormatServerTime3(self.activityData.receiveEndTime)..endHM)
    ]]
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_gh_sigh_in_time)
    self.activityModel:ghSignPage()
    local d,h,m = DateUtil.TimeToDMS(self.activityData.endTime)
    if h > 0 or m > 0 then
        d = d + 1
    end
    if d > 11 then
        d = 11
    elseif d <= 0 then
        d = 1
    end

    self.uiElemsBinder.dayTextImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLinkageSign", "center_countdown_numbers_"..d)
    self.uiElemsBinder.dayTextImg:SetNativeSize()
    self.uiElemsBinder.daysImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLinkageSign", d > 1 and "center_countdown_days" or "center_countdown_day")
    --[[if LocalizationUtil.GetLanguage() == LanguageType.English and d > 1 then
        self.uiElemsBinder.daysImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("OVLinkageSign", "time_desc_2s_en")
    else
        self.uiElemsBinder.daysImg.sprite = LocalizationUtil.GetLanSprite("time_desc_2", "AKSign", self.uiResLoaderCmptCache)
    end]]
    self.uiElemsBinder.daysImg:SetNativeSize()
    CommonHelper.GameFlowLog("activity_gh_sign_in_display")
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.shareBtn, self.OnClickShareBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.shareRewardTips.gameObject, self.OnClickShareTipsBtn)

    Event.AddSelfListener(self, NetEvt.ghSignPage, self.RefershView)
    Event.AddSelfListener(self, NetEvt.ghSignAward, self.RefershViewNew)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershViewNew()
    self.activityModel:ghSignPage()
end

function M:RefershView()
    ---@type DrsignAwardData
    local data = self.activityModel:GetGHSignPageData()
    ---@param binder MoLinkageSignRewardItemBinder
    for i,binder in pairs(self.rewardItemBindrList) do
        ---@type SgSignAwardData
        local rewardData = data.awards[i]
        local item_cfg = Configuration.item_config[rewardData.itemID]
        binder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        binder.itemIcon:SetNativeSize()
        binder.itemNumber.text = "x"..rewardData.itemNum
        --0:不可领取 1:可以领取 2:已经领取
        binder.itemMask:SetActive(rewardData.status == 2)
        binder.canGetFlag:SetActive(rewardData.status == 1)
        binder.rewardClick:SetActive(rewardData.status == 1)
        binder.locked:SetActive(rewardData.status == 0)
        if rewardData.status == 1 then
            self.curDayNum = i
        end
    end

    if not data.shareAwardsReceived then
        self.uiElemsBinder.shareRewardTips.gameObject:SetActive(true)
        local cfg_item = Configuration.item_config[data.shareAwards[1].itemId]
        self.uiElemsBinder.shareRewardImg.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        self.uiElemsBinder.shareRewardImg:SetNativeSize()
    else
        self.uiElemsBinder.shareRewardTips.gameObject:SetActive(false)
    end
end

function M:OnClickRewradItem2(go,index)
    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.GHSign)
    if isAimActivtyEnd then
        self:OnClickClose()
    end

    ---@type SgSignPageData
    local data = self.activityModel:GetGHSignPageData()
    ---@type SgSignAwardData
    local rewardData = data.awards[index]
    CommonHelper.GameFlowLog("activity_gh_sign_in_reward_view_click",index)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = rewardData.itemID, num = rewardData.itemNum}, go.transform.position)
end

function M:OnClickRewradItem(go,index)
    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.GHSign)
    if isAimActivtyEnd then
        self:OnClickClose()
    end
    if self.curDayNum ~= index then
        return
    end
    ---@type SgSignPageData
    local data = self.activityModel:GetGHSignPageData()
    ---@type SgSignAwardData
    local rewardData = data.awards[index]
    local rewards = {{itemID = rewardData.itemID,category = 0,num = rewardData.itemNum}}
    if rewardData.status ~= EnumDefine.TaskStatus.Finish then
        self.activityModel:ghSignAward(rewards,0)
    end
    CommonHelper.GameFlowLog("activity_gh_sign_in_reward_claim_click",index)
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


function M:OnClickShareTipsBtn()
    self.uiElemsBinder.shareRewardTips.gameObject:SetActive(false)
end

function M:OnClickShareBtn()
    ---@type SgSignPageData
    local signData = self.activityModel:GetGHSignPageData()
    UIHelper.ShowView(UIViewDef.GHLinkageShare,signData.shareAwards)
    CommonHelper.GameFlowLog("activity_gh_share_entry_click")
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("GHLinkageSign_Close")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M

