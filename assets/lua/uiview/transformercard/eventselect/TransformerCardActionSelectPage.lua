local TransformerCardEventSelectPageBase = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelectPageBase"
local SimpleListView = require "UIView.Common.SimpleListView"

---@class TransformerCardActionSelectPage
local M = class(TransformerCardEventSelectPageBase)

function M:OnInit()
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    self.actionListView = SimpleListView.new(self.uiElemsBinder.actionListView, self.uiElemsBinder.actionItem, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerSelectMapEvent, self.OnTransformerSelectMapEvent)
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

    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_event_name_" .. data)

    local isSelected = self.selectedIndex == index
    elemsBinder.selectedBg:SetActive(isSelected)
    elemsBinder.unselectedBg:SetActive(not isSelected)
    elemsBinder.selectedBtn:SetActive(isSelected)

    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardAction", "supply_" .. data)
    elemsBinder.icon:SetNativeSize()
end

function M:OnItemClick(go, index)
    if self.selectedIndex ~= index then
        self.selectedIndex = index
        self.actionListView:ReloadDatas()
    end
    if not self.transformerCardModel.isPcPlatform then
        self:OnTipsOpen(go, index)
    end
end

function M:OnTipsOpen(go, index)
    local actionType = self.eventData.availableType[index]
    local title = self.transformerCardModel:GetLanguage("t_event_name_" .. actionType)
    local desc = self.transformerCardModel:GetLanguage("t_event_des_" .. actionType)
    local args = { title = title, desc = desc }
    local offset = Vector2(0, go.transform.rect.height * 0.5)
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Event, args, offset)
end

function M:OnTipsClose()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
end

function M:OnSelectedBtnClick(go, index)
    local actionType = self.eventData.availableType[index]
    if actionType == EnumDefine.TransformerAwardEventType.Upgrade and #self.transformerCardModel:GetSkillList() <= 0 then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_event_no_chips_enhance"))
        return
    end

    self.transformerCardModel:transformerSelectMapEvent(self.eventData.id, actionType, false)
end

function M:UpdateView(eventData)
    self.eventData = eventData
    self.selectedIndex = nil
    self.actionListView:UpdateListData(eventData.availableType)
end

function M:OnShow()
    if self.closeTimer ~= nil then
        self.closeTimer:Stop()
        self.closeTimer = nil
    end
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Into", 0, 0)
    self.uiElemsBinder.titleText.text = string.format(self.transformerCardModel:GetLanguage("t_reward_shop_packs_title"), 1)
end

function M:OnTransformerSelectMapEvent(ret_data, req_data)
    if self:IsShowed() then
        if req_data.id ~= nil then
            self:OnCloseTween()
        else
            Event.Brocast(NetEvt.transformerHandleMapEventFinish)
        end
    end
end

function M:OnCloseTween()
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Close", 0, 0)
    self.closeTimer = Timer.New(function()
        Event.Brocast(NetEvt.transformerHandleMapEventFinish)
    end, 25 / 60, 1, true)
    self.closeTimer:Start()
end

return M