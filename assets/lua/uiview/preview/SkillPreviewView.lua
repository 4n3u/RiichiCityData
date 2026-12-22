--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/9/8 17:27:18
    Comment: 通用的规则描述框(多用于活动说明)
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local SKILL_PREVIEW_BASE_WEIGHT = 2462
local SKILL_PREVIEW_BASE_HEIGHT = 1460

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    local tans = uiElemsBinder.cutout_list_right[1]
    uiElemsBinder.cutout_list_right = nil
    uiElemsBinder.cutout_list = {tans}
    self.aim_view = nil
end

function M:OnShow(role_id,skin_id,model,logId,isPlayOnce)
    --中断bgm
    local uiElemsBinder = self.uiElemsBinder
    GameHelper.PauseHallBGM()
    if logId == 1 then
        CommonHelper.GameFlowLog("feature_specialpack2_btn_he_click")
    end
    if skin_id == 1002404 then
        uiElemsBinder.mask.color = Color.New(0,0,0,0)
    end

    self.timerTable = TimerTable.new()
    self.isPlayOnce = isPlayOnce
    self.timerTable:Append(function()
        uiElemsBinder.mask.color = Color.New(0,0,0,230 / 255)
    end,3,1)
    local view_def,animatorTime = UIHelper.GetSkillViewDef(role_id,skin_id,model,true)
    self:RefreshSkillMaskAreaUD(view_def)
    self:RefreshSkillMaskAreaLR(view_def)

    local aim_prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, view_def.prefabName)
    local go = FunctionUtil.newObject(aim_prefab,uiElemsBinder.root)
    self.aim_view = self:CreateChildView(uiElemsBinder.root,view_def,go)
    self.aim_view:Show(role_id,skin_id,model,true)
    if animatorTime and self.isPlayOnce then
        self.timerTable:Append(function()
            self:OnClickClose()
        end,animatorTime,1)
    end

end


function M:RefreshSkillMaskAreaLR(view_def)
    local uiElemsBinder = self.uiElemsBinder
    local leftArea = uiElemsBinder.leftArea
    local rightArea = uiElemsBinder.rightArea
    if leftArea == nil or rightArea == nil or FunctionUtil.IsNil(leftArea) or FunctionUtil.IsNil(rightArea) then
        return
    end

    local rootWeight = uiElemsBinder.root.rect.width
    --local isNormalSkill = UIHelper.IsScreenLimitSkillViewDef(view_def)
    local needMask = rootWeight > SKILL_PREVIEW_BASE_WEIGHT --isNormalSkill and
    leftArea.gameObject:SetActive(needMask)
    rightArea.gameObject:SetActive(needMask)
    if not needMask then
        return
    end

    local areaWeight = (rootWeight - SKILL_PREVIEW_BASE_WEIGHT) * 0.5
    areaWeight = math.max(0, areaWeight)

    leftArea.anchorMin = Vector2.New(0, 0)
    leftArea.anchorMax = Vector2.New(0, 1)
    leftArea.pivot = Vector2.New(0, 0.5)
    leftArea.anchoredPosition = Vector2.New(0, 0)
    leftArea.sizeDelta = Vector2.New(areaWeight, 0)

    rightArea.anchorMin = Vector2.New(1, 0)
    rightArea.anchorMax = Vector2.New(1, 1)
    rightArea.pivot = Vector2.New(1, 0)
    rightArea.anchoredPosition = Vector2.New(0, 0)
    rightArea.sizeDelta = Vector2.New(areaWeight, 0)
end

function M:RefreshSkillMaskAreaUD(view_def)
    local uiElemsBinder = self.uiElemsBinder
    local upArea = uiElemsBinder.upArea
    local downArea = uiElemsBinder.downArea
    if upArea == nil or downArea == nil or FunctionUtil.IsNil(upArea) or FunctionUtil.IsNil(downArea) then
        return
    end

    local rootHeight = uiElemsBinder.root.rect.height
    local isNormalSkill = UIHelper.IsScreenLimitSkillViewDef(view_def)
    local needMask = isNormalSkill and rootHeight > SKILL_PREVIEW_BASE_HEIGHT
    upArea.gameObject:SetActive(needMask)
    downArea.gameObject:SetActive(needMask)
    if not needMask then
        return
    end

    local areaHeight = (rootHeight - SKILL_PREVIEW_BASE_HEIGHT) * 0.5
    areaHeight = math.max(0, areaHeight)

    upArea.anchorMin = Vector2.New(0, 1)
    upArea.anchorMax = Vector2.New(1, 1)
    upArea.pivot = Vector2.New(0.5, 1)
    upArea.anchoredPosition = Vector2.New(0, 0)
    upArea.sizeDelta = Vector2.New(0, areaHeight)

    downArea.anchorMin = Vector2.New(0, 0)
    downArea.anchorMax = Vector2.New(1, 0)
    downArea.pivot = Vector2.New(0.5, 0)
    downArea.anchoredPosition = Vector2.New(0, 0)
    downArea.sizeDelta = Vector2.New(0, areaHeight)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.helpBtn, self.OnClickHelp) 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    GameHelper.ContinueHallBGM()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.on_skillPreview_close)
    self:Close()
end

function M:OnClickHelp()
    CommonHelper.ShowNormalTips(i18NStr.CHARACTER_ANIMATION_POPUP_TEXT,i18NStr.CHARACTER_ANIMATION_POPUP_TITLE)
end

--界面销毁
function M:OnDestroy()
    SoundManager.StopAudioByType(SoundType.RoleAct)
    SoundManager.StopAudioByType(SoundType.UIBg)
end


return M
