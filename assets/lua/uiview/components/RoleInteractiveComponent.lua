--spine 交互
local TimerTable = require "Common/TimerTable"
local M = class()

local _instance = nil

function M:OnInit(UIEntity)
    self.uiEntityCache = UIEntity
    self.interactive_timer = nil
    self.can_change_face = true
    self.reset_time = 4
    self.skeleton = nil
    self.pieceSkeleton = nil
    self.inter_cfg = nil
end

function M:OnClose()
    self.can_change_face = true
    self.parent = nil
    self.recover_callback = nil
    self:StopInteractiveTimer()
    if self.timerTable ~= nil then
       self.timerTable:Clear()
       self.timerTable = nil
    end
end

function M:OnDestroy()

end

--这个可以优化下
function M:GetClickBodyPartTypeAndCfg(go,role_id,skin_id)
    if go == nil then
        return
    end
    local body_part = EnumDefine.BodyPartType.Other 
    local inter_cfg = nil
    local event_name = ""
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    local uiCamera = GameModules.UIMgr:GetCamera()
    if elemsBinder == nil then
        return
    end
    local screenPos = nil
    if csharp.Application.isMobilePlatform then
        if csharp.Input.touchCount <= 0 then
            return
        end
        screenPos = csharp.Input.GetTouch(0).position
    else
        screenPos = csharp.Input.mousePosition
    end    
    
    if elemsBinder.head then
        screenPos.z = 0
        local world_pos = uiCamera:ScreenToWorldPoint(screenPos)
        if elemsBinder.head:OverlapPoint(world_pos) then
            body_part = EnumDefine.BodyPartType.Head
            event_name = "click_head"
            inter_cfg = self:GetRoleClickPartCfg(role_id,skin_id,event_name)
        end
    end

    if elemsBinder.chest then
        screenPos.z = 0
        local world_pos = uiCamera:ScreenToWorldPoint(screenPos)
        if elemsBinder.chest:OverlapPoint(world_pos) then
            body_part = EnumDefine.BodyPartType.Chest
            event_name = "click_chest"
            inter_cfg = self:GetRoleClickPartCfg(role_id,skin_id,"click_chest")
        end
    end

    if elemsBinder.foot then
        screenPos.z = 0
        local world_pos = uiCamera:ScreenToWorldPoint(screenPos)
        if elemsBinder.foot:OverlapPoint(world_pos) then
            body_part = EnumDefine.BodyPartType.Foot
            event_name = "click_foot"
            inter_cfg = self:GetRoleClickPartCfg(role_id,skin_id,"click_foot")
        end
    end

    if elemsBinder.butterfly then
        screenPos.z = 0
        local world_pos = uiCamera:ScreenToWorldPoint(screenPos)
        if elemsBinder.butterfly:OverlapPoint(world_pos) then
            body_part = EnumDefine.BodyPartType.Butterfly
            event_name = "click_butterfly"
            inter_cfg = self:GetRoleClickPartCfg(role_id,skin_id,"click_butterfly")
        end
    end

    if elemsBinder.buttocks then
        screenPos.z = 0
        local world_pos = uiCamera:ScreenToWorldPoint(screenPos)
        if elemsBinder.buttocks:OverlapPoint(world_pos) then
            body_part = EnumDefine.BodyPartType.Buttocks
            event_name = "click_buttocks"
            inter_cfg = self:GetRoleClickPartCfg(role_id,skin_id,"click_buttocks")
        end
    end

    return body_part,inter_cfg,event_name
end


function M:GetRoleClickPartCfg(role_id,skin_id,event_name)
    local inter_cfg = nil
    local interact_config = Configuration.interact_config
    if interact_config[role_id] then
        if interact_config[role_id].all then
            inter_cfg = interact_config[role_id][event_name]
        else
            if interact_config[role_id][skin_id] then
                inter_cfg = interact_config[role_id][skin_id][event_name]
            end
        end
    end
    return inter_cfg
end

function M:DoClickBodyEvent(spineGo,role_id,skin_id,event_name,len)

    if spineGo == nil then
        return
    end
    local elemsBinder = CommonHelper.GetUIElemBinder(spineGo)
    if elemsBinder == nil then
        return
    end
    local skeleton = elemsBinder.skeleton
    self.pieceSkeleton = elemsBinder.pieceSkeleton
    if skeleton == nil then
        return
    end

    if _instance then
        _instance:OnHeadInteractiveComplete()
    end
    _instance = self

    --做动画切换
    local cfg = self:GetRoleClickPartCfg(role_id,skin_id,event_name)
    if cfg then
        local inter_cfg = cfg
        self.skeleton = skeleton
        self.inter_cfg = cfg
        skeleton.AnimationState:SetAnimation(0,cfg.anim,false)
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.OnHeadInteractiveComplete
        self.skeleton.AnimationState.Complete = Complete
    end
end

function M:OnHeadInteractiveComplete(track_entry)

    if _instance.inter_cfg == nil then
        return
    end
    if _instance.skeleton == nil then
        return
    end
    local back_name = _instance.inter_cfg.back or "Idle"
    _instance.skeleton.AnimationState:SetAnimation(0,back_name,true)
    if _instance.pieceSkeleton then
        _instance.pieceSkeleton:Initialize(true)
    end
    local Complete = _instance.skeleton.AnimationState.Complete
    Complete = Complete - _instance.OnHeadInteractiveComplete
    _instance.skeleton.AnimationState.Complete = Complete
end

function M:DoClickAction(spineGo,role_id,skin_id,sound_time,sound_id)

    sound_time = sound_time or self.reset_time
    if spineGo == nil or role_id == nil or sound_id == nil then
        return 
    end
    local interact_config = Configuration.interact_config
    local aim_cfg = interact_config[role_id]
    if aim_cfg == nil then
        return
    end
    if not aim_cfg.all then
        aim_cfg = aim_cfg[skin_id]
    end
    if aim_cfg == nil then
        return
    end
    local elemsBinder = CommonHelper.GetUIElemBinder(spineGo)
    if elemsBinder.skeleton == nil then
        return
    end
    
    --點擊
    local role_interact = aim_cfg.click_role
    if role_interact == nil or role_interact[sound_id] == nil then
        return
    end
    local face_name = role_interact[sound_id]

    if elemsBinder and elemsBinder.skeleton and self.can_change_face then
        --切换什么skin 
        self.can_change_face = false
        elemsBinder.skeleton.Skeleton:SetSkin(face_name)
        elemsBinder.skeleton.Skeleton:SetSlotsToSetupPose()
        self:StopInteractiveTimer()
        self:StartInterActiveTimer(elemsBinder.skeleton,sound_time)
    end
end

function M:DoSendGiftAction(spineGo,role_id,skin_id,sound_time,sound_id)

    sound_time = sound_time or self.reset_time
    if spineGo == nil or role_id == nil or sound_id == nil then
        return 
    end
    local interact_config = Configuration.interact_config
    local aim_cfg = interact_config[role_id]
    if aim_cfg == nil then
        return
    end
    if not aim_cfg.all then
        aim_cfg = aim_cfg[skin_id]
    end
    if aim_cfg == nil then
        return
    end
    local role_interact = aim_cfg.send_gift
    if role_interact == nil or role_interact[sound_id] == nil then
        return
    end
    local face_name = role_interact[sound_id]
    local elemsBinder = CommonHelper.GetUIElemBinder(spineGo)
    if elemsBinder and elemsBinder.skeleton and self.can_change_face then
        self.can_change_face = false
        elemsBinder.skeleton.Skeleton:SetSkin(face_name)
        elemsBinder.skeleton.Skeleton:SetSlotsToSetupPose()
        self:StopInteractiveTimer()
        self:StartInterActiveTimer(elemsBinder.skeleton,sound_time)
    end
end

function M:StopInteractiveTimer()
    if self.interactive_timer ~= nil then
        self.interactive_timer:Stop()
        self.interactive_timer = nil
    end
end

function M:StartInterActiveTimer(skeleton,sound_time)
    if self.timerTable == nil then
        self.timerTable = TimerTable.new()
    end

    self.interactive_timer = self.timerTable:Append(function()
        if skeleton then
            skeleton.Skeleton:SetSkin("Normal")
            skeleton.Skeleton:SetSlotsToSetupPose()
        end
        self.can_change_face = true
    end,sound_time,1)
end

function M:StartHeadInterTimer(skeleton,sound_time,back_name)
    if self.timerTable == nil then
        self.timerTable = TimerTable.new()
    end
    self.interactive_timer = self.timerTable:Append(function()
        if skeleton then
            skeleton.AnimationState:SetAnimation(0,back_name,true)
        end
    end,sound_time,1)
end

return M