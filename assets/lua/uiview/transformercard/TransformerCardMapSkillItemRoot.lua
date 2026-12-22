local TransformerSkillRenderer = require "UIView/TransformerCard/TransformerSkillRenderer"
local TransformerScoreChangeRenderer = require "UIView/TransformerCard/TransformerScoreChangeRenderer"

---@class TransformerCardMapSkillItemRoot
local M = class()

function M:ctor(go, uiResLoaderCmptCache)
    self.itemGo = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.uiElemsBinder = CommonHelper.GetUIElemBinder(go)

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type TransformerSkillRenderer[]
    self.skillItems = {}
    for i, go in ipairs(self.uiElemsBinder.skillItemList) do
        table.insert(self.skillItems, TransformerSkillRenderer.new(go, uiResLoaderCmptCache))
        UITools.AddSelfClickHandle(self, go, self.OnSkillItemClick, i)
        UITools.AddSelfOnDrag(self, go, self.OnSkillItemDrag, self.OnSkillItemBeginDrag, self.OnSkillItemEndDrag, go, i)
    end

    ---@type TransformerScoreChangeRenderer[]
    self.scoreItems = {}
    for i, go in ipairs(self.uiElemsBinder.scoreItemList) do
        table.insert(self.scoreItems, TransformerScoreChangeRenderer.new(go, self.uiResLoaderCmptCache))
    end
end

function M:UpdateData()
    local skillList = self.transformerCardModel:GetSkillList()
    self.skillList = skillList
    
    for i, skillItem in ipairs(self.skillItems) do
        skillItem.uiElemsBinder.rootAnimator.enabled = false
        skillItem:UpdateData(skillList[i])
    end

    UIHelper.HideView(UIViewDef.TransformerCardMapSkillPop)
end

function M:OnSkillItemClick(go, index)
    if self.isOnDrag then
        return
    end

    local skillInfo = self.skillList[index]
    if not skillInfo or self.transformerCardModel:HasStatus(skillInfo, EnumDefine.TransformerCardSkillStateType.Invisible) then
        return
    end

    local offset = Vector2(0, -go.transform.rect.height * 0.5)
    UIHelper.ShowView(UIViewDef.TransformerCardMapSkillPop, go, skillInfo, offset)
end

function M:OnSkillItemDrag(eventData, go, index)
    if not self.isOnDrag then
        return
    end

    local skillItem = self.skillItems[index]
    local dragTrans = skillItem.uiElemsBinder.skillNode.transform
    local drogRoot = self.uiElemsBinder.drogRoot

    local b, startPos = FunctionUtil.ScreenPointToLocalPointInRectangle(drogRoot, eventData.pressPosition)
    local a, nowPos = FunctionUtil.ScreenPointToLocalPointInRectangle(drogRoot, eventData.position)
    local offset = nowPos - startPos
    offset.z = 0
    local pos = self.curTouchPos + offset
    dragTrans.localPosition = pos
end

function M:OnSkillItemBeginDrag(eventData, go, index)
    if not self:CheckCanDrag(index) then
        return
    end

    self.isOnDrag = true

    local skillItem = self.skillItems[index]
    local dragTrans = skillItem.uiElemsBinder.skillNode.transform
    dragTrans:SetParent(self.uiElemsBinder.drogRoot)
    self.curTouchPos = eventData.pointerDrag.transform.localPosition

    skillItem.uiElemsBinder.emptyNode:SetActive(true)
end

function M:OnSkillItemEndDrag(eventData, go, index)
    if not self.isOnDrag then
        return
    end
    self.isOnDrag = false

    local skillItem = self.skillItems[index]
    local dragTrans = skillItem.uiElemsBinder.skillNode.transform

    dragTrans:SetParent(skillItem.transform)
    dragTrans.localPosition = Vector3.zero

    local skillInfo = self.skillList[index]
    skillItem.uiElemsBinder.emptyNode:SetActive(skillInfo == nil)

    if not self:CheckCanDrag(index) then
        return
    end

    local uiCamera = GameModules.UIMgr:GetCamera()

    for i, skillItem in ipairs(self.skillItems) do
        local isOn = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(skillItem.transform, eventData.position, uiCamera)
        if isOn then
            self:Exchange(index, i)
            break
        end
    end
end

function M:CheckCanDrag(index)
    if not self.transformerCardModel:IsCanChooseOrDiscard() then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_gameplay_tips_4"))
        return false
    elseif self:IsInvisible(index) then
        return false
    elseif self.transformerCardModel:IsOnForge() then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_event_chips_enhancing_tips"))
        return false
    end
    return true
end

function M:IsInvisible(index)
    local skillInfo = self.skillList[index]
    return skillInfo and self.transformerCardModel:HasStatus(skillInfo, EnumDefine.TransformerCardSkillStateType.Invisible)
end

function M:Exchange(index1, index2)
    if index1 == index2 or not self.skillList[index1] or not self.skillList[index2] then
        return
    end

    local ids = {}
    for i, skillInfo in ipairs(self.skillList) do
        if i == index1 then
            ids[i] = self.skillList[index2].id
        elseif i == index2 then
            ids[i] = self.skillList[index1].id
        else
            ids[i] = skillInfo.id
        end
    end
    self.skillItems[index1]:UpdateData(self.skillList[index2])
    self.skillItems[index2]:UpdateData(self.skillList[index1])

    if self.transformerCardModel:IsOnRoom() then
        self.transformerCardModel:transformerRoomAdjustSkill(ids)
    else
        self.transformerCardModel:transformerGameAdjustSkill(ids)
    end
end

function M:PlaySkillUse(index)
    self.uiElemsBinder.skillAnimList[index]:Play("SkillItem_Into", 0, 0)
end

function M:PlayScoreChange(index, valueStr, isAddOrSub)
    for i, v in ipairs(self.scoreItems) do
        local isShow = i == index
        v:SetActive(isShow)
        if isShow then
            v:UpdateData(valueStr, isAddOrSub)
        end
    end
end

function M:AddNewSkill(data)
    local curNum = #self.skillList
    if curNum < 4 then
        local item = self.skillItems[curNum + 1]
        item:UpdateData(data)
        item.uiElemsBinder.rootAnimator.enabled = true
        item.uiElemsBinder.rootAnimator:Play("SkillNode_Appear")
    end
end

return M