local TransformerCardMapSkillItemRoot = require "UIView/TransformerCard/TransformerCardMapSkillItemRoot"
local TransformerSkillRenderer = require "UIView/TransformerCard/TransformerSkillRenderer"
local TransformerCardRenderer = require "UIView/TransformerCard/TransformerCardRenderer"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local ViewEventType = {
    None = 0,
    Action = 1,
    Effect = 2,
    Buff = 3,
    Action = 4,
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    local uiElemsBinder = self.uiElemsBinder

    self.actionRootElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.actionRoot)
    self.effectRootElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.effectRoot)
    self.buffRootElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.buffRoot)
    self.skillRootElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.skillRoot)
    self.forgeRootElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.forgeRoot)

    self.actionSelectListView = SimpleListView.new(self.actionRootElemsBinder.actionSelectGroup, self.actionRootElemsBinder.actionSelectItem, self.OnInitActionItem, self.OnUpdateActionItem, self)
    self.buffSelectListView = SimpleListView.new(self.buffRootElemsBinder.buffSelectGroup, self.buffRootElemsBinder.buffSelectItem, self.OnInitBuffItem, self.OnUpdateBuffItem, self)
    self.skillSelectListView = SimpleListView.new(self.skillRootElemsBinder.skillSelectGroup, self.skillRootElemsBinder.skillSelectItem, self.OnInitSkillItem, self.OnUpdateSkillItem, self)
    self.forgeSelectListView = SimpleListView.new(self.forgeRootElemsBinder.skillSelectGroup, self.forgeRootElemsBinder.skillSelectItem, self.OnInitForgeSkillItem, self.OnUpdateForgeSkillItem, self)

    self.mjSelectListView = SimpleListView.new(self.effectRootElemsBinder.mjSelectGroup, self.effectRootElemsBinder.mjItem, self.OnInitMjItem, self.OnUpdateMjItem, self)
    self.effectSelectListView = SimpleListView.new(self.effectRootElemsBinder.effectSelectGroup, self.effectRootElemsBinder.effectSelectItem, self.OnInitEffectItem, self.OnUpdateEffectItem, self)

    self.skillItemRoot = TransformerCardMapSkillItemRoot.new(self.uiElemsBinder.skillItemRoot, self.uiResLoaderCmptCache)
end

function M:OnInitMjItem(itemInfo, params, index)
    itemInfo.mjItem = TransformerCardRenderer.new(itemInfo.itemGo, self.uiResLoaderCmptCache)
end

function M:OnUpdateMjItem(itemInfo, data, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnMjItemClick, data)
    itemInfo.mjItem:UpdateData(data)
    itemInfo.elemsBinder.selectBg:SetActive(self.mjSelectedIdDict[data.id] == true)
end

function M:OnMjItemClick(go, data)
    self:SetMjSelected(data.id)
end

function M:SetMjSelected(id)
    local orgIsSelected = self.mjSelectedIdDict[id]
    local targetIsSelected = not orgIsSelected
    if not orgIsSelected and self.mjSelectedCnt >= self.mjMaxSelectedCnt then
        return
    end

    if targetIsSelected then
        self.mjSelectedCnt = self.mjSelectedCnt + 1
    else
        self.mjSelectedCnt = self.mjSelectedCnt - 1
    end

    self.mjSelectedIdDict[id] = targetIsSelected and true or nil
    self.mjSelectListView:UpdateListData(self.nodeInfo.effectOptCardList)

    -- TODO 多语言
    self.effectRootElemsBinder.mjTitleText.text = string.format("请选择%s个麻将牌（%s/%s）", self.mjMaxSelectedCnt, self.mjSelectedCnt, self.mjMaxSelectedCnt)
    self:UpdateEffectConfirmState()
end

--function M:OnInitEffectItem(itemInfo, params, index)
--end

function M:OnUpdateEffectItem(itemInfo, data, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnEffectItemClick, data)

    local elemsBinder = itemInfo.elemsBinder

    local nameKey = "t_effect_name_"..data.type
    local desKey = "t_effect_des_"..data.type
    local iconKey = "card_"..data.type

    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)
    elemsBinder.descText.text = self.transformerCardModel:GetLanguage(desKey)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardEffect", iconKey)

    local isSelected = self.selectedEffectId == data.id
    elemsBinder.notSelectedTips:SetActive(not isSelected)
    elemsBinder.selectedTips:SetActive(isSelected)
    elemsBinder.selected:SetActive(isSelected)
end

function M:OnEffectItemClick(go, data)
    if self.selectedEffectId == data.id then
        return
    end

    self.selectedEffectId = data.id
    self.mjMaxSelectedCnt = data.num
    self.mjSelectedCnt = 0
    self.mjSelectedIdDict = {}

    self.mjSelectListView:UpdateListData(self.nodeInfo.effectOptCardList)
    self.effectSelectListView:UpdateListData(self.nodeInfo.effectList)

    self.effectRootElemsBinder.mjTitleText.text = string.format("请选择%s个麻将牌（%s/%s）", self.mjMaxSelectedCnt, self.mjSelectedCnt, self.mjMaxSelectedCnt)
    self:UpdateEffectConfirmState()
end

function M:UpdateEffectConfirmState()
    local isCanConfirm = self.mjSelectedCnt > 0 and self.selectedEffectId ~= nil
    self.effectRootElemsBinder.confirmButton:SetActive(isCanConfirm)
    self.effectRootElemsBinder.confirmGrayButton:SetActive(not isCanConfirm)
end

--function M:OnInitActionItem(itemInfo, params, index)
--end

function M:OnUpdateActionItem(itemInfo, data, index)
    local nameKey = "t_map_action_name_"..data.type
    local desKey = "t_map_action_des_"..data.type
    local iconKey = "ActionIcon_"..data.type

    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", iconKey)
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)
    elemsBinder.descText.text = self.transformerCardModel:GetLanguage(desKey)

    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.selectButton, self.OnActionItemClick, data)
end

function M:OnActionItemClick(go, data)
    if data.type == EnumDefine.TransformerMapActionType.SkillUpgrade then
        local basicInfo = self.transformerCardModel:GetBasicInfo()
        if basicInfo.skillList and #basicInfo.skillList > 0 then
            self.uiElemsBinder.actionRoot:SetActive(false)
            self.uiElemsBinder.forgeRoot:SetActive(true)

            self.forgeSelectListView:UpdateListData(basicInfo.skillList)
        else
            -- TODO 提示无技能可升级
        end
    else
        self.transformerCardModel:transformerHandleMapEvent(self.nodeInfo.id, data.type, nil, nil, nil, nil, nil)
    end
end

--function M:OnInitBuffItem(itemInfo, params, index)
--end

function M:OnUpdateBuffItem(itemInfo, data, index)
    local nameKey = "t_nano_name_"..data.type
    local desKey = "t_nano_des_"..data.type
    local iconKey = "icon_"..data.type

    itemInfo.elemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)
    itemInfo.elemsBinder.descText.text = LuaUtil.StringFormat(self.transformerCardModel:GetLanguage(desKey), data.num, data.point)
    itemInfo.elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardBuff", iconKey)

    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.selectButton, self.OnBuffItemClick, data)
end

function M:OnBuffItemClick(go, data)
    self.transformerCardModel:transformerHandleMapEvent(self.nodeInfo.id, nil, nil, nil, data.id, nil, nil)
end

function M:OnInitSkillItem(itemInfo, params, index)
    itemInfo.skillItem = TransformerSkillRenderer.new(itemInfo.elemsBinder.skillItem, self.uiResLoaderCmptCache)
end

function M:OnUpdateSkillItem(itemInfo, data, index)
    local nameKey = "t_chip_name_" .. data.skillId
    local desKey = "t_chip_des_" .. data.skillId .. "_0"
    local qualityKey = "Quality2_" .. data.priority

    itemInfo.elemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)
    itemInfo.elemsBinder.descText.text = self.transformerCardModel:GetLanguage(desKey)
    itemInfo.elemsBinder.qualityIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", qualityKey)
    itemInfo.skillItem:UpdateData(data)

    -- TODO 技能达到上限且玩家不存在该类型的技能则按钮置灰

    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.selectButton, self.OnSkillItemClick, data)
end

function M:OnSkillItemClick(go, data)
    -- TODO 技能达到上限时弹提示并跳出

    self.transformerCardModel:transformerHandleMapEvent(self.nodeInfo.id, nil, nil, data.id, nil, nil, nil)
end

function M:OnInitForgeSkillItem(itemInfo, params, index)
    itemInfo.skillItem = TransformerSkillRenderer.new(itemInfo.elemsBinder.skillItem, self.uiResLoaderCmptCache)
end

function M:OnUpdateForgeSkillItem(itemInfo, data, index)
    local nameKey = "t_chip_name_" .. data.skillId
    local desKey = "t_chip_des_" .. data.skillId .. "_0"
    local qualityKey = "Quality2_" .. data.priority

    itemInfo.elemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)
    itemInfo.elemsBinder.descText.text = self.transformerCardModel:GetLanguage(desKey)
    itemInfo.elemsBinder.lvText.text = "Lv." .. data.level
    itemInfo.elemsBinder.qualityIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", qualityKey)
    itemInfo.skillItem:UpdateData(data)

    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.selectButton, self.OnForgeSkillItemClick, data)
end

function M:OnForgeSkillItemClick(go, data)
    self.transformerCardModel:transformerHandleMapEvent(self.nodeInfo.id, EnumDefine.TransformerMapActionType.SkillUpgrade, {data.id}, nil, nil, nil, nil)
end

function M:OnShow(nodeInfo)
    self:OnRefresh(nodeInfo)
end

function M:OnRefresh(nodeInfo)
    ---@type TransformerMapNode
    self.nodeInfo = nodeInfo

    self.viewEventType = self:GetViewEventType()

    if self.viewEventType == ViewEventType.None then
        self:Close()
        return
    end

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.actionRoot:SetActive(self.viewEventType == ViewEventType.Action)
    uiElemsBinder.effectRoot:SetActive(self.viewEventType == ViewEventType.Effect)
    uiElemsBinder.buffRoot:SetActive(self.viewEventType == ViewEventType.Buff)
    uiElemsBinder.skillRoot:SetActive(self.viewEventType == ViewEventType.Skill)
    uiElemsBinder.forgeRoot:SetActive(false)

    if self.viewEventType == ViewEventType.Action then
        self.actionSelectListView:UpdateListData(self.nodeInfo.actions)
    elseif self.viewEventType == ViewEventType.Effect then
        self.mjSelectedIdDict = {}
        self.mjSelectedCnt = 0
        self.selectedEffectId = nil
        self.mjMaxSelectedCnt = 0
        self:UpdateEffectConfirmState()
        self.mjSelectListView:UpdateListData(self.nodeInfo.effectOptCardList)
        self.effectSelectListView:UpdateListData(self.nodeInfo.effectList)
    elseif self.viewEventType == ViewEventType.Buff then
        self.buffSelectListView:UpdateListData(self.nodeInfo.buffList)
    elseif self.viewEventType == ViewEventType.Skill then
        self.skillSelectListView:UpdateListData(self.nodeInfo.skillList)
    end

    self:OnSkillListChange()

    local roleInfo = self.transformerCardModel:GetRoleInfo()
    uiElemsBinder.roleIcon.sprite = UIHelper.LoadBigHead(roleInfo.roleId, 0, nil, self.uiResLoaderCmptCache)
end

function M:GetViewEventType()
    if self.nodeInfo.actions and #self.nodeInfo.actions > 0 then
        return ViewEventType.Action
    elseif self.nodeInfo.buffList and #self.nodeInfo.buffList > 0 then
        return ViewEventType.Buff
    elseif self.nodeInfo.skillList and #self.nodeInfo.skillList > 0 then
        return ViewEventType.Skill
    elseif self.nodeInfo.effectList and #self.nodeInfo.effectList > 0 and self.nodeInfo.effectOptCardList and #self.nodeInfo.effectOptCardList > 0 then
        return ViewEventType.Effect
    else
        return ViewEventType.None
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.effectRootElemsBinder.jumpButton, self.OnEffectJumpButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.effectRootElemsBinder.confirmButton, self.OnEffectConfirmButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.skillRootElemsBinder.jumpButton, self.OnSkillJumpButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.deckButton, self.OnDeckButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.nanoButton, self.OnNanoButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.roleIconBg, self.OnRoleIconClick)

    Event.AddSelfListener(self, NetEvt.transformerGameDiscardSkill, self.OnSkillListChange)
    Event.AddSelfListener(self, NetEvt.transformerGameAdjustSkill, self.OnSkillListChange)
end

function M:OnSkillListChange()
    self.skillItemRoot:UpdateData()
end

function M:OnNanoButtonClick()
    UIHelper.ShowView(UIViewDef.TransformerCardMapNano)
end

function M:OnRoleIconClick()
    UIHelper.ShowView(UIViewDef.TransformerCardMapRoleInfo)
end

function M:OnDeckButtonClick()
    UIHelper.ShowView(UIViewDef.TransformerCardPreview)
end

function M:OnEffectConfirmButtonClick()
    local mjSelectedIds = {}
    for id, _ in pairs(self.mjSelectedIdDict) do
        table.insert(mjSelectedIds, id)
    end

    self.transformerCardModel:transformerHandleMapEvent(self.nodeInfo.id, nil, nil, nil, nil, self.selectedEffectId, mjSelectedIds)
end

function M:OnEffectJumpButtonClick()
    self.transformerCardModel:transformerHandleMapEvent(self.nodeInfo.id, nil, nil, nil, nil, -1, nil)
end

function M:OnSkillJumpButtonClick()
    self.transformerCardModel:transformerHandleMapEvent(self.nodeInfo.id, nil,nil,-1,nil,nil,nil)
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
