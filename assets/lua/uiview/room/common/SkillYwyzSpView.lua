--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/12 17:08:05
    Comment: 胡打牌必杀技界面 10050角色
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
        self:SetUILayer(UIViewDef.SkillCxlSp.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.role_spine_gos = {}
end

function M:OnShow(role_id, skin_id,model,preview)
    local uiElemsBinder = self.uiElemsBinder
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

    uiElemsBinder.skeleton.material = uiElemsBinder.glitchCtrl.material
    self.showTable:Append(function()
        local time = 6
        local audio_name = "se_skin_skill_1001505"
        if not preview then
            self.timerTable:StopAll()
        end
        math.randomseed(os.time())
        local animation_name = "HEAD1"
        local  idx = math.random(1,100)
        if idx >= 50 then
            animation_name = "HEAD2"
        end
        uiElemsBinder.skeleton.AnimationState:SetAnimation(0,animation_name,false)
        self.timerTable:Append(function()
            if preview then
                self.ViewGo:SetActive(false)
                self.ViewGo:SetActive(true)
                self:UpdateRole(role_id, skin_id,model,preview)
            else
                UIHelper.HideView(UIViewDef.SkillYwyzSp)
            end
        end, time, 1)
        self.ViewGo:SetActive(false)
        self.ViewGo:SetActive(true)
        
        SoundManager.PlayWithPath("10015", audio_name, SoundType.UIBg)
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
