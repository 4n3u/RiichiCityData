--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/12 17:08:05
    Comment: 胡打牌必杀技界面
]]
local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local SKILL_PREVIEW_BASE_WEIGHT = 2462
local SKILL_PREVIEW_BASE_HEIGHT = 1460

local skill_cfg = {
    [10014] = {
        all = false,
        [1001402] = {
            sound = "se_skin_skill_1001402",
            anim = "SkillSpinePanel_vfx_Anima10014",
            time = 2.6,
        }
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
        self:SetSortOrder(self.viewOrder + 1)
    else
        self:SetUILayer(UIViewDef.SkillSpine.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.role_spine_gos = {}
end

function M:OnShow(role_id, skin_id,model,preview)


    


    self.timerTable = TimerTable.new()
    self.prefabLoader = PrefabLoader.new()
    self:UpdateRole(role_id, skin_id,model,preview)
end

function M:OnRefresh(role_id, skin_id,model)
    self:UpdateRole(role_id, skin_id,model)
end

function M:UpdateRole(role_id, skin_id,model,preview)
    local uiElemsBinder = self.uiElemsBinder
    local time = 4 
    local audio_name = EnumDefine.SoundName.SkillEff 
    local anim_name = "SkillSpinePanel_VFX_New"
    local spine_root = uiElemsBinder.roleSpine
    if skill_cfg[role_id] and (skill_cfg[role_id].all or skill_cfg[role_id][skin_id]) then
        local get_idx = skill_cfg[role_id].all and 0 or skin_id
        local cfg = skill_cfg[role_id][get_idx]
        audio_name = cfg.sound or audio_name
        anim_name = cfg.anim or anim_name
        time = cfg.time or time
        if cfg.spineRoot then
            spine_root = uiElemsBinder[cfg.spineRoot]
        end
    end

    if not preview then
        self.timerTable:StopAll()
    end

    UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.SkillSpine)
    local skill_spine_res_name = CommonHelper.GetSkillSpineResName(role_id,skin_id,model)
    if CommonHelper.CheckRoleSpineExist(skill_spine_res_name) == true then
        uiElemsBinder.live2D:SetActive(false)
        if self.role_spine_gos[skill_spine_res_name] then
            local go = self.role_spine_gos[skill_spine_res_name]
            local spineComponent = go:GetComponent("Spine.Unity.SkeletonGraphic")
            if spineComponent then
                spineComponent:Initialize(true)
            end
        else
            local role_spine_prefab = self.prefabLoader:Load(EResType.Spine, skill_spine_res_name,role_id,skin_id,model,self.uiResLoaderCmptCache,spine_root)
            self.role_spine_gos[skill_spine_res_name] = FunctionUtil.newObject(role_spine_prefab,spine_root)
        end
    else
        uiElemsBinder.live2D:SetActive(true)
        UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, uiElemsBinder.live2DImg, EnumDefine.ShowRolePanel.SkillSpine)
    end

    self.timerTable:Append(function()
        if preview then
            self.ViewGo:SetActive(false)
            self.ViewGo:SetActive(true)
            self:UpdateRole(role_id, skin_id,model,preview)
        else
            UIHelper.HideView(UIViewDef.SkillSpine)
        end
    end, time, 1)
    SoundManager.Play(audio_name, SoundType.UIBg)
    uiElemsBinder.animator:Play("")
    uiElemsBinder.animator:Play(anim_name)
    uiElemsBinder.animator:Update(0)

    self:RefreshSkillMaskAreaUD()
    self:RefreshSkillMaskAreaLR()
end

function M:RefreshSkillMaskAreaLR()
    local uiElemsBinder = self.uiElemsBinder
    local leftArea = uiElemsBinder.leftArea
    local rightArea = uiElemsBinder.rightArea
    if leftArea == nil or rightArea == nil or FunctionUtil.IsNil(leftArea) or FunctionUtil.IsNil(rightArea) then
        return
    end

    local rootWeight = uiElemsBinder.rootRect.rect.width
    local needMask = rootWeight > SKILL_PREVIEW_BASE_WEIGHT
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

function M:RefreshSkillMaskAreaUD()
    local uiElemsBinder = self.uiElemsBinder
    local upArea = uiElemsBinder.upArea
    local downArea = uiElemsBinder.downArea
    if upArea == nil or downArea == nil or FunctionUtil.IsNil(upArea) or FunctionUtil.IsNil(downArea) then
        return
    end

    local rootHeight = uiElemsBinder.rootRect.rect.height
    local needMask = rootHeight > SKILL_PREVIEW_BASE_HEIGHT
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
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

return M
