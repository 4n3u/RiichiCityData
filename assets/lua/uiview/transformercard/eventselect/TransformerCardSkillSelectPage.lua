local TransformerCardEventSelectPageBase = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelectPageBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TransformerSkillRenderer = require "UIView/TransformerCard/TransformerSkillRenderer"

local MAX_SKILL_CNT = 4
local EVENT_TYPE = EnumDefine.TransformerAwardEventType.Skill

---@class TransformerCardSkillSelectPage:TransformerCardEventSelectPageBase
local M = class(TransformerCardEventSelectPageBase)

function M:OnInit()
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    self.skillGroupListView = SimpleListView.new(self.uiElemsBinder.skillGroupListView, self.uiElemsBinder.skillGroupItem, self.OnInitGroupItem, self.OnUpdateGroupItem, self)
    self.tweenItemUIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.skillTweenItem.gameObject)
    self.tweenItemUIElemsBinder.extraSkillItem = TransformerSkillRenderer.new(self.tweenItemUIElemsBinder.skillItem, self.uiResLoaderCmptCache)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerHandleMapEventSkillSelect, self.OnTransformerHandleMapEventSkillSelect)
end

function M:OnInitGroupItem(itemInfo, params, index)
    itemInfo.skillListView = SimpleListView.new(itemInfo.elemsBinder.skillListView, self.uiElemsBinder.skillItem, self.OnInitItem, self.OnUpdateItem, self, index)
end

function M:OnUpdateGroupItem(itemInfo, data, index)
    itemInfo.skillListView:UpdateListData(data)
end

function M:OnInitItem(itemInfo, groupIndex, index)
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.extraSkillItem = TransformerSkillRenderer.new(elemsBinder.skillItem, self.uiResLoaderCmptCache)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.content, self.OnItemClick, index, groupIndex)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.selectedBtn, self.OnSelectedBtnClick, index, groupIndex, itemInfo.itemGo)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, elemsBinder.content, self.OnTipsOpen, index, groupIndex)
        UITools.AddSelfOnPointerExitHandle(self, elemsBinder.content, self.OnTipsClose)
    end
end

function M:OnUpdateItem(itemInfo, data, index, groupIndex)
    itemInfo.extraSkillItem:UpdateData(data)

    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_chip_name_" .. data.skillId)

    local isSelected = self.selectedIndex == index and self.selectedGroupIndex == groupIndex
    elemsBinder.selectedBg:SetActive(isSelected)
    elemsBinder.unselectedBg:SetActive(not isSelected)
    elemsBinder.selectedBtn:SetActive(isSelected)
    local qualityKey = "Quality2_" .. data.priority
    elemsBinder.qualityIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", qualityKey)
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

function M:OnSelectedBtnClick(go, index, groupIndex, itemGo)
    local data = self:GetData(index, groupIndex)
    local skillList = self.transformerCardModel:GetSkillList()

    if #skillList >= MAX_SKILL_CNT then
        local hasSkill = false
        for i, v in ipairs(skillList) do
            if v.skillId == data.skillId then
                hasSkill = true
                break
            end
        end
        if not hasSkill then
            CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_event_chips_full"))
            Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_SKILL_ITEM_SHAKE)
            return
        end
    end

    self.selectPos = itemGo.transform.position
    self.transformerCardModel:transformerHandleMapEvent(EVENT_TYPE, nil, data.id, nil, nil, nil)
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
    return self.nodeInfo.skillList[idx]
end

function M:UpdateView(nodeInfo)
    self.nodeInfo = nodeInfo
    self.selectedIndex = nil
    self.selectedGroupIndex = nil
    self.uiElemsBinder.frameObj:SetActive(true)
    self.uiElemsBinder.skillTweenItem:SetActive(false)
    self.colCnt = self:GetGroupDataColCnt(nodeInfo.skillList)
    local skillGroupDatas = self:DatasToGroupDatas(nodeInfo.skillList)
    self.skillGroupListView:UpdateListData(skillGroupDatas)
    self.uiElemsBinder.titleText.text = string.format(self.transformerCardModel:GetLanguage("t_reward_shop_chip_title"), 1)
end

function M:OnShow()
    if self.closeTimer ~= nil then
        self.closeTimer:Stop()
        self.closeTimer = nil
    end
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Into", 0, 0)
end

function M:OnTransformerHandleMapEventSkillSelect(ret_data, req_data)
    if req_data.chooseSkillId > 0 then
        local index = self.selectedIndex
        local groupIndex = self.selectedGroupIndex
        local data = self:GetData(index, groupIndex)
        self.selectedIndex = nil
        self.selectedGroupIndex = nil
        self.skillGroupListView:ReloadDatas()
        self:OnTweenItemShow(data, index, groupIndex, function()
            self:OnCloseTween()
        end)
    else
        self:OnCloseTween()
    end
end

function M:OnTweenItemShow(data, index, groupIndex, callback)
    --region 设置动画子项数据
    local elemsBinder = self.tweenItemUIElemsBinder
    elemsBinder.extraSkillItem:UpdateData(data)
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_chip_name_" .. data.skillId)
    local qualityKey = "Quality2_" .. data.priority
    elemsBinder.qualityIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", qualityKey)
    elemsBinder.rootAnimator:Play("SkillItem_Default", 0, 0)
    --endregion

    --region 做动画
    self.uiElemsBinder.skillTweenItem.transform.position = self.selectPos
    self.uiElemsBinder.frameObj:SetActive(false)
    self.uiElemsBinder.skillTweenItem:SetActive(true)
    self.uiElemsBinder.skillTweenItem.transform:DOLocalMove(Vector2.New(0, 0), 0.35):OnComplete(function()
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_ADD_NEW_SKILL, data)
        local timer = Timer.New(function()
            elemsBinder.rootAnimator:Play("SkillItem_Disappear", 0, 0)
            local timer1 = Timer.New(callback, 12 / 60, 1, true)
            timer1:Start()
        end, 35 / 60, 1, true)
        timer:Start()
    end)
    --endregion
end

function M:OnCloseTween()
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Close", 0, 0)
    self.closeTimer = Timer.New(function()
        Event.Brocast(NetEvt.transformerHandleMapEventFinish)
    end, 25 / 60, 1, true)
    self.closeTimer:Start()
end

return M