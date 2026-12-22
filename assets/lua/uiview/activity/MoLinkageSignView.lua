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
---@class MoLinkageSignViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field dayTextImg UnityEngine.UI.Image
---@field activityTimeText UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type MoLinkageSignViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rewardItemBindrList = {}
    for index,itemGo in pairs(self.uiElemsBinder.rewardItemList) do
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        UITools.AddSelfClickHandle(self, binder.itemClick, self.OnClickRewradItem, index)
        table.insert(self.rewardItemBindrList,binder)
    end

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activityData)
    self.activityData = activityData
    local time_desc = string.format(i18NStr.ACTIVITY_IMAGE_TIME,DateUtil.FormatServerTime3(self.activityData.startTime),DateUtil.FormatServerTime(self.activityData.receiveEndTime))
    self.uiElemsBinder.activityTimeText.text = time_desc
    self.activityModel:moSignPage()
    local d,h,m = DateUtil.TimeToDMS(self.activityData.endTime)
    if h > 0 or m > 0 then
        d = d + 1
    end
    if d > 10 then
        d = 10
    elseif d <= 0 then
        d = 1
    end
    self.uiElemsBinder.dayTextImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MoLinkageSign", "enter_mocheckin_countdown2_"..d)
    --csharp.CryptoPrefs.SetInt("liandongqiandao_"..GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID() or 0 .. d,1)
    CommonHelper.GameFlowLog("activity_memories_sign_in_display")
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.moSignPage, self.RefershView)
    Event.AddSelfListener(self, NetEvt.moSignAward, self.RefershViewNew)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

---@class MoLinkageSignRewardItemBinder
---@field itemClick UnityEngine.GameObject
---@field itemMask UnityEngine.GameObject
---@field itemRed UnityEngine.GameObject
---@field itemIcon UnityEngine.UI.Image
---@field itemNumber UnityEngine.UI.Text

function M:RefershViewNew()
    self.activityModel:moSignPage()
end

function M:RefershView()
    ---@type MoSignPageData
    local data = self.activityModel:GetMoSignPageData()
    ---@param binder MoLinkageSignRewardItemBinder
    for i,binder in pairs(self.rewardItemBindrList) do
        ---@type MoSignAwardData
        local rewardData = data.awards[i]
        local item_cfg = Configuration.item_config[rewardData.itemID]
        binder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        binder.itemIcon:SetNativeSize()
        binder.itemNumber.text = rewardData.itemNum
        --0:不可领取 1:可以领取 2:已经领取
        binder.itemMask:SetActive(rewardData.status == 2)
        binder.itemRed:SetActive(rewardData.status == 1)

    end

end

function M:OnClickRewradItem(go,index)
    local isAimActivtyEnd = self.activityModel:CheckMoSignIsActivityEnd(2,true,true)
    if isAimActivtyEnd then
        self:OnClickClose()
    end

    ---@type MoSignPageData
    local data = self.activityModel:GetMoSignPageData()
    ---@type MoSignAwardData
    local rewardData = data.awards[index]
    if rewardData.status ~= 1 then
        CommonHelper.GameFlowLog("activity_memories_sign_in_reward_view_click")
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = rewardData.itemID, num = rewardData.itemNum}, go.transform.position)
        return
    end
   self.activityModel:moSignAward(rewardData.id,rewardData.itemID,rewardData.itemNum)
    CommonHelper.GameFlowLog("activity_memories_sign_in_reward_claim_click",index)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
