local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.SkillTysz.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.role_spine_gos = {}
end

function M:OnShow(role_id, skin_id,model,preview)
    self.showTable = TimerTable.new()
    self.timerTable = TimerTable.new()
    self.prefabLoader = PrefabLoader.new()
    self:UpdateRole(role_id, skin_id,model,preview)
end

function M:OnRefresh(role_id, skin_id,model,preview)
    self:UpdateRole(role_id, skin_id,model,preview)
end

function M:UpdateRole(role_id, skin_id,model,preview)

    self.showTable:Append(function()
        local uiElemsBinder = self.uiElemsBinder
        local time = 3.5
        local audio_name = "se_skin_skill_10041"
        if not preview then
            self.timerTable:StopAll()
        end

        local notIsTengYuanCai = skin_id ~= 1004102
        uiElemsBinder.spineRoleMask.enabled = notIsTengYuanCai
        uiElemsBinder.frontMask:SetActive(notIsTengYuanCai)

        local skill_spine_res_name = CommonHelper.GetSkillSpineResName(role_id,skin_id,model)
        if self.role_spine_gos[skill_spine_res_name] then
            local parent_go = self.role_spine_gos[skill_spine_res_name]
            local spineComponent = parent_go:GetComponent("Spine.Unity.SkeletonGraphic")
            spineComponent:Initialize(true)
        else
            local role_spine_prefab = self.prefabLoader:Load(EResType.Spine, skill_spine_res_name)
            self.role_spine_gos[skill_spine_res_name] = FunctionUtil.newObject(role_spine_prefab,uiElemsBinder.spineRoot)
        end

        for i, v in ipairs(uiElemsBinder.skeletonExs) do
            v:Initialize(true)
        end

        self.timerTable:Append(function()
            if preview then
                self.ViewGo:SetActive(false)
                self.ViewGo:SetActive(true)
                self:UpdateRole(role_id, skin_id,model,preview)
                SoundManager.StopAudioByType(SoundType.UIBg)
            else
                UIHelper.HideView(UIViewDef.SkillTysz)
            end
        end, time, 1)
        self.uiElemsBinder.rootGo:SetActive(false)
        self.uiElemsBinder.rootGo:SetActive(true)
        SoundManager.Play(audio_name, SoundType.UIBg)
    end,0,1)
end

--订阅事件
function M:OnInitEvent()
    --UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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

    if self.showTable ~= nil then
        self.showTable:Clear()
        self.showTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M