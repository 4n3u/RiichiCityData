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
---@class Anniversary4PlotListViewBinder
---@field mask UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field content UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type Anniversary4PlotListViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type Anniversary4Model
    self.Anniversary4Model = GameModules.ModelMgr:GetModel(EModelType.Anniversary4Model)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local uiElemsBinder = self.uiElemsBinder
    self.plot_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitPlotItem, self.OnUpdatePlotItem, self)
end

function M:OnShow()
    self.Anniversary4Model:anniversary4Ends()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.anniversary4Ends, self.OnAnniversary4Ends)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnAnniversary4Ends()
    local datas = self.Anniversary4Model:GetPlotEndDatas()
    self.plot_list_view:UpdateListData(datas)
end

function M:OnInitPlotItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.lockedClick, self.OnClickLocked, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickCoin, item_info)
end

--status结局状态 0:解锁  1:已完成 2：已领取
function M:OnUpdatePlotItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local endId = data.id
    local chapterId = data.chapterId
    local status = data.status
    local reward = data.awards[1]
    if reward.category == EnumDefine.Category.Title then
        local titleConfig = Configuration.title_config[reward.itemId]
        if titleConfig then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(reward.itemId)
            elemsBinder.icon:SetNativeSize()
        end
        elemsBinder.iconNumberText.text = "1"
    else
        local item_cfg = Configuration.item_config[reward.itemId]
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.icon:SetNativeSize()
        elemsBinder.iconNumberText.text = reward.count
    end
    if status == 0 then
        elemsBinder.lockedGo:SetActive(true)
        elemsBinder.activeGo:SetActive(false)
        elemsBinder.getedIcoin:SetActive(false)
        elemsBinder.lockedTitleText.text = i18NStr["act_4anniv_plot_title_"..(chapterId + 1)]
        elemsBinder.lockedNameText.text = i18NStr.act_4anniv_plot_end_tips_002
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4PlotList", "center_item2_image_frame_unlock_2")
    else
        elemsBinder.lockedGo:SetActive(false)
        elemsBinder.activeGo:SetActive(true)
        if status == 1 then
            elemsBinder.getedIcoin:SetActive(false)
            elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4PlotList", "center_item1_image_frame_claim")
        elseif status == 2 then
            elemsBinder.getedIcoin:SetActive(true)
            elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4PlotList", "center_item3_image_frame_claimed_2")
        end
        elemsBinder.plotTitleText.text = i18NStr["act_4anniv_plot_end_title_"..endId]
        elemsBinder.plotNameText.text = i18NStr["act_4anniv_plot_end_name_"..endId]
        elemsBinder.plotImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4PlotList", "plot_end_small_"..endId)
        elemsBinder.plotImg:SetNativeSize()
    end
    elemsBinder.bg:SetNativeSize()
    elemsBinder.bgNumber.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4PlotList", "center_item1_image_endnumber_0"..endId)
    elemsBinder.bgNumber:SetNativeSize()
end

function M:OnClickItem(go,item_info)
    local data = item_info.data.awards[1]
    if item_info.data.status == 1 then
        self.Anniversary4Model:anniversary4ReceiveEnds()
        CommonHelper.GameFlowLog("activity_4rd_story_display_end_gift",item_info.data.id)
        return
    end

    local data = item_info.data
    UIHelper.ShowView(UIViewDef.Anniversary4EndPic,data.id)
end

function M:OnClickLocked(go,item_info)
    CommonHelper.ShowTips(i18NStr.act_4anniv_plot_end_tips_001)
end

function M:OnClickCoin(go,item_info)
    local data = item_info.data.awards[1]
    if item_info.data.status == 1 then
        self.Anniversary4Model:anniversary4ReceiveEnds()
        CommonHelper.GameFlowLog("activity_4rd_story_display_end_gift",item_info.data.id)
        return
    end

    local category = data.category
    if category == EnumDefine.Category.Item then
        local pos = go.transform.position;
        pos.y = pos.y - 0.06;
        UIHelper.ShowView(UIViewDef.ItemTips, data, pos)
    elseif category == EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, data.itemId, go.transform.position)
    end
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
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
