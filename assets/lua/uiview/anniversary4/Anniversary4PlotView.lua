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
    [2] = {posY = 4.5},
    [3] = {posY = -72.75},
    [4] = {posY = -32.67 + 40},
    [5] = {posY = 10.4 + 40},
    [6] = {posY = -61.2 + 40},
    [7] = {posY = -140.71 + 40},
    [8] = {posY = -98.6 + 40},
    [9] = {posY = 0 + 40},
    [10] = {posY = -70.28 + 40},
    [11] = {posY = -151.5 + 40},
    [12] = {posY = -110.5 + 40},
}

local PlotStatu =  --状态 -1 全黑 0 锁定 1 进行中，已解锁 2 存在未解锁的结局 3 全部完成
{
    Lock = 0, --锁定
    Doing = 1,--进行中，已解锁
    HaveOtherEnd = 2,--存在未解锁的结局
    Done = 3,--已完成已领奖 战斗关卡专用
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class Anniversary4PlotViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field scrollbarGo UnityEngine.GameObject
---@field slider UnityEngine.Component
---@field scrollView UnityEngine.UI.ScrollRect
---@field plotScrollbar UnityEngine.Component
---@field contentRect UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type Anniversary4PlotViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type Anniversary4Model
    self.Anniversary4Model = GameModules.ModelMgr:GetModel(EModelType.Anniversary4Model)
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
    self.Anniversary4Model:anniversary4Stories()
    self:RefreshCurrency()
    self:RefreshRed()

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.plotBtn, self.OnClickPlotBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.phoneBtn, self.OnClickPhoneBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.phoneRootMask, self.OnClickPhoneBtnClose)
    Event.AddSelfListener(self, NetEvt.anniversary4Activity, self.RefreshRed)
    Event.AddSelfListener(self, NetEvt.anniversary4Stories, self.OnAnniversary4Stories)
    Event.AddSelfListener(self, NetEvt.anniversary4ReportStory, self.anniversary4ReportStory)
    Event.AddSelfListener(self, InternalEvt.on_phone_close, self.OnPhoneClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshRed()
    self.mainInfo = self.Anniversary4Model:GetMainInfo()
    self.uiElemsBinder.plotRed:SetActive(self.mainInfo.redPointSpecialTask)
end

function M:anniversary4ReportStory()
    self.Anniversary4Model:anniversary4Stories()
end

function M:OnAnniversary4Stories()
    local plotDatas = self.Anniversary4Model:GetPlotDatas()
    local plotShowDatas = {}
    for i,data in pairs(plotDatas) do
        if data.status == 0 then
            table.insert(plotShowDatas,data)
            break
        end
        table.insert(plotShowDatas,data)
    end

    self.plot_list_view:UpdateListData(plotShowDatas)

    self.timerTable:Append(function()
        self.uiElemsBinder.scrollView.horizontalNormalizedPosition = 1
    end,0.02,1)

    if self.Anniversary4Model.isFirstView then
        local plotData = plotShowDatas[1]
        local stroyId = plotData.storyId
        --直接进入剧情
        if plotData  then
            local storyId = plotData.storyId
            local chapterId = plotData.chapterId
            if storyId and storyId > 0 then
                local story_name = "story_" .. storyId
                --[[local story_config = Configuration.GetStoryConfig(story_name)
                local chapter_id = story_config.chapter_id]]
                CommonHelper.PlayStoryByFileName(story_name,function (curChapterId,is_skip)
                    local lockPlotId = self.Anniversary4Model:GetPlotLockIdCache()
                    self.Anniversary4Model:anniversary4ReportStory(chapterId,lockPlotId)
                    self.Anniversary4Model:SetPlotLockIdCache()
                end,true)
            end
        end
        self.Anniversary4Model.isFirstView = false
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
    if data.status == 0 then --锁定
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
    else  --1 进行中，已解锁  2存在未解锁的结局  3全部完成
        elemsBinder.plotImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4Plot", "center_item1_image_level_"..(dataIndex - 1))
        if dataIndex == 1 or dataIndex == 12 then
            if dataIndex == 1 then
                elemsBinder.numberImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4Plot", "center_item1_image_levelnumber_0")
            elseif dataIndex == 12 then
                elemsBinder.numberImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4Plot", "center_item1_image_levelnumber_12")
            end
            elemsBinder.numberImg:SetNativeSize()
            elemsBinder.numberImg.transform.anchoredPosition = cache_vec3:Set(10.74998,-156,0)
        else
            elemsBinder.numberImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4Plot", "center_item1_image_levelnumber_"..(dataIndex - 1))
            elemsBinder.numberImg:SetNativeSize()
            elemsBinder.numberImg.transform.anchoredPosition = cache_vec3:Set(25,-156,0)
        end
        elemsBinder.playImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary4Plot", data.status == 2 and "center_item1_icon_play_2" or "center_item1_icon_play")
        elemsBinder.plotNameText.text = i18NStr["act_4anniv_plot_title_"..dataIndex]
        if dataIndex == 1 then
            elemsBinder.plotNumText.text = i18NStr["act_4anniv_plot_tips_001"]
        elseif dataIndex == 12 then
            elemsBinder.plotNumText.text = i18NStr["act_4anniv_plot_tips_003"]
        else
            elemsBinder.plotNumText.text = string.format(i18NStr.act_4anniv_plot_tips_002,(dataIndex - 1))
        end
    end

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
            local story_name = "story_" .. storyId
            --[[local story_config = Configuration.GetStoryConfig(story_name)
            local chapter_id = story_config.chapter_id]]
            CommonHelper.PlayStoryByFileName(story_name,function (curChapterId,is_skip)
                local lockPlotId = self.Anniversary4Model:GetPlotLockIdCache()
                self.Anniversary4Model:anniversary4ReportStory(chapterId,lockPlotId)
                self.Anniversary4Model:SetPlotLockIdCache()
            end,true)
        end
    end
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.Anniversary4Rule)
end

function M:OnClickPlotBtn()
    CommonHelper.GameFlowLog("activity_4rd_story_display_end")
    UIHelper.ShowView(UIViewDef.Anniversary4PlotList)
end

function M:OnPhoneClose()
    self.uiElemsBinder.phoneRootMask:SetActive(false)
    if self.phone then
        self.phone:Destroy()
        self.phone = nil
        if self.phoneObj then
            FunctionUtil.destroy(self.phoneObj)
            self.phoneObj = nil
        end
    end
end

function M:OnClickPhoneBtnClose()
    if self.phone then
        --必须移除掉
        self.phone:Destroy()
        self.phone = nil
        if self.phoneObj then
            FunctionUtil.destroy(self.phoneObj)
            self.phoneObj = nil
        end
        self.uiElemsBinder.phoneRootMask:SetActive(false)
    end
end

function M:OnClickPhoneBtn()
    self.uiElemsBinder.phoneRootMask:SetActive(true)
    if self.phone == nil then
        local pf = self.prefabLoader:Load(EResType.StoryRole, "PhoneObject")
        local phoneObj = FunctionUtil.newObject(pf,self.uiElemsBinder.phoneRoot.transform)
        self.phone = Phone.new(phoneObj,self,self.uiResLoaderCmptCache)
        self.phone:SetLowContainer(self.uiElemsBinder.phoneRoot.transform)
        self.phone:SetHighContainer(self.uiElemsBinder.phoneRoot.transform)
        self.phone:SetStarLinkActive(false)
        self.phone:SetActive(true)
        self.phoneObj = phoneObj
    else
        self.phone:SetActive(true)
    end
end

function M:OnClickClose()
    --CommonHelper.GameFlowLog("activity_gh_home_btn_back_click")
    self:Close()
end

function M:OnClickCurrencyBtn(go)
    --CommonHelper.GameFlowLog("activity_gh_home_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.Anniversary4Coin], pos)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.Anniversary4Coin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnClose()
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
