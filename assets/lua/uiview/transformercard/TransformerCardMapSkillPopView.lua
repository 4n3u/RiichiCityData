local TransformerSkillRenderer = require "UIView/TransformerCard/TransformerSkillRenderer"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local CheckStates = {
    EnumDefine.TransformerCardSkillStateType.Invalid,
    EnumDefine.TransformerCardSkillStateType.Disable,
    EnumDefine.TransformerCardSkillStateType.Incompatible,
    EnumDefine.TransformerCardSkillStateType.Invisible,
}

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class TransformerCardMapSkillPopViewBinder
---@field levelText UnityEngine.UI.Text
---@field qualityIcon UnityEngine.UI.Image
---@field skillItem UnityEngine.GameObject
---@field nameText UnityEngine.UI.Text
---@field descText UnityEngine.UI.Text
---@field stateItem UnityEngine.GameObject
---@field stateListView UnityEngine.RectTransform
---@field pro UnityEngine.GameObject
---@field default UnityEngine.GameObject
---@field discardGrayButton UnityEngine.GameObject
---@field discardButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type TransformerCardMapSkillPopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    self.popRootBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.popRoot)
    self.copyRootBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.copyRoot)

    self.stateListView = SimpleListView.new(self.popRootBinder.stateListView, self.popRootBinder.stateItem, self.OnInitStateItem, self.OnUpdateStateItem, self)
    self.skillItem = TransformerSkillRenderer.new(self.popRootBinder.skillItem, self.uiResLoaderCmptCache)

    self.skillListView = SimpleListView.new(self.copyRootBinder.skillListView, self.copyRootBinder.skillItem, self.OnInitSkillItem, self.OnUpdateSkillItem, self)
end

function M:OnInitSkillItem(itemInfo, params, index)
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.skillItem = TransformerSkillRenderer.new(elemsBinder.skillItem, self.uiResLoaderCmptCache)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.content, self.OnSkillItemClick, index)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.selectedBtn, self.OnSkillSelectedBtnClick, index)
end

function M:OnUpdateSkillItem(itemInfo, data, index)
    itemInfo.skillItem:UpdateData(data)

    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_chip_name_" .. data.skillId)

    local isSelected = self.selectedIndex == index
    elemsBinder.selectedBg:SetActive(isSelected)
    elemsBinder.unselectedBg:SetActive(not isSelected)
    elemsBinder.selectedBtn:SetActive(isSelected)
end

function M:OnSkillItemClick(go, index)
    if self.selectedIndex ~= index then
        self.selectedIndex = index
        self.skillListView:ReloadDatas()
    end
end

function M:OnSkillSelectedBtnClick(go, index)
    local data = self.skillListView.list_data[index]
    self:DiscardSkill(self.skillInfo, data.id)
end

function M:OnInitStateItem(itemInfo, params, index)
end

function M:OnUpdateStateItem(itemInfo, data, index)
    itemInfo.elemsBinder.stateText.text = self.transformerCardModel:GetLanguage("t_skill_state_" .. data)
end

function M:OnShow(go, skillInfo, offset)
    self.skillInfo = skillInfo
    self:UpdatePopView(go, skillInfo, offset)
end

function M:UpdatePopView(go, skillInfo, offset)
    self:ShowCopyView(false)

    self.skillItem:UpdateData(skillInfo)

    local uiElemsBinder = self.popRootBinder

    local root = uiElemsBinder.root
    root.position = go.transform.position
    if offset then
        root.localPosition = root.localPosition + Vector3(offset.x, offset.y, 0)
    end

    local states = {}
    for i, v in ipairs(CheckStates) do
        if self.transformerCardModel:HasStatus(skillInfo, v) then
            table.insert(states, v)
        end
    end
    self.stateListView:UpdateListData(states)

    local isInvisible = self.transformerCardModel:HasStatus(skillInfo, EnumDefine.TransformerCardSkillStateType.Invisible)
    local isPro = self.transformerCardModel:SkillIsPro(skillInfo) and not isInvisible
    uiElemsBinder.pro:SetActive(isPro)
    uiElemsBinder.default:SetActive(not isPro)

    uiElemsBinder.qualityIcon.gameObject:SetActive(not isInvisible)
    if isInvisible then
        uiElemsBinder.nameText.text = "???"
        uiElemsBinder.descText.text = "???"
        uiElemsBinder.levelText.text = "Lv.?"
    else
        local nameKey = "t_chip_name_" .. skillInfo.skillId
        local desKey = "t_chip_des_" .. skillInfo.skillId .. (isPro and "_1" or "_0")
        local qualityKey = "Quality_" .. skillInfo.priority

        uiElemsBinder.nameText.text = self.transformerCardModel:GetLanguage(nameKey)
        uiElemsBinder.descText.text = self.transformerCardModel:GetLanguage(desKey)
        uiElemsBinder.levelText.text = "Lv." .. skillInfo.level

        uiElemsBinder.qualityIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMapPop", qualityKey)
    end

    self:UpdateBtnState()
end

function M:UpdateCopyView(skillInfos)
    self:ShowCopyView(true)

    self.selectedIndex = nil
    self.skillListView:UpdateListData(skillInfos)
end

function M:GetCanRepeatSkillInfos()
    local list = {}
    for i, skillInfo in ipairs(self.transformerCardModel:GetSkillList()) do
        if skillInfo.canRepeat then
            table.insert(list, skillInfo)
        end
    end
    return list
end

function M:UpdateBtnState()
    local uiElemsBinder = self.popRootBinder

    local isCanDiscard = self.transformerCardModel:IsCanChooseOrDiscard()
    and not self.transformerCardModel:HasStatus(self.skillInfo, EnumDefine.TransformerCardSkillStateType.Invisible)
    and not self.transformerCardModel:IsOnForge()

    uiElemsBinder.discardGrayButton:SetActive(not isCanDiscard)
    uiElemsBinder.discardButton:SetActive(isCanDiscard)
end

function M:ShowCopyView(isShow)
    self.uiElemsBinder.popRoot:SetActive(not isShow)
    self.uiElemsBinder.copyRoot:SetActive(isShow)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.popRootBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.copyRootBinder.jumpButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.popRootBinder.discardButton, self.OnDiscardButtonClick)

    Event.AddSelfListener(self, InternalEvt.transformer_settle_change, self.OnTransformerSettleChange)
end

function M:OnTransformerSettleChange()
    self:UpdateBtnState()
end

function M:OnDiscardButtonClick()
    local skillInfo = self.skillInfo

    if skillInfo.skillId == EnumDefine.TransformerSkillType.DestoryRandCopy then
        local skillInfos = self:GetCanRepeatSkillInfos()
        if #skillInfos <= 0 then
            CommonHelper.ShowConfirm(self.transformerCardModel:GetLanguage("t_gameplay_special_chip_tip4"), function()
                self:DiscardSkill(skillInfo, 0)
            end)
        else
            self:UpdateCopyView(skillInfos)
        end
    else
        self:DiscardSkill(skillInfo, 0)
    end
end

function M:DiscardSkill(skillInfo, chooseId)
    if self.transformerCardModel:IsOnRoom() then
        self.transformerCardModel:transformerRoomDiscardSkill(skillInfo.id, skillInfo.type, chooseId)
    else
        self.transformerCardModel:transformerGameDiscardSkill(skillInfo.id, skillInfo.type, chooseId)
    end
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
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
