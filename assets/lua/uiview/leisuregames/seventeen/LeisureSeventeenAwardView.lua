local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.awardListViews = {}
    for i, v in ipairs(self.uiElemsBinder.awardListViews) do
        self.awardListViews[i] = SimpleListView.new(v, self.uiElemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
    end
end

function M:OnInitRewardItem(itemInfo, params, index)
    UITools.AddSelfClickHandle(self, itemInfo.itemGo, self.ClickReward, itemInfo)
end

function M:OnUpdateRewardItem(itemInfo, data, index)
    ItemHelper.UpdateItemData(itemInfo.elemsBinder, data, self.uiResLoaderCmptCache)
end

function M:ClickReward(go, itemInfo)
    local awardData = itemInfo.data
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, awardData, pos)
end

function M:OnShow(gameConfig)
    for i, v in ipairs(self.awardListViews) do
        v:UpdateListData({gameConfig.rankAwards[i]})
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M