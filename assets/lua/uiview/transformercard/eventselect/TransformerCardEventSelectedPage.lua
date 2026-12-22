local TransformerCardEventSelectPageBase = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelectPageBase"
local SimpleListView = require "UIView.Common.SimpleListView"

local EventState = {
    Unselected = 1,
    Selected = 2,
    Done = 3,
}

---@class TransformerCardEventSelectedPage:TransformerCardEventSelectPageBase
local M = class(TransformerCardEventSelectPageBase)

function M:OnInit()
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    self.eventTypeListView = SimpleListView.new(self.uiElemsBinder.eventTypeListView, self.uiElemsBinder.eventTypeItem, self.OnInitItem, self.OnUpdateItem, self)
    self.tweenItemUIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.eventTypeTweenItem.gameObject)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerSelectMapEvent, self.OnTransformerSelectMapEvent)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.nextLevelButton, self.OnNextLevelButtonClick)
end

function M:OnInitItem(itemInfo, params, index)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.content, self.OnItemClick, index)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.selectedBtn, self.OnSelectedBtnClick, index)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, elemsBinder.content, self.OnTipsOpen, index)
        UITools.AddSelfOnPointerExitHandle(self, elemsBinder.content, self.OnTipsClose)
    end
end

function M:OnUpdateItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local eventState = self:GetEventState(data, index)

    local nameKey
    local iconKey
    if #data.availableType > 1 then
        nameKey = "t_event_name_group"
        iconKey = "supply_group"
    else
        nameKey = "t_event_name_" .. data.availableType[1]
        iconKey = "supply_" .. data.availableType[1]
    end
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)

    elemsBinder.nameText.gameObject:SetActive(eventState ~= EventState.Done)
    elemsBinder.iconImg.gameObject:SetActive(eventState ~= EventState.Done)
    elemsBinder.isDone:SetActive(eventState == EventState.Done)
    elemsBinder.selectedBg:SetActive(eventState == EventState.Selected)
    elemsBinder.unselectedBg:SetActive(eventState == EventState.Unselected)
    elemsBinder.selectedBtn:SetActive(eventState == EventState.Selected)
    elemsBinder.iconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardAction", iconKey)
    elemsBinder.iconImg:SetNativeSize()
end

function M:OnItemClick(go, index)
    local data = self.nodeInfo.awardEvents[index]
    if not self:IsEventDone(data) then
        if self.transformerCardModel:IsCanSelectEvent(self.nodeInfo) then
            if self.selectedIndex ~= index then
                self.selectedIndex = index
                self.eventTypeListView:ReloadDatas()
            else
                self.selectedIndex = nil
                self.eventTypeListView:ReloadDatas()
            end
        else
            local tip = self.transformerCardModel:GetLanguage("t_reward_shop_tip")
            CommonHelper.ShowTips(string.format(tip, self.nodeInfo.maxEventSelectNum))
        end
    elseif self.selectedIndex then
        self.selectedIndex = nil
        self.eventTypeListView:ReloadDatas()
    end
    if not self.transformerCardModel.isPcPlatform then
        self:OnTipsOpen(go, index)
    end
end

function M:OnSelectedBtnClick(go, index)
    local data = self.nodeInfo.awardEvents[index]
    if #data.availableType > 1 then
        self:OnTransformerSelectTween(data.id, function()
            Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_ACTION_EVENT_CLICK, data)
        end)
    else
        self.transformerCardModel:transformerSelectMapEvent(data.id, data.availableType[1], false)
    end
end

function M:OnTipsOpen(go, index)
    local data = self.nodeInfo.awardEvents[index]
    local nameKey
    local descKey
    if #data.availableType > 1 then
        nameKey = "t_event_name_group"
        descKey = "t_event_des_group"
    else
        nameKey = "t_event_name_" .. data.availableType[1]
        descKey = "t_event_des_" .. data.availableType[1]
    end
    local title = self.transformerCardModel:GetLanguage(nameKey)
    local desc = self.transformerCardModel:GetLanguage(descKey)

    local args = { title = title, desc = desc }
    local offset = Vector2(0, go.transform.rect.height * 0.5)
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Event, args, offset)
end

function M:OnTipsClose()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
end

function M:IsEventDone(eventData)
    return eventData.status == 1
end

function M:GetEventState(eventData, index)
    if self:IsEventDone(eventData) then
        return EventState.Done
    elseif self.selectedIndex == index then
        return EventState.Selected
    else
        return EventState.Unselected
    end
end

function M:OnNextLevelButtonClick()
    local func = function()
        self.transformerCardModel:transformerSelectMapEvent(nil, nil, true)
    end
    local maxCnt = self.nodeInfo.maxEventSelectNum
    local doneCnt = self.transformerCardModel:GetDoneEventCnt(self.nodeInfo)
    if doneCnt < maxCnt then
        UIHelper.ShowView(UIViewDef.TransformerCardConfirm, string.format(self.transformerCardModel:GetLanguage("t_reward_shop_tip2"), maxCnt - doneCnt), func, nil, nil,
                self.transformerCardModel:GetLanguage("t_gameplay_special_chip_tip4_confrim"), self.transformerCardModel:GetLanguage("t_gameplay_special_chip_tip4_no"))
    else
        func()
    end
end

function M:UpdateView(nodeInfo)
    self.nodeInfo = nodeInfo
    self.selectedIndex = nil
    self.uiElemsBinder.frameObj:SetActive(true)
    self.uiElemsBinder.eventTypeTweenItem:SetActive(false)
    self.eventTypeListView:UpdateListData(nodeInfo.awardEvents)
    local maxCnt = nodeInfo.maxEventSelectNum
    local doneCnt = self.transformerCardModel:GetDoneEventCnt(nodeInfo)
    local title = self.transformerCardModel:GetLanguage("t_reward_shop_title")
    self.uiElemsBinder.titleText.text = string.format("%s（<color=#%s>%s</color>/%s）", string.format(title, maxCnt), doneCnt == 0 and "ff6666" or "ffffff", doneCnt, maxCnt)
end

function M:OnShow()
    if self.closeTimer ~= nil then
        self.closeTimer:Stop()
        self.closeTimer = nil
    end
    self.uiElemsBinder.rootAnimator:Play("EventTypeSelectPage_Into", 0, 0)
end

function M:OnTransformerSelectMapEvent(ret_data, req_data)
    if self:IsShowed() then
        self:OnTransformerSelectTween(req_data.id, function()
            self:OnCloseTween()
        end)
    end
end

function M:OnTransformerSelectTween(id, callback)
    if id ~= nil then
        local index = self.selectedIndex
        local data = self.nodeInfo.awardEvents[index]
        self.selectedIndex = nil
        self.eventTypeListView:ReloadDatas()
        self:OnTweenItemShow(data, index, callback)
    else
        if callback then
            callback()
        end
    end
end

function M:OnTweenItemShow(data, index, callback)
    --region 设置动画子项数据
    if self.tweenTimer ~= nil then
        self.tweenTimer:Stop()
        self.tweenTimer = nil
    end
    local elemsBinder = self.tweenItemUIElemsBinder
    local nameKey
    local iconKey
    if #data.availableType > 1 then
        nameKey = "t_event_name_group"
        iconKey = "supply_group"
    else
        nameKey = "t_event_name_" .. data.availableType[1]
        iconKey = "supply_" .. data.availableType[1]
    end
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)
    elemsBinder.iconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardAction", iconKey .. "_1")
    elemsBinder.iconImg:SetNativeSize()
    elemsBinder.cupImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardAction", iconKey .. "_2")
    elemsBinder.cupImg:SetNativeSize()
    elemsBinder.rootAnimator:Play("MapFlow_Content_Default", 0, 0)
    --endregion

    --region 做动画 
    local mjItemInfo = self.eventTypeListView:GetItemInfoByIdx(index)
    local pos = mjItemInfo.itemGo.transform.position
    local transform = self.uiElemsBinder.eventTypeTweenItem.transform
    transform.position = pos
    self.uiElemsBinder.frameObj:SetActive(false)
    self.uiElemsBinder.eventTypeTweenItem:SetActive(true)
    transform:DOLocalMove(Vector2.New(0, 15), 0.35):OnComplete(function()
        elemsBinder.rootAnimator:Play("MapFlow_Content_Explode", 0, 0)
        self.tweenTimer = Timer.New(callback, 95 / 60, 1, true)
        self.tweenTimer:Start()
    end)
    --endregion
end

function M:OnCloseTween()
    self.uiElemsBinder.rootAnimator:Play("EventTypeSelectPage_Close", 0, 0)
    self.closeTimer = Timer.New(function()
        Event.Brocast(NetEvt.transformerHandleMapEventFinish)
    end, 20 / 60, 1, true)
    self.closeTimer:Start()
end

return M