--[[
    Comment: 胡打牌必杀技界面 20014角色 2001403皮肤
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
        self:SetUILayer(UIViewDef.SkillYtksSkin3.viewLayer)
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
    local uiElemsBinder = self.uiElemsBinder
    self.showTable:Append(function()
        local time = 3.6
        local audio_name = "se_skin_skill_2001403"
        if not preview then
            self.timerTable:StopAll()
        end
        if uiElemsBinder then
            if uiElemsBinder.skeleton then
                uiElemsBinder.skeleton:Initialize(true)
            end
            if uiElemsBinder.skeleton2 then
                uiElemsBinder.skeleton2:Initialize(true)
            end
        end
        self.timerTable:Append(function()
            if preview then
                self.ViewGo:SetActive(false)
                self.ViewGo:SetActive(true)
                self:UpdateRole(role_id, skin_id,model,preview)
            else
                UIHelper.HideView(UIViewDef.SkillYtksSkin3)
            end
        end, time, 1)
        if preview then
            self.ViewGo:SetActive(false)
            self.ViewGo:SetActive(true)
        end
        SoundManager.PlayWithRole(role_id,skin_id,model, audio_name, SoundType.RoleAct)
    end,0,1)
end

--订阅事件
function M:OnInitEvent()
end

--取消订阅时间
function M:OnUnInitEvent()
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
