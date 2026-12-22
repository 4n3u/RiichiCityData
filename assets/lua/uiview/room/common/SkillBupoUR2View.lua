--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/12 17:08:05
    Comment: 胡打牌必杀技界面 10023角色
]]

local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.SkillBupoUR2.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.role_spine_gos = {}
    self.camera_eff_go = nil
end

function M:OnShow(role_id, skin_id,model,preview)
    local uiElemsBinder = self.uiElemsBinder
    self.showTable = TimerTable.new()
    self.timerTable = TimerTable.new()
    self.prefabLoader = PrefabLoader.new()
    self:UpdateRole(role_id, skin_id,model,preview)
    self.camera_eff_go = uiElemsBinder.camera_effect_go
end

function M:OnRefresh(role_id, skin_id,model,preview)
    self:UpdateRole(role_id, skin_id,model,preview)
end

function M:UpdateRole(role_id, skin_id,model,preview)
    local uiElemsBinder = self.uiElemsBinder
    self.showTable:Append(function()
        local time = 5.8
        local audio_name = "se_skin_skill_1002206_2"
        if not preview then
            self.timerTable:StopAll()
        end

        self.camera_eff_go:SetActive(false)
        self.camera_eff_go:SetActive(true)
        uiElemsBinder.skeleton:Initialize(true)
        self.timerTable:Append(function()
            if preview then
                local roleSpineSkeleton = uiElemsBinder.bgSkeleton
                roleSpineSkeleton.AnimationState:SetAnimation(0,"HEAD1", false)
                roleSpineSkeleton.AnimationState:Update(0)
                self.ViewGo:SetActive(false)
                self.ViewGo:SetActive(true)
                self:UpdateRole(role_id, skin_id,model,preview)
            else
                UIHelper.HideView(UIViewDef.SkillBupoUR2)
            end
        end, time, 1)
        self.ViewGo:SetActive(false)
        self.ViewGo:SetActive(true)
        SoundManager.PlayWithRole(role_id,skin_id,model, audio_name, SoundType.RoleAct)
    end,0,1)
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

    if self.showTable ~= nil then
        self.showTable:Clear()
        self.showTable = nil
    end
    self.uiElemsBinder.camera.targetTexture = nil
end

--界面销毁
function M:OnDestroy()
end

return M
