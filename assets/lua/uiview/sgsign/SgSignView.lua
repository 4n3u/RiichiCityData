--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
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
---@class SgSignViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field shareBtn UnityEngine.GameObject
---@field shareRewardTips UnityEngine.GameObject
---@field shareRewardImg UnityEngine.UI.Image
---@field shareRewardNumText UnityEngine.UI.Text
---@field timeText UnityEngine.UI.Text
---@field titleTimeImg UnityEngine.UI.Image
---@field dayNumImg UnityEngine.UI.Image
---@field dayImg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type SgSignViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rewardItemBindrList = {}
    for index,itemGo in pairs(self.uiElemsBinder.signItemList) do
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        local rewardBinder = CommonHelper.GetUIElemBinder(binder.rewardItem)
        UITools.AddSelfClickHandle(self, rewardBinder.rewardItemClick, self.OnClickRewradItem, index)
        UITools.AddSelfClickHandle(self, binder.signItemClick, self.OnClickSignRewradItem, index)
        table.insert(self.rewardItemBindrList,binder)
    end

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type SgActivityModel
    self.sgActivityModel = GameModules.ModelMgr:GetModel(EModelType.SgActivityModel)

    self.activityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.SgSign)
end

function M:OnShow()
    --local startHM = string.format("<color=#ee3238> %s</color>",DateUtil.FormatServerTimeHM(self.activityData.startTime))
    --local endHM = string.format("<color=#ee3238> %s</color>",DateUtil.FormatServerTimeHM(self.activityData.receiveEndTime))
    --local time_desc = string.format(i18NStr.ACTIVITY_IMAGE_TIME,DateUtil.FormatServerTime3(self.activityData.startTime)..startHM,DateUtil.FormatServerTime3(self.activityData.receiveEndTime)..endHM)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.sg_activity_signin_time)
    self.sgActivityModel:sgSignPage()
    local dayNum = self:GetDayNum()
    self.uiElemsBinder.dayNumImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SgSign","center_event-starts_"..dayNum,  self.uiResLoaderCmptCache)
    self.uiElemsBinder.dayNumImg:SetNativeSize()
    --csharp.CryptoPrefs.SetInt("liandongqiandao_"..GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID() or 0 .. d,1)
    CommonHelper.GameFlowLog("activity_sg_sign_in_display")
end

function M:GetDayNum()
    local d,h,m = DateUtil.TimeToDMS(self.activityData.endTime)
    if h > 0 or m > 0 then
        d = d + 1
    end
    if d > 12 then
        d = 12
    elseif d <= 0 then
        d = 1
    end
    return d
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.shareBtn, self.OnClickShareBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.shareRewardTips.gameObject, self.OnClickShareTipsBtn)


    Event.AddSelfListener(self, NetEvt.sgSignPage, self.RefershView)
    Event.AddSelfListener(self, NetEvt.sgSignAward, self.RefershViewNew)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershViewNew()
    self.sgActivityModel:sgSignPage()
    self.activityModel:activityList()
end

function M:RefershView()
    ---@type SgSignPageData
    local signData = self.sgActivityModel:GetSgSignPageData()
    ---@param binder
    for i,binder in pairs(self.rewardItemBindrList) do
        local rewardBinder = CommonHelper.GetUIElemBinder(binder.rewardItem)
        ---@type SgSignAwardData
        local rewardData = signData.awards[i]
        local item_cfg = Configuration.item_config[rewardData.itemID]
        rewardBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        rewardBinder.icon:SetNativeSize()
        rewardBinder.numText.text = rewardData.itemNum
        rewardBinder.getMask:SetActive(rewardData.status == 2)
        --0:不可领取 1:可以领取 2:已经领取
        binder.finishedFlag:SetActive(rewardData.status == 2)
        binder.reddot:SetActive(rewardData.status == 1)
        binder.curSelectFlag:SetActive(rewardData.status == 1)
        if rewardData.status == 1 then
            self.curDayNum = i
        end
    end


    if not signData.shareAwardsReceived then
        self.uiElemsBinder.shareRewardTips.gameObject:SetActive(true)
        local cfg_item = Configuration.item_config[signData.shareAwards[1].itemId]
        self.uiElemsBinder.shareRewardImg.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        self.uiElemsBinder.shareRewardImg:SetNativeSize()
        self.isCanGetReward = true
    else
        self.uiElemsBinder.shareRewardTips.gameObject:SetActive(false)
    end
end

function M:OnClickRewradItem(go,index)
    local isAimActivtyEnd = self.sgActivityModel:CheckSgSignIsActivityEnd(2,true,true)
    if isAimActivtyEnd then
        self:OnClickClose()
    end

    ---@type SgSignPageData
    local data = self.sgActivityModel:GetSgSignPageData()
    ---@type SgSignAwardData
    local rewardData = data.awards[index]
    CommonHelper.GameFlowLog("activity_sg_sign_in_reward_view_click",index)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = rewardData.itemID, num = rewardData.itemNum}, go.transform.position)
end

function M:OnClickSignRewradItem(go,index)
    local isAimActivtyEnd = self.sgActivityModel:CheckSgSignIsActivityEnd(2,true,true)
    if isAimActivtyEnd then
        self:OnClickClose()
    end
    if self.curDayNum ~= index then
        return
    end
    ---@type SgSignPageData
    local data = self.sgActivityModel:GetSgSignPageData()
    ---@type SgSignAwardData
    local rewardData = data.awards[index]
    local rewards = {{itemID = rewardData.itemID,category = 0,num = rewardData.itemNum}}
    if rewardData.status ~= EnumDefine.TaskStatus.Finish then
        self.sgActivityModel:sgSignAward(rewards,0)
    end
    CommonHelper.GameFlowLog("activity_sg_sign_in_reward_claim_click",index)
end


function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:OnClickShareTipsBtn()
    self.uiElemsBinder.shareRewardTips.gameObject:SetActive(false)
end

function M:OnClickShareBtn()
    ---@type SgSignPageData
    local signData = self.sgActivityModel:GetSgSignPageData()
    UIHelper.ShowView(UIViewDef.SgSignShare,signData.shareAwards)
    CommonHelper.GameFlowLog("activity_sg_share_entry_click")
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("SgSignPanel_Close")
    self:DelayClose(0.25)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    local curLanguage = LocalizationUtil.GetLanguage()
    local dayImg = "center_even_day"
    if curLanguage == LanguageType.English then
        local dayNum = self:GetDayNum()
        if dayNum % 2 == 0 then
            dayImg = "center_even_days"
        end
    end
    self.uiElemsBinder.dayImg.sprite = LocalizationUtil.GetLanSprite(dayImg, "SgSign", self.uiResLoaderCmptCache)
end

return M
