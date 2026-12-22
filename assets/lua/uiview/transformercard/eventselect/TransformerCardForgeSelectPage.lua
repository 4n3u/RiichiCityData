local TransformerCardEventSelectPageBase = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelectPageBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TransformerSkillRenderer = require "UIView/TransformerCard/TransformerSkillRenderer"

local EVENT_TYPE = EnumDefine.TransformerAwardEventType.Upgrade

---@class TransformerCardForgeSelectPage
local M = class(TransformerCardEventSelectPageBase)

function M:OnInit()
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    self.skillGroupListView = SimpleListView.new(self.uiElemsBinder.skillGroupListView, self.uiElemsBinder.skillGroupItem, self.OnInitGroupItem, self.OnUpdateGroupItem, self)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerHandleMapEventUpgradeSelect, self.OnTransformerHandleMapEventUpgradeSelect)
end

function M:OnInitGroupItem(itemInfo, params, index)
    itemInfo.skillListView = SimpleListView.new(itemInfo.elemsBinder.skillListView, self.uiElemsBinder.skillItem, self.OnInitItem, self.OnUpdateItem, self, index)
end

function M:OnUpdateGroupItem(itemInfo, data, index)
    itemInfo.skillListView:UpdateListData(data)
end

function M:OnInitItem(itemInfo, groupIndex, index)
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.skillItem = TransformerSkillRenderer.new(elemsBinder.skillItem, self.uiResLoaderCmptCache)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.content, self.OnItemClick, index, groupIndex)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.selectedBtn, self.OnSelectedBtnClick, index, groupIndex)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, elemsBinder.content, self.OnTipsOpen, index, groupIndex)
        UITools.AddSelfOnPointerExitHandle(self, elemsBinder.content, self.OnTipsClose)
    end
end

function M:OnUpdateItem(itemInfo, data, index, groupIndex)
    itemInfo.skillItem:UpdateData(data)

    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_chip_name_" .. data.skillId)

    local isSelected = self.selectedIndex == index and self.selectedGroupIndex == groupIndex
    elemsBinder.selectedBg:SetActive(isSelected)
    elemsBinder.unselectedBg:SetActive(not isSelected)
    elemsBinder.selectedBtn:SetActive(isSelected)
end

function M:OnItemClick(go, index, groupIndex)
    if self.selectedIndex ~= index or self.selectedGroupIndex ~= groupIndex then
        self.selectedIndex = index
        self.selectedGroupIndex = groupIndex
        self.skillGroupListView:ReloadDatas()
    end
    if not self.transformerCardModel.isPcPlatform then
        self:OnTipsOpen(go, index, groupIndex)
    end
end

function M:OnSelectedBtnClick(go, index, groupIndex)
    local data = self:GetData(index, groupIndex)
    self.transformerCardModel:transformerHandleMapEvent(EVENT_TYPE, { data.id }, nil, nil, nil, nil)
end

function M:OnTipsOpen(go, index, groupIndex)
    local data = self:GetData(index, groupIndex)
    local title = self.transformerCardModel:GetLanguage("t_chip_name_" .. data.skillId)
    local isPro = self.transformerCardModel:SkillIsPro(data)
    local desc = self.transformerCardModel:GetLanguage("t_chip_des_" .. data.skillId .. (isPro and "_1" or "_0"))
    local args = { title = title, desc = desc }
    local offset = Vector2(0, go.transform.rect.height * 0.5)
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Event, args, offset)
end

function M:OnTipsClose()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
end

function M:GetData(index, groupIndex)
    local idx = self.colCnt * (groupIndex - 1) + index
    return self.skillList[idx]
end

function M:UpdateView()
    self.skillList = self.transformerCardModel:GetSkillList()
    self.selectedIndex = nil
    self.selectedGroupIndex = nil
    self.colCnt = self:GetGroupDataColCnt(self.skillList)
    local skillGroupDatas = self:DatasToGroupDatas(self.skillList)
    self.skillGroupListView:UpdateListData(skillGroupDatas)
end

function M:OnShow()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_SKILL_UPGRADE, true)
end

function M:OnClose()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_SKILL_UPGRADE, false)
end

function M:OnShow()
    if self.closeTimer ~= nil then
        self.closeTimer:Stop()
        self.closeTimer = nil
    end
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Into", 0, 0)
    self.uiElemsBinder.titleText.text = string.format(self.transformerCardModel:GetLanguage("t_reward_shop_chip_title"), 1)
end

function M:OnTransformerHandleMapEventUpgradeSelect(ret_data, req_data)
    self:OnCloseTween()
end

function M:OnCloseTween()
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Close", 0, 0)
    self.closeTimer = Timer.New(function()
        Event.Brocast(NetEvt.transformerHandleMapEventFinish)
    end, 25 / 60, 1, true)
    self.closeTimer:Start()
end

return M