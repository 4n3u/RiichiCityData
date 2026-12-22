--[[
    %@des
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
---@type UIViewBase
local M = class(UIViewBase)

local tabNames = {i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_1,i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_2,i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_3,i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_4}
local tab_clolors = {
    Color.New(88 / 255, 140 / 255, 191 / 255, 1),
    Color.New(1, 1, 1, 1),
}
local EnRewardType = {}
EnRewardType.Type1 = 1
EnRewardType.Type2 = 2
EnRewardType.Type3 = 3

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCampMeleeRewardViewBinder
---@field closeBtn ButtonAnimation
---@field tabList UnityEngine.RectTransform
---@field tab UnityEngine.GameObject
---@field tabShow UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field content UnityEngine.RectTransform
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field rewardTipText UnityEngine.UI.Text

---@class ActivityCampMeleeRewardItemBinder
---@field conent UnityEngine.RectTransform
---@field rewardItem UnityEngine.GameObject
---@field campFlag UnityEngine.GameObject
---@field realRankGo UnityEngine.GameObject
---@field realRank UnityEngine.UI.Text
---@field rewardRank UnityEngine.UI.Text
---@field campLogoImg UnityEngine.UI.Image
---@field specialRank UnityEngine.UI.Image
---@field campName UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityCampMeleeRewardViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------


function M:OnInit(viewGo)
    local tabCount = #tabNames
    local tabList = {}
    for i=1,tabCount do
        if i == 1 then
            table.insert(tabList,self.uiElemsBinder.tab)
        else
            local tabGo = FunctionUtil.newObject(self.uiElemsBinder.tab, self.uiElemsBinder.tabList)
            table.insert(tabList,tabGo)
        end
    end
    self.selectIdx = 1
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.list_view = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
    self.tab_comp = MultiToggleComp.new(tabList, self.selectIdx, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(tabNames)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow()
    local teamBattleInfo = self.activityModel:GetTeamBattleInfoData()
    self.activityData = teamBattleInfo.activityInfo
    self:OnTabChange(self.selectIdx)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:GetRewardData()
    local data
    if self.selectIdx == EnRewardType.Type1 then
        data = self.activityData.teamRankAwardsConfig
        self.uiElemsBinder.rewardTipText.text = i18NStr.FLKZ_SUPPORT_REGULAR_REWARD_1
    elseif self.selectIdx == EnRewardType.Type2 then
        data = self.activityData.roleRankAwardsConfig
        self.uiElemsBinder.rewardTipText.text = i18NStr.FLKZ_SUPPORT_REGULAR_REWARD_1
    elseif self.selectIdx == EnRewardType.Type3 then
        data = self.activityData.teamConfig
        self.uiElemsBinder.rewardTipText.text = i18NStr.ACTIVITY_RIVALRY_REWARD_TIPS_1
    end
    return data
end

function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    if idx == #tabNames then
        self.uiElemsBinder.rulePanel:SetActive(true)
        self.uiElemsBinder.rewardListView:SetActive(false)
        self.uiElemsBinder.titleShow:SetActive(false)
    else
        self.uiElemsBinder.rulePanel:SetActive(false)
        self.uiElemsBinder.rewardListView:SetActive(true)
        self.uiElemsBinder.titleShow:SetActive(true)
        self.selectIdx = idx
        local rewardItems = self:GetRewardData()
        self.list_view:UpdateListData(rewardItems)
        self.list_view:ScrollTo(1)
    end
end

function M:OnInitItem(item_info)
    local elemsBinder = CommonHelper.GetUIElemBinder(item_info.itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.list = SimpleListView.new(elemsBinder.conent, elemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
end

function M:OnUpdateItem(item_info, data, data_idx)
    ---@type ActivityCampMeleeRewardItemBinder
    local elemsBinder = item_info.elemsBinder
    local rewardData = {}
    if self.selectIdx == EnRewardType.Type1 then
        ---@type TeamBattleTeamRankAwardsConfig
        local campTypeData = data
        elemsBinder.campFlag:SetActive(false)
        elemsBinder.rewardRank.gameObject:SetActive(false)
        rewardData = campTypeData.awards
        if campTypeData.rank <= 3 then
            elemsBinder.realRankGo:SetActive(false)
            elemsBinder.specialRank.gameObject:SetActive(true)
            elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..campTypeData.rank)
            elemsBinder.specialRank:SetNativeSize()
        else
            elemsBinder.specialRank.gameObject:SetActive(false)
            elemsBinder.realRankGo:SetActive(true)
            elemsBinder.realRank.text = data.rank
            if campTypeData.rank >= 1000 then
                elemsBinder.realRank.text = "999+"
            end
        end
    elseif self.selectIdx == EnRewardType.Type2 then
        ---@type TeamBattleRoleRankAwardsConfig
        local campTypeData = data
        elemsBinder.rewardRank.gameObject:SetActive(true)
        rewardData = campTypeData.awards
        elemsBinder.campFlag:SetActive(false)
        elemsBinder.realRankGo:SetActive(false)
        elemsBinder.specialRank.gameObject:SetActive(false)
        if campTypeData.surpass and campTypeData.surpass > 0 then
            elemsBinder.rewardRank.text = string.format(i18NStr.ACTIVITY_RIVALRY_REWARD_RANK_2,campTypeData.surpass)
        else
            elemsBinder.rewardRank.text = string.format(i18NStr.ACTIVITY_RIVALRY_REWARD_RANK_1,campTypeData.minRank,campTypeData.maxRank)
        end
    elseif self.selectIdx == EnRewardType.Type3 then
        ---@type TeamBattleTeamConfig
        local campTypeData = data
        elemsBinder.rewardRank.gameObject:SetActive(false)
        local reward = {}
        table.insert(reward,campTypeData.joinAward)
        rewardData = reward
        elemsBinder.campFlag:SetActive(true)
        elemsBinder.realRankGo:SetActive(false)
        elemsBinder.specialRank.gameObject:SetActive(false)
        elemsBinder.teamImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CampMelee", "center_selecttoggle_logo_"..campTypeData.id)
        elemsBinder.teamImg:SetNativeSize()
        elemsBinder.campName.text = i18NStr["TEAM_NAME_"..campTypeData.id]
    end
    item_info.list:UpdateListData(rewardData)
end

function M:OnInitRewardItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.ClickReward, item_info)
end

function M:OnUpdateRewardItem(item_info, data, data_idx)
    local item_cfg = Configuration.item_config[data.itemID or data.itemId]
    data.num = data.itemNum
    local elemsBinder = item_info.elemsBinder
    if item_cfg ~= nil then
        ItemHelper.UpdateItemData(elemsBinder, data, self.uiResLoaderCmptCache)
    end
end

function M:ClickReward(go,item_info )
    local awardData = item_info.data;
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, awardData, pos)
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

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    local tabNames = {i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_1,i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_2,i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_3,i18NStr.ACTIVITY_RIVALRY_REWARD_TAB_4}
    self.tab_comp:UpdateName(tabNames)
end

return M
