--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/16 12:09:32
    Comment: 
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local tabNames = {string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"1"),string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"2-3"),string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"4-6"),string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"7-9")}

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}

function M:ctor()
end

function M:GetRewardData()
    local rewardMapItems = {
        [1] = {
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_1,rewards = {{itemID = 10007,num = 5},{itemID = 10002,num = 100000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_2,rewards = {{itemID = 10007,num = 3},{itemID = 10002,num = 50000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_3,rewards = {{itemID = 10007,num = 1},{itemID = 10002,num = 30000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_4,rewards = {{itemID = 10002,num = 20000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_5,rewards = {{itemID = 10002,num = 10000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_6,rewards = {{itemID = 10002,num = 5000}}},
        },
        [2] = {
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_1,rewards = {{itemID = 10007,num = 3},{itemID = 10002,num = 50000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_2,rewards = {{itemID = 10007,num = 2},{itemID = 10002,num = 30000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_3,rewards = {{itemID = 10007,num = 1},{itemID = 10002,num = 20000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_4,rewards = {{itemID = 10002,num = 10000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_5,rewards = {{itemID = 10002,num = 5000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_6,rewards = {{itemID = 10002,num = 3000}}},
        },
        [3] = {
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_1,rewards = {{itemID = 10007,num = 2},{itemID = 10002,num = 30000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_2,rewards = {{itemID = 10007,num = 1},{itemID = 10002,num = 20000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_3,rewards = {{itemID = 10007,num = 1},{itemID = 10002,num = 10000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_4,rewards = {{itemID = 10002,num = 5000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_5,rewards = {{itemID = 10002,num = 3000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_6,rewards = {{itemID = 10002,num = 2000}}},
        },
        [4] = {
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_1,rewards = {{itemID = 10007,num = 2},{itemID = 10002,num = 20000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_2,rewards = {{itemID = 10007,num = 1},{itemID = 10002,num = 10000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_3,rewards = {{itemID = 10002,num = 5000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_4,rewards = {{itemID = 10002,num = 3000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_5,rewards = {{itemID = 10002,num = 2000}}},
            {rewardName = i18NStr.FLKZ_SUPPORT_REGULAR_RANK_6,rewards = {{itemID = 10002,num = 1000}}},
        },
    }
    return rewardMapItems
end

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
end


function M:OnShow()
    local rewardMapItems = self:GetRewardData()
    self.list_view:UpdateListData(rewardMapItems[self.selectIdx])
end

function M:OnInitItem(item_info)
    local elemsBinder = CommonHelper.GetUIElemBinder(item_info.itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.list = SimpleListView.new(elemsBinder.conent, elemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.rewardRank.text = data.rewardName
    item_info.list:UpdateListData(data.rewards)
end

function M:OnInitRewardItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.ClickReward, item_info)
end

function M:OnUpdateRewardItem(item_info, data, data_idx)
    local item_cfg = Configuration.item_config[data.itemID]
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


function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx
    local rewardMapItems = self:GetRewardData()
    self.list_view:UpdateListData(rewardMapItems[self.selectIdx])
    self.list_view:ScrollTo(1)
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
    tabNames = {string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"1"),string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"2-3"),string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"4-6"),string.format(i18NStr.FLKZ_SUPPORT_REGULAR_REWARD,"7-9")}
    if self.tab_comp then
        self.tab_comp:UpdateName(tabNames,#tabNames)
    end
end

return M
