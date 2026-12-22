local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView/Common/MultiToggleComp"
local SimpleListView = require "UIView/Common/SimpleListView"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.storyTabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, nil, self.OnTabChange, self)

    self.storyInfo = nil

    self.mainItems = {}
    for i, v in ipairs(uiElemsBinder.mainItems) do
        local itemInfo = {}
        itemInfo.itemGo = v
        local elemsBinder = CommonHelper.GetUIElemBinder(v)
        itemInfo.elemsBinder = elemsBinder
        if elemsBinder.conditions then
            local conditionListView = SimpleListView.new(elemsBinder.conditions, elemsBinder.conditionItem, self.OnInitConditionItem, self.OnUpdateConditionItem, self)
            itemInfo.conditionListView = conditionListView
        end
        self.mainItems[i] = itemInfo
    end

    self.sideItems = {}
    for i, v in ipairs(uiElemsBinder.sideItems) do
        local itemInfo = {}
        itemInfo.itemGo = v
        local elemsBinder = CommonHelper.GetUIElemBinder(v)
        itemInfo.elemsBinder = elemsBinder
        self.sideItems[i] = itemInfo
    end
end

function M:OnTabChange(index)
    for i, page in ipairs(self.uiElemsBinder.pages) do
        page:SetActive(index == i)
    end
    CommonHelper.GameFlowLog("activity_ak_story_tab_click", index)
end

function M:OnShow(data)
    self.ak2pModel:akStoryInfo()
    self:OnCurrencyChange()
end

function M:UpdateMainItem(itemInfo, data)
    local isShow = self:IsMainShow(data)
    itemInfo.itemGo:SetActive(isShow)
    if not isShow then
        return
    end

    local elemsBinder = itemInfo.elemsBinder
    local isLock = not self:IsMainUnlock(data)
    elemsBinder.mask:SetActive(isLock)
    elemsBinder.buttonRoot:SetActive(not isLock)
    if elemsBinder.lock then
        elemsBinder.lock:SetActive(isLock)

        local conditionListView = itemInfo.conditionListView
        if isLock and conditionListView then
            local config = self.ak2pModel:GetStoryConfig(data.id)
            conditionListView.params = data
            conditionListView:UpdateListData(config.unlockConditions)
        end
    end

    local status = data.status
    if not isLock then
        elemsBinder.replayButton:SetActive(status == EnumDefine.AKStoryStatusType.Done)
        elemsBinder.playButton:SetActive(status == EnumDefine.AKStoryStatusType.Unlock)
        elemsBinder.redDot:SetActive(status == EnumDefine.AKStoryStatusType.Unlock)
    end

    if elemsBinder.awardDone then
        elemsBinder.awardDone:SetActive(status == EnumDefine.AKStoryStatusType.Done)
    end

    if elemsBinder.awardTips then
        elemsBinder.awardTips:SetActive(status ~= EnumDefine.AKStoryStatusType.Done)
    end
end

--function M:OnInitConditionItem(itemInfo)
--
--end

function M:OnUpdateConditionItem(itemInfo, unlockType, index, params)
    local elemsBinder = itemInfo.elemsBinder
    local isDone = self:IsUnlock(unlockType, params)
    elemsBinder.done:SetActive(isDone)

    local conditionKey = "act_ak_main_story_primary_unlock_" .. unlockType
    if unlockType == EnumDefine.AKStoryUnlockType.Time then
        conditionKey = conditionKey .. "_ch" .. params.id
    end
    local conditionStr = i18NStr[conditionKey]
    if unlockType == EnumDefine.AKStoryUnlockType.Time then
        conditionStr = DateUtil.TransLocalTimeByStr(conditionStr)
    end
    elemsBinder.conditionText.text = conditionStr
end

function M:UpdateSideItem(itemInfo, data)
    local elemsBinder = itemInfo.elemsBinder
    local status = data.status
    local isLock = status == EnumDefine.AKStoryStatusType.Lock

    elemsBinder.lock:SetActive(isLock)
    elemsBinder.buttonRoot:SetActive(not isLock)

    if not isLock then
        elemsBinder.replayButton:SetActive(status == EnumDefine.AKStoryStatusType.Done)
        elemsBinder.playButton:SetActive(status == EnumDefine.AKStoryStatusType.Unlock)
    end
end

function M:IsMainUnlock(data)
    local config = self.ak2pModel:GetStoryConfig(data.id)
    return self:IsMeetConditions(data, config.unlockConditions)
end

function M:IsMainShow(data)
    local config = self.ak2pModel:GetStoryConfig(data.id)
    return self:IsMeetConditions(data, config.showConditions)
end

function M:IsMeetConditions(data, conditions)
    if not conditions then
        return true
    end

    for i, unlockType in ipairs(conditions) do
        if not self:IsUnlock(unlockType, data) then
            return false
        end
    end
    return true
end

function M:IsUnlock(unlockType, data)
    if unlockType == EnumDefine.AKStoryUnlockType.Time then
        return CommonHelper.GetCurrSrvTime() >= data.openAt
    elseif unlockType == EnumDefine.AKStoryUnlockType.Last then
        local lastData = self.storyInfo.main[data.id - 1]
        return lastData.status == EnumDefine.AKStoryStatusType.Done
    elseif unlockType == EnumDefine.AKStoryUnlockType.Side then
        for i, v in ipairs(self.storyInfo.side) do
            if v.status == EnumDefine.AKStoryStatusType.Lock then
                return false
            end
        end
        return true
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.homeButton, self.OnHomeButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.fragmentButton, self.OnCurrencyClick, EnumDefine.ItemID.AKFragment)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.fragmentAddBtn, self.OnFragmentAddButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.stakesButton, self.OnCurrencyClick, EnumDefine.ItemID.AKStakes)

    for i, v in ipairs(self.mainItems) do
        UITools.AddSelfClickHandleSafe(self, v.itemGo, self.OnMainItemClick, i)
    end

    for i, v in ipairs(self.sideItems) do
        UITools.AddSelfClickHandleSafe(self, v.itemGo, self.OnSideItemClick, i)
    end

    Event.AddSelfListener(self, NetEvt.akStoryInfo, self.OnAKStoryInfo)
    Event.AddSelfListener(self, NetEvt.akDoneStory, self.OnAKDoneStory)
    Event.AddSelfListener(self, NetEvt.akUnlockStory, self.OnAKUnlockStory)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
end

function M:OnClickClose()
    self.ak2pModel:akInfo()
    self:Close()
end

function M:OnHomeButtonClick()
    self.ak2pModel:CloseAllPanel()
end

function M:OnCurrencyClick(go, itemId)
    self.ak2pModel:OpenCurrencyTips(go, itemId)
end

function M:OnFragmentAddButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PTask)
end

function M:OnMainItemClick(go, index)
    if not self.storyInfo then
        return
    end

    local data = self.storyInfo.main[index]
    if not self:IsMainUnlock(data) then
        return
    end

    self.ak2pModel:PlayStory(false, data.id, data.status ~= EnumDefine.AKStoryStatusType.Done)
end

function M:OnSideItemClick(go, index)
    if not self.storyInfo then
        return
    end

    local data = self.storyInfo.side[index]
    if data.status == EnumDefine.AKStoryStatusType.Lock then
        local fragmentCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKFragment)

        if fragmentCnt <= 0 then
            UIHelper.ShowView(UIViewDef.AK2PConfirm, i18NStr.act_ak_main_story_side_hint_detail_2, function()
                UIHelper.ShowView(UIViewDef.AK2PTask)
            end)
        else
            UIHelper.ShowView(UIViewDef.AK2PStoryUnlockConfirm, data.id)
        end

        return
    end

    self.ak2pModel:PlayStory(true, data.id, data.status ~= EnumDefine.AKStoryStatusType.Done)
end

function M:OnAKStoryInfo(data)
    self.storyInfo = data

    local uiElemsBinder = self.uiElemsBinder

    for i, v in ipairs(data.main) do
        local item = self.mainItems[i]
        self:UpdateMainItem(item, v)
    end

    for i, v in ipairs(data.side) do
        local item = self.sideItems[i]
        self:UpdateSideItem(item, v)
    end

    uiElemsBinder.sideAwardDone:SetActive(data.sideAwardsReceived)
end

function M:OnAKDoneStory(data)
    self.ak2pModel:akStoryInfo()
    CommonHelper.ShowReward(data)
end

function M:OnAKUnlockStory(data, req_data)
    self.ak2pModel:akStoryInfo()
    self.ak2pModel:PlayStory(true, req_data.id, true)
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder

    local fragmentCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKFragment)
    uiElemsBinder.fragmentText.text = FormatUtil.FormatAmout7(fragmentCnt)

    local stakesCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKStakes)
    uiElemsBinder.stakesText.text = FormatUtil.FormatAmout7(stakesCnt)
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