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
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GHLycorisRewardRuleViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field rewardGetItem UnityEngine.GameObject
---@field scrollView UnityEngine.UI.ScrollRect
---@field content UnityEngine.RectTransform
---@field titleTxt UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type GHLycorisRewardRuleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type GHLycorisModel
    self.GHLycorisModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type MiningActivityData
    self.miningActivityData = nil

    self.reward_all_list_view = SimpleListView.new(self.uiElemsBinder.rewardItemAllConet, self.uiElemsBinder.rewardAllItem, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow()
    CommonHelper.GameFlowLog("activity_gh_cpm_info_display")
    self.GHLycorisModel:miningActivityHistory()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.miningActivityHistory, self.OnMiningActivityHistory)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnMiningActivityHistory()
    local miningActivityLevelHistoryInfos = self.GHLycorisModel:GetMiningActivityLevelHistoryInfos()
    self.maxRoundNum = miningActivityLevelHistoryInfos and #miningActivityLevelHistoryInfos or 1
    self.reward_all_list_view:UpdateListData(miningActivityLevelHistoryInfos)
end

function M:OnClickItem(go,item_info)
    local data = item_info.data
    local reward = data.awards and data.awards[1]
    if reward then
        if reward.category == EnumDefine.Category.Title then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, reward.itemId, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = reward.itemId, num = 1}, go.transform.position)
        end
    end
end

function M:OnInitChildItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickItem, item_info)
end

---@param data MiningActivityLevelAward
function M:OnUpdateChildItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local reward = data.awards and data.awards[1]
    elemsBinder.getFlag:SetActive(data.received)
    local item_cfg = Configuration.item_config[reward.itemId]
    if reward.category == EnumDefine.Category.Title then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.55, 0.55, 0.55)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(reward.itemId)
        elemsBinder.numText.text = ""
    else
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.numText.text = reward.count
    end

    local bgStr = (data_idx == 1 and reward.itemId ~= 10002) and "center_item1_item_goldgift_image_frame" or "center_item1_item_gift_image_frame"
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLycorisRule", bgStr)
    elemsBinder.icon:SetNativeSize()
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    --UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickItem, item_info)
    elemsBinder.reward_list_view = SimpleListView.new(elemsBinder.rewardConent, elemsBinder.rewardItem, self.OnInitChildItem, self.OnUpdateChildItem, self)
end

---@param data miningActivityLevelHistoryInfo
function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.level >= self.maxRoundNum then
        elemsBinder.titleTxt.text = string.format(i18NStr.act_gh_rule_prize_2,data.level)
    else
        elemsBinder.titleTxt.text = string.format(i18NStr.act_gh_rule_prize_1,data.level)
    end
    elemsBinder.reward_list_view:UpdateListData(data.levelAwards)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_gh_cpm_info_close")
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
