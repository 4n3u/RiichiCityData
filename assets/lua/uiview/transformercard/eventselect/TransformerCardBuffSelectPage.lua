local TransformerCardEventSelectPageBase = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelectPageBase"
local SimpleListView = require "UIView.Common.SimpleListView"

local EVENT_TYPE = EnumDefine.TransformerAwardEventType.Buff

---@class TransformerCardBuffSelectPage
local M = class(TransformerCardEventSelectPageBase)

function M:OnInit()
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    self.buffGroupListView = SimpleListView.new(self.uiElemsBinder.buffGroupListView, self.uiElemsBinder.buffGroupItem, self.OnInitGroupItem, self.OnUpdateGroupItem, self)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerHandleMapEventBuffSelect, self.OnTransformerHandleMapEventBuffSelect)
end

function M:OnInitGroupItem(itemInfo, params, index)
    itemInfo.buffListView = SimpleListView.new(itemInfo.elemsBinder.buffListView, self.uiElemsBinder.buffItem, self.OnInitItem, self.OnUpdateItem, self, index)
end

function M:OnUpdateGroupItem(itemInfo, data, index)
    itemInfo.buffListView:UpdateListData(data)
end

function M:OnInitItem(itemInfo, groupIndex, index)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.content, self.OnItemClick, index, groupIndex)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.selectedBtn, self.OnSelectedBtnClick, index, groupIndex)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, elemsBinder.content, self.OnTipsOpen, index, groupIndex)
        UITools.AddSelfOnPointerExitHandle(self, elemsBinder.content, self.OnTipsClose)
    end
end

function M:OnUpdateItem(itemInfo, data, index, groupIndex)
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_nano_name_" .. data.id)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardBuff", "icon_" .. data.id)

    local isSelected = self.selectedIndex == index and self.selectedGroupIndex == groupIndex
    elemsBinder.selectedBg:SetActive(isSelected)
    elemsBinder.unselectedBg:SetActive(not isSelected)
    elemsBinder.selectedBtn:SetActive(isSelected)
end

function M:OnItemClick(go, index, groupIndex)
    if self.selectedIndex ~= index or self.selectedGroupIndex ~= groupIndex then
        self.selectedIndex = index
        self.selectedGroupIndex = groupIndex
        self.buffGroupListView:ReloadDatas()
    end
    if not self.transformerCardModel.isPcPlatform then
        self:OnTipsOpen(go, index, groupIndex)
    end
end

function M:OnSelectedBtnClick(go, index, groupIndex)
    local data = self:GetData(index, groupIndex)
    self.transformerCardModel:transformerHandleMapEvent(EVENT_TYPE, nil, nil, { data.id }, nil, nil)
end

function M:OnTipsOpen(go, index, groupIndex)
    local data = self:GetData(index, groupIndex)
    local title = self.transformerCardModel:GetLanguage("t_nano_name_" .. data.id)
    local desc = LuaUtil.StringFormat(self.transformerCardModel:GetLanguage("t_nano_des_" .. data.id), data.num, data.point)
    local args = { title = title, desc = desc }
    local offset = Vector2(0, go.transform.rect.height * 0.5)
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Event, args, offset)
end

function M:OnTipsClose()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
end

function M:GetData(index, groupIndex)
    local idx = self.colCnt * (groupIndex - 1) + index
    return self.nodeInfo.buffList[idx]
end

function M:UpdateView(nodeInfo)
    self.nodeInfo = nodeInfo
    self.selectedIndex = nil
    self.selectedGroupIndex = nil
    self.uiElemsBinder.titleBg:SetActive(true)
    self.uiElemsBinder.buffAddInfoObj:SetActive(false)
    self.uiElemsBinder.buffChangeInfoObj:SetActive(false)
    self.uiElemsBinder.buffGroupListView.anchoredPosition = Vector2.New(0, 10)
    self.colCnt = self:GetGroupDataColCnt(nodeInfo.buffList)
    local buffGroupDatas = self:DatasToGroupDatas(nodeInfo.buffList)
    self.buffGroupListView:UpdateListData(buffGroupDatas)
    self.uiElemsBinder.titleText.text = string.format(self.transformerCardModel:GetLanguage("t_reward_shop_nano_title"), 1)
end

function M:OnShow()
    if self.closeTimer ~= nil then
        self.closeTimer:Stop()
        self.closeTimer = nil
    end
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Into", 0, 0)
end

function M:OnTransformerHandleMapEventBuffSelect(ret_data, req_data)
    if self.eventTimer ~= nil then
        self.eventTimer:Stop()
        self.eventTimer = nil
    end

    if req_data.chooseBuffIds then
        local uiElemsBinder = self.uiElemsBinder
        local buffInfo = nil
        local buffId = req_data.chooseBuffIds[1]
        for i, v in ipairs(self.nodeInfo.buffList) do
            if v.id == buffId then
                buffInfo = v
                break
            end
        end
        if buffInfo then
            local buffGroupDatas = self:DatasToGroupDatas({ buffInfo })
            self.buffGroupListView:UpdateListData(buffGroupDatas)
            if buffInfo.type ~= 100 then
                local upgradeInfo = ret_data.cardTypeUpgradeList[1]
                uiElemsBinder.baseText.text = upgradeInfo.oriPoint
                uiElemsBinder.addText.text = upgradeInfo.addPoint
                uiElemsBinder.totalText.text = upgradeInfo.oriPoint + upgradeInfo.addPoint
                uiElemsBinder.levelText.text = upgradeInfo.level
                uiElemsBinder.yiNameText.text = self.transformerCardModel:GetLanguage("t_winning_hand_" .. upgradeInfo.cardType)
            end

            uiElemsBinder.titleBg:SetActive(false)
            uiElemsBinder.buffAddInfoObj:SetActive(buffInfo.type ~= 100)
            uiElemsBinder.buffChangeInfoObj:SetActive(buffInfo.type == 100)
            uiElemsBinder.buffGroupListView.anchoredPosition = Vector2.New(0, 120)

            self.eventTimer = Timer.New(function()
               self:OnCloseTween()
            end, 1, 1, false)
            self.eventTimer:Start()
        else
            Event.Brocast(NetEvt.transformerHandleMapEventFinish)
        end
    else
        Event.Brocast(NetEvt.transformerHandleMapEventFinish)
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