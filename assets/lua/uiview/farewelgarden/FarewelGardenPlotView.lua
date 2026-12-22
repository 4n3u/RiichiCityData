--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local Phone               = require "UIView/KindFungus/Phone"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

local plotItemPosMap = {
    [1] = {posY = 76},
    [2] = {posY = 0},
    [3] = {posY = 76},
    [4] = {posY = 0},
    [5] = {posY = 76},
    [6] = {posY = 0},
}

local PlotStatu = {
    Lock = 0,
    Doing = 1,
    HaveOtherEnd = 2,
    Done = 3,
}
-- 自动生成绑定代码，请勿手动修改--------------------
---@class FarewelGardenPlotViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field scrollbarGo UnityEngine.GameObject
---@field slider UnityEngine.Component
---@field scrollView UnityEngine.UI.ScrollRect
---@field plotScrollbar UnityEngine.Component
---@field contentRect UnityEngine.RectTransform
-- 自动生成绑定代码，请勿手动修改--------------------

function M:OnBindVariable()
    ---@type FarewelGardenPlotViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end


function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type FarewelGardenModel
    self.FarewelGardenModel = GameModules.ModelMgr:GetModel(EModelType.FarewelGardenModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.prefabLoader = PrefabLoader.new()
    local uiElemsBinder = self.uiElemsBinder
    self.phoneObj  = nil
    self.plot_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.plotItem, self.OnInitPlotItem, self.OnUpdatePlotItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.FarewelGardenModel:dbhtStory()
    self:RefreshCurrency()
    self.isNotClick = false
    --self:RefreshRed()
end

--璁㈤槄浜嬩欢
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)

    --Event.AddSelfListener(self, NetEvt.dbhtActivityInfo, self.RefreshRed)
    Event.AddSelfListener(self, NetEvt.dbhtStory, self.OnDbhtStory)
    Event.AddSelfListener(self, NetEvt.dbhtDoneStory, self.dbhtDoneStory)
end

--鍙栨秷璁㈤槄鏃堕棿
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--[[
function M:RefreshRed()
    self.mainInfo = self.FarewelGardenModel:GetMainInfo()
    self.uiElemsBinder.plotRed:SetActive(self.mainInfo.redPointSpecialTask)
end
]]

function M:dbhtDoneStory()
    self.FarewelGardenModel:dbhtStory()
    self.FarewelGardenModel:dbhtActivityInfo()
    self.activityModel:activityList()
end

function M:OnDbhtStory()
    local plotDatas = self.FarewelGardenModel:GetPlotDatas()
    local plotShowDatas = {}
    for i,data in pairs(plotDatas) do
        if data.status == 0 then
            table.insert(plotShowDatas,data)
            break
        end
        table.insert(plotShowDatas,data)
    end

    self.plot_list_view:UpdateListData(plotShowDatas)

    if self.isPlayShowAnimator then
        self.uiElemsBinder.animator:Play("FarewelGardenPlotPanel",0,0)
        self.isPlayShowAnimator = false
    else
        self.timerTable:Append(function()
            self.uiElemsBinder.scrollView.horizontalNormalizedPosition = 1
        end,0.01,1)
    end
end

function M:OnInitPlotItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.lock, self.OnClickLockClick, itemInfo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.normalGo, self.OnClickNormalGo, itemInfo)
end

function M:OnUpdatePlotItem(item_info, data, data_idx)
    local dataIndex = data_idx
    local elemsBinder = item_info.elemsBinder
    local isLock = data.status == 0
    elemsBinder.lock:SetActive(isLock)
    elemsBinder.normalGo:SetActive(not isLock)
    if data.status == 0 then
        local curTime = CommonHelper.GetCurrSrvTime()
        if data.openAt and data.openAt > 0 and data.openAt > curTime then
            elemsBinder.lockLevelImg.gameObject:SetActive(false)
            elemsBinder.lockTimeImg.gameObject:SetActive(true)
            elemsBinder.lockTimeText.gameObject:SetActive(true)
            elemsBinder.lockTimeText.text = string.format(i18NStr.act_3anniv_time_lock,DateUtil.FormatServerTime(data.openAt))
        else
            elemsBinder.lockLevelImg.gameObject:SetActive(true)
            elemsBinder.lockTimeText.gameObject:SetActive(false)
            elemsBinder.lockTimeImg.gameObject:SetActive(false)
        end
    else
        elemsBinder.plotImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FarewelGardenPlot", "center_piyolist_item1_image_0"..dataIndex)
    end
    elemsBinder.redPoint:SetActive(data.status == 1)
    local plotItemPosData = plotItemPosMap[data_idx]
    local posY = plotItemPosData and plotItemPosData.posY or 0
    elemsBinder.layoutTrans.anchoredPosition = cache_vec3:Set(0,posY,0)
end

function M:OnClickLockClick()

end

function M:OnClickNormalGo(go,itemInfo)
    local plotData = itemInfo.data
    if plotData and plotData.status >= PlotStatu.Doing then
        local storyId = plotData.storyId
        local chapterId = plotData.chapterId
        if storyId and storyId > 0 then
            if self.isNotClick then
                return
            end
            local story_name = "story_" .. storyId
            --[[local story_config = Configuration.GetStoryConfig(story_name)
            local chapter_id = story_config.chapter_id]]
            self.uiElemsBinder.animator:Play("FarewelGarden_Transition",0,0)
            self.isNotClick = true
            self.timerTable:Append(function()
                CommonHelper.PlayStoryByFileName(story_name,function (curChapterId,is_skip)
                    self.FarewelGardenModel:dbhtDoneStory(storyId)
                    self.isNotClick = false
                    self.isPlayShowAnimator = true
                end,true)
            end,0.8,1)
        end
    end
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.FarewelGardenRule)
end

function M:OnClickClose()
    --CommonHelper.GameFlowLog("activity_gh_home_btn_back_click")
    self:Close()
end

function M:OnClickCurrencyBtn(go)
    --CommonHelper.GameFlowLog("activity_gh_home_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.FarewelGardenCoin], pos)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.FarewelGardenCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnClose()
    self.isPlayShowAnimator = false
    if self.phone then
        self.phone:Destroy()
        self.phone = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
