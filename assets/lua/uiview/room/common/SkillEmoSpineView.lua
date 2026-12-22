--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/12 17:08:05
    Comment: 胡打牌必杀技界面 10016角色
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
        self:SetUILayer(UIViewDef.SkillEmoSpine.viewLayer)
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
        local time = 4 
        local audio_name = "se_skin_skill_10016"
        local audio_name2 = 10001
        if not preview then 
            self.timerTable:StopAll()
        end

        local skill_spine_res_name = CommonHelper.GetSkillSpineResName(role_id,skin_id,model)
        if self.role_spine_gos[skill_spine_res_name] then
            local parent_go = self.role_spine_gos[skill_spine_res_name] 
            local go = parent_go.transform:Find(skill_spine_res_name)
            local spineComponent = go:GetComponent("Spine.Unity.SkeletonGraphic")
            spineComponent:Initialize(true)
        else
            local role_spine_prefab = self.prefabLoader:Load(EResType.Spine, skill_spine_res_name)
            self.role_spine_gos[skill_spine_res_name] = FunctionUtil.newObject(role_spine_prefab,uiElemsBinder.spineRoot)
        end

        self.timerTable:Append(function()
            if preview then
                self.ViewGo:SetActive(false)
                self.ViewGo:SetActive(true)
                self:UpdateRole(role_id, skin_id,model,preview)
            else
                UIHelper.HideView(UIViewDef.SkillEmoSpine)
            end
        end, time, 1)
        self.uiElemsBinder.enomiyaMio:SetActive(false)
        self.uiElemsBinder.enomiyaMio:SetActive(true)
        SoundManager.Play(audio_name, SoundType.UIBg)
        self.timerTable:Append(function()
            SoundManager.PlayWithRole(role_id,skin_id,model, audio_name2, SoundType.RoleAct)
        end,1.5,1)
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
end

--界面销毁
function M:OnDestroy()
end

return M
